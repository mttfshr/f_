"""
bench_crossover_cost.py -- cost report for f_crossover (T064, NF-001, G16). NOT a gate.

Records ms per pass of one blur stage (src/f_crossover/codebox_blur.gen rendered by stages.py) at 512 x 512 and 1920 x 1080:
ACTIVE (a pass with a wide kernel, 15 taps; and a narrow one) and IDLE (no variance left: a copy), plus the split stage in
Split and EQ mode. Module estimate = n_active * active + n_idle * idle + split, for the default dials (8 / 32 cycles) and
the largest radius (4 / 4... 4 / 5 cycles). Method as bench_dynamics_cost: chain=8, a row is a resolved ms per pass or an
UPPER BOUND at the bench's own per-frame floor.
Run:  tests/bench.sh -q tests/modules/crossover/bench_crossover_cost.py   (Matt's go; Max in the foreground)
"""
GROUP = "record"
ORDER = 166

import importlib.util
import sys

import paths as _paths
import numpy as np

import benchclient as bc
from harness import note, run

_spec = importlib.util.spec_from_file_location("f_crossover_stages", _paths.REPO / "src" / "f_crossover" / "stages.py")
stages = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(stages)
SPLIT = (_paths.REPO / "src" / "f_crossover" / "codebox_split.gen").read_text()
SIZES = [("512 x 512", 512, 512), ("1080p", 1920, 1080)]
rng = np.random.default_rng(1)


def noise(w, h):
    t = rng.random((h, w, 4)).astype(np.float32)
    t[..., 3] = 1.0
    return t


def one(code, inputs, dim, params):
    r = bc.measure(code, inputs, dim=dim, chain=8, params=params)
    if r.get("gpu_bound"):
        return f"{r['ms_per_pass']:.2f} ms (GPU bound)"
    return f"<= {r.get('ms_per_pass_upper_bound', float('nan')):.2f} ms (upper bound)"


def test_cost_report():
    for label, w, h in SIZES:
        src = noise(w, h)
        base = {"width": float(w), "height": float(h), "bypass_gate": 0.0}
        # dials 4 / 5: sigma_hm ~ 0.19 w / 5, sigma_ml ~ 0.19 w / 4: level 1 k0..k4 active, level 2 k0.. active
        wide = dict(base, crossover_low=4.0, crossover_high=5.0)
        for name, code, p in (("level 2, stage 1 (a merged two-pass, up to 37 taps), dials 4 / 5", stages.render_blur(0, 1, 2), wide),
                              ("level 1, stage 0 (narrow, radius up to 18), dials 4 / 5", stages.render_blur(0, 0, 1), wide),
                              ("level 2, stage 2, dials 8 / 32 (idle, a copy)", stages.render_blur(0, 2, 2), dict(base, crossover_low=8.0, crossover_high=32.0))):
            note(f"{label} blur stage {name}", one(code, [src], (w, h), p))
        for mode, mn in ((0.0, "Split"), (1.0, "EQ")):
            p = {"mode": mode, "gain_low": 1.0, "gain_mid": 1.0, "gain_high": 1.0, "bypass_gate": 0.0}
            note(f"{label} split stage {mn}", one(SPLIT, [src, noise(w, h), noise(w, h)], (w, h), p))


if __name__ == "__main__":
    sys.exit(run(globals()))
