"""test_nematic.py -- tier-1 NumPy mirror tests for the not-yet-built f_nematic module.

Spec .specify/stable/f_nematic/spec.md, plan ADR-1 to ADR-5, tasks T020 to T029. Mirror only: no Max, no GPU.

Ground truth is independent of the mirror where it can be:
  - Emission (US1-1): hand-worked tensors for a director at 0 and at 45 degrees, trace 1, the
    documented decode of f_tensor_type.md, closed-form 2x2 eigenvalues.
  - Flow stage: a single oblique Fourier mode whose force is purely solenoidal has the closed form
    u = f / (gamma + eta k^2); a mode varying along one axis alone (fully compressive force) gives u = 0;
    div u = 0 for any state.
  - Passive step: for a tiny single mode (zeta 0) the scheme's amplitude ratio is (1 + dt A)/(1 + dt K k^2).
  - Symmetry (spec N6, inferred there): (q, zeta, lambda) and (-q, -zeta, -lambda) give q' of opposite sign.
  - Level A (US4): phi = theta0 + sum s_i atan2(...), winding of 2 phi is +/-1 per defect; schlieren is
    S^2 sin^2(2 (phi - pol)).
  - Dynamics (US2, US3): the spike's recorded numbers (NumPy float64, 2026-11-27): equal + and - counts at
    every record (claim 1), level B ends at 0 defects, S = 1 (claim 1), the passive control decays
    (claim 7: 46 to 4 by t = 100), defect density rises with zeta (claim 11). These are statistical
    and use the spike's seeds; thresholds are loose and stated per test.

Tolerance notes (all starting points, to calibrate): closed forms in float64 1e-9 to 1e-12; float32
emission 1e-5 (inferred); dynamics: counts and ratios, see each test. The dynamics tests here use the
shipped cap rule dt_eff (spec N8), so they are also a first look at risk R1; the long measurements are
in measure_phase0.py (not a test).

Run:  tests/run.sh -q tests/modules/nematic/test_nematic.py
"""
import sys

import numpy as np

from harness import check, note, run  # noqa: E402
from nematic_mirror import (F32, Nematic, clamp_unit, contain, decode_packed,  # noqa: E402
                            decode_raw, defect_counts, dt_eff, eigen_axis, emit_packed,
                            emit_raw, kinematic_q, reseed_zero, run_C, schlieren, seed_noise,
                            winding, axis_error, director, wrap)

N = 128
_CACHE = {}


def developed(zeta=2.0, lam=0.0, seed=0, T=100.0, dt=0.05):
    """A developed 128^2 level C state at dx 0.5 (the spike's main case), cached."""
    key = (zeta, lam, seed, T, dt)
    if key not in _CACHE:
        sim = Nematic(N)
        q, ser = run_C(sim, seed_noise(N, seed), dt, T, zeta, lam)
        assert not ser["blew"]
        _CACHE[key] = q
    return _CACHE[key]


def hard_ok(x):
    return float(not np.isfinite(x).all())


# ---------------------------------------------------------------- emission (T022)
def test_emission_hand_cases():
    """US1-1: director 0 gives J = diag(0, 1), director 45 degrees gives J = 1/2 [[1,-1],[-1,1]]; the
    structure axis (dominant eigenvector + 90 degrees) equals the director in both."""
    q = np.zeros((2, 1, 2))
    q[:, 0, 0] = (1.0, 0.0)          # phi = 0
    q[:, 0, 1] = (0.0, 1.0)          # phi = 45 degrees
    raw = emit_raw(q)
    check("phi=0 raw R,G,B,A", float(np.abs(raw[0, 0] - np.array([0.0, 0.5, 1.0, 1.0])).max()), 1e-15)
    check("phi=45 raw R,G,B,A", float(np.abs(raw[0, 1] - np.array([0.5, 0.25, 0.5, 1.0])).max()), 1e-15)
    jxx, jxy, jyy = decode_raw(raw)
    tr, coh, th = eigen_axis(jxx, jxy, jyy)
    check("trace is 1", float(np.abs(tr - 1.0).max()), 1e-15)
    check("coherence is 1 at S = 1", float(np.abs(coh - 1.0).max()), 1e-12)
    phi = director(q)
    check("structure axis equals the director", float(axis_error(th, phi).max()), 1e-12)


