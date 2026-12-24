"""Tier-1 checks of the f_vf_flow mirror against closed forms.

Run:  tests/run.sh tests/modules/vf_flow/test_vf_flow.py
"""
import sys

import numpy as np

from harness import check, run  # noqa: E402
import vf_flow_mirror as m  # noqa: E402


def ok(label, cond):
    check(label, 0.0 if cond else 1.0, 0.5)

def test_direction_follows_angle_and_red():
    src = np.full((4, 4, 4), 0.5, np.float32)
    ok("quarter turn from angle", np.allclose(m.vf_flow(src, angle=0.25)[..., :2], [0.5, 1.0], atol=1e-6))
    src[..., 0] = 0.75
    ok("quarter turn from red", np.allclose(m.vf_flow(src, spread=1.0)[..., :2], [0.5, 1.0], atol=1e-6))
    ok("bypass neutral", np.allclose(m.vf_flow(src, bypass_gate=1.0), [0.5, 0.5, 0.5, 1.0]))


def test_direction_is_the_same_on_screen_on_any_frame():
    """Decoded and put in pixels, the vector points at `angle` on a square, a wide and a tall frame, one frame height
    long unless the outlet's range cuts it (tall frames only)."""
    for h, w in ((90, 90), (90, 160), (160, 90)):
        src = np.full((h, w, 4), 0.5, np.float32)
        for turn in (0.0, 0.1, 0.35, 0.6):
            out = m.vf_flow(src, angle=turn)[0, 0].astype(float)
            px, py = (out[0] * 2 - 1) * w, (out[1] * 2 - 1) * h
            a = 2 * np.pi * turn
            ok(f"{w}x{h} angle {turn}: direction", abs(px * np.sin(a) - py * np.cos(a)) < 1e-4 * h)
            ok(f"{w}x{h} angle {turn}: forward, no longer than a frame height", 0 < px * np.cos(a) + py * np.sin(a) < h * 1.0001)
            if w >= h:
                ok(f"{w}x{h} angle {turn}: one frame height long", abs(np.hypot(px, py) - h) < 1e-3 * h)
            ok(f"{w}x{h} angle {turn}: in range", 0 <= out[:2].min() and out[:2].max() <= 1)


if __name__ == "__main__":
    sys.exit(run(globals()))
