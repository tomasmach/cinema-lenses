"""flares_sheet.py [CONTROL...]: every flare control at three values on candles, torch, window and sun, rendered at 3440x1440. One sheet for each control in renders/sheet; reports how much the picture changes between the values."""
from flares import *
f = lambda n, vals, **more: [(f"{n} {v}", dict(flare={n: v, **more})) for v in vals]
C = dict(look=[("look Subtle Arcana", dict(look=1)), ("look Star Trek", dict(look=4, flare=dict(torch=90))), ("look Warm candles", dict(look=2))], look2=[("look From lens", {}), ("look Old glass", dict(look=4, flare=dict(torch=80, torchX=115, torchY=-80))), ("look Sci-fi blue", dict(look=5))],
    intensity=[(f"intensity {v}", dict(flareGain=v)) for v in (0, 100, 200)], softness=f("softness", (0, 50, 100)), colour=[(f"colour {n}", dict(set=dict(flareColor=c))) for n, c in (("blue", 1), ("amber", 2), ("cyan", 15))],
    sensitivity=f("sensitivity", (0, 50, 100)), streak=f("streak", (0, 100, 200)), length=[(f"streak length {v}", dict(flareLength=v)) for v in (0, 100, 200)], side=f("side", (0, 100, 200)), ghosts=f("ghosts", (0, 100, 200)), ghostShift=f("ghostShift", (-100, 0, 100)),
    flareX=f("flareX", (-50, 0, 50)), flareY=f("flareY", (-50, 0, 50)), streakTurn=f("streakTurn", (-45, 0, 90)), glow=f("glow", (0, 100, 200)), torch=f("torch", (0, 100, 200)),
    torchTint=[(f"flashlight {n}", dict(flare=dict(torch=100, torchTint=c))) for n, c in (("white", 1), ("candle", 3), ("cyan", 5))], torchX=f("torchX", (-112, 0, 112), torch=100), torchY=f("torchY", (-110, 0, 110), torch=100))
if __name__ == "__main__":
    B = Bench(tag="sheet"); S = {n: B.load(*scene(n, (3440, 1440))) for n in SCENES}
    for c in sys.argv[1:] or C:
        rows = []; diff = []
        for n in SCENES:
            P = [B.shot(*S[n], **m) for _, m in C[c]]; rows.append([tile(p, f"{n}: {t}", 1146) for p, (t, _) in zip(P, C[c])]); diff.append(f"{n} {np.abs(P[0].astype(int) - P[1]).mean():.2f}/{np.abs(P[2].astype(int) - P[1]).mean():.2f}")
        sheet(rows, O / f"sheet/{c}.png"); print("   mean change of the outer values against the middle one, of 255:", " ".join(diff), flush=True)
