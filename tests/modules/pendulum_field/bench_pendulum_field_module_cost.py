"""
bench_pendulum_field_module_cost.py -- the REAL module's frame period (tasks.md T050, NF-001). A record, not a gate.
WRITTEN 2026-12-16 (Claude); NOT YET RUN. Modeled on tests/modules/blend/bench_blend_module_cost.py.

Runs the shipped patcher package/patchers/f_pendulum_field.maxpat inside Vsynth's vs_render through the module bench
(caustic_runner.period_ms): the whole chain (hold, pass, 16 steps, wrap, aux loop, encode) as built, with the real
accumulator, so the number includes everything the stage bench (bench_pendulum_field_cost.py) only bounds piece by piece.

LIMITS, stated before the numbers exist:
  * The bench paces frames at 60 fps (caustic_runner.CAP_MS = 16.7 ms), so a period at or under the cap only means
    "within one 60 fps frame". It CANNOT show 5 ms (NF-001). It can show whether the module fits a 60 fps frame at
    the worst setting, and it shows a period above 16.7 ms if the module does not.
  * Render size: the module bench renders at 640 x 640 for a generator unless a texture on inlet 0 sets the size.
    Cases "640 sq" send nothing; "1080p" sends a 1920 x 1080 texture to inlet 0 as bench_blend_module_cost does for its
    source. Whether the module's render_dim follows that texture is NOT known: each case prints the outlet-0 frame
    shape it got, so read it before trusting the label.
  * Speed 960 steps/s is 16 steps a frame only at 60 fps; the accumulator clamps at 16, so this is the worst case.
Cases: default (speed 50), speed 960, speed 960 with coupling 20 and sync 4 (the neighbor-reading kick), speed 0 (idle).
Needs Max with tests/bench/bench_module.maxpat open and every Vsynth performance patch closed (Max in the foreground).
Run:  tests/bench.sh -q tests/modules/pendulum_field/bench_pendulum_field_module_cost.py
"""
GROUP = "record"
ORDER = 194

import statistics
import sys

import paths as _paths
sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "caustic"))
import numpy as np

import caustic_runner as cr

MODULE = "f_pendulum_field.maxpat"
REPEATS = 3

PINNED = [["view", 0], ["speed", 50.0], ["spread", 1.0], ["coupling", 0.0], ["sync", 0.0], ["damp", 0.0],
          ["gain", 1.0], ["push", 0.0]]
CASES = [("default, speed 50", []),
         ("speed 960", [["speed", 960.0]]),
         ("speed 960, coupling 20, sync 4", [["speed", 960.0], ["coupling", 20.0], ["sync", 4.0]]),
         ("speed 0 (idle)", [["speed", 0.0]])]
SIZES = [("640 sq", None), ("1080p", (1920, 1080))]


def main():
    cr.ensure_bench()
    for label, size in SIZES:
        inputs = [] if size is None else [np.zeros((size[1], size[0], 4), np.float32)]
        for name, extra in CASES:
            params = [p for p in PINNED if p[0] not in {e[0] for e in extra}] + extra
            samples = [cr.period_ms(inputs, params, MODULE, n_out=1, n_in=len(inputs)) for _ in range(REPEATS)]
            r, out = cr.run(inputs, params, MODULE, n_out=1, n_in=len(inputs), settle=6)
            shape = next(iter((out.get("base") or {}).values()), np.zeros(0)).shape
            print(f"  {label:<7} {name:<32} median {statistics.median(samples):7.2f} ms  (cap {cr.CAP_MS:.1f})  "
                  f"outlet 0 shape {shape}  samples [{'  '.join(f'{v:6.2f}' for v in samples)}]", flush=True)


if __name__ == "__main__":
    sys.exit(main())
