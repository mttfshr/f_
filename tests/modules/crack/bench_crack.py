"""
bench_crack.py -- f_crack Phase 2 (tasks.md T011): the three codeboxes under src/f_crack/ run on the GPU through the codebox bench and
diffed against crack_mirror.py, at a wide and a tall frame, then the cost of each stage at 1080p.

Stage jobs:
    pic    in1 = black (a bang in the module), in2 = the picture, rendered at 64 x 64
    line   in1 = the capture (here: the mirror's own drawing of the script's mesh)
    wet    in1 = the 64 x 64 picture, rendered at the frame size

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
PINNED = {"pic": {"own": 0, "lap": 0.0, "fw": 640, "fh": 640}, "line": {"fw": 640, "fh": 640, "bypass_gate": 0},
          "wet": {"level": 0.5, "heal_on": 1, "band_y": -1.0, "soak": 0, "bypass_gate": 0}}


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
def mesh(aspect, width):
    """The script's own mesh after 20 s, run in Node: its corners, their colors, and how many pieces"""
    with tempfile.NamedTemporaryFile(suffix=".bin", delete=False) as f:
        pass
    job = dict(do="play", aspect=aspect, fps=60, secs=20, pic="lights", set=dict(width=width, shrink=.2), mesh=f.name)
    try:
        r = subprocess.run(["node", str(Path(__file__).with_name("run_script.js")), json.dumps(job)], capture_output=True, text=True, check=True)
        d, n = np.fromfile(f.name, F32), json.loads(r.stdout)["segs"]
    finally:
        os.unlink(f.name)
    return d[n * 8:n * 260].reshape(-1, 3), d[n * 260:n * 596].reshape(-1, 4), n


def test_pic():
    """White noise: a read of the wrong texel shows at once.  Lights 2e-5: distances of hundreds of pixels in float32, over a 100-pixel edge."""
    for h, w in SHAPES + ((720, 1280),):
        im = picture(h, w)
        g = gpu("pic", im, dim=(64, 64), own=1, fw=w, fh=h)
        check(f"{w} x {h}: output is 64 x 64 (0 = yes)", 0.0 if g.shape[:2] == (64, 64) else 1.0, 0)
        check(f"{w} x {h}: picture", np.abs(g[..., 0] - m.pic(im)).max(), 2e-6)
        for lap in (0., .13, .7):
            check(f"{w} x {h}: lights at {lap}", np.abs(gpu("pic", im, dim=(64, 64), lap=lap, fw=w, fh=h)[..., 0] - m.pic(im, 0, lap)).max(), 2e-5)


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


def test_wet():
    """3e-5: blend weights from coordinates up to 64 in float32, times the slope of white noise and 2.  The .001 at the last texel is in both."""
    p = np.repeat(np.random.default_rng(5).random((64, 64, 1)), 4, 2).astype(F32)
    for h, w in SHAPES:
        nx, ny, _, _ = grid(h, w)
        for k in (dict(), dict(level=.2), dict(heal=0), dict(band_y=.3), dict(heal=0, band_y=-.05), dict(soak=1)):
            sent = {**k, **({"heal_on": k["heal"]} if "heal" in k else {})}
            sent.pop("heal", None)
            want = m.wetness(p[..., 0], nx.astype(float), ny.astype(float), k.get("level", .5), k.get("heal", 1), k.get("band_y", -1.), k.get("soak", 0))
            check(f"{w} x {h}, {k}", np.abs(gpu("wet", p, dim=(w, h), **sent)[..., 0] - want).max(), 3e-5)
        check("bypass is black", np.abs(gpu("wet", p, dim=(w, h), soak=1, bypass_gate=1)[..., :3]).max(), 0)


@slow
def test_cost_at_1080p():
    V, C, _ = mesh(16 / 9, 3)
    small = np.kron(m.capture(V, C, 480, 270), np.ones((4, 4, 1), F32))
    total = 0.0
    for stage, image, dim, p in (("pic", picture(1080, 1920), (64, 64), dict(own=1, fw=1920, fh=1080)), ("line", small, (1920, 1080), dict(fw=1920, fh=1080)), ("wet", picture(64, 64), (1920, 1080), {})):
        r = bc.measure(code(stage), inputs(stage, image), dim=dim, chain=8, params={**PINNED[stage], **p})
        bound = r.get("gpu_bound")
        ms = r["ms_per_pass"] if bound else r.get("ms_per_pass_upper_bound", float("nan"))
        note(f"{stage}: ms per pass ({'GPU bound' if bound else 'UPPER BOUND, not resolved'})", round(ms, 3))
        total += ms
    check("three stages, ms per frame, against 5 ms (the mesh draw is not in it)", total, 5.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
