"""bench_tf_strain.py -- tier 2 for f_tf_strain: the real codeboxes on the GPU against tf_strain_mirror.py, stage by stage,
and the cost at 1080p (spec NF-001, 2 ms).  Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh -q tests/modules/tf_strain/bench_tf_strain.py"""
GROUP = "regression"
ORDER = 100

import paths as _paths
import sys

import numpy as np

import benchclient as bc
from harness import check, note, run
import tf_strain_mirror as m

F = np.float32
SRC = _paths.REPO / "src" / "f_tf_strain"
H, W = 90, 160                      # not square, so a swapped width and height shows
# Every Param pinned in every job: the bench keeps the last value between jobs.
A = {"size": .02, "width": float(W), "height": float(H), "src_vecfield": 1.}
BH = {"average": .05, "width": float(W), "height": float(H)}
BV = {"average": .05, "height": float(H)}
C = {"gain": .5, "floor_amt": .1, "axis": 0., "bypass_gate": 0.}
TOL_READS = 3e-3                    # differences of sample() reads: 8-bit weights, divided by the reading distance
TOL_SUM = 1e-3                      # 17 stacked sample() reads, relative to the peak
TOL_MATH = 2e-5


def code(i):
    return (SRC / f"codebox_{i}.gen").read_text()


def flow(h=H, w=W):
    y, x = np.mgrid[0:h, 0:w].astype(F)
    x, y = (x + F(.5)) / F(h), (y + F(.5)) / F(h)
    return m.vecfield(.4 * np.sin(5 * x + 3 * y) + .1 * x, .4 * np.cos(4 * x - 6 * y))


def ok(r):
    check("status ok", 0 if r["status"] == "ok" else 1, 0)


def run_a(tex, **kw):
    return bc.run_pass(code("a"), [np.zeros((H, W, 4), F), tex], params={**A, **kw}, all_outputs=True)


def err(a, b):
    return float(np.abs(a - b).max() / max(np.abs(b).max(), 1e-9))


def test_a_matches_mirror():
    tex = flow()
    for kw in ({}, {"size": .002}, {"size": .05}):
        outs, r = run_a(tex, **kw)
        ok(r)
        p = {**A, **kw}
        ref = m.stage_a(tex, p["size"])
        for k in (0, 1):
            check(f"a {kw}: outlet {k}, whole frame with edges", err(outs[k][..., :3], ref[k][..., :3]), TOL_READS)


def test_a_is_zero_when_unconnected():
    for name, tex, flag in (("vs_black with the flag lagging", np.zeros((H, W, 4), F), 1.), ("flag off", flow(), 0.)):
        outs, _ = run_a(tex, src_vecfield=flag)
        check(f"{name}: zero", max(np.abs(o[..., :3]).max() for o in outs[:2]), 0)


def test_b_matches_mirror():
    t = m.stage_a(flow())[0]
    for ax, name, base in ((0, "bh", BH), (1, "bv", BV)):
        for avg in (0., .02, .08):
            out, r = bc.run_pass(code(name), [t], params={**base, "average": avg})
            ok(r)
            check(f"{name} average {avg}", err(out[..., :3], m.stage_b(t, avg, ax)[..., :3]), TOL_SUM)


def test_c_matches_mirror():
    t, f = m.stage_a(flow())
    t = m.stage_b(t, .05, 0)
    for kw in ({}, {"axis": 1.}, {"floor_amt": 0.}, {"gain": 3.}, {"gain": 0.}, {"bypass_gate": 1.}):
        p = {**C, **kw}
        outs, r = bc.run_pass(code("c"), [t, f], params=p, all_outputs=True)
        ok(r)
        for k, ref in enumerate(m.stage_c(t, f, p["gain"], p["floor_amt"], p["axis"], p["bypass_gate"])):
            # one pixel at the fade-in or no-direction edge may land on the other side
            check(f"c {kw}: outlet {k}, 99.9% of pixels", float(np.percentile(np.abs(outs[k] - ref), 99.9)), TOL_MATH * max(1, p["gain"]) * 10)


def test_cost_1080p():
    h, w = 1080, 1920
    tex, size = flow(h, w), {"width": float(w), "height": float(h)}
    t = np.ones((h, w, 4), F)
    total = 0.
    for i, ins, p in (("a", [t, tex], {**A, **size}), ("bh", [t], {**BH, **size}),
                      ("bv", [t], {**BV, "height": float(h)}), ("c", [t, t], C)):
        r = bc.measure(code(i), ins, chain=8, params=p)
        ok(r)
        v = r["ms_per_pass"] if r["gpu_bound"] else r["ms_per_pass_upper_bound"]
        note(f"{i} 1080p ms{'' if r['gpu_bound'] else ' (upper bound)'}", v)
        total += v
    note("sum of stages, ms (NF-001: 2)", total)


if __name__ == "__main__":
    bc.require_bench()
    sys.exit(run(globals()))
