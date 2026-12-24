"""test_tf_strain.py -- tier-1 checks for f_tf_strain: the mirror against exact answers for known flows.
The mirror doesn't run the codeboxes; bench_tf_strain.py compares the two.
Run:  tests/run.sh -q tests/modules/tf_strain/test_tf_strain.py"""
import sys

import numpy as np

from harness import check, note, run
import gpu_sim as g
import tf_strain_mirror as m

F = np.float32
H, W = 90, 160                       # 16:9
RAW = dict(gain=1., floor_amt=0.)


def coords(h=H, w=W):
    """x, y in frame heights from the center."""
    nx, ny, _, _ = g.grid(h, w)
    return (nx - F(.5)) * F(w / h), ny - F(.5)


def frac(u, v):
    """A flow in frame heights, encoded by the contract: x as a fraction of the frame's width."""
    h, w = np.shape(u)
    return m.vecfield(u * F(h / w), v)


def linear(a, b, c, d, h=H, w=W):
    x, y = coords(h, w)
    return frac(a * x + b * y, c * x + d * y)


def expect(a, b, c, d):
    """Exact tensor from the gradient by eigenvectors, independent of the mirror's closed form: the weight of
    each strain axis is (strength -+ its share) / 2, strongest along the greatest squeeze."""
    s = np.array([[a, (b + c) / 2], [(b + c) / 2, d]])
    lam, vec = np.linalg.eigh(s)                      # ascending: [squeeze, stretch]
    e, dv = max(abs(lam)), (lam[1] - lam[0]) / 2
    return (e + dv) / 2 * np.outer(vec[:, 0], vec[:, 0]) + (e - dv) / 2 * np.outer(vec[:, 1], vec[:, 1])


FLOWS = {"slide": (0, .4, 0, 0), "stretch x": (.3, 0, 0, -.3), "spread": (.3, 0, 0, .3), "gather": (-.3, 0, 0, -.3),
         "mixed": (.2, .3, -.1, -.35)}


def test_known_flows_everywhere_including_edges():
    for name, f in FLOWS.items():
        raw = m.chain(linear(*f), average=.03, **RAW)[0]
        xx, xy, yy = m.decode(raw)
        j = expect(*f)
        err = max(np.abs(xx - j[0, 0]).max(), np.abs(xy - j[0, 1]).max(), np.abs(yy - j[1, 1]).max())
        check(f"{name}: tensor vs exact, whole frame", err, 1e-4)


def test_marks_lie_along_the_stretch():
    for name, f, want in (("stretch x", (.3, 0, 0, -.3), 0.), ("slide", (0, .4, 0, 0), 45.), ("stretch y", (-.3, 0, 0, .3), 90.)):
        for axis, turn in ((0, 0.), (1, 90.)):
            p = m.chain(linear(*f), axis=axis, **RAW)[1]
            mark = np.degrees(.5 * np.arctan2(p[..., 1] - .5, p[..., 0] - .5)) + 90
            off = np.abs((mark - want - turn + 90) % 180 - 90).max()
            check(f"{name}, axis {axis}: mark angle error (deg)", off, .1)


def test_turning_and_even_flow_give_nothing():
    for name, tex in (("turning", linear(0, -.5, .5, 0)), ("even", m.vecfield(np.full((H, W), .4), np.full((H, W), -.2)))):
        a, b, c, d = m.chain(tex, average=.03, gain=1., floor_amt=.01)
        check(f"{name}: raw neutral", np.abs(a - [0, .5, 0, 1]).max(), 1e-6)
        check(f"{name}: packed neutral", np.abs(b - [.5, .5, 0, 0]).max(), 1e-6)
    check("turning: spin outlet", np.abs(m.chain(linear(0, -.5, .5, 0), gain=1.)[3][..., 0] - 1).max(), 1e-4)
    check("spread outlet", np.abs(m.chain(linear(.3, 0, 0, .3), gain=1.)[2][..., 0] - .8).max(), 1e-4)
    check("gather outlet", np.abs(m.chain(linear(-.3, 0, 0, -.3), gain=1.)[2][..., 0] - .2).max(), 1e-4)


def test_turning_is_not_strain_at_any_frame_shape():
    for h, w in ((90, 160), (120, 120), (160, 90)):
        t = m.chain(linear(0, -.5, .5, 0, h, w), **RAW)[0][..., [0, 2]].sum(-1)
        check(f"{w} x {h}: turning reads as zero", float(np.max(t)), 1e-4)


def smooth_flow(h, w, seed=3, k=6, wmax=2.5):
    rng = np.random.default_rng(seed)
    x, y = coords(h, w)
    u, v = np.zeros((h, w)), np.zeros((h, w))
    for _ in range(k):
        a, b, p, q = rng.normal(size=4) * [wmax * 2, wmax * 2, 3, 3]
        u += rng.normal() * .08 * np.sin(a * x + b * y + p)
        v += rng.normal() * .08 * np.sin(a * y - b * x + q)
    return frac(u, v)


