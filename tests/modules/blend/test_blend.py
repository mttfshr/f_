"""
test_blend.py -- tier-1 NumPy mirror tests for the future f_blend module
(.specify/stable/f_blend/spec.md; tasks.md T012). Run through tests/run.sh only.

Ground truth is independent of the mirror:
  - W3C_PORT: a scalar float64 port of the W3C Compositing and Blending Level 1 pseudocode
    (separable modes 10.1, non-separable helpers 10.2, written with the literal sort-based SetSat).
    NOTE (spec Provenance): the formulas were first read through a summarizing fetch, not the spec text
    itself; T012 asks for a re-read of the spec text when this port is reviewed. Until then this port is
    "per the summary", not verified against the page.
  - Closed-form hand values for the modes W3C does not define (Linear Burn / Light, Vivid, Pin, Hard Mix,
    Divide, Darker / Lighter Color), taken from the spec table, plus identities.
Tolerances: float32 against the float64 port W3C_TOL; exact cases 0.
"""
import math
import sys

import numpy as np

from harness import check, note, run  # noqa: E402
from blend_mirror import F32, MODES, W3C_MODES, WHOLE_PIXEL, blend, mode_b  # noqa: E402

W3C_TOL = 2e-5
H, W = 24, 32


# ---- scalar W3C port (float64) ----
def _hl(cb, cs):
    # W3C hard-light: Multiply(Cb, 2 Cs) if Cs <= 0.5 else Screen(Cb, 2 Cs - 1)
    if cs <= 0.5:
        return cb * (2 * cs)
    t = 2 * cs - 1
    return 1 - (1 - cb) * (1 - t)


def w3c_sep(mode, cb, cs):
    if mode == "Normal":
        return cs
    if mode == "Multiply":
        return cb * cs
    if mode == "Screen":
        return 1 - (1 - cb) * (1 - cs)
    if mode == "Overlay":
        return _hl(cs, cb)                      # overlay = HardLight(Cs, Cb) arguments swapped
    if mode == "Darken":
        return min(cb, cs)
    if mode == "Lighten":
        return max(cb, cs)
    if mode == "Color Dodge":
        if cb == 0:
            return 0.0
        if cs == 1:
            return 1.0
        return min(1.0, cb / (1 - cs))
    if mode == "Color Burn":
        if cb == 1:
            return 1.0
        if cs == 0:
            return 0.0
        return 1 - min(1.0, (1 - cb) / cs)
    if mode == "Hard Light":
        return _hl(cb, cs)
    if mode == "Soft Light":
        if cs <= 0.5:
            return cb - (1 - 2 * cs) * cb * (1 - cb)
        d = ((16 * cb - 12) * cb + 4) * cb if cb <= 0.25 else math.sqrt(cb)
        return cb + (2 * cs - 1) * (d - cb)
    if mode == "Difference":
        return abs(cb - cs)
    if mode == "Exclusion":
        return cb + cs - 2 * cb * cs
    raise ValueError(mode)


def _lum(c):
    return 0.3 * c[0] + 0.59 * c[1] + 0.11 * c[2]


def _clip(c):
    L, n, x = _lum(c), min(c), max(c)
    if n < 0:
        c = [L + ((v - L) * L) / (L - n) for v in c]
    if x > 1:
        c = [L + ((v - L) * (1 - L)) / (x - L) for v in c]
    return c


def _setlum(c, l):
    d = l - _lum(c)
    return _clip([v + d for v in c])


def _sat(c):
    return max(c) - min(c)


def _setsat(c, s):
    idx = sorted(range(3), key=lambda i: c[i])      # min, mid, max by value
    imin, imid, imax = idx
    out = [0.0, 0.0, 0.0]
    if c[imax] > c[imin]:
        out[imid] = ((c[imid] - c[imin]) * s) / (c[imax] - c[imin])
        out[imax] = s
    return out


