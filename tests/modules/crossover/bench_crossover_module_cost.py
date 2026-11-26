"""
bench_crossover_module_cost.py -- the REAL module's frame period (G-crossover-cost, T064). A record, not a gate.

Runs the shipped patcher package/patchers/f_crossover.maxpat (29 pix) inside Vsynth's vs_render through the module bench
(caustic_runner.period_ms: the slope between a short and a long job). The bench paces frames at 60 fps, so a period at or
under CAP_MS (16.7 ms) only means "within the frame budget"; the target (Matt, 2026-11-25) is 16 ms at 1080p. A 4K row
(four times the pixels) is there to resolve a cost that 1080p hides under the cap: if 4K reads P ms, 1080p is about P / 4 when
the cost scales with pixels (inferred).

Cases: Split default dials (8 / 32), EQ default, Split at the largest radius (4 / 5), bypass (the floor: every stage idle).
Needs Max with tests/bench/bench_module.maxpat open and every Vsynth performance patch closed (Max in the foreground).
Run:  tests/bench.sh tests/modules/crossover/bench_crossover_module_cost.py
"""
GROUP = "record"
ORDER = 167

import statistics
import sys

import paths as _paths
sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "caustic"))
import numpy as np

import caustic_runner as cr

MODULE = "f_crossover.maxpat"
REPEATS = 3
rng = np.random.default_rng(1)

CASES = [("Split 8 / 32", [["mode", 0], ["crossover_low", 8.0], ["crossover_high", 32.0]]),
         ("EQ 8 / 32", [["mode", 1], ["crossover_low", 8.0], ["crossover_high", 32.0]]),
         ("Split 4 / 5 (largest radius)", [["mode", 0], ["crossover_low", 4.0], ["crossover_high", 5.0]]),
         ("Bypass (floor)", [["mode", 0], ["crossover_low", 8.0], ["crossover_high", 32.0], ["bypass_gate", 1]])]
SIZES = [("1080p", 1920, 1080), ("4K", 3840, 2160)]


def noise(w, h):
    t = rng.random((h, w, 4)).astype(np.float32)
    t[..., 3] = 1.0
    return t


def main():
    cr.ensure_bench()
    for label, w, h in SIZES:
        src = noise(w, h)
        for name, params in CASES:
            samples = [cr.period_ms([src], params, MODULE, n_out=4) for _ in range(REPEATS)]
            print(f"  {label:<6} {name:<30} median {statistics.median(samples):7.2f} ms  "
                  f"(cap {cr.CAP_MS:.1f})  samples [{'  '.join(f'{v:6.2f}' for v in samples)}]", flush=True)


if __name__ == "__main__":
    sys.exit(main())
