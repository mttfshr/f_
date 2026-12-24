"""
bench_vf_vorticity.py -- f_vf_vorticity on the GPU vs its NumPy mirror (tier 2), on a square, a wide and a tall frame. Added with the
width / height conversion of its vecfield (2026-12-24); the direction and length on screen are measured in test_vf_vorticity.py.
Needs Max with tests/bench/bench.maxpat open.  Run:  tests/bench.sh tests/modules/vf_vorticity/bench_vf_vorticity.py
Every Param is pinned in every job (the bench keeps the last value between jobs).
"""
GROUP = "regression"
ORDER = 67

import numpy as np

import paths as _paths
import build_patcher as bp
import benchclient as bc
from gpu_sim import F32
from harness import check, run
from vf_vorticity_mirror import vf_vorticity

CODE = bp.load_definition(str(_paths.REPO / "src" / "f_vf_vorticity" / "definition.py"))["codebox"]
PINNED = {"confinement": 0.5, "step_mode": 0.0, "step_n": 100.0, "bypass": 0.0}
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
        raise AssertionError(f"vf_vorticity bench job failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return outs


def worst(a, b):
    return float(np.abs(np.asarray(a, np.float64) - b).max())


def test_the_push_matches_the_mirror_on_every_frame_shape():
    # two stacked differences over 1 / N: the reads' 1e-7 rounding is multiplied by about N, and by N again for the curl's
    # slope, whose direction is then normalized; slow waves keep it far from zero except at isolated points (99.5 percent)
    for h, w in FRAMES:
        f = smooth(h, w, 3)
        # a Manual step of whole texels both ways: between texels sample() reads nearest here and there, which the bilinear
        # mirror does not (0.44 off at N = 100 on 96 pixels, the same before the conversion; probed 2026-12-24)
        n = float(np.gcd(w, h)) if w != h else 32.0
        for mode in (0.0, 3.0):
            d = np.abs(gpu(h, w, [f], step_mode=mode, step_n=n)[0].astype(np.float64) - vf_vorticity(f, 0.5, mode, n)).max(-1)
            check(f"{w}x{h} Step {mode:g}: 99.5 percent of pixels", float(np.percentile(d, 99.5)), 5e-3)
        check(f"{w}x{h}: bypass passes the field", worst(gpu(h, w, [f], bypass=1.0)[0], f), 0.0)


if __name__ == "__main__":
    import sys
    sys.exit(run(globals()))
