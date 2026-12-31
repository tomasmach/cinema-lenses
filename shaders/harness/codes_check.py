"""codes_check.py: every packed number must survive the arithmetic of the engine and of the shader, and Lua, Python and HLSL must agree."""
import sys, math, random, struct, subprocess, numpy as np, wgpu
import engine_run as er, gen
f = np.float32; size = lambda F: math.prod(n for _, n in F); rng = np.random.default_rng(1)
for tag, F in (("first", gen.S_FIELDS), ("second", gen.T_FIELDS), ("third", gen.U_FIELDS)):
    m = np.arange(size(F[0]), dtype=np.uint32); wrong = 0
    for k in range(size(F[1])):
        v = ((2 ** 23 + m).astype(np.float64) * 2.0 ** (gen.EXPONENT + k)); w = v.astype(f); assert (w == v).all() and np.isfinite(w).all()
        for add in (0, 6.0, -30.0):
            b = (w + f(add)).view(np.uint32); wrong += int(((b & 0x7fffff) != m).sum() + ((b >> 23) - (150 + gen.EXPONENT) != k).sum())
    if tag == "third":
        b = np.concatenate([w, -w]).view(np.uint32); parts = np.stack([b & 2047, b >> 11 & 2047, b >> 22]).astype(np.float16).astype(np.float64); wrong += int(((parts[0].astype(np.uint32) | parts[1].astype(np.uint32) << 11 | parts[2].astype(np.uint32) << 22) != b).sum())
    print(tag, "float number: values", len(m) * size(F[1]), "wrong", wrong, "largest", float(w.max()))
def divide(a, b):
    r = a / b; cr = f(4097) * r; rh = cr - (cr - r); rl = r - rh; cb = f(4097) * b; bh = cb - (cb - b); bl = b - bh
    return r + ((((a - rh * bh) - rh * bl) - rl * bh) - rl * bl) / b
def read(A, p3, q, r):
    """A and r as mantissa and lift, the way LensReadCodes takes a photo apart."""
    a, b = er.engine_constants(A, p3, q, r); x, y, _, z = (np.asarray(v, f) for v in a); w = np.asarray(b[3], f); v = z * w; bits = w.view(np.uint32)
    lift = ((v * f(1 + 2 ** -20)).view(np.uint32) >> 23).astype(np.int64) - 148
    return (bits & 0x7fffff).astype(np.int64), (bits >> 23).astype(np.int64) - 151 - gen.A_LIFT, np.rint(f(1) / x), np.rint(divide(-y, x) * f(2048)), np.rint(v * (f(2) ** -lift.astype(f))).astype(np.int64) - 2 ** 21, lift
MA, LA, P, Q = size(gen.A_FIELDS[0]), size(gen.A_FIELDS[1]), 1 + size(gen.P3_FIELDS), size(gen.Q_FIELDS); MR, LR = gen.FOCUS_CODES * (1 + size(gen.R_FIELDS[0])), size(gen.R_FIELDS[1])
def test(tag, n, mk):
    wrong = 0
    for lo in range(0, n, 1 << 20):
        x = np.arange(lo, min(n, lo + (1 << 20))); k = len(x); t = dict(a=rng.integers(0, MA, k), la=rng.integers(0, LA, k), p=rng.integers(1, P, k), q=rng.integers(0, Q, k), r=rng.integers(gen.FOCUS_CODES, MR, k), lr=rng.integers(0, LR, k)) | mk(x)
        g = read((2. ** 23 + t["a"]) * 2. ** (gen.A_LIFT + t["la"]), t["p"], t["q"], (2. ** 21 + t["r"]) * 2. ** t["lr"])
        for u, v in zip((t["a"], t["la"], t["p"], t["q"], t["r"], t["lr"]), g): wrong += int((np.asarray(u) != v).sum())
    print(tag, "tested", n, "wrong", wrong)
