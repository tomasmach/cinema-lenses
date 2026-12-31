"""Test scene of the client: leaves with true holes at 15 to 40 m, a hill, rocks, bright sky, a person in focus. Written once to renders/truth/trees.npz.
make() returns layers (light premultiplied by coverage, nearest first), their distances, the picture as the game shows it and its depth."""
import pathlib, numpy as np
from scipy import ndimage as nd
from truth import to_display
O = pathlib.Path(__file__).parent.parent / "renders/truth"; W, H_ = 3440, 1440
def make():
    f = O / "trees.npz"; O.mkdir(parents=True, exist_ok=True)
    if f.exists(): a = np.load(f); return [x.astype(np.float32) for x in a["layers"]], a["metres"], a["scene"], a["depth"]
    R = np.random.default_rng(7); w, h = W, H_; yy, xx = np.mgrid[0:h, 0:w].astype(np.float32); xx /= h; yy /= h
    def noise(s, sx=None):
        """Smooth noise with standard deviation 1; s is the size of its grains in pixels, down and across."""
        q = max(1, int(min(s, sx or s) / 1.5)); n = nd.gaussian_filter(R.standard_normal((h // q + 3, w // q + 3), np.float32), (s / q, (sx or s) / q)); n /= n.std()
        for axis, size in ((0, h), (1, w)):
            at = np.arange(size, dtype=np.float32) / q; i = at.astype(int); t = (at - i).reshape(-1, 1) if axis == 0 else at - i; n = np.take(n, i, axis) * (1 - t) + np.take(n, i + 1, axis) * t
        return n.astype(np.float32)
    layers, metres, depth, near = [], [], np.full((H_, W), 8000, np.float32), None
    def add(mask, light, m):
        a = mask if mask.dtype == np.float32 else nd.gaussian_filter(mask.astype(np.float32), .45); layers.append(np.dstack([light * a[..., None], a]).astype(np.float16)); metres.append(m)
        hit = a > .5; depth[hit & (depth > m)] = m
    def leaves(cx, cy, rx, ry, m, tint, density, size):
        lump = noise(38 * 15 / m + 8); d = np.sqrt(((xx - cx) / rx) ** 2 + ((yy - cy) / ry) ** 2); body = (1 - d) * 3.2 + .55 * lump
        mask = np.clip((noise(size * 1.25, size * .8) + density * np.clip(body, -1.6, 1.15) - .35) * size * .8 + .5, 0, 1) * (body > -1.1)
        mask = mask.astype(np.float32)
        light = np.exp(.55 * noise(size * 2) + .5 * noise(20))[..., None] * np.array(tint, np.float32) * .015
        return mask, light
    def limb(mask, x, y, a, n, width):
        for _ in range(n):
            x2, y2 = x + .035 * np.cos(a), y + .035 * np.sin(a)
            s = slice(max(int((min(y, y2) - .01) * h), 0), max(int((max(y, y2) + .01) * h), 0) + 1), slice(max(int((min(x, x2) - .01) * h), 0), max(int((max(x, x2) + .01) * h), 0) + 1)
            t = np.clip(((xx[s] - x) * (x2 - x) + (yy[s] - y) * (y2 - y)) / .035 ** 2, 0, 1)
            mask[s] = np.maximum(mask[s], np.clip(width + .5 - 1440 * np.sqrt((xx[s] - x - t * (x2 - x)) ** 2 + (yy[s] - y - t * (y2 - y)) ** 2), 0, 1)); x, y = x2, y2; a += R.normal(0, .22); width *= .93
    person = (((xx - 1.17) / .062) ** 2 + ((yy - .33) / .085) ** 2 < 1) | (((xx - 1.17) / .17) ** 2 + ((yy - .95) / .52) ** 2 < 1)
    add(person, np.exp(.3 * noise(3))[..., None] * np.array([.05, .035, .03], np.float32), 4.0)
    for cx, cy, rx, ry, m, tint, dens, size in ((.12, .02, .5, .2, 15, (.7, 1, .4), 1.0, 3.6), (.3, .06, .42, .16, 17, (.7, 1, .4), .9, 3.2), (.2, .47, .24, .33, 22, (.8, 1, .35), 1.0, 2.8), (.27, .5, .27, .34, 26, (.6, .9, .4), .95, 2.4),
                                                (.38, .55, .2, .27, 32, (.6, .9, .45), .9, 2.0), (2.2, .5, .3, .5, 24, (.7, 1, .4), 1.25, 2.6), (2.1, .55, .3, .5, 30, (.8, 1.1, .4), 1.3, 2.2)):
        mask, light = leaves(cx, cy, rx, ry, m, tint, dens, size)
        for _ in range(10): limb(mask, cx + R.uniform(-.4, .4) * rx, cy + R.uniform(-.2, .9) * ry, R.uniform(-2.6, -.4) if cy > .2 else R.uniform(0, 1.2), 9, 60 / m)
        if cy > .2: limb(mask, cx, .95, -np.pi / 2, 14, 130 / m)
        add(mask, light, m)
    hill = yy > .8 + .03 * np.sin(5 * xx) + .10 * np.clip(xx - .55, 0, 1) + .006 * noise(5) + .004 * noise(2)
    add(hill, np.exp(.4 * noise(4))[..., None] * np.array([.05, .07, .025], np.float32), 45)
    rock = np.abs(xx - .98 - .01 * noise(12)) < .05 + .28 * np.clip(yy - .5, 0, 1); rock |= (np.abs(xx - .98) < .045) & (yy > .4); add(rock, np.exp(.35 * noise(6))[..., None] * np.array([.5, .42, .32], np.float32), 400)
    cloud = np.clip(.5 + .5 * noise(150, 260), 0, 1)[..., None]; sky = (np.array([.62, .95, 1.75], np.float32) * (1 + .5 * yy[..., None])) * (1 - cloud) + cloud * np.array([1.9, 1.9, 2.05], np.float32)
    layers.append(np.dstack([sky, np.ones((H_, W))]).astype(np.float16)); metres.append(1e5)
    screen = np.zeros((H_, W, 3), np.float32); open_ = np.ones((H_, W, 1), np.float32)
    for l in layers:
        a = l[..., 3:].astype(np.float32); c = l[..., :3] / np.maximum(a, 1e-3); screen += open_ * a * to_display(c) ** 2.2; open_ *= 1 - a
    scene = np.clip(screen, 0, 1) ** (1 / 2.2); np.savez(f, layers=np.stack(layers), metres=np.array(metres, np.float32), scene=scene.astype(np.float32), depth=depth)
    return [x.astype(np.float32) for x in layers], np.array(metres), scene, depth
