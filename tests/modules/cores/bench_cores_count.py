"""
bench_cores_count.py -- f_cores count stages (merged 2026-11-29; was f_cores_count) Phase 1 (tasks.md T022): every stage codebox under src/f_cores/ (detect, sum, count) run on the GPU
through the codebox bench and diffed against the NumPy mirror in cores_count_mirror.py, then the stages host-sequenced end
to end, then the counter over a scripted sequence.

WRITTEN OFFLINE 2026-11-29 (Claude); NOT YET RUN. Tolerances are STARTING VALUES with their mechanism named; calibrate at the
first run and record the measured numbers here and in tasks.md.

Rows:
    detect   the pinned copy of f_cores' detector: GPU marks == mirror marks, texel for texel (Params width, height)
    sums     one sum stage at a time: GPU == block_sum(k = 8), exactly (integers in float32), at 256x256, 1080x1920, 255x129,
             1001x563, 64x33; then all four stages chained: the 1x1 value == the plain sum of the input
    ladder   detect -> s1 -> s2 -> s3 -> s4 end to end on noise at 256x256 and 1001x563 (odd) and on an upsampled f_cgl state at
             1080x1920 (if the spike states exist): GPU count == mirror count == the detector's marks, exactly
    counter  one single-step job per frame, the state (in2) chained from the previous job's state: up, down, count/full_scale
             and rate/full_scale against counter_step() over a scripted sequence (a rise, a fall, a hold, a birth and a death
             that cancel, a dt of 0.5 that must clamp to 0.25), then bypass_gate = 1 gives black with alpha 1 on all four outlets

Exactness: counts are integers held in float32 (exact to 2^24), the up and down pulses compare integers, and count/full_scale with
full_scale a power of two is exact: GPU and mirror must agree exactly (0). The rate takes an exp() and a one-pole: 1e-5 relative to
the scaled value (float32 on the GPU against float64; bench-test-authoring 7).

The state output (out5) is the fifth outlet and the bench returns four, so the state is read by a second job whose code has `out1`
reassigned to the state vector (the last assignment wins). Every Param is pinned in every job (bench-test-authoring rule 2).

Needs Max with tests/bench/bench.maxpat open. Matt's go, one named file, -q; announce first (bench steals focus).
Run:  tests/bench.sh -q tests/modules/cores/bench_cores_count.py
"""
GROUP = "regression"   # tests/bench.sh runs "regression"; see tests/lib/benchdeps.py list --group
ORDER = 59

import sys

import paths as _paths
import numpy as np

import benchclient as bc
import cores_count_mirror as cc
from cores_count_mirror import F32
from harness import check, note, run

sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "cgl"))
import cgl_mirror as cm  # noqa: E402

SRC = _paths.REPO / "src" / "f_cores"
CODE = {k: (SRC / f"codebox_{k}.gen").read_text() for k in ("detect", "sum", "count")}
STATE_CODE = CODE["count"] + "\nout1 = vec(cnt, rate, 1, 1);\n"       # the state, read through outlet 1
STATES = _paths.REPO / "scratch" / "experiments" / "defects_spike"
TOL_RATE = 1e-5
SIZES = ((256, 256), (1080, 1920), (255, 129), (1001, 563), (64, 33))
K = 8


def noise(h, w, seed, amp=0.5):
    r = np.random.default_rng(seed)
    t = np.zeros((h, w, 4), F32)
    t[..., 0] = np.clip(0.5 + 0.5 * amp * r.standard_normal((h, w)), 0, 1)
    t[..., 1] = np.clip(0.5 + 0.5 * amp * r.standard_normal((h, w)), 0, 1)
    t[..., 3] = 1
    return t


def gpu(code, inputs, dim, params):
    out, r = bc.run_pass(code, inputs, dim=dim, params=params, all_outputs=True, timeout_ms=60000)
    if r["status"] != "ok" or out is None:
        raise AssertionError(f"bench job failed: {r['status']} {r['errors']} ({r['job_dir']})")
    # a 1 x 1 outlet comes back from the bench as a 2-D array (first run 2026-11-29): reshape to (h, w, 4)
    w, h = dim
    return [None if o is None else np.asarray(o).reshape(h, w, 4) for o in out]


def detect_gpu(tex):
    h, w = tex.shape[:2]
    return gpu(CODE["detect"], [tex], (w, h), {"width": w, "height": h})[0]


def sum_params(ih, iw, oh, ow):
    return {"in_w": iw, "in_h": ih, "out_w": ow, "out_h": oh}


def sum_gpu(tex, oh, ow):
    ih, iw = tex.shape[:2]
    return gpu(CODE["sum"], [tex], (ow, oh), sum_params(ih, iw, oh, ow))[0]


