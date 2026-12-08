"""Tier-1 checks of the f_vf_prism mirror against closed forms.

Run:  tests/run.sh tests/modules/vf_prism/test_vf_prism.py
"""
import sys

import numpy as np

from harness import check, run  # noqa: E402
import vf_prism_mirror as m  # noqa: E402

N = 64
STEP = 1.0 / 255.0


def ok(label, cond):
    check(label, 0.0 if cond else 1.0, 0.5)


def _block(rgb=(1.0, 1.0, 1.0)):
    t = np.zeros((N, N, 4), np.float32)
    t[24:40, 16:24, :3] = rgb
    t[..., 3] = 1.0
    return t


def _field(vx=0.0, vy=0.0):
    t = np.full((N, N, 4), 0.5, np.float32)
    t[..., 0], t[..., 1] = 0.5 + 0.5 * vx, 0.5 + 0.5 * vy
    return t


def test_zero_reach_gates_each_pixel_on_itself():
    s = _block()
    layer = m.vf_prism(s, _field(1.0), reach=0.0)[1]
    check("layer is the gated source", np.abs(layer[..., :3] - s[..., :3]).max(), STEP)


def test_pure_red_casts_a_red_echo_downstream():
    # reach 16 texels along +x, no spread: the block at columns 16-23 echoes at 32-39
    layer = m.vf_prism(_block((1.0, 0.0, 0.0)), _field(1.0), reach=0.25, spread=0.0)[1]
    ok("echo is red", layer[32, 36, 0] > 0.99 and layer[32, 36, 1] == 0 and layer[32, 36, 2] == 0)
    ok("nothing at the block itself", layer[32, 20, 0] == 0)


def test_spread_splits_white_into_colors():
    for spread, split in ((0.0, False), (0.5, True)):
        layer = m.vf_prism(_block(), _field(1.0), reach=0.25, spread=spread)[1]
        got = np.abs(layer[..., 0] - layer[..., 2]).max() > 0.5
        ok("spread %s" % spread, got == split)


def test_gain_zero_mix_zero_and_bypass_return_the_source():
    s = _block((0.8, 0.4, 0.2))
    for kw in (dict(gain=0.0), dict(mix_pct=0.0), dict(bypass_gate=1.0)):
        check("source", np.abs(m.vf_prism(s, _field(1.0), **kw)[0] - s).max(), STEP)


def test_dark_source_gives_a_neutral_vecfield():
    vec = m.vf_prism(np.zeros((N, N, 4), np.float32), _field(1.0))[2]
    check("neutral", np.abs(vec[..., :2] - 0.5).max(), STEP)


if __name__ == "__main__":
    sys.exit(run(globals()))