def w3c_ns(mode, cb, cs):
    if mode == "Hue":
        return _setlum(_setsat(cs, _sat(cb)), _lum(cb))
    if mode == "Saturation":
        return _setlum(_setsat(cb, _sat(cs)), _lum(cb))
    if mode == "Color":
        return _setlum(cs, _lum(cb))
    if mode == "Luminosity":
        return _setlum(cb, _lum(cs))
    raise ValueError(mode)


def rgba(rgb):
    t = np.empty(rgb.shape[:-1] + (4,), F32)
    t[..., :3] = rgb
    t[..., 3] = 1
    return t


def pair(seed):
    r = np.random.default_rng(seed)
    return rgba(r.random((H, W, 3), dtype=np.float32)), rgba(r.random((H, W, 3), dtype=np.float32))


def grid_pair():
    v = np.array([0, 0.05, 0.25, 0.3, 0.5, 0.6, 0.75, 0.95, 1.0], F32)
    a, b = np.meshgrid(v, v, indexing="ij")
    a = np.repeat(a.reshape(-1, 1, 1), 3, axis=2)
    b = np.repeat(b.reshape(-1, 1, 1), 3, axis=2)
    return rgba(a), rgba(b)


def maxerr(x, y):
    return float(np.abs(np.asarray(x, np.float64) - np.asarray(y, np.float64)).max())


SEP_W3C = ["Color Burn", "Color Dodge", "Overlay", "Soft Light", "Hard Light"]


def test_w3c_separable_grid():
    A, B = grid_pair()
    for mode in SEP_W3C:
        got = blend(mode, A, B, 1, "Unbounded")[..., 0].ravel()
        want = [w3c_sep(mode, float(x), float(y)) for x, y in zip(A[..., 0].ravel(), B[..., 0].ravel())]
        check(f"W3C {mode} on a 9x9 grid (incl. 0, 0.5, 1)", maxerr(got, want), W3C_TOL)


def test_w3c_separable_random_rgb():
    A, B = pair(1)
    for mode in SEP_W3C:
        got = blend(mode, A, B, 1, "Unbounded")[..., :3]
        want = np.array([[[w3c_sep(mode, float(A[y, x, c]), float(B[y, x, c])) for c in range(3)]
                          for x in range(W)] for y in range(H)])
        check(f"W3C {mode} random RGB", maxerr(got, want), W3C_TOL)


def test_w3c_nonseparable():
    A, B = pair(2)
    # edge pixels: greys (Sat 0), a primary, a clip-triggering pair
    A[0, :4, :3] = np.array([[0.5] * 3, [0.2] * 3, [1.0, 0.0, 0.0], [0.9, 0.9, 0.1]], F32)
    B[0, :4, :3] = np.array([[0.3] * 3, [0.9, 0.1, 0.1], [0.5] * 3, [0.05, 0.95, 0.05]], F32)
    for mode in ("Hue", "Saturation", "Color", "Luminosity"):
        got = blend(mode, A, B, 1, "Unbounded")[..., :3]
        want = np.array([[w3c_ns(mode, [float(v) for v in A[y, x, :3]], [float(v) for v in B[y, x, :3]])
                          for x in range(W)] for y in range(H)])
        check(f"W3C {mode} (literal SetSat / ClipColor port)", maxerr(got, want), W3C_TOL)


