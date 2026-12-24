"""test_tf_author.py -- tier-1 checks for f_tf_author: the mirror against exact answers, and the codebox file's own text against
the mirror (tests/lib/codebox_np.py). bench_tf_author.py checks the GPU.
Run:  tests/run.sh -q tests/modules/tf_author/test_tf_author.py"""
import sys

import numpy as np

import paths as _paths
from harness import check, run
import codebox_np
import gpu_sim as g
import tf_author_mirror as m

F = np.float32
H, W = 90, 160
SHAPES = ((90, 160), (120, 120), (160, 90))
NONE = ((m.OFF, .5, .5),) * 4


def pts(*p):
    return tuple(p) + NONE[len(p):]


def off(a, b):
    """Angle between two lines, degrees."""
    return np.abs((np.asarray(a) - b + 90) % 180 - 90)


def polar(h, w, x, y):
    nx, ny, _, _ = g.grid(h, w)
    dx, dy = (nx.astype(float) - x) * w / h, ny.astype(float) - y
    return np.hypot(dx, dy), np.arctan2(dy, dx)


def exact(h, w, points, angle):
    """The published form: a constant plus each point's turn times its bearing. Uses atan2, unlike the module."""
    return (angle + sum(np.degrees(m.TURN[k] * polar(h, w, x, y)[1]) for k, x, y in points)) % 180


def turn(points, x, y, rad, h=360, w=640, **kw):
    """Turns of the marks along a circle of radius rad (frame heights) around (x, y), read from the packed outlet, and the
    largest single step in degrees."""
    p = m.author(h, w, points, core=.001, **kw)[1]
    f = np.linspace(0, 2 * np.pi, 361)
    col = np.clip(((x + rad * np.cos(f) * h / w) * w).astype(int), 0, w - 1)
    row = np.clip(((y + rad * np.sin(f)) * h).astype(int), 0, h - 1)
    row[-1], col[-1] = row[0], col[0]                    # sin(2 pi) isn't exactly 0: close the circle on the same pixel
    z = (p[row, col, 0] - .5) + 1j * (p[row, col, 1] - .5)
    d = np.angle(z[1:] / z[:-1])
    return d.sum() / (4 * np.pi), np.degrees(np.abs(d).max()) / 2


def test_even_grain():
    for a in (0., 30., 90., 135., 179.):
        an, tr, co = m.marks(m.author(H, W, NONE, angle=a)[0])
        check(f"angle {a}: marks lie at it", off(an, a).max(), 1e-3)
        check(f"angle {a}: trace 1, coherence 1", max(np.abs(tr - 1).max(), np.abs(co - 1).max()), 1e-6)
    check("180 is 0", np.abs(m.author(H, W, NONE, angle=180.)[0] - m.author(H, W, NONE)[0]).max(), 1e-6)
    for s in (0., .4):
        check(f"stretch {s} is the coherence", np.abs(m.marks(m.author(H, W, NONE, stretch=s)[0])[2] - s).max(), 1e-6)


def test_matches_the_published_formula():
    sets = (m.DEFAULT, pts((m.WHORL, .3, .4), (m.CROSS, .8, .6)), ((1, .2, .2), (2, .8, .3), (3, .4, .8), (4, -.1, .6)))
    for h, w in SHAPES:
        for i, p in enumerate(sets):
            an, _, co = m.marks(m.author(h, w, p, angle=25.)[0])
            check(f"{w} x {h}, set {i}: angle error (deg)", off(an, exact(h, w, p, 25.))[co > .05].max(), .02)


def test_each_type_turns_by_its_amount_with_no_seam():
    for kind, want in list(m.TURN.items())[1:]:
        got, jump = turn(pts((kind, .5, .5)), .5, .5, .3)
        check(f"type {kind}: turn {want}", abs(got - want), 1e-3)
        check(f"type {kind}: largest step (deg)", jump, 3.)


def test_pairs_cancel_and_add():
    pair = pts((m.LOOP, .45, .5), (m.DELTA, .55, .5))
    check("Loop and Delta: no net turn outside", abs(turn(pair, .5, .5, .4)[0]), 1e-3)
    same = m.author(H, W, pts((m.LOOP, .4, .5), (m.DELTA, .4, .5)), angle=20.)
    an, _, co = m.marks(same[0])
    check("on the same spot: even grain again", off(an, 20.)[co > .05].max(), .02)
    two, one = (m.author(H, W, p)[1] for p in (pts((m.LOOP, .4, .5), (m.LOOP, .4, .5)), pts((m.WHORL, .4, .5))))
    check("two Loops point as a Whorl", np.abs(two - one)[..., :2].max(), 1e-5)


