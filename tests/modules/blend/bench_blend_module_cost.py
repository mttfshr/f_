"""
bench_blend_module_cost.py -- the REAL module's frame period (T034, NF-002). A record, not a gate.

Runs the shipped patcher package/patchers/f_blend.maxpat (one pix) inside Vsynth's vs_render through the module bench
(caustic_runner.period_ms), as bench_convolve_module_cost.py does. Frames are paced at 60 fps, so a period at or under
CAP_MS (16.7 ms) only means "within the frame budget"; a one-pass module may hide under the cap, so 4K is there.
Cases: Overlay (the default), Luminosity (the whole-pixel HSL path), Vivid Light (divisions), Dissolve, and Overlay with
bypass_gate 1. The ladder evaluates every mode each pixel, so the numbers should match (itself a check).
Needs Max with tests/bench/bench_module.maxpat open and every Vsynth performance patch closed (Max in the foreground).
Run:  tests/bench.sh -q tests/modules/blend/bench_blend_module_cost.py
"""
GROUP = "record"
ORDER = 193

import statistics
import sys

import paths as _paths
sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "caustic"))
import numpy as np

import caustic_runner as cr

MODULE = "f_blend.maxpat"
REPEATS = 3
rng = np.random.default_rng(1)

PINNED = [["mode", 11], ["in1", 1.0], ["in2", 1.0], ["master", 1.0], ["range_mode", 0], ["dissolve_seed", 0], ["bypass_gate", 0]]
CASES = [("Overlay", [["mode", 11]]),
         ("Luminosity", [["mode", 17]]),
         ("Vivid Light", [["mode", 9]]),
         ("Dissolve", [["mode", 1], ["dissolve_share", 50.0]]),
         ("Overlay, bypass_gate 1", [["mode", 11], ["bypass_gate", 1]])]
SIZES = [("512 sq", 512, 512), ("1080p", 1920, 1080), ("4K", 3840, 2160)]


def noise(w, h):
    t = rng.random((h, w, 4)).astype(np.float32)
    t[..., 3] = 1.0
    return t


def main():
    cr.ensure_bench()
    for label, w, h in SIZES:
        src, lay = noise(w, h), noise(w, h)
        for name, extra in CASES:
            params = [p for p in PINNED if p[0] not in {e[0] for e in extra}] + extra
            inputs = [src, lay]
            samples = [cr.period_ms(inputs, params, MODULE, n_out=1) for _ in range(REPEATS)]
            print(f"  {label:<7} {name:<22} median {statistics.median(samples):7.2f} ms  "
                  f"(cap {cr.CAP_MS:.1f})  samples [{'  '.join(f'{v:6.2f}' for v in samples)}]", flush=True)


if __name__ == "__main__":
    sys.exit(main())
