"""Tier-1 checks of the f_vf_warp mirror against closed forms.

Run:  tests/run.sh tests/modules/vf_warp/test_vf_warp.py
"""
import sys

import numpy as np

from harness import check, run  # noqa: E402
import vf_warp_mirror as m  # noqa: E402


def ok(label, cond):
    check(label, 0.0 if cond else 1.0, 0.5)

def _ramp(n=16):
    t = np.zeros((n, n, 4), np.float32)
    t[..., 0] = (np.arange(n) + 0.5) / n
    return t


def test_uniform_offset_shifts_the_read():
    field = np.full((16, 16, 4), 0.5, np.float32)
    field[..., 0] = 0.625  # +0.25
    _, warped = m.vf_warp(_ramp(), field, gain=1.0)
    ok("shifted by 0.25 inside the frame", np.allclose(warped[:, :11, 0], _ramp()[:, :11, 0] + 0.25, atol=1e-6))


def test_unconnected_and_mix_zero_pass_through():
    black = np.zeros((16, 16, 4), np.float32)
    ok("unconnected", np.allclose(m.vf_warp(_ramp(), black, gain=1.0, src_vecfield=0.0)[0], _ramp(), atol=1e-6))
    ok("mix 0", np.allclose(m.vf_warp(_ramp(), black, gain=0.3, mix_pct=0.0)[0], _ramp(), atol=1e-6))

def _shift_x(mode):
    """A 16 px ramp read 0.25 (4 px) to the right: columns 12-15 read past the frame."""
    field = np.full((16, 16, 4), 0.5, np.float32)
    field[..., 0] = 0.625
    return m.vf_warp(_ramp(), field, gain=1.0, edge_mode=mode)[1][0, :, 0]


def test_edge_modes_past_the_frame():
    r = _ramp()[0, :, 0]
    for name, mode, past in (("clear", 0, np.zeros(4)), ("clamp", 1, np.full(4, r[15])),
                             ("wrap", 2, r[:4]), ("mirror", 3, r[::-1][:4])):
        out = _shift_x(mode)
        ok(f"{name}: inside the frame", np.allclose(out[:12], r[4:], atol=1e-6))
        ok(f"{name}: past the edge", np.allclose(out[12:], past, atol=1e-6))


if __name__ == "__main__":
    sys.exit(run(globals()))
