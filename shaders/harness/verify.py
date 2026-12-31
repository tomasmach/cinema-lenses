"""verify.py prepare SCENE KIND SCALE, or verify.py run BUILD,BUILD SCENE:KIND:SCALE LENS:STOP:QUALITY:SQUEEZE:SWIRL ...: independent check that nothing blinks.
The depth is shifted by the R2 sequence. KIND: still, pan (0.13 pixels per picture) or wind (leaves bend by up to 1.5 pixels). prepare writes the pictures to renders/verify/cache.
Prints the share of points in percent that jump by more than 4 and 8 levels and back within one picture, and the mean of the depth-free part."""
import sys, gc, numpy as np, engine_run as er, blink, gen
from scipy import ndimage as nd
from PIL import Image
O = er.ROOT / "renders/verify"; C = O / "cache"; C.mkdir(parents=True, exist_ok=True); COUNT = 16
G2 = 1.32471795724474602596; SHIFT = [((.5 + i / G2) % 1 - .5, (.5 + i / G2 ** 2) % 1 - .5) for i in range(1, COUNT + 1)]
WINDOW = dict(TREE=(150, 0, 960, 540), TREE2=(480, 0, 960, 540), trees=(0, 0, 960, 540)); METRES = dict(TREE=4, TREE2=4, trees=4, leaves=4, B08_flowers=1.2, B12_candle=1.3, B04_stable=2.5, A11_depth=2.8, B22_pair=1.9)
def fine(name):
    """Linear light and depth at four times the output, cut to a window."""
    if name.endswith("_wide"): name = name[:-5]; win = None
    else: win = WINDOW.get(name)
    s = blink.Scene(name); k = s.z.shape[0] // s.h; x, y, w, h = win or (0, 0, s.w, s.h); w, h = min(w, s.w - x), min(h, s.h - y); z = s.z[y * k:(y + h) * k, x * k:(x + w) * k].astype(np.float32)
    if name == "leaves": c = s.still[y:y + h, x:x + w] ** 2.2; r = k
    else: a = blink.trees.make()[2] if name == "trees" else blink.real.scene(name); r = k // 2; c = np.asarray(a[2 * y:2 * (y + h), 2 * x:2 * (x + w)], np.float32) ** 2.2
    return c, r, z, k, w, h
def prepare(name, kind, scale):
    c, r, z, k, w, h = fine(name); H, W = z.shape; dw, dh = int(w * scale) // 2 * 2, int(h * scale) // 2 * 2; still, zs = [], []; far = nd.gaussian_filter((z[::8, ::8] < 300).astype(np.float32), 1)
    for i in range(COUNT):
        dx, dy = SHIFT[i]
        if kind == "pan": off = np.full((H, W), .13 * i * k, np.float32)
        elif kind == "wind":
            yy, xx = np.mgrid[0:H:8, 0:W:8].astype(np.float32) / k; b = 1.5 * k * np.sin(2 * np.pi * i / 40 + xx / 53 + yy / 70) * np.sin(yy / 31 + 1.3 * np.sin(xx / 47)) * far; off = np.asarray(Image.fromarray(b.astype(np.float32)).resize((W, H), 1))
        else: off = np.zeros((H, W), np.float32)
        if kind != "still" or not still:
            m = k // r if k > r else 1; o = off[::r, ::r] / r; ch, cw = c.shape[:2]; at = np.clip(np.arange(cw, dtype=np.float32)[None] + o, 0, cw - 1.001); lo = at.astype(np.int32); f = (at - lo)[..., None]; rows = np.arange(ch)[:, None]; a = c[rows, lo] * (1 - f) + c[rows, lo + 1] * f; n = ch // h
            still.append((a.reshape(h, n, w, n, 3).mean((1, 3)) ** (1 / 2.2)).astype(np.float16))
        x = np.clip(((np.arange(dw) + .5 + dx) / dw * W).astype(int), 0, W - 1); y = np.clip(((np.arange(dh) + .5 + dy) / dh * H).astype(int), 0, H - 1)
        zs.append(z[y[:, None], np.clip(np.round(x[None] + off[y[:, None], x[None]]).astype(int), 0, W - 1)])
    np.savez(C / f"{name}_{kind}_{scale}.npz", still=np.stack(still), z=np.stack(zs), at=np.array([(dx / dw, dy / dh) for dx, dy in SHIFT]))
def constants(G, lens, metres, stop, quality, w, h, mods):
    if G is None: import measure; return measure.game_constants(metres)
    f = blink.real.GL[lens] / 1000; return [tuple(map(float, x)) for x in er.engine_constants(*G.codes(gen.IDS.index(lens) + 1, dict(distortion=0, flareGain=0, chroma=0) | mods, f * f / (stop * .024), dict(metres=metres, stop=stop, game=quality == "play", moving=quality == "moving"), w / h))]
def show(V, EG, T, D, const, at): return np.clip(V.read(EG[0].dof(T, D, *const, offset=at))[..., :3], 0, 1)
def light(a): return np.floor(a @ blink.LUMA * 255 + .5).astype(np.int16)
def jumps(g, circle):
    a, b = (g - np.roll(g, 1, 0), g - np.roll(g, -1, 0)) if circle else (g[1:-1] - g[:-2], g[1:-1] - g[2:]); return (np.sign(a) == np.sign(b)) * np.minimum(abs(a), abs(b))
if __name__ == "__main__":
    if sys.argv[1] == "prepare": prepare(sys.argv[2], sys.argv[3], float(sys.argv[4])); sys.exit()
    V = er.Device(); B = {b: blink.load(V, b) for b in sys.argv[2].split(",")}; name, kind, scale = sys.argv[3].split(":"); scale = float(scale); known = scale < 1; A = np.load(C / f"{name}_{kind}_{scale}.npz"); still, z, at = A["still"], A["z"], A["at"]; n = len(z); h, w = still.shape[1:3]
    T = [V.upload(s.astype(np.float32)) for s in still]; D = [V.upload(np.repeat(a[..., None], 4, -1), er.F32) for a in z]; tot = {}; kept = {}
    for job in sys.argv[4:]:
        lens, stop, q, sq, sw = job.split(":"); line = f"{name:10s}{kind:6s}{scale:4.2f} {lens:10s}T{stop} {q:6s} sq{sq:3s} sw{sw:3s}"
        for b, EG in B.items():
            if EG[1] is None and b in kept: r = kept[b]
            else:
                k = constants(EG[1], lens, METRES[name.replace("_wide", "")], float(stop), q, w, h, dict(squeeze=int(sq), swirl=int(sw))); g = np.stack([light(show(V, EG, T[i % len(T)], D[i], k, tuple(at[i]) if known else None)) for i in range(n)]); j = jumps(g, kind == "still"); r = kept[b] = (100 * (j > 4).mean(), 100 * (j > 8).mean())
            tot.setdefault((q, b), []).append(r); line += f" | {b[-6:]} {r[0]:6.3f} {r[1]:6.3f}"
        print(line, flush=True); gc.collect()
    for (q, b), v in tot.items(): print("AVERAGE", name, kind, scale, q, b[-6:], np.mean(v, 0).round(3), "worst", np.max(v, 0).round(3))
