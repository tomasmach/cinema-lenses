"""exposure.py [SCENES] [what] [blind]: turns one slider of the photo mode over captured scenes and lists the lamps that drive the flares at every step. what: exposure, contrast, saturation, balance or grid. blind = the script does not send the sliders."""
import sys, numpy as np
from PIL import Image
import flares as fl, real, gen
from grade import grade
DAY = ("TREE", "TREE2", "A11_depth", "B08_flowers", "B04_stable"); LIT = ("candles", "torch", "window", "sun", "woman", "B12_candle", "B22_pair")
def picture(n, size=(1720, 720)):
    if n in fl.SCENES or n == "woman" or not (real.D_ / f"{n}_scene.png").exists(): return fl.scene(n, size)
    a, (z, *_) = real.scene(n), real.depth(n); h, w = z.shape; k = min(1, size[0] / w)
    return np.asarray(Image.fromarray((a * 255 + .5).astype(np.uint8)).resize((round(w * k), round(h * k)), 1), np.float32) / 255, np.asarray(Image.fromarray(z).resize((round(w * k), round(h * k)), 0))
STEPS = dict(exposure=np.arange(-4, 3.01, .5), contrast=(-.2, 0, .25, .5, .75, 1, 1.5, 2, 2.5), saturation=(0, .25, .5, .75, 1, 1.25, 1.5, 1.75, 2), balance=(-1, -.75, -.5, -.25, 0, .25, .5, .75, 1))
def look(B, a, z, sent=True, core=1., lens="arcana45", **g):
    """The graded picture through the lens: finished picture, lamps, and the light the flares add."""
    d = grade(a, core=core, **g); S, D = B.load(d, z); pic = dict(exposure=g.get("exposure", 0), contrast=g.get("contrast", .5), balance=g.get("balance", 0)) if sent else {}
    p = B.shot(S, D, lens, picture=pic); L = [l for l in fl.lamps(B.E) if l["level"] * l["share"] > .003]; q = B.shot(S, D, lens, picture=pic, flareGain=0)
    return p, L, float((p.astype(float) - q).mean()), q
if __name__ == "__main__":
    B = fl.Bench(); names = sys.argv[1].split(",") if len(sys.argv) > 1 and sys.argv[1] != "all" else DAY + LIT; what = sys.argv[2] if len(sys.argv) > 2 else "exposure"
    for n in names:
        a, z = picture(n)
        for core in (1., 8.):
            for v in STEPS[what]:
                p, L, add, _ = look(B, a, z, "blind" not in sys.argv, core, **{what: float(v)})
                print(f"{n:12} core {core:.0f} {what} {v:5.2f} lamps {len(L):2} flare {add:6.3f} day {B.V.read(B.E.layers['smooth'][0])[0, 20, 2]:.2f} |", " ".join(f"{l['level']:.2f}/{l['share']:.2f}@{l['x']:.2f},{l['y']:.2f}" for l in L[:5]), flush=True)
