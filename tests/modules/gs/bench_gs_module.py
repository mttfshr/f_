"""
bench_gs_module.py -- f_gs as a shipped patcher in the live module bench (tasks.md T014): the real chain, the
real load reseed and feedback, not codebox-by-codebox. Modeled on tests/modules/cgl/bench_cgl_module.py.
WRITTEN 2026-12-14 (Claude); NOT YET RUN; thresholds are starting values.

The bench sets each control to 37% of its range (regime 1.48, between Maze and Worms; scale 2.11, rate 0.37, gain 3.7, mix 37). It does not send
`reset`, `drop` or `rate 0`: those are checked at codebox level (bench_gs.py) and by Matt's look (T016).

Needs Max with tests/bench/bench_module.maxpat open (Vsynth performance patches closed).
Run:  tests/bench.sh -q tests/modules/gs/bench_gs_module.py
"""
GROUP = "regression"
ORDER = 186

import paths as _paths
import sys

import numpy as np

import modulebench as mb
from harness import check, note, run


def frame(warmup, map_value=0.0):
    """Inlet 1 is the map. The harness would feed it mid-gray; black is what an unconnected inlet reads."""
    tex = np.full((64, 64, 4), map_value, np.float32)
    r, plan, info = mb.run_module("f_gs", n=64, warmup=warmup, settle=6, other_inputs=[tex])
    assert r["status"] != "stalled", r["errors"][-3:]
    arrs = (r.get("arrays") or {}).get("base", {})
    assert 1 in arrs, f"no frame on outlet 1 (status {r['status']}, errors {r['errors'][-3:]})"
    return arrs[1].astype(np.float64)


def test_pattern_after_load_and_changing():
    frames = {w: frame(w) for w in (30, 240)}
    for w, a in frames.items():
        lum = a[..., 0]
        note(f"frame {w}: shape, luma mean / std / max", f"{a.shape}, {lum.mean():.4f} / {lum.std():.4f} / {lum.max():.4f}")
        check(f"frame {w}: finite", float(not np.isfinite(a).all()), 0.0)
        check(f"frame {w}: opaque", float(abs(a[..., 3] - 1).max()), 1e-6)
        check(f"frame {w}: gray", float(max(np.abs(lum - a[..., 1]).max(), np.abs(lum - a[..., 2]).max())), 0.0)
        # the solver is 256 x 256; a different, non-square output means the encode follows the render size
        check(f"frame {w}: output follows the render size", float(a.shape[0] == 256 and a.shape[1] == 256), 0.0)
        check(f"frame {w}: not flat (luma std > 0.05)", float(lum.std() < 0.05), 0.0)
    d = float(np.abs(frames[30] - frames[240])[..., 0].mean())
    note("mean |difference| between frame 30 and frame 240", d)
    check("the pattern changes (mean difference > 0.02)", float(d < 0.02), 0.0)


def test_gradient_outlet():
    r, plan, info = mb.run_module("f_gs", n=64, warmup=60, settle=6, other_inputs=[np.zeros((64, 64, 4), np.float32)])
    a = (r.get("arrays") or {}).get("base", {})[2].astype(np.float64)
    note("gradient outlet: x, y std", f"{a[..., 0].std():.4f} / {a[..., 1].std():.4f}")
    check("B = 0.5, A = 1", float(max(np.abs(a[..., 2] - 0.5).max(), np.abs(a[..., 3] - 1).max())), 1e-6)
    check("x and y carry a slope", float(min(a[..., 0].std(), a[..., 1].std()) < 0.01), 0.0)


def test_map_inlet_reaches_the_solver():
    # white is feed 0.1, kill 0.1; at the bench's 37% mix from regime 1.48 nothing survives there,
    # so a flat frame shows the map is read
    lum = frame(240, map_value=1.0)[..., 0]
    note("white map: luma std / max", f"{lum.std():.4f} / {lum.max():.4f}")
    check("white map leaves an empty field", float(lum.max()), 0.05)


if __name__ == "__main__":
    sys.exit(run(globals()))
