"""
bench_wave_field_module.py -- f_wave_field as a shipped patcher in the live module bench (tasks.md T021/T022):
the real chain, the real reset logic and the real load-time reset + strike, with nothing connected.

Asserted:
  - after load both outlets are finite, luma is inside [0, 1] (tanh encode) and opaque
  - the load strike fired and the field rings (the point exciter was removed, D7: nothing else drives it): luma
    shows real contrast at some frame and the vecfield outlet leaves its neutral 0.5 grey at some frame
  - the pattern evolves: the same module read at two different times differs

Needs Max with tests/bench/bench_module.maxpat open (Vsynth performance patches closed).
Run:  tests/bench.sh tests/modules/wave_field/bench_wave_field_module.py
"""
GROUP = "regression"
ORDER = 63             # integers only; 58 was shared with bench_vf_lbm_module, renumbered 2026-10-26

import paths as _paths
import sys

import numpy as np

import modulebench as mb
from harness import check, note, run

N = 64
RENDER = (640, 640)      # vs_render's own size in bench_module.maxpat, whatever N is


def frames(warmup):
    r, plan, info = mb.run_module("f_wave_field", n=N, warmup=warmup, settle=6)
    assert r["status"] != "stalled", r["errors"][-3:]
    arrs = (r.get("arrays") or {}).get("base", {})
    assert 1 in arrs and 2 in arrs, f"missing outlet (status {r['status']}, errors {r['errors'][-3:]})"
    return arrs[1].astype(np.float64), arrs[2].astype(np.float64)


def test_live_field_after_load():
    best_std, best_dev = 0.0, 0.0
    for w in (30, 120, 300):
        a, v = frames(w)
        lum = a[..., 0]
        best_std = max(best_std, float(lum.std()))
        best_dev = max(best_dev, float(np.abs(v[..., :2] - 0.5).max()))
        check(f"frame {w}: luma finite", float(not np.isfinite(a).all()), 0.0)
        check(f"frame {w}: vecfield finite", float(not np.isfinite(v).all()), 0.0)
        check(f"frame {w}: luma inside [0, 1]", float(lum.min() < -1e-6 or lum.max() > 1 + 1e-6), 0.0)
        check(f"frame {w}: opaque", float(abs(a[..., 3] - 1).max()), 1e-6)
        note(f"frame {w}: luma mean / std; vec deviation from 0.5", 
             f"{lum.mean():.4f} / {lum.std():.4f}; {np.abs(v[..., :2] - 0.5).max():.4f}")
    check("load strike fired: real contrast at some frame (std > 0.005)", float(best_std < 0.005), 0.0)
    check("vecfield leaves neutral at some frame (deviation > 1e-3)", float(best_dev < 1e-3), 0.0)


def test_outlets_follow_the_render_size():
    """Both came out 512 x 512 at any render size until 2026-12-24 (Matt saw it at 16:9): the last stage had no size to follow."""
    r, plan, info = mb.run_module("f_wave_field", n=N, warmup=30, settle=6)
    arrs = (r.get("arrays") or {}).get("base", {})
    for k in (1, 2):
        note(f"outlet {k - 1} size", arrs[k].shape[:2])
        check(f"outlet {k - 1} is the render size", float(arrs[k].shape[:2] != RENDER), 0.0)


def test_pattern_evolves():
    f = [frames(w)[0][..., 0] for w in (30, 120, 300)]
    d = max(float(np.abs(f[i] - f[j]).mean()) for i, j in ((0, 1), (1, 2), (0, 2)))
    note("largest mean |difference| between frames 30, 120 and 300", d)
    check("the field evolves between some pair of frames (mean difference > 0.005)", float(d < 0.005), 0.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
