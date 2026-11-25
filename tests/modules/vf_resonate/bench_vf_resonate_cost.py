"""
bench_vf_resonate_cost.py -- cost report for f_vf_resonate (T073, NF-002, G18).

NOT a gate: it records ms per pass of the shipped codebox (src/f_vf_resonate/codebox_resonate.gen) at 512 x 512
and 1920 x 1080, both walks (Straight, Streamline), taps 16, 32 and 64, active and bypassed (bypass_gate 1; the
loop still runs, so the two should be about equal, G20). Resonant kernel, direction 0 (both sides), a smooth
swirling vecfield on in2 (src_vecfield 1) so the Streamline walk reads a real field, jitter 1 (the default).
Float32 against char is not measured (the bench wrapper fixes the type), so that comparison stays open.

Method (bench-test-authoring 9): the bench has 8 chain slots, so chain=8 is requested and measure() divides by the
chain it ran. A row is either "GPU bound" (a resolved ms per pass) or an UPPER BOUND at the bench's own per-frame
floor (about 5 ms at 1080p); the report prints which. The target is set by Matt from these numbers.

Runs: 2 sizes x 2 walks x 3 taps x 2 states = 24 measure() calls, about 1 s each plus compile and warm-up.
Needs Max with tests/bench/bench.maxpat open and Matt's go.
Run:  tests/bench.sh -q tests/modules/vf_resonate/bench_vf_resonate_cost.py
"""
GROUP = "record"
ORDER = 163

import sys

import paths as _paths
import numpy as np

import benchclient as bc
from harness import note, run

CODE = (_paths.REPO / "src" / "f_vf_resonate" / "codebox_resonate.gen").read_text()
SIZES = [("512 x 512", 512, 512), ("1080p", 1920, 1080)]
rng = np.random.default_rng(1)

# every codebox Param, pinned (the bench keeps a Param's last value between jobs and files)
BASE = {"radius": 0.1, "taps": 32.0, "freq": 4.0, "decay": 2.0, "phase": 0.0, "kernel": 0.0, "walk": 0.0,
        "direction": 0.0, "angle": 0.0, "spacing": 3.0, "echoes": 4.0, "echo_decay": 0.5, "jitter": 1.0,
        "color_mix": 0.0, "gain": 0.8, "mix_pct": 100.0, "src_vecfield": 1.0, "src_radius_mod": 0.0,
        "src_freq_mod": 0.0, "bypass_gate": 0.0}


def swirl(w, h):
    y, x = np.mgrid[0:h, 0:w].astype(np.float32)
    dx, dy = x / w - 0.5, y / h - 0.5
    r = np.sqrt(dx * dx + dy * dy) + 1e-3
    f = np.zeros((h, w, 4), np.float32)
    f[..., 0] = 0.5 - 0.45 * dy / r      # tangent direction, magnitude 0.9
    f[..., 1] = 0.5 + 0.45 * dx / r
    f[..., 2] = 0.5
    f[..., 3] = 1.0
    return f


def one(inputs, dim, params):
    r = bc.measure(CODE, inputs, dim=dim, chain=8, params=params)
    if r.get("gpu_bound"):
        return r["ms_per_pass"], True
    return r.get("ms_per_pass_upper_bound", float("nan")), False


def test_cost_report():
    for label, w, h in SIZES:
        src = rng.uniform(0.0, 1.0, (h, w, 4)).astype(np.float32)
        inputs = [src, swirl(w, h)]
        for walk, wname in ((0.0, "Straight"), (1.0, "Streamline")):
            for taps in (16, 32, 64):
                cells = []
                for byp in (0.0, 1.0):
                    ms, bound = one(inputs, (w, h), {**BASE, "walk": walk, "taps": float(taps), "bypass_gate": byp})
                    cells.append(f"{'bypassed' if byp else 'active  '} {ms:7.3f} ms{'' if bound else ' (UPPER BOUND)'}")
                    note(f"{label} {wname} taps {taps} {'bypassed' if byp else 'active'} (ms/pass)"
                         f"{'' if bound else ', upper bound'}", ms)
                print(f"    ...  {label:10s} {wname:10s} taps {taps:2d}   " + "   ".join(cells))


if __name__ == "__main__":
    sys.exit(run(globals()))
