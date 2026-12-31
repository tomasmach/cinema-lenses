"""check_swirl.py [SLIDER]: shape of light discs at several slider values. For discs far from the centre: size relative to 100 percent, and how much longer they are along the circle than across it."""
import sys, numpy as np, engine_run as er, pair, gen
from PIL import Image
slider = sys.argv[1] if len(sys.argv) > 1 else "swirl"; O = er.ROOT / "renders/check"; O.mkdir(parents=True, exist_ok=True); V = er.Device(); X = pair.engines(V, "dots")
for w, h in ((1920, 1080), (3440, 1440)):
    step = h // 5; a = np.full((h, w, 3), .02, np.float32); C = [(y, x) for y in range(h // 2 % step, h, step) for x in range(w // 2 % step, w, step)]
    for y, x in C: a[y - 3:y + 4, x - 3:x + 4] = (1, .95, .85)
    S, D = pair.upload(V, a, np.full((h, w), 40, np.float32)); yy, xx = np.mgrid[0:step, 0:step] - (step - 1) / 2
    for l in gen.IDS:
        boost = {"arcana32": 2, "arcana45": 1.6, "helios44": 1}.get(l, .55); rows, strip = [], []
        for t, v in [("base", 100), ("base", 200)] + [("new", v) for v in range(0, 301, 50)]:
            p = pair.render(X[t == "new"], S, D, l, {slider: v, "distortion": 0, "vignette": 0, "chroma": 0, "flareGain": 0}, 2, boost=boost); assert np.isfinite(p).all(); r = []
            for y, x in C:
                rad = np.hypot(x - w / 2, y - h / 2) / (h / 2); y0, x0 = y - step // 2, x - step // 2
                if rad < .7 or y0 < 0 or x0 < 0 or y0 + step > h or x0 + step > w: continue
                q = np.clip(p[y0:y0 + step, x0:x0 + step].mean(-1) - .06, 0, None); m = q > .25 * np.percentile(q, 99.5)
                if m.sum() < 30: continue
                u = np.array([x - w / 2, y - h / 2]) / (rad * h / 2); X_, Y_ = xx[m] - xx[m].mean(), yy[m] - yy[m].mean(); r.append((m.sum(), (np.hypot(0, X_ * -u[1] + Y_ * u[0]) ** 2).mean() ** .5, ((X_ * u[0] + Y_ * u[1]) ** 2).mean() ** .5))
            r = np.array(r); rows.append((t, v, r[:, 0].mean(), (r[:, 1] / r[:, 2]).mean(), len(r))); strip.append(pair.shown(p[: h // 2, : w // 2])[::2, ::2])
        one = [x for x in rows if x[:2] == ("new", 100)][0]
        print(w, l, slider, " ".join(f"{t}{v}: size {s / one[2]:.2f} along/across {q:.2f} |" for t, v, s, q, _ in rows), flush=True)
        Image.fromarray(np.vstack([np.hstack(strip[2 + i:2 + i + 4]) for i in (0,)] + [np.hstack(strip[6:9] + strip[1:2])])).save(O / f"dots_{slider}_{l}_{w}.png")
