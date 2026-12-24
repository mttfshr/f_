"""
bench_branch.py -- f_branch Phase 2 (tasks.md T012): the four codeboxes under src/f_branch/ run on the GPU through the codebox bench and
diffed against branch_mirror.py, at a wide and a tall frame, then the cost of each stage at 1080p.

Stage jobs:
    pic    in1 = black (a bang in the module), in2 = the picture, rendered 90 high
    line   in1 = the capture of the branches (here: the mirror's own drawing of the script's mesh)
    flow   in1 = the same capture; two outputs, the flow and the flash
    tips   in1 = the capture of the tips

Not covered: the script (test_branch.py), the mesh drawn by the GPU, the readback and the shipped patcher (T014).
Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh -q --slow tests/modules/branch/bench_branch.py
"""
GROUP = "regression"   # tests/bench.sh runs "regression"; see tests/lib/benchdeps.py list --group
ORDER = 59

import functools
import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).parent))
import benchclient as bc
import branch_mirror as m
import paths as _paths
from gpu_sim import F32
from harness import check, note, run, slow

SRC = _paths.REPO / "src" / "f_branch"
SHAPES = ((180, 320), (320, 180))            # h, w
# The bench keeps a Param's last value between jobs: every job pins every Param its codebox declares.
PINNED = {"pic": {"fw": 640, "fh": 640, "gw": 90}, "line": {"fw": 640, "fh": 640, "bypass_gate": 0}, "tips": {"fw": 640, "fh": 640, "bypass_gate": 0},
          "flow": {"fw": 640, "fh": 640, "reach": 20.0, "gain": 1.0, "bypass_gate": 0}}


def code(stage):
    return (SRC / f"codebox_{stage}.gen").read_text()


def inputs(stage, image):
    image = np.asarray(image, F32)
    return [np.zeros((4, 4, 4), F32), image] if stage == "pic" else [image]


