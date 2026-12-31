"""compare.py photo|look ...: this build against the released one of pair.py, each with its own codes, pixel by pixel. photo: no lens and every lens the released one has.
look: every profile, the split tone and windows in the full-screen pass. A change that must not touch the other lenses has to say 0 not bit-identical."""
import sys, importlib.util, pathlib, numpy as np, engine_run as er, pair, gen, windows
V = er.Device(); f4 = np.float32; pair.real.GL["xtract24"] = 24; new = er.Engine(V, pair.NEW, "new"), gen
def say(tag, w): print(f"{tag:38s} pictures {w[0]} not bit-identical {w[1]} largest difference {w[2]:.4f} of 255", flush=True)
def note(w, a, b): w[0] += 1; w[1] += not np.array_equal(a, b, equal_nan=True); w[2] = max(w[2], float(np.nanmax(np.abs(a - b))) * 255)
CASES = (("photo", {}, {}), ("near focus", {}, dict(at=.5)), ("glass 200, T5.6", dict(distortion=200, chroma=200, vignette=200), dict(stop=5.6)), ("glass 0", dict(distortion=0, chroma=0, vignette=0), {}), ("heart, swirl", dict(set=gen.IRISES[5], swirl=250), {}),
         ("flares off", dict(flareGain=0), {}), ("moving", {}, dict(moving=True)), ("scene", {}, dict(scene=True)), ("playing", dict(distortion=0), dict(game=True, whole=True)))
def compare(tag, ids):
    g = pair.base; old = er.Engine(V, pair.BASE, "old"), g
    for t, mod, k in CASES:
        w = [0, 0, 0.]
        for n, m in pair.FOCUS.items():
            S, D = pair.upload(V, *pair.load(n, 1290, 540)); k2 = dict(k); at = k2.pop("at", m)
            for l in ids(g): note(w, *(pair.render(X, S, D, l, mod, at, **k2) for X in (old, new)))
        say(f"{tag}: {t}", w)
    return old
if "photo" in sys.argv:
    old = compare("photo", lambda g: g.IDS); w = [0, 0, 0.]
    for n in pair.FOCUS:
        S, D = pair.upload(V, *pair.load(n, 1290, 540))
        for x in ((.1, -.3, .05, 0), (.4, 6, 1, 1.5)), ((.01, -.02, .3, .4), (.4, 6, 0, .9)): note(w, *(V.read(X[0].dof(S, D, *x)) for X in (old, new)))
    say("photo: no lens", w)
if "look" in sys.argv:
    g = pair.base; old = er.Engine(V, pair.BASE, "old"); L = windows.LOOK; four = [L["face"] | dict(outline=1), L["back"], L["lamp"], L["sky"]]
    def screen(E, u, wins, tint, code):
        w, h, _ = u.size; k = windows.carried(wins); k["UberPostParams3"][:3] = [f4(x) for x in tint]
        if code != 4096: k["UberPostParams2"][1] = f4(code)
        E.times = None; return V.read(E.draw("uber", (w, h), dict(upScreenTex=u, upMaskTex=V.black), k))[..., :3]
    for tag, wins in (("no window", ()), ("four windows", four)):
        w, moved = [0, 0, 0.], 0
        for n in pair.FOCUS:
            a, _ = pair.load(n, 1290, 540); u = V.upload(np.ascontiguousarray(a[..., :3]).astype(f4)); plain = screen(new[0], u, wins, (1, 1, 1), 4096)
            for p in range(len(g.looks.LOOKS) + 1 if hasattr(g, "looks") else 11):
                for s, t in ((100, 0), (45, 60), (100, -100)):
                    assert g.look_tint(p, s, t) == gen.look_tint(p, s, t); a, b = (screen(E, u, wins, G.look_tint(p, s, t), 4096) for E, G in ((old, g), new)); note(w, a, b); moved += not np.array_equal(b, plain)
        say(f"look: profiles, {tag}", w); print("   of them different from the picture without a profile", moved)
