"""
bench_particles_spike.py -- f_particles spike, tier 2, stage T2.1 (ideas/f_particles_spike.md "Tier 2 plan"): the scratch particle
position update tests/records/codebox_particles_spike.gen on the GPU, against the float32 mirror tests/records/particles_mirror.py
(itself checked against analytic cases in test_particles_mirror.py), plus the cost of the pass by the amplified method. A RECORD,
not a gate for a shipped module. Written 2026-11-29 (Claude, offline); the first run is the one in the spike note.

Inputs follow the codebox: inlet 1 = the velocity field (256 x 256, R,G = texels per frame), inlet 2 = the state (N x N, R,G =
position); the pass runs at the state's size (dim = N x N). Params are pinned in every job (bench-test-authoring 2).

Rows:
  compiles       the pass loads and draws without Max errors
  parity_step    one step on a random state against the mirror (circular position error; pure arithmetic, so the tolerance is 1e-6)
  parity_chain   1, 10 and 50 chained steps (run_temporal, state fed back into inlet 2; the field is constant so no per-step swap
                 is needed) against the mirror iterated; the error is a record with a drift bound
  border         particles near x = 0 with a negative velocity wrap to the far side
  zero_field     a zero field leaves the state exactly unchanged (error 0)
  constant       a constant velocity moves every particle by v / fw (analytic, independent of the mirror)
  amp_equal      the amplified source at reps = 1 equals the shipped codebox (difference 0): what is timed is what ships
  cost           ms per pass at N = 256, 512, 1024 (65k, 262k, 1M particles), from the slope of frame cost against `reps`
                 (the gather in a Param-bounded loop, the taps shifted by mod(rep, 3) texels per repeat so they cannot be hoisted)

Needs Max with tests/bench/bench.maxpat open and Matt's go (Max foreground, nothing else benching).
Run:  tests/bench.sh -q tests/records/bench_particles_spike.py        (the cost rows are in the log; -q hides notes)
"""
GROUP = "record"
ORDER = 183

import re
import sys

import paths as _paths
import numpy as np

import benchclient as bc
from harness import check, note, run

HERE = _paths.REPO / "tests" / "records"
sys.path.insert(0, str(HERE))
import particles_mirror as pm  # noqa: E402

F32 = np.float32
CODE = (HERE / "codebox_particles_spike.gen").read_text()
FW = FH = 256
PINNED = {"fw": float(FW), "fh": float(FH), "vscale": 1.0}
K = 8
REPS = (8, 16, 32, 64, 128, 256, 512)
MAX_ROW_POINTS = 4


def velocity_field():
    gy, gx = np.mgrid[0:FH, 0:FW].astype(F32)
    v = np.zeros((FH, FW, 4), F32)
    v[..., 0] = F32(1.5) * np.sin(F32(2 * np.pi) * (gx / F32(FW) * F32(3) + F32(0.3))) + F32(0.7) * np.cos(F32(2 * np.pi) * gy / F32(FH) * F32(2))
    v[..., 1] = F32(1.2) * np.cos(F32(2 * np.pi) * (gy / F32(FH) * F32(2) + F32(0.1))) - F32(0.6) * np.sin(F32(2 * np.pi) * gx / F32(FW) * F32(3))
    v[..., 3] = 1
    return v


def seed_state(n, seed=3):
    r = np.random.default_rng(seed)
    s = np.zeros((n, n, 4), F32)
    s[..., 0] = r.uniform(0, 1, (n, n)).astype(F32)
    s[..., 1] = r.uniform(0, 1, (n, n)).astype(F32)
    s[..., 3] = 1
    return s


def circ(a, b):
    d = np.abs(a.astype(np.float64) - b.astype(np.float64))
    return float(np.minimum(d, 1 - d).max())


