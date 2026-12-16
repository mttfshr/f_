"""gen_golden.py -- writes golden.json for f_pendulum_lfo's Node check (tasks.md T006). Oracle: tests/modules/pendulum_field/pf_mirror.py (float64 rk4, DT 0.02).

For each start the oracle is run to 1, 10, 500 and 5000 steps. The tolerance of a checkpoint is measured, not chosen: the same start with every
component perturbed by 1e-15 (a rounding-sized change, which is all that can separate a JS engine from this oracle: same scheme, a different libm)
is run alongside, and tol = max(1e-9, 100 x the largest component difference at that step count). A checkpoint whose tol exceeds 1e-3 is past that
start's chaos horizon and is marked `checked: false` (the Node check skips it and says so).

States are stored as sin and cos of each angle (so a run that starts far from the origin compares the same after a shared 2 pi shift) plus the speeds.

Run:  uv run --no-project --with numpy python3 tests/modules/f_pendulum_lfo/gen_golden.py
"""
import json
import os
import sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "pendulum_field"))
import pf_mirror as pm  # noqa: E402

CHECK = (1, 10, 500, 5000)
THETA = lambda e: float(np.arccos(1 - 2 * e))
CASES = [
    ("calm", [THETA(0.2), THETA(0.2), 0.0, 0.0]),
    ("near_threshold", [THETA(0.45), THETA(0.45), 0.0, 0.0]),
    ("default_energy_0p8", [THETA(0.8), THETA(0.8), 0.0, 0.0]),
    ("near_inverted", [THETA(0.98), THETA(0.98), 0.0, 0.0]),
    ("both_zero", [0.0, 0.0, 0.0, 0.0]),
    ("moving", [0.7, -0.4, 1.5, -0.8]),
    ("far_angles_calm", [1000.2, 1000.2, 0.0, 0.0]),     # past the engine's 1000 rad reduction: compared by sin / cos
]
out = {"dt": pm.DT, "check_steps": list(CHECK), "pert": 1e-15, "cases": []}
for name, s0 in CASES:
    y = tuple(np.array([v, v + 1e-15]) for v in s0)      # element 0 the oracle, element 1 the perturbed twin
    cps, k = {}, 0
    for target in CHECK:
        while k < target:
            y = pm.rk4(y, pm.DT)
            k += 1
        a = [float(c[0]) for c in y]
        diff = max(abs(float(c[0] - c[1])) for c in y)
        # sin and cos differences too (a far start compares in these)
        tol = max(1e-9, 100 * diff)
        cps[str(target)] = {"th1": a[0], "th2": a[1], "w1": a[2], "w2": a[3],
                            "s1": float(np.sin(a[0])), "c1": float(np.cos(a[0])), "s2": float(np.sin(a[1])), "c2": float(np.cos(a[1])),
                            "E": float(pm.energy(*a)), "diff": diff, "tol": tol, "checked": bool(tol <= 1e-3)}
    out["cases"].append({"name": name, "start": s0, "checkpoints": cps})
    print("%-20s" % name, "  ".join("%d: diff %.1e%s" % (t, cps[str(t)]["diff"], "" if cps[str(t)]["checked"] else " (past horizon)") for t in CHECK))
with open(os.path.join(HERE, "golden.json"), "w") as f:
    json.dump(out, f, indent=1)
print("wrote golden.json")
