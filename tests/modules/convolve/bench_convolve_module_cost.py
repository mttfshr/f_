"""
bench_convolve_module_cost.py -- the REAL module's frame period (T034, NF-001). A record, not a gate.

Runs the shipped patcher package/patchers/f_convolve.maxpat (10 pix) inside Vsynth's vs_render through the module bench
(caustic_runner.period_ms: the slope between a short and a long job), as bench_crossover_module_cost.py does. The bench
paces frames at 60 fps, so a period at or under CAP_MS (16.7 ms) only means "within the frame budget". The 256 grid is
fixed, so render size changes only the minify taps' reads and the output stage; 4K is there to resolve a cost that 1080p
hides under the cap. Spec NF-001 estimated 3 to 4.5 ms for the chain (inferred, unmeasured until this run).

Cases: Wrap with an IR, Pad with an IR, no IR (delta; every stage still runs), bypass (bypass_gate: the stages keep running,
so this is NOT a floor; it should equal the others, which is itself a check).
Needs Max with tests/bench/bench_module.maxpat open and every Vsynth performance patch closed (Max in the foreground).
Run:  tests/bench.sh -q tests/modules/convolve/bench_convolve_module_cost.py
"""
GROUP = "record"
ORDER = 192

import statistics
import sys

import paths as _paths
sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "caustic"))
import numpy as np

import caustic_runner as cr

MODULE = "f_convolve.maxpat"
REPEATS = 3
rng = np.random.default_rng(1)

PINNED = [["gain", 8.0], ["mix", 100.0], ["ir_normalize", 1], ["bypass_gate", 0]]
CASES = [("Wrap, IR", [["edge_mode", 0]], True),
         ("Pad, IR", [["edge_mode", 1]], True),
         ("Wrap, no IR", [["edge_mode", 0]], False),
         ("Wrap, IR, bypass_gate 1", [["edge_mode", 0], ["bypass_gate", 1]], True)]
SIZES = [("512 sq", 512, 512), ("1080p", 1920, 1080), ("4K", 3840, 2160)]


def noise(w, h):
    t = rng.random((h, w, 4)).astype(np.float32)
    t[..., 3] = 1.0
    return t


def ir_tex(n=512):
    y, x = np.mgrid[0:n, 0:n].astype(np.float32)
    g = np.exp(-((y - n // 2) ** 2 + (x - n // 2) ** 2) / (2 * 20.0 ** 2)).astype(np.float32)
    t = np.ones((n, n, 4), np.float32)
    t[..., :3] = g[..., None]
    return t


def main():
    cr.ensure_bench()
    for label, w, h in SIZES:
        src, ir = noise(w, h), ir_tex()
        for name, extra, with_ir in CASES:
            params = [p for p in PINNED if p[0] not in {e[0] for e in extra}] + extra
            inputs = [src, ir] if with_ir else [src]
            samples = [cr.period_ms(inputs, params, MODULE, n_out=1) for _ in range(REPEATS)]
            print(f"  {label:<7} {name:<26} median {statistics.median(samples):7.2f} ms  "
                  f"(cap {cr.CAP_MS:.1f})  samples [{'  '.join(f'{v:6.2f}' for v in samples)}]", flush=True)


if __name__ == "__main__":
    sys.exit(main())
