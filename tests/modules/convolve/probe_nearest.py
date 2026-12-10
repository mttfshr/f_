"""
probe_nearest.py -- throwaway probe (2026-12-09): which source texels do the 8 x 8 sub-texel nearest() taps of
codebox_min_src.gen read? Random column values; least squares of each output column on the source columns around it.
Run:  tests/bench.sh -q tests/modules/convolve/probe_nearest.py
"""
GROUP = "record"
ORDER = 199
import importlib.util
import paths as _paths  # noqa: F401
import numpy as np
import benchclient as bc
from harness import note, run

_s = importlib.util.spec_from_file_location("bcv", _paths.REPO / "tests" / "modules" / "convolve" / "bench_convolve.py")
B = importlib.util.module_from_spec(_s); _s.loader.exec_module(B)
F32 = np.float32


def test_weights():
    rng = np.random.default_rng(0)
    for size in (256, 512, 1024):
        cols = rng.random(size).astype(F32)
        src = np.ones((size, size, 4), F32)
        src[..., 0] = cols[None, :]
        out = B.stage("min_src", [B.BANG, src], {"edge_mode": 0.0}, (256, 256))
        o = out[0, :, 0].astype(np.float64)          # all rows equal
        f = size // 256
        # unknowns: weights on source columns f*i - f .. f*i + 2f - 1 (the footprint and one footprint each side)
        offs = list(range(-f, 2 * f))
        A = np.zeros((256, len(offs)))
        for i in range(256):
            for j, d in enumerate(offs):
                A[i, j] = cols[(f * i + d) % size]
        w, res, *_ = np.linalg.lstsq(A, o, rcond=None)
        note(f"size {size} (factor {f}): weights on source columns {offs[0]}..{offs[-1]} relative to the footprint start",
             " ".join(f"{v:.3f}" for v in w))
        # rows too
        rows = rng.random(size).astype(F32)
        src2 = np.ones((size, size, 4), F32); src2[..., 0] = rows[:, None]
        o2 = B.stage("min_src", [B.BANG, src2], {"edge_mode": 0.0}, (256, 256))[:, 0, 0].astype(np.float64)
        A2 = np.zeros((256, len(offs)))
        for i in range(256):
            for j, d in enumerate(offs):
                A2[i, j] = rows[(f * i + d) % size]
        w2, *_ = np.linalg.lstsq(A2, o2, rcond=None)
        note(f"size {size} rows", " ".join(f"{v:.3f}" for v in w2))


if __name__ == "__main__":
    bc.require_bench()
    import sys
    sys.exit(run(globals()))
