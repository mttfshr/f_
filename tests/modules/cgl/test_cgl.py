"""test_cgl.py -- tier-1 NumPy mirror tests for the not-yet-built f_cgl module (tasks T012 to T018).

Spec: .specify/stable/f_cgl/spec.md. Expected values come from closed forms or from the spike's
observations (ideas/f_cgl.md "Spike result"), never from the mirror's own functions.

Independent references used:
  - the linear eigenvalue of the uniform state, two ways: the spike's hand-derived 2x2 matrix, and
    a finite-difference Jacobian of the right-hand side (so the hand derivation is checked, not
    just the integrator against itself);
  - an RK4 integration of the pointwise cubic ODE;
  - np.fft in float64 (the pass_dft chain is tied to it at N = 32);
  - the spike's own integrator, imported by file path (ideas/f_cgl_spike.py make_stepper);
  - the atan2 route for the cosine palette; a plane wave for the gradient view; a hand-built
    vortex pair for the defect count;
  - the fixed point of the one-step map on the uniform state, derived by hand in this file's
    test_US1_uniform_state_fixed_point (and compared with the amplitudes T006 observed).

Tolerance notes (all recorded here, T019): growth-rate agreement 1e-4 absolute (the spike's worst
observed error was 7e-5 in 7 of 8 cases); RK4 and frame equivalences 1e-10 to 1e-8 (float64);
float32 stage checks 1e-4 to 5e-6 (starting values, inferred; recalibrate at the first runs).
Slow tests (regimes, KS link) are marked @slow and run only with BENCH_SLOW=1.

Run:  tests/run.sh -q tests/modules/cgl/test_cgl.py
"""
import importlib.util
import sys

import numpy as np

import paths
from harness import check, note, run, slow  # noqa: E402
from cgl_mirror import (F32, Params, A_CAP, cgl_frame, cubic_exact, defects, derive_c3,  # noqa: E402
                        fwd_dft, from_complex, inv_dft_complex, kgrid2, k2_tex, lin_factor,
                        look_encode, nonlinear_stage, pass_stage, palette, phase_current,
                        ref_merged_step, ref_strang_step, seed_noise, seed_values, spec_stage,
                        strang_readout, to_complex, upsample_periodic, vec_encode)

N = 32
L = 50.0


def _spike():
    sp = importlib.util.spec_from_file_location("cglspike", str(paths.REPO / "ideas" / "f_cgl_spike.py"))
    m = importlib.util.module_from_spec(sp)
    sp.loader.exec_module(m)
    return m


def _noise_field(n, seed=1, amp=0.5):
    r = np.random.default_rng(seed)
    return amp * (r.standard_normal((n, n)) + 1j * r.standard_normal((n, n)))


# ------------------------------------------------------------------ T012 linear stage

SPIKE_CASES = [(1.0, -1.4, 2), (1.0, -1.4, 4), (2.0, -1.0, 2), (2.0, -1.0, 3), (1.0, 0.5, 2),
               (0.5, 1.0, 3), (3.0, -0.2, 2), (3.0, -0.5, 4)]     # the spike's list, eighth case replaced as it did


def _growth_rate(c1, c3, m, n=128, Ldom=100.0, dt=0.1, rot=True):
    """Measured growth rate of a plane perturbation of the uniform state (spike linear_check)."""
    k2 = kgrid2(n, Ldom)
    k = 2 * np.pi * m / Ldom
    x = np.arange(n) * (Ldom / n)
    X = np.ones((n, 1)) * x[None, :]
    A = np.ones((n, n), complex) * (1 + 1e-6 * np.cos(k * X)) * np.exp(1j * 1e-6 * np.cos(k * X))
    ts, amps = [], []
    for s in range(1, 601):
        A = ref_strang_step(A, k2, c1, c3, dt, rot=rot)
        if s % 10 == 0:
            ref = 1.0 if rot else np.exp(-1j * c3 * s * dt)
            lg = np.fft.fft2(np.log(A / ref))[0, m]
            ts.append(s * dt)
            amps.append(abs(lg))
    ts, amps = np.array(ts), np.array(amps)
    sel = (ts > 20) & (ts < 50)
    return np.polyfit(ts[sel], np.log(amps[sel]), 1)[0], k


def test_US1_growth_rate_matches_closed_form_eigenvalue():
    """T012: numeric growth rate vs the spike's closed-form eigenvalue, co-rotating frame (D14)."""
    worst = 0.0
    for c1, c3, m in SPIKE_CASES:
        rate, k = _growth_rate(c1, c3, m)
        M = np.array([[-(2 + k * k), c1 * k * k], [-(c1 * k * k + 2 * c3), -k * k]])
        ev = np.linalg.eigvals(M).real.max()
        worst = max(worst, abs(rate - ev))
    note("worst abs error over the 8 spike cases", f"{worst:.2e}")
    check("growth rate vs eigenvalue, worst of 8 cases", worst, 1e-4)


