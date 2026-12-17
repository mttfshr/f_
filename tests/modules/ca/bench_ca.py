"""
bench_ca.py -- tier-2: f_ca's step, half and view codeboxes on the GPU against the mirror (tasks T004, T005).

A pass job keeps its Params fixed, so a moving clock is driven by jobs, one stage each, the output fed back.
Life compares exactly. Ising's acceptance test compares a random number with exp(), which the GPU may round
differently, so it allows a few cells.

Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh -q tests/modules/ca/bench_ca.py
"""
GROUP = "regression"
ORDER = 199

import sys

import numpy as np

import benchclient as bc
from harness import check, note, run
from paths import REPO

from ca_mirror import FOREST, HALF, ISING, STEP, VIEW, half, new_state, size, step, view

SRC = REPO / "src" / "f_ca"
CODE = {k: SRC / f"codebox_{k}.gen" for k in ("step", "half", "view")}
BANG = np.zeros((512, 512, 4), np.float32)      # stand-in for the `r draw` bang inlet


def one(stage, state, params, tex=None, dim=None, all_outputs=False):
    inputs = [BANG, state] + ([] if stage == "view" else [BANG if tex is None else tex])
    if dim is None:
        dim = (state.shape[1], state.shape[0])     # the grid stages run at one texel per cell
    out, r = bc.run_pass(CODE[stage].read_text(), inputs, dim=dim, params=params, timeout_ms=60000,
                         all_outputs=all_outputs)
    for e in r["errors"]:
        print(f"      error text: {e}")
    assert r["status"] == "ok" and out is not None, f"{stage}: {r['status']} ({r['job_dir']})"
    return out


def gpu_step(state, tex=None, **kw):
    return one("step", state, {**STEP, **kw}, tex=tex)


def gpu_half(state, tex=None, **kw):
    return one("half", state, {**HALF, **{k: v for k, v in kw.items() if k in HALF}}, tex=tex)


def diff_step(state, tex=None, **kw):
    return float(np.abs(gpu_step(state, tex, **kw) - step(state, tex, **kw)).max())


def used_state(seed, n=256, rows=256, tag=3):
    """A running state: random cells and trails in an n x rows grid, the reset already applied."""
    rng = np.random.default_rng(seed)
    s = new_state(n, rows)
    s[..., 0] = rng.integers(0, 2, (rows, n))
    s[..., 1] = np.where(s[..., 0] > 0, 1 + 4096 * rng.integers(1, 40, (rows, n)),    # since + 4096 x held
                         rng.integers(0, 40, (rows, n)))
    s[..., 3] = tag
    return s


def test_compiles_and_seeds():
    check("fresh state: GPU vs mirror", diff_step(new_state()), 0)
    for num in (2, 200000):
        check(f"reset {num}: GPU vs mirror", diff_step(used_state(1), reset_num=num, density=0.1), 0)


def test_life_rules():
    for rule in range(5):
        for edge_off in (0, 1):
            check(f"rule {rule}, edge_off {edge_off}: GPU vs mirror",
                  diff_step(used_state(2 + rule), rule_sel=rule, tick=1, edge_off=edge_off, knob_a=0.8), 0)


def test_sizes():
    for n, w, h in ((3, 256, 256), (64, 640, 360), (100, 1920, 1080), (512, 512, 512), (1920, 1920, 1080)):
        kw = dict(cells=n, width=w, height=h)
        rows = size({**STEP, **kw})[1]
        check(f"{n} cells at {w}x{h}: GPU vs mirror",
              diff_step(used_state(3, n, rows), tick=1, knob_a=0.5, **kw), 0)


def test_texture():
    tex = np.random.default_rng(9).random((360, 640, 4)).astype(np.float32)
    kw = dict(cells=128, width=640, height=360, seed_sel=1, src_seed=1)
    check("texture seed: GPU vs mirror", diff_step(used_state(4, 128, 72), tex, reset_num=2, **kw), 0)


