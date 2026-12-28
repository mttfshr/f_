"""
bench_stylus.py -- f_stylus Phase 2 (tasks.md T012): the two picture codeboxes, ring and show, run on the GPU through the
codebox bench and diffed against stylus_mirror.py at a wide and a tall frame, then their cost at 1080p.

Not covered: the gen~ player (codebox_play.gen: T013's recording), the script (test_stylus.py), the readback and the
shipped patcher (T015). Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh -q --slow tests/modules/stylus/bench_stylus.py
"""
GROUP = "regression"   # tests/bench.sh runs "regression"; see tests/lib/benchdeps.py list --group
ORDER = 57

import sys

import numpy as np

import benchclient as bc
import paths as _paths
import stylus_mirror as m
from gpu_sim import F32
from harness import check, note, run, slow

SRC = _paths.REPO / "src" / "f_stylus"
SHAPES = ((180, 320), (320, 180))            # h, w
# The bench keeps a Param's last value between jobs: every job pins every Param its codebox declares.
BASE = {"center_x": 0.5, "center_y": 0.5, "radius": 0.2, "stereo_width": 0.5}
PINNED = {"ring": {**BASE, "fw": 640, "fh": 640}, "show": {**BASE, "fw": 640, "fh": 640, "bypass_gate": 0}}
CASES = (dict(), dict(center_x=0.9, center_y=0.2, radius=0.45, stereo_width=1.0), dict(stereo_width=0.0))
MIRROR = dict(center_x="cx", center_y="cy", stereo_width="width")


def code(stage):
    return (SRC / f"codebox_{stage}.gen").read_text()


def gpu(stage, image, dim, **deltas):
    out, r = bc.run_pass(code(stage), [np.asarray(image, F32)], dim=dim, params={**PINNED[stage], **deltas}, timeout_ms=30000)
    if r["status"] != "ok" or out is None:
        raise AssertionError(f"{stage}: bench job failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return out


def noise(h, w, seed=3):
    return np.random.default_rng(seed).random((h, w, 4)).astype(F32)


def mirrored(case):
    return {MIRROR.get(k, k): v for k, v in case.items()}


def test_ring():
    """5e-4: four pixels blended by hand on white noise; a float32 pixel position near 1280 is good to 6e-5 of a pixel."""
    for h, w in SHAPES + ((720, 1280),):
        im = noise(h, w)
        for case in CASES:
            g, t = gpu("ring", im, (m.PTS, 2), fw=w, fh=h, **case), m.ring(im, **mirrored(case))
            check(f"{w} x {h} {mirrored(case) or 'defaults'}: output is 1024 x 2 (0 = yes)", 0.0 if g.shape[:2] == (2, m.PTS) else 1.0, 0)
            check(f"{w} x {h} {mirrored(case) or 'defaults'}: brightness", np.abs(g[..., 0] - t[..., 0]).max(), 5e-4)
            check(f"{w} x {h} {mirrored(case) or 'defaults'}: which row", np.abs(g[..., 2] - t[..., 2]).max(), 1e-6)


def test_show():
    """A pixel right on a line's edge may round either way: under 2 in 1000 of them.  The rest: 2e-4, one read."""
    for h, w in SHAPES:
        im = noise(h, w)
        for case in CASES:
            d = np.abs(gpu("show", im, (w, h), fw=w, fh=h, **case) - m.show(im, **mirrored(case))).max(axis=2)
            check(f"{w} x {h} {mirrored(case) or 'defaults'}: share of pixels off", np.mean(d > 2e-4), 0.002)
        check(f"{w} x {h}: bypass", np.abs(gpu("show", im, (w, h), fw=w, fh=h, bypass_gate=1) - im).max(), 1e-6)


@slow
def test_cost_at_1080p():
    im, total = noise(1080, 1920), 0.0
    for stage, dim, extra in (("ring", (m.PTS, 2), {"fw": 1920, "fh": 1080}), ("show", (1920, 1080), {"fw": 1920, "fh": 1080})):
        r = bc.measure(code(stage), [im], dim=dim, chain=8, params={**PINNED[stage], **extra})
        bound = r.get("gpu_bound")
        ms = r["ms_per_pass"] if bound else r.get("ms_per_pass_upper_bound", float("nan"))
        note(f"{stage}: ms per pass ({'GPU bound' if bound else 'UPPER BOUND, not resolved'})", round(ms, 3))
        total += ms
    check("two stages, ms per frame, against the 2 ms target", total, 2.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
