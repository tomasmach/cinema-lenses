"""The colour looks: their numbers in the words of a colourist, the tables of the shader and the packing code made from them, and the same grade in numpy.
Work is done in OKLab: L is the brightness from 0 to 1, a mid grey is 0.57, a and b are the colour, 0 is grey. Hues in degrees: 30 red, 55 skin, 70 orange, 110 yellow, 145 green, 195 teal, 250 blue.
usage: looks.py PICTURE OUT [strength] [split]"""
import math, sys, numpy as np
NEUTRAL = dict(contrast=0, pivot=.5, black=0, white=1, axis=55, along=1, across=1, turn=0, shadow=(215, 0), light=(65, 0), filter=(60, 0), pale=1, guard=.65)
#: contrast: steepness around pivot. black, white: what black and white become. axis: a hue whose line keeps `along` of its colour, everything else moves to that line and keeps `across`.
#: turn: all hues, degrees. shadow, light: hue and amount of the tint of dark and bright parts. filter: colours of this hue get brighter, the opposite ones darker. pale: what is left of the colour in the brightest parts.
#: guard: share of a cold tint that skin does not take.
#: key, Czech, English name
LOOKS = [
 ("teal", "Teal & Orange", "Teal & Orange", dict(contrast=.45, pivot=.46, axis=56, along=1.10, across=.62, turn=0, shadow=(224, .048), light=(66, .018), pale=.85)),
 ("print", "Teplý film", "Warm film", dict(contrast=.65, pivot=.45, black=.02, white=.985, axis=50, along=1.10, across=.95, turn=0, shadow=(75, .008), light=(73, .038), pale=.75)),
 ("gold", "Zlatá hodina", "Golden hour", dict(contrast=.15, pivot=.42, black=.04, axis=62, along=.98, across=.74, turn=0, shadow=(52, .034), light=(71, .062), pale=.95)),
 ("winter", "Studená zima", "Cold winter", dict(contrast=.3, pivot=.40, axis=235, along=.55, across=.50, turn=6, shadow=(245, .030), light=(232, .022), pale=.7)),
 ("nordic", "Severská krimi", "Nordic noir", dict(contrast=.35, pivot=.54, black=.03, white=.93, axis=44, along=.66, across=.45, shadow=(205, .031), light=(190, .014), pale=.8, guard=.8)),
 ("bleach", "Bleach bypass", "Bleach bypass", dict(contrast=.95, pivot=.44, axis=62, along=.42, across=.32, turn=4, shadow=(230, .005), light=(90, .006), pale=.5)),
 ("faded", "Vybledlý film", "Faded film", dict(contrast=0, pivot=.5, black=.14, white=.92, axis=60, along=.74, across=.72, turn=5, shadow=(285, .014), light=(95, .024), pale=.8)),
 ("candle", "Noc při svíčkách", "Candlelit night", dict(contrast=.5, pivot=.46, black=0, white=.97, axis=50, along=.96, across=.66, turn=0, shadow=(260, .034), light=(62, .046), pale=1.05, guard=.8)),
 ("night", "Americká noc", "Day for night", dict(contrast=.2, pivot=.5, black=0, white=.66, axis=255, along=.28, across=.22, turn=0, shadow=(258, .034), light=(250, .036), filter=(75, .22), pale=.8, guard=0)),
 ("mono", "Černobílá", "Black and white", dict(contrast=.45, pivot=.46, along=0, across=0, filter=(60, .30), pale=0)),
]
#: The split tone slider at its right and at its left end: hue and amount in dark and in bright parts.
SPLIT, SPLIT_LEFT = ((230, .056), (54, .050)), ((56, .060), (236, .060))
SKIN = 52
STRENGTHS, SPLITS = 101, 201
def polar(t): h, r = t; return r * math.cos(math.radians(h)), r * math.sin(math.radians(h))
def rows(look):
    """Three float4 of a look: tone; the matrix of the colours; tints of shadows and lights; and the filter with what is left in the brightest parts and the guard of skin."""
    o = NEUTRAL | look; c, s = math.cos(math.radians(o["axis"])), math.sin(math.radians(o["axis"])); t = math.radians(o["turn"])
    m = np.array([[c, -s], [s, c]]) @ np.diag([o["along"], o["across"]]) @ np.array([[c, s], [-s, c]]); m = np.array([[math.cos(t), -math.sin(t)], [math.sin(t), math.cos(t)]]) @ m
    return [[o["contrast"], o["pivot"], o["black"], o["white"] - o["black"]], list(m.flatten()), [*polar(o["shadow"]), *polar(o["light"])], [*polar(o["filter"]), o["pale"] - 1, o["guard"]]]
