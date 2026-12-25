"""
bench_particles_update.py -- tier 2 (codebox bench) for the f_particles UPDATE stage src/f_particles/codebox_update.gen (.specify/stable/f_particles/tasks.md T021): the
production codebox on the GPU against tests/modules/particles/particles_mirror.py (itself checked against analytic cases in test_particles.py). Written 2026-11-29
(Claude, offline); the first run is the one recorded in tasks.md. Extends tests/records/bench_particles_spike.py (the Field-only scratch version, T2.1) to Descend,
respawn, reset and the unconnected-field guard.

Inputs follow the codebox: inlet 1 = the field (256 x 256), inlet 2 = the state (N x N, R, G = position), inlet 3 = the seed (N x N: R, G = position, B = u, A = 1); the pass
runs at the state's size. Every Param is pinned in every job (bench-test-authoring 2).

Rows:
  compiles       the production codebox loads and draws (functions, an `if`, 16 reads in Descend)
  field_step     one Field step on a smooth vecfield against the mirror (circular position error; pure arithmetic: 1e-6)
  descend_step   one Descend step on the Chladni out3 field (gain 0.5, note 60) against the mirror (the gradient adds float32 sums: 1e-5)
  descend_chain  50 chained Descend steps (state fed back into inlet 2) against the mirror iterated: the share of particles more than 1e-3 apart (at most 1%) and the share
                 on the nodal lines for both (tier 1's measure, within 0.02); near a node the push direction is sensitive, so a few diverging particles are expected
  respawn        one step with respawn 10%, rphase 0.3, roff 777 on a black field: GPU against the mirror (exact positions: 1e-6)
  reset          reset_gate 1 returns the seed positions exactly (0)
  unconnected    a black field gives no push (0)
  wrap           a Field push across the border wraps to the far side (analytic)
  amp_equal      the amplified source at reps = 1 equals the shipped codebox (one float32 ulp allowed): what is timed is what ships
  cost           ms per pass, from the slope against `reps`, at N = 512 (262,144 particles) in Field and Descend, and N = 1024 (1,048,576) in Descend
Needs Max with tests/bench/bench.maxpat open (NOT bench_module.maxpat) and Matt's go (Max foreground, nothing else benching).
Run:  tests/bench.sh -q tests/modules/particles/bench_particles_update.py        (the cost rows are in the log; -q hides notes)
"""
GROUP = "regression"
ORDER = 185

import re
import sys

import paths as _paths
import numpy as np

import benchclient as bc
from harness import check, note, run

HERE = _paths.REPO / "tests" / "modules" / "particles"
sys.path.insert(0, str(_paths.REPO / "tests" / "records"))      # spike_particles (the NumPy tier 1 model); its particles_mirror is the OLD scratch mirror, shadowed below
sys.path.insert(0, str(_paths.REPO / "build"))
sys.path.insert(0, str(HERE))                                   # LAST, so this directory's particles_mirror is the one imported
import particles_mirror as pm  # noqa: E402
import generate_particle_seed as gs  # noqa: E402

F32 = np.float32
CODE = (_paths.REPO / "src" / "f_particles" / "codebox_update.gen").read_text()
FW = FH = 256
K = 8
REPS = (8, 16, 32, 64, 128, 256, 512)
MAX_ROW_POINTS = 4


def base(n, **over):
    p = {"fw": float(FW), "fh": float(FH), "nstate": float(n), "push_mode": 0.0, "speed_pct": 0.4 / FH * 100.0, "inertia": 0.0, "ease": 0.0,
         "respawn_pct": 0.0, "rphase": 0.0, "roff": 0.0, "reset_gate": 0.0}
    p.update({k: float(v) for k, v in over.items()})
    return p


def kw(n, **over):
    p = base(n, **over)
    return dict(fw=FW, fh=FH, nstate=n, push_mode=p["push_mode"], speed_pct=p["speed_pct"], respawn_pct=p["respawn_pct"],
                rphase=p["rphase"], roff=p["roff"], reset_gate=p["reset_gate"], inertia=p["inertia"], ease=p["ease"])


def vecfield():
    gy, gx = np.mgrid[0:FH, 0:FW].astype(F32)
    f = np.zeros((FH, FW, 4), F32)
    vx = F32(0.8) * np.sin(F32(2 * np.pi) * (gx / F32(FW) * F32(3) + F32(0.3))) + F32(0.4) * np.cos(F32(2 * np.pi) * gy / F32(FH) * F32(2))
    vy = F32(0.7) * np.cos(F32(2 * np.pi) * (gy / F32(FH) * F32(2) + F32(0.1))) - F32(0.3) * np.sin(F32(2 * np.pi) * gx / F32(FW) * F32(3))
    f[..., 0], f[..., 1], f[..., 3] = F32(0.5) + F32(0.5) * vx, F32(0.5) + F32(0.5) * vy, 1
    return f