test("photo, A all", MA, lambda x: dict(a=x)); test("photo, P3 all", P - 1, lambda x: dict(p=x + 1)); test("photo, q all", Q, lambda x: dict(q=x)); test("photo, q all, P3 largest", Q, lambda x: dict(q=x, p=np.full(len(x), P - 1)))
for a in (0, MA - 1, None): test(f"photo, r all, A {a}", MR - gen.FOCUS_CODES, lambda x: dict(r=x + gen.FOCUS_CODES) | ({} if a is None else dict(a=np.full(len(x), a))))
test("photo, lifts all", LA * LR * 64, lambda x: dict(la=x // 64 % LA, lr=x // 64 // LA)); test("photo, r lowest and highest", LR * 4096, lambda x: dict(lr=x % LR, r=np.where(x // LR % 2, MR - 1 - x // LR // 2, gen.FOCUS_CODES + x // LR // 2)))

random.seed(4); cases = []
for i in range(3000):
    c = dict(preset=random.randint(1, len(gen.IDS)), flareGain=random.randint(0, 200), flareLength=random.randint(0, 200), squeeze=random.randint(0, 300), swirl=random.randint(0, 300), look=random.randrange(len(gen.LOOKS)), flare={}, set={}, picture={})
    for n, lo, hi, *_ in gen.FLARE:
        if random.random() < .8: c["flare"][n] = random.choice((lo, hi, random.uniform(lo, hi), random.randint(lo, hi)))
    if random.random() < .5: c["set"]["flareColor"] = random.choice(gen.MENU_COLORS)
    if random.random() < .5: c["set"] |= random.choice(gen.IRISES)
    if random.random() < .7: c["picture"] = dict(exposure=random.uniform(-4, 5), contrast=random.uniform(-.2, 2.5), balance=random.uniform(-1, 1))
    for n in ("distortion", "chroma", "vignette"): c[n] = random.choice((0, 100, 200, random.uniform(0, 200)))
    c["focus"] = dict(stop=random.choice(gen.MENU_STOPS), moving=random.random() < .5, **(dict(metres=random.uniform(.3, 100)) if random.random() < .5 else dict(point=random.randint(0, 8), mark=random.random() < .7)))
    if i % 5 == 4: c["focus"].update(game=True, stop=random.uniform(1.3, 16)); c["flareGain"] = 0; c["distortion"] = 0
    cases.append(c)
cases[0] = dict(preset=1, look=0, flare={}, set={}, focus=dict(metres=3, stop=2.1)); cases[1] = dict(preset=5, focus=dict(metres=3), look=0, flare={}, set={})
tbl = lambda v: "{" + ",".join(f"{k}={tbl(x) if isinstance(x, dict) else str(x).lower() if isinstance(x, bool) else repr(x)}" for k, x in v.items()) + "}"
src = f"local L = dofile('{er.ROOT}/lens_pack.lua')\nfor _, c in ipairs({{{','.join(tbl(c) for c in cases)}}}) do local a,p,q,r = L.codes(c.preset, c, 0.1, c.focus, 16/9); local o = L.build(c.preset, c, 0.1, c.focus, 16/9); print(string.format('%.17g %.17g %.17g %.17g %.17g %.17g %.17g %d', a, p, q, r, o.first, o.second, o.third, o.screen)) end"
tmp = er.H / "build_engine/codes.lua"; tmp.write_text(src)
lua = [list(map(float, l.split())) for l in subprocess.run(["lua5.1", str(tmp)], capture_output=True, text=True, check=True).stdout.splitlines()]
py = [[*map(float, gen.codes(c["preset"], c, .1, c["focus"])), *gen.flare_codes(c["preset"], c, c["focus"]), float(gen.screen_code(c["preset"], c, c["focus"]))] for c in cases]
print("Lua against Python: cases", len(cases), "different", sum(a != b for a, b in zip(lua, py)))
played = [i for i, c in enumerate(cases) if c["focus"].get("game")]

keep = [i for i in range(len(cases)) if i not in played]; cases, py = [cases[i] for i in keep], [py[i] for i in keep]
V = er.Device(); d = V.d; n = len(cases); data = np.zeros((3, n, 4), f)
for i, c in enumerate(py): a, b = er.engine_constants(*c[:4]); data[0, i], data[1, i] = a, (f(c[4]), f(c[5]), 0, b[3]); data[2, i, 0] = c[7]; data[2, i, 1:] = np.float32(c[6]).view(np.uint32) & 2047, np.float32(c[6]).view(np.uint32) >> 11 & 2047, np.float32(c[6]).view(np.uint32) >> 22
rows = ["S.look, S.strength, S.length_, S.softness", "S.sensitivity, S.streak, S.side, S.ghosts", "S.glow, S.halation, S.torch, L.flareColor", "S.torchPlace, L.opening, L.squeeze", "L.swirl, L.flareGain, L.flareLength, S.coating.a", "S.shift, S.streakAxis", "S.torchColor, S.torchCoating",
        "S.streakSize, S.ghostSet, S.variation, S.ghostSize", "S.ghostSharp, S.ghostBlur, P.tone.stops, P.tone.contrast", "L.shape, L.blades, L.curvature, L.rotation", "P.tone.isPlain, P.focus.metres, P.focus.scale, L.twist"]
hlsl = '#include "lens_core.hlsli"\n[[vk::binding(0, 0)]] Texture2D<float4> T;\nfloat4 main(float4 p : SV_Position) : SV_Target { float4 a = T.Load(int3(p.x, 0, 0)), b = T.Load(int3(p.x, 1, 0)), c = T.Load(int3(p.x, 2, 0)); int y = (int)p.y; float3 sent = float3(b.xy, LensUnpackThird(float4(c.yzw, 1)));\n if (y >= 12) sent = float3(y == 12 ? sent.x : c.x, 6, 9);\n LensPhoto P = LensUnpackPhoto(LensReadCodes(a, b), sent); LensParams L = P.lens; LensFlareSettings S = L.flare;\n if (y > 10) { LensScreen u = P.glass, v = LensUnpackScreen(c.x); return float4(length(u.distortion - v.distortion), abs(u.chroma - v.chroma) + abs(u.vignette - v.vignette) + abs(u.chromaAxis - v.chromaAxis) + abs(u.veil - v.veil) + abs(u.warmth - v.warmth), v.hasMark ? length(u.mark - v.mark) : 0, u.isActive && u.hasMark == v.hasMark && u.isMoving == v.isMoving ? 0 : 1); }\n' + "".join(f" if (y == {k}) return float4({r});\n" for k, r in enumerate(rows)) + " return 0; }"
o = er.H / "build_engine"; (o / "codes.hlsl").write_text(hlsl); (o / "codes_vs.hlsl").write_text(er.VS)
er.dxc(["-spirv", "-HV", "2018", "-T", "vs_6_0", "-E", "main", str(o / "codes_vs.hlsl"), "-Fo", str(o / "codes_vs.spv")]); er.dxc(["-spirv", "-HV", "2018", "-I", str(er.ROOT), "-T", "ps_6_0", "-E", "main", str(o / "codes.hlsl"), "-Fo", str(o / "codes.spv")])
lay = d.create_bind_group_layout(entries=[dict(binding=0, visibility=wgpu.ShaderStage.FRAGMENT, texture={"sample_type": "float"})])
pipe = d.create_render_pipeline(layout=d.create_pipeline_layout(bind_group_layouts=[lay]), vertex={"module": d.create_shader_module(code=(o / "codes_vs.spv").read_bytes()), "entry_point": "main"}, fragment={"module": d.create_shader_module(code=(o / "codes.spv").read_bytes().replace(struct.pack("<II", 2 << 16 | 17, 55), b"", 1)), "entry_point": "main", "targets": [{"format": er.F32}]}, primitive={"topology": "triangle-list"})
out = V.tex(n, 14, er.F32); enc = d.create_command_encoder(); rp = enc.begin_render_pass(color_attachments=[dict(view=out.create_view(), load_op="clear", store_op="store")]); rp.set_pipeline(pipe)
rp.set_bind_group(0, d.create_bind_group(layout=lay, entries=[dict(binding=0, resource=V.upload(data, er.F32).create_view())])); rp.draw(3); rp.end(); d.queue.submit([enc.finish()]); g = V.read(out)
worst = {}
for i, c in enumerate(cases):
    x = gen.flare_indices(c["preset"], c); t = gen.picture_indices(c); B = {n: (lo, hi, lv) for n, lo, hi, lv, _, _ in gen.FLARE}; at = lambda n: (B[n][0] + x[n] * (B[n][1] - B[n][0]) / (B[n][2] - 1)) / 100
    p = gen.resolve(c["preset"], c); own = gen.full(gen.PRESETS[gen.IDS[c["preset"] - 1]]["values"]); look = gen.LOOKS[gen.LOOK_IDS[x["look"]]]; turn = math.radians(5 * x["streakTurn"] - 90); tint = x["torchTint"]; stop = c["focus"].get("stop") or own["fullStop"]
    r = gen.iris(p); shape = (0, 14, 1, 0) if r == 0 else (1 + (r - 1537) // 12, 14, 1, (r - 1537) % 12 / 12) if r >= 1537 else (0, 3 + (r - 1) // 96, (r - 1) // 12 % 8 / 8, (r - 1) % 12 / 12)
    want = [x["look"], x["strength"] / 10, x["length"] / 10, at("softness"), at("sensitivity"), at("streak"), at("side"), at("ghosts"), at("glow"), at("halation"), at("torch"), gen.MENU_COLORS[x["flareColor"]], at("torchX"), at("torchY"), min(own["fullStop"] / (1.3 * (16 / 1.3) ** (gen.stop_code(stop) / 255)), 1), gen.value("squeeze", gen.quant("squeeze", p["squeeze"])), min(gen.quant("swirl", p["swirl"]), gen.quant("swirl", own["swirl"])) / 20,
            at("flareX"), at("flareY"), math.cos(turn), math.sin(turn), *(gen.TORCH_TINTS[tint - 1] if tint else look["torchColor"]), .3 if tint else 1, 2.5 ** (at("streakSize") - 1), (x["ghostSet"] or look["ghostSet"]) - 1, at("variation"), 2 ** (at("ghostSize") - 1), at("ghostSharp"), at("ghostBlur"), t["exposure"] / 8 - 4, 2 ** ((2 * t["contrast"] + t["fine"] - 21) / 12), *shape, float(t == gen.picture_indices()), max(0, gen.quant("swirl", p["swirl"]) - gen.quant("swirl", own["swirl"])) / (60 - gen.quant("swirl", own["swirl"]))]
    got = [*g[0, i], *g[1, i], *g[2, i], *g[3, i], g[4, i, 0], *g[5, i], *g[6, i], *g[7, i], *g[8, i], *g[9, i], g[10, i, 0], g[10, i, 3]]
    for k, (a, b) in enumerate(zip(want, got)): worst[k] = max(worst.get(k, 0), abs(a - b))
print("HLSL against Python: cases", n, "largest error of any setting", max(worst.values()), "at", max(worst, key=worst.get))
for k, t in ((11, "all three numbers"), (12, "only the first number"), (13, "the released code in the first number")): print("Glass with", t, "against the released glass code: largest error", float(g[k].max()))
