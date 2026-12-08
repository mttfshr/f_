"""Tier-1 checks of the f_stipple mirror against closed forms.

Run:  tests/run.sh tests/modules/stipple/test_stipple.py
"""
import sys

import numpy as np

from harness import check, run  # noqa: E402
import stipple_mirror as m  # noqa: E402

N = 64
STEP = 1.0 / 255.0


def ok(label, cond):
    check(label, 0.0 if cond else 1.0, 0.5)


def _flat(v):
    t = np.full((N, N, 4), v, np.float32)
    t[..., 3] = 1.0
    return t


def _cdf(t):
    """P(fract(sin(u)) < t) for uniform phase u: the codebox hash has no outer multiplier, so it is not uniform."""
    return 0.5 + (np.arcsin(t) + np.arcsin(t - 1.0)) / np.pi


def test_dither_coverage_follows_the_hash_distribution():
    # hard dots, isotropic hash: the fraction of white pixels is the hash CDF at the red level
    for v in (0.25, 0.5, 0.75):
        mask = m.stipple(_flat(v), anisotropy=0.0, softness=0.0, coarseness=1.0)[1]
        check("coverage %s" % v, abs(mask[..., 0].mean() - _cdf(v)), 0.03)


def test_source_threshold_sets_coverage_the_other_way():
    mask = m.stipple(_flat(0.0), anisotropy=0.0, softness=0.0, coarseness=1.0, threshold=0.8, src_mode=0.0)[1]
    check("one minus the CDF at the threshold", abs(mask[..., 0].mean() - (1 - _cdf(0.8))), 0.03)


def test_parallel_hash_is_constant_across_the_lines():
    mask = m.stipple(_flat(0.5), anisotropy=1.0)[1]
    ok("columns constant", np.abs(mask[..., 0] - mask[:1, :, 0]).max() == 0)


def test_colorize_bypass_and_zero_threshold_displacement():
    s = _flat(0.5)
    s[..., 1] = (np.arange(N) + 0.5)[None, :] / N
    comp, mask, moved = m.stipple(s, colorize=1.0, threshold=0.0)
    check("color is source times mask", np.abs(comp[..., :3] - s[..., :3] * mask[..., :3]).max(), STEP)
    check("no threshold, no displacement", np.abs(moved - s).max(), STEP)
    check("bypass", np.abs(m.stipple(s, bypass_gate=1.0)[0] - s).max(), STEP)


if __name__ == "__main__":
    sys.exit(run(globals()))