def gpu(stage, image, dim=None, **deltas):
    """Every output of the stage"""
    out, r = bc.run_pass(code(stage), inputs(stage, image), dim=dim, params={**PINNED[stage], **deltas}, all_outputs=True, timeout_ms=30000)
    if r["status"] != "ok" or out is None:
        raise AssertionError(f"{stage}: bench job failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return out


def picture(h, w, seed=3):
    return np.random.default_rng(seed).random((h, w, 4)).astype(F32)


@functools.lru_cache(None)
def meshes(aspect, width, reach=2):
    """The script's own meshes after 4 s with a piece just cut off, run in Node: corners and colors of the branches, then of the tips, and how many pieces"""
    with tempfile.NamedTemporaryFile(suffix=".bin", delete=False) as f:
        pass
    job = dict(do="play", aspect=aspect, fps=60, secs=4, clip=None, set=dict(width=width, reach=reach, fade=2), at={"3.8": [["cut", .5, .7]]}, mesh=f.name)
    try:
        r = subprocess.run(["node", str(Path(__file__).with_name("run_script.js")), json.dumps(job)], capture_output=True, text=True, check=True)
        d, (nb, nt, _) = np.fromfile(f.name, F32), json.loads(r.stdout)["sizes"]
    finally:
        os.unlink(f.name)
    out = []
    for size, c in ((nb * 8, 8), (nb * 252, 3), (nb * 336, 4), (nt * 8, 8), (nt * 252, 3), (nt * 336, 4)):
        out.append(d[:size].reshape(-1, c)); d = d[size:]
    return out[1], out[2], out[4], out[5], nb, nt


def test_pic():
    """White noise: a read of the wrong texel shows at once."""
    for h, w in SHAPES + ((720, 1280), (720, 720)):
        im, gw = picture(h, w), m.columns(h, w)
        g = gpu("pic", im, dim=(gw, 90), fw=w, fh=h, gw=gw)[0]
        check(f"{w} x {h}: output is {gw} x 90 (0 = yes)", 0.0 if g.shape[:2] == (90, gw) else 1.0, 0)
        check(f"{w} x {h}: picture", np.abs(g[..., 0] - m.pic(im)).max(), 2e-6)


def test_line():
    """2e-3: an end point is packed with 1/65536 of its range at 256 times its size, so a position is good to about 1e-3 of a pixel at 320."""
    for h, w in SHAPES:
        for width in (1, 5):
            V, C, _, _, n, _ = meshes(w / h, width)
            cap = m.capture(V, C, w, h)
            want = m.stage("line", cap)
            g = gpu("line", cap, dim=(w, h), fw=w, fh=h)[0]
            note(f"{w} x {h}, width {width}: pieces, share of the frame drawn", (n, round(float((want > 0).mean()), 3)))
            check(f"{w} x {h}, width {width}", np.abs(g[..., 0] - want).max(), 2e-3)
            check("gray, alpha 1", max(np.abs(g[..., 0] - g[..., 2]).max(), np.abs(g[..., 3] - 1).max()), 0)
            check("bypass is black", np.abs(gpu("line", cap, dim=(w, h), fw=w, fh=h, bypass_gate=1)[0] - (0, 0, 0, 1)).max(), 0)


def test_tips():
    """2e-3, as for the line: the same packed places."""
    for h, w in SHAPES:
        _, _, V, C, _, n = meshes(w / h, 1)
        cap = m.capture(V, C, w, h)
        want = m.stage("tips", cap)
        g = gpu("tips", cap, dim=(w, h), fw=w, fh=h)[0]
        note(f"{w} x {h}: tips, share of the frame drawn, brightest", (n, round(float((want > 0).mean()), 3), round(float(want.max()), 2)))
        check(f"{w} x {h}", np.abs(g[..., 0] - want).max(), 2e-3)
        check("gray, alpha 1", max(np.abs(g[..., 0] - g[..., 2]).max(), np.abs(g[..., 3] - 1).max()), 0)
        check("bypass is black", np.abs(gpu("tips", cap, dim=(w, h), fw=w, fh=h, bypass_gate=1)[0] - (0, 0, 0, 1)).max(), 0)


def test_flow():
    """2e-3 on the flash, as for the line.  On the flow the direction counts too: it comes from a piece 1.5 pixels long here, whose ends are good
    to about 1e-3 of a pixel, so 4e-3."""
    for h, w in SHAPES:
        V, C, _, _, n, _ = meshes(w / h, 1, 40)
        cap = m.capture(V, C, w, h)
        for reach, gain in ((40, 1), (15, -.5), (40, 3)):
            flow, flash = gpu("flow", cap, dim=(w, h), fw=w, fh=h, reach=reach, gain=gain)[:2]
            v, f = m.stage("flow", cap, reach, gain), m.stage("flash", cap, reach)
            note(f"{w} x {h}: share of the frame with flow, with flash", [round(float(q), 3) for q in ((np.hypot(v[..., 0], v[..., 1]) > .05).mean(), (f > .05).mean())])
            check(f"{w} x {h}, Reach {reach}, Gain {gain}: flow", np.abs(flow[..., :2] - (v * .5 + .5)).max(), 4e-3 * max(1, abs(gain)))
            check(f"{w} x {h}, Reach {reach}: flash", np.abs(flash[..., 0] - f).max(), 2e-3)
        flow, flash = gpu("flow", cap, dim=(w, h), fw=w, fh=h, bypass_gate=1)[:2]
        check("bypass: zero field, black", max(np.abs(flow - (.5, .5, .5, 1)).max(), np.abs(flash - (0, 0, 0, 1)).max()), 0)


@slow
def test_cost_at_1080p():
    V, C, TV, TC, _, _ = meshes(16 / 9, 5, 20)
    big = lambda v, c: np.kron(m.capture(v, c, 480, 270), np.ones((4, 4, 1), F32))
    branches, tips = big(V, C), big(TV, TC)
    total, size = 0.0, dict(fw=1920, fh=1080)
    for stage, image, dim, p in (("pic", picture(1080, 1920), (160, 90), dict(gw=160)), ("line", branches, (1920, 1080), {}), ("flow", branches, (1920, 1080), {}), ("tips", tips, (1920, 1080), {})):
        r = bc.measure(code(stage), inputs(stage, image), dim=dim, chain=8, params={**PINNED[stage], **size, **p})
        bound = r.get("gpu_bound")
        ms = r["ms_per_pass"] if bound else r.get("ms_per_pass_upper_bound", float("nan"))
        note(f"{stage}: ms per pass ({'GPU bound' if bound else 'UPPER BOUND, not resolved'})", round(ms, 3))
        total += ms
    check("four stages, ms per frame, against 5 ms (the two mesh draws are not in it)", total, 5.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
