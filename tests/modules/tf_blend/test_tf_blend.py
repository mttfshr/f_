"""test_tf_blend.py -- tier-1 checks for f_tf_blend: the mirror against exact answers, and the codebox file's own text against the mirror.
Run:  tests/run.sh -q tests/modules/tf_blend/test_tf_blend.py"""
import sys

import numpy as np

import paths as _paths
from harness import check, run
import codebox_np
import tf_blend_mirror as m

F = np.float32
H, W = 48, 80
GEN = _paths.REPO / "src/f_tf_blend/codebox_blend.gen"
ZERO = np.array([0, .5, 0, 1], F)


def even(strength, deg, coh=1.):
    """One tensor everywhere; deg is its strongest axis."""
    a, t = np.radians(2 * deg), np.empty((H, W, 4), F)
    t[:] = strength / 2 * (1 + coh * np.cos(a)), strength / 4 * coh * np.sin(a) + .5, strength / 2 * (1 - coh * np.cos(a)), 1
    return t


def noise(seed, top=60.):
    r = np.random.default_rng(seed)
    s, d, c = r.random((H, W)) ** 4 * top, r.random((H, W)) * 180, r.random((H, W))
    a, t = np.radians(2 * d), np.empty((H, W, 4), F)
    t[..., 0], t[..., 1], t[..., 2], t[..., 3] = s / 2 * (1 + c * np.cos(a)), s / 4 * c * np.sin(a) + .5, s / 2 * (1 - c * np.cos(a)), 1
    return t


def axis(raw):
    return np.degrees(np.arctan2(2 * (raw[..., 1] - .5) * 2, raw[..., 0] - raw[..., 2]).astype(float)) / 2 % 180


def off(a, b):
    return float(np.abs((np.asarray(a) - b + 90) % 180 - 90).max())


def go(a, b, **k):
    return m.blend(a, b, H, W, **k)


def ramp():
    t = np.ones((H, W, 4), F)
    t[..., :3] = np.linspace(0, 1, W, dtype=F)[None, :, None]
    return t


def full(t):
    return np.broadcast_to(t, (H, W, 4)).astype(F)


def test_in2_zero_is_a():
    a, b = noise(1), noise(2)
    for mode, name in enumerate(m.NAMES):
        check(f"{name} at 0, Level off: A exactly", np.abs(go(a, b, mode=mode, in2=0, level=0)[0] - a).max(), 1e-5)


def test_level():
    for s in (.1, 1, 64):
        for mode, name in enumerate(m.NAMES):
            raw, pack = go(even(s, 25, .7), None, mode=mode)
            check(f"{name}, strength {s}: becomes E / (1 + E)", np.abs(raw[..., 0] + raw[..., 2] - s / (1 + s)).max(), 1e-5)
            check(f"{name}, strength {s}: same direction", off(axis(raw), 25), 1e-2)
            check(f"{name}, strength {s}: same directionality", np.abs(pack[..., 3] - .7).max(), 1e-4)


def test_one_side_patched():
    a = noise(3)
    for mode, name in enumerate(m.NAMES):
        for k in (0., .3, 1.):
            check(f"{name}, only A, In 2 at {k}", np.abs(go(a, None, mode=mode, in2=k, level=0)[0] - a).max(), 1e-5)
            check(f"{name}, only B, In 1 at {k}", np.abs(go(None, a, mode=mode, in1=k, level=0)[0] - a).max(), 1e-5)
            check(f"{name}, only B, In 2 at {k}", np.abs(go(None, a, mode=mode, in2=k, level=0)[0] - (ZERO + (a - ZERO) * [k, k, k, 1])).max(), 1e-5)
        raw, pack = go(None, None, mode=mode)
        check(f"{name}, nothing patched: neutral", max(np.abs(raw - ZERO).max(), np.abs(pack - [.5, .5, 0, 0]).max()), 0)


def test_fill():
    b = even(1, 60)
    check("A strong and directional: A kept", off(axis(go(even(50, 0), b)[0]), 0), 1e-3)
    check("A zero: B", off(axis(go(full(ZERO), b)[0]), 60), 1e-2)
    check("A strong, no direction: B", off(axis(go(even(50, 0, 0.), b)[0]), 60), 1e-2)
    t = even(1, 0) - ZERO
    a = ZERO + t * (np.linspace(0, 3, W, dtype=F)[None, :, None] * [1, 1, 1, 0]).astype(F)
    check("no hard line as A grows (largest step)", np.abs(np.diff(go(a, b)[0], axis=1)).max(), .06)


