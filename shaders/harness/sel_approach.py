"""approach.py OUT HLSL_DIR[,HLSL_DIR] SCENES [lens] [photo|game] [steps] [save]: walks up to a lamp by enlarging a capture around it, depth divided by the same factor. Prints the strongest lamp and the light of the flares."""
import sys, pathlib, numpy as np
from PIL import Image, ImageFilter
import engine_run as er, gen, real
from batch_util import label
W = er.DATA / "captures/lamps"
S_ = dict(
 torch=("scout_shots_A9_fire_2_nolens.png", 1350, 330), farch=("scout_shots_A8_source_2_nolens.png", 355, 560), torch2=("climb_r08_fire__none.png", 1435, 420), hall=("scout_previews_B02_knight_nolens.jpg", 1205, 215),
 candle=("d:B12_candle", 764, 112), candle2=("d:B12_candle", 670, 190), desk=("scout_previews_B09_desk_nolens.jpg", 772, 505), chand=("scout_previews_B10_council_nolens.jpg", 1125, 215), street=("scout_previews_A3a_torch_nolens.jpg", 645 * 4 - 1920, 460),
 window=("scout_previews_B12_candle_nolens.jpg", 1528, 205), lantern=("scout_previews_B16_lantern_nolens.jpg", 520, 455), door=("scout_previews_B06_forge_nolens.jpg", 1560, 700), stable=("d:B04_stable", 1200, 300),
 wall=("climb_r08_wall__none.png", 1000, 500), whitewall=("climb_r08_portrait__none.png", 60, 160), armour=("d:A11_depth", 1160, 620), helmet=("climb_r08_swirl__none.png", 960, 200), sky=("d:A11_depth", 1600, 150), fog=("scout_previews_B01_skyline_nolens.jpg", 400, 300),
 litwall=("d:B12_candle", 560, 220), ground=("d:B04_stable", 700, 950), flowers=("d:B08_flowers", 60, 60), rim=("climb_r08_lights__none.png", 1650, 500), market=("scout_previews_B03_market_nolens.jpg", 200, 150), nightarm=("scout_previews_B02_knight_nolens.jpg", 900, 700),
 sun=("climb_r08_sky__none.png", 1250, 320), sunlow=("scout_previews_B20_pines_nolens.jpg", 1010, 420))
def load(name):
    f, x, y = S_[name]
    if f[:2] == "d:": z, *_ = real.depth(f[2:]); return real.scene(f[2:]), z, x, y
    a = np.asarray(Image.open(W / f).convert("RGB"), np.float32) / 255
    z = np.full(a.shape[:2], 8, np.float32)
    if name.startswith("sun") or name in ("fog",): z[a.min(-1) > .5] = 60000
    return a, z, x, y
def near(a, z, x, y, k, size=(1920, 1080)):
    h, w = a.shape[:2]; W2, H2 = size; ch, cw = h / k, h / k * W2 / H2
    if cw > w: ch, cw = ch * w / cw, w
    x0, y0 = np.clip(x - x / w * cw, 0, w - cw), np.clip(y - y / h * ch, 0, h - ch); im = Image.fromarray((a * 255 + .5).astype(np.uint8))
    box = (x0, y0, x0 + cw, y0 + ch); s = 1
    while cw * s * 2 < W2:
        s *= 2; im = im.crop((int(box[0]) - 2, int(box[1]) - 2, int(box[2]) + 3, int(box[3]) + 3)) if s == 2 else im
        if s == 2: box = (box[0] - int(box[0]) + 2, box[1] - int(box[1]) + 2, box[2] - int(box[0]) + 2, box[3] - int(box[1]) + 2)
        im = im.resize((im.width * 2, im.height * 2), 3).filter(ImageFilter.UnsharpMask(2, 110, 0)); box = tuple(v * 2 for v in box)
    im = im.resize(size, 3, box=box); zz = Image.fromarray(z).resize(size, 0, box=(x0, y0, x0 + cw, y0 + ch))
    return np.asarray(im, np.float32) / 255, np.maximum(np.asarray(zz) / k, .13)
def lamps(E, game):
    t = E.v.read(E.layers["smooth"][0] if not game else E.layers["gather"][0])[:2, :20]; o = []
    for i in range(20):
        a, b = t[0, i], t[1, i]
        if a[3] > .02:
            s = max(a[:3].max(), 1); o.append((a[3], b[0] + .5, b[1] + .5, b[3], np.floor(b[2]) / 7, s - 1, a[2] / s, (b[2] % 1) / 10))
    return o
def shot(E, a, z, lens, game=False, gain=100, metres=None, stop=2.1, **mods):
    S, D = E.v.upload(a), E.v.upload(np.repeat(z[..., None], 4, -1), er.F32); f = real.GL[lens] / 1000; focus = dict(metres=metres or 3, stop=stop, **(dict(game=True) if game else {}))
    return er.picture(E, S, D, gen.IDS.index(lens) + 1, dict(flareGain=gain, **mods), f * f / (stop * .024), focus)
if __name__ == "__main__":
    O = pathlib.Path(sys.argv[1]); O.mkdir(parents=True, exist_ok=True); V = er.Device(); T = sys.argv[2].split(","); Es = [er.Engine(V, pathlib.Path(t).resolve(), f"ap{pathlib.Path(t).resolve().parent.name}{i}") for i, t in enumerate(T)]
    lens = sys.argv[4] if len(sys.argv) > 4 else "arcana45"; game = len(sys.argv) > 5 and sys.argv[5] == "game"; steps = [float(v) for v in (sys.argv[6] if len(sys.argv) > 6 else "1,1.5,2,3,4,6,8,12").split(",")]; save = len(sys.argv) > 7
    for n in sys.argv[3].split(","):
        src = load(n); rows = []
        for k in steps:
            a, z = near(*src, k); row = []
            for i, E in enumerate(Es):
                p0 = shot(E, a, z, lens, game, 0).astype(float); p = shot(E, a, z, lens, game).astype(np.uint8); d = np.maximum(p - p0, 0).mean(-1); L = lamps(E, game)
                print(f"{n:9} {k:5} {'ab'[i]} mean {d.mean():6.2f} p99 {np.percentile(d, 99):5.0f} n {len(L):2}", " | ".join("s%.2f @%.2f,%.2f size%.3f fl%.1f pw%.2f b%.2f bl%.3f" % l for l in L[:3])); row.append(p)
            rows.append(np.vstack(row))
        if save:
            r = [np.asarray(label(Image.fromarray(p).resize((640, 360 * len(Es)), 1), f"{n} {k:g}x")) for p, k in zip(rows, steps)]; c = 4
            while len(r) % c: r.append(np.zeros_like(r[0]))
            Image.fromarray(np.vstack([np.hstack(r[i:i + c]) for i in range(0, len(r), c)])).save(O / f"{n}_{lens}_{'game' if game else 'photo'}.png")
