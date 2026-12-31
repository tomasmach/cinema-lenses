"""real.py TAG[,TAG] OUT: replays captured scenes with the true depth of the game. usage: real.py build_engine/out,new/out scene:lens:metres:stop[:x,y,w,h] ..."""
import sys, pathlib, numpy as np
from PIL import Image
import engine_run as er, gen
from batch_util import label
D_ = er.DATA / "captures"; O = er.ROOT / "renders/real"; O.mkdir(parents=True, exist_ok=True)
def depth(name):
    a = np.asarray(Image.open(D_ / f"{name}_depth.png").convert("RGB")).astype(np.float32); w = a.shape[1]
    ref = np.stack([np.median(a[1:6, int((i + .25) * w / 16):int((i + .75) * w / 16)], (0, 1)) for i in range(16)])
    dig = np.stack([np.abs(a[..., c, None] - ref[None, None, :, c]).argmin(-1) for c in range(3)], -1)
    err = max(np.abs(a[..., c] - ref[dig[..., c], c])[8:].max() for c in range(3)); code = dig @ np.array([256, 16, 1]); z = .125 * 2 ** (code / 4095 * 16); z[:8] = z[8]
    return z.astype(np.float32), err, ref
def scene(name): return np.asarray(Image.open(D_ / f"{name}_scene.png").convert("RGB"), np.float32) / 255
GL = dict(arcana32=32, arcana45=45, arcana75=75, remus45=45, remus65=65, mercury42=42, helios44=58, signature=50, trioplan=100, petzval85=85, xtract24=24)
if __name__ == "__main__":
    V = er.Device(); tags = sys.argv[1].split(","); Es = [er.Engine(V, er.ROOT / f"harness/{t}/hlsl", f"real{i}") for i, t in enumerate(tags)]; cache = {}
    for j in sys.argv[2:]:
        n, lens, m, t, *r = j.split(":")
        if n not in cache: z, e, _ = depth(n); a = scene(n); print(n, a.shape, "hloubka", z.min(), np.median(z), z.max(), "chyba dekódování", e); cache[n] = (V.upload(a), V.upload(np.repeat(z[..., None], 4, -1), er.F32))
        f = float(r[1]) / 1000 if len(r) > 1 else .065
        ps = []
        for E, tag in zip(Es, tags):
            p = er.picture(E, *cache[n], gen.IDS.index(lens) + 1, {}, f * f / (float(t) * .024), dict(metres=float(m), stop=float(t))); Image.fromarray(p).save(O / f"{n}_{lens}_{tag.split('/')[0]}.png")
            if r and r[0] and "," in r[0]:
                x, y, w, h = map(int, r[0].split(",")); p = p[y:y + h, x:x + w]; k = max(1, 960 // w); p = np.asarray(Image.fromarray(p).resize((w * k, h * k), 0))
            ps.append(np.asarray(label(Image.fromarray(p), tag.split('/')[0])))
        Image.fromarray(np.hstack(ps)).save(O / f"cmp_{n}_{lens}.png"); print("cmp", n, lens)