def test_add():
    a, b = noise(4), noise(5)
    got = go(a, b, mode=m.ADD, in2=.5, level=0)[0]
    check("Add", np.abs(got - (a + (b - ZERO) * .5))[..., :3].max(), 1e-4)
    check("equal, 60 apart: 30", off(axis(go(even(1, 0), even(1, 60), mode=m.ADD)[0]), 30), 1e-3)
    check("equal at 90 degrees: no direction", go(even(1, 0), even(1, 90), mode=m.ADD)[1][..., 3].max(), 1e-6)


def test_direction():
    a = noise(4)
    raw, pack = go(a, even(1, 70, .6), mode=m.DIRECTION, level=0)
    check("A's strength", np.abs((raw - a)[..., 0] + (raw - a)[..., 2]).max(), 2e-5)
    strong = a[..., 0] + a[..., 2] > .01
    check("B's direction", off(axis(raw)[strong], 70), 5e-2)
    check("B's directionality", np.abs(pack[..., 3][strong] - .6).max(), 1e-3)


def test_turn():
    # axis() is across the lines, so lines at L degrees have axis L + 90
    a = noise(4)
    check("flat B lines change nothing", np.abs(go(a, even(1, 90), mode=m.TURN, level=0)[0] - a).max(), 2e-5)
    for la, lb in ((0, 30), (20, 50), (100, 130), (170, 45)):
        raw, pack = go(even(3, la + 90, .8), even(1, lb + 90), mode=m.TURN)
        check(f"lines at {la} turned by {lb}", off(axis(raw) - 90, la + lb), 1e-2)
        check(f"lines at {la} turned by {lb}: directionality kept", np.abs(pack[..., 3] - .8).max(), 1e-5)


def test_weak_b_acts_less():
    a = noise(4)
    for mode in (m.DIRECTION, m.TURN):
        check(f"{m.NAMES[mode]}: a zero B leaves A alone", np.abs(go(a, full(ZERO), mode=mode, level=0)[0] - a).max(), 1e-5)
        half = go(a, even(.5, 30), mode=mode, level=0)[0]
        check(f"{m.NAMES[mode]}: strength 0.5 is In 2 at 0.5", np.abs(half - go(a, even(1, 30), mode=mode, in2=.5, level=0)[0]).max(), 2e-5)
        check(f"{m.NAMES[mode]}: strength 9 is strength 1", np.abs(go(a, even(9, 30), mode=mode)[0] - go(a, even(1, 30), mode=mode)[0]).max(), 1e-5)


def scaled(t, k):
    return (ZERO + (t - ZERO) * [k, k, k, 1]).astype(F)


def test_mixer_dials():
    """In 1, In 2 and Master as in vs_blendmode_mixer: each side by its amount, then the result."""
    a, b = noise(4), noise(5)
    for mode, name in enumerate(m.NAMES):
        whole = go(a, b, mode=mode, in1=.7, in2=.6)[0]
        check(f"{name}: Master 0.4", np.abs(go(a, b, mode=mode, in1=.7, in2=.6, master=.4)[0] - scaled(whole, .4)).max(), 1e-5)
        check(f"{name}: Master 0 is neutral", np.abs(go(a, b, mode=mode, master=0)[0] - ZERO).max(), 1e-6)
        check(f"{name}: In 1 with In 2 at 0", np.abs(go(a, b, mode=mode, in1=.3, in2=0, level=0)[0] - scaled(a, .3)).max(), 1e-5)
        for which in ("in1", "in2"):
            lo, hi = (go(a, b, mode=mode, **{which: v})[0] for v in (-1e-4, 1e-4))
            check(f"{name}: no jump as {which} crosses 0", np.abs(lo - hi).max(), 1e-3)
    got = go(a, b, mode=m.ADD, in1=.5, in2=.25, level=0)[0]
    check("Add is In 1 * A + In 2 * B", np.abs(got - (scaled(a, .5) + scaled(b, .25) - ZERO))[..., :3].max(), 1e-4)
    check("Fill with In 1 at 0 is B alone", np.abs(go(a, b, in1=0, level=0)[0] - b).max(), 1e-5)