def test_whorl_is_round_and_angle_turns_star_to_rings():
    for h, w in SHAPES:
        _, b = polar(h, w, .5, .5)
        for a, add, name in ((0., 0., "star"), (90., 90., "rings")):
            an, _, co = m.marks(m.author(h, w, pts((m.WHORL, .5, .5)), angle=a)[0])
            check(f"{w} x {h}, angle {a}: {name}", off(an, np.degrees(b) + add)[co > .05].max(), .02)


def test_directionality_fades_at_the_point():
    c = .05
    r, _ = polar(361, 641, .5, .5)
    co = m.marks(m.author(361, 641, pts((m.LOOP, .5, .5)), core=c)[0])[2]
    check("zero on the point", co[180, 320], 1e-6)
    check("half at Core", np.abs(co[np.abs(r - c) < .0015] - .5).max(), .02)
    raw, pack = m.author(361, 641, pts((m.LOOP, .5, .5)), core=0.)
    check("Core 0 stays finite", 0 if np.isfinite(raw).all() and np.isfinite(pack).all() else 1, 0)


def test_valid_and_outlets_agree():
    rng = np.random.default_rng(1)
    for i in range(8):
        p = tuple((int(rng.integers(0, 5)), *rng.uniform(-.1, 1.1, 2)) for _ in range(4))
        raw, pack = m.author(H, W, p, angle=rng.uniform(0, 180), stretch=rng.uniform(.2, 1))
        xx, xy, yy = m.decode(raw)
        root = np.hypot(xx - yy, 2 * xy)
        check(f"{i}: smaller eigenvalue below zero", max(0., float(-((xx + yy - root) / 2).min())), 1e-6)
        check(f"{i}: trace 1", np.abs(xx + yy - 1).max(), 1e-6)
        check(f"{i}: coherence agrees", np.abs(root - pack[..., 3]).max(), 1e-5)
        on = root > .05
        check(f"{i}: direction agrees", max(np.abs((xx - yy) / np.maximum(root, 1e-9) - (pack[..., 0] * 2 - 1))[on].max(),
                                            np.abs(2 * xy / np.maximum(root, 1e-9) - (pack[..., 1] * 2 - 1))[on].max()), 1e-5)


def test_mask_scales_strength_only():
    t = g.texture(H, W)
    t[..., :3], t[..., 3] = np.linspace(0, 1, W, dtype=F)[None, :, None], 1
    (raw, pack), (_, full) = m.author(H, W, mask=t), m.author(H, W)
    _, tr, _ = m.marks(raw)
    check("strength follows brightness", np.abs(tr - np.linspace(0, 1, W)).max(), 1e-5)
    check("direction and coherence unchanged", np.abs(pack - full)[:, 1:, [0, 1, 3]].max(), 1e-5)
    check("black is neutral", max(np.abs(raw[:, 0] - [0, .5, 0, 1]).max(), np.abs(pack[:, 0] - [.5, .5, 0, 0]).max()), 1e-6)
    raw, pack = m.author(H, W, bypass_gate=1)
    check("bypass is neutral", max(np.abs(raw - [0, .5, 0, 1]).max(), np.abs(pack - [.5, .5, 0, 0]).max()), 1e-6)


CASES = (dict(), dict(points=NONE, angle=33., stretch=.5), dict(points=((1, .2, .2), (2, .8, .3), (3, .4, .8), (4, -.1, .6)), angle=70.),
         dict(points=((4, .3, .3), (3, .6, .6), (2, .1, .9), (1, .9, .1)), core=.2), dict(core=0.), dict(bypass_gate=1))


def test_codebox_text_matches_mirror():
    pic = np.random.default_rng(2).random((H, W, 4)).astype(F)
    for kw in CASES + (dict(mask=pic),):
        got = codebox_np.execute(_paths.REPO / "src/f_tf_author/codebox_author.gen", [None, pic], (H, W), **m.params(H, W, **kw))
        for k, ref in enumerate(m.author(H, W, **kw)):
            name = "mask" if "mask" in kw else kw
            check(f"{name}: outlet {k}", np.abs(got[k] - ref).max(), 1e-5)


def test_mutations_are_caught():
    p = ((1, .2, .2), (2, .8, .3), (3, .4, .8), (4, -.1, .6))
    for mut in ("aspect", "conj", "across"):
        an, _, co = m.marks(m.author(H, W, p, angle=25., mut=mut)[0])
        check(f"mutation '{mut}' breaks the formula check", 0 if off(an, exact(H, W, p, 25.))[co > .05].max() > 1 else 1, 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
