"""
bench_jam.py -- f_jam Phase 2 (tasks.md T007 to T009): every codebox under src/f_jam/ run on the GPU through the codebox
bench and diffed against jam_mirror.py, at a wide and a tall frame, then the cost of each stage at 1080p.

Stage jobs:
    half   in1 = the capture, rendered at half its size
    flood  in1 = state at half size (from half, or the previous pass)
    comp   in1 = the capture, in2 = the flooded state at half size; two outlets
    cov    in1 = the center map (comp's second outlet), rendered at 128 x 128
    blur   in1 = cov or the first blur, 128 x 128
    dens   in1 = the second blur, rendered at the frame size

Not covered: the drawing of the discs and the physics (seen live, T010) and the shipped patcher (the contract bench, T012).
Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh -q --slow tests/modules/jam/bench_jam.py
"""
GROUP = "regression"   # tests/bench.sh runs "regression"; see tests/lib/benchdeps.py list --group
ORDER = 56

import functools
import sys

import numpy as np

import benchclient as bc
import jam_mirror as m
import paths as _paths
from gpu_sim import F32, grid
from harness import check, note, run, slow
from test_jam import brute, clumped, layout

SRC = _paths.REPO / "src" / "f_jam"
N = m.DENS
SHAPES = ((180, 320), (320, 180))            # h, w
# The bench keeps a Param's last value between jobs: every job pins every Param its codebox declares.
PINNED = {"half": {}, "flood": {}, "comp": {"shade_amt": 1.0, "bypass_gate": 0}, "cov": {}, "blur": {"spread": 0.05},
          "dens": {"bypass_gate": 0}}
SIZED = ("half", "flood", "comp", "cov", "blur")        # stages that take the render size
WRITTEN = {"jump": "jump = 1;", "vertical": "vertical = 0;"}    # settings the definition writes into its copies of the file


def code(stage, **written):
    src = (SRC / f"codebox_{stage}.gen").read_text()
    for name, value in written.items():
        assert src.count(WRITTEN[name]) == 1, name
        src = src.replace(WRITTEN[name], f"{name} = {value};")
    return src


def params(stage, size, deltas):
    return {**PINNED[stage], **({"fw": size[0], "fh": size[1]} if stage in SIZED else {}), **deltas}


