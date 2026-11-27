"""
bench_nematic_module.py -- f_nematic as a shipped patcher in the live module bench (tasks.md T064): the real stage chain, the real
reset logic and the real load-time quench, not stage by stage. Written offline; needs Matt's go to run.

Asserted (outlet 1 = raw tensor, 2 = packed, 3 = schlieren, read at a 64 x 64 render):
  - after load every frame is finite; the raw tensor is a valid tensor: R, B >= 0, trace R + B = 1, A = 1, G inside [0, 1]
  - the load quench fired and the solver runs: the order develops. Coherence (= S) rises from the noise level to its active-nematic level
    (Phase 0 mirror: S about 0.8) -- a frame at 30 draws is not yet ordered, by 120 it is; q = 0 would stay at the neutral tensor forever
  - the pattern evolves: the raw tensor read at two later times differs
  - the packed outlet's A equals the raw tensor's coherence (constant trace), and the schlieren outlet is opaque and non-flat
Needs Max with tests/bench/bench_module.maxpat open (Vsynth performance patches closed).
Run:  tests/bench.sh -q tests/modules/nematic/bench_nematic_module.py
"""
GROUP = "regression"
ORDER = 176

import paths as _paths
import sys

import numpy as np

import modulebench as mb
from harness import check, note, run

import nematic_mirror as nm

N = 64


def frames(warmup):
    r, plan, info = mb.run_module("f_nematic", n=N, warmup=warmup, settle=6)
    assert r["status"] != "stalled", r["errors"][-3:]
    arrs = (r.get("arrays") or {}).get("base", {})
    for o in (1, 2, 3):
        assert o in arrs, f"no frame on outlet {o} (status {r['status']}, errors {r['errors'][-3:]})"
    return [arrs[o].astype(np.float64) for o in (1, 2, 3)]


def coherence(raw):
    jxx, jxy, jyy = nm.decode_raw(raw)
    return nm.eigen_axis(jxx, jxy, jyy)[1]


def test_valid_tensor_and_order_develops():
    means = {}
    for w in (30, 120, 600):
        raw, packed, sch = frames(w)
        check(f"frame {w}: all outlets finite", float(not (np.isfinite(raw).all() and np.isfinite(packed).all() and np.isfinite(sch).all())), 0.0)
        check(f"frame {w}: raw R, B >= 0", float(max(0.0, -raw[..., 0].min(), -raw[..., 2].min())), 1e-6)
        check(f"frame {w}: raw trace is 1", float(abs(raw[..., 0] + raw[..., 2] - 1.0).max()), 1e-4)
        check(f"frame {w}: raw A is 1", float(abs(raw[..., 3] - 1.0).max()), 1e-6)
        check(f"frame {w}: raw G inside [0, 1]", float(raw[..., 1].min() < -1e-6 or raw[..., 1].max() > 1 + 1e-6), 0.0)
        check(f"frame {w}: packed A = raw coherence", float(abs(packed[..., 3] - coherence(raw)).max()), 5e-3)
        check(f"frame {w}: schlieren opaque", float(abs(sch[..., 3] - 1.0).max()), 1e-6)
        means[w] = float(coherence(raw).mean())
        note(f"frame {w}: mean coherence (S)", f"{means[w]:.3f}")
    check("order developed by frame 120 (mean coherence > 0.5)", float(means[120] < 0.5), 0.0)
    check("and stays ordered at frame 600 (mean coherence > 0.5)", float(means[600] < 0.5), 0.0)


def test_pattern_evolves_and_schlieren_has_contrast():
    a = frames(120)
    b = frames(600)
    d = float(np.abs(a[0][..., 1] - b[0][..., 1]).mean())
    note("mean |difference| of raw G between frame 120 and frame 600", d)
    check("the pattern evolves (mean difference > 0.02)", float(d < 0.02), 0.0)
    check("schlieren has contrast (std > 0.02)", float(b[2][..., 0].std() < 0.02), 0.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
