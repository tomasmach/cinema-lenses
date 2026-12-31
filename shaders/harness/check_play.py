"""check_play.py: playing with default sliders against base, bit by bit, and the lens switched off."""
import numpy as np, engine_run as er, pair, gen
V = er.Device(); B, N = pair.engines(V, "play"); worst = 0
for w, h in ((1920, 1080), (3440, 1440)):
    for n, m in pair.FOCUS.items():
        S, D = pair.upload(V, *pair.load(n, w, h))
        for l in gen.IDS:
            for metres in (m, 12) if w == 1920 else (m,):
                a, b = (pair.render(X, S, D, l, dict(distortion=0), metres, game=True, whole=True) for X in (B, N)); d = np.abs(a - b).max(-1); worst = max(worst, d.max())
                if d.max() > 0: print(w, n, l, metres, "different pixels", int((d > 0).sum()), "largest in levels %.2f" % (d.max() * 255), flush=True)
    for f0, f1 in (((.1, -.3, .05, 0), (.4, 6, 0, 1.5)), ((0.01, -.02, .3, .4), (.4, 6, 0, .9))):
        a, b = (X[0].v.read(X[0].dof(S, D, f0, f1)) for X in (B, N)); print("lens off identical", np.array_equal(a, b, equal_nan=True), np.array_equal(*(X[0].v.read(X[0].screen(S, 0)) for X in (B, N)), equal_nan=True))
print("largest difference", worst)
