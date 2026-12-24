"""
bench_crack.py -- f_crack Phase 2 (tasks.md T011): the four codeboxes under src/f_crack/ run on the GPU through the codebox bench and
diffed against crack_mirror.py, at a wide and a tall frame, then the cost of each stage at 1080p.

Stage jobs:
    pic    in1 = black (a bang in the module), in2 = the picture, rendered at 64 x 64
    line   in1 = the capture (here: the mirror's own drawing of the script's mesh)
    flow   in1 = the capture that line reads; two outputs
    field  in1 = a capture (random pulls, some of it empty)

Not covered: the script (test_crack.py), the mesh drawn by the GPU, the readback and the shipped patcher (T013).
Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh -q --slow tests/modules/crack/bench_crack.py
"""
GROUP = "regression"   # tests/bench.sh runs "regression"; see tests/lib/benchdeps.py list --group
ORDER = 58

import functools
import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np

import benchclient as bc
import crack_mirror as m
import paths as _paths
from gpu_sim import F32, grid
from harness import check, note, run, slow

SRC = _paths.REPO / "src" / "f_crack"
SHAPES = ((180, 320), (320, 180))            # h, w
# The bench keeps a Param's last value between jobs: every job pins every Param its codebox declares.
PINNED = {"pic": {"fw": 640, "fh": 640}, "line": {"fw": 640, "fh": 640, "bypass_gate": 0},
          "flow": {"fw": 640, "fh": 640, "reach": 20.0, "gain": 1.0, "bypass_gate": 0}, "field": {"gain": 1.0, "bypass_gate": 0}}


def code(stage):
    return (SRC / f"codebox_{stage}.gen").read_text()


def inputs(stage, image):
    image = np.asarray(image, F32)
    return [np.zeros((4, 4, 4), F32), image] if stage == "pic" else [image]


