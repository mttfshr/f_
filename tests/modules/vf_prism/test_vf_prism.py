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


def _echo(layer, h, w):
    """Where a channel's light sits: its centre in pixels from the frame's centre, and its spread (covariance)."""
    yy, xx = np.mgrid[0:h, 0:w]
    m0 = layer.sum()
    x, y = (layer * xx).sum() / m0, (layer * yy).sum() / m0
    c = np.array([[(layer * (xx - x) ** 2).sum(), (layer * (xx - x) * (yy - y)).sum()],
                  [(layer * (xx - x) * (yy - y)).sum(), (layer * (yy - y) ** 2).sum()]]) / m0
    return np.array([x - w // 2, y - h // 2]), c


def test_spread_turns_and_feather_runs_across_on_a_wide_frame():
    """One white dot at the centre of a 320 x 180 frame, pushed 45 degrees on screen. In pixels: green lands along the field,
    red and blue the same distance out, turned by + and - Spread; Feather widens the echo square to the push, by the closed
    form of the eleven weights; and where one channel's gate is open, outlet 2 points the way that channel went."""
    h, w, reach, spread = 180, 320, 0.25, 0.4
    s = np.zeros((h, w, 4), np.float32)
    s[h // 2 - 3:h // 2 + 4, w // 2 - 3:w // 2 + 4, :3], s[..., 3] = 1.0, 1.0
    f = np.full((h, w, 4), 0.5, np.float32)
    push = np.array([0.6, 0.6])                          # on screen, in frame heights
    f[..., 0], f[..., 1], f[..., 3] = 0.5 + 0.5 * push[0] * h / w, 0.5 + 0.5 * push[1], 1.0
    d = push * reach * h                                 # pixels

    def turned(a):
        return np.array([d[0] * np.cos(a) - d[1] * np.sin(a), d[0] * np.sin(a) + d[1] * np.cos(a)])

    def miss(**kw):
        layer = m.vf_prism(s, f, reach=reach, spread=spread, threshold=0.4, feather=0.0, **kw)[1]
        return max(float(np.hypot(*(_echo(layer[..., c].astype(float), h, w)[0] - turned(a))))
                   for c, a in enumerate((spread, 0.0, -spread)))
    check("echoes land where turning on screen puts them (pixels)", miss(), 0.6)
    ok("turned in 0 to 1 coordinates they miss", miss(width=h, height=h) > 3.0)

    wide = m.vf_prism(s, f, reach=reach, spread=spread, threshold=0.4, feather=0.3)[1]
    hard = m.vf_prism(s, f, reach=reach, spread=spread, threshold=0.4, feather=0.0)[1]
    grow = _echo(wide[..., 1].astype(float), h, w)[1] - _echo(hard[..., 1].astype(float), h, w)[1]
    along, across = np.array([1, 1]) / 2 ** 0.5, np.array([-1, 1]) / 2 ** 0.5
    wts = np.array([0.0093, 0.0280, 0.0660, 0.1220, 0.1747, 0.2000, 0.1747, 0.1220, 0.0660, 0.0280, 0.0093])
    step = 0.3 * np.sin(spread) * np.hypot(*d)           # pixels per tap
    want = step ** 2 * (wts * np.arange(-5, 6) ** 2).sum() / wts.sum()
    check("Feather widens it across the push by the taps' own variance", abs(across @ grow @ across - want) / want, 0.05)
    check("and not along it", abs(along @ grow @ along) / want, 0.05)

    layer, vec = m.vf_prism(s, f, reach=0.12, spread=0.5, threshold=0.4, feather=0.0)[1:]
    v = (vec[..., :2].astype(float) * 2 - 1) * [w, h]
    for c, a in enumerate((0.5, 0.0, -0.5)):
        alone = (layer[..., c] > 0.9) & (layer[..., :3].sum(-1) - layer[..., c] < 0.01)
        ok(f"channel {c} is alone somewhere", alone.sum() > 5)
        vx, vy = v[alone].mean(0)
        t = turned(a)
        check(f"outlet 2 points the way channel {c} went (degrees)",
              abs(np.degrees(np.arctan2(vx * t[1] - vy * t[0], vx * t[0] + vy * t[1]))), 1.5)


def test_without_spread_and_feather_the_frame_shape_changes_nothing():
    """The push is already in frame fractions: only Spread and Feather need the frame's shape."""
    s, f = _block((1.0, 0.7, 0.3)), _field(0.6, -0.3)
    a, b = (m.vf_prism(s, f, reach=0.2, spread=0.0, feather=0.0, threshold=0.2, width=x, height=64) for x in (64, 160))
    check("all three outlets", max(float(np.abs(p - q).max()) for p, q in zip(a, b)), 0.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
