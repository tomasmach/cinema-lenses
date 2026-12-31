"""check_look.py [WIDTH HEIGHT] : photo mode with default sliders, base above, this build below, and how much they differ"""
import sys, numpy as np, engine_run as er, pair, gen
from PIL import Image
w, h = map(int, sys.argv[1:3]) if len(sys.argv) > 2 else (1920, 1080); O = er.ROOT / "renders/check"; O.mkdir(parents=True, exist_ok=True)
V = er.Device(); X = pair.engines(V, "look")
for n, m in pair.FOCUS.items():
    S, D = pair.upload(V, *pair.load(n, w, h))
    for l in gen.IDS:
        a, b = (pair.render(x, S, D, l, {}, m) for x in X); assert np.isfinite(b).all(); d = np.abs(a - b).max(-1) * 255
        print(w, n, l, "mean %.2f  p99 %.1f  max %.0f  over 25: %d  brighter %.2f" % (d.mean(), np.percentile(d, 99), d.max(), (d > 25).sum(), (b - a).mean() * 255), flush=True)
        for t, p in (("base", a), ("new", b)): Image.fromarray(pair.shown(p)).save(O / f"{n}_{l}_{w}_{t}.png")
        Image.fromarray(np.clip(d * 5, 0, 255).astype(np.uint8)).save(O / f"{n}_{l}_{w}_diff.png")