def test_emission_round_trip_developed_state():
    """US1-1 / NF-001: on a developed state, trace 1, coherence = min(S, 1), axis error, packed A = S,
    positive semi-definite, packed and raw agree. Spike (float64): 3e-16 coherence, 4e-16 rad axis."""
    q = developed()
    S = np.sqrt((q * q).sum(0))
    raw = emit_raw(q)
    jxx, jxy, jyy = decode_raw(raw)
    tr, coh, th = eigen_axis(jxx, jxy, jyy)
    m = S > 0.3
    check("trace is 1 everywhere", float(np.abs(tr - 1.0).max()), 1e-12)
    check("coherence equals min(S, 1)", float(np.abs(coh - np.minimum(S, 1.0)).max()), 1e-9)
    check("axis error where S > 0.3", float(axis_error(th, director(q))[m].max()), 1e-9)
    lam_min = 0.5 * tr - np.sqrt((0.5 * (jxx - jyy)) ** 2 + jxy ** 2)
    check("positive semi-definite (smallest eigenvalue >= 0)", float(max(0.0, -lam_min.min())), 1e-12)
    p = emit_packed(q)
    check("packed A equals min(S, 1)", float(np.abs(p[..., 3] - np.minimum(S, 1.0)).max()), 1e-12)
    check("packed B (trace) is 1", float(np.abs(p[..., 2] - 1.0).max()), 1e-15)
    check("packed axis error (rule 4 decode, 1e-7 bias) where S > 0.3",
          float(axis_error(decode_packed(p), director(q))[m].max()), 1e-6)
    c2, s2 = (p[..., 0] - 0.5) * 2.0, (p[..., 1] - 0.5) * 2.0
    check("packed cos2t, sin2t equal the raw tensor's (S > 0.3)",
          float(np.maximum(np.abs(c2 - np.cos(2 * th)), np.abs(s2 - np.sin(2 * th)))[m].max()), 1e-6)
    note("fraction of pixels with S > 1 (clamped)", float((S > 1).mean()))
    note("S max", float(S.max()))


def test_emission_float32_and_cores():
    """NF-001 float32 starting point 1e-5 (inferred); q = 0 decodes to coherence 0, no NaN (spec edge case)."""
    q = developed().astype(F32)
    S = np.sqrt((q.astype(np.float64) ** 2).sum(0))
    raw = emit_raw(q).astype(F32)
    jxx, jxy, jyy = decode_raw(raw.astype(np.float64))
    tr, coh, th = eigen_axis(jxx, jxy, jyy)
    m = S > 0.3
    check("float32: axis error where S > 0.3", float(axis_error(th, director(q.astype(np.float64)))[m].max()), 1e-5)
    check("float32: coherence error", float(np.abs(coh - np.minimum(S, 1.0))[m].max()), 1e-5)
    z = np.zeros((2, 4, 4))
    rz, pz = emit_raw(z), emit_packed(z)
    check("q = 0: raw finite", hard_ok(rz), 0.0)
    check("q = 0: packed finite", hard_ok(pz), 0.0)
    jxx, jxy, jyy = decode_raw(rz)
    check("q = 0: coherence 0", float(np.abs(eigen_axis(jxx, jxy, jyy)[1]).max()), 1e-6)
    check("q = 0: packed A is 0", float(np.abs(pz[..., 3]).max()), 0.0)
    big = np.stack([np.full((2, 2), 1.008), np.full((2, 2), 0.3)])   # |q| > 1 (spike: max 1.008)
    jxx, jxy, jyy = decode_raw(emit_raw(big))
    lmin = 0.5 * (jxx + jyy) - np.sqrt((0.5 * (jxx - jyy)) ** 2 + jxy ** 2)
    check("|q| > 1 clamped: still positive semi-definite", float(max(0.0, -lmin.min())), 1e-12)
    check("clamp_unit leaves |q| <= 1 alone", float(np.abs(clamp_unit(np.array([[0.3], [0.4]])) - np.array([[0.3], [0.4]])).max()), 1e-15)