def test_US1_lab_and_rotating_frame_growth_rates_agree():
    """T012: a gauge change must not alter growth rates."""
    worst = 0.0
    for c1, c3, m in SPIKE_CASES[:4]:
        worst = max(worst, abs(_growth_rate(c1, c3, m, rot=True)[0] - _growth_rate(c1, c3, m, rot=False)[0]))
    check("rotating vs lab growth rate, worst of 4 cases", worst, 1e-6)


def test_US1_eigenvalue_formula_matches_finite_difference_jacobian():
    """T012 independent route: the 2x2 matrix is hand-derived in the spike. Here the Jacobian of the
    pointwise part is differentiated numerically, the diffusion part added as the real 2x2 matrix of
    multiplication by -(1 + i c1) k^2, and the eigenvalues compared."""
    def g(b, c3):                                    # pointwise right-hand side of the rotating-frame equation
        B = b[0] + 1j * b[1]
        r = (1 + 1j * c3) * B - (1 + 1j * c3) * abs(B) ** 2 * B
        return np.array([r.real, r.imag])
    worst = 0.0
    for c1, c3, m in SPIKE_CASES:
        k = 2 * np.pi * m / 100.0
        h = 1e-6
        J = np.zeros((2, 2))
        for j in range(2):
            e = np.zeros(2)
            e[j] = h
            J[:, j] = (g(np.array([1.0, 0.0]) + e, c3) - g(np.array([1.0, 0.0]) - e, c3)) / (2 * h)
        D = np.array([[-k * k, c1 * k * k], [-c1 * k * k, -k * k]])
        M = np.array([[-(2 + k * k), c1 * k * k], [-(c1 * k * k + 2 * c3), -k * k]])
        e1 = np.sort(np.linalg.eigvals(J + D).real)
        e2 = np.sort(np.linalg.eigvals(M).real)
        worst = max(worst, float(np.abs(e1 - e2).max()))
    check("eigenvalues: finite-difference Jacobian vs spike matrix", worst, 1e-7)


# ------------------------------------------------------------------ T013 cubic step

def test_US1_cubic_step_matches_rk4_and_closed_forms():
    """T013: the exact per-texel cubic step against RK4 of dA/dt = -(1 + i c3)|A|^2 A."""
    rng = np.random.default_rng(3)
    A0 = (rng.standard_normal(200) + 1j * rng.standard_normal(200)) * 0.8
    c3, dt = -1.7, 0.2
    A = A0.copy()
    f = lambda a: -(1 + 1j * c3) * abs(a) ** 2 * a
    n = 2000
    h = dt / n
    for _ in range(n):
        k1 = f(A); k2 = f(A + h / 2 * k1); k3 = f(A + h / 2 * k2); k4 = f(A + h * k3)
        A = A + h / 6 * (k1 + 2 * k2 + 2 * k3 + k4)
    ex = cubic_exact(A0, dt, c3)
    check("exact cubic step vs RK4", float(np.abs(ex - A).max()), 1e-8)
    check("|A|^2 -> |A|^2 / (1 + 2|A|^2 dt)",
          float(np.abs(abs(ex) ** 2 - abs(A0) ** 2 / (1 + 2 * abs(A0) ** 2 * dt)).max()), 1e-12)
    ph = np.angle(ex / A0)
    want = -(c3 / 2) * np.log(1 + 2 * abs(A0) ** 2 * dt)
    check("phase shift -(c3/2) ln(1 + 2|A|^2 dt)", float(np.abs(np.angle(np.exp(1j * (ph - want)))).max()), 1e-12)
    check("A = 0 unchanged", float(abs(cubic_exact(np.zeros(1, complex), dt, c3)[0])), 0.0)
    ph0 = np.angle(cubic_exact(A0, dt, 0.0) / A0)
    check("c3 = 0 keeps the phase", float(np.abs(ph0).max()), 1e-12)


def test_US1_float32_nl_stage_matches_float64():
    """T013/T018: the float32 nl stage against the float64 cubic step (containment inactive)."""
    A0 = _noise_field(N, 4, 0.7)
    t = from_complex(A0)
    out = nonlinear_stage(t, 0.1, -1.2)
    ref = cubic_exact(to_complex(t), 0.1, -1.2)
    check("nl stage float32 vs float64", float(np.abs(to_complex(out) - ref).max()), 5e-6)


# ------------------------------------------------------------------ T014 frame and splitting

