"""torch2.py BUILD,BUILD SCENE,SCENE [LENS:STOP:QUALITY ...] [--size 1720x726] [--out NAME]: small torches like that of the client, drawn after his film, and things that must not be taken for one. SCENE:
held_day, held_night: splayed lit sticks at 3 m in focus, a tongue between them, one beside and one above, all without depth of their own. Compared with the picture in which the flame has the depth of the torch (ideal).
candle: a candle at 9 m, focus at 3 m: flame and wax stay blurred. behind: a fire at 25 m behind a sharp dark post and behind a sharp face lit by it. straw: a sunlit straw roof and a golden helmet in focus under sky between leaves.
off is a build whose name ends with :off: the same shaders without LensSharpFlame. Prints blinking around the head, the mean difference of the flame from the ideal and from the first build, 8 bit levels."""
import sys, re, numpy as np, engine_run as er, blink, gen, verify as vf
from scipy import ndimage as nd
from PIL import Image
SS = 2 if "--coarse" in sys.argv else 4
class Torch:
    def __init__(self, kind, w, h):
        self.kind, self.w, self.h = kind, w, h; W, H = w * SS, h * SS; R = np.random.default_rng(5); yy, xx = np.mgrid[0:H, 0:W].astype(np.float32); yy /= H; xx = (xx - W / 2) / H; night = kind in ("held_night", "held_two", "candle", "behind")
        def n(g, seed=0):
            q = np.random.default_rng(100 + seed); s = max(int(g * H), 1); a = nd.gaussian_filter(q.standard_normal((H // s + 6, W // s + 6), np.float32), 1); a = nd.zoom(a, s, order=1)[:H, :W]; return a / a.std()
        sky = np.array([.98, .98, 1.]) if not night else np.array([.12, .10, .13]); c = np.empty((H, W, 3), np.float32); c[:] = sky; z = np.full((H, W), 8000, np.float32)
        crown = (n(.05, 1) + .6 * n(.012, 2) + 5 * np.abs(xx + .02) + 4 * (yy - .45) > 1.1) | (yy > .72); c[crown] = (np.array([.12, .16, .12] if not night else [.05, .035, .03]) * (1 + .3 * np.clip(n(.01, 3), -2, 2))[..., None])[crown]; z[crown] = 25
        self.flames = np.zeros((H, W), bool)
        def solid(m, col, d, grain=.25): c[m] = (np.array(col, np.float32) * (1 + grain * np.clip(n(.004, 4), -2, 2))[..., None])[m]; z[m] = d
        def tongue(cx, cy, wide, tall, lean=0., depth=None, soft=.0016, strength=1.):
            u = (cy - yy) / tall; x = xx - cx - lean * u * tall; r = wide * np.sqrt(np.clip(1 - u, 0, 1)) * np.clip(1.2 + u * 1.5, 0, 1) * (1 + .3 * np.sin(u * 7 + cx * 90)) ; m = (np.abs(x) < r) & (u > -.3) & (u < 1); a = nd.gaussian_filter(m.astype(np.float32), soft * H)[..., None] * strength; core = nd.gaussian_filter(((np.abs(x) < .62 * r) & (u > -.2) & (u < .75)).astype(np.float32), soft * H)[..., None]
            f = np.array([1, .62, .28]) * (1 - core) + np.array([1, .95, .78]) * core; c[:] = np.clip(c * (1 - a) + f * a, 0, 1); self.flames[:] |= a[..., 0] > .35
        def sticks(cx, cy, d, s=1.):
            solid((np.abs(xx - cx + .08 * (yy - cy)) < .011 * s) & (yy > cy + .03 * s) & (yy < cy + .4 * s), [.13, .10, .09], d); tongue(cx - .001 * s, cy + .012 * s, .006 * s, .03 * s)
            for i in range(9):
                t = (i - 4) / 4; x0 = cx + t * .009 * s; m = (np.abs(xx - x0 - t * .5 * (cy + .03 * s - yy)) < (.0010 + .0007 * R.random()) * s) & (yy > cy - (.006 + .008 * R.random()) * s) & (yy < cy + .034 * s); solid(m, [1, .86, .62] if i % 3 == 1 else [.55, .33, .2] if i % 3 else [.2, .13, .1], d)
        if kind.startswith("held"): tongue(.0, .44, .016, .055, .15); sticks(0, .45, 3); tongue(.030, .475, .009, .036, -.2); tongue(.008, .355, .007, .025, .1); self.head = (.0, .45)
        if kind == "held_two": tongue(.13, .44, .016, .055, .15); sticks(.13, .45, 3.35); tongue(-.13, .44, .016, .055, .15); sticks(-.13, .45, 3.7)
        if kind == "candle":
            for x, d in ((-.12, 9), (.1, 6)): solid((np.abs(xx - x) < .012) & (yy > .5) & (yy < .62), [.95, .78, .5], d, .05); solid((np.abs(xx - x) < .001) & (yy > .488) & (yy < .5), [.1, .08, .07], d); tongue(x, .494, .0065, .045)
            solid((np.abs(xx) < .5) & (yy > .62), [.3, .2, .12], 7); solid((np.abs(xx + .3) < .05) & (yy > .3), [.5, .35, .25], 3); self.head = (-.12, .5)
        if kind == "behind":
            solid((np.abs(xx) < .4) & (yy > .52), [.25, .16, .1], 25); [tongue(x, .54, .03, t, l) for x, t, l in ((-.14, .14, .1), (-.10, .10, -.1), (.12, .13, .1), (.16, .1, -.05))]
            solid((np.abs(xx + .12) < .008) & (yy > .44), [.1, .08, .07], 3); m = np.hypot((xx - .14) / .035, (yy - .56) / .05) < 1; solid(m | ((np.abs(xx - .14) < .07) & (yy > .62)), [.4, .24, .16], 3); solid(m & (np.hypot((xx - .137) / .035, (yy - .566) / .05) > .93), [1, .72, .38], 3); self.head = (-.12, .48)
        if kind == "straw":
            m = yy > .5 + .35 * np.abs(xx + .15); m &= np.abs(xx + .15) < .22; solid(m, [.97, .80, .46], 3, .12); m = np.hypot((xx - .16) / .035, (yy - .47) / .045) < 1; solid(m, [.75, .55, .22], 3, .1); solid(np.hypot((xx - .15) / .012, (yy - .45) / .014) < 1, [1, .97, .8], 3, 0); solid((np.abs(xx - .16) < .06) & (yy > .51), [.3, .2, .2], 3); self.head = (-.15, .5)
        c[:] = np.clip(c, 0, 1); k = SS; self.still = ((c ** 2.2).reshape(h, k, w, k, 3).mean((1, 3)) ** (1 / 2.2)).astype(np.float32); self.z = z; self.ideal = np.where(self.flames & (z > 3.5), 3, z).astype(np.float32); self.mask = self.flames.reshape(h, k, w, k).mean((1, 3)) > .5
    def depth(self, dx, dy, scale, z=None):
        z = self.z if z is None else z; w, h = (int(n * scale) // 2 * 2 for n in (self.w, self.h)); H, W = z.shape; x = np.clip(((np.arange(w) + .5 + dx) / w * W).astype(int), 0, W - 1); y = np.clip(((np.arange(h) + .5 + dy) / h * H).astype(int), 0, H - 1); return z[np.ix_(y, x)], (dx / w, dy / h)
def load(V, b):
    if not b.endswith(":off"): return blink.load(V, b)
    p = blink.pair.NEW if b == "next:off" else b[:-4]; return er.Engine(V, p, "off_" + str(abs(hash(b)) % 999), [(r"(float2? LensSharpFlame\([^{]*\{)", r"\1 if (F.size.x > 0) return 0;")]), gen
def crop(S, side=.17): cx, cy = S.head; x, y, r = int(S.w / 2 + cx * S.h), int(cy * S.h), int(side * S.h); return np.s_[max(y - r, 0):y + r, max(x - r, 0):x + r]
if __name__ == "__main__":
    a = [x for x in sys.argv[1:] if x != "--coarse"]; opt = lambda k, d: (a.pop(a.index(k) + 1), a.remove(k))[0] if k in a else d; w, h = map(int, opt("--size", "1720x726").split("x")); out = opt("--out", "torch2"); scale = float(opt("--scale", ".67")); count = int(opt("--count", "16"))
    V = er.Device(); B = {b: load(V, b) for b in a[0].split(",")}; rows = []; last = next(reversed(B)); jobs = a[2:] or ["arcana45:2.1:photo", "helios44:2.1:photo", "arcana45:2.1:play"]
    for kind in a[1].split(","):
        S = Torch(kind, w, h); part = crop(S); T = V.upload(S.still); D = [(lambda z, at: (V.upload(np.repeat(z[..., None], 4, -1), er.F32), at))(*S.depth(*vf.SHIFT[i], scale)) for i in range(count)]; I = S.depth(*vf.SHIFT[0], scale, S.ideal); I = V.upload(np.repeat(I[0][..., None], 4, -1), er.F32), I[1]; m = S.mask[part]
        for job in jobs:
            lens, stop, q = job.split(":"); line = f"{kind:11s}{job:22s}"; row = [S.still[part]]; first = None; C = lambda G: vf.constants(G, lens, 3, float(stop), q, w, h, dict(flareGain=0)); best = vf.show(V, B[last], T, I[0], C(B[last][1]), I[1])[part]
            for b, EG in B.items():
                F = [vf.show(V, EG, T, d, C(EG[1]), at)[part] for d, at in D]; g = np.stack([vf.light(f) for f in F]); j = vf.jumps(g, True); first = F[0] if first is None else first; where = m if m.any() else np.ones_like(m)
                line += f" | {b[-9:]} >4 {100 * (j > 4).mean():.3f} >12 {100 * (j > 12).mean():.3f} max {j.max()} ideal {255 * np.abs(F[0] - best)[where].mean():5.1f} first {255 * np.abs(F[0] - first)[where].mean():5.1f}/{255 * np.abs(F[0] - first).mean():.2f}"; row += [F[0]]
                if b == last: row += [np.repeat(np.clip(g.std(0) * 12, 0, 255)[..., None] / 255, 3, 2)]
            rows.append(np.hstack(row + [best])); print(line, flush=True)
    z = max(1, 330 // rows[0].shape[0]); wide = max(r.shape[1] for r in rows); Image.fromarray((np.vstack([np.pad(r, ((0, 2), (0, wide - r.shape[1]), (0, 0))) for r in rows]).repeat(z, 0).repeat(z, 1) * 255 + .5).astype(np.uint8)).save(vf.O / f"{out}.png")