# ---------------------------------------------------------------- flow and step closed forms
def test_flow_closed_form_oblique_mode():
    """Level C flow: for q1 = a cos(k.x) with kx = ky the force zeta (d_x q1, -d_y q1) is solenoidal, so
    u = force / (gamma + eta k^2) exactly (float64)."""
    n, dx, a, zeta = 64, 0.5, 0.3, 1.7
    sim = Nematic(n, dx)
    m = 3
    k1 = TWO = 2 * np.pi * m / (n * dx)
    ys, xs = np.mgrid[0:n, 0:n]
    ph = k1 * (xs * dx) + k1 * (ys * dx)
    q = np.stack([a * np.cos(ph), np.zeros((n, n))])
    ux, uy = sim.flow_field(q, zeta)
    den = sim.gam + sim.eta * 2 * k1 * k1
    ex = -zeta * a * k1 * np.sin(ph) / den
    ey = zeta * a * k1 * np.sin(ph) / den
    check("ux against the closed form", float(np.abs(ux - ex).max()), 1e-10)
    check("uy against the closed form", float(np.abs(uy - ey).max()), 1e-10)


def test_flow_zero_for_compressive_force_and_divergence_free():
    """A q1 mode varying along x only (fully compressive force) gives u = 0; u is divergence free for a
    developed state (spectral divergence, relative to |u| k)."""
    n = 64
    sim = Nematic(n)
    ys, xs = np.mgrid[0:n, 0:n]
    q = np.stack([0.4 * np.cos(2 * np.pi * 3 * xs / n), np.zeros((n, n))])
    ux, uy = sim.flow_field(q, 2.0)
    check("x-only q1 mode: u = 0", float(max(np.abs(ux).max(), np.abs(uy).max())), 1e-12)
    qd = developed()
    s2 = Nematic(N)
    uxh, uyh = s2.flow(s2.rf(qd), 2.0)
    div = s2.kx * uxh + s2.ky * uyh
    scale = float(np.abs(s2.kx * uxh).max()) + 1e-30
    check("spectral divergence of u, relative", float(np.abs(div).max() / scale), 1e-12)


def test_passive_single_mode_ratio():
    """zeta 0, tiny single mode: the scheme multiplies the amplitude by (1 + dt A)/(1 + dt K k^2)
    (cubic term is O(eps^3), eps = 1e-4)."""
    n, dx, dt, m = 64, 0.5, 0.3, 4
    sim = Nematic(n, dx)
    k = 2 * np.pi * m / (n * dx)
    ys, xs = np.mgrid[0:n, 0:n]
    q = np.stack([1e-4 * np.cos(k * xs * dx), np.zeros((n, n))])
    qn, ur = sim.step_C(q, dt, 0.0, 0.0)
    ratio = float(qn[0, 0, 0] / q[0, 0, 0])
    expect = (1 + dt * sim.A) / (1 + dt * sim.K * k * k)
    check("amplitude ratio", abs(ratio - expect), 1e-6)
    check("zeta 0: no flow", ur, 1e-15)


def test_symmetry_sign_flip():
    """Spec N6 (inferred there, tested here): step(-q, -zeta, -lambda) = -step(q, zeta, lambda) for both
    gradient schemes. If this fails the dial's sign choice is reopened."""
    q = developed()
    sim = Nematic(N)
    for grad in ("spectral", "fd"):
        for (z, l) in ((2.0, 0.0), (1.0, 1.0), (3.0, -0.7)):
            a, _ = sim.step_C(q, 0.1, z, l, grad)
            b, _ = sim.step_C(-q, 0.1, -z, -l, grad)
            check(f"zeta {z}, lambda {l}, grad {grad}: odd under (q, zeta, lambda) -> -", float(np.abs(a + b).max()), 1e-12)


def test_gradient_schemes_agree_at_small_wavenumber():
    """ADR-3 (a) against (b): on a smooth state the central-difference gradients of u equal the spectral
    ones to O(k^2 dx^2). A mode with k dx small: relative difference of the q step under 1e-2."""
    n, dx = 128, 0.5
    sim = Nematic(n, dx)
    ys, xs = np.mgrid[0:n, 0:n]
    k = 2 * np.pi * 2 / (n * dx)
    ph = k * (xs + ys) * dx          # integer mode numbers only: a non-integer one has a seam on the torus
    q = np.stack([0.6 * np.cos(ph), 0.5 * np.sin(2.0 * ph + 0.4)])
    a, _ = sim.step_C(q, 0.1, 2.0, 0.5, "spectral")
    b, _ = sim.step_C(q, 0.1, 2.0, 0.5, "fd")
    rel = float(np.abs(a - b).max() / np.abs(a - q).max())
    check("fd vs spectral step difference over the step's size", rel, 1e-2)