def test_US1_mirror_reproduces_the_spike_integrator():
    """T014 cross-check: the lab-frame port equals ideas/f_cgl_spike.py make_stepper (float64 roundoff)."""
    sp = _spike()
    n, Ld, c1, c3, dt = 32, 50.0, 1.3, -0.9, 0.1
    step = sp.make_stepper(c1, c3, dt, n, Ld)
    k2 = kgrid2(n, Ld)
    A = B = _noise_field(n, 5)
    for _ in range(50):
        A = step(A)
        B = ref_strang_step(B, k2, c1, c3, dt, rot=False)
    check("lab-frame port vs the spike's stepper, 50 steps", float(np.abs(A - B).max()), 1e-11)
    plus, minus = sp.defects(A)
    check("defect counts agree with the spike's defects()", float(abs(plus - defects(A)[0]) + abs(minus - defects(A)[1])), 0.0)


def test_US1_rotating_frame_equals_lab_frame_up_to_global_phase():
    """T014a (D14): B_n exp(-i c3 n dt) equals the lab-frame Strang state, to roundoff."""
    n, c1, c3, dt = 32, 2.0, -1.0, 0.1
    k2 = kgrid2(n, L)
    A = _noise_field(n, 6)
    B = A.copy()
    steps = 200
    for _ in range(steps):
        A = ref_strang_step(A, k2, c1, c3, dt, rot=False)
        B = ref_strang_step(B, k2, c1, c3, dt, rot=True)
    err = float(np.abs(A - B * np.exp(-1j * c3 * steps * dt)).max())
    check("lab vs rotating frame (times exp(-i c3 t)), 200 steps", err, 1e-9)
    check("|A| identical in both frames", float(np.abs(np.abs(A) - np.abs(B)).max()), 1e-9)


def test_US1_merged_scheme_equals_strang_mid_step_state():
    """T014b (D15): from Y0 = L(-dt/2) X0 the merged scheme gives the Strang mid-step state P_n
    (the state right after the cubic step in Strang step n), to roundoff."""
    n, c1, c3, dt = 32, 2.0, -1.0, 0.1
    k2 = kgrid2(n, L)
    X = _noise_field(n, 7)
    Y = np.fft.ifft2(np.fft.fft2(X) * lin_factor(k2, c1, c3, -dt / 2, True))
    worst = 0.0
    for _ in range(100):
        h = lin_factor(k2, c1, c3, dt / 2, True)
        P = cubic_exact(np.fft.ifft2(np.fft.fft2(X) * h), dt, c3)
        X = np.fft.ifft2(np.fft.fft2(P) * h)
        Y = ref_merged_step(Y, k2, c1, c3, dt)
        worst = max(worst, float(np.abs(Y - P).max()))
    check("merged scheme vs Strang mid-step state, 100 steps", worst, 1e-9)
    # and the Strang state is the half-step readout of the carried state
    h = lin_factor(k2, c1, c3, dt / 2, True)
    check("X = L(dt/2) P", float(np.abs(np.fft.ifft2(np.fft.fft2(Y) * h) - X).max()), 1e-9)


def test_US1_uniform_state_fixed_point():
    """T015, with a correction found while writing it. The uniform state is a fixed point of the
    Strang one-step map, but at amplitude X* = sqrt(sinh(dt) / dt) (hand derivation: the map on
    |A| = a gives a e^dt / sqrt(1 + 2 a^2 e^dt dt); set equal to a), not at 1; the phase is
    exactly static in the rotating frame. The merged scheme's CARRIED state P = X* e^(-dt/2): an
    amplitude offset of about -dt/2 in the displayed state (0.95 at dt = 0.1). T006 observed mean
    |A| of 1.0008, 1.0033, 1.0074, 1.0133 at dt 0.1 to 0.4 in phase turbulence; X* below matches."""
    c1, c3, k2 = 2.0, -1.0, kgrid2(16, L)
    for dt in (0.1, 0.2, 0.3, 0.4):
        xs = np.sqrt(np.sinh(dt) / dt)
        A = np.full((16, 16), xs, complex)
        for _ in range(50):
            A = ref_strang_step(A, k2, c1, c3, dt, rot=True)
        check(f"Strang fixed point amplitude, dt {dt}", float(np.abs(A - xs).max()), 1e-12)
        P = np.full((16, 16), xs * np.exp(-dt / 2), complex)
        for _ in range(50):
            P = ref_merged_step(P, k2, c1, c3, dt)
        check(f"merged carried state fixed point P = X e^(-dt/2), dt {dt}", float(np.abs(P - xs * np.exp(-dt / 2)).max()), 1e-12)
    for dt, seen in ((0.1, 1.0008), (0.2, 1.0033), (0.3, 1.0074), (0.4, 1.0133)):
        check(f"X* vs the amplitude T006 observed, dt {dt}", abs(float(np.sqrt(np.sinh(dt) / dt)) - seen), 3e-4)


