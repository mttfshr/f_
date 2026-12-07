"""Tier-1 checks of the f_vf_split mirror against closed forms.

Run:  tests/run.sh tests/modules/vf_split/test_vf_split.py
"""
import sys

import numpy as np

from harness import check, run  # noqa: E402
import vf_split_mirror as m  # noqa: E402


def ok(label, cond):
    check(label, 0.0 if cond else 1.0, 0.5)

def test_channels_and_bipolar():
    src = np.zeros((4, 4, 4), np.float32)
    src[..., 0], src[..., 1] = 0.75, 0.25
    x, y = m.vf_split(src)
    ok("unipolar", np.allclose(x[..., :3], 0.75) and np.allclose(y[..., :3], 0.25))
    x, y = m.vf_split(src, bipolar=1.0)
    ok("bipolar", np.allclose(x[..., :3], 0.5) and np.allclose(y[..., :3], -0.5))
    ok("bypass", np.allclose(m.vf_split(src, bypass_gate=1.0)[0], src))

if __name__ == "__main__":
    sys.exit(run(globals()))
