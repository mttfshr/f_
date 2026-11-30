"""
test_particles_splat_mirror.py -- offline checks of tests/records/particles_splat_mirror.py against analytic cases (f_particles spike,
T2.2). Written 2026-11-29 (Claude, offline): a particle on a pixel center puts all its weight on that pixel; on a pixel corner it splits
four ways; interior particles conserve weight; border particles lose the share that falls off the frame; a mutation (a half-pixel shift) is caught.
"""
import sys

import numpy as np

import paths as _paths
from harness import check, run
sys.path.insert(0, str(_paths.REPO / "tests" / "records"))
import particles_splat_mirror as ps  # noqa: E402

R = 64


def test_pixel_center_is_one_pixel():
    img = ps.splat([(10 + 0.5) / R], [(20 + 0.5) / R], R, 3.0)
    check("pixel (20, 10) holds all the weight", float(img[20, 10]), 3.0)
    check("everything else is zero", float(img.sum() - img[20, 10]), 0.0)


def test_pixel_corner_splits_four_ways():
    img = ps.splat([10 / R], [20 / R], R, 4.0)
    block = img[19:21, 9:11]
    check("four pixels each hold a quarter", float(np.abs(block - 1.0).max()), 1e-6)


def test_interior_conserves_weight():
    rng = np.random.default_rng(1)
    p = rng.uniform(0.1, 0.9, (2, 5000))
    img = ps.splat(p[0], p[1], R, 0.5)
    check("sum equals N x weight (relative)", abs(float(img.sum()) - 2500.0) / 2500.0, 1e-6)


def test_border_loses_the_share_off_frame():
    img = ps.splat([0.0], [0.5], R, 1.0)          # x = 0 is a pixel corner on the left border: half the weight falls off
    check("a particle on the left border keeps half", float(img.sum()), 0.5)


def test_mutation_half_pixel_shift_is_caught():
    a = ps.splat([(10 + 0.5) / R], [(20 + 0.5) / R], R, 1.0)
    b = ps.splat([(10 + 1.0) / R], [(20 + 0.5) / R], R, 1.0)
    check("a half-pixel shift changes the image", float(np.abs(a - b).max() > 0.1), 1.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
