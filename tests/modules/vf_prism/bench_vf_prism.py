"""
bench_vf_prism.py -- f_vf_prism on the GPU vs its NumPy mirror (tier 2), on a square, a wide and a tall frame. Added with the
width / height conversion of its vecfield (2026-12-24); the direction and length on screen are measured in test_vf_prism.py.
Needs Max with tests/bench/bench.maxpat open.  Run:  tests/bench.sh tests/modules/vf_prism/bench_vf_prism.py
Every Param is pinned in every job (the bench keeps the last value between jobs).
"""
GROUP = "regression"
ORDER = 68

import numpy as np

import paths as _paths
import benchclient as bc
from gpu_sim import F32
from harness import check, run
from vf_prism_mirror import vf_prism

CODE = (_paths.REPO / "src" / "f_vf_prism" / "codebox_v17.gen").read_text()
PINNED = {"reach": 0.2, "spread": 0.4, "threshold": 0.4, "threshold_width": 0.3, "feather": 0.4, "gain": 1.0, "mix_pct": 100.0,
          "src_vecfield": 1.0, "src_length_mod": 0.0, "src_width_mod": 0.0, "bypass_gate": 0.0}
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
    outs, r = bc.run_pass(CODE, inputs, dim=(w, h), params=p, all_outputs=True, pix_type="char")
    if r["status"] != "ok" or outs is None:
        raise AssertionError(f"vf_prism bench job failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return outs


def worst(a, b):
    return float(np.abs(np.asarray(a, np.float64) - b).max())


def test_all_three_outlets_match_the_mirror_on_every_frame_shape():
    names = ("composite", "prism layer", "dispersion")
    for h, w in FRAMES:
        # A half-size picture and an even push: where a warp shrinks the picture sample() reads nearest, which the mirror does
        # not (0.4 off in places with a wavy field, the same before the conversion; probed 2026-12-24)
        s, off = np.round(smooth(h // 2, w // 2, 5) * 255) / F32(255), np.zeros((h, w, 4), F32)
        for fx, fy in ((0.6, 0.2), (-0.3, 0.7), (0.0, -0.8)):
            f = np.full((h, w, 4), 0.5, F32)
            f[..., 0], f[..., 1], f[..., 3] = 0.5 + 0.5 * fx, 0.5 + 0.5 * fy, 1.0
            for spread, feather in ((0.4, 0.4), (0.0, 0.0)):
                got = gpu(h, w, [s, f, off, off], spread=spread, feather=feather)
                want = vf_prism(s, f, 0.2, spread, 0.4, 0.3, feather, size=(h, w))
                for n, a, b in zip(names, got, want):
                    check(f"{w}x{h} push ({fx:g}, {fy:g}) spread {spread:g}: {n}", worst(a, b), 2.5 / 255)     # 8-bit outlets
        s, f = np.round(smooth(h, w, 5) * 255) / F32(255), smooth(h, w, 6)
        got = gpu(h, w, [s, f, off, off], bypass_gate=1.0)
        check(f"{w}x{h}: bypass passes the picture", max(worst(got[0], s), worst(got[1], s)), 1.1 / 255)
        check(f"{w}x{h}: bypass passes the vecfield", worst(got[2][..., :2], f[..., :2]), 1.1 / 255)


if __name__ == "__main__":
    import sys
    sys.exit(run(globals()))