M1 = np.array([[.4122214708, .5363325363, .0514459929], [.2119034982, .6806995451, .1073969566], [.0883024619, .2817188376, .6299787005]])
M2 = np.array([[.2104542553, .7936177850, -.0040720468], [1.9779984951, -2.4285922050, .4505937099], [.0259040371, .7827717662, -.8086757660]])
Y = np.array([.2126, .7152, .0722])
decode = lambda c: np.where(c <= .04045, c / 12.92, ((np.maximum(c, 0) + .055) / 1.055) ** 2.4)
encode = lambda c: np.where(c <= .0031308, c * 12.92, 1.055 * np.maximum(c, 1e-9) ** (1 / 2.4) - .055)
def lab(rgb): return np.cbrt(decode(rgb) @ M1.T) @ M2.T
smooth = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
def reach(c, y):
    """How far a colour is from grey towards the end of what the screen shows, 1 at that end."""
    return np.maximum((c.max(-1) - y) / np.maximum(1 - y, 1e-5), (y - c.min(-1)) / np.maximum(y, 1e-5))
def grade(rgb, look=None, strength=1., split=0.):
    c0 = decode(np.clip(rgb, 0, 1)); q = np.cbrt(c0 @ M1.T) @ M2.T; L, ab = q[..., 0], q[..., 1:]
    out, col, tint, guard = L, ab, np.zeros_like(ab), NEUTRAL["guard"]; shade = lambda l: 6.75 * l * (1 - l) * (1 - l); light = lambda l: 6.75 * l * l * (1 - l)
    if look is not None and strength > 0:
        A, B, C, D = [np.array(r) for r in rows(look)]
        l = np.clip(L + ab @ D[:2] * np.sqrt(np.clip(L, 0, 1)), 0, 1); f = np.clip(l + A[0] * l * (1 - l) * (l - A[1]) , 0, 1)
        g = ab @ B.reshape(2, 2).T * ((f * A[3] / np.maximum(L, 1e-3))[..., None]) * (1 + D[2] * smooth(.55, 1, f))[..., None]; f2 = A[2] + A[3] * f
        out = L + strength * (f2 - L); col = ab + strength * (g - ab); tint = strength * (shade(f)[..., None] * C[:2] + light(f)[..., None] * C[2:]) * A[3]; guard = guard + strength * (D[3] - guard)
    if split:
        l = np.clip(out, 0, 1); ends = SPLIT if split > 0 else SPLIT_LEFT; tint = tint + abs(split) * (shade(l)[..., None] * polar(ends[0]) + light(l)[..., None] * polar(ends[1]))
    d = np.array(polar((SKIN, 1))); r = np.linalg.norm(ab, axis=-1); skin = smooth(.6, .95, ab @ d / np.maximum(r, 1e-5)) * smooth(.015, .06, r)
    tint = tint * (1 + guard * skin * np.minimum(tint @ d / np.maximum(np.linalg.norm(tint, axis=-1), 1e-6), 0))[..., None]
    q = np.concatenate([np.clip(out, 0, 1)[..., None], col + tint], -1); c = (q @ np.linalg.inv(M2).T) ** 3 @ np.linalg.inv(M1).T
    y0, y = c0 @ Y, np.clip(c @ Y, 0, 1); s0, s = np.minimum(reach(c0, y0), 1), reach(c, y); room = np.maximum(.96 - s0, 1e-3)
    k = np.where(s > s0, (s0 + room * (1 - np.exp(-(s - s0) / room))) / np.maximum(s, 1e-5), 1)
    return encode(np.clip(y[..., None] + (c - y[..., None]) * k[..., None], 0, 1))
if __name__ == "__main__":
    from PIL import Image; np.seterr(all="ignore")
    a = np.asarray(Image.open(sys.argv[1]).convert("RGB").resize((860, 360), 3), np.float64) / 255; f = float(sys.argv[3]) if len(sys.argv) > 3 else 1.; t = float(sys.argv[4]) if len(sys.argv) > 4 else 0.
    P = [a] + [grade(a, l[3], f, t) for l in LOOKS] + [grade(a, None, 0, 1)]
    P = [np.pad(p, ((0, 6), (0, 6), (0, 0))) for p in P]; Image.fromarray((np.vstack([np.hstack(P[i:i + 3]) for i in range(0, 12, 3)]) * 255 + .5).astype(np.uint8)).save(sys.argv[2], quality=93)
