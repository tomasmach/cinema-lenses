"""speed.py NAME=HLSL_DIR[::REGEX=>TEXT] ... [--flares: with flares and halation at 100, which a new photo has switched off] [--moving] [--scene: frozen by F3] [--small] [--save FOLDER]: milliseconds of a photo per pass and how far its picture is from the released one of pair.py, in levels of 255.
Alternating runs, the lowest of twelve counts. For milliseconds start it with run.sh --direct, for the difference without. --save writes the pictures and, side by side, the place that differs most."""
import sys, pathlib, numpy as np, engine_run as er, pair, gen
from PIL import Image
args = sys.argv[1:]; flags = {a for a in args if a.startswith("--")}; out = pathlib.Path(args[args.index("--save") + 1]) if "--save" in args else None
V = er.Device(); w, h = (1920, 1080) if "--small" in flags else (3440, 1440); mod = dict(flareGain=0, flare=dict(halation=0)) if "--flares" not in flags else {}
def build(a): name, rest = a.split("=", 1); at, *changes = rest.split("::"); return name, er.Engine(V, pathlib.Path(at).resolve(), "speed_" + name, [x.split("=>") for x in changes])
X = dict(released=er.Engine(V, pair.BASE, "speed_released")) | dict(build(a) for a in args if "=" in a)
CASES = (("A11_depth", "arcana45", 8), ("B04_stable", "arcana75", 4.8), ("B22_pair", "arcana45", 1.9), ("B12_candle", "arcana75", 1.3), ("B08_flowers", "arcana75", 1.2), ("TREE", "arcana45", 6), ("night", "arcana45", 3), ("A11_depth", "helios44", 2.8), ("B22_pair", "petzval85", 1.9)); mean = {k: [] for k in X}
if out: out.mkdir(parents=True, exist_ok=True)
for n, l, m in CASES:
    S, D = pair.upload(V, *pair.load(n, w, h)); f0, f1, _ = pair.constants(gen, l, mod, m, w, h, moving="--moving" in flags, scene="--scene" in flags, boost=.12 if "--scene" in flags else 1); best = {k: {} for k in X}; shown = {}
    for turn in range(7 if "--quick" in flags else 12):
        for k, E in X.items():
            E.times = None; E.dof(S, D, f0, f1)  # keeps the clock of the card up
            E.times = {}; t = E.dof(S, D, f0, f1)
            for p, v in E.times.items(): best[k][p] = min(best[k].get(p, 1e9), v)
            if not turn: shown[k] = np.clip(V.read(t)[..., :3], 0, 1) * 255
    for k, b in best.items():
        d = np.abs(shown[k] - shown["released"]).max(-1); mean[k].append(list(b.values())); y, x = np.unravel_index(np.argmax(np.add.reduceat(np.add.reduceat(np.minimum(d, 20) * (d > 1.5), np.arange(0, h, 40), 0), np.arange(0, w, 40), 1)), (-(-h // 40), -(-w // 40)))
        print(f"{n:11s} {l:9s} {k:9s} {sum(b.values()):6.2f} ms  " + " ".join(f"{p} {v:.2f}" for p, v in b.items()) + f" | mean {d.mean():.3f} max {d.max():.0f} over 2: {100 * (d > 2).mean():.3f} % over 8: {100 * (d > 8).mean():.4f} % at {x * 40},{y * 40}", flush=True)
        if out and k != "released":
            at = [min(max(c * 40 - s // 2, 0), q - s) for c, s, q in ((x, 480, w), (y, 480, h))]; cut = [Image.fromarray((a + .5).astype(np.uint8)[at[1]:at[1] + 480, at[0]:at[0] + 480]) for a in (shown["released"], shown[k])]; both = Image.new("RGB", (970, 480), "white"); both.paste(cut[0], (0, 0)); both.paste(cut[1], (490, 0)); both.save(out / f"{n}_{l}_{k}_worst.png")
            Image.fromarray((shown[k] + .5).astype(np.uint8)).save(out / f"{n}_{l}_{k}.png")
for k, v in mean.items(): a = np.mean(v, 0); print(f"AVERAGE {k:9s} {a.sum():6.2f} ms, {100 - 100 * a.sum() / np.sum(np.mean(mean['released'], 0)):.1f} % less  " + " ".join(f"{p} {x:.2f}" for p, x in zip(best[k], a)))
