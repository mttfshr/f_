"""test_tf_mix.py -- tier-1 checks for f_tf_mix: the mirror against exact answers, and the codebox file's own text against the mirror.
Run:  tests/run.sh -q tests/modules/tf_mix/test_tf_mix.py"""
import sys

import numpy as np

import paths as _paths
from harness import check, run
import codebox_np
import tf_mix_mirror as m

F = np.float32
H, W = 48, 80
GEN = _paths.REPO / "src/f_tf_mix/codebox_mix.gen"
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
    return m.mix(a, b, H, W, **k)


def ramp():
    t = np.ones((H, W, 4), F)
    t[..., :3] = np.linspace(0, 1, W, dtype=F)[None, :, None]
    return t


def test_ends_and_halfway():
    a, b = noise(1), noise(2)
    check("Blend 0, Level off: A exactly", np.abs(go(a, b, mode=0, amount=0, level=0)[0] - a).max(), 1e-5)
    check("Blend 1, Level off: B exactly", np.abs(go(a, b, mode=0, amount=1, level=0)[0] - b).max(), 1e-5)
    check("Fill 0, Level off: A exactly", np.abs(go(a, b, amount=0, level=0)[0] - a).max(), 1e-5)
    for lev in (0, 1):
        check(f"equal, 60 apart, halfway, level {lev}: 30", off(axis(go(even(1, 0), even(1, 60), mode=0, amount=.5, level=lev)[0]), 30), 1e-3)
    p = go(even(1, 0), even(1, 90), mode=0, amount=.5)[1]
    check("equal at 90 degrees: no direction", p[..., 3].max(), 1e-6)


def test_level():
    for s in (.1, 1, 64):
        raw, pack = go(even(s, 25, .7), None)
        check(f"strength {s}: becomes E / (1 + E)", np.abs(raw[..., 0] + raw[..., 2] - s / (1 + s)).max(), 1e-5)
        check(f"strength {s}: same direction", off(axis(raw), 25), 1e-2)
        check(f"strength {s}: same directionality", np.abs(pack[..., 3] - .7).max(), 1e-4)
    a, b = even(64, 0), even(1, 60)
    plain, lev = (float(axis(go(a, b, mode=0, amount=.5, level=k)[0])[0, 0]) for k in (0, 1))
    check("strong A, halfway: Level off stays near A (deg)", plain, 1.)
    check("strong A, halfway: Level on turns 15", abs(lev - 15), 1.)


def test_one_side_patched():
    a = noise(3)
    for mode in range(3):
        for k in (0., .3, 1.):
            for name, pair in (("A", (a, None)), ("B", (None, a))):
                check(f"mode {mode}, Mix {k}, only {name}", np.abs(go(*pair, mode=mode, amount=k, level=0)[0] - a).max(), 1e-5)
        raw, pack = go(None, None, mode=mode)
        check(f"mode {mode}, nothing patched: neutral", max(np.abs(raw - ZERO).max(), np.abs(pack - [.5, .5, 0, 0]).max()), 0)
    z = np.broadcast_to(ZERO, (H, W, 4)).astype(F)
    check("a patched B that is zero counts", np.abs(go(a, z, mode=0, amount=1)[0] - ZERO).max(), 1e-6)


def test_fill():
    b = even(1, 60)
    check("A strong and directional: A kept", off(axis(go(even(50, 0), b)[0]), 0), 1e-3)
    check("A zero: B", off(axis(go(np.broadcast_to(ZERO, (H, W, 4)).astype(F), b)[0]), 60), 1e-2)
    check("A strong, no direction: B", off(axis(go(even(50, 0, 0.), b)[0]), 60), 1e-2)
    t = even(1, 0) - ZERO
    a = ZERO + t * (np.linspace(0, 3, W, dtype=F)[None, :, None] * [1, 1, 1, 0]).astype(F)
    step = np.abs(np.diff(go(a, b)[0], axis=1)).max()
    check("no hard line as A grows (largest step)", step, .06)


def test_picture_and_add():
    a, b = noise(4), noise(5)
    got = go(a, b, mode=0, amount=.8, level=0, picture=ramp())[0]
    k = .8 * np.linspace(0, 1, W)[None, :, None]
    check("Mix by picture", np.abs(got - (a * (1 - k) + b * k)).max(), 1e-4)
    got = go(a, b, mode=1, amount=.5, level=0)[0]
    want = a + (b - ZERO) * .5
    check("Add", np.abs(got - want)[..., :3].max(), 1e-4)


def test_valid_and_bypass():
    for mode in range(3):
        raw, pack = go(noise(6), noise(7), mode=mode, amount=.6)
        r = np.hypot(raw[..., 0] - raw[..., 2], 4 * (raw[..., 1] - .5))
        tr = raw[..., 0] + raw[..., 2]
        check(f"mode {mode}: smaller eigenvalue below zero", max(0., float((r - tr).max())), 1e-5)
        check(f"mode {mode}: packed direction agrees", np.abs((pack[..., 0] * 2 - 1) * r - (raw[..., 0] - raw[..., 2])).max(), 1e-5)
    a = noise(8)
    check("bypass is A exactly", np.abs(go(a, noise(9), bypass_gate=1)[0] - a).max(), 1e-5)


def test_mutation_empty_inlet():
    bad = go(noise(3), None, mode=0, amount=1., mut="empty")[0]
    check("an empty B read as a tensor is caught (0 = caught)", 0 if np.abs(bad - noise(3)).max() > .1 else 1, 0)


def test_codebox_text_matches_the_mirror():
    a, b, pic = noise(10), noise(11), ramp()
    black = np.zeros((H, W, 4), F)
    for mode in range(3):
        for kw in (dict(), dict(amount=.4, level=0), dict(amount=.7, picture=pic), dict(bypass_gate=1)):
            for na, nb in ((a, b), (a, None), (None, b), (None, None)):
                tex = [None, *(black if t is None else t for t in (na, nb, kw.get("picture")))]
                outs = codebox_np.execute(GEN, tex, size=(H, W), **m.params(mode=mode, **kw))
                for k, ref in enumerate(go(na, nb, mode=mode, **kw)):
                    e = np.abs(outs[k] - ref).max() / (1 + np.abs(ref).max())
                    check(f"mode {mode} {[*kw]} A {na is not None} B {nb is not None} outlet {k}", e, 2e-6)


if __name__ == "__main__":
    sys.exit(run(globals()))
