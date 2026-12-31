"""Builds by name, each with the codes of its own gen.py: next is this checkout, base the released one of pair.py, any other name a shaders folder with gen.py and out/hlsl."""
import importlib.util, pathlib, sys, numpy as np
from PIL import Image
import engine_run as er, gen, pair
def codes_of(name):
    if name in ("next", "base"): return gen if name == "next" else pair.base
    p = pathlib.Path(name).resolve(); s = importlib.util.spec_from_file_location("gen_" + p.name, p / "gen.py"); m = importlib.util.module_from_spec(s); sys.path.insert(0, str(p)); s.loader.exec_module(m); sys.path.pop(0); return m
def hlsl_of(name): return dict(next=pair.NEW, base=pair.BASE).get(name) or pathlib.Path(name).resolve() / "out/hlsl"
def load(V, *names): return {n: (er.Engine(V, hlsl_of(n), "b_" + pathlib.Path(n).name), codes_of(n)) for n in names}
def levels(a, b):
    """Mean, 99th percentile, largest difference in 8 bit levels, and the share of points over 8 levels in percent."""
    d = np.abs(np.clip(a, 0, 1) - np.clip(b, 0, 1)).max(-1) * 255; return "mean %.3f p99 %5.1f max %5.1f over8 %.3f %%" % (d.mean(), np.percentile(d, 99), d.max(), 100 * (d > 8).mean())
def save(path, a): pathlib.Path(path).parent.mkdir(parents=True, exist_ok=True); Image.fromarray(pair.shown(a)).save(path)