def ladder_gpu(marks_tex):
    """detector output -> four sum stages on the GPU; returns the list of stage outputs."""
    t, outs = marks_tex, []
    h, w = t.shape[:2]
    for _ in range(4):
        oh, ow = -(-h // K), -(-w // K)
        t = sum_gpu(t, oh, ow)
        outs.append(t)
        h, w = oh, ow
    return outs


def test_detect_matches_mirror():
    for label, tex in (("noise 256", noise(256, 256, 1)), ("noise 144x256", noise(144, 256, 4))):
        out = detect_gpu(tex)
        p, m = cc.detect(tex)
        bad = int(((out[..., 0] > 0.5) != p).sum() + ((out[..., 1] > 0.5) != m).sum())
        note(f"{label}: GPU +{int((out[..., 0] > 0.5).sum())} -{int((out[..., 1] > 0.5).sum())}", f"mirror +{int(p.sum())} -{int(m.sum())}")
        check(f"detect {label}: mismatching texels", bad, 0)


def test_sum_stage_matches_block_sum_exactly():
    for h, w in SIZES:
        r = np.random.default_rng(h * 1000 + w)
        t = np.zeros((h, w, 4), F32)
        t[..., 0] = (r.random((h, w)) < 0.003)
        t[..., 1] = (r.random((h, w)) < 0.003) * (t[..., 0] == 0)
        t[..., 3] = 1
        oh, ow = -(-h // K), -(-w // K)
        out = sum_gpu(t, oh, ow)
        exp = cc.block_sum(t[..., 0] + t[..., 1], K)
        check(f"{h}x{w} -> {oh}x{ow}: worst |GPU - block sum|", float(np.abs(out[..., 0] - exp).max()), 0)
        check(f"{h}x{w}: G, B zero and A one", float(np.abs(out[..., 1]).max() + np.abs(out[..., 2]).max() + np.abs(out[..., 3] - 1).max()), 0)


def test_four_stage_ladder_equals_the_plain_sum():
    for h, w in SIZES:
        r = np.random.default_rng(h + w)
        t = np.zeros((h, w, 4), F32)
        t[..., 0] = (r.random((h, w)) < 0.01)
        t[..., 1] = (r.random((h, w)) < 0.01) * (t[..., 0] == 0)
        t[..., 3] = 1
        outs = ladder_gpu(t)
        got = float(outs[-1][0, 0, 0])
        check(f"{h}x{w}: ladder 1x1 value vs plain sum {int(t[..., :2].sum())}", abs(got - float(t[..., :2].sum())), 0)
        note(f"{h}x{w} stage sizes", [o.shape[:2] for o in outs])


def test_detector_to_count_end_to_end():
    cases = [("noise 256", noise(256, 256, 1)), ("noise 1001x563", noise(1001, 563, 2))]
    path = STATES / "states_DT.npy"
    if path.exists():
        A = np.load(path)[4]
        cases.append(("f_cgl state upsampled to 1080x1920", cm.vec_encode(cm.upsample_periodic(cm.from_complex(A), 1080, 1920), dt=0.1)))
    else:
        note("f_cgl state", f"{path.name} missing (scratch is gitignored): skipped")
    for label, tex in cases:
        d = detect_gpu(tex)
        got = float(ladder_gpu(d)[-1][0, 0, 0])
        want = cc.count(tex)
        check(f"{label}: GPU count {got:.0f} vs mirror {want:.0f}", abs(got - want), 0)


def counter_params(full_scale=64.0, rate_ms=250.0, dt=0.016, bypass=0.0):
    return {"full_scale": full_scale, "rate_ms": rate_ms, "dt": dt, "bypass_gate": bypass}


def tex1(v, g=0.0, b=0.0):
    return np.array([[[v, g, b, 1.0]]], F32)


SEQ = [(0, 0.016), (0, 0.016), (3, 0.016), (3, 0.033), (5, 0.016), (2, 0.016), (2, 0.5), (10, 0.016), (9, 0.016), (9, 0.016), (9, 0.016), (40, 0.016)]


def test_counter_sequence_matches_mirror():
    for full_scale, rate_ms in ((64.0, 250.0), (100.0, 100.0), (64.0, 0.0)):
        state, prev, rate = tex1(0.0), None, 0.0
        for n, (c, dt) in enumerate(SEQ):
            p = counter_params(full_scale, rate_ms, dt)
            o1, o2, o3, o4 = gpu(CODE["count"], [tex1(float(c)), state], (1, 1), p)[:4]
            st = gpu(STATE_CODE, [tex1(float(c)), state], (1, 1), p)[0]
            up, down, rate = cc.counter_step(prev, float(c), rate, dt, rate_ms * 0.001)
            tag = f"fs {full_scale:g} tau {rate_ms:g} frame {n} count {c}"
            check(f"{tag}: count/full_scale", abs(float(o1[0, 0, 0]) - c / full_scale), 1e-7 if full_scale == 64.0 else 1e-6)
            check(f"{tag}: up", abs(float(o2[0, 0, 0]) - up), 0)
            check(f"{tag}: down", abs(float(o3[0, 0, 0]) - down), 0)
            check(f"{tag}: rate/full_scale", abs(float(o4[0, 0, 0]) - rate / full_scale), TOL_RATE * max(1.0, rate / full_scale))
            check(f"{tag}: outlets RGB equal and alpha 1", float(max(np.ptp(o[0, 0, :3]) for o in (o1, o2, o3, o4)) + max(abs(o[0, 0, 3] - 1) for o in (o1, o2, o3, o4))), 0)
            check(f"{tag}: state R is the count and B is 1", abs(float(st[0, 0, 0]) - c) + abs(float(st[0, 0, 2]) - 1), 0)
            state, prev = st, float(c)


def test_counter_bypass_is_black_with_alpha_one():
    state = tex1(5.0, 2.0, 1.0)
    outs = gpu(CODE["count"], [tex1(9.0), state], (1, 1), counter_params(bypass=1.0))[:4]
    for i, o in enumerate(outs):
        check(f"bypass outlet {i}: RGB", float(np.abs(o[0, 0, :3]).max()), 0)
        check(f"bypass outlet {i}: alpha", abs(float(o[0, 0, 3]) - 1), 0)


def test_first_frame_pulses_nothing_even_with_a_big_count():
    o1, o2, o3, o4 = gpu(CODE["count"], [tex1(40.0), tex1(0.0)], (1, 1), counter_params())[:4]
    check("first frame up", float(o2[0, 0, 0]), 0)
    check("first frame down", float(o3[0, 0, 0]), 0)
    check("first frame count/64", abs(float(o1[0, 0, 0]) - 40.0 / 64.0), 1e-7)


if __name__ == "__main__":
    sys.exit(run(globals()))