def test_hand_values_non_w3c():
    cases = [  # mode, a, b, expected unbounded (spec G4 table)
        ("Linear Burn", 0.3, 0.5, -0.2), ("Linear Burn", 0.8, 0.6, 0.4),
        ("Linear Light", 0.4, 0.6, 0.6), ("Linear Light", 0.4, 0.5, 0.4), ("Linear Light", 0.9, 0.9, 1.7),
        ("Vivid Light", 0.5, 0.25, 0.0), ("Vivid Light", 0.5, 0.75, 1.0), ("Vivid Light", 0.25, 0.75, 0.5),
        ("Pin Light", 0.8, 0.3, 0.6), ("Pin Light", 0.2, 0.9, 0.8), ("Pin Light", 0.5, 0.1, 0.2),
        ("Pin Light", 0.37, 0.5, 0.37),
        ("Hard Mix", 0.6, 0.4, 1.0), ("Additive", 0.6, 0.4, 1.0), ("Subtract", 0.6, 0.4, 0.2),
        ("Difference", 0.3, 0.8, 0.5), ("Hard Mix", 0.3, 0.4, 0.0),
        ("Divide", 0.2, 0.4, 0.5),
    ]
    for mode, a, b, want in cases:
        A, B = rgba(np.full((2, 2, 3), a, F32)), rgba(np.full((2, 2, 3), b, F32))
        got = blend(mode, A, B, 1, "Unbounded")[0, 0, 0]
        check(f"{mode}({a}, {b}) = {want}", abs(float(got) - want), 2e-6)
        gc = blend(mode, A, B, 1, "Clamp")[0, 0, 0]
        check(f"{mode}({a}, {b}) clamped", abs(float(gc) - min(1.0, max(0.0, want))), 2e-6)


def test_divide_black_and_headroom():
    A, B = rgba(np.full((2, 2, 3), 0.3, F32)), rgba(np.zeros((2, 2, 3), F32))
    check("Divide by black, Clamp = white (G5)", abs(float(blend("Divide", A, B, 1, "Clamp")[0, 0, 0]) - 1.0), 0)
    u = float(blend("Divide", A, B, 1, "Unbounded")[0, 0, 0])
    note("Divide by black, Unbounded", f"{u:.3e} (a / eps)")
    if not u > 1e5:
        raise AssertionError("Unbounded divide by black should be huge")
    A0 = rgba(np.zeros((2, 2, 3), F32))
    check("Divide 0/0, Clamp = white", abs(float(blend("Divide", A0, B, 1, "Clamp")[0, 0, 0]) - 1.0), 0)


def test_darker_lighter_color_whole_pixel():
    a = np.array([0.9, 0.1, 0.1], F32)   # Lum 0.34
    b = np.array([0.2, 0.2, 0.2], F32)   # Lum 0.20
    A, B = rgba(np.tile(a, (2, 2, 1))), rgba(np.tile(b, (2, 2, 1)))
    d = blend("Darker Color", A, B)[0, 0, :3]
    l = blend("Lighter Color", A, B)[0, 0, :3]
    check("Darker Color picks b whole", maxerr(d, b), 1e-7)
    check("Lighter Color picks a whole", maxerr(l, a), 1e-7)
    t = blend("Darker Color", A, A)[0, 0, :3]
    check("tie -> a", maxerr(t, a), 1e-7)


def test_identities():
    A, B = pair(3)
    zero = rgba(np.zeros((H, W, 3), F32))
    half = rgba(np.full((H, W, 3), 0.5, F32))
    r = lambda m, x, y, rng="Unbounded": blend(m, x, y, 1, rng)[..., :3]
    check("Overlay(a,b) = HardLight(b,a)", maxerr(r("Overlay", A, B), r("Hard Light", B, A)), 1e-6)
    check("Color with b = a = a", maxerr(r("Color", A, A), A[..., :3]), 1e-5)
    check("Luminosity(a,a) = a", maxerr(r("Luminosity", A, A), A[..., :3]), 1e-5)
    check("Hue(a,a) = a", maxerr(r("Hue", A, A), A[..., :3]), 1e-5)
    check("Saturation(a,a) = a", maxerr(r("Saturation", A, A), A[..., :3]), 1e-5)
    check("Linear Light(a, 0.5) = a", maxerr(r("Linear Light", A, half), A[..., :3]), 1e-6)
    check("Pin Light(a, 0.5) = a", maxerr(r("Pin Light", A, half), A[..., :3]), 1e-6)
    check("Hard Light(a, 0.5) = a", maxerr(r("Hard Light", A, half), A[..., :3]), 1e-6)
    check("Linear Burn(a, 1) = a", maxerr(r("Linear Burn", A, rgba(np.ones((H, W, 3), F32))), A[..., :3]), 1e-6)
    # Divide undoes a multiply: Divide(a*b, b) = a for b > eps
    b = np.clip(B, 0.05, 1)
    ab = rgba(A[..., :3] * b[..., :3])
    check("Divide(a*b, b) = a", maxerr(r("Divide", ab, b), A[..., :3]), 1e-6)
    # Linear Burn is Linear Light's burn half: Linear Burn(a, b) = Linear Light(a, b / 2)
    check("Linear Burn(a,b) = Linear Light(a, b/2)",
          maxerr(r("Linear Burn", A, B), r("Linear Light", A, rgba(B[..., :3] / 2))), 1e-6)
    # overlay, soft, hard against a black blend layer (known corners)
    check("Color Burn(a, 1) = a", maxerr(r("Color Burn", A, rgba(np.ones((H, W, 3), F32))), A[..., :3]), 1e-6)
    check("Color Dodge(a, 0) = a", maxerr(r("Color Dodge", A, zero), A[..., :3]), 1e-6)


