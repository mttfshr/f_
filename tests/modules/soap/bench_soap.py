"""
bench_soap.py -- f_soap Phase 1 (tasks.md T008): the four sine / cosine transforms on the GPU against exact answers, and
what a whole frame would cost at 1080p.

Only the transforms are the module's code (src/f_soap/codebox_dst_*.gen). Every other stage is a stand-in from standins/
with the same texture reads and rough arithmetic; T015 repeats the cost with the real ones.

COST METHOD. A frame on the bench takes F + K * (a + b * s): F is the bench's own work, K the copies of the stage (4 or
8), s how many times the module's texels each copy draws, with the same work per texel. Dividing one reading by K puts F
into the answer: the first run (2026-12-23) did that and gave 5.71 ms, with copies "costing" .29 ms and one transform
cheaper at twice the size. So each stage is timed at two K and three s, large enough to keep the GPU busy, twice each, and
the three numbers are fitted. The stage costs a + b at the module's size. Printed: a, b, F and the fit's largest miss.
The fits miss by up to 45%, so this is a rough split between stages (about 8 minutes). The firm number is all heavy
stages in one frame: .specify/max_probes/soap_frame.py.

Needs Max with tests/bench/bench.maxpat open.  Run: tests/bench.sh -q tests/modules/soap/bench_soap.py
"""
GROUP = "regression"
ORDER = 320

import paths as _paths
import shutil
import sys

import numpy as np

import benchclient as bc
import dst_mirror as dm
from harness import check, note, run, slow

SRC = _paths.REPO / "src" / "f_soap"
STAND = _paths.REPO / "tests" / "modules" / "soap" / "standins"
F32 = np.float32
LIMIT_MS = 5.0                       # spec NF-001


def code(stage):
    p = SRC / f"codebox_dst_{stage}.gen"
    return p.read_text() if p.exists() else (STAND / f"{stage}.gen").read_text()


def gpu(stage, inputs, dim, params, outs=False):
    out, r = bc.run_pass(code(stage), inputs, dim=dim, params=params, timeout_ms=30000, all_outputs=outs)
    assert r["status"] == "ok" and out is not None, f"{stage}: {r['status']} {r['errors']} ({r['job_dir']})"
    return out


def dst(stage, st):
    h, w = st.shape[:2]
    return gpu(stage, [st.astype(F32)], (w, h), {"axis_cells": float(w if stage[1] == "x" else h)})


def noise(h, w, seed, lo=0.0, hi=1.0):
    return np.random.default_rng(seed).uniform(lo, hi, (h, w, 4)).astype(F32)


def flow(h, w, seed):
    st = noise(h, w, seed, -1, 1)
    st[..., 2:] = 0
    return st


# ---------------------------------------------------------------- the transforms are right

def test_each_transform_against_the_exact_answer():
    for h, w in ((144, 256), (256, 144), (256, 256)):
        st = flow(h, w, h)
        for k in ("fx", "fy", "iy", "ix"):
            got, want = dst(k, st)[..., :2], dm.stage(k, st)[..., :2]
            assert got.std() > 0.1, f"{k}: blank picture"
            check(f"{k} at {w} x {h}, largest error", np.abs(got - want).max(), 1e-4)


def test_there_and_back():
    for h, w in ((144, 256), (256, 144)):
        st = dm.keepable(flow(h, w, 7)).astype(F32)
        t = st
        for k in ("fx", "fy", "iy", "ix"):
            t = dst(k, t)
        assert t[..., :2].std() > 0.1, "blank picture"
        check(f"there and back at {w} x {h}, largest error", np.abs(t[..., :2] - st[..., :2]).max(), 1e-4)


# ---------------------------------------------------------------- the stages, at any number of rows

