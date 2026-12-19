"""
bench_rivalry.py -- tier-2: f_rivalry's seed, step and view codeboxes on the GPU against the mirror (tasks T004, T005).

A pass job keeps its Params fixed, so a moving clock is driven by jobs, one stage each, the output fed back (bench-test-authoring 1).
Every Param is pinned in every job from one base dict (bench-test-authoring 2). The harness carries at most 4 inputs,
which is why the reset is its own stage (seed) and the step has only the bang, the state and the two pictures.
Tolerances, from the first run (2026-12-17, `tests/logs/20261217-222303-bench.log`): the hash is integer arithmetic and
exact, but the seed scales it by a float32 division and a multiply, so it differs by one rounding step (3e-8): 1e-7. The
step differed by at most 6e-8 over all dials, 1.4e-6 after 40 steps and in no winner: 1e-6 and 1e-5. The view uses sin()
and a hand bilinear: 2e-4, except one cell per pixel, where norm.x times 1920 loses precision (3.4e-4 measured): 5e-4.

Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh -q tests/modules/rivalry/bench_rivalry.py
"""
GROUP = "regression"
ORDER = 200

import sys

import numpy as np

import benchclient as bc
from harness import check, note, run
from paths import REPO

from rivalry_mirror import DEFAULT, new_state, seed, step, step_stage, view

SRC = REPO / "src" / "f_rivalry"
CODE = {k: SRC / f"codebox_{k}.gen" for k in ("seed", "step", "view")}
BANG = np.zeros((512, 512, 4), np.float32)      # stand-in for the `r draw` bang inlet
F = np.float32

STEP = dict(p_rivalry=DEFAULT["rivalry"], p_adapt=DEFAULT["adapt"], p_coupling=DEFAULT["coupling"],
            p_noise=DEFAULT["noise"], p_balance=0.0, cells=256, stage_k=0, n_steps=1, tick_base=0, reset_num=1,
            src_a=0, src_b=0, width=256, height=256, freq_mode=0)
SEED = dict(cells=256, reset_num=1, width=256, height=256, freq_mode=0)
VIEW = dict(cells=256, p_soft=0.3, src_a=0, src_b=0, phase=0.0, grat_freq=12.0, width=256, height=256, bypass_gate=0)
DIALS = {"p_rivalry": "rivalry", "p_adapt": "adapt", "p_coupling": "coupling", "p_noise": "noise", "p_balance": "balance"}


def flat(rgb, size=(64, 64)):
    """A uniform picture."""
    a = np.ones((size[1], size[0], 4), F)
    a[..., :3] = F(rgb)
    return a


def luma(rgb):
    return F(0.299) * F(rgb[0]) + F(0.587) * F(rgb[1]) + F(0.114) * F(rgb[2])


