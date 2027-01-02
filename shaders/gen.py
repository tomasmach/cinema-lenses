"""Single source of the controls and presets. Writes the packing code in lens_core.hlsli, lens_pack.lua, presets.json and CONTROLS.md."""
import json, math, pathlib, re, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
import chains, looks

HERE = pathlib.Path(__file__).parent
PACKED = [
 # name, min, max, levels, default, label
 ("shape", 0, 3, 4, 0, "0 aperture, 1 five-point star, 2 four-point star, 3 heart"),
 ("blades", 3, 18, 16, 14, "number of blades (matters with curvature under 1)"),
 ("curvature", 0, 1, 9, 1, "curvature of the blades; 1 = circle"),
 ("rotation", 0, 11/12, 12, 0, "rotation of the aperture, part of one blade"),
 ("squeeze", 1, 4, 61, 1, "height to width of a disc"),
 ("swirl", 0, 3, 61, 0, "clipping of the pupil towards the edge; above the value of the lens stretching along a circle"),
 ("edge", -1, 1, 41, 0, "-1 creamy, 0 flat, 1 bubble"),
 ("highlight", 0, 1, 17, 0.5, "boost of blurred highlights"),
 ("flareColor", 0, 27, 28, 1, "0 by the source, 1 blue, 2 amber, 3-26 hue in steps of 15 degrees, 27 by the look"),
 ("flareVariant", 0, 4, 5, 0, "0 thin line, 1 wide and soft, 2 double, 3 with ghosts (Arcanas: their own hybrid flare), 4 with a stretched ghost"),
]
TABLE = [
 # name, default, label
 ("flareGain", 0, "strength of the flare at 100 %"),
 ("flareLength", 0.5, "length of the streak at 100 %"),
 ("clipShape", 0, "0 cat's eye, 1 drop with a straight cut"),
 ("fringe", 0.2, "colour fringe of the discs"),
 ("fieldCurve", 0.2, "curvature of the focus plane"),
 ("flareThreshold", 1.5, "brightness threshold of a source in EV"),
 ("flareThickness", 0.2, "thickness of the line"),
 ("distortH", 0, "horizontal distortion, + barrel"),
 ("distortV", 0, "vertical distortion, + barrel"),
 ("bowV", 1, "how much horizontal distortion also acts along the height (bend of vertical lines)"),
 ("stretchV", 1, "how much vertical distortion also acts along the height (stretch at top and bottom)"),
 ("frontRadius", 0, "front aperture, radius in disc heights; 0 = swirl model"),
 ("frontAspect", 1, "front aperture, width to height"),
 ("frontMoveX", 0, "shift of the front aperture per picture height, horizontal"),
 ("frontMoveY", 0, "shift of the front aperture per picture height, vertical"),
 ("fullStop", 1.3, "full aperture, T number"),
 ("flareLens", 0, "own flare of variant 3: 0 none, 1 Arcana 32, 2 Arcana 45, 3 Arcana 75"),
 ("chroma", 0, "lateral chromatic aberration"),
 ("chromaAxis", 0, "0 radial, 1 horizontal only"),
 ("edgeSoft", 0, "softness of the edges"),
 ("vignette", 0, "vignette"),
 ("vignetteOpen", 2, "T from which stopping down reduces the vignette"),
 ("vignetteStops", 3, "stops after which the vignette falls no further"),
 ("vignetteRest", 0.4, "part of the vignette left when stopped down"),
 ("veil", 0, "veil, lowers contrast"),
 ("warmth", 0, "warmth of the lights, negative = colder"),
 ("discRim", 0, "thin brighter rim of the discs"),
 ("discRings", 0, "onion rings inside the discs"),
 ("discLean", 0, "uneven light of discs away from the centre"),
 ("squeezeEdge", 0, "how much discs narrow at the side of a 16:9 picture, share of squeeze above 1"),
 ("glow", 0.5, "glow of the glass around strong lights, 1 = old glass without modern coating"),
 ("astigmatism", 0, "discs behind the focus flatten along a circle towards the edge, discs in front along rays; 0 = fixed stretch"),
 ("softness", 0, "softness and fine glow of sharp detail wide open"),
 ("imageCircle", 0, "how far the measured vignette reaches, squared distance from the centre, 1 = corner of 16:9; beyond it the picture hardly darkens and discs of an astigmatic lens narrow no further; 0 = no limit"),
 ("nearest", 0.2, "closest focus in metres"),
 ("blurScale", 1, "smallest step of the blur size against the other lenses; the probe has a small lens and focuses in centimetres"),
]
# value of the sliders at 200 percent, the same for every lens; at 0 percent there is no effect at all
STRONG = dict(squeeze=2.85, swirl=2.25, flareGain=1, flareLength=1, distortH=0.3, distortV=0.42, bowV=2.2, stretchV=0, chroma=0.8, vignette=1.17)
# the same at 300 percent, for the sliders that go that far
EXTREME = dict(squeeze=4, swirl=3)
NONE = dict(squeeze=1)
# the strong vignette is at least this many times the lens's own one
DEEPER = 1.2
# glow of the glass at 200 percent of the halation slider
HALATION = 3.5
RELATIVE = dict(squeeze=["squeeze"], swirl=["swirl"], distortion=["distortH", "distortV"], chroma=["chroma"], vignette=["vignette"])
FLARE = [
 # slider, min, max, levels, default, label
 ("softness", 0, 100, 21, 50, "blur of the streaks, 50 = by the look"),
 ("sensitivity", 0, 100, 11, 50, "sensitivity to lights, 50 = by the look, 20 points = one EV"),
 ("streak", 0, 200, 21, 100, "main streak, 100 = by the look, 0 = off"),
 ("streakSize", 0, 200, 9, 100, "thickness of the streaks, 0 = 0.4 times, 200 = 2.5 times, equally bright"),
 ("side", 0, 200, 21, 100, "side streaks, 100 = by the look, 0 = off"),
 ("ghosts", 0, 200, 21, 100, "ghosts, 100 = by the look, 0 = off"),
 ("ghostSet", 0, 8, 9, 0, "ghost set, 0 = by the look, 1 to 8 chains from CHAINS"),
 ("variation", 0, 200, 9, 100, "variety of the ghosts, 0 = only discs and rings, 100 = as the set is designed, 200 = wild"),
 ("ghostSize", 0, 200, 9, 100, "size of the ghosts, 0 = half, 200 = double"),
 ("ghostSharp", 0, 100, 9, 50, "sharpness of the ghosts, 50 = by the look, 0 = no outline"),
 ("ghostBlur", 0, 100, 9, 0, "blur of the ghosts, 0 = by the look, 100 = completely blurred"),
 ("glow", 0, 200, 21, 100, "veil and glow, 100 = by the look, 0 = off"),
 ("halation", 0, 200, 21, 100, "halation, 100 = as the lens has it, 0 = off, 200 = strong, the same for every lens"),
 ("torch", 0, 200, 21, 0, "flashlight outside the picture, 0 = off"),
 ("torchX", -150, 150, 61, -112, "flashlight horizontally, 100 = right edge"),
 ("torchY", -150, 150, 61, -45, "flashlight vertically, 100 = bottom edge"),
 ("flareX", -100, 100, 41, 0, "shift of streaks and ghosts from the light horizontally, 100 = half the picture width"),
 ("flareY", -100, 100, 41, 0, "shift of streaks and ghosts from the light vertically, 100 = half the picture height, + down"),
 ("streakTurn", -90, 90, 37, 0, "rotation of the streaks in degrees clockwise, 90 = vertical"),
 ("torchTint", 0, 8, 9, 0, "colour of the flashlight: 0 by the look, 1 white, 2 warm, 3 candle, 4 blue, 5 cyan, 6 green, 7 purple, 8 red"),
]
# what the sliders mean at their default. gain and length multiply the flares of the lens; share, coating, accent and torchColor are colours
LOOKS = {
 "lens": dict(gain=100, length=100, softness=50, sensitivity=50, streak=100, side=100, ghosts=100, glow=100, ghostShift=0, ghostSet=2, ghostSharp=50, ghostBlur=0, torch=0, torchX=-112, torchY=-45, share=0, coating=(1, 1, 1), accent=(0.35, 0.9, 1), torchColor=(1, 1, 1)),
 "arcana": dict(gain=70, length=80, softness=45, sensitivity=50, streak=70, side=50, ghosts=70, glow=60, ghostShift=0, ghostSet=1, ghostSharp=55, ghostBlur=0, torch=0, torchX=-112, torchY=-45, share=0, coating=(1, 1, 1), accent=(0.35, 0.9, 1), torchColor=(1, 1, 1)),
 "candles": dict(gain=100, length=60, softness=75, sensitivity=65, streak=45, side=30, ghosts=110, glow=140, ghostShift=0, ghostSet=8, ghostSharp=45, ghostBlur=25, torch=0, torchX=-112, torchY=-45, share=0.5, coating=(1, 0.46, 0.1), accent=(1, 0.6, 0.35), torchColor=(1, 1, 1)),
 "oldglass": dict(gain=100, length=50, softness=90, sensitivity=55, streak=35, side=40, ghosts=170, glow=180, ghostShift=25, ghostSet=7, ghostSharp=40, ghostBlur=40, torch=80, torchX=115, torchY=-80, share=0.4, coating=(1, 0.68, 0.3), accent=(0.6, 1, 0.7), torchColor=(1, 0.78, 0.45)),
 "startrek": dict(gain=130, length=150, softness=50, sensitivity=60, streak=120, side=170, ghosts=90, glow=110, ghostShift=0, ghostSet=6, ghostSharp=50, ghostBlur=0, torch=90, torchX=-112, torchY=-45, share=0.85, coating=(0.1, 0.3, 1), accent=(1, 0.45, 0.8), torchColor=(1, 1, 1)),
 "scifi": dict(gain=130, length=200, softness=10, sensitivity=55, streak=170, side=110, ghosts=50, glow=50, ghostShift=-25, ghostSet=5, ghostSharp=80, ghostBlur=0, torch=0, torchX=-112, torchY=-45, share=0.95, coating=(0.08, 0.62, 1), accent=(0.4, 0.6, 1), torchColor=(1, 1, 1)),
}
LOOK_IDS = list(LOOKS)
# colours of the flashlight for torchTint 1 to 8
TORCH_TINTS = (1, 1, 1), (1, 0.78, 0.45), (1, 0.5, 0.16), (0.25, 0.5, 1), (0.2, 0.85, 1), (0.35, 1, 0.45), (0.7, 0.35, 1), (1, 0.18, 0.1)
IRIS, TAG = 1 + 16 * 8 * 12 + 3 * 12, 4096
# the irises of the menu behind the one of the lens itself: circle, 5, 6 and 8 blades, star, heart
IRISES = [dict(shape=0, curvature=1), dict(shape=0, blades=5, curvature=0.25), dict(shape=0, blades=6, curvature=0.25), dict(shape=0, blades=8, curvature=0.5), dict(shape=1), dict(shape=3)]
MENU_STOPS = 1.3, 1.5, 1.8, 2.1, 2.4, 2.8, 3.4, 4, 4.8, 5.6, 8, 11, 16
# coating colours of the menu
MENU_COLORS = 0, 1, 2, 3, 4, 6, 11, 15, 21, 27
BLUR = (0.001, 8.0, 240)
STEPS = 45
VIGNETTES = 41
STOPS, WIDEST, NARROWEST = 256, 1.3, 16.0
POINTS, TRIMS, NEAREST, FARTHEST, DISTANCES = 9, 81, 0.2, 200.0, 4096
FOCUS_CODES = POINTS * TRIMS + DISTANCES + 1
BY = {c[0]: c for c in PACKED}
PRESETS = json.loads((HERE / "presets_src.json").read_text())
IDS = list(PRESETS)
# the codes while playing
SHIFTS = 17
PLAY_A = [("squeeze", 61), ("preset", len(IDS)), ("ghostShift", SHIFTS)]
PLAY_P3 = [("strength", 21), ("length", 21), ("distortion", STEPS), ("highlight", 17)]
Q_FIELDS = [("swirl", 61), ("edge", 41), ("moving", 5), ("blur", BLUR[2])]
# photo mode. P3 and q are whole numbers. A and r are floats too: (2^23 + mantissa) * 2^(A_LIFT + exponent) and
# (2^21 + mantissa) * 2^exponent, which only change the scale of what the engine divides
A_LIFT, LIFTS = 1, 64
A_FIELDS = [("iris", 1 + len(IRISES) + 1), ("squeeze", 61), ("preset", len(IDS)), ("streak", 21), ("halation", 21), ("look", len(LOOKS))], [("torchX", 61)]
P3_FIELDS = [("highlight", 17), ("distortion", STEPS), ("strength", 21), ("flareX", 41)]
R_FIELDS = [("stop", 1 + len(MENU_STOPS)), ("softness", 21)], [("torchY", 61)]
# three more numbers travel as 32-bit floats of the form (2^23 + mantissa) * 2^(EXPONENT + exponent). Their last digit is worth
# at least 128, so the few units the engine adds to them are rounded away. The first one, in vDofParamsFocus1.x, carries everything
# about aberration, vignette and focus bracket, which therefore need no other number. The third one, in .z, reaches only the
# first pass, which hands it on in a texel
EXPONENT, EXPONENTS = 7, 96
S_FIELDS = [("chroma", STEPS), ("vignette", VIGNETTES), ("mark", 2), ("ghosts", 21), ("sensitivity", 11), ("ghostSet", 9)], [("variation", 9), ("ghostSharp", 9)]
T_FIELDS = [("length", 21), ("side", 21), ("glow", 21), ("torch", 21), ("flareY", 41)], [("flareColor", len(MENU_COLORS)), ("ghostSize", 9)]
U_FIELDS = [("streakTurn", 37), ("torchTint", 9), ("exposure", 73), ("contrast", 20), ("balance", 17)], [("streakSize", 9), ("ghostBlur", 9)]
# exposure in eighths of a stop from -4, contrast in twelfths of an octave from 21 below neutral, white balance in sixteenths from -1.
# Exposure and contrast are rounded down, so that white never comes back darker than it was. The lowest bit of the contrast is
# the sign of the third number, plus when it is set, as at neutral. That of the white balance is the sign of the second number,
# minus when it is set. The balance is rounded to the cold side: grey things left a little warm look like things around the sun
EXPOSURE_FROM, CONTRAST_FROM = -4, 21

