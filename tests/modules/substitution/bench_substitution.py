"""
bench_substitution.py -- tier-2: src/f_substitution/codebox_substitution.gen on the GPU against the mirror
(tasks T005, T006).

Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh -q tests/modules/substitution/bench_substitution.py
"""
GROUP = "regression"
ORDER = 197

import sys

import numpy as np

import benchclient as bc
from harness import check, note, run
from paths import REPO

from substitution_mirror import DEFAULTS, substitution

CODEBOX = REPO / "src" / "f_substitution" / "codebox_substitution.gen"
TOL = 1e-5


def diff(w=64, h=64, **params):
    """Run the codebox with every Param pinned; returns the largest difference from the mirror."""
    p = {**DEFAULTS, "width": w, "height": h, **params}
    out, r = bc.run_pass(CODEBOX.read_text(), [np.zeros((h, w, 4), np.float32)], params=p)
    for e in r["errors"]:
        print(f"      error text: {e}")
    if r["status"] != "ok" or out is None:
        return 1.0
    return float(np.abs(out - substitution(**p)).max())


def test_compiles_and_draws():
    check("default: GPU vs mirror", diff(), TOL)


def test_every_rule_and_start():
    worst = max(diff(sub_rule=r, start_sym=s) for r in range(256) for s in (0, 1))
    check("512 rule and start pairs: GPU vs mirror", worst, TOL)


def test_levels_and_time():
    for kw in (dict(sub_levels=9, cells=512, w=512, h=512), dict(level_step=37, time_step=1234),
               dict(sub_rule=7, time_step=2 ** 20 - 1), dict(sub_rule=0, time_step=5)):
        check(f"{kw}: GPU vs mirror", diff(**kw), TOL)


def test_render_size():
    for w, h in [(256, 256), (640, 360)]:
        check(f"{w}x{h}: GPU vs mirror", diff(w, h, sub_rule=7), TOL)


def test_bypass():
    check("bypass: GPU vs mirror (black)", diff(bypass_gate=1), 0)


def test_cost():
    """Constitution 7: 2 ms at 1080p. Nine levels and a moving clock is the worst case."""
    p = {**DEFAULTS, "width": 1920, "height": 1080, "sub_levels": 9, "level_step": 37, "time_step": 999}
    r = bc.measure(CODEBOX.read_text(), [np.zeros((1080, 1920, 4), np.float32)], chain=8, params=p)
    check("status ok", 0 if r["status"] == "ok" else 1, 0)
    key = "ms_per_pass" if r["gpu_bound"] else "ms_per_pass_upper_bound"
    note(f"1080p {key}", r[key])


if __name__ == "__main__":
    bc.require_bench()
    sys.exit(run(globals()))
