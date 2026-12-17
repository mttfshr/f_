"""
bench_sandpile.py -- tier-2: f_sandpile's maps, step and view codeboxes on the GPU against the mirror (tasks T004, T005).

A pass job keeps its Params fixed, so a moving clock is driven by jobs, one pass each, the output fed back.
Everything is whole numbers, so steps compare exactly.

Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh -q tests/modules/sandpile/bench_sandpile.py
"""
GROUP = "regression"
ORDER = 199

import sys

import numpy as np

import benchclient as bc
from harness import check, note, run
from paths import REPO

from sandpile_mirror import (MAPS_A, MAPS_B, STAGES, STEP, VIEW, frame, maps_a, maps_b, new_state, no_maps, size,
                             step, view)

SRC = REPO / "src" / "f_sandpile"
CODE = {k: SRC / f"codebox_{k}.gen" for k in ("maps_a", "maps_b", "step", "view")}
BANG = np.zeros((512, 512, 4), np.float32)      # stand-in for the `r draw` bang inlet


def one(stage, inputs, params, dim, all_outputs=False):
    out, r = bc.run_pass(CODE[stage].read_text(), inputs, dim=dim, params=params, timeout_ms=60000,
                         all_outputs=all_outputs)
    for e in r["errors"]:
        print(f"      error text: {e}")
    assert r["status"] == "ok" and out is not None, f"{stage}: {r['status']} ({r['job_dir']})"
    return out


def dim_of(a):
    return (a.shape[1], a.shape[0])             # the grid stages run at one texel per cell


def gpu_step(state, maps=None, **kw):
    if maps is None:
        maps = no_maps(*dim_of(state))
    return one("step", [BANG, state, maps], {**STEP, **kw}, dim_of(state))


def diff_step(state, maps=None, **kw):
    return float(np.abs(gpu_step(state, maps, **kw) - step(state, maps, **kw)).max())


def used_state(seed, n=256, rows=256, clock=0, num=1, top=12, k=None):
    """A running state: random grains, ages and (with k None) lump sizes, the reset already applied."""
    rng = np.random.default_rng(seed)
    s = new_state(n, rows)
    s[..., 0] = rng.integers(0, top, (rows, n))
    s[..., 1] = rng.integers(0, 40, (rows, n)) + 4096 * (rng.integers(0, 3, (rows, n)) if k is None else k - 1)
    s[..., 2] = 8 * clock
    s[..., 3] = num + 2
    return s


def random_maps(seed, n=256, rows=256):
    """Every part of the maps in play: weights, lump sizes, a mask, wind of both signs."""
    rng = np.random.default_rng(seed)
    m = new_state(n, rows)
    m[..., 0] = rng.random((rows, n))
    m[..., 1] = rng.integers(1, 4, (rows, n)) + 8 * (rng.random((rows, n)) < 0.8)
    m[..., 2:] = rng.integers(-1024, 1025, (rows, n, 2)) / 1024
    return m


