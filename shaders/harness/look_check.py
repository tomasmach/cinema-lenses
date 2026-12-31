"""The colour look: nothing moves without it, the numbers arrive, the shader equals looks.py, greys, clipping, bands, cost. usage: look_check.py [cost]"""
import pathlib, subprocess, sys, numpy as np
from PIL import Image
sys.path.insert(0, str(pathlib.Path(__file__).parent)); import engine_run as er, gen, looks, windows
f4 = np.float32; P = er.DATA / "captures/display"
class Uber(er.Engine):
    """Only the full-screen pass of a build."""
    def __init__(self, V, build, tag):
        names, er.NAMES = er.NAMES, {"uber": er.NAMES["uber"]}
        try: super().__init__(V, er.H / "build" / build / "hlsl", tag)
        finally: er.NAMES = names
V = er.Device(); old, new = Uber(V, "base17", "look_old"), Uber(V, "out", "look_new")
def screen(E, display, wins=(), tint=(1, 1, 1), code=4096, times=None):
    w, h, _ = display.size; k = windows.carried(wins); k["UberPostParams3"][:3] = [f4(x) for x in tint]
    if code != 4096: k["UberPostParams2"][1] = f4(code)
    E.times = {} if times is not None else None; o = E.draw("uber", (w, h), dict(upScreenTex=display, upMaskTex=V.black), k)
    if times is not None: times.append(E.times["uber"]); return None
    return V.read(o)[..., :3]
