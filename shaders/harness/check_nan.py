"""check_nan.py COUNT: random lenses, sliders, focus, formats and qualities; every value must be finite and not negative"""
import sys, random, numpy as np, engine_run as er, pair, gen
random.seed(11); V = er.Device(); X = pair.engines(V, "nan")[1]; bad = 0; T = {}
def tex(n, w, h):
    if (n, w) not in T:
        if n == "black": s, z = np.zeros((h, w, 3), np.float32), np.full((h, w), 1e5, np.float32); s[h // 2, w // 2] = 1; z[:, :w // 3] = 0
        elif n == "white": s, z = np.ones((h, w, 3), np.float32), np.full((h, w), .3, np.float32); z[h // 2:] = 1e5
        else: s, z = pair.load(n, w, h)
        T[n, w] = pair.upload(V, s, z)
    return T[n, w]
pick = lambda hi: random.choice((0, 100, 200, hi, random.uniform(0, hi)))
for i in range(int(sys.argv[1])):
    w, h = random.choice(((960, 540), (1290, 540))); n = random.choice([*pair.FOCUS, "black", "white"]); l = random.choice(gen.IDS); q = random.choice(({}, {}, dict(moving=True), dict(game=True)))
    mod = dict(squeeze=pick(300), swirl=pick(300), chroma=pick(200), distortion=0 if q.get("game") else pick(200), vignette=pick(200), flareGain=pick(200), edge=random.choice((-1, 0, 1, random.uniform(-1, 1))), set=dict(highlight=random.choice((0, .5, 1)), shape=random.choice((0, 0, 1, 2, 3)), curvature=random.choice((0, 1, 1))))
    mod |= dict(flareLength=pick(200), look=random.randrange(len(gen.LOOKS)), flare={s: random.choice((lo, hi, random.uniform(lo, hi))) for s, lo, hi, *_ in gen.FLARE if random.random() < .5}, picture=dict(exposure=random.uniform(-4, 5), contrast=random.uniform(-.2, 2.5), balance=random.uniform(-1, 1)) if random.random() < .5 else {})
    k = dict(boost=random.choice((.1, 1, 2, 8)), missing=random.random() < .3, stop=random.choice((1.3, 2.1, 16)), through=random.random() < .8, whole=random.random() < .3, **q); m = 10 ** random.uniform(-.7, 2.3)
    a = pair.render(X, *tex(n, w, h), l, mod, m, **k); layers = [V.read(t) for t in (X[0].layers["near"], X[0].layers["far"], *X[0].layers["gather"][:2], *X[0].layers["smooth"][:2])]
    if not (np.isfinite(a).all() and a.min() >= -1.01 / 255 and all(np.isfinite(x).all() for x in layers)): bad += 1; print("BAD", n, l, mod, m, k, "finite", np.isfinite(a).all(), a.min(), [np.isfinite(x).all() for x in layers], flush=True)
print("pictures", sys.argv[1], "bad", bad)