# ---------------------------------------------------------------- dynamics (T021, T023, T024)
def test_equal_defect_counts_and_level_b_settles():
    """US2: + and - counts equal at every record (net charge zero on a torus), spike claim 1; level B ends
    at 0 defects with S = 1 (spike: 128^2 seed 2 at t = 100; seeds 0, 1 by t = 1000)."""
    sim = Nematic(N)
    q, ser = run_C(sim, seed_noise(N, 0), 0.05, 60.0, 2.0, 0.0, rec=5.0)
    check("level C: counts equal at every record", float(any(a != b for a, b in zip(ser["np"], ser["nm"]))), 0.0)
    for seed in (0, 1, 2):
        qb = seed_noise(N, seed)
        eq = True
        for i in range(2000):        # dt 0.5, T = 1000
            qb = sim.step_B(qb, 0.5)
            if i % 100 == 0:
                a, b = defect_counts(qb)
                eq = eq and a == b
        S = float(np.sqrt((qb * qb).sum(0)).mean())
        check(f"level B seed {seed}: counts equal at records", float(not eq), 0.0)
        check(f"level B seed {seed}: 0 defects at t = 1000", float(sum(defect_counts(qb))), 0.0)
        check(f"level B seed {seed}: S = 1", abs(S - 1.0), 1e-3)


def test_passive_control_decays():
    """US2-2: zeta 0 from a developed zeta 2 state: count below a quarter of the start by t = 100 and not
    larger at t = 300 (spike: 46 to 4 by t = 100, claim 7). The start is this mirror's own developed state."""
    q0 = developed()
    n0 = sum(defect_counts(q0))
    sim = Nematic(N)
    q, ser = run_C(sim, q0, 0.1, 300.0, 0.0, 0.0, rec=50.0)
    t = np.array(ser["t"])
    cnt = np.array(ser["np"]) + np.array(ser["nm"])
    n100 = int(cnt[np.argmin(np.abs(t - 100))])
    n300 = int(cnt[-1])
    note("passive: start / t=100 / t=300", f"{n0} / {n100} / {n300}")
    check("t = 100 count under a quarter of the start", float(n100 > 0.25 * n0), 0.0)
    check("t = 300 count not above t = 100", float(n300 > n100), 0.0)


def test_cap_rule_values_and_monotone():
    """Spec N8: dt_eff = min(rate, 0.2, 0.4 / (zeta (1 + |lambda|))). Values worked by hand."""
    check("zeta 0 -> the 0.2 ceiling (Matt 2026-11-27)", abs(dt_eff(1.0, 0.0, 0.0) - 0.2), 1e-15)
    check("zeta 2, lambda 0 -> 0.2", abs(dt_eff(1.0, 2.0, 0.0) - 0.2), 1e-15)
    check("zeta 2, lambda 1 -> 0.1", abs(dt_eff(1.0, 2.0, 1.0) - 0.1), 1e-15)
    check("zeta 4, lambda -1 -> 0.05", abs(dt_eff(1.0, 4.0, -1.0) - 0.05), 1e-15)
    check("a small rate wins", abs(dt_eff(0.05, 2.0, 0.0) - 0.05), 1e-15)
    zs = np.linspace(0.0, 4.0, 41)
    ds = [dt_eff(1.0, z, 0.0) for z in zs]
    check("more activity never raises dt_eff", float(max(np.diff(ds)) > 1e-15), 0.0)


def test_bounded_at_the_cap():
    """US3-2 / FR-009: from a developed state, 300 steps at the cap rule in float32 stay finite and under
    |q| 1.6 over a (zeta, lambda) grid; with the containment clamp the state never exceeds it."""
    q0 = developed().astype(F32)
    for z in (0.5, 2.0, 4.0):
        for l in (-1.0, 0.0, 1.0):
            sim = Nematic(N, dtype=F32)
            q = q0.copy()
            dt = dt_eff(1.0, z, l)
            mx = 0.0
            for _ in range(300):
                q, _u = sim.step_C(q, dt, z, l)
                q = contain(q)
                mx = max(mx, float(np.abs(q).max()))
            check(f"zeta {z}, lambda {l}, dt {dt:.3f}: finite", hard_ok(q), 0.0)
            check(f"zeta {z}, lambda {l}: |q| max {mx:.3f} under 1.6", float(mx > 1.6), 0.0)


