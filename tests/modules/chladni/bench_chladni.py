"""
bench_chladni.py -- f_chladni on the GPU vs its NumPy mirror (tier 2), on a square, a wide and a tall frame. Added with the
width / height conversion of its vecfield (2026-12-24); the direction and length on screen are measured in test_chladni.py.
Needs Max with tests/bench/bench.maxpat open.  Run:  tests/bench.sh tests/modules/chladni/bench_chladni.py
Every Param is pinned in every job (the bench keeps the last value between jobs).
"""
GROUP = "regression"
ORDER = 70

import numpy as np

import paths as _paths
import build_patcher as bp
import benchclient as bc
from gpu_sim import F32
from harness import check, run
from chladni_mirror import chladni

CODE = bp.load_definition(str(_paths.REPO / "src" / "f_chladni" / "definition.py"))["codebox"]
PINNED = {"note": 90.0, "amp": 1.0, "dishradius": 1.0, "reflectamt": 0.4, "linesharpness": 10.0, "ph0": 0.6, "spread": 0.3,
          "mode": 0.0, "view_mode": 0.0, "gain": 0.3, "bypass_gate": 0.0}
FRAMES = ((96, 96), (90, 160), (160, 90))     # h, w


def smooth(h, w, seed):
    """Four channels of slow waves in 0.1 to 0.9, the same picture on every frame shape."""
    rng = np.random.default_rng(seed)
    x, y = np.meshgrid((np.arange(w) + 0.5) / w, (np.arange(h) + 0.5) / h)
    t = np.zeros((h, w, 4), F32)
    for c in range(4):
        for _ in range(3):
            i, j, p = rng.integers(1, 4), rng.integers(1, 4), rng.random() * 6.28
            t[..., c] += 0.13 * np.sin(2 * np.pi * (i * x + j * y) + p)
    return t + F32(0.5)


def gpu(h, w, inputs, **params):
    p = dict(PINNED, width=float(w), height=float(h))
    p.update(params)
    outs, r = bc.run_pass(CODE, inputs, dim=(w, h), params=p, all_outputs=True)
    if r["status"] != "ok" or outs is None:
        raise AssertionError(f"chladni bench job failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return outs


def worst(a, b):
    return float(np.abs(np.asarray(a, np.float64) - b).max())


def test_the_vecfield_matches_the_mirror_on_every_frame_shape():
    for h, w in FRAMES:
        empty = np.zeros((h, w, 4), F32)
        ny, nx = np.mgrid[0:h, 0:w]
        r = np.hypot(nx + 0.5 - w / 2, ny + 0.5 - h / 2) * 2 / min(h, w)      # 1 at the plate's rim: round on every frame
        for mode in (0.0, 1.0):
            got = gpu(h, w, [empty], mode=mode)
            want = chladni(h, w, 90.0, 1.0, 1.0, 0.4, 10.0, 0.6, 0.3, mode, 0.0, 0.3)
            check(f"{w}x{h} mode {mode:g}: magnitude", worst(got[2], want[2]), 1e-3)
            # a unit direction from a difference over 0.008: leave out the rim, where the figure fades to nothing
            d = np.abs(got[1].astype(np.float64) - want[1]).max(-1)[(r > 0.1) & (r < 0.9)]
            check(f"{w}x{h} mode {mode:g}: vecfield, 99.5 percent of pixels", float(np.percentile(d, 99.5)), 5e-3)
            check(f"{w}x{h} mode {mode:g}: blue is 0.5", worst(got[1][..., 2], 0.5), 0.0)
        check(f"{w}x{h}: bypass is neutral", worst(gpu(h, w, [empty], bypass_gate=1.0)[1], np.array([0.5, 0.5, 0.5, 1.0])), 0.0)


if __name__ == "__main__":
    import sys
    sys.exit(run(globals()))
