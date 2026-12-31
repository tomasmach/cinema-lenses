"""check_cost.py WIDTH HEIGHT ROUNDS [--moving|--game|--mod slider=value] NAME=HLSL_DIR ...: GPU milliseconds per pass, lowest of alternating runs. A folder with 'base' in its name takes the codes of base."""
import sys, pathlib, numpy as np, engine_run as er, pair, gen
a = [x for x in sys.argv[1:] if not x.startswith("--")]; w, h, rounds = map(int, a[:3]); kind = dict(moving="--moving" in sys.argv, game="--game" in sys.argv); mod = {x[6:].split("=")[0]: int(x.split("=")[-1]) for x in sys.argv if x.startswith("--mod:")}
if kind["game"]: mod["distortion"] = 0
V = er.Device(); X = {t.split("=")[0]: (er.Engine(V, pathlib.Path(t.split("=")[1]).resolve(), "cost_" + t.split("=")[0]), pair.base if "base" in t else gen) for t in a[3:]}; total = {}
C = (("A11_depth", "arcana45", 8), ("B04_stable", "arcana75", 4.8), ("B22_pair", "arcana45", 1.9), ("B12_candle", "arcana75", 1.3), ("B08_flowers", "arcana75", 1.2), ("A11_depth", "helios44", 2.8))
for n, l, m in C:
    S, D = pair.upload(V, *pair.load(n, w, h)); best = {k: {} for k in X}
    for _ in range(rounds):
        for k, (E, G) in X.items():
            f0, f1, code = pair.constants(G, l, mod, m, w, h, **kind); E.times = {}; t = E.dof(S, D, f0, f1)
            if kind["game"]: E.screen(t, code)
            for p, v in E.times.items(): best[k][p] = min(best[k].get(p, 1e9), v)
    for k, b in best.items():
        for p, v in b.items(): total.setdefault(k, {}).setdefault(p, []).append(v)
        print(f"{n:11s} {l:9s} {k:10s} {sum(b.values()):6.2f}  " + " ".join(f"{p} {v:.2f}" for p, v in b.items()), flush=True)
for k, b in total.items(): print(f"AVERAGE {w} {k:10s} {sum(np.mean(v) for v in b.values()):6.2f}  " + " ".join(f"{p} {np.mean(v):.2f}" for p, v in b.items()))