def test_US2_k0_bin_factor_and_not_zeroed():
    """T015 (D17): the k = 0 bin is multiplied by exp(dt) exp(i c3 dt) and is not zeroed."""
    c1, c3, dt = 2.0, -1.0, 0.1
    t = from_complex(np.full((N, N), 0.7 + 0.2j))
    ah = spec_stage(fwd_dft(t), dt, L, c1, c3)
    dc = (ah[0, 0, 0] + 1j * ah[0, 0, 1]) / (N * N)
    want = (0.7 + 0.2j) * np.exp(dt) * np.exp(1j * c3 * dt)
    check("k = 0 bin factor", float(abs(dc - want)), 2e-6)


def test_US2_uniform_seed_stays_uniform_on_the_stable_side():
    """T015 (spike: uniform from a near-uniform start at every point with eps >= 0, T = 600)."""
    n = 32
    for c1, eps in ((1.0, 0.2), (2.0, 0.2), (3.0, 0.0), (4.0, 0.2)):
        c3 = (eps - 1) / c1
        k2 = kgrid2(n, L)
        r = np.random.default_rng(1)
        A = 1.0 + 0.05 * (r.standard_normal((n, n)) + 1j * r.standard_normal((n, n)))
        for _ in range(3000):
            A = ref_merged_step(A, k2, c1, c3, 0.2)
        spread = float(np.abs(A).std())
        check(f"|A| spread after T = 600, c1 {c1}, eps {eps}", spread, 1e-3)
        check(f"no defects, c1 {c1}, eps {eps}", float(sum(defects(A))), 0.0)


# ------------------------------------------------------------------ T016 regimes (fast parts)

def test_US1_defect_counter_on_a_hand_built_vortex_pair():
    """T016a: a vortex-antivortex pair gives exactly one + and one - (closed form, not a dynamics number)."""
    n = 64
    y, x = np.mgrid[0:n, 0:n] + 0.5
    th = np.arctan2(y - 32, x - 24) - np.arctan2(y - 32, x - 40)
    p, m = defects(np.exp(1j * th))
    check("one + and one - defect", float(abs(p - 1) + abs(m - 1)), 0.0)


def test_US1_equal_plus_and_minus_counts_at_every_sample():
    """T016a (spike: equal in all 308 runs): a white start at two spike points, sampled through the run."""
    n = 48
    for c1, c3 in ((1.0, -0.5), (0.5, -1.5)):
        k2 = kgrid2(n, 40.0)
        A = _noise_field(n, 2, 0.5)
        bad = 0
        for s in range(1, 401):
            A = ref_merged_step(A, k2, c1, c3, 0.1)
            if s % 20 == 0:
                p, m = defects(A)
                bad += (p != m)
        check(f"unequal + and - samples, c1 {c1}, c3 {c3}", float(bad), 0.0)


def test_US1_conjugation_symmetry():
    """T016b: (c1, c3) -> (-c1, -c3) is complex conjugation: the run from the conjugate start is
    the conjugate field (a closed form)."""
    n, dt = 32, 0.1
    k2 = kgrid2(n, L)
    A0 = _noise_field(n, 8)
    A, B = A0.copy(), np.conj(A0)
    for _ in range(100):
        A = ref_merged_step(A, k2, 1.5, -2.0, dt)
        B = ref_merged_step(B, k2, -1.5, 2.0, dt)
    check("conjugate run equals the conjugate field", float(np.abs(B - np.conj(A)).max()), 1e-10)


def test_US1_carried_state_amplitude_offset_and_gain_compensation():
    """Phase 0 finding (D15a candidate): the merged scheme carries P, not the Strang state X = L(dt/2) P.
    At the uniform state |P| = |X| e^(-dt/2) (0.95 at dt 0.1). A global gain e^(dt/2) on the readout is
    exact there; this records how well it holds in a PT and a DT field. Measured numbers are printed;
    tolerances are loose on purpose (set after the first run, inferred)."""
    n, dt = 48, 0.1
    k2 = kgrid2(n, 40.0)
    for c1, c3, start in ((1.0, -1.2, "near1"), (2.0, -1.0, "white")):
        r = np.random.default_rng(1)
        z = r.standard_normal((n, n)) + 1j * r.standard_normal((n, n))
        A = 0.5 * z if start == "white" else 1.0 + 0.05 * z
        Y = np.fft.ifft2(np.fft.fft2(A) * lin_factor(k2, c1, c3, -dt / 2, True))
        for _ in range(300):
            Y = ref_merged_step(Y, k2, c1, c3, dt)
        X = np.fft.ifft2(np.fft.fft2(Y) * lin_factor(k2, c1, c3, dt / 2, True))
        raw = float(np.abs(np.abs(X) - np.abs(Y)).mean())
        comp = float(np.abs(np.abs(X) - np.exp(dt / 2) * np.abs(Y)).mean())
        note(f"{start}: mean ||X|-|P|| raw, with gain e^(dt/2)", f"{raw:.4f}, {comp:.4f}")
        check(f"{start}: the gain reduces the offset", float(comp >= raw), 0.0)
        check(f"{start}: residual after the gain", comp, 0.15)


