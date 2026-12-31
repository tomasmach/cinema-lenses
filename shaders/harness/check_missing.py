"""check_missing.py: photo mode with and without the foreground layer. Without it whatever is in front of the focus plane must stay sharp, without holes."""
import numpy as np, engine_run as er, pair, gen
from PIL import Image
O = er.ROOT / "renders/check"; O.mkdir(parents=True, exist_ok=True); V = er.Device(); B, N = pair.engines(V, "miss"); rows = []
for n, l, m, boost, mod in (("B12_candle", "arcana75", 30, 8, {}), ("B04_stable", "arcana75", 14, 1, {}), ("B08_flowers", "arcana45", 8, 3, {}), ("A11_depth", "arcana75", 12, 2, {}), ("B12_candle", "helios44", 30, 3, dict(swirl=300)), ("B04_stable", "arcana32", 30, 2, dict(swirl=300, squeeze=300, chroma=200))):
    s, z = pair.load(n, 1920, 1080); S, D = pair.upload(V, s, z)
    flat = pair.render(N, S, D, l, dict(mod, distortion=0), m, boost=.02, missing=True)
    p = [pair.render(N, S, D, l, dict(mod, distortion=0), m, boost=boost), pair.render(B, S, D, l, dict({k: min(v, 200) for k, v in mod.items()}, distortion=0), m, boost=boost, missing=True), pair.render(N, S, D, l, dict(mod, distortion=0), m, boost=boost, missing=True)]
    f = z < m * .8; e = np.abs(p[2] - flat).max(-1) * 255; print(n, l, mod, "finite", all(np.isfinite(x).all() for x in p), "| in front of focus %.0f %%, differs from the sharp picture by more than 40 levels: %d pixels of %d, base %d" % (100 * f.mean(), (e[f] > 40).sum(), f.sum(), (np.abs(p[1] - flat).max(-1)[f] * 255 > 40).sum()), "| darker than 2 levels where the scene is above 40:", int(((p[2].max(-1) * 255 < 2) & (s.max(-1) * 255 > 40)).sum()), flush=True)
    for t, x in zip(("with", "base_missing", "missing"), p): Image.fromarray(pair.shown(x)).save(O / f"miss_{len(rows)}_{t}.png")
    rows.append(np.hstack([pair.shown(x)[::2, ::2] for x in p]))
Image.fromarray(np.vstack(rows[:3])).save(O / "missing_a.png"); Image.fromarray(np.vstack(rows[3:])).save(O / "missing_b.png")
