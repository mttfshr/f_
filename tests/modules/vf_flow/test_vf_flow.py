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

if __name__ == "__main__":
    sys.exit(run(globals()))
