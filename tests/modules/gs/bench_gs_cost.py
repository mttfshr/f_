"""
bench_gs_cost.py -- what grid budget can f_gs afford (tasks.md T030; sets TEXELS in definition.py).

Report only. At each candidate 16:9 grid: one substep (chain of 8), the seed stage, and the encode from that grid to
1920 x 1080; then the frame sum 32 substeps + seed + encode. A figure marked <= is an upper bound (the bench could
not get the GPU to be the limit), and a sum of bounds is itself a bound. Target: 5 ms (constitution Constraint 7).

Needs Max with tests/bench/bench.maxpat open. Matt's go, one named test, -q.
Run:  tests/bench.sh -q tests/modules/gs/bench_gs_cost.py
"""
GROUP = "record"
ORDER = 187

import paths as _paths
import sys

import numpy as np

import benchclient as bc
import gs_mirror as gs
from harness import note, run

SRC = _paths.REPO / "src" / "f_gs"
SIZES = ((341, 192), (480, 270), (640, 360), (960, 540))
BANG = np.zeros((4, 4, 4), np.float32)


def cost(stage, inputs, params, chain=1, dim=None):
    r = bc.measure((SRC / f"codebox_{stage}.gen").read_text(), inputs, dim=dim, chain=chain, params=params)
    assert r.get("status", "ok") == "ok", f"{stage}: {r.get('errors')}"
    bound = bool(r.get("gpu_bound"))
    return (r["ms_per_pass"] if bound else r["ms_per_pass_upper_bound"]), "" if bound else "<="


def test_cost_by_grid():
    for w, h in SIZES:
        st = gs.seed_field(h, w, gs.positions(gs.N_SEED, [w, h], 1), 1)
        for _ in range(50):
            st = gs.step_stage(st)
        grid = {"grid_w": float(w), "grid_h": float(h)}
        step, a = cost("step", [st, np.zeros_like(st)], {"regime": 0.0, "cell_h": 3.0, "step_rate": 2.0, **grid}, chain=8)
        seed, b = cost("pass", [st, st], {"reseed": 0.0, "salt": 0.0, "drop_gate": 0.0, "drop_salt": 0.0, **grid})
        enc, c = cost("enc", [BANG, st], {"gain": 2.4, "bypass_gate": 0.0, **grid}, dim=(1920, 1080))
        total = 32 * step + seed + enc
        note(f"{w}x{h}: substep{a} {step:.3f}, seed{b} {seed:.3f}, encode to 1080p{c} {enc:.3f}; frame (ms)", f"{total:.2f}")


def test_substep_cost_per_texel():
    """The module's grids are too small to load the GPU, so their figures above are only bounds. Large grids can be
    GPU-bound; their cost per texel, scaled down to the module's grid, is an estimate (not a bound)."""
    for w, h in ((1920, 1080), (2560, 1440), (3840, 2160)):
        st = gs.seed_field(h, w, gs.positions(200, [w, h], 1), 1)
        step, a = cost("step", [st, np.zeros_like(st)], {"regime": 0.0, "cell_h": 3.0, "step_rate": 2.0,
                                      "grid_w": float(w), "grid_h": float(h)}, chain=8)
        note(f"{w}x{h}: substep{a} {step:.3f} ms; per Mtexel", f"{step / (w * h / 1e6):.3f}")


if __name__ == "__main__":
    sys.exit(run(globals()))
