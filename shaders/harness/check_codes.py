"""check_codes.py: Lua, Python and the shader must agree on every code. The shader part runs the real unpacking on the GPU with the float arithmetic of the engine."""
import subprocess, json, random, math, itertools, numpy as np, wgpu
import engine_run as er, gen
R = er.ROOT; T = R / "harness/build_engine/codes"; T.mkdir(parents=True, exist_ok=True); random.seed(5)
src = '#include "lens_core.hlsli"\nstruct I { float4 a; float4 b; }; struct O { uint4 c; float4 d; float4 e; float4 f; float4 g; };\nStructuredBuffer<I> A : register(t0); RWStructuredBuffer<O> B : register(u1);\n[numthreads(64,1,1)] void main(uint3 i : SV_DispatchThreadID) { uint n, s; A.GetDimensions(n, s); if (i.x >= n) return; uint4 c = LensReadCodes(A[i.x].a, A[i.x].b); LensPhoto P = LensUnpackPhoto(c); LensParams L = P.lens; O o; o.c = c; o.d = float4(L.squeeze, L.swirl, L.twist, L.edge); o.e = float4(L.flareGain, L.flareLength, L.flareVariant, L.highlight); o.f = float4(L.flareColor, L.flareLens, P.isMoving ? 1 : 0, P.isGame ? 1 : 0); o.g = float4(P.blurStrength, L.opening, L.glow, LensCodesAreGame(c) ? 1 : 0); B[i.x] = o; }'
(T / "t.hlsl").write_text(src); er.dxc(["-spirv", "-fspv-target-env=vulkan1.1", "-HV", "2018", "-T", "cs_6_2", "-E", "main", "-I", str(R), str(T / "t.hlsl"), "-Fo", str(T / "t.spv")])
V = er.Device(); d = V.d; m = d.create_shader_module(code=(T / "t.spv").read_bytes()); pipe = d.create_compute_pipeline(layout="auto", compute={"module": m, "entry_point": "main"})
def shader(A, p, q, r):
    f0, f1 = er.engine_constants(A, p, q, r); x = np.stack([*f0, *f1], -1).astype(np.float32); out = []
    for k in range(0, len(x), 1 << 20):
        y = x[k:k + (1 << 20)]; a = d.create_buffer_with_data(data=y.tobytes(), usage=wgpu.BufferUsage.STORAGE); b = d.create_buffer(size=len(y) * 80, usage=wgpu.BufferUsage.STORAGE | wgpu.BufferUsage.COPY_SRC)
        g = d.create_bind_group(layout=pipe.get_bind_group_layout(0), entries=[dict(binding=0, resource={"buffer": a}), dict(binding=1, resource={"buffer": b})]); e = d.create_command_encoder(); c = e.begin_compute_pass(); c.set_pipeline(pipe); c.set_bind_group(0, g); c.dispatch_workgroups(-(-len(y) // 64)); c.end(); d.queue.submit([e.finish()]); out.append(np.frombuffer(d.queue.read_buffer(b), np.uint8).reshape(-1, 80).copy())
    o = np.concatenate(out); return o[:, :16].copy().view(np.uint32), o[:, 16:].copy().view(np.float32)
size = lambda f: math.prod(n for _, n in f); nA, nP, nQ, nR = gen.IRIS * size(gen.A_FIELDS), size(gen.P3_FIELDS), size(gen.Q_FIELDS), gen.FOCUS_CODES * (gen.STOPS + 1); print("limits", nA, nP, nQ, nR)
rng = np.random.default_rng(1)
def test(name, A, p, q, r):
    n = max(map(np.size, (A, p, q, r))); A, p, q, r = (np.broadcast_to(np.asarray(x), n).astype(np.int64) for x in (A, p, q, r)); c, _ = shader(A, p, q, r); print(name, n, "wrong", int((c != np.stack([A, p, q, r], -1)).any(-1).sum()), flush=True)
a_ = lambda n: gen.TAG + rng.integers(0, nA, n); p_ = lambda n: rng.integers(1, nP + 1, n); r_ = lambda n: rng.integers(gen.FOCUS_CODES, nR, n)
for p in (1, 2, 3, 1023, nP // 2, nP): test(f"every q, P3 {p}", a_(nQ), p, np.arange(nQ), r_(nQ))
test("every q, random P3", a_(nQ), p_(nQ), np.arange(nQ), r_(nQ))
for r in (gen.FOCUS_CODES, nR - 1): test(f"every A, r {r}", gen.TAG + np.arange(nA), p_(nA), rng.integers(0, nQ, nA), r)
test("every P3", a_(nP), np.arange(1, nP + 1), rng.integers(0, nQ, nP), r_(nP)); test("every r, A largest", gen.TAG + nA - 1, p_(nR), rng.integers(0, nQ, nR), np.concatenate([np.arange(gen.FOCUS_CODES, nR), r_(gen.FOCUS_CODES)]))
J = []
for l in range(1, len(gen.IDS) + 1):
    for s, v in itertools.product(("swirl", "squeeze", "chroma", "distortion", "vignette", "flareGain", "flareLength"), (0, 1, 50, 99, 100, 101, 150, 199, 200, 201, 250, 299, 300, 400, -5)): J.append((l, {s: v}, .1, dict(metres=3, stop=2.1, game=v % 3 == 0), 16 / 9))
for _ in range(4000):
    m = {k: random.choice((0, 100, 200, 300, random.uniform(0, 320))) for k in ("squeeze", "swirl", "chroma", "distortion", "vignette", "flareGain", "flareLength") if random.random() < .7}; m["edge"] = random.uniform(-1, 1); m["set"] = dict(highlight=random.random(), shape=random.choice((0, 0, 1, 3)), flareColor=random.randrange(27), curvature=random.choice((0, .5, 1)))
    J.append((random.randint(1, len(gen.IDS)), m, 10 ** random.uniform(-3, .9), dict(random.choice((dict(metres=random.uniform(.1, 250)), dict(point=random.randrange(9), mark=True))), stop=random.uniform(1.2, 17), trim=random.uniform(-1, 1), **{random.choice(("game", "moving", "still")): True}), random.choice((16 / 9, 3440 / 1440, 4 / 3))))
def lua(x): return "{" + ",".join(f"{k}={lua(v)}" for k, v in x.items()) + "}" if isinstance(x, dict) else "true" if x is True else "false" if x is False else repr(x)
(T / "t.lua").write_text(f'package.path="{R}/?.lua;"..package.path local L=require("lens_pack")\nlocal function p(...) local a,b,c,d=L.codes(...) local n,m,_,f,s=... print(string.format("%d %d %d %d %d",a,b,c,d,L.screen(n,m,f))) end\n' + "\n".join(f"p({a},{lua(m)},{b!r},{lua(f)},{s!r})" for a, m, b, f, s in J))
want = np.array([[*gen.codes(*j), gen.screen_code(j[0], j[1], j[3])] for j in J])
for exe in ("lua", "luajit", "lua5.1"):
    r = subprocess.run([exe, str(T / "t.lua")], capture_output=True, text=True)
    if r.returncode: print(exe, r.stderr[:200]); continue
    got = np.array([list(map(int, x.split())) for x in r.stdout.splitlines()]); print(exe, "cases", len(J), "different from Python", int((got != want).any(-1).sum()))
    if (got != want).any(): k = np.flatnonzero((got != want).any(-1))[0]; print(J[k], got[k], want[k])
c, f = shader(*want[:, :4].T); assert (c == want[:, :4]).all(); err = 0
for j, x in zip(J, f):
    p = gen.resolve(j[0], j[1]); q = {n: gen.value(n, gen.quant(n, p[n])) for n in gen.BY}; own = gen.value("swirl", gen.quant("swirl", gen.full(gen.PRESETS[gen.IDS[j[0] - 1]]["values"])["swirl"])); game = bool(j[3].get("game"))
    w = [q["squeeze"], min(q["swirl"], own), max(0, (q["swirl"] - own) / (gen.BY["swirl"][2] - own)), q["edge"], q["flareGain"], q["flareLength"], q["flareVariant"], q["highlight"], q["flareColor"]]; err = max(err, np.abs(np.array(w) - x[:9]).max()); assert x[11] == game == x[15] and x[10] == (game or bool(j[3].get("moving"))), j
print("shader values against Python, largest error", err)