def grid(n, w, h):
    rows = min(max((n * h + w - 1) // w, 1), h)
    return min(max(n, 1), w), rows


def state(seed_, n=256, rows=256):
    """A running state: dominance and adaptation spread over 0 .. 1."""
    rng = np.random.default_rng(seed_)
    return rng.random((rows, n, 4)).astype(F)


def one(stage, st, params, pics=None, tag=None, dim=None, all_outputs=False):
    pics = pics or [BANG, BANG]
    if stage == "seed":
        inputs = [BANG, st, tag if tag is not None else BANG]
    else:
        inputs = [BANG, st] + pics
    if dim is None:
        dim = (st.shape[1], st.shape[0])           # the grid stages run at one texel per cell
    out, r = bc.run_pass(CODE[stage].read_text(), inputs, dim=dim, params=params, timeout_ms=60000,
                         all_outputs=all_outputs)
    for e in r["errors"]:
        print(f"      error text: {e}")
    assert r["status"] == "ok" and out is not None, f"{stage}: {r['status']} ({r['job_dir']})"
    return out


def mirror_args(p, pics):
    """Mirror arguments from the GPU Params and the patched pictures."""
    kw = {m: p[g] for g, m in DIALS.items()}
    ia = np.full((grid(p["cells"], p["width"], p["height"])[1], grid(p["cells"], p["width"], p["height"])[0]),
                 luma(pics[0][0, 0, :3]) if p["src_a"] else F(1), F)
    ib = np.full_like(ia, luma(pics[1][0, 0, :3]) if p["src_b"] else F(1))
    return kw, ia, ib


def gpu_step(st, tick, num=1, pics=None, **kw):
    p = {**STEP, **kw, "tick_base": tick, "reset_num": num}
    return one("step", st, p, pics=pics)


def diff_step(st, pics=None, **kw):
    p = {**STEP, **kw}
    pcs = pics or [flat((0.5, 0.5, 0.5)), flat((0.5, 0.5, 0.5))]
    dials, ia, ib = mirror_args(p, pcs)
    want = step_stage(st, p["stage_k"], p["n_steps"], p["tick_base"], p["reset_num"], ia, ib, **dials)
    return float(np.abs(one("step", st, p, pics=pcs) - want).max())


def test_seed():
    st = state(1)
    for num, tag, label in ((1, 0, "fresh texture"), (2, 3, "stale tag"), (200000, 4, "large reset count"),
                            (2, 4, "tag current")):
        g, gt = one("seed", st, {**SEED, "reset_num": num}, tag=np.full((256, 256, 4), F(tag)), all_outputs=True)[:2]
        want, want_tag = seed(st, tag, num)
        check(f"seed {label}: state GPU vs mirror", float(np.abs(g - want).max()), 1e-7)    # float32 division and multiply
        check(f"seed {label}: tag out2 is count + 2", float(np.abs(gt[..., 0] - want_tag).max()), 0)


def test_seed_sizes():
    for n, w, h in ((3, 256, 256), (64, 640, 360), (100, 1920, 1080), (512, 512, 512)):
        gn, rows = grid(n, w, h)
        st = state(2, gn, rows)
        g = one("seed", st, {**SEED, "cells": n, "width": w, "height": h, "reset_num": 2},
                tag=np.zeros((rows, gn, 4), F), all_outputs=True)[0]
        check(f"seed {n} cells at {w}x{h}: GPU vs mirror", float(np.abs(g - seed(st, 0, 2)[0]).max()), 1e-7)


def test_step_dials():
    st = state(3)
    for kw in (dict(), dict(p_rivalry=0.0), dict(p_rivalry=1.0, p_adapt=1.0), dict(p_coupling=0.0), dict(p_coupling=1.0),
               dict(p_noise=0.0), dict(p_noise=1.0), dict(p_balance=-1.0), dict(p_balance=1.0), dict(p_adapt=0.0)):
        check(f"step {kw}: GPU vs mirror", diff_step(st, tick_base=11, **kw), 1e-6)    # exp(), float32 sums; measured 6e-8


def test_step_stages():
    st = state(4)
    for k, n_steps in ((0, 1), (0, 4), (3, 4), (3, 3), (2, 0), (1, 2)):
        check(f"stage_k {k}, n_steps {n_steps}: GPU vs mirror", diff_step(st, stage_k=k, n_steps=n_steps, tick_base=1000),
              1e-6)
    check("tick_base past 4091 (hash second term): GPU vs mirror", diff_step(st, tick_base=1048000), 1e-6)
    check("reset count 200000 (hash num): GPU vs mirror", diff_step(st, tick_base=5, reset_num=200000), 1e-6)


def test_step_pictures():
    st = state(5)
    a, b = flat((0.9, 0.2, 0.1)), flat((0.1, 0.4, 0.9))
    for src_a, src_b in ((1, 0), (0, 1), (1, 1)):
        check(f"patched pictures {src_a}{src_b}: GPU vs mirror",
              diff_step(st, pics=[a, b], src_a=src_a, src_b=src_b, tick_base=3), 1e-6)
    check("an unpatched picture ignores whatever is in its inlet",
          float(np.abs(one("step", st, {**STEP, "tick_base": 3}, pics=[a, b])
                       - one("step", st, {**STEP, "tick_base": 3}, pics=[b, a])).max()), 0)


def test_step_sizes():
    for n, w, h in ((3, 256, 256), (64, 640, 360), (100, 1920, 1080), (512, 512, 512)):
        gn, rows = grid(n, w, h)
        check(f"{n} cells at {w}x{h}: GPU vs mirror", diff_step(state(6, gn, rows), cells=n, width=w, height=h,
                                                                tick_base=2), 1e-6)


def test_many_steps():
    """Forty chained single-step jobs, one stage each, the output fed back; the mirror runs the same steps."""
    g = m = new_state()
    for t in range(1, 41):
        g = gpu_step(g, t)
        m = step(m, t)
    check("40 steps, GPU vs mirror (max difference over the grid)", float(np.abs(g - m).max()), 1e-5)
    check("40 steps: share of cells whose winner differs", float(((g[..., 0] > g[..., 1]) != (m[..., 0] > m[..., 1])).mean()),
          0.0005)


def test_state_survives_the_loop():
    out, r = bc.run_temporal(CODE["step"].read_text(), [BANG, new_state(), BANG, BANG], steps=[1, 3], feedback=(1, 2),
                             dim=(256, 256), params={**STEP, "tick_base": 9})
    assert r["status"] == "ok", r["errors"]
    want = new_state()
    marks = {}
    for i in range(1, 4):
        want = step(want, 9)
        marks[i] = want
    check("loop step 1 is one step", float(np.abs(out[1][0] - marks[1]).max()), 1e-6)
    check("loop step 3 is three steps (all four channels survive the loop)", float(np.abs(out[3][0] - marks[3]).max()), 1e-5)


def test_view():
    a, b = flat((0.9, 0.2, 0.1), (32, 32)), flat((0.1, 0.4, 0.9), (32, 32))
    for kw in (dict(), dict(cells=64, width=640, height=360), dict(cells=512, width=512, height=512),
               dict(cells=4, width=4, height=600), dict(cells=1920, width=1920, height=1080), dict(bypass_gate=1),
               dict(p_soft=0.0), dict(p_soft=1.0), dict(phase=0.37, grat_freq=20.0), dict(src_a=1), dict(src_b=1),
               dict(src_a=1, src_b=1)):
        p = {**VIEW, **kw}
        st = state(7, *grid(p["cells"], p["width"], p["height"]))
        st[..., :2] *= F(0.4)                  # dominance within the soft range, so the mix is not saturated
        outs = one("view", st, p, pics=[a, b], dim=(p["width"], p["height"]), all_outputs=True)
        want = view(st, p["width"], p["height"], soft=p["p_soft"], pic_a=a_big(a, p) if p["src_a"] else None,
                    pic_b=a_big(b, p) if p["src_b"] else None, phase=p["phase"], freq=p["grat_freq"], bypass=p["bypass_gate"])
        for k, (got, w) in enumerate(zip(outs, want)):
            check(f"view {kw} out{k + 1}: GPU vs mirror", float(np.abs(got - w).max()),
                  5e-4 if p["cells"] == 1920 else 2e-4)    # sin(); norm.x x 1920 loses precision


def a_big(pic, p):
    """A uniform picture at the render size, which is what `sample` returns for a uniform one."""
    return np.broadcast_to(pic[:1, :1], (p["height"], p["width"], 4)).copy()


def test_cost():
    """Constitution 7: 2 ms at 1080p. The grid stages run at the grid's size, the view at the render's."""
    frame = dict(width=1920, height=1080)

    def cost(label, stage, st, params, dim):
        inputs = [np.zeros((dim[1], dim[0], 4), np.float32), st] + ([BANG] if stage == "seed" else [BANG, BANG])
        r = bc.measure(CODE[stage].read_text(), inputs, dim=dim, chain=8, params=params)
        check(f"{label}: status ok", 0 if r["status"] == "ok" else 1, 0)
        key = "ms_per_pass" if r["gpu_bound"] else "ms_per_pass_upper_bound"
        note(f"{label} {dim[0]}x{dim[1]} {key}", r[key])
        return r[key]

    for cells in (256, 512):
        g = dict(cells=cells, **frame)
        n, rows = grid(cells, 1920, 1080)
        st = state(8, n, rows)
        view_ms = cost(f"{cells} cells, view", "view", st, {**VIEW, **g, "src_a": 1, "src_b": 1}, (1920, 1080))
        seed_ms = cost(f"{cells} cells, seed", "seed", st, {**SEED, **g}, (n, rows))
        step_ms = cost(f"{cells} cells, step", "step", st, {**STEP, **g, "src_a": 1, "src_b": 1}, (n, rows))
        note(f"{cells} cells: 1 step + seed + view ms (hold copies not included)", step_ms + seed_ms + view_ms)
        note(f"{cells} cells: 4 steps + seed + view ms (hold copies not included)", 4 * step_ms + seed_ms + view_ms)
        # the two pass stages of the module (hold and htag) are plain copies at the grid size
        r = bc.measure("out1 = in1;", [st], dim=(n, rows), chain=8, params={})
        check(f"{cells} cells, hold copy: status ok", 0 if r["status"] == "ok" else 1, 0)
        copy_ms = r["ms_per_pass"] if r["gpu_bound"] else r["ms_per_pass_upper_bound"]
        note(f"{cells} cells, hold copy {n}x{rows}", copy_ms)
        for k in (1, 2):
            note(f"{cells} cells: whole chain at {k} step(s) per frame (idle stages not rendered) ms",
                 k * step_ms + seed_ms + view_ms + 2 * copy_ms)
        note(f"{cells} cells: whole chain, 4 steps + seed + view + 2 copies ms (sum of the measured stages)",
             4 * step_ms + seed_ms + view_ms + 2 * copy_ms)


if __name__ == "__main__":
    bc.require_bench()
    sys.exit(run(globals()))