# power windows: three codes each, the first field lowest; the last value of a field is the neutral one
WINDOWS = 4
WINDOW_FIELDS = [
 [("x", -100, 100, 201, 0), ("y", -100, 100, 201, 0), ("exposure", -3, 3, 61, 0), ("shape", 1, 6, 6, 1)],
 [("width", 0, 100, 61, 50), ("height", 0, 100, 61, 50), ("rotation", -90, 90, 101, 0), ("feather", 0, 100, 41, 50)],
 [("contrast", -100, 100, 41, 0), ("saturation", -100, 100, 41, 0), ("temperature", -100, 100, 41, 0), ("tint", -100, 100, 41, 0), ("outline", 0, 1, 2, 0)],
]

clamp = lambda v, lo, hi: max(lo, min(hi, v))
def quant(name, v):
    _, lo, hi, n, _, _ = BY[name]
    return clamp(math.floor((v - lo) / (hi - lo) * (n - 1) + 0.5), 0, n - 1)

def value(name, i):
    _, lo, hi, n, _, _ = BY[name]
    return lo + i * (hi - lo) / (n - 1)

def iris(p):
    s, b, c, r = (quant(n, p[n]) for n in ("shape", "blades", "curvature", "rotation"))
    if s: return 1537 + (s - 1) * 12 + r
    return 0 if c == 8 else 1 + (b * 8 + c) * 12 + r

def full(p):
    return {c[0]: c[4] for c in PACKED} | {c[0]: c[1] for c in TABLE} | p

def step(percent, steps=STEPS):
    return clamp(math.floor(percent * (steps - 1) / 200 + 0.5), 0, steps - 1)

def stop_code(t):
    return clamp(math.floor(math.log(clamp(t, WIDEST, NARROWEST) / WIDEST) / math.log(NARROWEST / WIDEST) * (STOPS - 1) + 0.5), 0, STOPS - 1)

def slide(percent, none, own, strong, extreme=None):
    """0 percent is no effect, 100 the lens itself, 200 the strong setting shared by all lenses, 300 the extreme one where there is one."""
    percent = clamp(percent, 0, 300 if extreme else 200)
    if percent > 200: return strong + (extreme - strong) * (percent - 200) / 100
    return none + (own - none) * percent / 100 if percent <= 100 else own + (strong - own) * (percent - 100) / 100

def vignette_percent(preset, percent, stop=None):
    """Slider sent to the shader. Stopping down takes away the shading by the barrel; the strong setting loses half as much."""
    p = full(PRESETS[IDS[preset - 1]]["values"]); own = p["vignette"]; strong = max(STRONG["vignette"], DEEPER * own)
    share = 1 - (1 - p["vignetteRest"]) * clamp(math.log2((stop or WIDEST) / p["vignetteOpen"]) / p["vignetteStops"], 0, 1)
    amount = slide(percent, 0, own * share, strong * (0.5 + 0.5 * share))
    return 100 * amount / own if amount <= own else 100 + 100 * (amount - own) / (strong - own)

def resolve(preset, modifiers=None):
    m = modifiers or {}
    p = full(PRESETS[IDS[preset - 1]]["values"]) | {k: v for k, v in m.get("set", {}).items() if k in BY}
    for slider, names in RELATIVE.items():
        for n in names:
            if n in BY: p[n] = slide(m.get(slider, 100), NONE.get(n, 0), p[n], STRONG[n], EXTREME.get(n))
    e = clamp(m.get("edge", 0), -1, 1)
    p["edge"] += (-1 - p["edge"]) * -e if e < 0 else (1 - p["edge"]) * e
    for n, lo, hi, *_ in PACKED: p[n] = clamp(p[n], lo, hi)
    return p

def trim_factor(t):
    t = clamp(t, -1, 1)
    return 1 + 0.2 * t * (0.35 + 0.65 * abs(t))

def focus_code(focus, nearest=NEAREST):
    f = focus if isinstance(focus, dict) else dict(metres=focus) if focus else {}
    trim = clamp(f.get("trim") or 0, -1, 1)
    if f.get("metres"):
        if f["metres"] >= FARTHEST and trim >= 0: return FOCUS_CODES - 1
        d = f["metres"] * trim_factor(trim)
        return POINTS * TRIMS + clamp(math.floor(math.log(max(d, nearest) / nearest) / math.log(FARTHEST / nearest) * (DISTANCES - 1) + 0.5), 0, DISTANCES - 1)
    return int(f.get("point") or 0) * TRIMS + math.floor((trim + 1) / 2 * (TRIMS - 1) + 0.5)

def corner_squares(aspect):
    """Squares of the frame corner as LensStretch in lens_core.hlsli takes them."""
    x = (0.49026 * aspect) ** 2
    if x > 1.3845: x = 1.3845 + 0.2 * (1 - math.exp((1.3845 - x) / 0.2))
    return x, 0.49026 ** 2

def distortion(preset, percent=100):
    """Horizontal stretch per x squared and y squared, then the vertical one."""
    s = step(percent) * 200 / (STEPS - 1); p = full(PRESETS[IDS[preset - 1]]["values"])
    bend = lambda v: (v["distortH"], v["distortH"] * v["bowV"], v["distortV"], v["distortV"] * v["stretchV"])
    return tuple(slide(s, 0, own, strong) for own, strong in zip(bend(p), bend(STRONG)))

def fov_scale(preset, percent=100, aspect=16 / 9):
    x, y = corner_squares(aspect); k = distortion(preset, percent)
    return 1 + max(k[0] * x + k[1] * y, k[2] * x + k[3] * y, 0)

def pack(fields, indices):
    acc = 0
    for n, levels in reversed(fields): acc = acc * levels + indices[n]
    return acc

def flare(preset, modifiers=None):
    """Settled flare settings in slider units. modifiers: flareGain and flareLength in percent, look (row of LOOKS) and flare, the sliders of FLARE."""
    m = modifiers or {}; own = PRESETS[IDS[preset - 1]]["values"]; chosen = m.get("set", {}); look = m.get("look", 0); L = LOOKS[LOOK_IDS[look]]
    s = {n: m.get("flare", {}).get(n, d) for n, _, _, _, d, _ in FLARE}; o = dict(s, look=look)
    for n in ("softness", "sensitivity", "ghostSharp"): o[n] = L[n] * s[n] / 50 if s[n] <= 50 else L[n] + (100 - L[n]) * (s[n] - 50) / 50
    for n in ("streak", "side", "ghosts", "glow"): o[n] = slide(s[n], 0, L[n], 200)
    o["ghostBlur"] = 100 - (100 - L["ghostBlur"]) * (100 - s["ghostBlur"]) / 100
    has = full(own)["flareGain"] > 0 or look > 0 or s["torch"] > 0 or "flareColor" in chosen
    o["strength"] = slide(m.get("flareGain", 100), 0, L["gain"], 200) if has else 0
    o["length"] = slide(m.get("flareLength", 100), 0, L["length"], 200)
    o["flareColor"] = chosen.get("flareColor", 27 if look else full(own)["flareColor"])
    return o

def place(v, lo, hi, levels):
    return clamp(math.floor((v - lo) / (hi - lo) * (levels - 1) + 0.5), 0, levels - 1)

def flare_indices(preset, modifiers=None):
    o = flare(preset, modifiers); c = o["flareColor"]
    return {n: place(o[n], lo, hi, lv) for n, lo, hi, lv, _, _ in FLARE} | dict(strength=step(o["strength"], 21), length=step(o["length"], 21), look=o["look"], flareColor=min(range(len(MENU_COLORS)), key=lambda k: abs(MENU_COLORS[k] - c)))

