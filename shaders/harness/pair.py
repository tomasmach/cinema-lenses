"""Two builds side by side: a released one with its own codes and this one. The released one is made by shaders/baseline.sh; BASELINE names it, v1.8.0 is the default."""
import importlib.util, pathlib, numpy as np
from PIL import Image
import engine_run as er, gen, real, lamps
real.GL["petzval85"] = 85
ROOT = er.DATA / "baseline" / er.os.environ.get("BASELINE", "v1.8.0")
_s = importlib.util.spec_from_file_location("gen_base", ROOT / "gen.py"); base = importlib.util.module_from_spec(_s); _s.loader.exec_module(base)
BASE, NEW = ROOT / "out/hlsl", er.OWN
FOCUS = dict(A11_depth=2.8, B08_flowers=1.2, B12_candle=1.3, B04_stable=2.5, B22_pair=1.9, night=3)
def engines(V, tag, new=NEW): return ((er.Engine(V, BASE, tag + "_base"), base), (er.Engine(V, new, tag + "_new"), gen))
def load(name, w, h):
    """A captured scene cut to the shape of the picture."""
    if name == "night": return lamps.night(w, h)
    a, z = real.scene(name), real.depth(name)[0]; H, W = z.shape; tall = min(H, round(W * h / w)); y = (H - tall) // 2
    if (W, tall) == (w, h): return a[y:y + tall], z[y:y + tall]
    return np.asarray(Image.fromarray((a[y:y + tall] * 255).astype(np.uint8)).resize((w, h), 3), np.float32) / 255, np.asarray(Image.fromarray(z[y:y + tall]).resize((w, h), 0))
def upload(V, a, z): return V.upload(a), V.upload(np.repeat(z[..., None], 4, -1), er.F32)
def constants(G, lens, mod, metres, w, h, boost=1, game=False, moving=False, scene=False, through=True, stop=2.1):
    p = G.IDS.index(lens) + 1; f = real.GL[lens] / 1000; asked = stop; stop = max(stop, G.full(G.PRESETS[lens]["values"])["fullStop"]) if not game else stop
    fo = dict(metres=metres, stop=asked, game=game, moving=moving, scene=scene); f0, f1 = er.engine_constants(*G.codes(p, mod, boost * f * f / (stop * .024), fo, w / h)); f0, f1 = [float(x) for x in f0], [float(x) for x in f1]
    if through: f1[0] = float(G.screen_code(p, mod, fo))
    if through and not game and hasattr(G, "flare_codes"): f1[:3] = [float(np.float32(x)) for x in G.flare_codes(p, mod, fo)]
    return tuple(f0), tuple(f1), float(G.screen_code(p, mod, fo))
def render(EG, S, D, lens, mod, metres, missing=False, whole=False, **k):
    """The composite as floats. whole adds the full-screen pass."""
    E, G = EG; w, h, _ = S.size; f0, f1, code = constants(G, lens, mod, metres, w, h, **k)
    if missing:
        draw = E.draw; E.draw = lambda n, s, t, c, off=None: draw(n, s, dict(t, CDOF_HDRDoF0=E.v.black) if n == "comp" else t, c, off)
    try: t = E.dof(S, D, f0, f1)
    finally:
        if missing: del E.draw
    if whole: t = E.screen(E.v.upload(np.clip(E.v.read(t)[..., :3], 0, 1)), code)
    return E.v.read(t)[..., :3]
def shown(a): return (np.clip(a, 0, 1) * 255 + .5).astype(np.uint8)
