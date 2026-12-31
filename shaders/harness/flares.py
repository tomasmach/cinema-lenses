"""flares.py: helpers for pictures of the finished flares at 21:9. scene() gives colour and depth, Bench renders them with any slider."""
import sys, pathlib, numpy as np
from PIL import Image
import engine_run as er, gen, real, sel_approach as ap
from batch_util import label
PL = er.DATA / "captures/plates"; O = er.ROOT / "renders"
SCENES = dict(candles=("chandelier", None), torch=("torch", (1.0, .46, .30)), window=("window_27.0", None), sun=("sunlow", (1.0, .52, .45)))
def cut(a, z, k, x, y, size):
    h, w = z.shape; r = size[0] / size[1]; ch = min(h / k, w / r); cw = ch * r; x0, y0 = np.clip(x * w - cw / 2, 0, w - cw), np.clip(y * h - ch / 2, 0, h - ch); box = (x0, y0, x0 + cw, y0 + ch)
    return np.asarray(Image.fromarray((a * 255 + .5).astype(np.uint8)).resize(size, 3, box=box), np.float32) / 255, np.asarray(Image.fromarray(z).resize(size, 0, box=box))
def scene(name, size=(1720, 720)):
    f, view = SCENES.get(name, (name, None))
    if (PL / f"{f}.png").exists(): a = np.asarray(Image.open(PL / f"{f}.png").convert("RGB"), np.float32) / 255; z = np.full(a.shape[:2], 4, np.float32)
    else: a, z, *_ = ap.load(f)
    return cut(a, z, *(view or (1, .5, .5)), size)
class Bench:
    def __init__(self, hlsl=er.OWN, tag="fl", edits=()): self.V = er.Device(); self.E = er.Engine(self.V, pathlib.Path(hlsl), tag, list(edits))
    def load(self, a, z): return self.V.upload(a), self.V.upload(np.repeat(z[..., None], 4, -1), er.F32)
    def shot(self, S, D, lens="arcana45", stop=2.1, metres=4, moving=False, **m):
        f = real.GL[lens] / 1000; return er.picture(self.E, S, D, gen.IDS.index(lens) + 1, m, f * f / (stop * .024), dict(metres=metres, stop=stop, moving=moving))
def cells(w, h):
    """First column of the lamp list behind the two coarse grids; see LensSelGridOf."""
    a = w / h; first = int(np.clip(np.floor(9 * a + .3), 4, 40)) * 9 + 1; free = w - first; pairs = int(np.clip(int(np.sqrt(np.float32(free / (2 * a)))), 1, 12)); return first + min(int(np.ceil(2 * pairs * a)), free // pairs) * pairs
def lamps(E):
    """The lamps the flare elements get, with level and share."""
    t = E.v.read(E.layers["smooth"][0]); f = cells(t.shape[1], t.shape[0]); L = []
    for i in range(int(t[0, f + 20, 0]) if t.shape[1] > f + 20 else 0):
        a, b = t[0, f + i], t[1, f + i]; s = max(a[:3].max(), 1); L.append(dict(i=i, st=a[3], x=b[0] + .5, y=b[1] + .5, size=b[3], blur=(b[2] % 1) / 10, level=s - 1, share=a[3], col=a[:3] / s))
    return L
def moves(name, w, h, x, y, W, H):
    """Views of a virtual camera as width, height and middle in pixels of the scene."""
    a = W / H; m = lambda k, dx=0., dy=0.: (h / k * a, h / k, x + dx, y + dy)
    if name == "pan": return [m(2, 1.1 * (i - 60)) for i in range(120)]
    if name == "slow": return [m(1.5, .23 * i) for i in range(80)]
    if name == "tilt": return [m(2, .3 * i, 1.7 * (i - 45)) for i in range(90)]
    if name == "walk": return [m(1.1 * 1.02 ** i) for i in range(120)]
    if name == "edge": return [m(1.6, -h / 1.6 * a * .5 + 3.0 * i) for i in range(-60, 40)]
def tile(p, text, w=None): im = Image.fromarray(p); return np.asarray(label(im.resize((w, round(w * im.height / im.width)), 1) if w else im, text))
def sheet(rows, path): path.parent.mkdir(parents=True, exist_ok=True); Image.fromarray(np.vstack([np.hstack(r) for r in rows])).save(path); print(path)