# ------------------------------------------------------------------ T017 encodes

def test_US3_palette_matches_the_atan2_route():
    """T017: the cosine palette from (Re, Im) by angle addition equals 0.5 + 0.5 cos(phi - 2 pi j / 3)
    computed through atan2 (independent), over a ring of phases."""
    ph = np.linspace(-np.pi, np.pi, 361)[:-1]
    t = np.zeros((1, ph.size, 4), F32)
    t[0, :, 0], t[0, :, 1] = 0.8 * np.cos(ph), 0.8 * np.sin(ph)
    out = look_encode(t, L, "phase")
    worst = 0.0
    for j in range(3):
        want = 0.5 + 0.5 * np.cos(np.arctan2(0.8 * np.sin(ph), 0.8 * np.cos(ph)) - 2 * np.pi * j / 3)
        worst = max(worst, float(np.abs(out[0, :, j] - want).max()))
    check("Phase view vs atan2 palette", worst, 5e-6)
    hl = look_encode(t, L, "hue_luma")
    check("Hue+Luma is the palette times |A|", float(np.abs(hl[0, :, 0] - out[0, :, 0] * 0.8).max()), 5e-6)


def test_US3_amplitude_view_and_finite_at_zero():
    """T017 US3-2: Amplitude is clamp(|A|); every view is finite at A = 0 and at tiny |A|."""
    t = np.zeros((4, 4, 4), F32)
    t[0, 0, 0], t[0, 0, 1] = 0.3, 0.4
    t[1, 1, 0], t[1, 1, 1] = 3.0, 4.0
    t[2, 2, 0] = 1e-30
    amp = look_encode(t, L, "amplitude")
    check("|A| = 0.5 maps to 0.5", abs(float(amp[0, 0, 0]) - 0.5), 1e-6)
    check("|A| = 5 clamps to 1", abs(float(amp[1, 1, 0]) - 1.0), 0.0)
    bad = 0
    for v in ("hue_luma", "phase", "amplitude", "gradient"):
        o = look_encode(t, L, v, twist=3, gain=2.0)
        bad += int(not np.isfinite(o).all())
    check("non-finite outputs over all views at A = 0", float(bad), 0.0)
    check("black A = 1 at bypass", float(np.abs(look_encode(t, L, "hue_luma", bypass=1.0)[..., :3]).max()), 0.0)
    check("bypass alpha is 1", float(abs(look_encode(t, L, "hue_luma", bypass=1.0)[0, 0, 3] - 1.0)), 0.0)


def test_US3_readout_gain_D15a_scales_the_look_and_the_vecfield():
    """D15a: A is scaled by exp(dt/2) before the views and the vecfield encode; dt = 0 is no gain."""
    t = np.zeros((2, 2, 4), F32)
    t[0, 0, 0], t[0, 0, 1] = 0.3, 0.4
    dt = 0.2
    a = look_encode(t, L, "amplitude", dt=dt)
    check("Amplitude view carries the gain", abs(float(a[0, 0, 0]) - 0.5 * np.exp(0.5 * dt)), 2e-6)
    check("dt = 0 is the old behavior", float(np.abs(look_encode(t, L, "amplitude", dt=0.0) - look_encode(t, L, "amplitude")).max()), 0.0)
    v = vec_encode(t, dt=dt)
    check("vecfield carries the gain", abs(float(v[0, 0, 0]) - (0.5 + 0.5 * 0.3 * np.exp(0.5 * dt))), 2e-6)


def test_US3_twist_multiplies_the_phase():
    """T017 US3-3: twist n gives the palette of n * phi."""
    ph = np.linspace(-1.0, 1.0, 50)
    t = np.zeros((1, ph.size, 4), F32)
    t[0, :, 0], t[0, :, 1] = np.cos(ph), np.sin(ph)
    for n in (1, 2, 3, 4):
        o = look_encode(t, L, "phase", twist=n)
        want = 0.5 + 0.5 * np.cos(n * ph - 0.0)
        check(f"twist {n} channel 0", float(np.abs(o[0, :, 0] - want).max()), 1e-5)


def test_US3_gradient_of_a_plane_wave():
    """T017: |current| of A = a exp(i k x) with central differences is a^2 sin(k dx) / dx."""
    a, m = 0.9, 3
    x = np.arange(N, dtype=np.float64)
    dx = L / N
    k = 2 * np.pi * m / L
    A = a * np.exp(1j * k * dx * x)[None, :] * np.ones((N, 1))
    t = from_complex(A)
    j = phase_current(t, L)
    want = a * a * np.sin(k * dx) / dx
    check("plane-wave current", float(np.abs(j - want).max()), 1e-5)
    g = look_encode(t, L, "gradient", gain=0.1)
    check("Gradient view = clamp(gain * current)", float(np.abs(g[..., 0] - min(1.0, 0.1 * want)).max()), 1e-5)