def test_negative_turns_90():
    a, b = even(2, 20, .8), even(1, 50, .8)
    for mode, name in enumerate(m.NAMES):
        check(f"{name}: In 1 at -1, alone", off(axis(go(a, None, mode=mode, in1=-1)[0]), 110), 1e-2)
        check(f"{name}: In 2 at -1, alone", off(axis(go(None, b, mode=mode, in2=-1)[0]), 140), 1e-2)
    check("Direction: In 2 at -1 is across B", off(axis(go(a, b, mode=m.DIRECTION, in2=-1)[0]), 140), 1e-2)
    turned = axis(go(a, b, mode=m.TURN)[0])
    check("Turn: In 2 at -1 is 90 more", off(axis(go(a, b, mode=m.TURN, in2=-1)[0]) - turned, 90), 1e-2)
    check("In 1 at -0.5: half the leveled strength", np.abs(go(a, None, in1=-.5)[1][..., 2] - .5 * 2 / 3).max(), 1e-6)


def test_picture():
    a, b = noise(4), noise(5)
    x = np.linspace(0, 1, W)
    for mode, name in enumerate(m.NAMES):
        got = go(a, b, mode=mode, in2=-.8, picture=ramp())[0]
        for col in (0, 20, 41, W - 1):
            want = go(a, b, mode=mode, in2=-.8 * x[col])[0]
            check(f"{name}: In 2 by picture, column {col}", np.abs(got - want)[:, col].max(), 1e-4)


def test_valid_and_bypass():
    for mode, name in enumerate(m.NAMES):
        for k in (-1, -.3, .6, 1):
            raw, pack = go(noise(6), noise(7), mode=mode, in1=-.7, in2=k)
            r = np.hypot(raw[..., 0] - raw[..., 2], 4 * (raw[..., 1] - .5))
            tr = raw[..., 0] + raw[..., 2]
            check(f"{name} {k}: smaller eigenvalue below zero", max(0., float((r - tr).max())), 1e-5)
            check(f"{name} {k}: packed direction agrees", np.abs((pack[..., 0] * 2 - 1) * r - (raw[..., 0] - raw[..., 2])).max(), 1e-5)
    a = noise(8)
    for mode, name in enumerate(m.NAMES):
        check(f"{name}: bypass is A exactly", np.abs(go(a, noise(9), mode=mode, in1=.2, in2=-.5, master=.3, bypass_gate=1)[0] - a).max(), 1e-5)


def test_mutations_are_caught():
    bad = go(noise(3), None, mut="empty")[0]
    check("an empty B read as a tensor (0 = caught)", 0 if np.abs(bad - go(noise(3), None)[0]).max() > .1 else 1, 0)
    bad = go(noise(3), even(1, 90), mode=m.TURN, mut="unsigned")[0]
    check("Turn without the sign (0 = caught)", 0 if np.abs(bad - go(noise(3), even(1, 90), mode=m.TURN)[0]).max() > .1 else 1, 0)


def test_codebox_text_matches_the_mirror():
    a, b, pic = noise(10), noise(11, 3.), ramp()
    black = np.zeros((H, W, 4), F)
    for mode, name in enumerate(m.NAMES):
        for kw in (dict(), dict(in1=-.6, in2=.4, level=0), dict(in1=.3, in2=-.7, master=.5, picture=pic), dict(in1=.4, bypass_gate=1)):
            for na, nb in ((a, b), (a, None), (None, b), (None, None)):
                tex = [None, *(black if t is None else t for t in (na, nb, kw.get("picture")))]
                outs = codebox_np.execute(GEN, tex, size=(H, W), **m.params(mode=mode, **kw))
                for k, ref in enumerate(go(na, nb, mode=mode, **kw)):
                    e = np.abs(outs[k] - ref).max() / (1 + np.abs(ref).max())
                    check(f"{name} {[*kw]} A {na is not None} B {nb is not None} outlet {k}", e, 5e-6)


if __name__ == "__main__":
    sys.exit(run(globals()))
