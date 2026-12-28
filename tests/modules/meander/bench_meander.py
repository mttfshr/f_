"""
bench_meander.py -- f_meander Phase 2 (tasks.md T010): the three codeboxes under src/f_meander/ run on the GPU through the codebox bench and
diffed against meander_mirror.py, at a wide and a tall frame, then the cost of each stage at 1080p.

Stage jobs:
    pic    in1 = black (a bang in the module), in2 = the picture, rendered on the script's grid
    line   in1 = the capture of the line (here: the mirror's own drawing of the script's mesh)
    mask   in1 = the capture of the fan (here: the mirror's own count of the script's mesh)

Not covered: the script (test_meander.py), the meshes drawn by the GPU, the readback and the shipped patcher (T012).
Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh -q --slow tests/modules/meander/bench_meander.py
"""
GROUP = "regression"   # tests/bench.sh runs "regression"; see tests/lib/benchdeps.py list --group
ORDER = 61

import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).parent))
import benchclient as bc
import meander_mirror as m
import paths as _paths
import test_meander as offline           # for dumps(): the script's own meshes, run in Node
from gpu_sim import F32
from harness import check, note, run, slow

SRC = _paths.REPO / "src" / "f_meander"
SHAPES = ((180, 320), (320, 180))            # h, w
MESHES = ("orbit 1800", "tall 1800")         # the wide and the tall line
# The bench keeps a Param's last value between jobs: every job pins every Param its codebox declares.
PINNED = {"pic": {"fw": 640, "fh": 360, "gw": 64, "gh": 36, "src_pic": 1, "lap": 0.0},
          "line": {"fw": 640, "fh": 360, "bypass_gate": 0}, "mask": {"bypass_gate": 0}}
BLACK = (0, 0, 0, 1)


def code(stage):
    return (SRC / f"codebox_{stage}.gen").read_text()


def inputs(stage, image):
    image = np.asarray(image, F32)
    return [np.zeros((4, 4, 4), F32), image] if stage == "pic" else [image]


def gpu(stage, image, dim, **deltas):
    out, r = bc.run_pass(code(stage), inputs(stage, image), dim=dim, params={**PINNED[stage], **deltas}, all_outputs=True, timeout_ms=30000)
    if r["status"] != "ok" or out is None:
        raise AssertionError(f"{stage}: bench job failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return out[0]


def picture(h, w, seed=3):
    return np.random.default_rng(seed).random((h, w, 4)).astype(F32)


def layers(F, w, h):
    """The mask capture as the fan leaves it: the count in red"""
    out = np.zeros((h, w, 4), F32)
    out[..., 0], out[..., 3] = m.count(F, w, h), 1
    return out


def shaped(name, h, w):
    _, _, V, C, F = m.load(offline.dumps()[name])
    return V, C, F


def test_pic():
    """White noise: a read of the wrong texel shows at once.  2e-6 for the reads; 1e-5 for the two lights (square root, cosine)."""
    for h, w in SHAPES + ((720, 1280), (720, 720)):
        im, (gw, gh) = picture(h, w), m.grid_size(w, h)
        g = gpu("pic", im, (gw, gh), fw=w, fh=h, gw=gw, gh=gh)
        check(f"{w} x {h}: output is {gw} x {gh} (0 = yes)", 0.0 if g.shape[:2] == (gh, gw) else 1.0, 0)
        check(f"{w} x {h}: picture", np.abs(g[..., 0] - m.pic(im, w, h)).max(), 2e-6)
        check("gray, alpha 1", max(np.abs(g[..., 0] - g[..., 2]).max(), np.abs(g[..., 3] - 1).max()), 0)
        for lap in (0.0, 0.3):
            g = gpu("pic", im, (gw, gh), fw=w, fh=h, gw=gw, gh=gh, src_pic=0, lap=lap)
            check(f"{w} x {h}: lights at lap {lap}", np.abs(g[..., 0] - m.pic(im, w, h, 0, lap)).max(), 1e-5)


def test_line():
    """2e-3: an end point is packed with 1/65536 of its range at 256 times its size, so a position is good to about 1e-3 of a pixel at 320."""
    for (h, w), name in zip(SHAPES + ((720, 1280),), MESHES + ("orbit 1800",)):
        V, C, _ = shaped(name, h, w)
        cap = m.capture(V, C, w, h)
        want = m.line(cap)
        g = gpu("line", cap, (w, h), fw=w, fh=h)
        note(f"{w} x {h}: share of the frame drawn", round(float((want > 0).mean()), 3))
        check(f"{w} x {h}: line", np.abs(g[..., 0] - want).max(), 2e-3)
        check("gray, alpha 1", max(np.abs(g[..., 0] - g[..., 2]).max(), np.abs(g[..., 3] - 1).max()), 0)
        check("bypass is black", np.abs(gpu("line", cap, (w, h), fw=w, fh=h, bypass_gate=1) - BLACK).max(), 0)


def test_mask():
    for (h, w), name in zip(SHAPES + ((720, 1280),), MESHES + ("orbit 1800",)):
        _, _, F = shaped(name, h, w)
        cap = layers(F, w, h)
        want = m.mask(F, w, h)
        g = gpu("mask", cap, (w, h))
        note(f"{w} x {h}: share inside, most layers", (round(float(want.mean()), 3), int(cap[..., 0].max())))
        check(f"{w} x {h}: mask", np.abs(g[..., 0] - want).max(), 0)
        check("gray, alpha 1", max(np.abs(g[..., 0] - g[..., 2]).max(), np.abs(g[..., 3] - 1).max()), 0)
        check("bypass is black", np.abs(gpu("mask", cap, (w, h), bypass_gate=1) - BLACK).max(), 0)


@slow
def test_cost_at_1080p():
    V, C, F = shaped("orbit 1800", 0, 0)
    up = np.ones((4, 4, 1), F32)
    line_cap, mask_cap = np.kron(m.capture(V, C, 480, 270), up), np.kron(layers(F, 480, 270), up)
    total, size = 0.0, dict(fw=1920, fh=1080)
    for stage, image, dim, p in (("pic", picture(1080, 1920), (64, 36), size), ("line", line_cap, (1920, 1080), size), ("mask", mask_cap, (1920, 1080), {})):
        r = bc.measure(code(stage), inputs(stage, image), dim=dim, chain=8, params={**PINNED[stage], **p})
        bound = r.get("gpu_bound")
        ms = r["ms_per_pass"] if bound else r.get("ms_per_pass_upper_bound", float("nan"))
        note(f"{stage}: ms per pass ({'GPU bound' if bound else 'UPPER BOUND, not resolved'})", round(ms, 3))
        total += ms
    check("three stages, ms per frame, against 5 ms (the two mesh draws are not in it)", total, 5.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