def gpu(stage, *images, size=None, dim=None, all_outputs=False, written={}, **deltas):
    """`size` is the render size (w, h)."""
    out, r = bc.run_pass(code(stage, **written), [np.asarray(i, F32) for i in images], dim=dim, params=params(stage, size, deltas),
                         all_outputs=all_outputs, timeout_ms=30000)
    if r["status"] != "ok" or out is None:
        raise AssertionError(f"{stage}: bench job failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return out


def gray(a):
    return np.stack([a, a, a, np.ones_like(a)], -1).astype(F32)


@functools.lru_cache(None)
def discs(h, w, clump):
    d = clumped(300) if clump and w > h else layout(300, aspect=w / h)["DC"]
    return np.asarray(d, F32)


@functools.lru_cache(None)
def start(h, w, clump=False):
    return m.capture(discs(h, w, clump), h, w)


@functools.lru_cache(None)
def g_map(h, w, clump=False):
    """The center map from the whole chain of real GPU passes."""
    s = gpu("half", start(h, w, clump), size=(w, h), dim=(w // 2, h // 2))
    for j in m.flood_steps(h // 2, w // 2):
        s = gpu("flood", s, size=(w, h), written={"jump": j})
    return gpu("comp", start(h, w, clump), s, size=(w, h), all_outputs=True)[1]


def dist(state):
    h, w = state.shape[:2]
    nx, ny, _, _ = grid(h, w)
    return m.edge_dist(state, nx, ny, w / h)


def test_half():
    for h, w in SHAPES:
        s = start(h, w)
        check(f"{w} x {h}: half size, exact", np.abs(gpu("half", s, size=(w, h), dim=(w // 2, h // 2)) - m.half(s)).max(), 0)


def test_one_flood_pass():
    """Owners can tie, so the distance to the owner's edge is what must agree; 2e-6 is float32 arithmetic at this size."""
    for h, w in SHAPES:
        s = m.half(start(h, w))
        for j in (64, 16, 1):
            g, t = dist(gpu("flood", s, size=(w, h), written={"jump": j})), dist(m.flood_pass(s, j))
            check(f"{w} x {h} jump {j}: pixels filled in one and not the other", ((g > 1e5) != (t > 1e5)).sum(), 0)
            both = (g < 1e5) & (t < 1e5)
            check(f"{w} x {h} jump {j}: distance to the owner's edge", np.abs(g - t)[both].max(), 2e-6)


def test_center_map_against_brute_force():
    """The offline limits (T004): at most 0.1 percent of pixels off by over half a pixel, none by over 2."""
    for h, w, clump in ((180, 320, False), (180, 320, True), (320, 180, False)):
        d = discs(h, w, clump)
        best, who = brute(d, h, w)
        g = g_map(h, w, clump)
        over = (dist(g) - best) * h
        name = f"{w} x {h}{' clumped' if clump else ''}"
        check(f"{name}: pixels off by over half a pixel, share", (over > 0.5).mean(), 1e-3)
        check(f"{name}: worst, pixels", over.max(), 2.0)
        inside = best < 0
        check(f"{name}: center and radius inside discs, exact", np.abs(g[inside][:, :3] - d[who[inside]][:, :3]).max(), 0)


def test_flood_with_no_discs():
    g = gpu("flood", np.zeros((90, 160, 4), F32), size=(320, 180), written={"jump": 8})
    check("stays empty and finite", np.abs(g).max(), 0)


def test_comp():
    for h, w in SHAPES:
        cap = start(h, w)
        low = m.flood(m.half(cap))
        s = m.join(cap, low)
        for shade in (0.0, 1.0):
            pic, cmap = gpu("comp", cap, low, size=(w, h), all_outputs=True, shade_amt=shade)[:2]
            t_pic, t_map = m.comp(s, shade)
            # the soft edge multiplies a float32 distance by the frame height, so rounding grows to about 1e-4
            check(f"{w} x {h} shade {shade}: discs", np.abs(pic - t_pic).max(), 2e-4)
            check(f"{w} x {h} shade {shade}: center map, exact", np.abs(cmap - t_map).max(), 0)
    pic, cmap = gpu("comp", cap, low, size=(w, h), all_outputs=True, bypass_gate=1)[:2]
    check("bypass: black on both", max(np.abs(pic[..., :3]).max(), np.abs(cmap[..., :3]).max()), 0)


def test_density_stages():
    for h, w in SHAPES:
        s, asp = m.solve(start(h, w, True)), w / h
        c = m.cov(s)
        g = gpu("cov", s, size=(w, h), dim=(N, N))[..., 0]
        # a point read that lands on a disc's edge or a texel's edge may round either way: one of 16 reads
        check(f"{w} x {h} cov: worst texel, in reads of 16", np.abs(g - c).max() * 16, 1.001)
        check(f"{w} x {h} cov: texels that differ, share", (np.abs(g - c) > 1e-6).mean(), 5e-3)
        for spread in (0.03, m.SPREAD_MAX):
            a = m.blur(c, spread, asp, 1)
            b = m.blur(a, spread, asp, 0)
            ga = gpu("blur", gray(c), size=(w, h), spread=spread)[..., 0]
            gb = gpu("blur", gray(a), size=(w, h), spread=spread, written={"vertical": 1})[..., 0]
            check(f"{w} x {h} spread {spread}: blur x", np.abs(ga - a).max(), 2e-6)
            check(f"{w} x {h} spread {spread}: blur y", np.abs(gb - b).max(), 2e-6)
            check(f"{w} x {h} spread {spread}: average kept by two GPU passes", abs(float(gb.mean()) - float(c.mean())), 2e-6)
        g = gpu("dens", gray(b), dim=(w, h))[..., 0]
        check(f"{w} x {h} dens", np.abs(g - m.density(s, m.SPREAD_MAX, h, w)).max(), 2e-6)
    check("dens bypass: black", np.abs(gpu("dens", gray(b), dim=(w, h), bypass_gate=1)[..., :3]).max(), 0)


def stage_cost(stage, images, dim, **deltas):
    r = bc.measure(code(stage), [np.asarray(i, F32) for i in images], dim=dim, chain=8, params=params(stage, (1920, 1080), deltas))
    if r.get("gpu_bound"):
        return r["ms_per_pass"], True
    return r.get("ms_per_pass_upper_bound", float("nan")), False


def repeated_flood():
    """The flood codebox with its nine reads repeated `reps` times, each at another jump so nothing can be shared or lifted out."""
    src = code("flood")
    for old, new in (("Param fh(640);", "Param fh(640);\nParam reps(1);"), ("jump = 1;", "jump = 16;"),
                     ("for (j = 0;", "for (rep = 0; rep < reps; rep += 1) {\nhop = mod(jump * (rep + 1), 509) + 1;\nfor (j = 0;"),
                     ("(i - 1) * jump", "(i - 1) * hop"), ("(j - 1) * jump", "(j - 1) * hop"), ("\nout1 =", "}\nout1 =")):
        assert src.count(old) == 1, old
        src = src.replace(old, new)
    return src


@slow
def test_cost_at_1080p():
    """One flood pass is too fast to time alone (its upper bound is the bench's own frame), so its cost is the slope between
    repeat counts. The other stages run once or twice and stay as upper bounds."""
    R, H = (1920, 1080), (960, 540)
    s = m.capture(np.asarray(layout(1000)["DC"], F32), 1080, 1920)
    low = m.half(s)
    src, ms = repeated_flood(), {}
    for reps in (32, 64, 128):
        r = bc.measure(src, [np.asarray(low, F32)], dim=H, chain=8, params={"fw": 1920, "fh": 1080, "reps": reps})
        check(f"{reps} repeats: timed by the GPU (0 = yes)", 0.0 if r.get("gpu_bound") else 1.0, 0)
        ms[reps] = r["ms_per_pass"]
        note(f"flood, {reps} repeats: ms per pass", round(ms[reps], 3))
    lo, hi = (ms[64] - ms[32]) / 32, (ms[128] - ms[64]) / 64
    note("flood: ms per pass from each slope", (round(lo, 4), round(hi, 4)))
    check("the two slopes agree, relative", abs(lo - hi) / hi, 0.25)
    small = gray(np.zeros((N, N), F32))
    passes = len(m.JUMPS)
    total = max(lo, hi) * passes
    note(f"flood, {passes} passes, ms per frame", round(total, 3))
    for stage, images, dim, times in (("half", [s], H, 1), ("comp", [s, low], R, 1), ("cov", [s], (N, N), 1),
                                      ("blur", [small], (N, N), 2), ("dens", [small], R, 1)):
        cost, bound = stage_cost(stage, images, dim)
        total += cost * times
        note(f"{stage} x {times}: ms per pass ({'GPU bound' if bound else 'UPPER BOUND, not resolved'})", round(cost, 3))
    check("GPU chain, ms per frame, against the 5 ms target", total, 5.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
