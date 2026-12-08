"""Tier-1 checks of the f_grain mirror against closed forms.

Run:  tests/run.sh tests/modules/grain/test_grain.py
"""
import sys

import numpy as np

from harness import check, run  # noqa: E402
import grain_mirror as m  # noqa: E402


def ok(label, cond):
    check(label, 0.0 if cond else 1.0, 0.5)


def _src(n=48):
    t = np.ones((n, n, 4), np.float32)
    c = (np.arange(n, dtype=np.float32) + 0.5) / n
    t[..., 0] = c[None, :]
    t[..., 1] = c[:, None]
    t[..., 2] = 0.25
    return t


def test_no_grain_passes_the_source():
    s = _src()
    for label, kw in [("density 0", dict(density=0.0)), ("bypass", dict(bypass_gate=1.0, displace=0.3, density=1.0))]:
        ok(label, np.allclose(m.grain(s, size=0.7, **kw)[0], s, atol=1e-6))


def test_mix_zero_and_gain_zero_leave_the_displaced_source():
    s = _src()
    for kw in (dict(mix_pct=0.0), dict(gain=0.0)):
        comp, _, moved = m.grain(s, size=0.7, density=1.0, displace=0.3, **kw)
        ok("composite is the displaced outlet", np.allclose(comp, moved, atol=1e-6))
    ok("no displace, no move", np.allclose(m.grain(s, size=0.7, density=1.0)[2], s, atol=1e-6))


def test_unconnected_is_gray_plus_grain():
    # the codebox reads inlet 0 inside every grain even unconnected, so the closed form needs a gray inlet
    gray = np.full((48, 48, 4), 0.5, np.float32)
    comp, raw, _ = m.grain(gray, size=0.7, density=1.0, src_mode=0.0)
    ok("composite = 0.5 + mask", np.allclose(comp[..., :3], np.clip(0.5 + raw[..., :3], 0, 1), atol=1e-6))
    ok("mask has both signs", raw[..., 0].min() < -0.2 and raw[..., 0].max() > 0.2)
    black = np.zeros((48, 48, 4), np.float32)
    moved = m.grain(black, size=0.7, density=1.0, src_mode=0.0)[2]
    ok("black inlet darkens the gray inside grains", moved[..., 0].min() < 0.1)


def test_round_grain_leaves_cell_corners_empty():
    # jitter 0, circle: the center is the cell center, radius 0.5 cell, so corners (distance 0.71) are empty
    n = 64
    size = np.log2(4096 / 8) / 12  # 8 cells across the frame height, 8 texels each
    _, raw, _ = m.grain(_src(n), size=size, density=1.0, shape=1.0)
    ok("corners empty", np.abs(raw[::8, ::8, 0]).max() == 0.0)
    ok("centers filled", np.abs(raw[4::8, 4::8, 0]).max() > 0.2)


if __name__ == "__main__":
    sys.exit(run(globals()))
