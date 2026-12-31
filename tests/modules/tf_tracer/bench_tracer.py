"""
bench_tracer.py -- f_tf_tracer Phase 2 (tasks.md T015): the three codeboxes under src/f_tf_tracer/ run on the GPU through the codebox
bench and diffed against tracer_mirror.py at non-square sizes, then the cost of each stage at 1080p.

Stage jobs:
    field  in1 = a tensor at the render size, rendered on the script's grid
    dots   in1 = a capture
    over   in1 = a capture, in2 = the picture

Not covered: the script (test_tracer.py), the mesh, the readback and the shipped patcher (T017).
Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh -q --slow tests/modules/tf_tracer/bench_tracer.py
"""
GROUP = "regression"   # tests/bench.sh runs "regression"; see tests/lib/benchdeps.py list --group
ORDER = 62

import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).parent))
import benchclient as bc
import paths as _paths
import tracer_mirror as m
from gpu_sim import F32
from harness import check, note, run, slow

SRC = _paths.REPO / "src" / "f_tf_tracer"
SHAPES = ((360, 640, 128, 72), (640, 360, 72, 128), (720, 720, 128, 128))        # h, w, gw, gh
# The bench keeps a Param's last value between jobs: every job pins every Param its codebox declares.
PINNED = {"field": {"fw": 640, "fh": 360, "gw": 128, "gh": 72}, "dots": {"bypass_gate": 0}, "over": {"bypass_gate": 0},
          "map": {"bypass_gate": 0}}


def code(stage):
    return (SRC / f"codebox_{stage}.gen").read_text()


def gpu(stage, images, dim, **deltas):
    out, r = bc.run_pass(code(stage), images, dim=dim, params={**PINNED[stage], **deltas}, all_outputs=True, timeout_ms=30000)
    if r["status"] != "ok" or out is None:
        raise AssertionError(f"{stage}: bench job failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return out[0]


def noise(h, w, seed, scale=1.0):
    return (np.random.default_rng(seed).random((h, w, 4)) * scale).astype(F32)


def test_field():
    """Noise above 1, as a strong tensor is: a read of the wrong texel shows at once.  1e-6 of the values' size: 16 reads and a sum."""
    for h, w, gw, gh in SHAPES + ((1080, 1920, 128, 72),):
        t = noise(h, w, 3, 4.0)
        g = gpu("field", [t], (gw, gh), fw=w, fh=h, gw=gw, gh=gh)
        check(f"{w} x {h}: output is {gw} x {gh} (0 = yes)", 0.0 if g.shape[:2] == (gh, gw) else 1.0, 0)
        check(f"{w} x {h}: averages", np.abs(g - m.field(t, gw, gh)).max(), 4e-6)


def test_dots():
    """Coverage over and under the range.  Plain arithmetic: 1e-6."""
    for h, w, _, _ in SHAPES:
        cap = noise(h, w, 4, 1.5) - F32(0.25)
        check(f"{w} x {h}: dots", np.abs(gpu("dots", [cap], (w, h)) - m.dots_out(cap)).max(), 1e-6)
        check(f"{w} x {h}: bypass is black", np.abs(gpu("dots", [cap], (w, h), bypass_gate=1) - (0, 0, 0, 1)).max(), 0)


def test_over():
    """The picture is read one texel to a pixel; 2e-4 allows the sampler's 8-bit weights."""
    for h, w, _, _ in SHAPES:
        cap, pic = noise(h, w, 4, 1.5), noise(h, w, 5)
        check(f"{w} x {h}: over", np.abs(gpu("over", [cap, pic], (w, h)) - m.over(cap, pic)).max(), 2e-4)
        check(f"{w} x {h}: bypass passes the picture, alpha too", np.abs(gpu("over", [cap, pic], (w, h), bypass_gate=1) - pic).max(), 2e-4)


def test_map():
    """A copy, negatives and values over 1 included; bypass is the empty value."""
    for h, w, _, _ in SHAPES:
        cap = noise(h, w, 6, 2.0) - F32(1)
        check(f"{w} x {h}: map passes the capture", np.abs(gpu("map", [cap], (w, h)) - m.map_out(cap)).max(), 1e-6)
        check(f"{w} x {h}: bypass is empty", np.abs(gpu("map", [cap], (w, h), bypass_gate=1) - m.map_out(cap, 1)).max(), 1e-6)


@slow
def test_cost_at_1080p():
    size = dict(fw=1920, fh=1080)
    cap, pic = noise(1080, 1920, 4), noise(1080, 1920, 5)
    total = 0.0
    for stage, images, dim, p in (("field", [noise(1080, 1920, 3)], (128, 72), size), ("dots", [cap], (1920, 1080), {}), ("over", [cap, pic], (1920, 1080), {})):
        r = bc.measure(code(stage), images, dim=dim, chain=8, params={**PINNED[stage], **p})
        bound = r.get("gpu_bound")
        ms = r["ms_per_pass"] if bound else r.get("ms_per_pass_upper_bound", float("nan"))
        note(f"{stage}: ms per pass ({'GPU bound' if bound else 'UPPER BOUND, not resolved'})", round(ms, 3))
        total += ms
    note("three passes, sum", round(total, 3))


if __name__ == "__main__":
    sys.exit(run(globals()))