def test_levels():
    """The mixer's In 1 / In 2 dials (-1..1) scale each input before the mode."""
    A, B = pair(8)
    for mode in ("Overlay", "Linear Light", "Hue", "Divide", "Dissolve"):
        for la, lb in ((1, 1), (0.5, 1), (1, -1), (-0.4, 0.7), (0, 0)):
            got = blend(mode, A, B, 1, "Unbounded", lvl_a=la, lvl_b=lb)
            want = blend(mode, rgba(A[..., :3] * F32(la)), rgba(B[..., :3] * F32(lb)), 1, "Unbounded")
            check(f"{mode} levels ({la}, {lb}) = scaled inputs", maxerr(got, want), 0)
    # Linear Light with b scaled by -1: a - 2b - 1 (Unbounded) hand value
    A1, B1 = rgba(np.full((2, 2, 3), 0.6, F32)), rgba(np.full((2, 2, 3), 0.2, F32))
    got = float(blend("Linear Light", A1, B1, 1, "Unbounded", lvl_b=-1)[0, 0, 0])
    check("Linear Light, In 2 = -1: 0.6 - 0.4 - 1 = -0.8", abs(got + 0.8), 2e-6)
    # empty inlet 1: the (level-scaled) base
    e = blend("Overlay", A, None, lvl_a=0.5)
    check("empty inlet 1 = base * In 1", maxerr(e[..., :3], A[..., :3] * F32(0.5)), 0)
    e = blend("Overlay", A, None, rng="Clamp", lvl_a=-1)
    check("empty inlet 1, In 1 = -1, Clamp = 0", maxerr(e[..., :3], 0.0), 0)


def test_master_and_empty_inlet():
    A, B = pair(4)
    for mode in MODES:
        z = blend(mode, A, B, 0, "Unbounded")
        check(f"{mode}: master 0 = black", maxerr(z[..., :3], 0.0), 0)
        e = blend(mode, A, None)
        check(f"{mode}: empty inlet 1 = base", maxerr(e[..., :3], A[..., :3]), 0)
        check(f"{mode}: alpha 1", maxerr(blend(mode, A, B)[..., 3], 1.0), 0)
        if mode != "Dissolve":
            f = blend(mode, A, B, 1, "Unbounded")[..., :3]
            want = mode_b(mode, A[..., :3], B[..., :3], "Unbounded")
            check(f"{mode}: master 1 = B (relative)", maxerr(f, want) / max(1.0, float(np.abs(want).max())), 1e-6)
    ov = mode_b("Overlay", A[..., :3], B[..., :3], "Unbounded")
    check("Overlay at Master 0.5 = half", maxerr(blend("Overlay", A, B, 0.5)[..., :3], ov / 2), 1e-6)
    check("empty inlet 1 times Master", maxerr(blend("Overlay", A, None, 0.5)[..., :3], A[..., :3] / 2), 1e-7)