def test_US4_vecfield_encode_closed_forms():
    """T017 US4: (0.6, -0.3) -> (0.8, 0.35); 0 -> exactly neutral; components above 1 clamp; B = 0.5, A = 1; bypass neutral."""
    t = np.zeros((2, 2, 4), F32)
    t[0, 0, 0], t[0, 0, 1] = 0.6, -0.3
    t[0, 1, 0], t[0, 1, 1] = 3.0, -3.0
    v = vec_encode(t)
    check("0.6 -> 0.8", abs(float(v[0, 0, 0]) - 0.8), 1e-6)
    check("-0.3 -> 0.35", abs(float(v[0, 0, 1]) - 0.35), 1e-6)
    check("A = 0 is exactly (0.5, 0.5)", float(abs(v[1, 1, 0] - 0.5) + abs(v[1, 1, 1] - 0.5)), 0.0)
    check("above 1 clamps to (1, 0)", float(abs(v[0, 1, 0] - 1.0) + abs(v[0, 1, 1])), 0.0)
    check("B = 0.5 and A = 1", float(abs(v[0, 0, 2] - 0.5) + abs(v[0, 0, 3] - 1.0)), 0.0)
    b = vec_encode(t, bypass=1.0)
    check("bypass is (0.5, 0.5, 0.5, 1)", float(np.abs(b - np.array([0.5, 0.5, 0.5, 1.0], F32)).max()), 0.0)


def test_US5_upsample_keeps_a_constant_and_is_the_identity_at_equal_size():
    t = from_complex(_noise_field(N, 9))
    same = upsample_periodic(t, N, N)
    check("identity at equal size", float(np.abs(same[..., :2] - t[..., :2]).max()), 1e-6)
    c = np.zeros((N, N, 4), F32)
    c[..., 0], c[..., 1] = 0.3, -0.2
    up = upsample_periodic(c, 100, 77)
    check("constant preserved at an off size", float(np.abs(up[..., 0] - 0.3).max() + np.abs(up[..., 1] + 0.2).max()), 1e-6)


# ------------------------------------------------------------------ T018 seeds, safety, float32

def test_US5_seed_statistics_and_salt():
    n = 256
    z = seed_noise(n, n, 1, 0)
    a, b = seed_values(z, 0)
    check("Noise component std 0.5 (Re)", abs(float(a.std()) - 0.5), 0.01)
    check("Noise component std 0.5 (Im)", abs(float(b.std()) - 0.5), 0.01)
    check("Noise components uncorrelated", abs(float(np.corrcoef(a.ravel(), b.ravel())[0, 1])), 0.02)
    u, v = seed_values(z, 1)
    check("Uniform mean 1", abs(float(u.mean()) - 1.0), 0.002)
    check("Uniform std 0.05", abs(float(u.std()) - 0.05), 0.002)
    check("Uniform has no exact zeros", float(((u == 0) & (v == 0)).sum()), 0.0)
    check("same salt, same field", float(np.abs(seed_noise(32, 32, 1, 5) - seed_noise(32, 32, 1, 5)).max()), 0.0)
    check("new salt, different field", float(np.abs(seed_noise(32, 32, 1, 5) - seed_noise(32, 32, 1, 6)).max() == 0), 0.0)


def test_US5_pass_stage_reseeds_and_self_heals():
    z = seed_noise(N, N, 1, 0)
    sre, sim = seed_values(z, 0)
    zero = np.zeros((N, N, 4), F32)
    out = pass_stage(zero, z, 0, 0)
    check("an all-zero state is reseeded", float(np.abs(out[..., 0] - sre).max() + np.abs(out[..., 1] - sim).max()), 0.0)
    keep = from_complex(_noise_field(N, 3))
    held = pass_stage(keep, z, 0, 0)
    check("a live state is held", float(np.abs(held[..., :2] - keep[..., :2]).max()), 0.0)
    forced = pass_stage(keep, z, 1, 0)
    check("reseed = 1 replaces the state", float(np.abs(forced[..., 0] - sre).max()), 0.0)
    bad = keep.copy()
    bad[3, 3, 0] = np.nan
    bad[3, 3, 1] = np.nan
    healed = pass_stage(bad, z, 0, 0)
    check("a NaN texel is healed to finite", float(not np.isfinite(healed).all()), 0.0)


def test_US5_pass_dft_chain_equals_np_fft_at_n32():
    """The GPU-style pass_dft chain tied to np.fft for one frame (as f_ks did before any long run uses np.fft)."""
    A = from_complex(_noise_field(N, 10, 0.7))
    p = Params(c1=2.0, eps=-1.0, L=L, rate=0.1)
    fast = cgl_frame(A, p.with_(fast_fft=True))
    slow_ = cgl_frame(A, p.with_(fast_fft=False))
    check("one frame, pass_dft chain vs np.fft", float(np.abs(fast[..., :2] - slow_[..., :2]).max()), 2e-5)


