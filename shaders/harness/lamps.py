"""lamps.py OUT HLSL_DIR HLSL_DIR: a synthetic night with lamps of several sizes far behind the focus, to see the discs, the flares and a near object."""
import sys, pathlib, numpy as np
from PIL import Image
import engine_run as er, gen, real
from old_gen import screen_code_of
def night(w, h, dx=0.0, dy=0.0):
    y, x = np.mgrid[0:h, 0:w].astype(np.float32); x = (x - dx) / h; y = (y - dy) / h; a = w / h
    s = np.full((h, w, 3), .05, np.float32) + (.04 * np.sin(x * 9) * np.sin(y * 7))[..., None]; z = np.full((h, w), 40, np.float32)
    for cx, cy, r, c in ((.12, .2, .003, (1, .8, .45)), (.3, .5, .006, (1, .75, .4)), (.5, .25, .012, (1, .85, .5)), (.72, .6, .004, (.9, .95, 1)), (.9, .15, .005, (1, .8, .45)), (.93, .85, .006, (1, .7, .35)), (.6, .85, .002, (1, .9, .6))):
        m = np.clip((r - np.hypot(x - cx * a, y - cy)) * h + .5, 0, 1)[..., None]; s = s * (1 - m) + np.array(c, np.float32) * m
    m = (np.abs(x - .45 * a) < .035) & (y > .35); s[m] = (.35, .3, .25); z[m] = 3.0
    m = (np.abs(x - .8 * a - .1 * (y - .5)) < .02) & (y > .3); s[m] = (.2, .3, .15); z[m] = 40; z[m] = 2.2
    return s, z
def render(E, hl, s, z, lens, m):
    er.gen.screen_code = screen_code_of(hl); S, D = E.v.upload(s), E.v.upload(np.repeat(z[..., None], 4, -1), er.F32); f = real.GL[lens] / 1000
    return er.picture(E, S, D, gen.IDS.index(lens) + 1, dict(distortion=0), f * f / (2.1 * .024), dict(metres=m, stop=2.1, game=True))
if __name__ == "__main__":
    V = er.Device(); O = pathlib.Path(sys.argv[1]); O.mkdir(parents=True, exist_ok=True); T = [pathlib.Path(t).resolve() for t in sys.argv[2:]]; s, z = night(1920, 1080)
    for lens in ("arcana75", "arcana45", "arcana32", "helios44"):
        Image.fromarray(np.vstack([render(er.Engine(V, t, f"n{i}") if 0 else Es[i], t, s, z, lens, 3) for i, t in enumerate(T)]) if (Es := globals().get("Es") or [er.Engine(V, t, f"n{i}") for i, t in enumerate(T)]) else None).save(O / f"night_{lens}.png")