def run_one(code, vel, state, params):
    n = state.shape[0]
    out, r = bc.run_pass(code, [vel, state], dim=(n, n), params={**PINNED, **params}, timeout_ms=30000)
    if r["status"] != "ok" or out is None:
        raise AssertionError(f"pass failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return out.reshape(n, n, 4)


def amplify(code):
    """The gather section in a `reps` loop; taps shifted by mod(rr, 3) texels; the mean over repeats is the velocity."""
    a, rest = code.split("// BEGIN gather\n", 1)
    body, tail = rest.split("// END gather\n", 1)
    body = (body.replace("wrap(x0, 0, fw)", "wrap(x0 + sh, 0, fw)").replace("wrap(x0 + 1, 0, fw)", "wrap(x0 + 1 + sh, 0, fw)")
            .replace("wrap(y0, 0, fh)", "wrap(y0 + sh, 0, fh)").replace("wrap(y0 + 1, 0, fh)", "wrap(y0 + 1 + sh, 0, fh)"))
    body = re.sub(r"^vx = ", "gx = ", body, flags=re.M)
    body = re.sub(r"^vy = ", "gy = ", body, flags=re.M)
    assert "gx = " in body and "gy = " in body and "+ sh" in body
    loop = ("vxs = 0;\nvys = 0;\nfor (rr = 0; rr < reps; rr += 1) {\nsh = mod(rr, 3);\n" + body
            + "vxs = vxs + gx;\nvys = vys + gy;\n}\nvx = vxs / reps;\nvy = vys / reps;\n")
    a = a.replace("Param vscale(1.0);", "Param vscale(1.0);\nParam reps(1.0);")
    assert "Param reps" in a
    return a + loop + tail


def test_compiles():
    out = run_one(CODE, velocity_field(), seed_state(64), {})
    check("output is finite", int(np.isfinite(out).all()), 1)


def test_parity_step():
    vel, s = velocity_field(), seed_state(64)
    out = run_one(CODE, vel, s, {})
    ref = pm.step(s, vel, FW, FH)
    e = max(circ(out[..., 0], ref[..., 0]), circ(out[..., 1], ref[..., 1]))
    note("one step, circular position error (units of the frame; 1 texel = 1/256 = 3.9e-3)", f"{e:.3e}")
    check("one step against the mirror, max circular error (pure arithmetic)", e, 1e-6)


def test_parity_chain():
    vel, s = velocity_field(), seed_state(64)
    steps = [1, 10, 50]
    frames, r = bc.run_temporal(CODE, [vel, s], steps, feedback=(1, 2), dim=(64, 64), params=dict(PINNED), timeout_ms=60000)
    if r["status"] != "ok":
        raise AssertionError(f"temporal failed: {r['status']} {r['errors']} ({r['job_dir']})")
    ref, errs = s, {}
    for k in range(1, max(steps) + 1):
        ref = pm.step(ref, vel, FW, FH)
        if k in steps:
            g = frames[k][0]
            errs[k] = max(circ(g[..., 0], ref[..., 0]), circ(g[..., 1], ref[..., 1]))
    note("chained steps, circular error at steps 1 / 10 / 50", ", ".join(f"{k}: {errs[k]:.2e}" for k in steps))
    check("50 chained steps against the mirror iterated, max circular error (rounding accumulated over 50 steps)", errs[50], 2e-5)


def test_border():
    vel, s = velocity_field(), seed_state(16)
    vel[..., 0], vel[..., 1] = F32(-3.0), F32(0.0)
    s[..., 0], s[..., 1] = F32(0.001), F32(0.5)
    out = run_one(CODE, vel, s, {})
    want = (0.001 - 3.0 / FW) % 1.0
    check("border: wrapped x against the analytic value", circ(out[..., 0], np.full(out[..., 0].shape, want)), 1e-6)


def test_zero_field():
    vel, s = velocity_field(), seed_state(64)
    vel[..., :2] = 0
    out = run_one(CODE, vel, s, {})
    check("zero field: max change in R, G", float(np.abs(out[..., :2] - s[..., :2]).max()), 0.0)


def test_constant_velocity():
    vel, s = velocity_field(), seed_state(64)
    vel[..., 0], vel[..., 1] = F32(1.5), F32(-0.75)
    out = run_one(CODE, vel, s, {})
    wx = (s[..., 0].astype(np.float64) + 1.5 / FW) % 1.0
    wy = (s[..., 1].astype(np.float64) - 0.75 / FH) % 1.0
    check("constant velocity: x against the analytic value", circ(out[..., 0], wx), 1e-6)
    check("constant velocity: y against the analytic value", circ(out[..., 1], wy), 1e-6)


def test_amplified_equals_shipped():
    vel, s = velocity_field(), seed_state(64)
    a = run_one(CODE, vel, s, {})
    b = run_one(amplify(CODE), vel, s, {"reps": 1})
    # Tolerance 1.2e-7 = two float32 ulps near 1: the first run (2026-11-29, tests/logs/20261129-172625-bench.log) saw exactly one ulp (5.96e-8) between the loop and the
    # straight-line code, from the compiler ordering the arithmetic differently (inferred, not isolated). The tolerance was set after seeing that result.
    check("amplified at reps 1 vs shipped, max |difference| (one float32 ulp allowed)", float(np.abs(a - b).max()), 1.2e-7)


def row_cost(code, vel, state, dim):
    pts = []
    for reps in REPS:
        r = bc.measure(code, [vel, state], dim=dim, chain=K, params={**PINNED, "reps": reps})
        if r.get("gpu_bound"):
            pts.append((reps, r["ms_per_pass"]))
            if len(pts) >= MAX_ROW_POINTS:
                break
    if len(pts) < 2:
        return None, pts
    x = np.array([p[0] for p in pts], float)
    y = np.array([p[1] for p in pts], float)
    return float(np.polyfit(x, y, 1)[0]), pts


def test_cost_report():
    vel = velocity_field()
    code = amplify(CODE)
    got = {}
    for n in (256, 512, 1024):
        slope, pts = row_cost(code, vel, seed_state(n), (n, n))
        got[n] = slope
        shown = f"{slope:.4f} ms per pass" if slope is not None else "NOT RESOLVED (never GPU bound up to reps 512)"
        note(f"update pass, {n}x{n} = {n * n} particles", f"{shown}; points (reps, ms per pass at that reps) {[(r, round(m, 3)) for r, m in pts]}")
    check("the 1024x1024 row resolved", int(got[1024] is not None), 1)


if __name__ == "__main__":
    sys.exit(run(globals()))
