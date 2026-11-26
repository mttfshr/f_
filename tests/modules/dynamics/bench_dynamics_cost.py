"""
bench_dynamics_cost.py -- cost report for f_dynamics (T073, NF-002, spec success criterion 5, G8).

NOT a gate: it records ms per pass of the shipped state codebox (src/f_dynamics/codebox_state.gen) at 512 x 512
and 1920 x 1080 in each of the four modes (Slew, Gate, Peak hold, Compressor), active and bypassed
(bypass_gate 1; the pass still runs, so the two should be about equal). Noise source, state texture of noise,
no sidechain (src_sidechain 0), reseed 0, default dials. The codebox does the state and all three outlets in
one pass (ADR-5), so this is the module's whole GPU cost except the hold copy pix (an identity pass, not
included, about one more cheap pass; inferred).

Method (bench-test-authoring): the bench has 8 chain slots, so chain=8 is requested and measure() divides by the
chain it ran. A row is either "GPU bound" (a resolved ms per pass) or an UPPER BOUND at the bench's own per-frame
floor (about 5 ms at 1080p); the report prints which. The target (G8) is set by Matt from these numbers.

Runs: 2 sizes x 4 modes x 2 states = 16 measure() calls, about 1 s each plus compile and warm-up.
Needs Max with tests/bench/bench.maxpat open and Matt's go (Max in the foreground; the machine is not usable).
Run:  tests/bench.sh -q tests/modules/dynamics/bench_dynamics_cost.py
"""
GROUP = "record"
ORDER = 164

import sys

import paths as _paths
import numpy as np

import benchclient as bc
from harness import note, run

CODE = (_paths.REPO / "src" / "f_dynamics" / "codebox_state.gen").read_text()
SIZES = [("512 x 512", 512, 512), ("1080p", 1920, 1080)]
MODES = [(0.0, "Slew"), (1.0, "Gate"), (2.0, "Peak hold"), (3.0, "Compressor")]
rng = np.random.default_rng(1)

# every codebox Param, pinned (the bench keeps a Param's last value between jobs and files)
BASE = {"dt_ms": 16.667, "mode": 0.0, "attack": 10.0, "release": 250.0, "hold": 100.0, "threshold": 0.5,
        "hysteresis": 0.1, "ratio": 4.0, "knee": 0.1, "makeup": 1.0, "src_sidechain": 0.0, "floor_gain": 0.0,
        "reseed": 0.0, "bypass_gate": 0.0}


def noise(w, h):
    t = rng.uniform(0.0, 1.0, (h, w, 4)).astype(np.float32)
    t[..., 3] = 1.0
    return t


def one(inputs, dim, params):
    r = bc.measure(CODE, inputs, dim=dim, chain=8, params=params)
    if r.get("gpu_bound"):
        return r["ms_per_pass"], True
    return r.get("ms_per_pass_upper_bound", float("nan")), False


def test_cost_report():
    for label, w, h in SIZES:
        # codebox inlets as in bench_dynamics.gpu(): in0 unused, in1 source, in2 state, in3 sidechain (unused)
        inputs = [np.zeros((h, w, 4), np.float32), noise(w, h), noise(w, h), np.zeros((h, w, 4), np.float32)]
        for num, name in MODES:
            cells = []
            for byp in (0.0, 1.0):
                ms, bound = one(inputs, (w, h), {**BASE, "mode": num, "bypass_gate": byp})
                cells.append(f"{'bypassed' if byp else 'active  '} {ms:7.3f} ms{'' if bound else ' (UPPER BOUND)'}")
                note(f"{label} {name} {'bypassed' if byp else 'active'} (ms/pass)"
                     f"{'' if bound else ', upper bound'}", ms)
            print(f"    ...  {label:10s} {name:10s}   " + "   ".join(cells))


if __name__ == "__main__":
    sys.exit(run(globals()))
