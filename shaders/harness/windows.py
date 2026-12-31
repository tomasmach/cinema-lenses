"""Power windows on captured scenes at 21:9, before above after. usage: windows.py OUT scene:lens:metres:stop:top window[+window] ...  window = look,key=value,..."""
import pathlib, sys, numpy as np
from PIL import Image
sys.path.insert(0, str(pathlib.Path(__file__).parent)); import engine_run as er, gen, real
LOOK = dict(face=dict(shape=1, x=0, y=20, width=45, height=55, feather=80, exposure=.9, contrast=-10, temperature=10), back=dict(shape=2, x=0, y=10, width=60, height=75, feather=80, exposure=-1.2, saturation=-10, contrast=10),
    lamp=dict(shape=1, x=-40, y=20, width=70, height=70, feather=100, exposure=.9, temperature=60, saturation=10), sky=dict(shape=5, x=0, y=40, feather=40, exposure=-1.2, temperature=-60, tint=10, saturation=20),
    spot=dict(shape=2, x=0, y=0, width=45, height=55, feather=45, exposure=-2.1, contrast=10, saturation=-10), ell=dict(shape=1), out=dict(shape=2), rect=dict(shape=3), rout=dict(shape=4), top=dict(shape=5), bottom=dict(shape=6))
def window(text):
    n, *o = text.split(","); return LOOK[n] | {k: float(v) for k, v in (q.split("=") for q in o)}
f4 = np.float32
def carried(windows):
    """The parameters as the script sends them and the constants the engine makes of them. The first two windows are those of the untouched build."""
    a, b, c, d = [gen.window_codes(x) for x in (list(windows) + [None] * 4)[:4]]
    tiny = lambda code, scale=1: f4(gen.tiny_code(code, scale)) if code else f4(0)
    k = dict(UberPostParams0=[f4(0), f4(.02), f4(b[1]), f4(a[2])], UberPostParams1=[f4(b[0]), f4(1), f4(b[2]) * f4(.25), f4(0)], UberPostParams2=[f4(0), f4(4096), f4(a[1]), f4(a[0])], UberPostParams3=[f4(1), f4(1), f4(1), f4(0)], UberPostParams5=[f4(0)] * 4)
    if c[0]: k["UberPostParams0"][0], k["UberPostParams3"][3], k["UberPostParams2"][0] = tiny(c[0]), min(f4(1), tiny(c[1], .01) * f4(.01)), min(f4(1), tiny(c[2], .025) * f4(.1) * f4(.25))
    if d[0]: k["UberPostParams1"][3], k["UberPostParams2"][1], k["UberPostParams0"][1] = tiny(d[0]) + f4(0), f4(gen.tile_code(d[1])), f4(gen.switch_code(d[2]))
    return k
def screen(E, display, code, windows=()):
    w, h, _ = display.size; k = carried(windows)
    if code != 4096: k["UberPostParams2"][1] = f4(code)
    return E.v.read(E.draw("uber", (w, h), dict(upScreenTex=display, upMaskTex=E.v.black), k))[..., :3]
def wide(name, top, size=(3440, 1440)):
    s, z = real.scene(name), real.depth(name)[0]; h = round(s.shape[1] * size[1] / size[0]); top = int(top)
    s, z = s[top:top + h], z[top:top + h]
    s = np.stack([np.asarray(Image.fromarray(s[..., i]).resize(size, 3)) for i in range(3)], -1); z = np.asarray(Image.fromarray(z).resize(size, 0))
    return np.clip(s, 0, 1), z
def lensed(E, name, lens, metres, stop, top):
    s, z = wide(name, top); S, D = E.v.upload(s), E.v.upload(np.repeat(z[..., None], 4, -1), er.F32); n = gen.IDS.index(lens) + 1 if lens != "none" else 0
    if not n: return S, 4096
    f = dict(metres=float(metres), stop=float(stop)); a = E.v.read(E.dof(S, D, *er.photo(n, {}, .065 ** 2 / (float(stop) * .024), f, 3440 / 1440)))[..., :3]
    return E.v.upload(np.clip(a, 0, 1)), gen.screen_code(n, {}, f)
eight = lambda a: (np.clip(a, 0, 1) * 255 + .5).astype(np.uint8)
if __name__ == "__main__":
    V = er.Device(); E = er.Engine(V, er.OWN, "win"); O = er.ROOT / "renders/windows"; O.mkdir(parents=True, exist_ok=True)
    display, code = lensed(E, *sys.argv[2].split(":")); before = eight(screen(E, display, code)); Image.fromarray(before).save(O / f"{sys.argv[1]}_before.png")
    for i, t in enumerate(sys.argv[3:]):
        after = eight(screen(E, display, code, [window(x) for x in t.split("+")])); Image.fromarray(after).save(O / f"{sys.argv[1]}_{i}.png"); print(i, t, "changed pixels", (after != before).any(-1).mean().round(3))
        Image.fromarray(np.vstack([before, after])).resize((1720, 1440), 1).save(O / f"{sys.argv[1]}_{i}_pair.png")
