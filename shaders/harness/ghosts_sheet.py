"""ghosts_sheet.py KIND OUT [SIZE]: the ghost sliders on a torch, a high window and the sun. KIND: sets, variation, sliders, looks, halation, streaks, switch."""
import sys, pathlib, numpy as np
from flares import *
SCENES |= dict(torchhigh=("torch", (1.25, .4, .42)), windowhigh=("window_27.0", (1.0, .5, .75)))
if __name__ == "__main__":
    B = Bench(); kind = sys.argv[1]; size = tuple(map(int, sys.argv[3].split("x"))) if len(sys.argv) > 3 else (1720, 720); f = lambda **k: dict(flare=k)
    K = dict(sets=[(f"set {i}", f(ghostSet=i)) for i in range(1, 9)], variation=[(f"variation {v}", f(variation=v)) for v in (0, 50, 100, 150, 200)], looks=[(n, dict(look=i)) for i, n in enumerate(gen.LOOK_IDS)],
             sliders=[(f"{n} {v}", f(**{n: v})) for n, vs in (("ghostSize", (0, 100, 200)), ("ghostSharp", (0, 50, 100)), ("ghostBlur", (0, 50, 100)), ("ghosts", (0, 100, 200))) for v in vs],
             halation=[(f"halation {v}", f(halation=v)) for v in (0, 100, 200)], streaks=[(f"{n} {v}", f(**{n: v})) for n, vs in (("streakSize", (0, 100, 200)), ("softness", (0, 50, 100))) for v in vs], switch=[("on", {}), ("off", dict(flareGain=0))])[kind]
    names = sys.argv[4].split(",") if len(sys.argv) > 4 else ("torchhigh", "windowhigh"); S = {n: B.load(*scene(n, size)) for n in names}; per = 3 if kind in ("sliders", "streaks", "halation") else 2; rows = []
    for n in names:
        c = [tile(B.shot(*S[n], **m), f"{n}: {t}") for t, m in K]
        while len(c) % per: c.append(np.zeros_like(c[0]))
        rows += [c[i:i + per] for i in range(0, len(c), per)]
    sheet(rows, pathlib.Path(sys.argv[2]))
