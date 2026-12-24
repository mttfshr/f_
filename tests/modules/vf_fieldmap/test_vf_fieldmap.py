"""Tier-1 checks of the f_vf_fieldmap mirror against closed forms.

Run:  tests/run.sh tests/modules/vf_fieldmap/test_vf_fieldmap.py
"""
import sys

import numpy as np

from harness import check, run  # noqa: E402
import vf_fieldmap_mirror as m  # noqa: E402


def ok(label, cond):
    check(label, 0.0 if cond else 1.0, 0.5)

def _ramp(n=32):
    t = np.zeros((n, n, 4), np.float32)
    t[..., :3] = ((np.arange(n) + 0.5) / n)[None, :, None]
    return t


def test_horizontal_ramp_points_right():
    s, gain = 0.05, 4.0
    out = m.vf_fieldmap(_ramp(), gain=gain, scale=s)
    mid = out[8:24, 8:24]
    ok("x is 2 * s * gain", np.allclose((mid[..., 0] - 0.5) * 2, 2 * s * gain, atol=1e-5))
    ok("y is zero", np.allclose(mid[..., 1], 0.5, atol=1e-6))


def test_limit_and_threshold():
    out = m.vf_fieldmap(_ramp(), gain=100.0, scale=0.05)
    ok("limited to 1", np.allclose(out[8:24, 8:24, 0], 1.0, atol=1e-6))
    ok("above-luma threshold is neutral", np.allclose(m.vf_fieldmap(_ramp(), thresh=2.0)[..., :2], 0.5))


def test_round_bump_gives_round_field():
    """The same bump, in pixels, pushes the same distance on screen across and down, on square, wide and tall frames
    (the outlet's x is a fraction of the frame width, its y of the height)."""
    for h, w in ((180, 180), (180, 320), (320, 180)):
        yy, xx = np.mgrid[0:h, 0:w]
        cy, cx, r = h // 2, w // 2, np.arange(4, 40)
        t = np.ones((h, w, 4), np.float32)
        t[..., :3] = (0.5 * np.exp(-((yy - cy) ** 2 + (xx - cx) ** 2) / (2 * 15.0 ** 2)))[..., None]
        out = m.vf_fieldmap(t, scale=2.0 / h, thresh=-1.0)
        across, down = (out[cy, cx + r, 0] - 0.5) * w / h, out[cy + r, cx, 1] - 0.5
        ok(f"{w}x{h}: across matches down", np.abs(across - down).max() < 0.03 * np.abs(down).max())
        ok(f"{w}x{h}: not vacuous", np.abs(down).max() > 0.01)


if __name__ == "__main__":
    sys.exit(run(globals()))
