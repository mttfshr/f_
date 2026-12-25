"""bench_stipple.py -- tier 2 for f_stipple's tensor inlet: on the GPU, the new codebox against the one shipped before it, against the mirror, and its cost
at 1080p (spec_tensor.md NF-001, 2 ms).  Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh -q tests/modules/stipple/bench_stipple.py"""
GROUP = "regression"
ORDER = 100

import paths as _paths
import sys

import numpy as np

import benchclient as bc
from harness import check, note, run
import stipple_mirror as m
import test_stipple_follow as t

F = np.float32
NEW, OLD = t.GEN.read_text(), t.OLD.read_text()
H, W = t.H, t.W
SRC = t.picture()
BLACK = np.zeros((H, W, 4), F)
# Every Param, in every job.
PINNED = dict(freq=2., angle=0., anisotropy=.5, threshold=.5, softness=.1, along_phase=0., across_phase=0., zoom=1., colorize=0., coarseness=20.,
              src_mode=1., bypass_gate=0.)
# The grain itself, readable: only the line hash (Aniso. 1), not cut to dots.
BARE = dict(anisotropy=1., softness=1., threshold=.5, src_mode=0.)


def old(**kw):
    outs, r = bc.run_pass(OLD, [SRC], params={**PINNED, **kw}, all_outputs=True)
    check("shipped codebox: status ok", 0 if r["status"] == "ok" else 1, 0)
    return outs


def new(ten=None, follow=1., **kw):
    outs, r = bc.run_pass(NEW, [SRC, BLACK if ten is None else ten], params={**PINNED, "follow": follow, "width": W, "height": H, **kw}, all_outputs=True)
    check("new codebox: status ok", 0 if r["status"] == "ok" else 1, 0)
    return outs


def apart(a, b, by=.05):
    return float((np.abs(a - b).max(-1) > by).mean() * 100)


def test_nothing_changes_without_a_tensor():
    for i, kw in enumerate(t.SETTINGS):
        for mode in (0., 1.):
            was = old(src_mode=mode, **kw)
            for name, ten, fol in (("no tensor", None, 1.), ("a tensor, Follow 0", t.noise(), 0.)):
                for k, (a, b) in enumerate(zip(was, new(ten, fol, src_mode=mode, **kw))):
                    check(f"settings {i}, src_mode {mode}, {name}: outlet {k} against the shipped one, largest difference", float(np.abs(a - b).max()), 0)


def test_followed_grain_matches_the_mirror():
    """Tolerance: percent of pixels more than 0.05 off. fract() jumps from 1 to 0, and a pick can fall the other way on a tie, so single pixels may differ."""
    for name, ten in (("straight", t.tensor(20)), ("turning", t.tensor(t.turning(), .8)), ("noise", t.noise()), ("zero", t.tensor(0, 0, 0))):
        for kw in (dict(), dict(angle=33., along_phase=.1, across_phase=-.05, freq=1., coarseness=90.)):
            ref = m.stipple(SRC, tensor=ten, **{**PINNED, **BARE, **kw})[1]
            check(f"{name} {[*kw]}: percent of pixels off", apart(new(ten, **BARE, **kw)[1], ref), 1)


def test_direction_on_the_gpu():
    errs = [t.off(t.lines_at(new(t.tensor(d), **BARE)[1][..., 0].astype(float)), d) for d in range(0, 180, 20)]
    check("worst degrees off", max(errs), 6.5)
    check("mean degrees off (FR-003: 10)", float(np.mean(errs)), 4)


def test_density_on_the_gpu():
    for an in (.5, 1.):
        for coh in (0., 1.):
            for th in (.2, .8):
                kw = dict(anisotropy=an, threshold=th, src_mode=0.)
                ten = t.tensor(t.turning(), coh)
                d = float(new(ten, **kw)[1][..., 0].mean() - new(ten, 0., **kw)[1][..., 0].mean())
                check(f"Aniso. {an}, directionality {coh}, Thresh. {th}: points of white (FR-005: 2)", abs(d) * 100, 2)


def test_color_and_displaced_outlets():
    """Both codeboxes read parts of stored vectors (src_col.r, disp_uv.x), which the jit-gen-codebox skill says can come out black."""
    for name, outs in (("shipped", old(colorize=1., threshold=.5)), ("new", new(colorize=1., threshold=.5))):
        check(f"{name}: Colorize 1 is the picture times the dots", float(np.abs(outs[0][..., :3] - SRC[..., :3] * outs[1][..., :3]).max()), 2e-3)
        note(f"{name}: brightest Colorize pixel", float(outs[0][..., :3].max()))
    still = dict(threshold=0.)
    for name, outs in (("shipped", old(**still)), ("new", new(**still))):
        inner = (slice(4, -4),) * 2
        check(f"{name}: outlet 2 with Thresh. 0 is the picture", float(np.abs(outs[2][inner] - SRC[inner]).max()), 2e-3)


def test_cost_1080p():
    h, w = 1080, 1920
    pic, ten = t.picture(h, w), t.tensor(t.turning(h, w), .8, h=h, w=w)
    for name, code, ins, extra in (("shipped", OLD, [pic], {}), ("new, no tensor", NEW, [pic, np.zeros_like(pic)], dict(follow=1., width=w, height=h)),
                                   ("new, following", NEW, [pic, ten], dict(follow=1., width=w, height=h))):
        r = bc.measure(code, ins, chain=8, params={**PINNED, **extra})
        check(f"{name}: status ok", 0 if r["status"] == "ok" else 1, 0)
        v = r["ms_per_pass"] if r["gpu_bound"] else r["ms_per_pass_upper_bound"]
        note(f"{name}, 1080p ms{'' if r['gpu_bound'] else ' (upper bound)'} (NF-001: 2)", v)


if __name__ == "__main__":
    bc.require_bench()
    sys.exit(run(globals()))
