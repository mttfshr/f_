"""Tier-1 checks of the f_vf_seeds search and render mirrors against closed forms.

Run:  tests/run.sh tests/modules/vf_seeds/test_vf_seeds_render.py
"""
import sys

import numpy as np

from harness import check, run  # noqa: E402
import vf_seeds_mirror as m  # noqa: E402

N = 64
D = np.log2(8 * 2) / 9  # density for 8 cells across: 2 ** (d * 9 - 1) == 8


def ok(label, cond):
    check(label, 0.0 if cond else 1.0, 0.5)


def _flat(r, g, b):
    t = np.ones((N, N, 4), np.float32)
    t[..., 0], t[..., 1], t[..., 2] = r, g, b
    return t


def _xy():
    c = (np.arange(N, dtype=np.float32) + 0.5) / N
    return np.meshgrid(c, c)


def test_regular_grid_picks_the_own_cell_then_a_neighbor():
    x, y = _xy()
    c1, c2, pri = m.search_stage(_flat(0.5, 0.5, 0.5), m.SALTS_A, density=D, jitter=0.0)
    check("rank 1 x", np.abs(c1[..., 0] - (np.floor(x * 8) + 0.5) / 8).max(), 1e-5)
    check("rank 1 y", np.abs(c1[..., 1] - (np.floor(y * 8) + 0.5) / 8).max(), 1e-5)
    ok("rank 2 is farther", (pri[..., 1] >= pri[..., 0]).all())
    check("offsets", np.abs(c1[..., 2] - (x - c1[..., 0])).max(), 1e-6)


def test_inactive_half_returns_the_sentinel():
    pri = m.search_stage(_flat(0.5, 0.5, 0.5), m.SALTS_B, active_blend=0.0)[2]
    ok("sentinel", (pri[..., :2] == 5.0).all())


def test_marks_are_squares_of_half_width_size():
    x, y = _xy()
    c1 = m.search_stage(_flat(0.5, 0.5, 0.5), m.SALTS_A, density=D, jitter=0.0)[0]
    out = m.render_stage(c1, _flat(1, 1, 1), _flat(1.0, 0.5, 0.5), size=0.03)
    want = (np.abs(c1[..., 2]) <= 0.03) & (np.abs(c1[..., 3]) <= 0.03)
    ok("mask", np.array_equal(out[..., 3] > 0.5, want))
    ok("no shape, nothing", m.render_stage(c1, _flat(1, 1, 1), _flat(1, 0.5, 0.5), src_shape=0.0).max() == 0)


def test_color_drive_replaces_the_shape_color():
    c1 = m.search_stage(_flat(0.5, 0.5, 0.5), m.SALTS_A, density=D, jitter=0.0)[0]
    out = m.render_stage(c1, _flat(1, 1, 1), _flat(1, 0.5, 0.5), drive=_flat(1, 0, 0), color_mode=1.0, size=0.03)
    inside = out[..., 3] > 0.5
    ok("red marks", (out[inside, 0] == 1).all() and (out[inside, 1] == 0).all())


if __name__ == "__main__":
    sys.exit(run(globals()))
