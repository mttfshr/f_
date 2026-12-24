"""
bench_slip.py -- f_slip Phase 2 (tasks.md T008): the three codeboxes under src/f_slip/ run on the GPU through the codebox bench and
diffed against slip_mirror.py, at a wide and a tall frame, then the cost of each stage at 1080p.

Stage jobs:
    edge   in1 = the picture, rendered at 1 x 540
    move   in1 = the picture, in2 = the strip of shifts, 1 x 540
    map    in1 = the strip, rendered at the frame size

Not covered: the script (test_slip.py), the readback, the feedback pair and the shipped patcher (T010).
Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh -q --slow tests/modules/slip/bench_slip.py
"""
GROUP = "regression"   # tests/bench.sh runs "regression"; see tests/lib/benchdeps.py list --group
ORDER = 57

import sys

import numpy as np

import benchclient as bc
import paths as _paths
import slip_mirror as m
from gpu_sim import F32
from harness import check, note, run, slow

SRC = _paths.REPO / "src" / "f_slip"
ROWS = m.ROWS
SHAPES = ((180, 320), (320, 180))            # h, w
# The bench keeps a Param's last value between jobs: every job pins every Param its codebox declares.
PINNED = {"edge": {"fw": 640, "fh": 640}, "move": {"fw": 640, "fh": 640, "roll_amt": 0.0, "bypass_gate": 0}, "map": {"bypass_gate": 0}}


def code(stage):
    return (SRC / f"codebox_{stage}.gen").read_text()


def gpu(stage, *images, dim=None, **deltas):
    out, r = bc.run_pass(code(stage), [np.asarray(i, F32) for i in images], dim=dim, params={**PINNED[stage], **deltas}, timeout_ms=30000)
    if r["status"] != "ok" or out is None:
        raise AssertionError(f"{stage}: bench job failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return out


def picture(h, w, seed=3):
    return np.random.default_rng(seed).random((h, w, 4)).astype(F32)


def tex(strip):
    """The strip as the texture the codeboxes read: 540 x 1, the shift in red."""
    a = np.zeros((ROWS, 1, 4), F32)
    a[:, 0, 0] = strip
    return a


WAVY = (np.linspace(-1.7, 2.4, ROWS) + .02 * np.sin(np.arange(ROWS))).astype(F32)      # passes whole widths both ways


def test_edge():
    """White noise: a read that lands on the wrong texel shows at once.  1e-6 is float32 arithmetic."""
    for h, w in SHAPES + ((720, 1280),):
        im = picture(h, w)
        g, t = gpu("edge", im, dim=(1, ROWS), fw=w, fh=h), m.edge(im)
        check(f"{w} x {h}: output is 540 x 1 (0 = yes)", 0.0 if g.shape[:2] == (ROWS, 1) else 1.0, 0)
        check(f"{w} x {h}: right eighth", np.abs(g[..., 0] - t[..., 0]).max(), 1e-6)
        check(f"{w} x {h}: whole row", np.abs(g[..., 1] - t[..., 1]).max(), 1e-6)


def test_locked_picture_is_untouched():
    for h, w in SHAPES:
        im = picture(h, w)
        check(f"{w} x {h}: no shift, no roll, all channels", np.abs(gpu("move", im, tex(np.zeros(ROWS)), fw=w, fh=h) - im).max(), 0)
        check(f"{w} x {h}: bypass over a shift", np.abs(gpu("move", im, tex(WAVY), fw=w, fh=h, roll_amt=.3, bypass_gate=1) - im).max(), 0)


def test_move():
    """5e-4: a shift of 2.4 widths is up to 770 pixels, where a float32 step is 6e-5 of a pixel, and it is blended on white noise."""
    for h, w in SHAPES:
        im = picture(h, w)
        for roll in (0.0, .313, -.47):
            check(f"{w} x {h}, roll {roll}", np.abs(gpu("move", im, tex(WAVY), fw=w, fh=h, roll_amt=roll) - m.move(im, WAVY, roll)).max(), 5e-4)
        check(f"{w} x {h}, exactly one width to the left", np.abs(gpu("move", im, tex(np.full(ROWS, -1.)), fw=w, fh=h) - im).max(), 0)


def test_map():
    """At the wrap itself, 0 and 1 mean the same shift, so the difference is taken around the circle.  4e-6: near row 540 a float32
    row number is good to 6e-5, times the strip's steepest slope, .028 a row, on each of the two sides."""
    for h, w in SHAPES:
        d = gpu("map", tex(WAVY), dim=(w, h)) - m.shiftmap(WAVY, h, w)
        check(f"{w} x {h}", np.abs(d - np.round(d)).max(), 4e-6)
    check("no shift is 0.5", np.abs(gpu("map", tex(np.zeros(ROWS)), dim=(w, h))[..., :3] - .5).max(), 0)
    check("bypass is 0.5", np.abs(gpu("map", tex(WAVY), dim=(w, h), bypass_gate=1)[..., :3] - .5).max(), 0)


@slow
def test_cost_at_1080p():
    im, total = picture(1080, 1920), 0.0
    for stage, images, dim in (("edge", [im], (1, ROWS)), ("move", [im, tex(WAVY)], (1920, 1080)), ("map", [tex(WAVY)], (1920, 1080))):
        p = {**PINNED[stage], **({"fw": 1920, "fh": 1080} if stage != "map" else {}), **({"roll_amt": .313} if stage == "move" else {})}
        r = bc.measure(code(stage), [np.asarray(i, F32) for i in images], dim=dim, chain=8, params=p)
        bound = r.get("gpu_bound")
        ms = r["ms_per_pass"] if bound else r.get("ms_per_pass_upper_bound", float("nan"))
        note(f"{stage}: ms per pass ({'GPU bound' if bound else 'UPPER BOUND, not resolved'})", round(ms, 3))
        total += ms
    check("three stages, ms per frame, against the 2 ms target", total, 2.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
