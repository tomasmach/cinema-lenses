"""check_sheet.py: swirl 0, 100, 200, 300 for every lens on the captured scenes, one sheet per scene and format"""
import sys, numpy as np, engine_run as er, pair, gen
from batch_util import label
from PIL import Image
O = er.ROOT / "renders/check"; O.mkdir(parents=True, exist_ok=True); V = er.Device(); X = pair.engines(V, "sheet")[1]
for w, h, scenes in ((1920, 1080, ("B08_flowers", "B12_candle", "A11_depth", "B04_stable")), (3440, 1440, ("B08_flowers", "B12_candle"))):
    for n in scenes:
        S, D = pair.upload(V, *pair.load(n, w, h)); rows = []
        for l in gen.IDS:
            row = []
            for v in (0, 100, 200, 300):
                p = pair.render(X, S, D, l, dict(swirl=v), pair.FOCUS[n]); assert np.isfinite(p).all(); p = Image.fromarray(pair.shown(p)); p.save(O / f"swirl_{n}_{l}_{w}_{v}.png"); row.append(np.asarray(label(p.resize((960, 960 * h // w), 3), f"{l} {v}")))
            rows.append(np.hstack(row))
        Image.fromarray(np.vstack(rows)).resize((1920 * 2, 960 * h // w * 5), 3).save(O / f"swirl_{n}_{w}.png")
