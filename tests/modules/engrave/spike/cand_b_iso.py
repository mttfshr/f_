"""cand_b_iso.py -- candidate B: iso-lines of a smoothed tone image (task T011).

B reads a picture, not a tensor, so each field gets a smooth tone image whose level lines run along the field.
F4 rays and the F5 wedge have no such image without a seam, so B is not run on them. "raw" draws a line every fixed
tone step; "norm" divides the tone by the local gradient magnitude first.
"""
import numpy as np
from scipy.ndimage import gaussian_filter

import fields as f
from common import N, P, cover, run

NAMES = ["F1_0", "F1_45", "F1_90", "F1_23", "F2_rings", "F3_bend", "F5_saddle"]


def tone_image(name, shift):
    x, y = f.coords(N, shift)
    if name.startswith("F1_"):  # a soft edge
        a = np.radians(float(name[3:]))
        return 0.5 + 0.45 * np.tanh(2.0 * (-(x - 0.5) * np.sin(a) + (y - 0.5) * np.cos(a)))
    if name == "F2_rings":  # a dome
        return ((x - 0.5007) ** 2 + (y - 0.5003) ** 2) * 1.5
    if name == "F3_bend":
        c = f.coords(N)[0][0]
        rise = np.cumsum(np.tan(0.35 * np.sin(2 * np.pi * c))) / N
        return 0.5 + 0.45 * np.tanh(2.0 * (y - 0.5 - np.interp(x, c, rise - rise.mean())))
    return 0.5 + 1.5 * (x - 0.5007) * (y - 0.5003)


def iso(normalize):
    def fn(name, shift):
        tone = gaussian_filter(tone_image(name, shift), 2.0)
        gy, gx = np.gradient(tone)
        g = np.hypot(gx, gy) * N
        step = np.median(g) * P  # tone per line, so the typical spacing is one pitch
        s = tone / np.maximum(g, 1e-3) / P if normalize else tone / step
        return cover(np.cos(2 * np.pi * s))

    return fn


if __name__ == "__main__":
    run("b_iso", [("raw", iso(False)), ("norm", iso(True))], NAMES)
