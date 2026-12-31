"""blink.py BUILD,BUILD JOB ...: how much a still scene blinks when only the depth moves by parts of a pixel, as with TAA and DLSS.
BUILD is a folder with compiled hlsl, base (the untouched build), next (this one) or stock (the game's own blur). JOB is scene:lens:metres:stop:quality:scale; quality photo, moving or play,
scale 1 (TAA, offset unknown), 0.67 or 0.58 (DLSS, offset known). Prints what fl.py prints for the film: share of points that jump by more than 4 and 8 levels and back within one picture.
Scenes are at half the size of the capture, so every pixel holds leaves finer than itself: the colour is their mean, the depth one of them. --save writes pictures and a map."""
import sys, pathlib, numpy as np
from PIL import Image, ImageFilter
import engine_run as er, gen, real, trees, pair
real.GL["petzval85"] = 85
O = er.ROOT / "renders/blink"; O.mkdir(parents=True, exist_ok=True); SS = 4; FRAMES = 16; LUMA = np.array([.299, .587, .114], np.float32)
STOCK = er.DATA / "stock/hlsl"
CROPS = dict(TREE=(180, 10, 660, 480), TREE2=(480, 20, 760, 480), trees=(0, 0, 560, 480), B08_flowers=(20, 20, 920, 500), B12_candle=(20, 20, 920, 500), A11_depth=(20, 20, 920, 500), leaves=(20, 20, 920, 500))
def halton(i, b):
    f, r = 1, 0
    while i: f /= b; r += f * (i % b); i //= b
    return r
JITTER = [(halton(i, 2) - .5, halton(i, 3) - .5) for i in range(1, FRAMES + 1)]
def leaves():
    """Twigs, round leaves and holes of 0.3 to 3 pixels before a clouded sky, at eight times the size of the picture."""
    f = O / "leaves.npz"
    if f.exists(): a = np.load(f); return a["scene"], a["depth"]
    from scipy import ndimage as nd
    s, w, h = 4, 960, 540; R = np.random.default_rng(11); H_, W_ = h * s, w * s; yy, xx = np.mgrid[0:H_, 0:W_].astype(np.float32) / s
    def noise(g): n = nd.zoom(nd.gaussian_filter(R.standard_normal((int(H_ / g) + 8, int(W_ / g) + 8), np.float32), 1), g, order=1)[:H_, :W_]; return n / n.std()
    cloud = np.clip(.5 + .4 * noise(260), 0, 1)[..., None]; color = np.array([.55, .68, .9], np.float32) * (1 - cloud) + cloud * np.array([.93, .93, .95], np.float32); depth = np.full((H_, W_), 8000, np.float32)
    for m, cx, density in ((34, 700, .5), (26, 260, .8), (19, 480, .25)):
        fine = noise(2.2 * 20 / m + 1.4) * .9 + noise(6 * 20 / m) * .7; crown = density - ((xx - cx) / 330) ** 2 - ((yy - 200) / 330) ** 2 * .8 + .35 * noise(130); on = fine < crown * 2.2 - .4
        for i in range(60): a = R.uniform(-.5, .5); x0 = cx + R.uniform(-260, 260); on |= np.abs(xx - x0 - a * (yy - 200) - 6 * np.sin(yy / 40 + i)) < R.uniform(.2, .9)
        color[on] = (np.array([.17, .24, .1], np.float32) * (1 + .35 * np.clip(noise(5), -1.5, 2.5))[..., None])[on]; depth[on] = m
    scene = (color ** 2.2).reshape(h, s, w, s, 3).mean((1, 3)) ** (1 / 2.2); np.savez(f, scene=scene.astype(np.float32), depth=depth.astype(np.float16)); return scene, depth