def picture(seed, w=640, h=360):
    t = np.random.default_rng(seed).random((h, w, 4)).astype(np.float32)
    t[: h // 2, :, 2] = 0.5                     # half reads as a real vecfield
    return t


def test_maps():
    kw = dict(cells=128, width=640, height=360)
    rain, thr = picture(1), picture(2)
    for extra in (dict(), dict(src_map=1, src_thr=1, depth_amt=1.0), dict(src_thr=1, depth_amt=0.3)):
        p = {**MAPS_A, **kw, **extra}
        got = one("maps_a", [BANG, rain, thr], p, (128, 72))
        check(f"maps_a {extra}: GPU vs mirror", float(np.abs(got - maps_a(rain, thr, **p)).max()), 1e-6)
    a = maps_a(rain, thr, **{**MAPS_A, **kw, "src_map": 1, "src_thr": 1})
    mask, wind = picture(3), picture(4)
    for extra in (dict(), dict(src_mask=1), dict(src_wind=1), dict(src_wind=1, wind_amt=0.7),
                  dict(src_wind=1, wind_amt=0.0), dict(src_wind=1, wind_amt=0.5, src_mask=1)):
        p = {**MAPS_B, **kw, **extra}
        got = one("maps_b", [a, mask, wind], p, (128, 72))
        check(f"maps_b {extra}: GPU vs mirror", float(np.abs(got - maps_b(a, mask, wind, **p)).max()), 1e-6)


def test_compiles_and_seeds():
    for start in (0, 1, 2, 3):
        check(f"fresh state, start {start}: GPU vs mirror", diff_step(new_state(), start_sel=start), 0)
        check(f"  with lumps and a mask", diff_step(new_state(), random_maps(1), start_sel=start), 0)
    check("reset 200000: GPU vs mirror", diff_step(used_state(1), reset_num=200000), 0)


def test_one_generation():
    for rain in (0.0, 0.4, 1.0):
        check(f"rain knob {rain}: GPU vs mirror", diff_step(used_state(2, k=1), tick=1, rain_knob=rain), 0)
    check("large piles: GPU vs mirror", diff_step(used_state(3, top=2000000, k=1), tick=1, rain_knob=0.0), 0)
    for sel in (0, 1, 2, 3):
        st = used_state(12, top=8)
        st[..., 1] += np.where(np.arange(256)[None, :] % 2 == 0, 80, 0)     # some cells past their life, some not
        check(f"faded cells start over, start {sel}: GPU vs mirror",
              diff_step(st, random_maps(10), tick=1, decay_amt=1.0, start_sel=sel), 0)
    for amt in (0.0, 0.03, 0.1, 0.4, 0.8, 0.99):
        check(f"spread {amt}: GPU vs mirror", diff_step(used_state(4), tick=1, spread_amt=amt, rain_knob=0.9), 0)
    for leak in (0.0, 0.4, 1.0):
        check(f"lumps, mask, wind, leak {leak}: GPU vs mirror",
              diff_step(used_state(5, top=60), random_maps(2), tick=1, leak_amt=leak, rain_knob=0.8), 0)
    check("large piles with wind and lumps: GPU vs mirror",
          diff_step(used_state(6, top=2000000), random_maps(3), tick=1, leak_amt=0.7), 0)
    check("lump size changes, clock held: GPU vs mirror", diff_step(used_state(7, top=60), random_maps(4)), 0)


def test_owed_passes():
    """Four passes in a row apply min(new - old, 4) generations, across the clock's wrap too."""
    maps = random_maps(5)
    for old, new in ((10, 10), (10, 11), (10, 13), (10, 500), (1048574, 1)):
        g = m = used_state(8, clock=old)
        for _ in range(STAGES):
            kw = dict(tick=new, rain_knob=0.5, leak_amt=0.5)
            g, m = gpu_step(g, maps, **kw), step(m, maps, **kw)
        check(f"clock {old} -> {new}: GPU vs mirror", float(np.abs(g - m).max()), 0)


def test_sizes():
    for n, w, h in ((3, 256, 256), (256, 1920, 1080), (100, 640, 360), (1920, 1920, 1080)):
        kw = dict(cells=n, width=w, height=h)
        rows = size({**STEP, **kw})[1]
        check(f"{n} cells at {w}x{h}: GPU vs mirror",
              diff_step(used_state(9, n, rows), random_maps(6, n, rows), tick=1, rain_knob=0.8, **kw), 0)


def test_many_frames():
    kw = dict(cells=128, width=640, height=360, leak_amt=0.3)
    maps = random_maps(7, 128, 72)
    g = m = step(new_state(128, 72), maps, **kw)
    wrong = 0
    for t in range(1, 26):
        for _ in range(STAGES):
            g = gpu_step(g, maps, tick=4 * t, **kw)
        m = frame(m, maps, tick=4 * t, **kw)
        wrong += int((g != m).any())
    check("frames that differ of 25 (100 generations)", wrong, 0)


def test_state_survives_the_loop():
    maps = no_maps(256, 256)
    out, r = bc.run_temporal(CODE["step"].read_text(), [BANG, new_state(), maps], steps=[1, 5], feedback=(1, 2),
                             dim=(256, 256), params={**STEP, "tick": 7})
    assert r["status"] == "ok", r["errors"]
    want = step(new_state(), tick=7)
    check("pass 1 seeds", float(np.abs(out[1][0] - want).max()), 0)
    check("pass 5 is unchanged (channels survive the loop)", float(np.abs(out[5][0] - want).max()), 0)


def test_view():
    for kw in (dict(), dict(cells=64, width=640, height=360), dict(cells=512, width=512, height=512),
               dict(cells=4, width=4, height=600), dict(cells=1920, width=1920, height=1080), dict(bypass_gate=1),
               dict(trail_keep=1.0), dict(trail_keep=0.0), dict(src_thr=1, depth_amt=1.0),
               dict(decay_amt=0.1), dict(decay_amt=1.0)):
        p = {**VIEW, **kw}
        n, rows = size(p)
        st, maps = used_state(10, n, rows, top=16), random_maps(8, n, rows)
        outs = one("view", [BANG, st, maps], p, (p["width"], p["height"]), all_outputs=True)
        for k, (got, want) in enumerate(zip(outs, view(st, maps, **p))):
            check(f"view {kw} out{k + 1}: GPU vs mirror", float(np.abs(got - want).max()), 1e-4)    # pow()


def test_cost():
    """Constitution 7: 2 ms at 1080p. The grid stages run at the grid's size, the view at the render's."""
    frame_size = dict(width=1920, height=1080)

    def cost(label, stage, inputs, params, dim):
        r = bc.measure(CODE[stage].read_text(), inputs, dim=dim, chain=8, params=params)
        check(f"{label}: status ok", 0 if r["status"] == "ok" else 1, 0)
        key = "ms_per_pass" if r["gpu_bound"] else "ms_per_pass_upper_bound"
        note(f"{label} {dim[0]}x{dim[1]} {key}", r[key])
        return r[key]

    for cells, name in ((256, "256 cells"), (1920, "one cell per pixel")):
        grid = dict(cells=cells, **frame_size)
        n, rows = size(grid)
        st, maps, blank = used_state(11, n, rows), random_maps(9, n, rows), np.zeros((rows, n, 4), np.float32)
        a_ms = cost(f"{name}, maps_a", "maps_a", [blank, picture(5), picture(6)],
                    {**MAPS_A, **grid, "src_map": 1, "src_thr": 1}, (n, rows))
        b_ms = cost(f"{name}, maps_b", "maps_b", [maps, picture(7), picture(8)],
                    {**MAPS_B, **grid, "src_mask": 1, "src_wind": 1, "wind_amt": 0.5}, (n, rows))
        step_ms = cost(f"{name}, step", "step", [blank, st, maps], {**STEP, **grid, "tick": 1, "leak_amt": 0.5}, (n, rows))
        view_ms = cost(f"{name}, view", "view", [np.zeros((1080, 1920, 4), np.float32), st, maps], {**VIEW, **grid},
                       (1920, 1080))
        note(f"{name}: maps + {STAGES} steps + view ms (hold copy not included)",
             a_ms + b_ms + STAGES * step_ms + view_ms)


if __name__ == "__main__":
    bc.require_bench()
    sys.exit(run(globals()))
