"""measure.py SCENE:LENS:METRES:STOP:X,Y,W,H [more] [--build DIR,DIR] [--taps 1024] [--plain] [--zoom 1]
Reference | playing | photo | the game's own blur side by side for a crop of the 3440x1440 frame, and numbers for torn leaves. SCENE is trees (synthetic) or one of the captures.
--build: folders with compiled hlsl, default shaders/out/hlsl; with more of them every build gets its own row. --plain: reference mixes the light of the display without the extra light the shaders give to bright parts.
Vignette, distortion, flares and colour fringe of the picture edge are off in all pictures.
dark: part of the dark crown that is lost against the reference in percent (0 = right, 30 = the sky ate a third). grain: contrast at the size of the holes, 1 = like the reference. hard: steepness of the steepest edges, 1 = like the reference. off: mean difference from the reference in 8 bit steps."""
import sys, argparse, numpy as np
from PIL import Image
from scipy import ndimage as nd
import engine_run as er, gen, real, trees, truth, builds as known
from batch_util import label
O = trees.O; STOCK = er.DATA / "stock/hlsl"
LUMA = np.array([.2126, .7152, .0722], np.float32)

def game_constants(metres, span=20, blur=.8):
    e = 1e-6; return (1 / (span / 2 + e), -metres / (span / 2 + e), 1 / (-span / 2 + e), -metres / (-span / 2 + e)), (.4, 6., 1., 2 * blur)

def numbers(pic, ref, depth, metres, radius, squeeze):
    """All inputs are crops; pictures 0 to 1."""
    a, r = pic @ LUMA, ref @ LUMA; far = depth > 300; box = 2 * int(1.5 * radius) + 1
    solid = nd.uniform_filter((~far).astype(np.float32), box, mode="nearest"); crown = (solid > .25) & (solid < .985) & (nd.minimum_filter(depth, 5) > 1.5 * metres)
    if crown.sum() < 500: return {}
    sky = np.percentile(r[far], 50); leaf = np.percentile(r[crown & ~far], 10); middle = (sky + leaf) / 2; dark = lambda p: (p[crown] < middle).mean()
    w = radius / squeeze; band = lambda p: (nd.gaussian_filter(p, .25 * w) - nd.gaussian_filter(p, w))[crown].std(); steep = lambda p: np.percentile(np.hypot(*np.gradient(p))[crown], 99)
    return dict(dark=100 * (1 - dark(a) / max(dark(r), 1e-3)), grain=band(a) / band(r), hard=steep(a) / steep(r), off=255 * np.abs(a - r)[crown].mean())

class Bench:
    def __init__(self, builds_, stock=True):
        self.v = er.Device(); self.truth = truth.Truth(self.v); self.builds = {b: er.Engine(self.v, b, f"truth{i}") for i, b in enumerate(builds_)}; self.stock = er.Engine(self.v, STOCK, "truth_stock") if stock else None; self.scenes = {}; self.extra = {}
        self.packing = {b: next((known.codes_of(n) for n, f in known.FOLDERS.items() if str(b).startswith(str(f) + '/harness')), gen) for b in builds_}
    def scene(self, name):
        if name not in self.scenes:
            if name == "trees": layers, metres, pic, depth = trees.make()
            else: layers, metres, pic, (depth, *_) = None, None, real.scene(name), real.depth(name)
            self.scenes = {name: (layers, metres, pic, depth, self.v.upload(pic), self.v.upload(np.repeat(depth[..., None], 4, -1), er.F32))}
        return self.scenes[name]
    def codes(self, lens, metres, stop, game, G=gen):
        """extra: controls that differ from the preset, for example {"highlight": 0}. G packs the codes of the build."""
        f = real.GL[lens] / 1000; f0, f1 = er.engine_constants(*G.codes(gen.IDS.index(lens) + 1, dict(distortion=0, flareGain=0, set=self.extra), f * f / (stop * .024), dict(metres=metres, stop=stop, game=game))); return tuple(map(float, f0)), tuple(map(float, f1))
    def radius(self, lens, metres, stop, h=1440):
        f = real.GL[lens] / 1000; return lambda z: .5 * f * f / (stop * .024) / metres * (1 - metres / np.maximum(z, 1e-3)) * h
    def reference(self, name, lens, metres, stop, crop, taps=1024, plain=False, single=False):
        layers, away, pic, depth, *_ = self.scene(name); codes = self.codes(lens, metres, stop, False)
        if layers is not None and not single:
            if plain: layers = [np.dstack([truth.to_light(truth.to_display(l[..., :3] / np.maximum(l[..., 3:], 1e-3)), True) * l[..., 3:], l[..., 3]]) for l in layers]
            a = self.truth.layered(layers, away, crop, codes, taps)
        else: a = self.truth.from_picture(truth.to_light(pic, plain), depth, crop, codes, self.radius(lens, metres, stop), taps)
        return truth.to_display(a, plain)
    def ours(self, build, name, lens, metres, stop, crop, game):
        x, y, w, h = crop; s = self.scene(name); return np.clip(self.v.read(self.builds[build].dof(s[4], s[5], *self.codes(lens, metres, stop, game, self.packing[build])))[y:y + h, x:x + w, :3], 0, 1)
    def games(self, name, metres, crop):
        x, y, w, h = crop; s = self.scene(name); return np.clip(self.v.read(self.stock.dof(s[4], s[5], *game_constants(metres)))[y:y + h, x:x + w, :3], 0, 1)