def test_defect_density_rises_with_zeta():
    """US3-1: at the shipped cap, late defect count rises with zeta (spike, lambda 0: 15.6, 28, 49, 93 at
    zeta 0.5, 1, 2, 4, claim 11). One seed, 150 time units, mean over the last 50."""
    means = []
    for z in (0.5, 1.0, 2.0, 4.0):
        sim = Nematic(N)
        dt = dt_eff(1.0, z, 0.0)
        q, ser = run_C(sim, seed_noise(N, 0), dt, 150.0, z, 0.0, rec=5.0)
        t = np.array(ser["t"])
        cnt = np.array(ser["np"]) + np.array(ser["nm"])
        means.append(float(cnt[t >= 100].mean()))
        check(f"zeta {z}: not blown up", float(ser["blew"]), 0.0)
    note("late counts at zeta 0.5, 1, 2, 4", ", ".join(f"{m:.1f}" for m in means))
    check("counts strictly increase with zeta", float(any(b <= a for a, b in zip(means, means[1:]))), 0.0)


# ---------------------------------------------------------------- containment and seed (T029)
def test_containment_and_zero_state():
    """US6-2 / FR-008, FR-009: non-finite zapped and clamped; an exactly zero texel takes the noise; q = 0
    is a fixed point of the unreseeded step (all terms vanish)."""
    q = np.zeros((2, 4, 4))
    q[0, 1, 1] = np.nan
    q[1, 2, 2] = np.inf
    q[0, 3, 3] = 50.0
    c = contain(q)
    check("contain: finite", hard_ok(c), 0.0)
    check("contain: nan and inf became 0", float(abs(c[0, 1, 1]) + abs(c[1, 2, 2])), 0.0)
    check("contain: clamp", abs(float(c[0, 3, 3]) - 1.5), 1e-15)
    noise = seed_noise(4, 3)
    z = np.zeros((2, 4, 4))
    z[:, 0, 0] = (0.2, 0.1)
    r = reseed_zero(z, noise)
    check("self-heal keeps nonzero texels", float(np.abs(r[:, 0, 0] - z[:, 0, 0]).max()), 0.0)
    check("self-heal reseeds exact zeros", float(np.abs(r[:, 1, 1] - noise[:, 1, 1]).max()), 0.0)
    sim = Nematic(16)
    qn, _ = sim.step_C(np.zeros((2, 16, 16)), 0.3, 2.0, 0.5)
    check("q = 0 is a fixed point", float(np.abs(qn).max()), 0.0)


def test_seed_statistics():
    """N7: both seed shapes have mean 0 and std 0.1 (uniform half-width 0.1 sqrt 3)."""
    for shape in ("gauss", "uniform"):
        q = seed_noise(256, 1, 0.1, shape)
        check(f"{shape}: std 0.1", abs(float(q.std()) - 0.1), 2e-3)
        check(f"{shape}: mean 0", abs(float(q.mean())), 2e-3)
    check("uniform is bounded by 0.1 sqrt 3", float(np.abs(seed_noise(256, 1, 0.1, 'uniform')).max() > 0.1 * np.sqrt(3) + 1e-12), 0.0)


# ---------------------------------------------------------------- level A and the look (T028)
def test_kinematic_field_closed_form_and_winding():
    """US4-1: phi = theta0 + sum s_i atan2(...) exactly (mod 180 degrees), winding +1 at the +1/2 and -1 at
    the -1/2 defect, zero net interior charge, S small at the cores."""
    n = 128
    defects = [(0.3, 0.5, 0.5), (0.7, 0.5, -0.5)]
    q = kinematic_q(n, defects, theta0=0.2)
    ys, xs = np.mgrid[0:n, 0:n]
    x, y = (xs + 0.5) / n, (ys + 0.5) / n
    phi = 0.2 + 0.5 * np.arctan2(y - 0.5, x - 0.3) - 0.5 * np.arctan2(y - 0.5, x - 0.7)
    S = np.sqrt((q * q).sum(0))
    m = S > 0.5
    check("director equals the closed form (mod pi)", float(np.abs(wrap(2 * (director(q) - phi)) / 2)[m].max()), 1e-9)
    w = winding(q)
    inner = np.zeros_like(w, bool)
    inner[3:-3, 3:-3] = True
    check("exactly two interior defects", abs(float((np.abs(w) > 0.5)[inner].sum()) - 2.0), 0.0)
    check("interior charge sums to 0", abs(float(w[inner].sum())), 0.0)
    ip = np.argwhere((w > 0.5) & inner)[0]
    im = np.argwhere((w < -0.5) & inner)[0]
    check("+1/2 core near x = 0.3", abs((ip[1] + 1) / n - 0.3), 1.5 / n)
    check("-1/2 core near x = 0.7", abs((im[1] + 1) / n - 0.7), 1.5 / n)
    check("S at the cores is small", float(max(S[ip[0], ip[1]], S[im[0], im[1]])), 0.12)


