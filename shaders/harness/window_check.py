"""Round trip of the power window codes: Lua packs, 32-bit floats carry them, the shader unpacks them on the GPU. usage: window_check.py"""
import pathlib, re, struct, subprocess, sys, numpy as np, wgpu
sys.path.insert(0, str(pathlib.Path(__file__).parent)); import engine_run as er, gen
F = [f for fields in gen.WINDOW_FIELDS for f in fields]; NAMES = [f[0] for f in F]; rng = np.random.default_rng(7); N = 200000
idx = np.stack([rng.integers(0, f[3], N) for f in F], 1)
idx[:8192] = [[(f[3] - 1) * (i >> k & 1) for k, f in enumerate(F)] for i in range(8192)]
neutral = [round((f[4] - f[1]) / (f[2] - f[1]) * (f[3] - 1)) for f in F]; idx[8192:8192 + 1000, [2, 8, 9, 10, 11]] = [neutral[i] for i in (2, 8, 9, 10, 11)]
val = np.stack([f[1] + idx[:, k] * (f[2] - f[1]) / (f[3] - 1) for k, f in enumerate(F)], 1)
lua = """package.path = arg[1] .. "/?.lua"; local L = require("lens_pack"); local names = {%s}
for line in io.lines() do local w, i = {}, 1; for v in line:gmatch("%%S+") do w[names[i]] = tonumber(v); i = i + 1 end
w.outline = w.outline > 0.5; print(string.format("%%d %%d %%d", L.window(w))) end""" % ", ".join(f'"{n}"' for n in NAMES)
B = er.H / "build_engine"; B.mkdir(exist_ok=True); (B / "w.lua").write_text(lua)
out = subprocess.run(["luajit", str(B / "w.lua"), str(er.ROOT)], input="\n".join(" ".join(f"{v:.9g}" for v in r) for r in val), capture_output=True, text=True, check=True).stdout
codes = np.array([l.split() for l in out.splitlines()], np.int64); assert codes.shape == (N, 3)
py = np.array([gen.window_codes(dict(zip(NAMES, r))) for r in val[:20000]]); print("Lua equals Python:", (py == codes[:20000]).all(), "largest codes", codes.max(0), "limit", 2**24)
f = codes.astype(np.float32); assert (f.astype(np.int64) == codes).all(); f[:, 2] = np.where(np.arange(N) % 2, f[:, 2] * np.float32(.25), f[:, 2])
text = (er.ROOT / "lens_core.hlsli").read_text(); pack = text[:text.index("float LensLuma(")]
src = pack + """
StructuredBuffer<float4> In : register(t0); RWStructuredBuffer<float4> Out : register(u1);
[numthreads(64, 1, 1)] void main(uint3 id : SV_DispatchThreadID) { uint i = id.x; if (i >= %d) return;
float3 c = In[i].xyz; if (i %% 2) c.z *= 4; LensWindow W = LensUnpackWindow(c);
Out[i * 4] = float4(W.centre, W.stops, W.shape); Out[i * 4 + 1] = float4(W.size, W.turn); Out[i * 4 + 2] = float4(W.feather, W.contrast, W.saturation, W.hasOutline); Out[i * 4 + 3] = float4(W.balance, W.isPlain); }
#endif""" % N
(B / "w.hlsl").write_text(src); er.dxc(["-spirv", "-HV", "2018", "-T", "cs_6_0", "-E", "main", str(B / "w.hlsl"), "-Fo", str(B / "w.spv")])
d = er.Device().d; U = wgpu.BufferUsage
a = d.create_buffer_with_data(data=np.c_[f, np.zeros(N, np.float32)].astype(np.float32).tobytes(), usage=U.STORAGE); o = d.create_buffer(size=N * 64, usage=U.STORAGE | U.COPY_SRC)
pipe = d.create_compute_pipeline(layout="auto", compute={"module": d.create_shader_module(code=(B / "w.spv").read_bytes()), "entry_point": "main"})
g = d.create_bind_group(layout=pipe.get_bind_group_layout(0), entries=[dict(binding=i, resource={"buffer": b}) for i, b in enumerate((a, o))])
e = d.create_command_encoder(); p = e.begin_compute_pass(); p.set_pipeline(pipe); p.set_bind_group(0, g); p.dispatch_workgroups((N + 63) // 64); p.end(); d.queue.submit([e.finish()])
r = np.frombuffer(d.queue.read_buffer(o), np.float32).reshape(N, 16)
v = dict(zip(NAMES, val.T)); an = np.radians(v["rotation"]); T, G = v["temperature"] / 100, v["tint"] / 100
want = np.stack([.5 + v["x"] / 200, .5 - v["y"] / 200, v["exposure"], v["shape"], .03 * 50 ** (v["width"] / 100), .03 * 50 ** (v["height"] / 100), np.cos(an), np.sin(an),
                 v["feather"] / 100, v["contrast"] / 200, v["saturation"] / 100, v["outline"], .55 * T + .2 * G, -.3 * G, -.75 * T + .2 * G,
                 (np.abs(val[:, [2, 8, 9, 10, 11]]) < 1e-9).all(1)], 1)
err = np.abs(r - want); print("GPU unpack, largest error of any field:", err.max(0).round(7).tolist()); print("wrong windows:", int((err.max(1) > 1e-4).sum()), "of", N, "plain ones:", int(r[:, 15].sum()))
f4 = np.float32; bad = 0
for k, (name, lo, hi, n, _) in enumerate(F):
    s = (f4(lo) + np.arange(n, dtype=f4) * f4((hi - lo) / (n - 1))).astype(f4)
    i = np.floor((s - f4(lo)) / f4(hi - lo) * f4(n - 1) + f4(.5)); bad += int((i != np.arange(n)).sum())
print("slider steps lost when Lua counts in 32-bit floats:", bad)
