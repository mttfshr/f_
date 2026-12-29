# Blend formulas derived from W3C Compositing and Blending Level 1, Copyright (c) 2024 World Wide Web Consortium; see package/licenses/w3c-software-document.txt
"""
blend_mirror.py -- NumPy mirror of the future f_blend module (.specify/stable/f_blend/spec.md).
No codebox exists yet; this is the arithmetic the Phase 1 author translates.
Textures are float32 (H, W, 4) RGBA; a = base (inlet 0), b = blend layer (inlet 1).

Decisions (Matt, 2026-12-10): A2 range menu Clamp (default) / Unbounded; A3 Hard Mix = per channel a + b >= 1;
A4 Darker / Lighter Color compare Lum (0.3, 0.59, 0.11), tie -> a. Spec G5 to G10.
Revised 2026-12-10 (Matt, "refine"): A1 reversed: every mode vs_blendmode_mixer already has is OUT (add, sub, absdiff, mult,
avg, exclude, screen, alpha, max, min, negate, mod), so Normal, Darken, Lighten, Multiply, Screen, Linear Dodge, Difference,
Exclusion and Subtract left the menu: 18 modes.
Back 2026-12-29 (Matt: it is strange not to have them in this mixer): eight are in again and Normal is replaced by Additive (the old Linear Dodge), 26 modes. The mixer's two level dials In 1 / In 2 (-1 to 1) scale the inputs first.
"""
import numpy as np

F32 = np.float32
EPS = F32(1e-6)

MODES = [
    "Additive", "Dissolve",
    "Darken", "Multiply", "Color Burn", "Linear Burn", "Darker Color",
    "Lighten", "Screen", "Color Dodge", "Lighter Color",
    "Overlay", "Soft Light", "Hard Light", "Vivid Light", "Linear Light", "Pin Light", "Hard Mix",
    "Difference", "Exclusion", "Subtract", "Divide",
    "Hue", "Saturation", "Color", "Luminosity",
]
DEFAULT_MODE = "Overlay"
WHOLE_PIXEL = {"Dissolve", "Darker Color", "Lighter Color", "Hue", "Saturation", "Color", "Luminosity"}
W3C_MODES = ["Darken", "Multiply", "Color Burn", "Lighten", "Screen", "Color Dodge", "Overlay", "Soft Light", "Hard Light",
             "Difference", "Exclusion", "Hue", "Saturation", "Color", "Luminosity"]


def lum(c):
    return F32(0.3) * c[..., 0] + F32(0.59) * c[..., 1] + F32(0.11) * c[..., 2]


def clip_color(c):
    L = lum(c)[..., None]
    n = c.min(axis=-1, keepdims=True)
    x = c.max(axis=-1, keepdims=True)
    with np.errstate(divide="ignore", invalid="ignore"):
        lo = L + (c - L) * L / (L - n)
        hi = L + (c - L) * (F32(1) - L) / (x - L)
    c = np.where(n < 0, lo, c)
    c = np.where(x > 1, hi, c)
    return c.astype(F32)


def set_lum(c, l):
    d = (l - lum(c))[..., None]
    return clip_color((c + d).astype(F32))


def sat(c):
    return c.max(axis=-1) - c.min(axis=-1)


def set_sat(c, s):
    cmax = c.max(axis=-1, keepdims=True)
    cmin = c.min(axis=-1, keepdims=True)
    rng = cmax - cmin
    with np.errstate(divide="ignore", invalid="ignore"):
        out = (c - cmin) * s[..., None] / rng
    return np.where(rng > 0, out, F32(0)).astype(F32)


