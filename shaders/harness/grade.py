"""grade.py: what exposure, contrast, saturation and white balance of the photo mode do to a captured picture, with the curves of the game: exposure and saturation before the film curve (HDRPostProcess.cfx), white balance and contrast on the finished display values."""
import numpy as np
S, LS, LA, TS, TN, TD, WHITE = .22, .3, .1, .2, .01, .3, 6.
hable = lambda c: (c * (S * c + LS * LA) + TS * TN) / (c * (S * c + LS) + TS * TD) - TN / TD
encode = lambda x: np.where(x <= .0031308, 12.92 * x, 1.055 * np.maximum(x, 1e-9) ** (1 / 2.4) - .055)
decode = lambda x: np.where(x <= .04045, x / 12.92, ((x + .055) / 1.055) ** 2.4)
def light(display):
    y = decode(np.clip(display, 0, 1)) * hable(WHITE) + TN / TD; a, b, c = S * (y - 1), LS * (y - LA), TS * (TD * y - TN)
    return np.maximum((-b - np.sqrt(np.maximum(b * b - 4 * a * c, 0))) / (2 * a), 0)
LIN = np.array([[.390405, .549941, .00892632], [.0708416, .963172, .00135775], [.0231082, .128021, .936245]]); BACK = np.array([[2.85847, -1.62879, -.024891], [-.210182, 1.1582, .000324281], [-.041812, -.118169, 1.06867]])
def balance_factors(v):
    t = -v / .65; x = .31271 - t * (.1 if t < 0 else .05); y = 2.87 * x - 3 * x * x - .275; X, Z = x / y, (1 - x - y) / y
    return np.array([.949237 / (.7328 * X + .4296 - .1624 * Z), 1.03542 / (-.7036 * X + 1.6975 + .0061 * Z), 1.08728 / (.003 * X + .0136 + .9834 * Z)])
def grade(display, exposure=0, contrast=.5, saturation=1, balance=0, core=1.):
    """core: how much brighter than white the burnt out middle of a lamp really is."""
    d = display.astype(np.float64); L = light(d); t = np.clip((d[..., 1:2] - .96) / .04, 0, 1); L = L * (1 + (core - 1) * t * t * (3 - 2 * t)) * 2. ** exposure
    lum = (L @ [.2126, .7152, .0722])[..., None]; L = np.maximum(lum + saturation * (L - lum), 0)
    o = encode(np.clip(hable(L) / hable(WHITE), 0, 1))
    if balance: o = ((o @ LIN.T) * balance_factors(balance)) @ BACK.T
    return np.clip((o - .5) * (contrast + .5) + .5, 0, 1).astype(np.float32)
