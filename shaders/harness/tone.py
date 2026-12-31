import numpy as np

def tonemap(a, exposure=1.0):
    x = np.maximum(np.nan_to_num(a, nan=1e4, posinf=1e4), 0) * exposure
    m = np.array([[.59719, .35458, .04823], [.07600, .90834, .01566], [.02840, .13383, .83777]], np.float32)
    n = np.array([[1.60475, -.53108, -.07367], [-.10208, 1.10813, -.00605], [-.00327, -.07276, 1.07602]], np.float32)
    x = x @ m.T; x = (x * (x + 0.0245786) - 0.000090537) / (x * (0.983729 * x + 0.4329510) + 0.238081)
    x = np.clip(x @ n.T, 0, 1)
    return (np.where(x < .0031308, 12.92 * x, 1.055 * x ** (1 / 2.4) - .055) * 255 + .5).astype(np.uint8)

