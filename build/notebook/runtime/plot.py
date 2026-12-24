"""plot.py -- curves and shapes drawn into a float image (h, w, 3) in 0 to 1, for cells whose module sends values, not pictures."""
import numpy as np

BACK = .07


def paint(img, cover, color):
    """Lay a color over the image where cover (h, w) is 1"""
    img += np.clip(cover, 0, 1)[..., None] * (np.asarray(color, float) - img)


def curve(img, v, color, lo=0., hi=1., half=.8):
    """One value a column, left to right, lo at the bottom and hi at the top; steps are joined upright"""
    h = img.shape[0]
    y = (h - 5) * (1 - (np.asarray(v, float) - lo) / (hi - lo)) + 2
    was, y0 = np.r_[y[:1], y[:-1]], np.arange(h)[:, None]
    paint(img[:, :len(y)], half + .5 - np.maximum(np.minimum(was, y) - y0, y0 - np.maximum(was, y)), color)


def dot(img, x, y, r, color):
    j, i = np.ogrid[:img.shape[0], :img.shape[1]]
    paint(img, r + .5 - np.hypot(i - x, j - y), color)


def bar(img, x, y, turn, long, wide, color, line=0.):
    """A bar around x, y turned clockwise by `turn` radians, filled or, with `line`, only its outline"""
    j, i = np.ogrid[:img.shape[0], :img.shape[1]]
    c, s = np.cos(turn), np.sin(turn)
    d = np.maximum(np.abs((i - x) * c + (j - y) * s) - long, np.abs((j - y) * c - (i - x) * s) - wide)
    paint(img, .5 - d if not line else line + .5 - np.abs(d), color)


def finish(img):
    return (np.clip(img, 0, 1) * 255 + .5).astype(np.uint8)