def _sep(mode, a, b):
    one, half = F32(1), F32(0.5)
    with np.errstate(divide="ignore", invalid="ignore"):
        if mode == "Additive":
            return a + b
        if mode == "Darken":
            return np.minimum(a, b)
        if mode == "Multiply":
            return a * b
        if mode == "Color Burn":
            r = one - np.minimum(one, (one - a) / np.where(b == 0, one, b))
            return np.where(a == 1, one, np.where(b == 0, F32(0), r))
        if mode == "Linear Burn":
            return a + b - one
        if mode == "Lighten":
            return np.maximum(a, b)
        if mode == "Screen":
            return one - (one - a) * (one - b)
        if mode == "Color Dodge":
            r = np.minimum(one, a / np.where(b == 1, one, one - b))
            return np.where(a == 0, F32(0), np.where(b == 1, one, r))
        if mode == "Overlay":
            return np.where(a <= half, F32(2) * a * b, one - F32(2) * (one - a) * (one - b))
        if mode == "Soft Light":
            d = np.where(a <= F32(0.25), ((F32(16) * a - F32(12)) * a + F32(4)) * a, np.sqrt(np.maximum(a, F32(0))))
            lo = a - (one - F32(2) * b) * a * (one - a)
            hi = a + (F32(2) * b - one) * (d - a)
            return np.where(b <= half, lo, hi)
        if mode == "Hard Light":
            return np.where(b <= half, F32(2) * a * b, one - F32(2) * (one - a) * (one - b))
        if mode == "Vivid Light":
            lo = one - (one - a) / np.maximum(F32(2) * b, EPS)
            hi = a / np.maximum(F32(2) * (one - b), EPS)
            return np.where(b <= half, lo, hi)
        if mode == "Linear Light":
            return a + F32(2) * b - one
        if mode == "Pin Light":
            return np.where(b <= half, np.minimum(a, F32(2) * b), np.maximum(a, F32(2) * b - one))
        if mode == "Hard Mix":
            return np.where(a + b >= one, one, F32(0))
        if mode == "Difference":
            return np.abs(a - b)
        if mode == "Exclusion":
            return a + b - F32(2) * a * b
        if mode == "Subtract":
            return a - b
    raise ValueError(mode)


def divide(a, b, rng):
    with np.errstate(divide="ignore", invalid="ignore"):
        if rng == "Clamp":
            return np.where(b <= EPS, F32(1), a / np.maximum(b, EPS))
        return a / np.maximum(b, EPS)


def hash2(h, w, seed):
    x = (np.arange(w, dtype=np.float64) + 0.5) / w
    y = (np.arange(h, dtype=np.float64) + 0.5) / h
    v = x[None, :] * 127.1 + y[:, None] * 311.7 + seed * 17.0
    s = np.sin(v) * 43758.5453
    return (s - np.floor(s)).astype(F32)


def mode_b(mode, a, b, rng="Clamp"):
    """B(a, b) for the RGB planes (..., 3), before opacity. Dissolve is handled in blend()."""
    if mode == "Divide":
        return divide(a, b, rng)
    if mode == "Darker Color":
        return np.where((lum(b) < lum(a))[..., None], b, a)
    if mode == "Lighter Color":
        return np.where((lum(b) > lum(a))[..., None], b, a)
    if mode == "Hue":
        return set_lum(set_sat(b, sat(a)), lum(a))
    if mode == "Saturation":
        return set_lum(set_sat(a, sat(b)), lum(a))
    if mode == "Color":
        return set_lum(b, lum(a))
    if mode == "Luminosity":
        return set_lum(a, lum(b))
    return _sep(mode, a, b).astype(F32)


def blend(mode, A, B, master=1.0, rng="Clamp", seed=0.0, lvl_a=1.0, lvl_b=1.0, share=50.0):
    """A, B float32 (H, W, 4); B None = empty inlet (G10: out = A). Returns (H, W, 4), alpha 1."""
    out = np.empty(A.shape, F32)
    out[..., 3] = F32(1)
    if B is None:
        r = A[..., :3] * F32(lvl_a) * F32(master)
        out[..., :3] = np.clip(r, 0, 1) if rng == "Clamp" else r
        return out
    # the mixer's In 1 / In 2 level dials (-1 to 1) scale each input before the mode (vs_bm_*.genjit: in * lvlin)
    a, b = A[..., :3] * F32(lvl_a), B[..., :3] * F32(lvl_b)
    m = F32(share) / F32(100)
    if mode == "Dissolve":
        pick = hash2(A.shape[0], A.shape[1], seed) < m
        r = np.where(pick[..., None], b, a)
    else:
        r = mode_b(mode, a, b, rng)
    r = r * F32(master)
    if rng == "Clamp":
        r = np.clip(r, 0, 1)
    out[..., :3] = r.astype(F32)
    return out