class Scene:
    def __init__(self, name):
        if name == "leaves": self.still, self.z = leaves(); self.h, self.w = self.still.shape[:2]; return
        a, z = trees.make()[2:] if name == "trees" else (real.scene(name), real.depth(name)[0]); h, w = z.shape; h, w = h // 2 * 2, w // 2 * 2; a = a[:h, :w]
        self.w, self.h = w // 2, h // 2; self.still = ((a ** 2.2).reshape(h // 2, 2, w // 2, 2, 3).mean((1, 3)) ** (1 / 2.2)).astype(np.float32)
        self.z = 2 ** np.asarray(Image.fromarray(np.log2(z[:h, :w])).resize((w * 2, h * 2), 0).filter(ImageFilter.MedianFilter(3)), np.float32)
    def depth(self, dx, dy, scale=1.):
        w, h = (int(n * scale) // 2 * 2 for n in (self.w, self.h)); H, W = self.z.shape
        x = np.clip(((np.arange(w) + .5 + dx) / w * W).astype(int), 0, W - 1); y = np.clip(((np.arange(h) + .5 + dy) / h * H).astype(int), 0, H - 1); return self.z[np.ix_(y, x)].astype(np.float32), (dx / w, dy / h)
def frames(V, E, G, S, lens, metres, stop, quality, scale, mods={}, count=FRAMES):
    f = real.GL[lens] / 1000; out = []; T = V.upload(S.still)
    if G is None: import measure; c = measure.game_constants(metres)
    else: c = [tuple(map(float, x)) for x in er.engine_constants(*G.codes(gen.IDS.index(lens) + 1, dict(distortion=0, flareGain=0, chroma=0) | mods, f * f / (stop * .024), dict(metres=metres, stop=stop, game=quality == "play", moving=quality == "moving"), S.w / S.h))]
    for dx, dy in JITTER[:count]:
        z, at = S.depth(dx, dy, scale); out.append(np.clip(V.read(E.dof(T, V.upload(np.repeat(z[..., None], 4, -1), er.F32), *c, offset=at if scale < 1 else None))[..., :3], 0, 1))
    return np.stack(out)
def jumps(F):
    """The measure of fl.py, on the light of eight bit pictures played in a circle."""
    g = np.floor(F @ LUMA * 255 + .5); a, b = g - np.roll(g, 1, 0), g - np.roll(g, -1, 0); return (np.sign(a) == np.sign(b)) * np.minimum(abs(a), abs(b)), g
SETS = dict(photo="TREE:arcana45:4:2.1:photo:1 TREE:arcana75:4:2.1:photo:0.67 TREE:helios44:4:2.1:photo:0.58 TREE2:petzval85:4:2.3:photo:0.67 TREE2:arcana32:3:2.1:photo:0.58 trees:arcana75:4:2.1:photo:0.67 trees:helios44:4:2.1:photo:1 leaves:arcana45:4:2.1:photo:0.58 leaves:petzval85:4:2.3:photo:1 B08_flowers:helios44:1.2:2.1:photo:0.67 B12_candle:arcana75:1.3:2.1:photo:0.67",
            play="TREE:arcana45:4:2.1:play:1 TREE:arcana75:4:2.1:play:0.67 TREE:helios44:4:2.1:play:0.58 TREE2:petzval85:4:2.3:play:0.67 TREE2:arcana32:3:2.1:play:0.58 trees:arcana75:4:2.1:play:0.67 trees:helios44:4:2.1:play:1 leaves:arcana45:4:2.1:play:0.58 leaves:petzval85:4:2.3:play:1 B08_flowers:helios44:1.2:2.1:play:0.67 B12_candle:arcana75:1.3:2.1:play:0.67")
def load(V, name):
    import builds
    if name in builds.OWN: return builds.load(V, name)[name]
    if name == "stock": return er.Engine(V, STOCK, "blink_stock"), None
    if name == "base": return er.Engine(V, pair.BASE, "blink_base"), pair.base
    return er.Engine(V, pair.NEW if name == "next" else pathlib.Path(name).resolve(), "blink_" + name.strip("/").replace("/", "_")[-20:]), gen
if __name__ == "__main__":
    save = "--save" in sys.argv; args = [a for a in sys.argv[1:] if a != "--save"]; V = er.Device(); B = {b: load(V, b) for b in args[0].split(",")}; scenes, total = {}, {}
    for job in " ".join(SETS.get(a, a) for a in args[1:]).split():
        n, lens, m, t, q, s = job.split(":"); S = scenes.get(n) or scenes.setdefault(n, Scene(n)); x, y, w, h = CROPS[n]; line = f"{job:42s}"
        for b, (E, G) in B.items():
            F = frames(V, E, G, S, lens, float(m), float(t), q, float(s))[:, y:y + h, x:x + w]; j, g = jumps(F); r = (100 * (j > 4).mean(), 100 * (j > 8).mean(), g.std(0).mean()); total.setdefault((b, q), []).append(r); line += f" | {b[-12:]} >4 {r[0]:6.3f}% >8 {r[1]:6.3f}% std {r[2]:.3f}"
            if save:
                stem = f"{job.replace(':', '_')}_{b.strip('/').replace('/', '_')[-12:]}"; Image.fromarray((F[0] * 255 + .5).astype(np.uint8)).save(O / f"{stem}_0.png"); Image.fromarray((F.mean(0) * 255 + .5).astype(np.uint8)).save(O / f"{stem}_mean.png"); Image.fromarray(np.clip(g.std(0) * 12, 0, 255).astype(np.uint8)).save(O / f"{stem}_std.png")
        print(line, flush=True)
    for (b, q), r in total.items(): print("AVERAGE", b[-20:], q, np.mean(r, 0).round(3))
