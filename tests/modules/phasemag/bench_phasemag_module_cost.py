"""
bench_phasemag_module_cost.py -- the REAL module's frame period (T041, NF-001). A record, not a gate.

Runs the shipped patcher package/patchers/f_phasemag.maxpat (7 pix) inside Vsynth's vs_render through the module bench
(caustic_runner.period_ms: the slope between a short and a long job), as bench_convolve_module_cost.py does. The bench
paces frames at 60 fps, so a period at or under CAP_MS (16.7 ms) only means "within the frame budget" and the real cost
is below it and cannot be read (f_convolve's T034 hit the same limit). The 256 grid is fixed, so render size changes only
the minify taps' reads and the output stage; 4K is there to resolve a cost that 1080p hides under the cap.
Cases: window Off, Hann with Keep mean, hybrid 50, no B (B = A), bypass_gate 1 (the stages keep running: not a floor).
Needs Max with tests/bench/bench_module.maxpat open and every Vsynth performance patch closed (Max in the foreground).
Run:  tests/bench.sh -q tests/modules/phasemag/bench_phasemag_module_cost.py
"""
GROUP = "record"
ORDER = 193

import statistics
import sys

import paths as _paths
sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "caustic"))
import numpy as np

import caustic_runner as cr

MODULE = "f_phasemag.maxpat"
REPEATS = 3
rng = np.random.default_rng(1)

PINNED = [["gain", 1.0], ["mix", 100.0], ["window", 0], ["out_range", 0], ["hybrid_pct", 0.0], ["bypass_gate", 0]]
CASES = [("window Off", [], True),
         ("Hann, Keep mean", [["window", 1], ["out_range", 1]], True),
         ("hybrid 50", [["hybrid_pct", 50.0]], True),
         ("no B", [], False),
         ("bypass_gate 1", [["bypass_gate", 1]], True)]
SIZES = [("512 sq", 512, 512), ("1080p", 1920, 1080), ("4K", 3840, 2160)]


def noise(w, h):
    t = rng.random((h, w, 4)).astype(np.float32)
    t[..., 3] = 1.0
    return t


def main():
    cr.ensure_bench()
    for label, w, h in SIZES:
        a, b = noise(w, h), noise(w, h)
        for name, extra, with_b in CASES:
            params = [p for p in PINNED if p[0] not in {e[0] for e in extra}] + extra
            inputs = [a, b] if with_b else [a]
            samples = [cr.period_ms(inputs, params, MODULE, n_out=1) for _ in range(REPEATS)]
            print(f"  {label:<7} {name:<18} median {statistics.median(samples):7.2f} ms  "
                  f"(cap {cr.CAP_MS:.1f})  samples [{'  '.join(f'{v:6.2f}' for v in samples)}]", flush=True)


if __name__ == "__main__":
    sys.exit(main())
