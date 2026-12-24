"""profile_mirror.py -- f_util_profile in NumPy: jit.dimop's average, maximum or minimum of each row or column, then package/javascript/
profile_rows.js and profile_cols.js: the brightness of `res` slabs, drawn out to 128 values.

test_profile_mirror.py holds `profile` to both scripts under Node.  Not here: jit.dimop itself, char rounding, and the fixed 640 pixel step the
patcher gives it.  `profile` takes red, green and blue, which the scripts read from planes 0 to 2.  A Jitter matrix holds alpha in plane 0, so
in Max the weights may fall on alpha, red and green (read from the code, not checked in Max; docs/f-reference/f_util_profile.md).
"""
import numpy as np

OUT, WEIGHTS = 128, np.array([.299, .587, .114])
OPS = {"avg": np.mean, "max": np.max, "min": np.min}


def lines(tex, axis, op="avg"):
    """tex (h, w, c) in 0 to 1 to one color a row (axis 0) or a column (axis 1)"""
    return OPS[op](tex[..., :3], axis=1 - axis)


def profile(rgb, res=64):
    """rgb (n, 3) to 128 values: the brightness of the line in the middle of each of `res` slabs, joined by straight lines"""
    n, res = len(rgb), max(1, min(OUT, int(res + .5)))
    at = np.floor(np.arange(res) * (n / res) + n / res / 2).astype(int)
    slab = rgb[np.minimum(at, n - 1)] @ WEIGHTS
    return np.interp(np.arange(OUT) * (res - 1) / (OUT - 1), np.arange(res), slab)


def read(p, x):
    """What a shader gets from the 128 texel profile at x in 0 to 1, blended between texels"""
    return np.interp(np.asarray(x) * OUT - .5, np.arange(OUT), p)