def test_US5_stage_tracks_float64_reference_for_30_frames():
    """T018: float32 stages vs the float64 merged reference, a short-horizon pixel check."""
    n = 64
    A0 = _noise_field(n, 11, 0.5)
    p = Params(c1=2.0, eps=-1.0, L=100.0, rate=0.1)
    c3 = derive_c3(p.c1, p.eps)
    k2 = kgrid2(n, p.L)
    t = from_complex(A0)
    B = to_complex(t)
    for _ in range(30):
        t = cgl_frame(t, p)
        B = ref_merged_step(B, k2, p.c1, c3, p.rate)
    err = float(np.abs(to_complex(t) - B).max())
    note("max abs difference after 30 frames", f"{err:.2e}")
    check("float32 stages vs float64 after 30 frames", err, 1e-4)


def test_US5_boundedness_sweep_over_dial_extremes():
    """T018 (FR-011): both seeds, corner dials (the c3 clamp active at c1 0.5, eps -1.5), rate 0 and 0.2,
    300 frames: no non-finite texel, components inside the clamp."""
    bad, mx = 0, 0.0
    for c1 in (0.5, 4.0):
        for eps in (-1.5, 0.5):
            for rate in (0.0, 0.2):
                for mode in (0, 1):
                    p = Params(c1=c1, eps=eps, L=100.0, rate=rate)
                    z = seed_noise(32, 32, 3, 0)
                    t = pass_stage(np.zeros((32, 32, 4), F32), z, 1, mode)
                    for _ in range(300):
                        t = cgl_frame(t, p)
                    bad += int(not np.isfinite(t).all())
                    mx = max(mx, float(np.abs(t[..., :2]).max()))
    note("largest component over the sweep", f"{mx:.3f}")
    check("non-finite runs in the sweep", float(bad), 0.0)
    check("components above the clamp", float(mx > float(A_CAP)), 0.0)
    check("derived c3 stays in the sampled box", float(abs(derive_c3(0.5, -1.5) + 3.0)), 0.0)


# ------------------------------------------------------------------ T016 regimes and KS link (slow)

def _measures(A_series):
    nd = [sum(defects(a)) for a in A_series]
    return nd


def _run_ref(c1, c3, start, T, dt=0.1, n=128, Ld=100.0, seed=1, merged=True):
    """Float64 reference at the spike's grid. Returns the Strang-state fields sampled every 5 time units
    (the carried state P is converted by the half-step readout so the spike's amplitude numbers apply)."""
    k2 = kgrid2(n, Ld)
    r = np.random.default_rng(seed)
    z = r.standard_normal((n, n)) + 1j * r.standard_normal((n, n))
    A = 0.5 * z if start == "white" else 1.0 + 0.05 * z
    steps = int(round(T / dt))
    every = int(round(5.0 / dt))
    out = []
    half = lin_factor(k2, c1, c3, dt / 2, True)
    if merged:
        A = np.fft.ifft2(np.fft.fft2(A) * lin_factor(k2, c1, c3, -dt / 2, True))
    for s in range(1, steps + 1):
        A = ref_merged_step(A, k2, c1, c3, dt) if merged else ref_strang_step(A, k2, c1, c3, dt)
        if s % every == 0:
            out.append(np.fft.ifft2(np.fft.fft2(A) * half) if merged else A.copy())
    return out


@slow
def test_US2_phase_turbulence_spot_point():
    """T016c (spike, c1 = 1, eps = -0.2, uniform start, T = 600): zero defects in every sample,
    mean |A| 0.97 to 1.00, act above 2e-3."""
    c1, eps = 1.0, -0.2
    series = _run_ref(c1, (eps - 1) / c1, "near1", 600.0)
    nd = _measures(series)
    am = float(np.mean([np.abs(a).mean() for a in series[-30:]]))
    act = float(np.sqrt(np.mean((np.abs(series[-1]) - np.abs(series[-11])) ** 2)) / np.abs(series[-1]).mean())
    note("mean |A| (last 25 percent), act", f"{am:.4f}, {act:.4f}")
    check("defects at any sample", float(max(nd)), 0.0)
    check("mean |A| below 0.97", float(am < 0.97), 0.0)
    check("mean |A| above 1.00 (+ dt^2/12 bias allowance 0.002)", float(am > 1.002), 0.0)
    check("act below 2e-3", float(act < 2e-3), 0.0)