def test_always_a_valid_tensor_and_outlets_agree():
    tex = smooth_flow(H, W)
    for avg in (0., .03, .08):
        for kw in (dict(gain=1., floor_amt=0.), dict(gain=.5, floor_amt=.1, axis=1)):
            raw, pack = m.chain(tex, average=avg, **kw)[:2]
            xx, xy, yy = m.decode(raw)
            lo = (xx + yy) / 2 - np.hypot((xx - yy) / 2, xy)
            check(f"average {avg}: smaller eigenvalue below zero", max(0., -lo.min()), 1e-6)
            on = xx + yy > 1e-2
            root = np.hypot(xx - yy, 2 * xy)
            safe = np.maximum(xx + yy, 1e-9)
            check("coherence outlets agree", np.abs(root / safe - pack[..., 3])[on].max(), 1e-4)
            big = on & (root > 1e-2)
            check("direction outlets agree", np.abs((xx - yy) / np.maximum(root, 1e-9) - (pack[..., 0] * 2 - 1))[big].max(), 1e-4)


def test_average_lets_directions_disagree():
    # A flow that can't spread is fully directional everywhere until neighbors are averaged: the reason for the control.
    x, y = coords()
    tex = frac(.2 * np.sin(12 * x) * np.cos(12 * y), -.2 * np.cos(12 * x) * np.sin(12 * y))
    off, on = (m.chain(tex, average=a, **RAW)[1][..., 3] for a in (0., .06))
    note("coherence 5th percentile, average 0", np.percentile(off, 5))
    note("coherence 5th percentile, average .06", np.percentile(on, 5))
    check("average 0: directional (5th percentile below .9)", 0 if np.percentile(off, 5) > .9 else 1, 0)
    check("average .06: frees it (5th percentile above .8)", 0 if np.percentile(on, 5) < .8 else 1, 0)
    t = m.stage_a(tex)[0]
    check("average 0 changes nothing", np.abs(m.stage_b(t, 0., 0) - t)[..., :3].max(), 1e-5)
    one = g.texture(65, 65)
    one[32, 32, :3] = 81.
    b = m.stage_b(m.stage_b(one, 8 / 65, 0), 8 / 65, 1)[..., 0]
    check("tent weights: center 81, sum 81 x 81", max(abs(b[32, 32] - 1.), abs(b.sum() - 81.)), 1e-2)


def test_gain_and_floor_change_strength_only():
    tex = smooth_flow(H, W)
    base = m.chain(tex, average=.03, gain=1., floor_amt=0.)[1]
    for kw in (dict(gain=.3, floor_amt=0.), dict(gain=1., floor_amt=.2)):
        p = m.chain(tex, average=.03, **kw)[1]
        on = (p[..., 2] > 1e-2) & (base[..., 3] > .05)
        check(f"{kw}: direction and coherence unchanged", np.abs(p - base)[..., [0, 1, 3]][on].max(), 2e-3)
    j = .3                                              # strength of this flow at Gain 1
    tr = lambda f: m.chain(linear(.3, 0, 0, -.3), gain=1., floor_amt=f)[0][45, 80, [0, 2]].sum()
    check("floor above strength hides", tr(.31), 0)
    check("floor at half strength shows all", abs(tr(.15) - j), 1e-4)
    check("raw outlet isn't clipped", abs(m.chain(linear(.3, 0, 0, -.3), gain=20., floor_amt=0.)[0][45, 80, [0, 2]].sum() - 6.), 1e-2)


def test_unconnected_and_bypass_are_neutral():
    want = ([0, .5, 0, 1], [.5, .5, 0, 0], [.5, .5, .5, 1], [.5, .5, .5, 1])
    tex = smooth_flow(H, W)
    for name, outs in (("vs_black, flag lagging", m.chain(g.texture(H, W), src_vecfield=1)),
                       ("flag off", m.chain(tex, src_vecfield=0)), ("bypass", m.chain(tex, bypass_gate=1)),
                       ("gain 0", m.chain(tex, gain=0.))):
        for i, (o, n) in enumerate(zip(outs, want)):
            check(f"{name}: outlet {i} neutral", np.abs(o - np.array(n, F)).max(), 1e-6)


def test_no_grid_from_a_coarse_solver():
    """A 256-square flow scaled up to 1080 rows: how far strength strays from the same flow made at full size."""
    h, w = 1080, 256                                    # a tall strip keeps the test quick; rows are what matter
    ny = ((np.arange(h) + .5) / h).astype(F)
    f = lambda t: .4 * np.sin(2 * np.pi * 3 * t)
    lowres = m.vecfield(np.broadcast_to(f((np.arange(256) + .5) / 256)[:, None], (256, 256)), 0.)
    nx, nyy, _, _ = g.grid(h, w)
    up = g.sample(lowres, nx, nyy, oob="clamp")
    full = m.vecfield(np.broadcast_to(f(ny)[:, None], (h, w)), 0.)
    rough = {}
    for size in (.0005, .008):
        a, b = (m.stage_a(t, size=size)[0][30:-30, w // 2, [0, 2]].sum(-1) for t in (up, full))
        rough[size] = np.abs(a - b).max() / b.max()
        note(f"size {size}: worst grid error, share of the peak", rough[size])
    check("default Size: grid error", rough[.008], .02)
    check("one-pixel readings are worse (why Size exists)", 0 if rough[.0005] > rough[.008] * 1.5 else 1, 0)


def test_mutations_are_caught():
    for mut, f in (("sign", (0, .4, 0, 0)), ("edge", (.3, 0, 0, -.3)), ("aspect", (.3, 0, 0, -.3))):
        xx, xy, yy = m.decode(m.chain(linear(*f), mut=mut, **RAW)[0])
        j = expect(*f)
        err = max(np.abs(xx - j[0, 0]).max(), np.abs(xy - j[0, 1]).max(), np.abs(yy - j[1, 1]).max())
        check(f"mutation '{mut}' breaks the exact-flow check", 0 if err > 1e-2 else 1, 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