def test_life_many_steps():
    g = m = step(new_state())
    wrong = 0
    for t in range(1, 101):
        kw = dict(rule_sel=(0, 2, 4)[t // 34 % 3], tick=t, knob_a=0.3)
        g = gpu_half(gpu_step(g, **kw), **kw)
        m = half(step(m, **kw), **kw)
        wrong += int((g != m).any())
    check("steps that differ of 100, rule changed twice", wrong, 0)


def test_ising():
    for temp, b, edge_off in ((0.2, 0.5, 0), (2.269, 0.5, 0), (2.269, 0.8, 1), (5.0, 0.3, 0)):
        kw = dict(rule_sel=ISING, knob_a=temp / 5, knob_b=b, edge_off=edge_off, tick=1)
        s = used_state(5)
        g, m = gpu_step(s, **kw), step(s, **kw)
        check(f"T {temp} b {b}: first color, cells that differ", int((g[..., 0] != m[..., 0]).sum()), 4)
        check("  owed flag and channels B, A", float(np.abs(g[..., 2:] - m[..., 2:]).max()), 0)
        gh, mh = gpu_half(m, **kw), half(m, **kw)
        check("  second color, cells that differ", int((gh[..., 0] != mh[..., 0]).sum()), 4)
        check("  trail on the unchanged cells", float(np.abs(gh[..., 1] - mh[..., 1])[gh[..., 0] == mh[..., 0]]
                                                      .max()), 1e-6)


def forest_state(seed):
    s = used_state(seed)
    s[..., 0] = np.random.default_rng(seed).integers(0, 3, (256, 256)) / 2
    return s


def test_forest():
    for a, b, edge_off in ((0.0, 0.5, 0), (0.8, 1.0, 1)):
        kw = dict(rule_sel=FOREST, knob_a=a, knob_b=b, edge_off=edge_off, tick=1)
        check(f"forest a {a} b {b} edge_off {edge_off}: GPU vs mirror", diff_step(forest_state(9), **kw), 0)
    check("forest seed: GPU vs mirror", diff_step(used_state(9), rule_sel=FOREST, reset_num=2), 0)
    g = m = step(new_state(), rule_sel=FOREST)
    wrong = 0
    for t in range(1, 101):
        kw = dict(rule_sel=FOREST, tick=t, knob_a=0.5, knob_b=1.0)
        g = gpu_half(gpu_step(g, **kw), **kw)
        m = half(step(m, **kw), **kw)
        wrong += int((g != m).any())
    check("forest, steps that differ of 100", wrong, 0)
    for got, want in zip(one("view", forest_state(9), VIEW, dim=(256, 256), all_outputs=True),
                         view(forest_state(9))):
        check("forest view: GPU vs mirror", float(np.abs(got - want).max()), 1e-6)


def test_state_survives_the_loop():
    out, r = bc.run_temporal(CODE["step"].read_text(), [BANG, new_state(), BANG], steps=[1, 5], feedback=(1, 2),
                             dim=(256, 256),
                             params={**STEP, "tick": 7})
    assert r["status"] == "ok", r["errors"]
    want = step(new_state(), tick=7)
    check("step 1 seeds", float(np.abs(out[1][0] - want).max()), 0)
    check("step 5 is unchanged (channels survive the loop)", float(np.abs(out[5][0] - want).max()), 0)


def test_view():
    for kw in (dict(), dict(cells=64, width=640, height=360), dict(cells=512, width=512, height=512),
               dict(cells=4, width=4, height=600), dict(cells=1920, width=1920, height=1080), dict(bypass_gate=1),
               dict(decay_amt=0.4, trail_keep=1.0), dict(decay_amt=1.0, trail_keep=0.0)):
        p = {**VIEW, **kw}
        st = used_state(6, *size(p))
        outs = one("view", st, p, dim=(p["width"], p["height"]), all_outputs=True)
        for k, (got, want) in enumerate(zip(outs, view(st, **p))):
            check(f"view {kw} out{k + 1}: GPU vs mirror", float(np.abs(got - want).max()), 1e-4)    # pow()


def test_cost():
    """Constitution 7: 2 ms at 1080p. The grid stages run at the grid's size, the view at the render's."""
    frame = dict(width=1920, height=1080)

    def cost(label, stage, state, params, dim):
        inputs = [np.zeros((dim[1], dim[0], 4), np.float32), state] + ([] if stage == "view" else [BANG])
        r = bc.measure(CODE[stage].read_text(), inputs, dim=dim, chain=8, params=params)
        check(f"{label}: status ok", 0 if r["status"] == "ok" else 1, 0)
        key = "ms_per_pass" if r["gpu_bound"] else "ms_per_pass_upper_bound"
        note(f"{label} {dim[0]}x{dim[1]} {key}", r[key])
        return r[key]

    for cells, name in ((256, "256 cells"), (1920, "one cell per pixel")):
        grid = dict(cells=cells, **frame)
        n, rows = size(grid)
        st = used_state(8, n, rows)
        owed = st.copy()
        owed[..., 2] = 3
        view_ms = cost(f"{name}, view", "view", st, {**VIEW, **grid, "decay_amt": 0.4}, (1920, 1080))
        half_ms = cost(f"{name}, half Ising", "half", owed, {**HALF, **grid, "knob_a": 0.45, "tick": 1}, (n, rows))
        for rule, label in ((0, "Life"), (ISING, "Ising"), (FOREST, "forest")):
            step_ms = cost(f"{name}, step {label}", "step", st,
                           {**STEP, **grid, "rule_sel": rule, "knob_a": 0.45, "tick": 1}, (n, rows))
            note(f"{name}, {label}: step + half + view ms (hold copy not included)", step_ms + half_ms + view_ms)


if __name__ == "__main__":
    bc.require_bench()
    sys.exit(run(globals()))