def picture_indices(modifiers=None):
    """What the sliders of the game do to the picture. picture: exposure in stops, contrast and balance as the variables of the game hold them."""
    p = (modifiers or {}).get("picture", {})
    contrast = clamp(math.floor(12 * math.log2(max(p.get("contrast", 0.5) + 0.5, 0.01)) + 0.01) + CONTRAST_FROM, 0, 39)
    balance = clamp(math.floor((p.get("balance", 0) + 1) * 16 + 0.45), 0, 32)
    return dict(exposure=clamp(math.floor((p.get("exposure", 0) - EXPOSURE_FROM) * 8 + 0.01), 0, 72), balance=balance // 2, half=balance % 2, contrast=contrast // 2, fine=contrast % 2)

def carried(fields, indices):
    """The float for one of the three numbers."""
    return float((2 ** 23 + pack(fields[0], indices)) * 2 ** (EXPONENT + pack(fields[1], indices)))

def flare_codes(preset, modifiers=None, focus=None):
    """Focus1.x, y and z: the three float numbers of photo mode."""
    m = modifiers or {}; f = focus if isinstance(focus, dict) else {}; i = flare_indices(preset, m) | picture_indices(m)
    i |= dict(vignette=step(vignette_percent(preset, m.get("vignette", 100), f.get("stop")), VIGNETTES), chroma=step(m.get("chroma", 100)), mark=int(bool(f.get("mark") and not f.get("metres"))))
    return carried(S_FIELDS, i), carried(T_FIELDS, i) * (1 - 2 * i["half"]), carried(U_FIELDS, i) * (2 * i["fine"] - 1)

def menu_iris(p, own):
    """Row of the menu for an iris: 0 the own one of the lens, which is also the answer for one the menu does not have."""
    c = iris(p)
    return 0 if c == iris(own) else next((k for k, v in enumerate(IRISES, 1) if iris(own | v) == c), 0)

def menu_stop(t):
    """Row of the menu for an aperture, 0 for the full one of the lens."""
    return 1 + min(range(len(MENU_STOPS)), key=lambda k: abs(math.log(clamp(t, WIDEST, NARROWEST) / MENU_STOPS[k]))) if t else 0

def codes(preset, modifiers, blur, focus=None, aspect=16 / 9):
    """A, P3, q, r: the four numbers in the constants of the focus."""
    m = modifiers or {}; p = resolve(preset, m); own = full(PRESETS[IDS[preset - 1]]["values"]); f = focus if isinstance(focus, dict) else {}
    i = {n: quant(n, p[n]) for n in BY}
    i |= flare_indices(preset, m); i["preset"] = preset - 1; i["distortion"] = step(m.get("distortion", 100))
    i["moving"] = 2 if f.get("game") else 3 * bool(f.get("scene")) + bool(f.get("moving"))
    b = clamp(blur / fov_scale(preset, m.get("distortion", 100), aspect) / own["blurScale"], BLUR[0], BLUR[1])
    i["blur"] = clamp(math.floor(math.log(b / BLUR[0]) / math.log(BLUR[1] / BLUR[0]) * (BLUR[2] - 1) + 0.5), 0, BLUR[2] - 1)
    if f.get("game"):
        i["ghostShift"] = place(LOOKS[LOOK_IDS[i["look"]]]["ghostShift"], -100, 100, SHIFTS)
        return TAG + iris(p) + IRIS * pack(PLAY_A, i), 1 + pack(PLAY_P3, i), pack(Q_FIELDS, i), focus_code(focus, own["nearest"]) + FOCUS_CODES * (1 + stop_code(f.get("stop") or p["fullStop"]))
    i |= dict(iris=menu_iris(p, own), stop=menu_stop(f.get("stop")))
    return ((2 ** 23 + pack(A_FIELDS[0], i)) * 2 ** (A_LIFT + pack(A_FIELDS[1], i)), 1 + pack(P3_FIELDS, i), pack(Q_FIELDS, i),
            (2 ** 21 + focus_code(focus, own["nearest"]) + FOCUS_CODES * (1 + pack(R_FIELDS[0], i))) * 2 ** pack(R_FIELDS[1], i))

def screen_code(preset, modifiers=None, focus=None):
    m = modifiers or {}; f = focus if isinstance(focus, dict) else {}
    if not preset: return 4096
    mark = 1 + int(f.get("point") or 0) if f.get("mark") and not f.get("metres") else 0
    vignette = step(vignette_percent(preset, m.get("vignette", 100), f.get("stop")), VIGNETTES)
    if f.get("game"): return 4096 + (len(IDS) + 1) * (preset - 1 + STEPS * (step(m.get("chroma", 100)) + STEPS * (vignette + VIGNETTES * (POINTS + 1))))
    c = 1 if f.get("moving") else 0
    for v, n in ((mark, POINTS + 1), (vignette, VIGNETTES), (step(m.get("chroma", 100)), STEPS), (step(m.get("distortion", 100)), STEPS)): c = c * n + v
    return 4096 + preset + (len(IDS) + 1) * c

def window_codes(window=None):
    """The three whole numbers of one power window, 0, 0, 0 when it is off."""
    if not (window or {}).get("shape"): return 0, 0, 0
    codes = []
    for fields in WINDOW_FIELDS:
        c = 0
        for name, lo, hi, n, own in reversed(fields): c = c * n + clamp(math.floor((window.get(name, own) - lo) / (hi - lo) * (n - 1) + 0.5), 0, n - 1)
        codes.append(c)
    return codes[0] + TAG, codes[1], codes[2]

TINY_LOWEST, TINY_STEPS, SWITCH_LOWEST = -40, 2**21, -7
def tiny_code(code, scale=1):
    """A whole number below 2^24 as a value too small to be seen in the picture. scale is what the game multiplies it with."""
    return (TINY_STEPS + code % TINY_STEPS) * 2.0**(code // TINY_STEPS + TINY_LOWEST - 21) / scale

def switch_code(code):
    """A whole number below 2^23 in the interlacing that starts the full-screen pass."""
    return (2**23 + code) * 2.0**(SWITCH_LOWEST - 23)

def tile_code(code):
    """A whole number behind the 4096 that lets the full-screen pass draw only the windows; the minus tells them apart."""
    return -4096 - code

vector = lambda v: f"float{len(v)}(" + ", ".join(f"{x:.6g}" for x in v) + ")"
def look_table(row): return "{ " + ", ".join(vector(looks.rows(l[3])[row]) for l in looks.LOOKS) + " }"

# colour look: profile (0 none), strength in percent and split tone as three whole numbers in the colour tint, a step is far below what a screen shows
LOOK_TAG, TINT_STEPS = 64, 2**20
def look_tint(profile=0, strength=100, split=0):
    """The colour tint of a look, 1, 1, 1 when nothing is to be seen."""
    if (profile < 1 or strength < 1) and split == 0: return 1.0, 1.0, 1.0
    return tuple(1 + c / TINT_STEPS for c in (LOOK_TAG + profile, clamp(math.floor(strength + 0.5), 0, looks.STRENGTHS - 1), clamp(math.floor(split + 0.5) + looks.SPLITS // 2, 0, looks.SPLITS - 1)))

def main():
    size = lambda f: math.prod(n for _, n in f)
    assert all(TAG + math.prod(f[3] for f in fields) <= 2**24 for fields in WINDOW_FIELDS) and math.prod(f[3] for f in WINDOW_FIELDS[2]) <= 2**23
    limits = dict(A=TAG + IRIS * size(PLAY_A), P3=1 + size(PLAY_P3), r=FOCUS_CODES * (STOPS + 1), photoA=size(A_FIELDS[0]), photoP3=1 + size(P3_FIELDS), q=size(Q_FIELDS), photoR=FOCUS_CODES * (1 + size(R_FIELDS[0])), screen=4096 + (len(IDS) + 1) * 2 * (POINTS + 1) * STEPS ** 2 * VIGNETTES, first=size(S_FIELDS[0]), second=size(T_FIELDS[0]), third=size(U_FIELDS[0]))
    assert all(size(f[1]) <= EXPONENTS for f in (S_FIELDS, T_FIELDS, U_FIELDS)) and all(size(f[1]) <= LIFTS for f in (A_FIELDS, R_FIELDS))
    assert all((BY[n][2] - BY[n][1]) * 20 == BY[n][3] - 1 for n in ("squeeze", "swirl"))
    assert PLAY_A[0][1] == dict(A_FIELDS[0])["squeeze"] == BY["squeeze"][3] and Q_FIELDS[0][1] == BY["swirl"][3]
    limited = dict(A=2 ** 24, P3=2 ** 20, r=2 ** 21, photoA=2 ** 23, photoP3=2 ** 20, q=3 * 2 ** 20, photoR=2 ** 21 - 64, screen=2 ** 24, first=2 ** 23, second=2 ** 23, third=2 ** 23)
    assert all(limits[k] <= limited[k] for k in limits), limits
    print("number of codes:", limits)
    num = lambda x: repr(round(float(x), 9))
    P = [full(p["values"]) for p in PRESETS.values()]
    vec = lambda names: ", ".join(f"float{len(names)}(" + ", ".join(num(p[n]) for n in names) + ")" for p in P)
    take = lambda n: f"LensTake(rest, {BY[n][3]}, {num(BY[n][1])}, {num(BY[n][2])})"
    BF = {f[0]: f for f in FLARE}; slider = lambda n: f"LensTake(rest, {BF[n][3]}, {num(BF[n][1] / 100)}, {num(BF[n][2] / 100)})"
    row = lambda names, w=None: ", ".join("float4(" + ", ".join(num(x) for n in names for x in (L[n] if isinstance(L[n], tuple) else (L[n],))) + ")" for L in LOOKS.values())
    levels = {f[0]: f[3] for fields in WINDOW_FIELDS for f in fields}
    pack_neutral = lambda: pack(U_FIELDS[0][2:], picture_indices())
    colours, plain = WINDOW_FIELDS[2][:4], 0
    for _, lo, hi, n, own in reversed(colours): plain = plain * n + round((own - lo) / (hi - lo) * (n - 1))
    share = lambda n, lo, hi: f"LensTake(code, {levels[n]}, {lo}, {hi})"
    h = f"""static const int LENS_PRESETS = {len(P)};
/// clipShape, fringe, fieldCurve, flareThickness of every lens
static const float4 LENS_TABLE_A[{len(P)}] = {{ {vec(["clipShape", "fringe", "fieldCurve", "flareThickness"])} }};
/// distortH, distortV, chroma, chromaAxis
static const float4 LENS_TABLE_B[{len(P)}] = {{ {vec(["distortH", "distortV", "chroma", "chromaAxis"])} }};
/// edgeSoft, vignette, veil, warmth
static const float4 LENS_TABLE_C[{len(P)}] = {{ {vec(["edgeSoft", "vignette", "veil", "warmth"])} }};
/// bowV, stretchV, flareLens, fullStop
static const float4 LENS_TABLE_D[{len(P)}] = {{ {vec(["bowV", "stretchV", "flareLens", "fullStop"])} }};
/// frontRadius, frontAspect, frontMoveX, frontMoveY
static const float4 LENS_TABLE_E[{len(P)}] = {{ {vec(["frontRadius", "frontAspect", "frontMoveX", "frontMoveY"])} }};
/// discRim, discRings, discLean, squeezeEdge
static const float4 LENS_TABLE_F[{len(P)}] = {{ {vec(["discRim", "discRings", "discLean", "squeezeEdge"])} }};
/// Strength of the glow around strong light
static const float LENS_TABLE_GLOW[{len(P)}] = {{ {", ".join(num(p["glow"]) for p in P)} }};
/// Swirl of every lens itself, in steps of the slider. The slider can go beyond it.
static const uint LENS_OWN_SWIRL[{len(P)}] = {{ {", ".join(str(quant("swirl", p["swirl"])) for p in P)} }};
/// How far blur across the circle around the centre departs from blur along it, as a fraction of LENS_MAX_COC in the corner
/// at full aperture for a swirl of 1, softness of what is in focus, and image circle
static const float3 LENS_TABLE_G[{len(P)}] = {{ {vec(["astigmatism", "softness", "imageCircle"])} }};
/// Nearest focus in metres, how many powers of two a step of the focus is, and the size of the smallest step of the blur
static const float3 LENS_TABLE_H[{len(P)}] = {{ {", ".join(f"float3({num(p['nearest'])}, {num(math.log2(FARTHEST / p['nearest']) / (DISTANCES - 1))}, {num(BLUR[0] * p['blurScale'])})" for p in P)} }};
/// flareGain, flareLength, flareColor, flareVariant. Lenses without flares get a moderate gain, for when flares are asked for.
static const float4 LENS_FLARE_OWN[{len(P)}] = {{ {", ".join("float4(" + ", ".join(num(x) for x in (p["flareGain"] or 0.4, p["flareLength"], p["flareColor"], p["flareVariant"])) + ")" for p in P)} }};
/// Coating colour of every look and how much of it covers the colour of the lamp. Row 0 follows the lens.
static const float4 LENS_LOOK_COATING[{len(LOOKS)}] = {{ {row(["coating", "share"])} }};
/// Second colour of every look, for the secondary streaks.
static const float3 LENS_LOOK_ACCENT[{len(LOOKS)}] = {{ {row(["accent"]).replace("float4", "float3")} }};
/// Colour of the flashlight outside the frame.
static const float3 LENS_LOOK_TORCH[{len(LOOKS)}] = {{ {row(["torchColor"]).replace("float4", "float3")} }};
/// How far the ghosts of every look spread, -1 to 1, and the chain they use.
static const float LENS_LOOK_SHIFT[{len(LOOKS)}] = {{ {", ".join(num(L["ghostShift"] / 100) for L in LOOKS.values())} }};
static const uint LENS_LOOK_CHAIN[{len(LOOKS)}] = {{ {", ".join(str(L["ghostSet"] - 1) for L in LOOKS.values())} }};
{chains.hlsl()}/// Codes for LensUnpackIris: the irises of the menu and the own ones of the lenses.
static const uint LENS_MENU_IRIS[{len(IRISES)}] = {{ {", ".join(str(iris(full({}) | v)) for v in IRISES)} }};
static const uint LENS_OWN_IRIS[{len(P)}] = {{ {", ".join(str(iris(p)) for p in P)} }};
/// The same for the apertures.
static const uint LENS_MENU_STOP[{len(MENU_STOPS)}] = {{ {", ".join(str(stop_code(t)) for t in MENU_STOPS)} }};
static const uint LENS_OWN_STOP[{len(P)}] = {{ {", ".join(str(stop_code(p["fullStop"])) for p in P)} }};
/// flareColor of every colour in the menu.
static const float LENS_MENU_COLOR[{len(MENU_COLORS)}] = {{ {", ".join(num(c) for c in MENU_COLORS)} }};
/// distortH, distortV, chroma, vignette at 200 percent, the same for every lens
static const float4 LENS_STRONG = float4({num(STRONG["distortH"])}, {num(STRONG["distortV"])}, {num(STRONG["chroma"])}, {num(STRONG["vignette"])});
/// bowV, stretchV at 200 percent
static const float2 LENS_STRONG_SHAPE = float2({num(STRONG["bowV"])}, {num(STRONG["stretchV"])});

/// Blur strength of the smallest step. It stands for no blur at all: the picture stays sharp up to its corners, whatever the lens.
static const float LENS_NO_BLUR = 1e-9;

/// The quality is the third field of the number q; the two before it have this many values together.
static const uint LENS_QUALITY_FROM = {Q_FIELDS[0][1] * Q_FIELDS[1][1]};

/// Our values are recognised by vDofParamsFocus1.w, which carries twice the number A. Original values stay below 100.
bool LensIsActive(float4 focus1)
{{
	return focus1.w >= 8192;
}}

/// a / b with the rounding error of the division removed, from products of 12-bit halves that are exact.
float LensDivide(float a, float b)
{{
	precise float result = a / b;
	precise float cr = 4097 * result;
	precise float rHigh = cr - (cr - result);
	precise float rLow = result - rHigh;
	precise float cb = 4097 * b;
	precise float bHigh = cb - (cb - b);
	precise float bLow = b - bHigh;
	precise float rest = (((a - rHigh * bHigh) - rHigh * bLow) - rLow * bHigh) - rLow * bLow;
	precise float corrected = result + rest / b;
	return corrected;
}}

/// The codes A, P3, q and r that lens_pack.lua sends through the focus constants. While playing all four are whole numbers. In a
/// photo A and r are floats whose exponents carry one value more; they come back with the exponent above the mantissa, A
/// with the highest bit set.
uint4 LensReadCodes(float4 focus0, float4 focus1)
{{
	precise float r = focus0.w * focus1.w;
	uint4 code = (uint4)round(float4(min(focus1.w, {2 ** 25}.0) * 0.5, 1 / focus0.x, LensDivide(-focus0.y, focus0.x) * 2048, min(r, {2 ** 21}.0)));
	[branch] if (focus1.w >= {2 ** 25}.0)
	{{
		uint bits = asuint(focus1.w);
		code.x = {2 ** 31}u | ((bits >> 23) - {127 + 23 + A_LIFT + 1}u) << 23 | (bits & {2 ** 23 - 1}u);
		uint lift = (asuint(r * {num(1 + 2 ** -20)}) >> 23) - {127 + 21}u;
		code.w = lift << 21 | ((uint)round(r * asfloat((127u - lift) << 23)) - {2 ** 21}u);
	}}
	return code;
}}

uint LensTakeIndex(inout uint code, uint levels)
{{
	uint index = code % levels;
	code /= levels;
	return index;
}}

float LensTake(inout uint code, uint levels, float lo, float hi)
{{
	return lo + LensTakeIndex(code, levels) * (hi - lo) / (levels - 1);
}}

/// Slider position 0..2: 0 is no effect, 1 the lens itself, 2 the strong setting shared by all lenses.
float LensSlide(float slider, float own, float strong)
{{
	return slider <= 1 ? own * slider : lerp(own, strong, slider - 1);
}}

/// Factors for LensStretch from distortH, distortV and bowV, stretchV.
float4 LensBend(float2 distort, float2 shape)
{{
	return float4(distort.x, distort.x * shape.x, distort.y, distort.y * shape.y);
}}

float4 LensDistortion(uint lens, float slider)
{{
	float4 own = LensBend(LENS_TABLE_B[lens].xy, LENS_TABLE_D[lens].xy);
	return slider <= 1 ? own * slider : lerp(own, LensBend(LENS_STRONG.xy, LENS_STRONG_SHAPE), slider - 1);
}}

/// Positions of the autofocus points in the finished picture, on the rule of thirds grid of the photo mode.
float2 LensFocusPoint(uint index)
{{
	static const float2 points[{POINTS}] = {{ float2(0.5, 0.5), float2(0.5, 1 / 3.0), float2(0.5, 2 / 3.0), float2(1 / 3.0, 0.5), float2(2 / 3.0, 0.5),
		float2(1 / 3.0, 1 / 3.0), float2(2 / 3.0, 1 / 3.0), float2(1 / 3.0, 2 / 3.0), float2(2 / 3.0, 2 / 3.0) }};
	return points[min(index, {POINTS - 1}u)];
}}

struct LensPhoto
{{
	LensParams lens;
	/// Squared focal length over T-stop times sensor height, in metres.
	float blurStrength;
	LensFocus focus;
	/// Lower quality while the camera moves.
	bool isMoving;
	/// Played instead of photographed: hands, weapons and the horse stay sharp.
	bool isGame;
	/// Photo of a paused scene, where things in front of the focus are blurred as little as while it runs.
	bool isScene;
	LensScreen glass;
	LensTone tone;
}};

/// UberPostParams2.y is the only constant of the full-screen pass that is not smoothed over time. The original value, a
/// grain scale, stays far below 1024.
bool LensScreenIsActive(float code)
{{
	return code >= 1024;
}}

/// 4096 leaves the image unchanged.
LensScreen LensUnpackScreen(float value)
{{
	uint rest = (uint)round(value) - 4096;
	uint preset = LensTakeIndex(rest, {len(P) + 1});
	float distortion = LensTake(rest, {STEPS}, 0, 2);
	float chroma = LensTake(rest, {STEPS}, 0, 2);
	float vignette = LensTake(rest, {VIGNETTES}, 0, 2);
	uint mark = LensTakeIndex(rest, {POINTS + 1});
	LensScreen S = (LensScreen)0;
	S.isMoving = rest > 0;
	S.isGame = preset == 0 && S.isMoving;
	if (preset > 0 || S.isGame)
	{{
		uint lens = min(S.isGame ? (uint)round(distortion * {(STEPS - 1) // 2}) : preset - 1, {len(P) - 1}u);
		if (S.isGame)
			distortion = 0;
		S.isActive = true;
		S.distortion = LensDistortion(lens, distortion);
		S.chroma = LensSlide(chroma, LENS_TABLE_B[lens].z, LENS_STRONG.z);
		S.chromaAxis = LENS_TABLE_B[lens].w;
		S.edgeSoft = LENS_TABLE_C[lens].x;
		S.vignette = LensSlide(vignette, LENS_TABLE_C[lens].y, max(LENS_STRONG.w, {num(DEEPER)} * LENS_TABLE_C[lens].y));
		S.imageCircle = LENS_TABLE_G[lens].z;
		S.veil = LENS_TABLE_C[lens].z;
		S.warmth = LENS_TABLE_C[lens].w;
		S.hasMark = mark > 0;
		S.mark = LensFocusPoint(max(mark, 1) - 1);
	}}
	return S;
}}

/// The sliders of the photo mode for the picture, from the fields exposure, contrast and balance of the third number and the signs of the third and the second one.
LensTone LensToneOf(uint code, uint fine, uint half_)
{{
	LensTone T;
	T.isPlain = code == {pack_neutral()}u && fine == {CONTRAST_FROM % 2}u && half_ == 0;
	T.stops = LensTakeIndex(code, {U_FIELDS[0][2][1]}) / 8.0 - {-EXPOSURE_FROM};
	T.contrast = exp2((2 * (int)LensTakeIndex(code, {U_FIELDS[0][3][1]}) + (int)fine - {CONTRAST_FROM}) / 12.0);
	float cold = {num(1 / 0.65)} * (1 - (2 * code + half_) / {U_FIELDS[0][4][1] - 1}.0);
	float x = 0.31271 - cold * (cold < 0 ? 0.1 : 0.05);
	float y = 2.87 * x - 3 * x * x - 0.275;
	float3 white = float3(x / y, 1, (1 - x - y) / y);
	T.balance = float3(dot(white, float3(0.7328, 0.4296, -0.1624)), dot(white, float3(-0.7036, 1.6975, 0.0061)), dot(white, float3(0.003, 0.0136, 0.9834))) / float3(0.949237, 1.03542, 1.08728);
	return T;
}}

/// Reads one of the three float numbers. Whole numbers in floats with a last digit of at least 128: x is the mantissa, y the
/// exponent. The ordinary values of the engine are far smaller; then isSent is false.
uint2 LensReadFlareCode(float value, out bool isSent)
{{
	uint bits = asuint(value) & {2 ** 31 - 1}u;
	isSent = bits >= {(127 + 23 + EXPONENT) << 23}u && bits < {(127 + 23 + EXPONENT + EXPONENTS) << 23}u;
	return uint2(bits & {2 ** 23 - 1}u, (bits >> 23) - {127 + 23 + EXPONENT}u);
}}

/// The third number, cut into parts that a 16 bit channel holds exactly. The engine gives it only to the first pass.
float4 LensPackThird(float value)
{{
	uint bits = asuint(value);
	return float4(bits & 2047, bits >> 11 & 2047, bits >> 22, 1);
}}

float LensUnpackThird(float4 texel)
{{
	uint3 parts = (uint3)round(texel.xyz);
	return texel.a > 0.5 ? asfloat(parts.x | parts.y << 11 | parts.z << 22) : 0;
}}

/// Colours of the flashlight that can be chosen instead of the one of the look.
static const float3 LENS_PLACE_TINTS[{len(TORCH_TINTS)}] = {{ {", ".join("float3(" + ", ".join(num(x) for x in c) + ")" for c in TORCH_TINTS)} }};

/// What the codes hold in the same way for photos and for playing, and everything the lens itself adds.
void LensUnpackLens(inout LensPhoto O, uint4 code, uint lens, uint focus, uint stop)
{{
	uint rest = code.z;
	O.lens.taller = LensTaller(O.lens.squeeze);
	uint swirl = LensTakeIndex(rest, {BY["swirl"][3]});
	uint ownSwirl = LENS_OWN_SWIRL[lens];
	O.lens.swirl = min(swirl, ownSwirl) * 2.0 / 40;
	O.lens.twist = (max(swirl, ownSwirl) - ownSwirl) / ({BY["swirl"][3] - 1}.0 - ownSwirl);
	O.lens.edge = {take("edge")};
	uint quality = LensTakeIndex(rest, 5);
	O.isMoving = quality > 0 && quality != 3;
	O.isGame = quality == 2;
	O.isScene = quality > 2;
	O.blurStrength = LENS_TABLE_H[lens].z * exp2(rest * {num(math.log2(BLUR[1] / BLUR[0]) / (BLUR[2] - 1))});
	float4 table = LENS_TABLE_A[lens];
	O.lens.clipShape = table.x;
	O.lens.fringe = table.y;
	O.lens.fieldCurve = table.z;
	O.lens.flareThickness = table.w;
	O.lens.frontStop = LENS_TABLE_E[lens];
	O.lens.flareLens = (uint)LENS_TABLE_D[lens].z;
	O.lens.disc = LENS_TABLE_F[lens];
	O.lens.astigmatism = LENS_TABLE_G[lens].x;
	O.lens.softness = LENS_TABLE_G[lens].y;
	O.lens.imageCircle = LENS_TABLE_G[lens].z;
	[flatten] if (rest == 0)
	{{
		O.blurStrength = LENS_NO_BLUR;
		O.lens.fieldCurve = 0;
		O.lens.softness = 0;
	}}
	O.lens.flareGain = LensSlide(O.lens.flare.strength, LENS_FLARE_OWN[lens].x, {num(STRONG["flareGain"])});
	O.lens.flareLength = LensSlide(O.lens.flare.length_, LENS_FLARE_OWN[lens].y, {num(STRONG["flareLength"])});
	O.lens.opening = min(LENS_TABLE_D[lens].w / ({num(WIDEST)} * exp2(stop * {num(math.log2(NARROWEST / WIDEST) / (STOPS - 1))})), 1);
	O.focus = (LensFocus)0;
	O.focus.nearest = min(LENS_TABLE_H[lens].x, 0.02);
	if (focus < {POINTS * TRIMS})
	{{
		float trim = (focus % {TRIMS}) * {num(2 / (TRIMS - 1))} - 1;
		O.focus.point_ = LensFocusPoint(focus / {TRIMS});
		O.focus.scale = 1 + 0.2 * trim * (0.35 + 0.65 * abs(trim));
	}}
	else
		O.focus.metres = focus >= {FOCUS_CODES - 1} ? 100000 : LENS_TABLE_H[lens].x * exp2((focus - {POINTS * TRIMS}.0) * LENS_TABLE_H[lens].y);
}}

void LensUnpackIris(inout LensParams L, uint iris)
{{
	L.blades = 14;
	L.curvature = 1;
	if (iris >= 1537)
	{{
		L.shape = 1 + (iris - 1537) / 12;
		L.rotation = ((iris - 1537) % 12) / 12.0;
	}}
	else if (iris > 0)
	{{
		L.blades = 3 + (iris - 1) / 96;
		L.curvature = ((iris - 1) / 12 % 8) / 8.0;
		L.rotation = ((iris - 1) % 12) / 12.0;
	}}
}}

/// The lens while playing. code is the result of LensReadCodes.
LensPhoto LensUnpackPlayed(uint4 code)
{{
	LensPhoto O = (LensPhoto)0;
	uint rest = code.x - {TAG};
	LensUnpackIris(O.lens, LensTakeIndex(rest, {IRIS}));
	O.lens.squeeze = 1 + LensTakeIndex(rest, {BY["squeeze"][3]}) * 2.0 / 40;
	uint lens = min(LensTakeIndex(rest, {len(P)}), {len(P) - 1}u);
	rest = code.y - 1;
	O.lens.flare.strength = LensTake(rest, 21, 0, 2);
	O.lens.flare.length_ = LensTake(rest, 21, 0, 2);
	O.lens.distortion = LensDistortion(lens, LensTake(rest, {STEPS}, 0, 2));
	O.lens.highlight = {take("highlight")};
	O.lens.flareColor = LENS_FLARE_OWN[lens].z;
	O.lens.flareVariant = LENS_FLARE_OWN[lens].w;
	O.lens.glow = LENS_TABLE_GLOW[lens];
	O.tone.isPlain = true;
	LensUnpackLens(O, code, lens, code.w % {FOCUS_CODES}, code.w / {FOCUS_CODES} - 1);
	O.lens.flare.coating = O.lens.flareColor < 0.5 ? float4(1, 1, 1, 0) : float4(LensFlareHue(O.lens.flareColor), 0.6);
	return O;
}}

/// Everything about a photo. code is the result of LensReadCodes, carried what vDofParamsFocus1.xyz bring: x the glass, y and z
/// more about the flares. Aberration, vignette and distortion need nothing but x, which may also hold the code of the
/// full-screen pass. A number that does not arrive leaves the flares as the lens and the look have them.
LensPhoto LensUnpackPhoto(uint4 code, float3 carried)
{{
	LensPhoto O = (LensPhoto)0;
	LensParams L = (LensParams)0;
	LensFlareSettings S = (LensFlareSettings)0;
	uint rest = code.x & {2 ** 23 - 1}u;
	uint iris = LensTakeIndex(rest, {A_FIELDS[0][0][1]});
	L.squeeze = 1 + LensTakeIndex(rest, {BY["squeeze"][3]}) * 2.0 / 40;
	uint lens = min(LensTakeIndex(rest, {len(P)}), {len(P) - 1}u);
	LensUnpackIris(L, iris > 0 ? LENS_MENU_IRIS[min(iris - 1, {len(IRISES) - 1}u)] : LENS_OWN_IRIS[lens]);
	S.streak = {slider("streak")};
	S.halation = {slider("halation")};
	S.look = min(LensTakeIndex(rest, {len(LOOKS)}), {len(LOOKS) - 1}u);
	rest = code.x >> 23 & {LIFTS - 1}u;
	S.torchPlace.x = {slider("torchX")};
	rest = code.y - 1;
	L.highlight = {take("highlight")};
	float distortion = LensTake(rest, {STEPS}, 0, 2);
	S.strength = LensTake(rest, 21, 0, 2);
	S.shift.x = {slider("flareX")};
	rest = code.w & {2 ** 21 - 1}u;
	uint focus = LensTakeIndex(rest, {FOCUS_CODES});
	rest -= 1;
	uint stop = LensTakeIndex(rest, {1 + len(MENU_STOPS)});
	stop = stop > 0 ? LENS_MENU_STOP[min(stop - 1, {len(MENU_STOPS) - 1}u)] : LENS_OWN_STOP[lens];
	S.softness = {slider("softness")};
	rest = code.w >> 21;
	S.torchPlace.y = {slider("torchY")};

	bool hasFirst, hasSecond, hasThird;
	uint2 first = LensReadFlareCode(carried.x, hasFirst);
	uint2 second = LensReadFlareCode(carried.y, hasSecond);
	uint2 third = LensReadFlareCode(carried.z, hasThird);
	S.ghosts = 1;
	S.sensitivity = 0.5;
	S.variation = 1;
	S.ghostSharp = 0.5;
	if (hasFirst)
	{{
		rest = first.x;
		O.glass.isActive = true;
		O.glass.distortion = LensDistortion(lens, distortion);
		O.glass.chroma = LensSlide(LensTake(rest, {STEPS}, 0, 2), LENS_TABLE_B[lens].z, LENS_STRONG.z);
		O.glass.chromaAxis = LENS_TABLE_B[lens].w;
		O.glass.edgeSoft = LENS_TABLE_C[lens].x;
		O.glass.vignette = LensSlide(LensTake(rest, {VIGNETTES}, 0, 2), LENS_TABLE_C[lens].y, max(LENS_STRONG.w, {num(DEEPER)} * LENS_TABLE_C[lens].y));
		O.glass.imageCircle = LENS_TABLE_G[lens].z;
		O.glass.veil = LENS_TABLE_C[lens].z;
		O.glass.warmth = LENS_TABLE_C[lens].w;
		O.glass.hasMark = LensTakeIndex(rest, 2) > 0;
		S.ghosts = {slider("ghosts")};
		S.sensitivity = {slider("sensitivity")};
		S.ghostSet = LensTakeIndex(rest, 9);
		rest = first.y;
		S.variation = {slider("variation")};
		S.ghostSharp = {slider("ghostSharp")};
	}}
	else if (LensScreenIsActive(carried.x) && carried.x < {2 ** 24}.0)
		O.glass = LensUnpackScreen(carried.x);
	L.distortion = O.glass.distortion;

	S.length_ = 1;
	S.side = 1;
	S.glow = 1;
	S.ghostSize = 1;
	L.flareColor = LENS_FLARE_OWN[lens].z;
	L.flareVariant = LENS_FLARE_OWN[lens].w;
	if (hasSecond)
	{{
		rest = second.x;
		S.length_ = LensTake(rest, 21, 0, 2);
		S.side = {slider("side")};
		S.glow = {slider("glow")};
		S.torch = {slider("torch")};
		S.shift.y = {slider("flareY")};
		rest = second.y;
		L.flareColor = LENS_MENU_COLOR[min(LensTakeIndex(rest, {len(MENU_COLORS)}), {len(MENU_COLORS) - 1}u)];
		S.ghostSize = {slider("ghostSize")};
	}}
	S.coating = LENS_LOOK_COATING[S.look];
	if (L.flareColor < 26.5)
		S.coating = L.flareColor < 0.5 ? float4(1, 1, 1, 0) : float4(LensFlareHue(L.flareColor), max(S.coating.a, 0.6));
	S.accent = LENS_LOOK_ACCENT[S.look];
	S.torchColor = LENS_LOOK_TORCH[S.look];
	S.ghostShift = LENS_LOOK_SHIFT[S.look];
	S.ghostSet = S.ghostSet > 0 ? S.ghostSet - 1 : LENS_LOOK_CHAIN[S.look];

	S.streakAxis = float2(1, 0);
	S.torchCoating = 1;
	S.streakSize = 1;
	uint tone = {pack_neutral()}u, fine = {CONTRAST_FROM % 2};
	if (hasThird)
	{{
		rest = third.x;
		int turn = (int)LensTakeIndex(rest, {BF["streakTurn"][3]}) - {BF["streakTurn"][3] // 2};
		if (turn != 0)
			sincos(radians({2 * BF["streakTurn"][2] // (BF["streakTurn"][3] - 1)}.0 * turn), S.streakAxis.y, S.streakAxis.x);
		uint tint = min(LensTakeIndex(rest, {BF["torchTint"][3]}), {len(TORCH_TINTS)}u);
		if (tint > 0)
		{{
			S.torchColor = LENS_PLACE_TINTS[tint - 1];
			S.torchCoating = 0.3;
		}}
		tone = rest;
		fine = 1 - (asuint(carried.z) >> 31);
		rest = third.y;
		S.streakSize = {slider("streakSize")};
		S.ghostBlur = {slider("ghostBlur")};
	}}
	O.tone = LensToneOf(tone, fine, hasSecond ? asuint(carried.y) >> 31 : 0);
	S.exposed = exp2(O.tone.stops * (O.tone.stops < 0 ? 1 : 0.5));
	S.streakSize = pow(2.5, S.streakSize - 1);
	S.ghostSize = exp2(S.ghostSize - 1);
	L.glow = LensSlide(S.halation, LENS_TABLE_GLOW[lens], {num(HALATION)});
	L.flare = S;
	O.lens = L;
	LensUnpackLens(O, code, lens, focus, stop);
	O.glass.isMoving = O.isMoving;
	O.glass.mark = O.focus.point_;
	return O;
}}

/// Power windows, applied one after another.
static const int LENS_WINDOWS = {WINDOWS};

/// Whole number below 2^24 in a parameter that must not show in the shader of the game: a value below 3e-10. The two lowest bits
/// absorb the rounding of parameters that the game multiplies on the way. 0 for every other value.
float LensTinyCode(float value)
{{
	uint code = ((asuint(value) + 2) >> 2) - {(TINY_LOWEST + 127) * TINY_STEPS}u;
	return code < {2**24}u ? code : 0;
}}

/// Whole number below 2^23 in the interlacing that starts the full-screen pass, which is then between {2**SWITCH_LOWEST:.4f} and {2 * 2**SWITCH_LOWEST:.4f}. 0
/// for every other value.
float LensSwitchCode(float value)
{{
	uint code = asuint(value) - {(SWITCH_LOWEST + 127) * 2**23}u;
	return code < {2**23}u ? code : 0;
}}

/// Whole number in UberPostParams2.y when that is below -4096. 0 for the codes of a lens.
float LensTileCode(float value)
{{
	return max(-value - 4096, 0);
}}

/// A first code of a power window below this is a value of the game itself and means no window.
static const float LENS_WINDOW_TAG = {TAG};

/// The three codes of one power window.
LensWindow LensUnpackWindow(float3 codes)
{{
	LensWindow W = (LensWindow)0;
	if (codes.x < LENS_WINDOW_TAG)
		return W;
	uint code = (uint)round(codes.x) - {TAG};
	W.centre.x = {share("x", 0, 1)};
	W.centre.y = {share("y", 1, 0)};
	uint stops = LensTakeIndex(code, {levels["exposure"]});
	W.stops = stops * 0.1 - 3;
	W.shape = code + 1;
	code = (uint)round(codes.y);
	W.size.x = 0.03 * pow(50, {share("width", 0, 1)});
	W.size.y = 0.03 * pow(50, {share("height", 0, 1)});
	float angle = radians({share("rotation", -90, 90)});
	W.turn = float2(cos(angle), sin(angle));
	W.feather = {share("feather", 0, 1)};
	code = (uint)round(codes.z);
	W.isPlain = stops == {(levels["exposure"] - 1) // 2} && code % {math.prod(f[3] for f in colours)} == {plain};
	W.contrast = {share("contrast", -0.5, 0.5)};
	W.saturation = {share("saturation", -1, 1)};
	W.balance = {share("temperature", -1, 1)} * float3(0.55, 0, -0.75);
	W.balance += {share("tint", -1, 1)} * float3(0.2, -0.3, 0.2);
	W.hasOutline = code > 0;
	return W;
}}

/// Colour look: which one, 0 for none, its strength from 0 to 1 and the split tone from -1 to 1.
struct LensLook
{{
	bool isOn;
	uint profile;
	float strength;
	float split;
}};

/// Contrast, its pivot, black and the way from black to white of every look, on the brightness of OKLab.
static const float4 LENS_LOOK_TONE[{len(looks.LOOKS)}] = {look_table(0)};
/// Matrix of the colours a and b.
static const float4 LENS_LOOK_COLOUR[{len(looks.LOOKS)}] = {look_table(1)};
/// Tint of dark and of bright parts.
static const float4 LENS_LOOK_TINT[{len(looks.LOOKS)}] = {look_table(2)};
/// Colour filter in front of the lens: colours along xy get brighter. z is added to the share of the colour in the brightest parts.
/// w is the share of a cold tint that skin does not take.
static const float4 LENS_LOOK_FILTER[{len(looks.LOOKS)}] = {look_table(3)};
/// Tint of dark and of bright parts at the left and at the right end of the split tone slider.
static const float4 LENS_LOOK_SPLIT[2] = {{ {vector([*looks.polar(looks.SPLIT_LEFT[0]), *looks.polar(looks.SPLIT_LEFT[1])])}, {vector([*looks.polar(looks.SPLIT[0]), *looks.polar(looks.SPLIT[1])])} }};
/// The same share for the split tone alone.
static const float LENS_LOOK_GUARD = {num(looks.NEUTRAL['guard'])};
/// Direction of the colour of skin.
static const float2 LENS_LOOK_SKIN = {vector(looks.polar((looks.SKIN, 1)))};

/// The look in the colour tint of the full-screen pass, which sits a few steps of 2^-20 above 1 then. Every other tint is one of the game.
LensLook LensUnpackLook(float3 tint)
{{
	LensLook O = (LensLook)0;
	float3 sent = (tint - 1) * {num(TINT_STEPS)};
	float3 code = round(sent);
	O.isOn = all(abs(sent - code) < 0.25) && all(code >= float3({LOOK_TAG}, 0, 0)) && all(code <= float3({LOOK_TAG + len(looks.LOOKS)}, {looks.STRENGTHS - 1}, {looks.SPLITS - 1}));
	O.profile = O.isOn ? (uint)code.x - {LOOK_TAG} : 0;
	O.strength = code.y / {num(looks.STRENGTHS - 1)};
	O.split = (code.z - {num(looks.SPLITS // 2)}) / {num(looks.SPLITS // 2)};
	return O;
}}"""
    core = HERE / "lens_core.hlsli"
    text = re.sub(r"// <pack>\n.*?// </pack>", lambda _: "// <pack>\n" + h + "\n// </pack>", core.read_text(), flags=re.S)
    core.write_text(text); (HERE / 'engine' / 'LensCore.cfi').write_text(text)

    lua = ["local Lens = {}", "", "Lens.controls = {"]
    lua += [f'  {n} = {{ min = {num(lo)}, max = {num(hi)}, levels = {lv}, default = {num(d)} }},' for n, lo, hi, lv, d, _ in PACKED]
    lua += ["}", "", f"local IRIS_CODES, TAG, STEPS, VIGNETTES = {IRIS}, {TAG}, {STEPS}, {VIGNETTES}", f"local LENSES, FOCUS_CODES, STOPS, WIDEST, NARROWEST = {len(P)}, {FOCUS_CODES}, {STOPS}, {num(WIDEST)}, {num(NARROWEST)}", f"local POINTS, TRIMS, DISTANCES = {POINTS}, {TRIMS}, {DISTANCES}",
            f"local FARTHEST, DEEPER = {num(FARTHEST)}, {num(DEEPER)}", "--- name, min, max, levels, neutral value; the first field of a code is the lowest", "local WINDOW_FIELDS = {",
            *("  { " + ", ".join(f'{{ "{n}", {lo}, {hi}, {lv}, {own} }}' for n, lo, hi, lv, own in fields) + " }," for fields in WINDOW_FIELDS), "}", "", "--- Ready colour looks, in the order of the shader.", "local LOOK_TAG = " + str(LOOK_TAG), "Lens.colourLooks = { " + ", ".join(f'"{l[0]}"' for l in looks.LOOKS) + " }", "", "Lens.presets = {"]
    for k, p in PRESETS.items():
        lua.append(f'  {{ id = "{k}", name = "{p["name"]}", values = {{ ' + ", ".join(f"{n} = {num(v)}" for n, v in full(p["values"]).items()) + " } },")
    lua += ["}", "", "--- Values at 200 percent, the same for every lens.", "Lens.strong = { " + ", ".join(f"{k} = {num(v)}" for k, v in STRONG.items()) + " }", "--- Values at 300 percent of the sliders that go that far.", "Lens.extreme = { " + ", ".join(f"{k} = {num(v)}" for k, v in EXTREME.items()) + " }",
            "", "--- Flare sliders beside gain and length, in the units of the menu.", "Lens.flareSliders = {"]
    lua += [f'  {n} = {{ min = {lo}, max = {hi}, levels = {lv}, default = {num(d)} }},' for n, lo, hi, lv, d, _ in FLARE]
    plain = ["gain", "length"] + [f[0] for f in FLARE if f[0] in LOOKS["lens"]]
    lua += ["}", "", "--- What the flare sliders mean at their defaults, look 0 first.", "Lens.looks = {"] + [f'  {"[0] = " if k == 0 else ""}{{ key = "{n}", ' + ", ".join(f"{x} = {num(L[x])}" for x in plain + ["ghostShift"]) + " }," for k, (n, L) in enumerate(LOOKS.items())]
    table = lambda v: "{ " + ", ".join(map(str, v)) + " }"
    layout = lambda fields: "{ " + ", ".join(f'{{ "{n}", {lv} }}' for n, lv in fields) + " }"
    lua += ["}", "", f"local LOOKS, EXPONENT, A_LIFT, SHIFTS, EXPOSURE_FROM, CONTRAST_FROM = {len(LOOKS)}, {EXPONENT}, {A_LIFT}, {SHIFTS}, {EXPOSURE_FROM}, {CONTRAST_FROM}", "--- The irises, apertures and colours of the menu.",
            "local IRISES = { " + ", ".join("{ " + ", ".join(f"{k} = {v}" for k, v in i.items()) + " }" for i in IRISES) + " }", f"local MENU_STOPS, MENU_COLORS = {table(MENU_STOPS)}, {table(MENU_COLORS)}",
            "--- Fields of the numbers a photo sends, name and levels, the lowest one first: mantissa, then exponent.", "local LAYOUT = {",
            *(f"  {k} = {{ {', '.join(layout(f) for f in fields)} }}," for k, fields in dict(a=A_FIELDS, p3=(P3_FIELDS,), r=R_FIELDS, first=S_FIELDS, second=T_FIELDS, third=U_FIELDS).items()), "}", """
local function clamp(value, low, high)
  if value ~= value then return low end
  return math.max(low, math.min(high, value))
end

local function index(name, value)
  local c = Lens.controls[name]
  return clamp(math.floor((value - c.min) / (c.max - c.min) * (c.levels - 1) + 0.5), 0, c.levels - 1)
end

local function step(percent, steps)
  steps = steps or STEPS
  return clamp(math.floor((percent or 100) * (steps - 1) / 200 + 0.5), 0, steps - 1)
end

local function stopCode(stop)
  local place = math.log(clamp(stop, WIDEST, NARROWEST) / WIDEST) / math.log(NARROWEST / WIDEST)
  return clamp(math.floor(place * (STOPS - 1) + 0.5), 0, STOPS - 1)
end

local function slide(percent, none, own, strong, extreme)
  percent = clamp(percent, 0, extreme and 300 or 200)
  if percent > 200 then return strong + (extreme - strong) * (percent - 200) / 100 end
  if percent <= 100 then return none + (own - none) * percent / 100 end
  return own + (strong - own) * (percent - 100) / 100
end

local function iris(p)
  local shape, rotation, curvature = index("shape", p.shape), index("rotation", p.rotation), index("curvature", p.curvature)
  if shape > 0 then return 1537 + (shape - 1) * 12 + rotation end
  if curvature == 8 then return 0 end
  return 1 + (index("blades", p.blades) * 8 + curvature) * 12 + rotation
end

--- Row of the menu for an iris: 0 the own one of the lens, which is also the answer for one the menu does not have.
local function menuIris(p, own)
  local code = iris(p)
  if code == iris(own) then return 0 end
  for i, changes in ipairs(IRISES) do
    local shaped = {}
    for _, name in ipairs({ "shape", "blades", "curvature", "rotation" }) do shaped[name] = changes[name] or own[name] end
    if iris(shaped) == code then return i end
  end
  return 0
end

--- Position of the closest value in a list. distance tells how far two values are apart.
local function closest(list, value, distance)
  local best = 1
  for i in ipairs(list) do
    if distance(list[i], value) < distance(list[best], value) then best = i end
  end
  return best
end

local function apart(a, b) return math.abs(a - b) end
local function stopsApart(a, b) return math.abs(math.log(clamp(b, WIDEST, NARROWEST) / a)) end

--- Packs index, levels pairs, the first one lowest.
local function pack(...)
  local fields, acc = { ... }, 0
  for i = #fields - 1, 1, -2 do acc = acc * fields[i + 1] + fields[i] end
  return acc
end

local function packed(p, name)
  return index(name, p[name]), Lens.controls[name].levels
end

--- Final values for a preset. modifiers: sliders in percent (squeeze, swirl; 0 = none, 100 = the lens, 200 = strong for every
--- lens, 300 = extreme), edge (-1 = cream, 0 = the lens, 1 = bubble) and set, a table of values that replace
--- the lens's own before the sliders apply, for example { shape = 3, flareColor = 2 }.
function Lens.resolve(presetIndex, modifiers)
  local preset = Lens.presets[presetIndex]
  if not preset then return nil end
  modifiers = modifiers or {}
  local p = {}
  for name, value in pairs(preset.values) do p[name] = value end
  for name, value in pairs(modifiers.set or {}) do
    if Lens.controls[name] then p[name] = value end
  end
  for _, name in ipairs({ "squeeze", "swirl" }) do
    p[name] = slide(modifiers[name] or 100, name == "squeeze" and 1 or 0, p[name], Lens.strong[name], Lens.extreme[name])
  end
  local edge = clamp(modifiers.edge or 0, -1, 1)
  if edge < 0 then p.edge = p.edge + (-1 - p.edge) * -edge else p.edge = p.edge + (1 - p.edge) * edge end
  for name, control in pairs(Lens.controls) do
    p[name] = clamp(p[name], control.min, control.max)
  end
  return p
end

local HALF_HEIGHT = 0.49026

--- How much the distortion stretches the picture sideways and upwards at a place of the field, given by its squares.
local function bend(preset, modifiers, x, y)
  local percent = step((modifiers or {}).distortion) * 200 / (STEPS - 1)
  local v, strong = preset.values, Lens.strong
  if x > 1.3845 then x = 1.3845 + 0.2 * (1 - math.exp((1.3845 - x) / 0.2)) end
  return 1 + slide(percent, 0, v.distortH * (x + v.bowV * y), strong.distortH * (x + strong.bowV * y)),
    1 + slide(percent, 0, v.distortV * (x + v.stretchV * y), strong.distortV * (x + strong.stretchV * y))
end

--- Factor for the tangent of half the field of view. The distortion squeezes the edges of the picture inwards; with the
--- wider view the scale in the centre stays the same. 1 with the lens off. aspect is width / height of the picture.
function Lens.fovScale(presetIndex, modifiers, aspect)
  local preset = Lens.presets[presetIndex]
  if not preset then return 1 end
  return math.max(1, bend(preset, modifiers, (HALF_HEIGHT * (aspect or 16 / 9)) ^ 2, HALF_HEIGHT ^ 2))
end

--- Where the distortion shows a place of the rendered picture and how much larger. x and y go from -1 to 1 across the picture.
function Lens.shown(presetIndex, modifiers, aspect, x, y)
  local preset = Lens.presets[presetIndex]
  if not preset then return x, y, 1 end
  local wide, scale = HALF_HEIGHT * aspect, Lens.fovScale(presetIndex, modifiers, aspect)
  local toX, toY = x * wide * scale, y * HALF_HEIGHT * scale
  local atX, atY, across, up = toX, toY, 1, 1
  for _ = 1, 16 do
    across, up = bend(preset, modifiers, atX ^ 2, atY ^ 2)
    atX, atY = atX + (toX / across - atX) * 0.75, atY + (toY / up - atY) * 0.75
  end
  return atX / wide, atY / HALF_HEIGHT, scale / up
end

local function focusCode(focus, nearest)
  local trim = clamp(focus.trim or 0, -1, 1)
  local base = POINTS * TRIMS
  if focus.metres and focus.metres > 0 then
    if focus.metres >= FARTHEST and trim >= 0 then return base + DISTANCES end
    local metres = focus.metres * (1 + 0.2 * trim * (0.35 + 0.65 * math.abs(trim)))
    local place = math.log(math.max(metres, nearest) / nearest) / math.log(FARTHEST / nearest)
    return base + clamp(math.floor(place * (DISTANCES - 1) + 0.5), 0, DISTANCES - 1)
  end
  return clamp(math.floor(focus.point or 0), 0, POINTS - 1) * TRIMS + math.floor((trim + 1) / 2 * (TRIMS - 1) + 0.5)
end

--- Flare settings in slider units. modifiers: flareGain and flareLength in percent, look = row of Lens.looks and flare, a table of
--- the sliders in Lens.flareSliders. Percent sliders multiply the look, softness, sensitivity and ghostSharp bend around their
--- middle, ghostBlur adds to that of the look, all others are taken as they are. A lens without flares gets them only when
--- something was chosen.
function Lens.flare(presetIndex, modifiers)
  modifiers = modifiers or {}
  local own, chosen, sliders = Lens.presets[presetIndex].values, modifiers.set or {}, modifiers.flare or {}
  local index = clamp(math.floor(modifiers.look or 0), 0, LOOKS - 1)
  local look, o = Lens.looks[index], { look = index }
  for name, slider in pairs(Lens.flareSliders) do o[name] = clamp(sliders[name] or slider.default, slider.min, slider.max) end
  for _, name in ipairs({ "softness", "sensitivity", "ghostSharp" }) do
    o[name] = o[name] <= 50 and look[name] * o[name] / 50 or look[name] + (100 - look[name]) * (o[name] - 50) / 50
  end
  for _, name in ipairs({ "streak", "side", "ghosts", "glow" }) do o[name] = slide(o[name], 0, look[name], 200) end
  o.ghostBlur = 100 - (100 - look.ghostBlur) * (100 - o.ghostBlur) / 100
  local isWanted = own.flareGain > 0 or index > 0 or o.torch > 0 or chosen.flareColor
  o.strength = isWanted and slide(modifiers.flareGain or 100, 0, look.gain, 200) or 0
  o.length = slide(modifiers.flareLength or 100, 0, look.length, 200)
  o.flareColor = chosen.flareColor or index > 0 and 27 or own.flareColor
  return o
end

--- Vignette slider sent to the shader. Stopping down takes away the shading by the barrel; the strong setting loses half as much.
local function vignettePercent(presetIndex, percent, stop)
  local v = Lens.presets[presetIndex].values
  local strong = math.max(Lens.strong.vignette, DEEPER * v.vignette)
  local closed = math.log((stop or WIDEST) / v.vignetteOpen) / math.log(2) / v.vignetteStops
  local share = 1 - (1 - v.vignetteRest) * clamp(closed, 0, 1)
  local amount = slide(percent or 100, 0, v.vignette * share, strong * (0.5 + 0.5 * share))
  if amount <= v.vignette then return 100 * amount / v.vignette end
  return 100 + 100 * (amount - v.vignette) / (strong - v.vignette)
end

local function place(value, low, high, levels)
  return clamp(math.floor((value - low) / (high - low) * (levels - 1) + 0.5), 0, levels - 1)
end

--- Rows of the flare sliders, of the picture sliders of the game and of the look, for LAYOUT.
local function flareRows(presetIndex, modifiers)
  local o, rows = Lens.flare(presetIndex, modifiers), {}
  for name, s in pairs(Lens.flareSliders) do rows[name] = place(o[name], s.min, s.max, s.levels) end
  rows.strength, rows.length, rows.look = step(o.strength, 21), step(o.length, 21), o.look
  rows.flareColor = closest(MENU_COLORS, o.flareColor, apart) - 1
  local picture = modifiers.picture or {}
  rows.exposure = clamp(math.floor(((picture.exposure or 0) - EXPOSURE_FROM) * 8 + 0.01), 0, 72)
  local contrast = clamp(math.floor(12 * math.log(math.max((picture.contrast or 0.5) + 0.5, 0.01)) / math.log(2) + 0.01) + CONTRAST_FROM, 0, 39)
  rows.contrast, rows.fine = math.floor(contrast / 2), contrast % 2
  local balance = clamp(math.floor(((picture.balance or 0) + 1) * 16 + 0.45), 0, 32)
  rows.balance, rows.half = math.floor(balance / 2), balance % 2
  return rows
end

local function packRows(fields, rows)
  local acc = 0
  for i = #fields, 1, -1 do acc = acc * fields[i][2] + rows[fields[i][1]] end
  return acc
end

--- A float that keeps its value when the engine adds a few units to it.
local function carried(fields, rows)
  return (8388608 + packRows(fields[1], rows)) * 2 ^ (EXPONENT + packRows(fields[2], rows))
end

--- The three float numbers of a photo, for r_dofMinZ, r_dofMinZScale and r_dofMinZBlendMult. The first one alone carries
--- aberration, vignette and focus bracket. focus as for Lens.build. modifiers.picture tells what the game has done to the
--- picture: exposure in stops, contrast and balance as wh_r_ExposureBias, r_Contrast and wh_r_WhiteBalance hold them.
function Lens.flareCodes(presetIndex, modifiers, focus)
  modifiers, focus = modifiers or {}, focus or {}
  local rows = flareRows(presetIndex, modifiers)
  local isManual = focus.metres and focus.metres > 0
  rows.vignette = step(vignettePercent(presetIndex, modifiers.vignette, focus.stop), VIGNETTES)
  rows.chroma = step(modifiers.chroma)
  rows.mark = focus.mark and not isManual and 1 or 0
  return carried(LAYOUT.first, rows), carried(LAYOUT.second, rows) * (1 - 2 * rows.half), carried(LAYOUT.third, rows) * (2 * rows.fine - 1)
end

--- The numbers A, P3, q, r. While playing they are whole numbers. In a photo A and r are floats whose exponents carry one value
--- more, which only changes the scale of what the engine divides.
function Lens.codes(presetIndex, modifiers, blurMetres, focus, aspect)
  modifiers, focus = modifiers or {}, focus or {}
  local p, own = Lens.resolve(presetIndex, modifiers), Lens.presets[presetIndex].values
  local blur = clamp(blurMetres / Lens.fovScale(presetIndex, modifiers, aspect) / own.blurScale, 0.001, 8)
  local blurIndex = clamp(math.floor(math.log(blur / 0.001) / math.log(8 / 0.001) * 239 + 0.5), 0, 239)
  local squeeze, squeezes = packed(p, "squeeze")
  local highlight, highlights = packed(p, "highlight")
  local swirl, swirls = packed(p, "swirl")
  local edge, edges = packed(p, "edge")
  local q = pack(swirl, swirls, edge, edges, focus.game and 2 or (focus.scene and 3 or 0) + (focus.moving and 1 or 0), 5, blurIndex, 240)
  if focus.game then
    local flare = Lens.flare(presetIndex, modifiers)
    return TAG + iris(p) + IRIS_CODES * pack(squeeze, squeezes, presetIndex - 1, LENSES, place(Lens.looks[flare.look].ghostShift, -100, 100, SHIFTS), SHIFTS),
      1 + pack(step(flare.strength, 21), 21, step(flare.length, 21), 21, step(modifiers.distortion), STEPS, highlight, highlights),
      q,
      focusCode(focus, own.nearest) + FOCUS_CODES * (1 + stopCode(focus.stop or own.fullStop))
  end
  local rows = flareRows(presetIndex, modifiers)
  rows.iris, rows.squeeze, rows.preset, rows.highlight, rows.distortion = menuIris(p, own), squeeze, presetIndex - 1, highlight, step(modifiers.distortion)
  rows.stop = focus.stop and closest(MENU_STOPS, focus.stop, stopsApart) or 0
  return (8388608 + packRows(LAYOUT.a[1], rows)) * 2 ^ (A_LIFT + packRows(LAYOUT.a[2], rows)),
    1 + packRows(LAYOUT.p3[1], rows),
    q,
    (2097152 + focusCode(focus, own.nearest) + FOCUS_CODES * (1 + packRows(LAYOUT.r[1], rows))) * 2 ^ packRows(LAYOUT.r[2], rows)
end

--- FilterArtifacts_GrainTile (UberPostParams2.y). 4096 leaves the image unchanged. While playing, the lens number is 0 and the
--- lens takes the place of the distortion, which is always 0 then.
function Lens.screen(presetIndex, modifiers, focus)
  if not Lens.presets[presetIndex] then return 4096 end
  modifiers, focus = modifiers or {}, focus or {}
  local vignette = step(vignettePercent(presetIndex, modifiers.vignette, focus.stop), VIGNETTES)
  if focus.game then
    return 4096 + pack(0, LENSES + 1, presetIndex - 1, STEPS, step(modifiers.chroma), STEPS, vignette, VIGNETTES, 0, POINTS + 1, 1, 2)
  end
  local isManual = focus.metres and focus.metres > 0
  local mark = focus.mark and not isManual and 1 + clamp(math.floor(focus.point or 0), 0, POINTS - 1) or 0
  return 4096 + pack(presetIndex, LENSES + 1, step(modifiers.distortion), STEPS, step(modifiers.chroma), STEPS, vignette, VIGNETTES, mark, POINTS + 1, focus.moving and 1 or 0, 2)
end

--- One power window as three whole numbers for the full-screen pass; 0, 0, 0 when shape is 0 or missing. shape: 1 ellipse,
--- 2 outside it, 3 rectangle, 4 outside it, 5 gradient from the top, 6 from the bottom. x, y, width, height, rotation, feather,
--- exposure, contrast, saturation, temperature and tint are the values of the sliders, outline is a boolean.
function Lens.window(window)
  if not window or (window.shape or 0) < 1 then return 0, 0, 0 end
  local codes = {}
  for i, fields in ipairs(WINDOW_FIELDS) do
    local code = 0
    for j = #fields, 1, -1 do
      local name, low, high, levels, own = unpack(fields[j])
      local value = name == "outline" and (window.outline and 1 or 0) or window[name] or own
      code = code * levels + clamp(math.floor((value - low) / (high - low) * (levels - 1) + 0.5), 0, levels - 1)
    end
    codes[i] = code
  end
  return codes[1] + TAG, codes[2], codes[3]
end

--- A whole number below 2^24 as a value too small to be seen in the picture of the game. scale is what the game multiplies the
--- parameter with on the way to the shader.
function Lens.tinyCode(code, scale)
  return (2097152 + code % 2097152) * 2 ^ (math.floor(code / 2097152) - 61) / scale
end

--- A whole number below 2^23 in the interlacing that starts the full-screen pass, always between 0.0078 and 0.0157.
function Lens.switchCode(code)
  return (8388608 + code) * 2 ^ -30
end

--- A whole number in the grain tile, instead of the 4096 that lets the full-screen pass draw only the windows.
function Lens.tileCode(code)
  return -4096 - code
end

--- Colour look for the tint of the full-screen pass: profile 0 for none or a row of Lens.colourLooks, strength 0 to 100, split tone -100 to
--- 100. nil when the picture is to stay as it is.
function Lens.tint(profile, strength, split)
  strength, split = clamp(math.floor((strength or 100) + 0.5), 0, 100), clamp(math.floor((split or 0) + 0.5), -100, 100)
  if not Lens.colourLooks[profile] or strength < 1 then profile, strength = 0, 0 end
  if profile < 1 and split == 0 then return nil end
  return { x = 1 + (LOOK_TAG + profile) * 2 ^ -20, y = 1 + strength * 2 ^ -20, z = 1 + (split + 100) * 2 ^ -20 }
end

--- B for Focus1.w / 2: boost * f^2 / (T * sensor height) in metres, from the vertical field of view in degrees the lens
--- should have, before fovScale is applied.
function Lens.blurStrength(verticalFov, tStop, boost)
  local sensorHeight = 0.024
  local focal = sensorHeight / 2 / math.tan(math.rad(clamp(verticalFov, 1, 170)) / 2)
  return clamp((boost or 1) * focal * focal / (clamp(tStop, 0.7, 64) * sensorHeight), 0.0001, 8)
end

--- Photo mode. blurMetres comes from Lens.blurStrength. focus = { point = 0..8 (autofocus point: centre, top, bottom, left,
--- right, top left, top right, bottom left, bottom right), metres = manual distance that switches autofocus off (200 =
--- infinity), trim = -1..1 (shifts either by up to 20 percent), stop = T number of the aperture (1.3..16, the lens's own
--- full aperture when missing), mark = draw the focus bracket, moving = preview quality, scene = blur things in front as little as while playing }.
--- aspect = width / height of the rendered picture, 16 / 9 when left out; it only affects fovScale and the matching blur.
--- An unknown preset (0 = lens off) gives only the neutral screen value and fovScale 1.
function Lens.build(presetIndex, modifiers, blurMetres, focus, aspect)
  if type(focus) == "number" then focus = { metres = focus } end
  local out = { screen = Lens.screen(presetIndex, modifiers, focus), fovScale = Lens.fovScale(presetIndex, modifiers, aspect) }
  if not Lens.presets[presetIndex] then return out end
  local a, p3, q, r = Lens.codes(presetIndex, modifiers, blurMetres or 0.001, focus, aspect)
  out.blurAmount = a
  out.focusMin = r
  out.focusMax = q / 2048 - p3
  out.focusLimit = q / 2048
  out.first, out.second, out.third = Lens.flareCodes(presetIndex, modifiers, focus)
  return out
end

return Lens"""]
    (HERE / "lens_pack.lua").write_text("\n".join(lua) + "\n")
    (HERE / "presets.json").write_text(json.dumps({k: {**p, "values": full(p["values"]), "code": list(codes(i + 1, {}, 0.1, 3.0)) + list(flare_codes(i + 1))} for i, (k, p) in enumerate(PRESETS.items())}, ensure_ascii=False, indent=1))
    md = ["| control | range | step | default | 200 % | 300 % | meaning |", "|---|---|---|---|---|---|---|"]
    for n, lo, hi, lv, d, label in PACKED: md.append(f"| `{n}` | {lo:g} to {hi:.3g} | {(hi-lo)/(lv-1):.3g} | {d:g} | {STRONG.get(n, '')} | {EXTREME.get(n, '')} | {label} |")
    for n, d, label in TABLE: md.append(f"| `{n}` | lens table only | | {d:g} | {STRONG.get(n, '')} | {EXTREME.get(n, '')} | {label} |")
    md += ["", "| flare slider | range | step | default | meaning |", "|---|---|---|---|---|", "| `flareGain`, `flareLength` | 0 to 200 | 10 | 100 | strength and length, 100 = by the lens and the look |"]
    for n, lo, hi, lv, d, label in FLARE: md.append(f"| `{n}` | {lo} to {hi} | {(hi - lo) / (lv - 1):.3g} | {d:g} | {label} |")
    plain = [k for k in LOOKS["lens"]]
    md += ["", "| flare look | " + " | ".join(LOOK_IDS) + " |", "|---|" + "---|" * len(LOOKS)] + [f"| `{n}` | " + " | ".join(str(L[n]) for L in LOOKS.values()) + " |" for n in plain]
    md += ["", "| control | " + " | ".join(p["name"] for p in PRESETS.values()) + " |", "|---|" + "---|" * len(PRESETS)]
    for n in list(BY) + [c[0] for c in TABLE]:
        md.append(f"| `{n}` | " + " | ".join(f'{(value(n, quant(n, p[n])) if n in BY else p[n]):.3g}' for p in P) + " |")
    ts = [1.3, 1.5, 1.8, 2.1, 2.4, 2.8, 3.4, 4, 4.8, 5.6, 8, 11, 16]
    md += ["", "## Aperture: `focus.stop`", "",
           "`Lens.build(preset, modifiers, blurMetres, focus, aspect)`, field `focus.stop`:", "",
           f"- **Value:** the T number as the menu shows it, for example `2.1`. No unit, neither an index nor f/.",
           f"- **Range:** {WIDEST:g} to {NARROWEST:g}. Values outside are clamped.",
           f"- **When missing** (`nil`): the full aperture of the lens ({', '.join(p['name'] + ' T' + format(full(p['values'])['fullStop'], 'g') for p in PRESETS.values())}). A number instead of the `focus` table does the same.",
           f"- **Precision:** {STOPS} steps, one is {100 * ((NARROWEST / WIDEST) ** (1 / (STOPS - 1)) - 1):.1f} %. The list of the menu arrives as " + ", ".join(f"{t:g} as {WIDEST * (NARROWEST / WIDEST) ** (stop_code(t) / (STOPS - 1)):.2f}" for t in ts) + ".",
           "- **What it does:** with the three Arcanas it reduces the cut of the discs and shortens the dashes and the veil of the flare. An aperture wider than the full one counts as full. Other lenses keep their shape.",
           "- **What it does not:** the size of the blur. That is `blurMetres`, so `Lens.blurStrength(fov, T, boost)`. Send the same T to both.", "",
           "## Order of the lenses", "", "0 off, " + ", ".join(f"{i} `{k}`" for i, k in enumerate(IDS, 1)) + "."]
    (HERE / "CONTROLS.md").write_text("\n".join(md) + "\n")

if __name__ == "__main__":
    main()