def test_schlieren_matches_sin_squared():
    """US5: I = S^2 sin^2(2 (phi - pol)); zero where the director is parallel to the polarizer; at most S^2."""
    q = developed()
    S = np.sqrt((q * q).sum(0))
    Sc = np.minimum(S, 1.0)
    phi = director(q)
    for pol in (0.0, 0.3, 1.1):
        I = schlieren(q, pol)
        check(f"pol {pol}: equals S^2 sin^2(2(phi - pol))", float(np.abs(I - Sc ** 2 * np.sin(2 * (phi - pol)) ** 2).max()), 1e-12)
        check(f"pol {pol}: bounded by S^2", float((I > Sc ** 2 + 1e-12).any()), 0.0)
    q1 = np.zeros((2, 1, 1))
    q1[:, 0, 0] = (np.cos(0.6), np.sin(0.6))        # phi = 0.3
    check("director parallel to the polarizer: dark", float(schlieren(q1, 0.3).max()), 1e-15)
    check("director at 45 degrees to it: bright", abs(float(schlieren(q1, 0.3 + np.pi / 4).max()) - 1.0), 1e-12)


def test_render_stage_phase1_properties():
    """Phase 1 render stage (codebox_enc.gen mirrored): outlets are consistent with ADR-1, the pair geometry is
    charge-neutral, the clock paths are closed (ph and ph + 1 are the same frame), and bypass gives the neutrals."""
    from nematic_mirror import encode_outlets, kinematic_render
    h, w = 72, 128
    for nd in (1, 2, 4):
        q = kinematic_render(h, w, nd, 0.37)
        raw, packed, sch = encode_outlets(q, 20.0)
        jxx, jxy, jyy = decode_raw(raw)
        tr, coh, th = eigen_axis(jxx, jxy, jyy)
        S = np.minimum(np.sqrt((q * q).sum(0)), 1.0)
        m = S > 0.3
        check(f"defects {nd}: trace 1", float(np.abs(tr - 1).max()), 1e-12)
        check(f"defects {nd}: coherence = S", float(np.abs(coh - S).max()), 1e-6)
        check(f"defects {nd}: axis = director", float(axis_error(th, director(q))[m].max()), 1e-6)
        check(f"defects {nd}: packed A = S", float(np.abs(packed[..., 3] - S).max()), 1e-12)
        check(f"defects {nd}: schlieren in [0, 1]", float(max(0.0, -sch[..., 0].min(), sch[..., 0].max() - 1.0)), 1e-12)
        w_ = winding(q)
        inner = np.zeros_like(w_, bool)
        inner[3:-3, 3:-3] = True
        check(f"defects {nd}: interior charge 0", abs(float(w_[inner].sum())), 0.0)
        check(f"defects {nd}: {2 * nd} interior defects", abs(float((np.abs(w_) > 0.5)[inner].sum()) - 2 * nd), 0.0)
    a, b = kinematic_render(h, w, 3, 0.25), kinematic_render(h, w, 3, 1.25)
    check("ph and ph + 1 give the same frame", float(np.abs(a - b).max()), 1e-6)
    r, p, s = encode_outlets(a, 0.0, 1.0)
    check("bypass raw is (0, 0.5, 0, 1)", float(np.abs(r - np.array([0, 0.5, 0, 1.0])).max()), 0.0)
    check("bypass packed is (0.5, 0.5, 0, 0)", float(np.abs(p - np.array([0.5, 0.5, 0, 0])).max()), 0.0)
    check("bypass schlieren is black, A = 1", float(np.abs(s - np.array([0, 0, 0, 1.0])).max()), 0.0)
    q0 = kinematic_render(h, w, 1, 0.0)
    q1 = kinematic_render(h, w, 1, 0.1)
    check("the pair moves with ph (a frame differs)", float(np.abs(q0 - q1).max() < 0.05), 0.0)