def picture(a, text, zoom=1):
    im = Image.fromarray((np.clip(a, 0, 1) * 255 + .5).astype(np.uint8)); return label(im.resize((round(im.width * zoom), round(im.height * zoom)), 3), text)

if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter); p.add_argument("jobs", nargs="+"); p.add_argument("--build", default=str(er.ROOT / "harness/build/out/hlsl")); p.add_argument("--taps", type=int, default=1024); p.add_argument("--plain", action="store_true"); p.add_argument("--single", action="store_true"); p.add_argument("--zoom", type=float, default=1); p.add_argument("--set", default="", help="name=value,name=value: controls of CONTROLS.md that differ from the lens"); p.add_argument("--out", default="")
    g = p.parse_args(); builds = g.build.split(","); B = Bench(builds); B.extra = {k: float(v) for k, v in (x.split("=") for x in g.set.split(",") if x)}
    for job in g.jobs:
        n, lens, m, t, c = job.split(":"); m, t = float(m), float(t); crop = tuple(map(int, c.split(","))); x, y, w, h = crop; depth = B.scene(n)[3][y:y + h, x:x + w]
        ref, other = (B.reference(n, lens, m, t, crop, g.taps, k, g.single) for k in (g.plain, not g.plain)); names = ["reference", "reference, plain light"][::-1 if g.plain else 1]; r = float(B.radius(lens, m, t)(1e5)); q = gen.PRESETS[lens]["values"]["squeeze"]; rows = []; print(f"{n} {lens} {m} m T{t}, sky disc {2 * r:.0f} px tall")
        tell = lambda a, who: print(f"  {who:22}", "  ".join(f"{k} {v:6.2f}" for k, v in numbers(a, ref, depth, m, r, q).items()))
        for b in builds:
            tag = "" if len(builds) == 1 else " " + b.rstrip("/").split("/")[-5 if b.rstrip("/").endswith("harness/build/out/hlsl") else -1]
            played, photo = (B.ours(b, n, lens, m, t, crop, k) for k in (True, False)); tell(played, "playing" + tag); tell(photo, "photo" + tag)
            rows.append(np.hstack([picture(a, s, g.zoom) for a, s in ((ref, names[0]), (played, "playing" + tag), (photo, "photo" + tag))]))
        own = B.games(n, m, crop); tell(own, "game's own blur"); sharp = B.scene(n)[2][y:y + h, x:x + w]; tell(sharp, "no blur"); tell(other, names[1])
        if n == "trees" and not g.single: tell(B.reference(n, lens, m, t, crop, g.taps, g.plain, True), "reference from 1 image")
        rows.append(np.hstack([picture(own, "game's own blur", g.zoom), picture(sharp, "no blur", g.zoom), picture(other, names[1], g.zoom)]))
        f = O / f"{g.out or 'm'}_{n}_{lens}_{m:g}_{x}_{y}.png"; Image.fromarray(np.vstack(rows)).save(f); print("  ", f)
