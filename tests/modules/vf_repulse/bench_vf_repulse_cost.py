"""
bench_vf_repulse_cost.py -- cost report for f_vf_repulse (T003). NOT a gate: it records ms per pass of the shipped shader
at 512 x 512 and 1920 x 1080 for each of the four modes, default dials. A row is a resolved figure when the bench is
GPU bound, else an UPPER BOUND at its own per-frame floor. Target for a typical module: 2 ms at 1080p (.specify/plan.md).
Run:  tests/bench.sh -q tests/modules/vf_repulse/bench_vf_repulse_cost.py   (Max in the foreground)
"""
GROUP = "record"
ORDER = 167

import runpy
import sys

import numpy as np

import paths as _paths
import benchclient as bc
from harness import check, note, run

CODE = runpy.run_path(str(_paths.REPO / "src" / "f_vf_repulse" / "definition.py"))["patcher"]["codebox"]
MODES = ("Cancel", "Max", "Abs Add", "Turbulent")


def test_cost_report():
    rng = np.random.default_rng(1)
    for w, h in ((512, 512), (1920, 1080)):
        src = rng.random((h, w, 4)).astype(np.float32)
        src[..., 3] = 1.0
        for k, name in enumerate(MODES):
            r = bc.measure(CODE, [src], dim=(w, h), chain=8,
                           params={"gain": 4.0, "reach": 0.1, "threshold": 0.3, "mode": float(k), "bypass_gate": 0.0})
            ms = r.get("ms_per_pass") if r.get("gpu_bound") else r.get("ms_per_pass_upper_bound")
            check(f"{w} x {h} {name}: a figure came back", float(ms is None), 0.0)
            if ms is not None:
                note(f"{w} x {h} {name}", f"{ms:.3f} ms" + ("" if r.get("gpu_bound") else " at most (upper bound)"))


if __name__ == "__main__":
    sys.exit(run(globals()))