def gpu(stage, image, dim=None, **deltas):
    out, r = bc.run_pass(code(stage), inputs(stage, image), dim=dim, params={**PINNED[stage], **deltas}, timeout_ms=30000)
    if r["status"] != "ok" or out is None:
        raise AssertionError(f"{stage}: bench job failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return out


def picture(h, w, seed=3):
    return np.random.default_rng(seed).random((h, w, 4)).astype(F32)


@functools.lru_cache(None)
def mesh(aspect, width, reach=2):
    """The script's own mesh after 4 s with a long Fade, so that some of it is still bright, run in Node: its corners, their colors, and how many pieces"""
    with tempfile.NamedTemporaryFile(suffix=".bin", delete=False) as f:
        pass
    job = dict(do="play", aspect=aspect, fps=60, secs=4, pic="lights", set=dict(width=width, shrink=.2, reach=reach, fade=2), mesh=f.name)
    try:
        r = subprocess.run(["node", str(Path(__file__).with_name("run_script.js")), json.dumps(job)], capture_output=True, text=True, check=True)
        d, n = np.fromfile(f.name, F32), json.loads(r.stdout)["segs"]
    finally:
        os.unlink(f.name)
    return d[n * 8:n * 260].reshape(-1, 3), d[n * 260:n * 596].reshape(-1, 4), n


def test_pic():
    """White noise: a read of the wrong texel shows at once."""
    for h, w in SHAPES + ((720, 1280),):
        im = picture(h, w)
        g = gpu("pic", im, dim=(64, 64), fw=w, fh=h)
        check(f"{w} x {h}: output is 64 x 64 (0 = yes)", 0.0 if g.shape[:2] == (64, 64) else 1.0, 0)
        check(f"{w} x {h}: picture", np.abs(g[..., 0] - m.pic(im)).max(), 2e-6)
    check("nothing patched (1 x 1 black): black", np.abs(gpu("pic", np.zeros((1, 1, 4)), dim=(64, 64))[..., :3]).max(), 0)


def test_line():
    """2e-3: an end point is packed with 1/65536 of its range at 256 times its size, so a position is good to about 1e-3 of a pixel at 320."""
    for h, w in SHAPES:
        for width in (.3, 3):
            V, C, n = mesh(w / h, width)
            cap = m.capture(V, C, w, h)
            want = m.line(cap)
            g = gpu("line", cap, fw=w, fh=h)
            note(f"{w} x {h}, width {width}: pieces, share of the frame drawn", (n, round(float((want > 0).mean()), 3)))
            check(f"{w} x {h}, width {width}", np.abs(g[..., 0] - want).max(), 2e-3)
            check("gray, alpha 1", max(np.abs(g[..., 0] - g[..., 2]).max(), np.abs(g[..., 3] - 1).max()), 0)
            check("bypass is black", np.abs(gpu("line", cap, fw=w, fh=h, bypass_gate=1)[..., :3]).max(), 0)


def test_flow():
    """2e-3, as for the line: the same packed end points.  Cost aside, a wide reach only changes how much of the frame is lit."""
    for h, w in SHAPES:
        V, C, n = mesh(w / h, .3, 40)
        cap = m.capture(V, C, w, h)
        for reach, gain in ((40, 1), (15, -.5), (40, 3)):
            p = {**PINNED["flow"], "fw": w, "fh": h, "reach": reach, "gain": gain}
            out, r = bc.run_pass(code("flow"), [cap], dim=(w, h), params=p, all_outputs=True, timeout_ms=30000)
            assert r["status"] == "ok", r["errors"]
            v, f = m.flow(cap, reach, gain)
            note(f"{w} x {h}: share of the frame with flow, with flash", [round(float(q), 3) for q in ((np.hypot(v[..., 0], v[..., 1]) > .05).mean(), (f > .05).mean())])
            check(f"{w} x {h}, Reach {reach}, Gain {gain}: flow", np.abs(out[0][..., :2] - (v * .5 + .5)).max(), 2e-3 * max(1, abs(gain)))
            check(f"{w} x {h}, Reach {reach}: flash", np.abs(out[1][..., 0] - f).max(), 2e-3)
        out, _ = bc.run_pass(code("flow"), [cap], dim=(w, h), params={**PINNED["flow"], "fw": w, "fh": h, "bypass_gate": 1}, all_outputs=True, timeout_ms=30000)
        check("bypass: zero field, black", max(np.abs(out[0] - (.5, .5, .5, 1)).max(), np.abs(out[1] - (0, 0, 0, 1)).max()), 0)


def test_field():
    """2e-6: a few float32 operations on a value near .5, times 24 / 2 at Gain 1.  Pulls from none to past full strength; a tenth of it has no film."""
    rng = np.random.default_rng(5)
    for h, w in SHAPES:
        cap = np.concatenate([.5 + rng.uniform(-.06, .06, (h, w, 2)), np.full((h, w, 1), .5), rng.random((h, w, 1)) > .1], 2).astype(F32)
        for gain in (1, .3, -2.5):
            g = gpu("field", cap, dim=(w, h), gain=gain)
            check(f"{w} x {h}, Gain {gain}", np.abs(g[..., :2] - (m.field(cap, gain) * .5 + .5)).max(), 2e-6 * max(1, abs(gain)))
            check("B .5, A 1", max(np.abs(g[..., 2] - .5).max(), np.abs(g[..., 3] - 1).max()), 0)
        check("bypass is the zero field", np.abs(gpu("field", cap, dim=(w, h), bypass_gate=1) - (.5, .5, .5, 1)).max(), 0)


@slow
def test_cost_at_1080p():
    V, C, _ = mesh(16 / 9, 3)
    small = np.kron(m.capture(V, C, 480, 270), np.ones((4, 4, 1), F32))
    total = 0.0
    for stage, image, dim, p in (("pic", picture(1080, 1920), (64, 64), dict(fw=1920, fh=1080)), ("line", small, (1920, 1080), dict(fw=1920, fh=1080)), ("flow", small, (1920, 1080), dict(fw=1920, fh=1080)), ("field", picture(1080, 1920), (1920, 1080), {})):
        r = bc.measure(code(stage), inputs(stage, image), dim=dim, chain=8, params={**PINNED[stage], **p})
        bound = r.get("gpu_bound")
        ms = r["ms_per_pass"] if bound else r.get("ms_per_pass_upper_bound", float("nan"))
        note(f"{stage}: ms per pass ({'GPU bound' if bound else 'UPPER BOUND, not resolved'})", round(ms, 3))
        total += ms
    check("four stages, ms per frame, against 5 ms (the mesh draw is not in it)", total, 5.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
