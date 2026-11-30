"""
test_particles_mirror.py -- offline checks of tests/records/particles_mirror.py against INDEPENDENT ground truth (the f_particles
spike, T2.1). Written 2026-11-29 (Claude, offline). Rows: zero field leaves the state unchanged; a constant velocity moves every
particle by v / fw (analytic, mod 1); bilinear reading of a LINEAR field is exact in the interior (analytic); the border wraps;
a mutation (swapped taps) is caught.
"""
import sys

import numpy as np

import paths as _paths  # noqa: F401  (tests/lib on the path)
from harness import check, run
sys.path.insert(0, str(_paths.REPO / "tests" / "records"))
import particles_mirror as pm  # noqa: E402

F32 = np.float32
FW = FH = 64


def state(n=32, seed=3):
    r = np.random.default_rng(seed)
    s = np.zeros((n, n, 4), F32)
    s[..., 0] = r.uniform(0, 1, (n, n)).astype(F32)
    s[..., 1] = r.uniform(0, 1, (n, n)).astype(F32)
    s[..., 3] = 1
    return s


def field(fn):
    gy, gx = np.mgrid[0:FH, 0:FW].astype(F32)
    v = np.zeros((FH, FW, 4), F32)
    v[..., 0], v[..., 1] = fn(gx, gy)
    v[..., 3] = 1
    return v


def circ(a, b):
    d = np.abs(a.astype(np.float64) - b.astype(np.float64))
    return np.minimum(d, 1 - d).max()


def test_zero_field_is_identity():
    s = state()
    out = pm.step(s, field(lambda x, y: (x * 0, y * 0)), FW, FH)
    check("zero field: max change in R, G", float(np.abs(out[..., :2] - s[..., :2]).max()), 0.0)


def test_constant_velocity_is_analytic():
    s = state()
    out = pm.step(s, field(lambda x, y: (x * 0 + F32(1.5), y * 0 - F32(0.75))), FW, FH)
    want_x = (s[..., 0].astype(np.float64) + 1.5 / FW) % 1.0
    want_y = (s[..., 1].astype(np.float64) - 0.75 / FH) % 1.0
    check("constant velocity: circular error in x (float32 arithmetic)", circ(out[..., 0], want_x), 1e-6)
    check("constant velocity: circular error in y", circ(out[..., 1], want_y), 1e-6)


def test_linear_field_is_exact_in_the_interior():
    """vx = 0.02 * texel x is linear, so bilinear interpolation reproduces it exactly away from the wrap seam."""
    s = state()
    s[..., 0] = np.clip(s[..., 0], 0.2, 0.8)
    s[..., 1] = np.clip(s[..., 1], 0.2, 0.8)
    out = pm.step(s, field(lambda x, y: (F32(0.02) * x, x * 0)), FW, FH)
    fx = s[..., 0].astype(np.float64) * FW - 0.5            # texel-center coordinate of the particle
    want = (s[..., 0].astype(np.float64) + 0.02 * fx / FW) % 1.0
    check("linear field: circular error in x (float32 arithmetic)", circ(out[..., 0], want), 2e-6)


def test_border_wraps():
    s = state(4)
    s[..., 0], s[..., 1] = F32(0.001), F32(0.5)
    out = pm.step(s, field(lambda x, y: (x * 0 - F32(3.0), y * 0)), FW, FH)
    want = (0.001 - 3.0 / FW) % 1.0
    check("border: x wraps to the far side", circ(out[..., 0], np.full(out[..., 0].shape, want)), 1e-6)
    check("border: wrapped x is near 1", float(out[..., 0].min() > 0.9), 1.0)


def test_mutation_swapped_taps_is_caught():
    s = state()
    v = field(lambda x, y: (F32(0.02) * x, F32(0.01) * y))
    good = pm.step(s, v, FW, FH)
    bad = pm.step(s, v[::-1].copy(), FW, FH)          # a row-flipped field stands in for swapped taps
    check("mutation (flipped field) differs from the mirror", float(np.abs(good - bad).max() > 1e-4), 1.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