def stages(w, h, rw, rh):
    """name -> (codebox, times per frame, f(scale) -> (inputs, dim, params)). w x h flow cells, rw x rh render size."""
    tw, th = 2 * w, 2 * h
    pic, black = noise(rh, rw, 1), np.zeros((rh, rw, 4), F32)
    film, holes, fl, tab = noise(th, tw, 2, 0, .8), noise(th, tw, 3, -.02, .02), flow(h, w, 4), noise(1, 2048, 5)
    tall = lambda a, s: np.repeat(a, s, 0)
    wide = lambda a, s: np.repeat(a, s, 1)
    fdim, tdim = {"grid_w": w, "grid_h": h}, {"grid_w": tw, "grid_h": th}
    # The cheapest stages grow both ways, and their first input stays small: copies 2 to 8 read the big one before them.
    split = lambda s: (2 ** (int(np.log2(s)) // 2), 2 ** ((int(np.log2(s)) + 1) // 2))        # s = columns x rows factor
    size = lambda a, b, s: (a * split(s)[0], b * split(s)[1])
    row = lambda d, s: {**d, "grid_h": d["grid_h"] * s}
    out = {}
    for k in ("fx", "ix"):
        out[k] = (k, 1, lambda s: ([tall(fl, s)], (w, h * s), {"axis_cells": w}))
    for k in ("fy", "iy"):
        out[k] = (k, 1, lambda s: ([wide(fl, s)], (w * s, h), {"axis_cells": h}))
    out["carry"] = ("carry", 1, lambda s: ([tall(fl, s), tall(film, s), pic], (w, h * s), {**row(fdim, s), "taps": 8}))
    out["spec"] = ("spec", 1, lambda s: ([fl], size(w, h, s), dict(zip(("grid_w", "grid_h"), size(w, h, s)))))
    out["hole, 2 rings"] = ("hole", 1, lambda s: ([tall(holes, s), tall(film, s)], (tw, th * s), {**row(tdim, s), "ring_sets": 2}))
    out["hole, 5 rings"] = ("hole", 0, lambda s: ([tall(holes, s), tall(film, s)], (tw, th * s), {**row(tdim, s), "ring_sets": 5}))
    out["film"] = ("film", 1, lambda s: ([tall(film, s), tall(holes, s), fl, pic], (tw, th * s), {**row(tdim, s), "pic_taps": 4}))
    out["hold (flow)"] = ("hold", 1, lambda s: ([fl], size(w, h, s), {}))
    out["hold (film size)"] = ("hold", 2, lambda s: ([film], size(tw, th, s), {}))
    out["table"] = ("table", 1, lambda s: ([tab], (2048, s), {}))
    out["look"] = ("look", 1, lambda s: ([black, film, holes, tab, fl], (rw, rh * s), tdim))
    return out


def flt(p):
    return {k: float(v) for k, v in p.items()}


def test_stand_ins_draw_and_use_every_input():
    """A blank or shortened stand-in would cost nothing and prove nothing: change each input in turn, the picture must follow."""
    for name, (box, _, make) in stages(256, 144, 640, 360).items():
        if box in dm_keys():
            continue
        ins, dim, params = make(1)
        base = gpu(box, ins, dim, flt(params), outs=True)
        assert np.isfinite(base[0]).all() and base[0][..., :3].std() > 1e-4, f"{name}: blank or not finite"
        for i in range(len(ins)):
            if name == "look" and i == 0:
                continue                                  # only sets the size
            other = list(ins)
            other[i] = ins[i][::-1, ::-1].copy()
            new = gpu(box, other, dim, flt(params), outs=True)
            moved = max(float(np.abs(a - b).max()) for a, b in zip(base, new) if a is not None and b is not None)
            assert moved > 1e-6, f"{name}: input {i} is not read"
        note(name, f"picture std {base[0][..., :3].std():.3f}, all {len(ins)} inputs read")


def dm_keys():
    return ("fx", "fy", "iy", "ix")


# ---------------------------------------------------------------- cost

def timed(box, make, s, k):
    ins, dim, params = make(s)
    r = bc.measure(code(box), ins, dim=dim, chain=k, params=flt(params), timeout_ms=40000)
    assert r["status"] == "ok" and r["chain"] == k, f"{box}: {r['status']} {r['errors']}"
    shutil.rmtree(r["job_dir"], ignore_errors=True)             # up to a few hundred MB each, nothing in it is needed
    return r


def cost(box, make):
    """(ms at the module's size, text). Model and reasons: the header."""
    s, last = 1, None
    while True:
        big = make(4 * s)[1]
        if last and (max(big) > 16384 or big[0] * big[1] > 17e6):
            return last["frame_ms_k0"] / 4 / (s // 2), f"<= upper bound, at {s // 2}x"
        last = timed(box, make, s, 4)
        if last["gpu_bound"]:
            break
        s *= 2
    rows = []
    plan = [(k, q) for q in (s, 2 * s, 4 * s) for k in (4, 8)]
    for k, q in plan + plan[::-1]:
        r = timed(box, make, q, k)
        if r["gpu_bound"]:
            rows.append((k, q, r["frame_ms"]))
    m = np.array(rows, float)
    a = np.stack([np.ones(len(m)), m[:, 0], m[:, 0] * m[:, 1]], 1)
    wt = 1 / m[:, 2]                                            # relative misses, so the longest frames do not decide alone
    f, per_pass, per_size = np.linalg.lstsq(a * wt[:, None], m[:, 2] * wt, rcond=None)[0]
    miss = np.abs(a @ [f, per_pass, per_size] / m[:, 2] - 1).max()
    return max(per_pass, 0) + per_size, f"a {per_pass:+.3f}, b {per_size:.3f}, F {f:.2f}, miss {miss:.0%}, s from {s}, {len(m)} runs"


def frame(w, h, rw, rh, only=None):
    total = 0.0
    parts = {}
    for name, (box, times, make) in stages(w, h, rw, rh).items():
        if only and name not in only:
            continue
        ms, how = cost(box, make)
        parts[name] = ms
        total += times * ms
        note(f"{name:17s} x{times}", f"{ms:.3f} ms  ({how})")
    return total, parts


@slow
def test_cost_of_a_frame():
    total, p = frame(256, 144, 1920, 1080)
    four = sum(p[k] for k in dm_keys())
    note("four transforms", f"{four:.2f} ms")
    note("with one opening ring per hole", f"{total + p['hole, 5 rings'] - p['hole, 2 rings']:.2f} ms")
    check("sum of all stages at 1920 x 1080 (ms)", total, LIMIT_MS)


if __name__ == "__main__":
    sys.exit(run(globals()))
