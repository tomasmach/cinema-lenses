"""check_flicker.py NAME=HLSL_DIR ...: the picture moves by whole and by part pixels and is moved back; what still changes flickers. Also the fine detail of the still picture."""
import sys, pathlib, numpy as np, engine_run as er, pair, gen
from PIL import Image
STEPS = dict(whole=[(0, 0), (1, 0), (3, 1), (6, 3), (10, 4), (15, 9)], part=[(0, 0), (.3, .1), (.55, .35), (.9, .45), (1.3, .8), (1.75, 1.1)])
def moved(a, d, mode):
    if a.ndim == 2: return np.asarray(Image.fromarray(a).transform(a.shape[::-1], 0, (1, 0, -d[0], 0, 1, -d[1]), mode))
    return np.dstack([np.asarray(Image.fromarray(a[..., c].astype(np.float32)).transform(a.shape[1::-1], 0, (1, 0, -d[0], 0, 1, -d[1]), mode)) for c in range(3)])
def shifted(a, d, mode):
    """The picture moved, its border repeated where nothing is left."""
    return moved(np.pad(a, ((24, 24), (24, 24)) + ((0, 0),) * (a.ndim - 2), "edge"), d, mode)[24:-24, 24:-24]
V = er.Device(); X = {t.split("=")[0]: (er.Engine(V, pathlib.Path(t.split("=")[1]).resolve(), "fl_" + t.split("=")[0]), pair.base if "base" in t else gen) for t in sys.argv[1:]}
CASES = (("B12_candle", "arcana75", 1.3, 1), ("B12_candle", "arcana75", 30, 3), ("B04_stable", "arcana75", 14, 1), ("B08_flowers", "arcana45", 1.2, 1), ("A11_depth", "arcana45", 2.8, 1), ("B04_stable", "arcana32", 2.5, 1), ("B08_flowers", "helios44", 1.2, 1), ("night", "arcana75", 3, 1)); all_ = {}
for n, l, m, boost in CASES:
    s, z = pair.load(n, 1920, 1080); P = {(k, kind): [] for k in X for kind in STEPS}
    for kind, steps in STEPS.items():
        mode = 0 if kind == "whole" else 3
        for d in steps:
            S, D = pair.upload(V, np.clip(shifted(s, d, mode), 0, 1), shifted(z, d, 0))
            for k, x in X.items(): P[k, kind].append(moved(np.clip(pair.render(x, S, D, l, {}, m, boost=boost), 0, 1) * 255, (-d[0], -d[1]), mode)[40:-40, 40:-40])
    for k in X:
        g = P[k, "whole"][0].mean(-1); detail = np.abs(4 * g[1:-1, 1:-1] - g[:-2, 1:-1] - g[2:, 1:-1] - g[1:-1, :-2] - g[1:-1, 2:]).mean(); r = [detail]
        for kind in STEPS: d = np.abs(np.diff(np.stack(P[k, kind]), axis=0)).max(-1); r += [d.mean(), np.percentile(d, 99.9), (d > 8).mean() * 1e6]
        all_.setdefault(k, []).append(r); print(f"{n:11s} {l:9s} {m:4} {k:9s} detail {r[0]:.2f} | whole mean {r[1]:.3f} p99.9 {r[2]:5.1f} >8 {r[3]:6.0f} ppm | part mean {r[4]:.3f} p99.9 {r[5]:5.1f} >8 {r[6]:6.0f} ppm", flush=True)
for k, r in all_.items(): print("AVERAGE", k, np.mean(r, 0).round(3))
