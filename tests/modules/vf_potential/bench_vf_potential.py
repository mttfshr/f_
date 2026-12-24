"""
bench_vf_potential.py -- f_vf_potential on the GPU vs its NumPy mirror (tier 2), on a square, a wide and a tall frame. Added with the
width / height conversion of its vecfield (2026-12-24); the direction and length on screen are measured in test_vf_potential.py.
Needs Max with tests/bench/bench.maxpat open.  Run:  tests/bench.sh tests/modules/vf_potential/bench_vf_potential.py
Every Param is pinned in every job (the bench keeps the last value between jobs).
"""
GROUP = "regression"
ORDER = 69

from unittest import mock

import numpy as np

import paths as _paths
import benchclient as bc
import gpu_sim as g
from gpu_sim import F32
from harness import check, run
from vf_potential_mirror import potential_stage

CODE = (_paths.REPO / "src" / "f_vf_potential" / "codebox_potential.gen").read_text()
PINNED = {"dt": 0.03, "decay": 0.9, "strength": 1.0, "src_vecfield": 1.0, "src_color": 0.0, "bypass_gate": 0.0}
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


def nearest_read(t, u, v):
    h, w = t.shape[:2]
    return t[np.floor(np.asarray(v) * h).astype(int) % h, np.floor(np.asarray(u) * w).astype(int) % w]


def gpu(h, w, inputs, **params):
    p = dict(PINNED, width=float(w), height=float(h))
    p.update(params)
    outs, r = bc.run_pass(CODE, inputs, dim=(w, h), params=p, all_outputs=True)
    if r["status"] != "ok" or outs is None:
        raise AssertionError(f"vf_potential bench job failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return outs


def worst(a, b):
    return float(np.abs(np.asarray(a, np.float64) - b).max())


def test_one_step_matches_the_mirror_on_every_frame_shape():
    for h, w in FRAMES:
        f, col, prev = smooth(h, w, 7), smooth(h, w, 8), smooth(h, w, 9)
        got = gpu(h, w, [f, f, col, prev])[0].astype(np.float64)
        # Where the backward lookup shrinks the picture sample() reads the nearest texel, elsewhere it blends (the same before
        # the conversion; probed 2026-12-24): every pixel must be one or the other, to sample()'s own weights.
        miss = []
        for read in (g.sample, nearest_read):
            with mock.patch.object(g, "sample", read):
                miss.append(np.abs(got - potential_stage(f, col, prev, 0.03, 0.9, src_vecfield=1.0)).max(-1))
        check(f"{w}x{h}: one step", float(np.minimum(*miss).max()), 3e-4)
        check(f"{w}x{h}: bypass is black", worst(gpu(h, w, [f, f, col, prev], bypass_gate=1.0)[0], np.array([0, 0, 0, 1.0])), 0.0)


def test_a_push_counts_the_same_across_and_down():
    """A push half a frame height long: uniform fields, nothing accumulated yet, so one step adds 0.5 dt."""
    for h, w in FRAMES:
        z = np.zeros((h, w, 4), F32)
        for name, fx, fy in (("across", 0.5 * h / w, 0.0), ("down", 0.0, 0.5)):
            f = np.full((h, w, 4), 0.5, F32)
            f[..., 0], f[..., 1] = 0.5 + 0.5 * fx, 0.5 + 0.5 * fy
            check(f"{w}x{h}: {name}", worst(gpu(h, w, [f, f, z, z])[0][..., 0], 0.5 * 0.03), 1e-6)


if __name__ == "__main__":
    import sys
    sys.exit(run(globals()))