if __name__ == "__main__":
    load = lambda p: np.asarray(Image.open(p).convert("RGB"), f4) / 255
    pics = {n: load(p) for n, p in {n: P / f"{n}.png" for n in ("day", "candle", "dusk", "sky", "night", "dark")}.items()}
    ups = {n: V.upload(a) for n, a in pics.items()}
    L = windows.LOOK; four = [L["face"] | dict(outline=1), L["back"], L["lamp"], L["sky"]]
    def cost():
        print("== cost at 3440x1440, ms, median of 60", flush=True); base = {}
        for _ in range(60):
            for name, E, wins, tint in (("old, pass alone", old, (), (1, 1, 1)), ("new, pass alone", new, (), (1, 1, 1)), ("new, look", new, (), gen.look_tint(1, 100, 30)), ("old, four windows", old, four, (1, 1, 1)), ("new, four windows", new, four, (1, 1, 1)), ("new, four windows and look", new, four, gen.look_tint(1, 100, 30))): screen(E, ups["day"], wins, tint, times=base.setdefault(name, []))
        for n, t in base.items(): print(f"  {n:28s} {np.median(t):.3f} least {min(t):.3f}")
    if sys.argv[1:] == ["cost"]: cost(); raise SystemExit
    print("== without a look, against 1.7.0")
    for n, u in ups.items():
        for what, wins, code in (("nothing", (), 4096), ("one window", four[:1], 4096), ("four windows", four, 4096), ("lens in this pass", (), gen.screen_code(2, {}, dict(stop=2.1)))):
            for tint in ((1, 1, 1), (.9, .7, 1.2), (1.00002, 1, 1)):
                a, b = screen(old, u, wins, tint, code), screen(new, u, wins, tint, code); assert (a == b).all(), (n, what, tint, np.abs(a - b).max())
    print("all equal, bit by bit")
    print("== numbers, Lua and Python")
    lua = 'package.path = arg[1] .. "/?.lua"; local L = require("lens_pack"); for p = 0, #L.colourLooks do for s = 0, 100 do for t = -100, 100 do local c = L.tint(p, s, t) or { x = 1, y = 1, z = 1 }; print(string.format("%.17g %.17g %.17g", c.x, c.y, c.z)) end end end'
    out = subprocess.run(["luajit", "-e", 'arg = { "%s" } ' % er.ROOT + lua], capture_output=True, text=True, check=True).stdout
    got = np.array([l.split() for l in out.splitlines()], np.float64); py = np.array([gen.look_tint(p, s, t) for p in range(len(looks.LOOKS) + 1) for s in range(101) for t in range(-100, 101)])
    c = np.round((got - 1) * 2**20); d = np.round((py - 1) * 2**20); seen = c[:, 0] > 0
    assert (seen == (d[:, 0] > 0)).all() and (c[seen][:, 2] == d[seen][:, 2]).all() and (got.astype(f4) == got).all(); print(len(got), "settings, exact in 32 bits, largest tint", got.max())
    print("== shader against looks.py, means of 8x8 points so that the grain goes, in 8 bit steps")
    for n in ("day", "candle"):
        for i, l in enumerate(looks.LOOKS):
            for s, t in ((100, 0), (40, 60)):
                g = screen(new, ups[n], (), gen.look_tint(i + 1, s, t)); w = looks.grade(pics[n].astype(np.float64), l[3], s / 100, t / 100); m = lambda a: a[:1440, :3440].reshape(180, 8, 430, 8, 3).mean((1, 3)); e = np.abs(m(g) - m(w)) * 255
                if e.max() > 1.2: print("  ", n, l[0], s, t, "blocks of 8: mean %.3f max %.3f" % (e.mean(), e.max()))
    print("== skin keeps its hue, no green greys in the split tone")
    hue = lambda c: (lambda q: (np.degrees(np.arctan2(q[2], q[1])) % 360, np.hypot(*q[1:])))(looks.lab(np.array(c, np.float64)))
    skins = dict(fair=(224, 172, 145), mid=(190, 130, 100), candle=(150, 75, 35), brown=(115, 75, 55))
    for l in looks.LOOKS[:-1]:
        r = {n: hue(looks.grade(np.array(c) / 255., l[3])) for n, c in skins.items()}; print(f"  {l[0]:7s}", " ".join(f"{n} {h:.0f}/{c:.3f}" for n, (h, c) in r.items()))
        assert all(180 < h < 310 for h, _ in r.values()) if l[0] == "night" else all(35 < h < 65 for h, _ in r.values()), l[0]
    for t in (-1, 1):
        r = [hue(looks.grade(np.full(3, g / 255.), None, 0, t)) for g in range(8, 250, 3)]; green = max([c for h, c in r if 90 < h < 215], default=0); print("  split", t, "strongest green in a grey %.3f" % green); assert green < .012
    print("== greys: chroma of black and white, mid grey, order")
    ramp = np.repeat(np.linspace(0, 1, 1025, dtype=f4)[None, :, None], 64, 0).repeat(3, -1); u = V.upload(ramp)
    for i, l in enumerate(looks.LOOKS):
        g = looks.grade(ramp[:1].astype(np.float64), l[3])[0]; y = looks.lab(g)[:, 0]; at = lambda v: g[round(v * 1024)] * 255
        print(f"  {l[0]:7s} black {at(0).round(1)} white {at(1).round(1)} mid grey 118 -> {at(118 / 255) @ looks.Y:.0f}, brightness always rises: {(np.diff(y) > 0).all()}, smallest slope {np.diff(y).min() * 1024 / 1:.2f}")
    print("== bands: a sky and a dark wall with 8 bits, longest run of one value after the look, columns averaged over 64 rows")
    for lo, hi in ((.62, .70), (.03, .09)):
        r = np.linspace(lo, hi, 3440, dtype=f4); a = np.round(np.repeat(r[None, :, None], 256, 0).repeat(3, -1) * 255) / 255; u = V.upload(a.astype(f4))
        for i, l in enumerate(looks.LOOKS):
            g = np.round(np.clip(screen(new, u, (), gen.look_tint(i + 1)), 0, 1) * 255).mean(0)[:, 1]; w = looks.grade(np.repeat(r[None, :, None], 3, -1).astype(np.float64), l[3])[0, :, 1] * 255
            q = np.round(looks.grade(a[:1].astype(np.float64), l[3])[0, :, 1] * 255); k = np.ones(33) / 33; err = lambda x: np.abs(np.convolve(x - w, k, "valid")).max(); print(f"  {lo} {l[0]:7s} off the smooth line by at most {err(g):.2f} of a step with grain, {err(q):.2f} without")
    print("== clipping: share of points with a channel at the end that was not there before, percent")
    for n in pics:
        a = np.round(pics[n] * 255); print(" ", n, " ".join(f"{l[0]} {100 * ((((b := np.round(np.clip(screen(new, ups[n], (), gen.look_tint(i + 1)), 0, 1) * 255)) >= 255) & (a < 250)).any(-1)).mean():.3f}/{100 * (((b <= 0) & (a > 5)).any(-1)).mean():.3f}" for i, l in enumerate(looks.LOOKS)))
    hot = np.array([[1, 0, 0], [0, 1, 0], [0, 0, 1], [1, 1, 0], [1, 0, 1], [0, 1, 1], [1, 1, 1], [0, 0, 0], [1, .5, 0], [2, 2, 2]], f4)[None].repeat(64, 0).repeat(64, 1); u = V.upload(hot)
    print("finite on the ends:", all(np.isfinite(screen(new, u, (), gen.look_tint(i, 100, t))).all() for i in range(11) for t in (-100, 0, 100)), "white 2.0 stays", screen(new, u, (), gen.look_tint(1))[0, -1])
    cost()
