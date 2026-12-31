"""Every whole number that windows 3 and 4 can send, through the 32-bit arithmetic of the engine and the unpacking of the shader. usage: carrier_check.py"""
import pathlib, subprocess, sys, numpy as np
sys.path.insert(0, str(pathlib.Path(__file__).parent)); import engine_run as er, gen, wgpu
f4 = np.float32; one, tenth, quarter, cent = f4(1), f4(.1), f4(.25), f4(.01)
ENGINE = dict(Vsync=lambda x: x, ChromaShift=lambda x: x + f4(0), SyncWaveAmplitude=lambda x: np.minimum(one, x * cent), Grain=lambda x: np.minimum(one, x * tenth * quarter), Interlacing=lambda x: x, GrainTile=lambda x: x)
SCALE = dict(Vsync=1, ChromaShift=1, SyncWaveAmplitude=.01, Grain=.025)
def tiny(c, kind, scale):
    k = kind; return ((k(2097152) + (c % 2097152).astype(k)) * np.exp2((c // 2097152 - 61).astype(k)) / k(scale)).astype(f4)
text = (er.ROOT / "lens_core.hlsli").read_text(); pack = text[:text.index("float LensLuma(")]
d = er.Device().d; U = wgpu.BufferUsage; B = er.H / "build_engine"
def decode(name, values):
    n = len(values); src = pack + f"""
StructuredBuffer<float> In : register(t0); RWStructuredBuffer<float> Out : register(u1);
[numthreads(256, 1, 1)] void main(uint3 id : SV_DispatchThreadID) {{ if (id.x < {n}) Out[id.x] = {name}(In[id.x]); }}
#endif"""
    (B / "c.hlsl").write_text(src); er.dxc(["-spirv", "-HV", "2018", "-T", "cs_6_0", "-E", "main", str(B / "c.hlsl"), "-Fo", str(B / "c.spv")])
    a = d.create_buffer_with_data(data=values.tobytes(), usage=U.STORAGE); o = d.create_buffer(size=n * 4, usage=U.STORAGE | U.COPY_SRC)
    pipe = d.create_compute_pipeline(layout="auto", compute={"module": d.create_shader_module(code=(B / "c.spv").read_bytes()), "entry_point": "main"})
    g = d.create_bind_group(layout=pipe.get_bind_group_layout(0), entries=[dict(binding=i, resource={"buffer": b}) for i, b in enumerate((a, o))])
    e = d.create_command_encoder(); p = e.begin_compute_pass(); p.set_pipeline(pipe); p.set_bind_group(0, g); p.dispatch_workgroups((n + 255) // 256); p.end(); d.queue.submit([e.finish()])
    return np.frombuffer(d.queue.read_buffer(o), f4)
bad = 0
for lo in range(0, 2**24, 2**22):
    c = np.arange(lo, lo + 2**22)
    for name, scale in SCALE.items():
        for kind in (np.float64, np.float32):
            y = ENGINE[name](tiny(c, kind, scale)); wrong = int((decode("LensTinyCode", y).astype(np.int64) != c).sum()); bad += wrong
            if lo == 12582912 or wrong: print(name, "Lua counts in", kind.__name__, "codes to", c[-1], "wrong", wrong, "largest value at the shader %.3g" % y.max())
    if lo < 2**23:
        y = ((2**23 + c) * 2.0**-30).astype(f4); wrong = int((decode("LensSwitchCode", y).astype(np.int64) != c).sum()); bad += wrong; print("Interlacing", c[-1], "wrong", wrong, "between %.5f and %.5f" % (y.min(), y.max()))
    t = c[c < 2**24 - 4096]; y = (-4096.0 - t).astype(f4); wrong = int((decode("LensTileCode", y).astype(np.int64) != t).sum()); bad += wrong
print("codes wrong in all:", bad)
own = np.array([0, 1, .02, .0905, .05, 1e-3, -1, .5, 100, 1e-20, np.nan], f4)
print("values of the game itself:", *(f"{n} {decode(n, own).tolist()}" for n in ("LensTinyCode", "LensSwitchCode")), "tile", decode("LensTileCode", np.array([1, 4096, 1.6e7, 0, -4096], f4)).tolist())
lua = 'package.path=arg[1].."/?.lua"; local L=require("lens_pack"); for l in io.lines() do local c=tonumber(l); print(string.format("%.17g %.17g %.17g %.17g %.17g",L.tinyCode(c,1),L.tinyCode(c,0.01),L.tinyCode(c,0.025),L.switchCode(c%8388608),L.tileCode(c))) end'
(B / "c.lua").write_text(lua); s = np.random.default_rng(3).integers(0, 2**24 - 4096, 100000)
for exe in ("luajit", "lua5.1"):
    r = np.array([l.split() for l in subprocess.run([exe, str(B / "c.lua"), str(er.ROOT)], input="\n".join(map(str, s)), capture_output=True, text=True, check=True).stdout.splitlines()], float)
    w = np.array([[gen.tiny_code(int(c)), gen.tiny_code(int(c), .01), gen.tiny_code(int(c), .025), gen.switch_code(int(c) % 2**23), gen.tile_code(int(c))] for c in s]); print(exe, "equals Python:", bool((r == w).all()))