def test_chain_stages_equal_the_monolithic_step():
    """Phase 3: the stage-by-stage chain (fwd, flow, inv, rhs, fwd, upd, inv, nl) equals Nematic.step_C(grad='fd')
    on a developed state, apart from the Nyquist convention (operator wavenumbers zeroed at the Nyquist bin, as
    f_vf_fluid) and the containment clamp. Tolerance 1e-4 (the Nyquist content of a developed field is tiny)."""
    from nematic_mirror import pack, step_chain
    q = developed()
    sim = Nematic(N)
    L = N * 0.5
    for (z, l, dt) in ((2.0, 0.0, 0.2), (1.0, 1.0, 0.2), (4.0, -1.0, 0.05)):
        ref, _ = sim.step_C(q, dt, z, l, "fd")
        out = step_chain(pack(q[0], q[1]), dt, z, l, 0.1, L)
        got = np.stack([out[..., 0], out[..., 2]])
        check(f"zeta {z}, lambda {l}, dt {dt}: chain vs step_C(fd)", float(np.abs(got - ref).max()), 1e-4)


def test_stage_closed_forms():
    """Stages against closed forms: forward then inverse DFT is the identity; upd on a single mode is the
    implicit factor 1 / (1 + dt k^2); the flow stage reproduces the oblique-mode closed form u = f / (gam + k^2)."""
    from nematic_mirror import pack, stage_flow, stage_fwd, stage_inv_real, stage_upd
    n, L = 64, 32.0
    rng = np.random.default_rng(5)
    a, b = rng.normal(size=(n, n)), rng.normal(size=(n, n))
    rt = stage_inv_real(stage_fwd(pack(a, b)))
    check("fwd then inv is the identity", float(np.abs(rt[..., 0] - a).max() + np.abs(rt[..., 2] - b).max()), 1e-12)
    ys, xs = np.mgrid[0:n, 0:n]
    m = 3
    k1 = 2 * np.pi * m / L
    ph = k1 * (xs + ys) * (L / n)
    q1 = 0.3 * np.cos(ph)
    st = pack(q1, np.zeros_like(q1))
    fu = stage_inv_real(stage_flow(stage_fwd(st), 1.7, 0.1, L))
    den = 0.1 + 2 * k1 * k1
    check("flow stage ux closed form", float(np.abs(fu[..., 0] - (-1.7 * 0.3 * k1 * np.sin(ph) / den)).max()), 1e-10)
    check("flow stage uy closed form", float(np.abs(fu[..., 2] - (1.7 * 0.3 * k1 * np.sin(ph) / den)).max()), 1e-10)
    kk = 2 * np.pi * 4 / L
    mode = pack(1e-3 * np.cos(kk * xs * (L / n)), np.zeros((n, n)))
    up = stage_inv_real(stage_upd(stage_fwd(mode), 0.2, L))
    check("upd on a single mode", float(np.abs(up[..., 0] - mode[..., 0] / (1 + 0.2 * kk * kk)).max()), 1e-12)


def test_chain_run_is_alive_float32():
    """US2: the chain run for 300 steps at the Param-derived step stays bounded, finite, and keeps defects with
    equal counts (zeta 2, lambda 0, rate 0.2, dt = 0.2)."""
    from nematic_mirror import dt_frame, pack, step_chain
    q = developed()
    st = pack(q[0], q[1]).astype(F32)
    dt = dt_frame(0.2, 2.0, 0.0)
    check("dt_frame at zeta 2, rate 0.2", abs(dt - 0.2), 1e-15)
    for _ in range(300):
        st = step_chain(st, dt, 2.0, 0.0, 0.1, 64.0).astype(F32)
    qq = np.stack([st[..., 0], st[..., 2]]).astype(np.float64)
    check("finite", hard_ok(qq), 0.0)
    a, b = defect_counts(qq)
    note("defects after 300 chain steps (+ and -)", f"{a} {b}")
    check("equal counts", float(a != b), 0.0)
    check("population alive (> 15)", float(a + b <= 15), 0.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
