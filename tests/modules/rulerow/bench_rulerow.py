"""
bench_rulerow.py -- tier-2: f_rulerow's step and view codeboxes on the GPU against the mirror (tasks T003, T004).

A pass job keeps its Params fixed, so a moving clock is driven by one job per row, the output fed back.

Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh -q tests/modules/rulerow/bench_rulerow.py
"""
GROUP = "regression"
ORDER = 198

import sys

import numpy as np

import benchclient as bc
from harness import check, note, run
from paths import REPO

from rulerow_mirror import STEP, VIEW, new_state, seed_bits, step, view

SRC = REPO / "src" / "f_rulerow"
STEP_CODE = SRC / "codebox_step.gen"
VIEW_CODE = SRC / "codebox_view.gen"
BANG = np.zeros((512, 512, 4), np.float32)      # stand-in for the `r draw` bang inlet


def one(code, state, params, dim=None):
    out, r = bc.run_pass(code.read_text(), [BANG, state], dim=dim, params=params, timeout_ms=30000)
    for e in r["errors"]:
        print(f"      error text: {e}")
    assert r["status"] == "ok" and out is not None, f"{code.name}: {r['status']} ({r['job_dir']})"
    return out


def gpu_step(state, **kw):
    return one(STEP_CODE, state, {**STEP, **kw})


def diff_step(state, **kw):
    return float(np.abs(gpu_step(state, **kw) - step(state, **kw)).max())


def used_state(seed, n=256, tag=3):
    """A running state: a random newest row, a few older rows, counts already applied."""
    rng = np.random.default_rng(seed)
    s = new_state()
    s[-8:, :n, 0] = rng.integers(0, 2, (8, n))
    s[..., 3] = tag
    return s


def test_compiles_and_seeds():
    check("fresh state: GPU vs mirror", diff_step(new_state()), 0)


def test_every_rule_one_step():
    for edge_off in (0, 1):
        s = used_state(1 + edge_off, 255)
        worst = max(diff_step(s, row_rule=r, cells=255, tick=1, edge_off=edge_off) for r in range(256))
        check(f"256 rules, edge_off {edge_off}: GPU vs mirror", worst, 0)


def test_widths():
    for n in (1, 2, 64, 512):
        check(f"cells {n}: GPU vs mirror", diff_step(used_state(3, n), cells=n, tick=1), 0)


def test_many_steps():
    g = m = step(new_state())
    wrong = 0
    for t in range(1, 301):
        rule = (30, 110, 90)[t // 100 % 3]
        g = gpu_step(g, row_rule=rule, tick=t)
        m = step(m, row_rule=rule, tick=t)
        wrong += int((g != m).any())
    check("steps that differ of 300, rule changed twice", wrong, 0)


def test_reset_and_spark():
    s = used_state(4)
    check("held tick: copy", diff_step(s), 0)
    check("spark", diff_step(s, spark_num=1), 0)
    lit = used_state(4)
    lit[-1, :256, 0] = 1
    check("spark on a solid white row", diff_step(lit, spark_num=1), 0)
    check("spark and step in one frame", diff_step(s, spark_num=1, tick=1), 0)
    check("reset, one cell", diff_step(s, reset_num=2), 0)
    for num in (2, 3, 200000):
        check(f"reset {num}, random seed", diff_step(s, reset_num=num, seed_sel=1, cells=512), 0)


def test_state_survives_the_loop():
    out, r = bc.run_temporal(STEP_CODE.read_text(), [BANG, new_state()], steps=[1, 5], feedback=(1, 2),
                             params={**STEP, "tick": 7, "spark_num": 2})
    assert r["status"] == "ok", r["errors"]
    want = step(new_state(), tick=7, spark_num=2)
    check("step 1 seeds", float(np.abs(out[1][0] - want).max()), 0)
    check("step 5 is unchanged (channels survive the loop)", float(np.abs(out[5][0] - want).max()), 0)
    s = used_state(5)
    out, r = bc.run_temporal(STEP_CODE.read_text(), [BANG, s], steps=[5], feedback=(1, 2),
                             params={**STEP, "tick": 1})
    assert r["status"] == "ok", r["errors"]
    check("a changed tick steps once over 5 frames", float(np.abs(out[5][0] - step(s, tick=1)).max()), 0)


def test_view():
    s = used_state(6)
    s[..., 0] = np.random.default_rng(7).integers(0, 2, (512, 512))
    for kw in (dict(), dict(cells=64, width=640, height=360), dict(cells=512, width=256, height=256),
               dict(cells=4, width=4, height=600), dict(bypass_gate=1)):
        p = {**VIEW, **kw}
        out = one(VIEW_CODE, s, p, dim=(p["width"], p["height"]))
        check(f"view {kw}: GPU vs mirror", float(np.abs(out - view(s, **p)).max()), 0)


def test_cost():
    """Constitution 7: 2 ms at 1080p. The step runs at its fixed size, the view at 1080p."""
    total = 0.0
    for code, dim, params in ((STEP_CODE, (512, 512), {**STEP, "tick": 1}),
                              (VIEW_CODE, (1920, 1080), {**VIEW, "width": 1920, "height": 1080})):
        inputs = [np.zeros((dim[1], dim[0], 4), np.float32), used_state(8)]
        r = bc.measure(code.read_text(), inputs, dim=dim, chain=8, params=params)
        check(f"{code.name}: status ok", 0 if r["status"] == "ok" else 1, 0)
        key = "ms_per_pass" if r["gpu_bound"] else "ms_per_pass_upper_bound"
        total += r[key]
        note(f"{code.name} {dim[0]}x{dim[1]} {key}", r[key])
    note("step + view ms (the hold copy not included)", total)


if __name__ == "__main__":
    bc.require_bench()
    sys.exit(run(globals()))
