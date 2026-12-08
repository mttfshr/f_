"""Tier-1 checks of the f_masonry mirror against closed forms.

Run:  tests/run.sh tests/modules/masonry/test_masonry.py
"""
import sys

import numpy as np

from harness import check, run  # noqa: E402
import masonry_mirror as m  # noqa: E402

N = 256


def ok(label, cond):
    check(label, 0.0 if cond else 1.0, 0.5)


def test_default_bricks_cover_an_eighth():
    # half a brick along (mortar 0.5) times half of that across (width 0.5)
    check("coverage", abs(m.masonry(N, N)[1][..., 0].mean() - 0.125), 0.01)


def test_half_offset_shifts_the_next_course_half_a_brick():
    a = m.masonry(N, N)[1][..., 0]
    b = m.masonry(N, N, offset=0.5)[1][..., 0]
    row = N // 8  # one course down
    check("course 0 unchanged", np.abs(a[:row] - b[:row]).max(), 1e-5)
    check("course 1 shifted", np.abs(np.roll(a[row:2 * row], -N // 16, axis=1) - b[row:2 * row]).max(), 1e-4)


def test_skip_zero_and_bypass_without_a_source_are_black():
    ok("skip 0", m.masonry(N, N, skip=0.0)[0][..., :3].max() == 0)
    ok("bypass", m.masonry(N, N, bypass_gate=1.0)[0][..., :3].max() == 0)


def test_drift_and_regularity_move_bricks():
    base = m.masonry(N, N)[1]
    ok("drift", np.abs(m.masonry(N, N, drift=2.0)[1] - base).max() > 0.9)
    ok("regularity", np.abs(m.masonry(N, N, regularity=0.0)[1] - base).max() < 1e-6 or
       np.abs(m.masonry(N, N, drift=2.0, regularity=0.0)[1] - m.masonry(N, N, drift=2.0)[1]).max() > 0.9)


if __name__ == "__main__":
    sys.exit(run(globals()))