def chladni_out3(gain=0.5, note_=60.0):
    import spike_particles as sp
    T = sp.field(note_)
    f = np.zeros((FH, FW, 4), F32)
    f[..., 0], f[..., 3] = np.clip(np.abs(T) * gain, 0.0, 1.0).astype(F32), 1
    return f, T


def black():
    f = np.zeros((FH, FW, 4), F32)
    f[..., 3] = 1
    return f


def states(n, seed=3, lo=0.2, hi=0.8):
    r = np.random.default_rng(seed)
    s = np.zeros((n, n, 4), F32)
    s[..., 0], s[..., 1] = r.uniform(lo, hi, (n, n)), r.uniform(lo, hi, (n, n))        # B, A = 0: at rest
    return s


def circ(a, b):
    d = np.abs(np.asarray(a, np.float64) - np.asarray(b, np.float64))
    return float(np.minimum(d, 1 - d).max())


def run_one(code, fld, st, sd, params):
    n = st.shape[0]
    out, r = bc.run_pass(code, [fld, st, sd], dim=(n, n), params=params, timeout_ms=30000)
    if r["status"] != "ok" or out is None:
        raise AssertionError(f"pass failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return out.reshape(n, n, 4)


def amplify(code):
    """The push block (from `vx = 0.0;` to before `vx = vx * present;`) in a `reps` loop with the four corner texels shifted by mod(rr, 3)."""
    a, rest = code.split("vx = 0.0;\nvy = 0.0;\n", 1)
    body, tail = rest.split("vx = vx * present;", 1)
    a = a.replace("Param nstate(512.0);", "Param nstate(512.0);\nParam reps(1.0);")
    assert "Param reps" in a
    shift = ("sh = mod(rr, 3);\nxa = wrap(x0 + sh, 0, fw);\nxb = wrap(x0 + 1 + sh, 0, fw);\nya = wrap(y0 + sh, 0, fh);\nyb = wrap(y0 + 1 + sh, 0, fh);\n"
             "ua = (xa + 0.5) / fw;\nub = (xb + 0.5) / fw;\nva = (ya + 0.5) / fh;\nvb = (yb + 0.5) / fh;\n")
    loop = ("vx = 0.0;\nvy = 0.0;\nvxs = 0.0;\nvys = 0.0;\nfor (rr = 0; rr < reps; rr += 1) {\n" + shift + body
            + "vxs = vxs + vx;\nvys = vys + vy;\n}\nvx = vxs / reps;\nvy = vys / reps;\n")
    return a + loop + "vx = vx * present;" + tail


def test_compiles():
    n = 64
    out = run_one(CODE, vecfield(), states(n), gs.make_seed(n), base(n))
    check("output is finite", int(np.isfinite(out).all()), 1)


def test_field_step():
    n = 64
    s, sd, f = states(n), gs.make_seed(n), vecfield()
    out = run_one(CODE, f, s, sd, base(n, push_mode=0))
    ref = pm.step(s, f, sd, **kw(n, push_mode=0))
    e = max(circ(out[..., 0], ref[..., 0]), circ(out[..., 1], ref[..., 1]))
    note("Field step, circular position error", f"{e:.3e}")
    check("Field: one step against the mirror (pure arithmetic)", e, 1e-6)


def test_descend_step():
    n = 64
    s, sd = states(n), gs.make_seed(n)
    f, _ = chladni_out3()
    out = run_one(CODE, f, s, sd, base(n, push_mode=1))
    ref = pm.step(s, f, sd, **kw(n, push_mode=1))
    e = max(circ(out[..., 0], ref[..., 0]), circ(out[..., 1], ref[..., 1]))
    note("Descend step, circular position error", f"{e:.3e}")
    check("Descend: one step against the mirror (gradient sums in float32)", e, 1e-5)


def test_descend_chain():
    import spike_particles as sp
    n = 64
    s, sd = states(n, lo=0.25, hi=0.75), gs.make_seed(n)
    f, T = chladni_out3()
    frames, r = bc.run_temporal(CODE, [f, s, sd], [50], feedback=(1, 2), dim=(n, n), params=base(n, push_mode=1), timeout_ms=90000)
    if r["status"] != "ok":
        raise AssertionError(f"temporal failed: {r['status']} {r['errors']} ({r['job_dir']})")
    g = frames[50][0]
    ref = s
    for _ in range(50):
        ref = pm.step(ref, f, sd, **kw(n, push_mode=1))
    d = np.maximum(np.minimum(np.abs(g[..., 0] - ref[..., 0]), 1 - np.abs(g[..., 0] - ref[..., 0])),
                   np.minimum(np.abs(g[..., 1] - ref[..., 1]), 1 - np.abs(g[..., 1] - ref[..., 1])))
    note("50 Descend steps: median / 99th percentile / max circular difference", f"{np.median(d):.2e} / {np.percentile(d, 99):.2e} / {d.max():.2e}")
    check("50 Descend steps: share of particles more than 1e-3 apart from the mirror (at most 1%)", float((d > 1e-3).mean()), 0.01)
    dmap, _ = sp.nodal_distance(T)
    on_gpu = float((sp.bilerp(dmap, g[..., 0].ravel().astype(np.float64) * FW - 0.5, g[..., 1].ravel().astype(np.float64) * FH - 0.5) <= sp.NEAR).mean())
    on_ref = float((sp.bilerp(dmap, ref[..., 0].ravel().astype(np.float64) * FW - 0.5, ref[..., 1].ravel().astype(np.float64) * FH - 0.5) <= sp.NEAR).mean())
    note("share on the nodal lines after 50 steps, GPU / mirror", f"{on_gpu:.3f} / {on_ref:.3f}")
    check("share on the nodal lines, GPU against the mirror (difference)", abs(on_gpu - on_ref), 0.02)


def test_respawn():
    n = 64
    s, sd = states(n), gs.make_seed(n)
    out = run_one(CODE, black(), s, sd, base(n, respawn_pct=10.0, rphase=0.3, roff=777))
    ref = pm.step(s, black(), sd, **kw(n, respawn_pct=10.0, rphase=0.3, roff=777))
    check("respawn: GPU against the mirror, max circular error", max(circ(out[..., 0], ref[..., 0]), circ(out[..., 1], ref[..., 1])), 1e-6)
    moved = float((np.abs(out[..., :2] - s[..., :2]).max(-1) > 0).mean())
    note("share of particles respawned (expected about 0.10)", f"{moved:.4f}")


def test_reset():
    n = 64
    s, sd = states(n), gs.make_seed(n)
    out = run_one(CODE, vecfield(), s, sd, base(n, reset_gate=1.0))
    check("reset: positions equal the seed exactly (max difference)", float(np.abs(out[..., :2] - sd[..., :2]).max()), 0.0)


def test_unconnected():
    n = 64
    s, sd = states(n), gs.make_seed(n)
    out = run_one(CODE, black(), s, sd, base(n, push_mode=0, speed_pct=2.0))
    check("black field: max change in R, G", float(np.abs(out[..., :2] - s[..., :2]).max()), 0.0)


def test_wrap():
    n = 16
    s, sd = states(n), gs.make_seed(n)
    s[..., 0], s[..., 1] = F32(0.001), F32(0.5)
    f = vecfield()
    f[..., 0], f[..., 1] = F32(0.0), F32(0.5)                 # decoded vx = -1, vy = 0 everywhere
    out = run_one(CODE, f, s, sd, base(n, push_mode=0, speed_pct=3.0 / FH * 100.0))
    want = (0.001 - 3.0 / FW) % 1.0
    check("wrap: x re-enters on the far side (analytic)", circ(out[..., 0], np.full(out[..., 0].shape, want)), 1e-6)


def test_amplified_equals_shipped():
    n = 64
    s, sd = states(n), gs.make_seed(n)
    f, _ = chladni_out3()
    a = run_one(CODE, f, s, sd, base(n, push_mode=1))
    b = run_one(amplify(CODE), f, s, sd, {**base(n, push_mode=1), "reps": 1.0})
    check("Descend: amplified at reps 1 vs shipped, max |difference| (one float32 ulp allowed)", float(np.abs(a - b).max()), 1.2e-7)
    f2 = vecfield()
    a = run_one(CODE, f2, s, sd, base(n, push_mode=0))
    b = run_one(amplify(CODE), f2, s, sd, {**base(n, push_mode=0), "reps": 1.0})
    check("Field: amplified at reps 1 vs shipped, max |difference| (one float32 ulp allowed)", float(np.abs(a - b).max()), 1.2e-7)


def row_cost(code, fld, st, sd, mode):
    n = st.shape[0]
    pts = []
    for reps in REPS:
        r = bc.measure(code, [fld, st, sd], dim=(n, n), chain=K, params={**base(n, push_mode=mode), "reps": float(reps)})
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
    code = amplify(CODE)
    fchl, _ = chladni_out3()
    got = {}
    for n, mode, fld in ((512, 0, vecfield()), (512, 1, fchl), (1024, 1, fchl)):
        slope, pts = row_cost(code, fld, states(n), gs.make_seed(n), mode)
        got[(n, mode)] = slope
        shown = f"{slope:.4f} ms per pass" if slope is not None else "NOT RESOLVED (never GPU bound up to reps 512)"
        note(f"update pass, N = {n * n}, {'Descend' if mode else 'Field'}", f"{shown}; points (reps, ms per pass) {[(r, round(m, 3)) for r, m in pts]}")
    check("the 1024x1024 Descend row resolved", int(got[(1024, 1)] is not None), 1)


def test_inertia_chain_field():
    """The velocity lives in the state's B and A: 20 chained Field steps with inertia 0.7 against the mirror (parity of positions AND velocities proves the
    loop keeps B and A intact, alpha included)."""
    n = 64
    s, sd, f = states(n), gs.make_seed(n), vecfield()
    frames, r = bc.run_temporal(CODE, [f, s, sd], [20], feedback=(1, 2), dim=(n, n), params=base(n, push_mode=0, inertia=0.7, speed_pct=1.0), timeout_ms=60000)
    if r["status"] != "ok":
        raise AssertionError(f"temporal failed: {r['status']} {r['errors']} ({r['job_dir']})")
    g = frames[20][0]
    ref = s
    for _ in range(20):
        ref = pm.step(ref, f, sd, **kw(n, push_mode=0, inertia=0.7, speed_pct=1.0))
    pe = max(circ(g[..., 0], ref[..., 0]), circ(g[..., 1], ref[..., 1]))
    ve = float(np.abs(g[..., 2:] - ref[..., 2:]).max())
    note("20 Field steps, inertia 0.7: position circular error / velocity max error (B, A)", f"{pe:.2e} / {ve:.2e}")
    check("positions against the mirror after 20 inertial steps", pe, 1e-5)
    check("velocities (state B, A, alpha included) against the mirror", ve, 1e-5)
    check("the velocities are not zero (the test would pass vacuously otherwise)", float(np.abs(ref[..., 2:]).max() > 0.1), 1.0)


def test_inertia_settle_matches_the_mirror():
    """Descend on the Chladni out3 field, 100 chained steps, inertia 0 and 0.8: share on the nodal lines and mean speed, GPU against the mirror.
    (The first version of this row asserted that inertia 0.8 ends with a LOWER mean speed; the first run showed the opposite and the mirror reproduced the GPU exactly
    -- at 100 steps: plain 0.960 on the lines at mean speed 0.033, inertia 0.8 0.949 at 0.046 -- so the premise was wrong: the plain push already stalls at the node.)"""
    import spike_particles as sp
    n = 64
    s, sd = states(n, lo=0.25, hi=0.75), gs.make_seed(n)
    f, T = chladni_out3()
    dmap, _ = sp.nodal_distance(T)
    for ine in (0.0, 0.8):
        frames, r = bc.run_temporal(CODE, [f, s, sd], [100], feedback=(1, 2), dim=(n, n), params=base(n, push_mode=1, inertia=ine), timeout_ms=90000)
        if r["status"] != "ok":
            raise AssertionError(f"temporal failed: {r['status']} {r['errors']} ({r['job_dir']})")
        g = frames[100][0]
        ref = s
        for _ in range(100):
            ref = pm.step(ref, f, sd, **kw(n, push_mode=1, inertia=ine))
        def stats(a):
            on = sp.bilerp(dmap, a[..., 0].ravel().astype(np.float64) * FW - 0.5, a[..., 1].ravel().astype(np.float64) * FH - 0.5) <= sp.NEAR
            return float(on.mean()), float(np.hypot(a[..., 2], a[..., 3]).mean())
        (gs_on, gs_sp), (rs_on, rs_sp) = stats(g), stats(ref)
        note(f"inertia {ine}, 100 steps: (share on the lines, mean speed) GPU / mirror", f"({gs_on:.3f}, {gs_sp:.4f}) / ({rs_on:.3f}, {rs_sp:.4f})")
        check(f"inertia {ine}: share on the lines, GPU against the mirror (difference)", abs(gs_on - rs_on), 0.02)
        check(f"inertia {ine}: mean speed, GPU against the mirror (difference)", abs(gs_sp - rs_sp), 0.003)


def test_ascend_step_and_chain():
    """Ascend (push_mode 2): one step and 50 chained steps on the Chladni out3 field against the mirror; Ascend moves exactly opposite to Descend on the first step."""
    import spike_particles as sp
    n = 64
    s, sd = states(n, lo=0.25, hi=0.75), gs.make_seed(n)
    f, T = chladni_out3()
    out = run_one(CODE, f, s, sd, base(n, push_mode=2))
    ref = pm.step(s, f, sd, **kw(n, push_mode=2))
    e = max(circ(out[..., 0], ref[..., 0]), circ(out[..., 1], ref[..., 1]))
    note("Ascend step, circular position error", f"{e:.3e}")
    check("Ascend: one step against the mirror", e, 1e-5)
    dn = run_one(CODE, f, s, sd, base(n, push_mode=1))
    dx_up = ((out[..., 0].astype(np.float64) - s[..., 0] + 0.5) % 1.0 - 0.5)
    dx_dn = ((dn[..., 0].astype(np.float64) - s[..., 0] + 0.5) % 1.0 - 0.5)
    check("Ascend moves opposite to Descend on the GPU (x displacement sum, max)", float(np.abs(dx_up + dx_dn).max()), 1e-6)
    frames, r = bc.run_temporal(CODE, [f, s, sd], [50], feedback=(1, 2), dim=(n, n), params=base(n, push_mode=2), timeout_ms=90000)
    if r["status"] != "ok":
        raise AssertionError(f"temporal failed: {r['status']} {r['errors']} ({r['job_dir']})")
    g = frames[50][0]
    ref = s
    for _ in range(50):
        ref = pm.step(ref, f, sd, **kw(n, push_mode=2))
    d = np.maximum(np.minimum(np.abs(g[..., 0] - ref[..., 0]), 1 - np.abs(g[..., 0] - ref[..., 0])), np.minimum(np.abs(g[..., 1] - ref[..., 1]), 1 - np.abs(g[..., 1] - ref[..., 1])))
    note("50 Ascend steps: median / 99th percentile / max circular difference", f"{np.median(d):.2e} / {np.percentile(d, 99):.2e} / {d.max():.2e}")
    check("50 Ascend steps: share of particles more than 1e-3 apart from the mirror (at most 1%)", float((d > 1e-3).mean()), 0.01)


def test_ease_step_and_chain():
    """Ease (the value-based taper): Descend and Ascend, one step and 50 chained steps with inertia 0.85 and ease 0.2, GPU against the mirror."""
    n = 64
    s, sd = states(n, lo=0.25, hi=0.75), gs.make_seed(n)
    f, T = chladni_out3()
    for mode in (1, 2):
        out = run_one(CODE, f, s, sd, base(n, push_mode=mode, ease=0.2))
        ref = pm.step(s, f, sd, **kw(n, push_mode=mode, ease=0.2))
        e = max(circ(out[..., 0], ref[..., 0]), circ(out[..., 1], ref[..., 1]))
        note(f"mode {mode}, ease 0.2: one-step circular position error", f"{e:.3e}")
        check(f"mode {mode}: one step with ease against the mirror", e, 1e-5)
        frames, r = bc.run_temporal(CODE, [f, s, sd], [50], feedback=(1, 2), dim=(n, n), params=base(n, push_mode=mode, ease=0.2, inertia=0.85), timeout_ms=90000)
        if r["status"] != "ok":
            raise AssertionError(f"temporal failed: {r['status']} {r['errors']} ({r['job_dir']})")
        g = frames[50][0]
        ref = s
        for _ in range(50):
            ref = pm.step(ref, f, sd, **kw(n, push_mode=mode, ease=0.2, inertia=0.85))
        d = np.maximum(np.minimum(np.abs(g[..., 0] - ref[..., 0]), 1 - np.abs(g[..., 0] - ref[..., 0])), np.minimum(np.abs(g[..., 1] - ref[..., 1]), 1 - np.abs(g[..., 1] - ref[..., 1])))
        note(f"mode {mode}: 50 steps with ease 0.2 and inertia 0.85, median / 99th percentile / max circular difference", f"{np.median(d):.2e} / {np.percentile(d, 99):.2e} / {d.max():.2e}")
        check(f"mode {mode}: 50 steps, share of particles more than 1e-3 from the mirror (at most 1%)", float((d > 1e-3).mean()), 0.01)


if __name__ == "__main__":
    sys.exit(run(globals()))