def test_range_headroom():
    A, B = rgba(np.full((2, 2, 3), 0.9, F32)), rgba(np.full((2, 2, 3), 0.9, F32))
    check("Linear Light Unbounded 1.7", abs(float(blend("Linear Light", A, B, 1, "Unbounded")[0, 0, 0]) - 1.7), 1e-6)
    check("Linear Light Clamp 1.0", abs(float(blend("Linear Light", A, B, 1, "Clamp")[0, 0, 0]) - 1.0), 0)
    A2, B2 = rgba(np.full((2, 2, 3), 0.2, F32)), rgba(np.full((2, 2, 3), 0.3, F32))
    check("Linear Burn Unbounded -0.5", abs(float(blend("Linear Burn", A2, B2, 1, "Unbounded")[0, 0, 0]) + 0.5), 1e-6)
    check("Linear Burn Clamp 0", abs(float(blend("Linear Burn", A2, B2, 1, "Clamp")[0, 0, 0])), 0)
    # non-separable stay in gamut even Unbounded (ClipColor)
    A3, B3 = pair(5)
    for mode in ("Hue", "Saturation", "Color", "Luminosity"):
        o = blend(mode, A3, B3, 1, "Unbounded")[..., :3]
        if not (o.min() >= -1e-5 and o.max() <= 1 + 1e-5):
            raise AssertionError(f"{mode} left gamut: {o.min()}, {o.max()}")


def test_dissolve():
    h, w = 128, 128
    A, B = rgba(np.zeros((h, w, 3), F32)), rgba(np.ones((h, w, 3), F32))
    check("Dissolve 0% is all base", float(blend("Dissolve", A, B, share=0)[..., :3].max()), 0)
    check("Dissolve 100% is all blend layer", abs(float(blend("Dissolve", A, B, share=100)[..., :3].min()) - 1.0), 0)
    for pct in (25, 50, 75):
        frac = float(blend("Dissolve", A, B, share=pct)[..., 0].mean())
        note(f"Dissolve {pct}%: fraction from b", f"{frac:.3f}")
        check(f"Dissolve {pct}% fraction near {pct/100}", abs(frac - pct / 100), 0.05)
    o = blend("Dissolve", A, B, 50)[..., :3]
    check("Dissolve picks whole pixels", float(np.abs(o[..., 0] - o[..., 1]).max()), 0)
    s0, s1 = blend("Dissolve", A, B, 50, seed=0)[..., 0], blend("Dissolve", A, B, 50, seed=1)[..., 0]
    if not float(np.abs(s0 - s1).max()) > 0:
        raise AssertionError("seed does not change the pattern")
    check("Dissolve is stable between calls", float(np.abs(s0 - blend("Dissolve", A, B, 50, seed=0)[..., 0]).max()), 0)


def test_mutations():
    A, B = grid_pair()
    a, b = A[..., 0].ravel(), B[..., 0].ravel()
    want = np.array([w3c_sep("Overlay", float(x), float(y)) for x, y in zip(a, b)])
    wrong_overlay = np.where(b <= 0.5, 2 * a * b, 1 - 2 * (1 - a) * (1 - b))   # tests b, not a (that is Hard Light)
    soft_cut = np.array([w3c_sep("Soft Light", float(x), float(y)) for x, y in zip(a, b)])
    soft_bad = np.where(b <= 0.5, a - (1 - 2 * b) * a * (1 - a),
                        a + (2 * b - 1) * (np.where(a <= 0.5, ((16 * a - 12) * a + 4) * a, np.sqrt(a)) - a))
    for name, got, ref in (("overlay tested on b", wrong_overlay, want), ("soft-light D cutoff 0.5", soft_bad, soft_cut)):
        e = maxerr(got, ref)
        note(f"mutation '{name}' worst error", f"{e:.3e}")
        if not e > 1e-3:
            raise AssertionError(f"mutation not detected: {name}")


if __name__ == "__main__":
    sys.exit(run(globals()))