@slow
def test_US1_defect_turbulence_spot_points():
    """T016d (spike): white start, T = 600, last 25 percent: defects present and sustained by the spike's label
    rule (at least 3 count changes in the window, or act above 0.1 with a mean count of at least 5); 40 to 80
    defects at (0, +-2). The weak-end point (1, -0.5) is seed-dependent in the spike (seed 1: 'still evolving',
    act 0.061; seed 2: sustained, act 0.101; confirmed by the spike's own run() on 2026-11-27), so it must be
    sustained for at least one of seeds 1 and 2."""
    for c1, c3, seeds in ((1.0, -0.5, (1, 2)), (0.5, -1.5, (1,)), (0.0, -3.0, (1,)), (0.0, 2.0, (1,)), (0.0, -2.0, (1,))):
        ok = []
        for seed in seeds:
            series = _run_ref(c1, c3, "white", 600.0, seed=seed)
            nd = _measures(series)
            win = nd[-30:]
            changes = int(np.sum(np.abs(np.diff(win)) > 0))
            act = float(np.sqrt(np.mean((np.abs(series[-1]) - np.abs(series[-11])) ** 2)) / np.abs(series[-1]).mean())
            note(f"c1 {c1}, c3 {c3}, seed {seed}: mean defects, changes, act", f"{np.mean(win):.1f}, {changes}, {act:.3f}")
            check(f"defects present, c1 {c1}, c3 {c3}, seed {seed}", float(np.mean(win) < 1), 0.0)
            ok.append(changes >= 3 or (act > 0.1 and np.mean(win) >= 5))
            if c1 == 0.0 and abs(c3) == 2.0:
                check(f"count in 40..80, c3 {c3}", float(not (40 <= np.mean(win) <= 80)), 0.0)
        check(f"sustained for at least one seed, c1 {c1}, c3 {c3}", float(not any(ok)), 0.0)


@slow
def test_US2_merged_scheme_matches_strang_statistically():
    """T014b statistical half: the merged scheme started from X0 (what the GPU does) vs Strang, one DT and
    one PT point: mean |A| and defect count agree within seed-to-seed scale."""
    for c1, c3, start in ((2.0, -1.0, "white"), (1.0, -1.2, "near1")):
        a = _run_ref(c1, c3, start, 200.0, merged=True)
        b = _run_ref(c1, c3, start, 200.0, merged=False)
        da, db = np.mean([sum(defects(x)) for x in a[-10:]]), np.mean([sum(defects(x)) for x in b[-10:]])
        ma, mb = np.mean([np.abs(x).mean() for x in a[-10:]]), np.mean([np.abs(x).mean() for x in b[-10:]])
        note(f"c1 {c1}: defects merged vs Strang, mean |A| merged vs Strang", f"{da:.1f} vs {db:.1f}, {ma:.3f} vs {mb:.3f}")
        check(f"mean |A| agrees to 0.03, c1 {c1}", abs(ma - mb), 0.03)
        if da + db > 0:
            check(f"defect count within 40 percent, c1 {c1}", abs(da - db) / max(da, db), 0.4)


@slow
def test_US2_ks_link_one_point():
    """T016e (spike, c1 = 2, c3 = -0.6, eps = -0.2): defect-free CGLE phase statistics against 2D KS in the
    f_ks form, rescaled by the hand-derived map (a = (1 + c1^2)/2, g = c3 - c1, ell^2 = a/|eps|, tau = a/eps^2).
    Spike: rescaled gradient-squared ratio 0.78 to 0.84, rms wavenumber ratio 0.92 to 0.94 over its five points
    (the second figure in ideas/f_cgl.md is 0.85 to 0.88 for CGLE against 0.92 to 0.94 for KS, i.e. a ratio of
    about 0.9 to 0.96). Bands here are loose on purpose: the cause of the offset was not tested."""
    sp = _spike()
    c1, c3, T = 2.0, -0.6, 6000
    eps = 1 + c1 * c3
    a = 0.5 * (1 + c1 ** 2)
    g = c3 - c1
    ell2 = a / abs(eps)
    ell = ell2 ** 0.5
    tau = a / eps ** 2
    alpha = ell2 / (2 * abs(g) * tau)
    Lks = sp.L / ell
    ks_steps = int(2 * (T / tau) / 0.05)
    c = sp.cgle_long((c1, c3, 1, int(T / 0.2), 0.2))
    k = sp.ks_stats((Lks, 1, ks_steps))
    g2 = c["grad2"] * ell ** 2 / alpha ** 2 / k["grad2"]
    kk = c["kpeak"] * ell / k["kpeak"]
    note("gradient-squared ratio, wavenumber ratio, defects", f"{g2:.3f}, {kk:.3f}, {c['nd_max']}")
    check("zero defects in the CGLE run", float(c["nd_max"]), 0.0)
    check("gradient-squared ratio outside 0.7..1.0", float(not (0.7 <= g2 <= 1.0)), 0.0)
    check("wavenumber ratio outside 0.8..1.0", float(not (0.8 <= kk <= 1.0)), 0.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
