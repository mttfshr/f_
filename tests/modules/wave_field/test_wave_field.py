"""test_wave_field.py -- tier-1 tests for the not-yet-built f_wave_field module (T001 + T002).

Ground truth is independent of the mirror:

  - `expm2` is a float64 scaling-and-squaring Taylor matrix exponential of the 2x2 system
    [[0, 1], [-omega^2, -2 beta]]. It shares no arithmetic with the mirror's cos / sin /
    cosh / sinh branches, so it checks all three damping regimes and the Taylor switch
    near critical damping (spec SC-001).
  - np.fft in float64 ties the pass_dft chain at N = 32; the single-mode and long runs then
    use fast_fft=True.
  - Closed forms from the spec: energy conservation at zero damping (SC-002), omega scaling
    with dispersion and the kref calibration (FR-004, SC-003), superposition (SC-004),
    periodic translation invariance and wrap (SC-005), DC zeroing (FR-005).

Tolerance notes: float32-vs-float64 single steps get 2e-6 to 1e-5 (a few float32 ulps of the
amplitude); multi-frame linear checks 1e-5; energy over 1,000 frames 1e-4 (the SC-002 target).
The ring-radius check (a physical pulse, not a closed form) gets a generous 0.04 frame widths.

Recorded, not asserted (printed with note()): the resonator's per-pixel independence is exact
except for the DC bin (zeroing removes mean/N^2 per frame); the sponge scales u and v by a
pointwise g <= 1, so the plain L2 norms never grow, but the spectral energy (which weights
|grad u|^2) is not guaranteed monotone: the largest frame-to-frame energy increase is printed
for T004.

Run:  tests/run.sh tests/modules/wave_field/test_wave_field.py
"""
import sys

import numpy as np

from harness import check, note, run  # noqa: E402
from wave_field_mirror import (F32, TWOPI, encode_luma, encode_vec, energy,  # noqa: E402
                               gradient, new_state, real_stage, sponge_rate, spec_stage,
                               step_coeffs, struck_state, wave_frame, _fft2, _gauss, signed_k)
import wave_field_mirror as wfm  # noqa: E402

N = 32


def Params(**kw):
    """Pure-physics tests run with viscosity off (nu = 0) so the closed forms hold exactly; the
    shipped NU has its own tests below. Everything else is the mirror's Params."""
    kw.setdefault("nu", 0.0)
    return wfm.Params(**kw)


# ------------------------------------------------------------------ references

def expm2(om2, beta, dt):
    """float64 matrix exponential of M = [[0, 1], [-om2, -2 beta]] * dt by Taylor with
    scaling and squaring. Returns (a, b, c, d) with [u', v'] = [[a, b], [c, d]] [u, v]."""
    om2, beta = np.asarray(om2, np.float64), np.asarray(beta, np.float64)
    m = np.zeros(om2.shape + (2, 2))
    m[..., 0, 1] = 1.0
    m[..., 1, 0] = -om2
    m[..., 1, 1] = -2.0 * beta
    m = m * dt
    norm = float(np.abs(m).sum(-1).max())
    s = max(0, int(np.ceil(np.log2(max(norm, 1e-30)))) + 1)
    m = m / (2.0 ** s)
    e = np.broadcast_to(np.eye(2), m.shape).copy()
    term = e.copy()
    for n in range(1, 24):
        term = term @ m / n
        e = e + term
    for _ in range(s):
        e = e @ e
    return e[..., 0, 0], e[..., 0, 1], e[..., 1, 0], e[..., 1, 1]


def mode_state(n, m_idx, a, b):
    """u = a cos(2 pi m x), v = b cos(2 pi m x) on the n x n grid (x along columns)."""
    x = (np.arange(n, dtype=np.float64) + 0.5) / n
    prof = np.cos(2 * np.pi * m_idx * x)[None, :] * np.ones((n, 1))
    t = new_state(n, n)
    t[..., 0] = (a * prof).astype(F32)
    t[..., 2] = (b * prof).astype(F32)
    return t, prof


def omega_of(k, p):
    return p.speed * p.kref * (k / p.kref) ** p.dispersion


def single_mode_error(p, m_idx=4, a=1.0, b=0.3, frames=1):
    """Run `frames` frames of a single cosine mode through the full mirror frame (no force,
    no exciter, edge 0) and return the max error against the float64 expm of its own
    (omega^2, beta). Returns (error, omega, beta)."""
    k = 2 * np.pi * m_idx
    om = float(omega_of(k, p))
    om2, beta = om ** 2 + p.ring ** 2, p.damping + p.nu * k * k
    aa, bb, cc, dd = expm2(np.float64(om2), np.float64(beta), p.dt)
    st, prof = mode_state(N, m_idx, a, b)
    ua, va = a, b
    for _ in range(frames):
        st, _, _ = wave_frame(st, p.with_(fast_fft=True))
        ua, va = aa * ua + bb * va, cc * ua + dd * va
    err = max(float(np.abs(st[..., 0] - ua * prof).max()), float(np.abs(st[..., 2] - va * prof).max()))
    return err, om, beta


# ------------------------------------------------------------------ the transform tie

def test_pass_chain_matches_npfft_for_one_frame():
    """The pass_dft chain (what the GPU computes) and np.fft agree on a full frame at N = 32,
    so the long runs below may use fast_fft=True."""
    rng = np.random.default_rng(3)
    st = new_state(N, N)
    st[..., 0] = rng.uniform(-1, 1, (N, N))
    st[..., 2] = rng.uniform(-1, 1, (N, N))
    p = Params(speed=0.25, damping=0.4, dt=0.02)
    a, _, _ = wave_frame(st, p.with_(fast_fft=False))
    b, _, _ = wave_frame(st, p.with_(fast_fft=True))
    err = max(float(np.abs(a[..., 0] - b[..., 0]).max()), float(np.abs(a[..., 2] - b[..., 2]).max()))
    check("one frame: pass chain vs np.fft", err, 1e-5)


# ------------------------------------------------------------------ SC-001: the three regimes

def test_underdamped_single_mode_matches_matrix_exponential():
    p = Params(speed=0.25, damping=0.5, dt=0.1)
    err, om, beta = single_mode_error(p, frames=1)
    assert beta < om, "test point must be underdamped"
    check(f"underdamped (omega {om:.2f}, beta {beta:.2f}), 1 frame", err, 2e-6)
    err5, _, _ = single_mode_error(p, frames=5)
    check("underdamped, 5 frames", err5, 1e-5)


def test_overdamped_single_mode_matches_matrix_exponential():
    p = Params(speed=0.25, damping=20.0, dt=0.1)
    err, om, beta = single_mode_error(p, frames=1)
    assert beta > om, "test point must be overdamped"
    check(f"overdamped (omega {om:.2f}, beta {beta:.2f}), 1 frame", err, 2e-6)
    err5, _, _ = single_mode_error(p, frames=5)
    check("overdamped, 5 frames", err5, 1e-5)


def test_critically_damped_single_mode_matches_matrix_exponential():
    k = 2 * np.pi * 4
    om = 0.25 * k
    p = Params(speed=0.25, damping=om, dt=0.1)         # beta == omega: wd^2 rounds to ~0
    err, _, beta = single_mode_error(p, frames=1)
    check("critical (beta = omega), 1 frame", err, 2e-6)
    assert abs(beta - om) < 1e-5
    err5, _, _ = single_mode_error(p, frames=5)
    check("critical, 5 frames", err5, 1e-5)


def test_coefficients_are_continuous_through_the_taylor_switch():
    """Sweep wd^2 dt^2 from -4e-4 to +4e-4 (both sides of the 1e-4 series threshold) at fixed
    beta; Cc and Cs must match the matrix exponential everywhere, with no step at the switch."""
    beta = 6.0
    dt = 0.1
    delta = np.linspace(-4e-2, 4e-2, 401)               # wd^2 = delta, x = delta dt^2 in +-4e-4
    omega = np.sqrt(beta ** 2 + delta)
    p = Params(speed=1.0, damping=beta, dispersion=1.0, dt=dt)
    kmag = (omega).astype(F32)[None, :]
    cc, cs, om2, bt = step_coeffs(kmag, p)
    a, b, c, d = expm2(om2.astype(np.float64), bt.astype(np.float64), dt)
    cs_ref = b
    cc_ref = a - bt.astype(np.float64) * b
    check("Cs vs expm across the switch", float(np.abs(cs - cs_ref).max()), 2e-6)
    check("Cc vs expm across the switch", float(np.abs(cc - cc_ref).max()), 2e-6)
    check("Cs has no jump at the switch", float(np.abs(np.diff(cs[0])).max()), 1e-6)


def test_extreme_overdamping_is_finite_and_exact():
    """beta dt = 1000 would overflow a naive cosh in float32; the folded exp form must stay finite.
    With omega = 0 the closed form is u' = u + v / (2 beta), v' = 0 (the fast mode has died)."""
    beta, dt = 1.0e4, 0.1
    p = Params(speed=0.0, ring=0.0, damping=beta, dt=dt)
    kmag = np.array([[10.0, 50.0, 100.0]], F32)
    cc, cs, om2, bt = step_coeffs(kmag, p)
    assert np.isfinite(cc).all() and np.isfinite(cs).all()
    u, v = 1.0, 0.5
    u_new = float(cc[0, 0]) * u + float(cs[0, 0]) * (v + beta * u)
    check("u' = u + v/(2 beta)", abs(u_new - (u + v / (2 * beta))), 1e-6)
    v_new = float(cc[0, 0]) * v - float(cs[0, 0]) * (0.0 * u + beta * v)
    check("v' = 0 for a dead fast mode", abs(v_new), 1e-6)


# ------------------------------------------------------------------ SC-002: energy

def test_energy_is_conserved_at_zero_damping_over_1000_frames():
    rng = np.random.default_rng(5)
    st = new_state(N, N)
    u = rng.uniform(-1, 1, (N, N))
    v = rng.uniform(-1, 1, (N, N))
    st[..., 0] = (u - u.mean()).astype(F32)
    st[..., 2] = (v - v.mean()).astype(F32)
    p = Params(speed=0.25, damping=0.0, fast_fft=True)
    e0 = energy(st, p)
    emax = e0
    for _ in range(1000):
        st, _, _ = wave_frame(st, p)
        emax = max(emax, energy(st, p))
    e1 = energy(st, p)
    check("relative energy drift after 1,000 frames (SC-002 target 1e-4)", abs(e1 - e0) / e0, 1e-4)
    note("worst excursion over the run", f"{(emax - e0) / e0:.2e}")


def test_damping_removes_energy_and_never_adds_it():
    rng = np.random.default_rng(6)
    st = new_state(N, N)
    st[..., 0] = rng.uniform(-1, 1, (N, N)) - 0.0
    st[..., 2] = rng.uniform(-1, 1, (N, N))
    for ch in (0, 2):
        st[..., ch] -= st[..., ch].mean()
    p = Params(speed=0.25, damping=0.8, fast_fft=True)
    e = [energy(st, p)]
    for _ in range(60):
        st, _, _ = wave_frame(st, p)
        e.append(energy(st, p))
    worst_rise = max(b / a - 1.0 for a, b in zip(e[:-1], e[1:]))
    check("largest frame-to-frame energy rise with damping", max(worst_rise, 0.0), 1e-6)
    check("energy decays (final below half of initial)", float(e[-1] > 0.5 * e[0]), 0.0)


# ------------------------------------------------------------------ FR-004 / SC-003: dispersion

def _omega_from_motion(p, m_idx, frames):
    """Measure omega from a free-ringing single mode started at rest: u(t) = A cos(omega t)."""
    st, prof = mode_state(N, m_idx, 1.0, 0.0)
    for _ in range(frames):
        st, _, _ = wave_frame(st, p.with_(fast_fft=True))
    ratio = float(st[N // 2, 0, 0] / prof[N // 2, 0])
    return np.arccos(np.clip(ratio, -1, 1)) / (frames * p.dt)


def test_omega_follows_the_dispersion_relation_and_kref_calibration():
    for disp in (0.5, 1.0, 2.0):
        p = Params(speed=0.02, dispersion=disp, dt=0.01)
        for m_idx in (4, 8):
            k = 2 * np.pi * m_idx
            want = float(omega_of(k, p))
            frames = max(1, int(round(0.5 / (want * p.dt))))     # omega t about 0.5 rad: acos stays accurate
            got = _omega_from_motion(p, m_idx, frames)
            check(f"dispersion {disp:g}, mode {m_idx}: omega (relative)", abs(got - want) / want, 1e-3)
    # calibration (FR-004): at k = kref (mode 8) omega = speed * kref for EVERY dispersion
    for disp in (0.5, 1.0, 2.0):
        p = Params(speed=0.02, dispersion=disp, dt=0.01)
        check(f"omega(kref) = speed * kref at dispersion {disp:g}",
              abs(float(omega_of(p.kref, p)) - p.speed * p.kref), 1e-9)
    # plate waves: dispersion 2 gives omega proportional to k^2, so mode 8 is 4x mode 4
    p2 = Params(speed=0.02, dispersion=2.0)
    check("dispersion 2: omega(8) / omega(4) = 4",
          abs(omega_of(2 * np.pi * 8, p2) / omega_of(2 * np.pi * 4, p2) - 4.0), 1e-9)


def test_struck_pulse_ring_grows_at_the_phase_velocity():
    """SC-003 / User Story 2: at dispersion 1 the struck ring's radius grows at `speed`."""
    n = 96
    p = Params(speed=0.25, dispersion=1.0, damping=0.0, dt=1.0 / 60.0, fast_fft=True)
    st = struck_state(n, n, p)
    frames = 60                                         # 1 time unit: radius should be about 0.25
    for _ in range(frames):
        st, _, _ = wave_frame(st, p)
    nx = (np.arange(n) + 0.5) / n
    xx, yy = np.meshgrid(nx, nx)
    r = np.sqrt((xx - 0.5) ** 2 + (yy - 0.5) ** 2)
    bins = np.linspace(0.0, 0.5, 51)
    prof = np.array([np.abs(st[..., 0][(r >= lo) & (r < hi)]).mean() for lo, hi in zip(bins[:-1], bins[1:])])
    r_peak = 0.5 * (bins[np.argmax(prof)] + bins[np.argmax(prof) + 1])
    note("ring radius (peak of mean |u| by radius)", f"{r_peak:.3f} (expected 0.25)")
    check("ring radius vs speed * t", abs(r_peak - 0.25), 0.04)


# ------------------------------------------------------------------ SC-004: superposition

def test_forced_response_is_linear():
    rng = np.random.default_rng(8)
    p = Params(speed=0.25, damping=0.3, force=1.0, fast_fft=True)

    def run_with(tex, k=1.0, n=30):
        st = new_state(N, N)
        for _ in range(n):
            st, _, _ = wave_frame(st, p.with_(force=k), force_tex=tex)
        return st
    f1 = new_state(N, N); f1[..., 0] = 0.5 + 0.2 * rng.uniform(-1, 1, (N, N))
    f2 = new_state(N, N); f2[..., 0] = 0.5 + 0.2 * rng.uniform(-1, 1, (N, N))
    mix = new_state(N, N); mix[..., 0] = 0.5 + 2.0 * (f1[..., 0] - 0.5) + 3.0 * (f2[..., 0] - 0.5)
    a, b, ab = run_with(f1), run_with(f2), run_with(mix)
    err = max(float(np.abs(ab[..., ch] - (2.0 * a[..., ch] + 3.0 * b[..., ch])).max()) for ch in (0, 2))
    scale = float(np.abs(ab[..., 0]).max())
    check("field(2 F1 + 3 F2) = 2 field(F1) + 3 field(F2) (relative)", err / scale, 1e-5)
    twice = run_with(f1, k=2.0)
    check("twice the force, twice the field (relative)",
          float(np.abs(twice[..., 0] - 2.0 * a[..., 0]).max()) / scale, 1e-5)


def test_unconnected_force_is_neutral():
    """User Story 3 AS1: a 0.5 texture (the unconnected inlet) applies no force."""
    p = Params(speed=0.25, force=1.0, fast_fft=True)
    flat = new_state(N, N); flat[..., 0] = 0.5
    st, _, _ = wave_frame(new_state(N, N), p, force_tex=flat)
    check("0.5 force texture leaves a zero field zero", float(np.abs(st[..., :3]).max()), 0.0)


# ------------------------------------------------------------------ FR-005: DC bin

def test_mean_force_does_not_accelerate_a_mean_offset():
    """A uniform force has a non-zero mean. With the DC bin zeroed every step the mean of u
    stays 0 and v's mean stays bounded at one force step, instead of growing without bound."""
    p = Params(speed=0.25, damping=0.0, force=1.0, fast_fft=True)
    tex = new_state(N, N); tex[..., 0] = 0.7
    st = new_state(N, N)
    for _ in range(300):
        st, _, _ = wave_frame(st, p, force_tex=tex)
    check("mean(u) after 300 frames of uniform force", abs(float(st[..., 0].mean())), 1e-6)
    check("max |v| stays at one force step (F dt)", float(np.abs(st[..., 2]).max()) - 0.4 * p.dt, 1e-6)


# ------------------------------------------------------------------ SC-005: edges

def test_periodic_wrap_is_translation_invariant_across_the_seam():
    n = 64
    p = Params(speed=0.25, damping=0.0, fast_fft=True)
    a = struck_state(n, n, p, at=(0.875, 0.5))
    b = struck_state(n, n, p, at=(0.625, 0.5))
    for _ in range(30):                                 # the front reaches x > 1 and wraps to the left
        a, _, _ = wave_frame(a, p)
        b, _, _ = wave_frame(b, p)
    shifted = np.roll(b[..., 0], 16, axis=1)            # 16 texels = 0.25 of the frame
    check("pulse across the seam = rolled copy (relative)",
          float(np.abs(a[..., 0] - shifted).max()) / float(np.abs(a[..., 0]).max()), 1e-5)


def test_pulse_leaving_one_border_reappears_at_the_opposite_one():
    n = 64
    p = Params(speed=0.25, damping=0.0, fast_fft=True)
    st = struck_state(n, n, p, at=(0.95, 0.5))
    lo, hi = int(0.12 * n), int(0.20 * n)               # a strip beyond the pulse's own tail across the seam
    left_before = float(np.abs(st[:, lo:hi, 0]).max())
    for _ in range(48):                                 # radius 0.2: the front reaches x = 1.15 -> 0.15
        st, _, _ = wave_frame(st, p)
    left_after = float(np.abs(st[:, lo:hi, 0]).max())
    note("strip x in [0.12, 0.20): |u| before / after", f"{left_before:.2e} / {left_after:.2e}")
    check("strip is empty before the pulse crosses", left_before, 1e-6)
    check("the pulse arrives in the strip after crossing the seam", float(left_after < 1e-2), 0.0)


def test_sponge_never_adds_to_u_or_v_norms_and_is_zero_inside():
    n = 64
    rate = sponge_rate(n, n, 1.0)
    check("sponge rate is never negative", float(rate.min() < 0), 0.0)
    check("sponge rate is zero in the interior", float(np.abs(rate[n // 4: 3 * n // 4, n // 4: 3 * n // 4]).max()), 0.0)
    check("sponge rate at the corner reaches edge * peak", abs(float(rate[0, 0]) - float(wfm.SPONGE_RATE)) / float(wfm.SPONGE_RATE), 0.15)
    check("edge = 0 gives no sponge at all", float(np.abs(sponge_rate(n, n, 0.0)).max()), 0.0)
    rng = np.random.default_rng(9)
    st = new_state(n, n)
    st[..., 0] = rng.uniform(-1, 1, (n, n))
    st[..., 2] = rng.uniform(-1, 1, (n, n))
    out = real_stage(st, Params(edge=1.0))
    check("sum u^2 does not grow", float((out[..., 0] ** 2).sum() > (st[..., 0] ** 2).sum()), 0.0)
    check("sum v^2 does not grow", float((out[..., 2] ** 2).sum() > (st[..., 2] ** 2).sum()), 0.0)


def test_sponge_removes_energy_after_the_pulse_crosses_the_border():
    n = 64
    base = Params(speed=0.25, damping=0.0, fast_fft=True)
    es = {}
    worst = {}
    for edge in (0.0, 1.0):
        p = base.with_(edge=edge)
        st = struck_state(n, n, p, at=(0.9, 0.5))
        e_prev = energy(st, p)
        worst[edge] = 0.0
        for _ in range(60):
            st, _, _ = wave_frame(st, p)
            e = energy(st, p)
            worst[edge] = max(worst[edge], e / e_prev - 1.0)
            e_prev = e
        es[edge] = e_prev
    note("worst frame-to-frame energy rise, edge 1", f"{worst[1.0]:.2e} (spectral energy weights |grad u|^2: not guaranteed monotone; T004)")
    check("edge 0: energy conserved by the wrap", abs(es[0.0] / energy(struck_state(n, n, base, at=(0.9, 0.5)), base) - 1.0), 1e-3)
    check("edge 1: energy after crossing is below the wrapping run's", float(es[1.0] > 0.7 * es[0.0]), 0.0)


# ------------------------------------------------------------------ User Story 2: resonator

def test_resonator_rings_per_pixel_without_spreading():
    """speed 0, ring > 0: each pixel rings independently at `ring`. Exact except for the DC bin
    (zeroing removes mean/N^2 per frame), which is recorded."""
    n = 32
    ring = 3.0
    p = Params(speed=0.0, ring=ring, damping=0.0, dt=0.01, fast_fft=True)
    st = new_state(n, n)
    st[8, 8, 0] = 1.0
    frames = 40
    for _ in range(frames):
        st, _, _ = wave_frame(st, p)
    want = np.cos(ring * frames * p.dt)
    got = float(st[8, 8, 0])
    note("peak pixel vs cos(ring t)", f"{got:.4f} vs {want:.4f}")
    check("peak pixel follows cos(ring t) (DC removal costs ~1/N^2 per frame)", abs(got - want), 0.05)
    off = np.abs(st[..., 0].copy())
    off[8, 8] = 0.0
    check("no spatial spread: every other pixel stays near zero", float(off.max()), 0.05)


def test_zero_speed_zero_ring_is_stable_and_static():
    st = new_state(N, N)
    rng = np.random.default_rng(11)
    st[..., 0] = rng.uniform(-1, 1, (N, N))
    st[..., 0] -= st[..., 0].mean()
    p = Params(speed=0.0, ring=0.0, damping=0.0, fast_fft=True)
    out = st
    for _ in range(100):
        out, _, _ = wave_frame(out, p)
    check("speed 0, ring 0, v = 0: the field does not move", float(np.abs(out[..., 0] - st[..., 0]).max()), 1e-5)


# ------------------------------------------------------------------ strike, reset

def test_strike_and_reset():
    p = Params(speed=0.25)
    s = real_stage(new_state(64, 64), p, strike=True)     # nothing connected: the point strike sits at the frame centre (D10)
    iy, ix = np.unravel_index(np.argmax(s[..., 0]), s[..., 0].shape)
    check("the point strike peaks at the frame centre (x)", abs((ix + 0.5) / 64 - 0.5), 1 / 64)
    check("the point strike peaks at the frame centre (y)", abs((iy + 0.5) / 64 - 0.5), 1 / 64)
    check("struck_state is the same impulse", float(np.abs(struck_state(64, 64, p)[..., 0] - s[..., 0]).max()), 1e-6)
    off = struck_state(64, 64, p, at=(0.3, 0.6))
    iy, ix = np.unravel_index(np.argmax(off[..., 0]), off[..., 0].shape)
    check("struck_state(at=...) puts the pulse off centre (test helper)", abs((ix + 0.5) / 64 - 0.3) + abs((iy + 0.5) / 64 - 0.6), 2 / 64)
    check("strike puts nothing in v", float(np.abs(s[..., 2]).max()), 0.0)
    z = new_state(64, 64)
    check("reset zeroes u and v", float(np.abs(z[..., [0, 1, 2]]).max()), 0.0)
    out, _, _ = wave_frame(z, p.with_(fast_fft=True), strike=True)
    check("a strike frame on a reset field puts a positive peak in u",
          float(out[..., 0].max() <= 0), 0.0)


def test_free_ringing_after_a_strike_decays_at_the_damping_rate():
    """A strike rings freely at the damping rate and never grows (was User Story 1 AS2, with amplitude 0)."""
    p = Params(speed=0.25, damping=0.8, fast_fft=True)
    st = struck_state(64, 64, p)
    e = [energy(st, p)]
    for _ in range(90):
        st, _, _ = wave_frame(st, p)
        e.append(energy(st, p))
    check("never grows", max(max(b / a - 1.0 for a, b in zip(e[:-1], e[1:])), 0.0), 1e-6)
    decay = e[-1] / e[0]
    # u_tt + 2 beta u_t + omega^2 u = 0: energy of an underdamped mode decays as exp(-2 beta t)
    note("energy ratio after 1.5 time units vs exp(-2 beta t)", f"{decay:.3f} vs {np.exp(-2 * 0.8 * 1.5):.3f}")
    check("energy ratio close to exp(-2 beta t)", abs(np.log(decay) + 2 * 0.8 * 1.5), 0.15)


# ------------------------------------------------------------------ outlets and containment

def test_vecfield_is_neutral_on_a_flat_field_and_follows_the_gradient():
    flat = new_state(N, N)
    vec = encode_vec(flat)
    check("flat field: vecfield R = 0.5", float(np.abs(vec[..., 0] - 0.5).max()), 0.0)
    check("flat field: vecfield G = 0.5", float(np.abs(vec[..., 1] - 0.5).max()), 0.0)
    check("vecfield B = 0.5, A = 1", float(max(np.abs(vec[..., 2] - 0.5).max(), np.abs(vec[..., 3] - 1.0).max())), 0.0)
    n = 64
    p = Params()
    bump = new_state(n, n)
    bump[..., 0] = _gauss(n, n, 0.5, 0.5, 0.1)
    ux, uy = gradient(bump)
    nx = (np.arange(n) + 0.5) / n
    xx, yy = np.meshgrid(nx, nx)
    ref_ux = np.gradient(bump[..., 0].astype(np.float64), 1.0 / n, axis=1)
    ref_uy = np.gradient(bump[..., 0].astype(np.float64), 1.0 / n, axis=0)
    inner = (slice(2, -2), slice(2, -2))                # np.gradient is one-sided on the edge; the seam is periodic here
    check("gradient vs np.gradient (interior, relative)",
          max(float(np.abs(ux - ref_ux)[inner].max()), float(np.abs(uy - ref_uy)[inner].max())) / float(np.abs(ref_ux).max()), 1e-4)
    vec = encode_vec(bump)
    sign_ok = np.sign(vec[..., 0] - 0.5)[inner] * np.sign(ux)[inner]
    check("vecfield R points along grad u wherever it is non-zero", float((sign_ok < 0).any()), 0.0)


def test_gradient_is_periodic_across_the_seam():
    n = 32
    u = new_state(n, n)
    u[..., 0] = np.sin(2 * np.pi * (np.arange(n) + 0.5) / n)[None, :]
    ux, _ = gradient(u)
    ref = (2 * np.pi * np.cos(2 * np.pi * (np.arange(n) + 0.5) / n))[None, :] * np.sin(2 * np.pi / n) / (2 * np.pi / n)
    check("periodic central difference incl. the seam columns", float(np.abs(ux - ref).max()) / (2 * np.pi), 1e-5)


def test_containment_never_lets_nan_or_inf_through():
    p = Params(speed=0.25, damping=0.0, fast_fft=True)
    st = new_state(N, N)
    st[3, 4, 0] = np.nan
    st[5, 6, 2] = np.inf
    out, luma, vec = wave_frame(st, p)
    check("state finite after a NaN / Inf input", float((~np.isfinite(out)).sum()), 0.0)
    check("luma finite", float((~np.isfinite(luma)).sum()), 0.0)
    check("vecfield finite", float((~np.isfinite(vec)).sum()), 0.0)
    big = new_state(N, N)
    big[..., 0] = 1.0e6
    out, _, _ = wave_frame(big, p)
    check("huge input clamped to U_CAP", float(np.abs(out[..., [0, 2]]).max() > float(wfm.U_CAP)), 0.0)


def test_luma_is_bounded_and_opaque():
    t = new_state(N, N)
    t[..., 0] = np.linspace(-1000, 1000, N * N).reshape(N, N)
    e = encode_luma(t)
    check("luma inside [0, 1]", float(e[..., :3].min() < 0 or e[..., :3].max() > 1), 0.0)
    check("luma A = 1", float(np.abs(e[..., 3] - 1.0).max()), 0.0)
    check("u = 0 maps to mid-grey", abs(float(encode_luma(new_state(N, N))[0, 0, 0]) - 0.5), 0.0)


def test_output_mapping_is_tanh_and_gain_scales_the_argument():
    """G2 (Matt, 2026-10-25): luma = 0.5 + 0.5 tanh(gain LUMA_SCALE u), vec likewise on grad u. Never clips."""
    t = new_state(N, N)
    t[..., 0] = np.linspace(-6, 6, N * N).reshape(N, N)
    u = t[..., 0].astype(np.float64)
    for g in (0.5, 1.0, 4.0):
        want = 0.5 + 0.5 * np.tanh(g * float(wfm.LUMA_SCALE) * u)
        check(f"luma matches the tanh formula at gain {g}", float(np.abs(encode_luma(t, g)[..., 0] - want).max()), 1e-6)
    small = new_state(N, N)
    small[..., 0] = np.linspace(-1, 1, N * N).reshape(N, N)
    y = encode_luma(small)[..., 0]
    check("luma is strictly inside (0, 1) for |u| <= 1", float(y.min() <= 0 or y.max() >= 1), 0.0)
    check("luma is monotone in u", float(np.diff(y.reshape(-1)).min() < 0), 0.0)
    ramp = new_state(N, N)
    ramp[..., 0] = np.sin(2 * np.pi * (np.arange(N) + 0.5) / N)[None, :] * 3.0
    ux, _ = gradient(ramp)
    ramp_uy = np.zeros_like(ux)
    c = 2.0 * float(wfm.GRAD_SCALE)
    mm = np.abs(ux.astype(np.float64))
    want = 0.5 + 0.5 * np.where(mm > 1e-6, np.tanh(c * mm) / np.maximum(mm, 1e-6), c) * ux.astype(np.float64)
    check("vecfield R matches the magnitude-tanh formula at gain 2 (uy = 0)", float(np.abs(encode_vec(ramp, 2.0)[..., 0] - want).max()), 1e-6)
    # direction survives saturation: a diagonal ramp at huge gain keeps R-0.5 == G-0.5 ratio, not four corners
    diag = new_state(N, N)
    xs = (np.arange(N) + 0.5) / N
    diag[..., 0] = (np.sin(2 * np.pi * xs)[None, :] * 3.0 + 0.5 * np.sin(2 * np.pi * xs)[:, None] * 3.0)
    dx_, dy_ = gradient(diag)
    vv = encode_vec(diag, 10.0)
    r, g = vv[..., 0] - 0.5, vv[..., 1] - 0.5
    sel = (np.abs(dx_) > 1.0) & (np.abs(dy_) > 1.0)
    cross = np.abs(r * dy_ - g * dx_)[sel] / (np.hypot(r, g)[sel] * np.hypot(dx_, dy_)[sel])
    check("saturated vecfield keeps the gradient direction (sin of angle error)", float(cross.max()), 1e-4)
    p = Params(speed=0.25, gain=4.0)
    _, luma, vec = wave_frame(struck_state(32, 32, p), p)
    check("wave_frame passes gain to both outputs (luma/vec unchanged is gain 1)",
          float(np.abs(luma - encode_luma(wave_frame(struck_state(32, 32, p), p)[0], 4.0)).max()), 0.0)


# ------------------------------------------------------------------ Phase 0 constants (T003, T004, T007)

def test_damping_floor_means_no_energy_growth_over_10000_frames():
    """T003: at the dial's lowest damping the energy only falls, and falls at exp(-2 floor t)."""
    rng = np.random.default_rng(31)
    st = new_state(N, N)
    for ch in (0, 2):
        a = rng.uniform(-1, 1, (N, N))
        st[..., ch] = (a - a.mean()).astype(F32)
    p = Params(speed=0.25, damping=wfm.DAMPING_FLOOR, fast_fft=True)
    e0 = energy(st, p)
    es = [e0]
    for i in range(1, 10001):
        st, _, _ = wave_frame(st, p)
        if i % 100 == 0:
            es.append(energy(st, p))
    worst_rise = max(max(b / a - 1.0 for a, b in zip(es[:-1], es[1:])), 0.0)
    check("largest 100-frame energy rise at the damping floor", worst_rise, 1e-6)
    want = np.exp(-2.0 * wfm.DAMPING_FLOOR * 10000 * p.dt)
    check("energy after 10,000 frames vs exp(-2 floor t) (relative)", abs(es[-1] / e0 / want - 1.0), 2e-3)


def test_viscosity_tames_the_top_bins_and_leaves_mid_scale_alone():
    """T004: nu damps the N = 256 Nyquist bin within ~0.2 s and leaves mode 8 alone for ~40 s."""
    p = wfm.Params(speed=0.25, damping=0.0)
    mags = np.array([[TWOPI * 8, TWOPI * 128]], F32)
    _, _, _, beta = step_coeffs(mags, p)
    tau8, tau128 = 1.0 / float(beta[0, 0]), 1.0 / float(beta[0, 1])
    note("damping time at mode 8 / the N = 256 Nyquist bin", f"{tau8:.1f} s / {tau128:.3f} s")
    check("mode 8 damping time is at least 30 s", float(tau8 < 30.0), 0.0)
    check("Nyquist bin damping time is at most 0.2 s", float(tau128 > 0.2), 0.0)


def test_default_sponge_absorbs_the_pulse_without_reflecting_it():
    """T004: struck pulse, default constants, edge 0.5 (the dial default). `reflect` is the inner-disc
    energy that comes back in the window where a reflection would arrive; `left` what survives 4 s."""
    n = 64
    p = Params(speed=0.25, damping=0.001, nu=float(wfm.NU), edge=0.5, fast_fft=True)
    nx = (np.arange(n) + 0.5) / n
    xx, yy = np.meshgrid(nx, nx)
    inner = (xx - 0.5) ** 2 + (yy - 0.5) ** 2 < 0.2 ** 2

    def edens(s):
        u, v = s[..., 0].astype(np.float64), s[..., 2].astype(np.float64)
        ux = (np.roll(u, -1, 1) - np.roll(u, 1, 1)) * (n / 2)
        uy = (np.roll(u, -1, 0) - np.roll(u, 1, 0)) * (n / 2)
        return 0.5 * v * v + 0.5 * p.speed ** 2 * (ux * ux + uy * uy)
    st = struck_state(n, n, p)
    e0 = float(edens(st).sum())
    refl = 0.0
    for i in range(1, 241):
        st, _, _ = wave_frame(st, p)
        if 114 <= i <= 186:
            refl = max(refl, float(edens(st)[inner].sum()) / e0)
    left = float(edens(st).sum()) / e0
    note("reflect / left", f"{refl:.4f} / {left:.4f}")
    check("reflected energy back in the inner disc (T004 measured 0.001 at N = 96)", refl, 1e-2)
    check("energy left at 4 s (T004 measured 0.005 at N = 96)", left, 2e-2)


def test_force_kick_amplitude_error_follows_the_discrete_model():
    """T007: a static force cos(2 pi m x) is delivered as a kick per frame. The mirror's steady state
    must equal the exact fixed point of the discrete map (linear algebra, independent), and that
    fixed point differs from the continuous F/omega^2 by about -(omega dt)^2 / 12, whatever beta is."""
    m_idx, dt = 4, 1.0 / 60.0
    p = Params(speed=0.25, damping=5.0, dt=dt, force=1.0, fast_fft=True)
    om = float(wfm.omega_of(2 * np.pi * m_idx, p)) if hasattr(wfm, "omega_of") else p.speed * 2 * np.pi * m_idx
    x = (np.arange(N, dtype=np.float64) + 0.5) / N
    tex = new_state(N, N)
    tex[..., 0] = (0.5 + 0.5 * np.cos(2 * np.pi * m_idx * x))[None, :] * np.ones((N, 1))
    st = new_state(N, N)
    for _ in range(300):                                     # beta = 5: transients gone to 1e-11
        st, _, _ = wave_frame(st, p, force_tex=tex)
    a, b, c, d = expm2(np.float64(om ** 2), np.float64(5.0), dt)
    P = np.array([[a, b], [c, d]])
    X = np.linalg.solve(np.eye(2) - P, np.array([0.0, dt]))
    prof = np.cos(2 * np.pi * m_idx * x)[None, :] * np.ones((N, 1))
    check("mirror steady state vs the discrete fixed point (relative)",
          float(np.abs(st[..., 0] - X[0] * prof).max()) / abs(X[0]), 1e-4)
    err = X[0] * om ** 2 - 1.0
    pred = -(om * dt) ** 2 / 12.0
    note("static amplitude error vs -(omega dt)^2/12", f"{100 * err:.3f}% vs {100 * pred:.3f}%")
    check("error is -(omega dt)^2/12 within 20%", abs(err - pred) / abs(pred), 0.2)


# ------------------------------------------------------------------ T032: connected inlet (Matt, 2026-11-04)
# Connected force inlet: the strike lands on the inlet's outlines (strength * OUTLINE_AMP * outline_mask).
# Unconnected: the point strike, scaled by strength (T035). The point exciter was removed (D7).

def _square_tex(n=64, lo=16, hi=48, level=1.0, base=0.0):
    t = new_state(n, n)
    t[..., 0] = base
    t[lo:hi, lo:hi, 0] = level
    return t


def test_outline_mask_marks_the_outlines_of_a_known_image():
    m = wfm.outline_mask(_square_tex())
    check("flat interior has no outline", float(np.abs(m[20:44, 20:44]).max()), 0.0)
    check("flat exterior has no outline", float(np.abs(m[:12]).max()), 0.0)
    check("outline is 1 on both texels straddling the top edge", float(abs(m[15, 32] - 1.0) + abs(m[16, 32] - 1.0)), 0.0)
    check("outline is 1 on both texels straddling the bottom edge", float(abs(m[47, 32] - 1.0) + abs(m[48, 32] - 1.0)), 0.0)
    check("outline is 1 on both texels straddling the left edge", float(abs(m[32, 15] - 1.0) + abs(m[32, 16] - 1.0)), 0.0)
    check("mask stays inside [0, 1] (corners clamp)", float(m.min() < 0 or m.max() > 1), 0.0)
    flat = new_state(64, 64); flat[..., 0] = 0.9
    check("a uniformly bright inlet has no outlines", float(np.abs(wfm.outline_mask(flat)).max()), 0.0)
    half = wfm.outline_mask(_square_tex(level=0.5))
    check("an outline of contrast 0.5 reads 0.5", abs(float(half[15, 32]) - 0.5), 1e-6)


def test_connected_strike_lands_on_the_outlines_and_scales_with_strength():
    n = 64
    tex = _square_tex(n)
    mask = wfm.outline_mask(tex)
    z = new_state(n, n)
    # force = 0 isolates the strike: the same texture is also the force field (black pushes down, white up)
    out = real_stage(z, Params(edge=0.0, strength=1.0, force=0.0), force_tex=tex, strike=True)
    check("u = OUTLINE_AMP * mask at strength 1", float(np.abs(out[..., 0] - wfm.OUTLINE_AMP * mask).max()), 1e-6)
    check("the default point position (0.5, 0.5) gets no point strike while connected", abs(float(out[32, 32, 0])), 0.0)
    check("a strike puts nothing in v", float(np.abs(out[..., 2]).max()), 0.0)
    half = real_stage(z, Params(edge=0.0, strength=0.5, force=0.0), force_tex=tex, strike=True)
    check("strength 0.5 halves the strike", float(np.abs(half[..., 0] - 0.5 * out[..., 0]).max()), 1e-6)
    none = real_stage(z, Params(edge=0.0, strength=0.0, force=0.0), force_tex=tex, strike=True)
    check("strength 0 strikes nothing", float(np.abs(none[..., 0]).max()), 0.0)
    nostrike = real_stage(z, Params(edge=0.0, force=0.0), force_tex=tex, strike=False)
    check("no strike, no outline impulse", float(np.abs(nostrike[..., 0]).max()), 0.0)
    pushed = real_stage(z, Params(edge=0.0, force=1.0), force_tex=tex, strike=False)
    note("v with Force 1 on a black/white inlet (the texture is also the force field)", f"{float(pushed[..., 2].min()):.4f} .. {float(pushed[..., 2].max()):.4f}")


def test_unconnected_strike_is_the_point_gaussian_scaled_by_strength():
    n = 64
    for st_ in (1.0, 0.5, 0.0):
        p = Params(edge=0.0, strength=st_)
        out = real_stage(new_state(n, n), p, strike=True)
        want = st_ * wfm.STRIKE_AMP * _gauss(n, n, wfm.STRIKE_X, wfm.STRIKE_Y, wfm.EX_SIGMA)
        check(f"unconnected strike = strength {st_:g} x the point Gaussian", float(np.abs(out[..., 0] - want).max()), 1e-6)


def test_outline_strike_radiates_into_the_stones_and_stays_bounded():
    """User picture: strike the pan, the outlines of the stones ripple outward. After the strike the
    field leaves the outlines (waves reach the stone's centre) and stays finite and inside the cap."""
    n = 64
    tex = _square_tex(n)
    p = Params(speed=0.25, damping=0.1, edge=0.0, force=0.0, fast_fft=True)
    st = real_stage(new_state(n, n), p, force_tex=tex, strike=True)
    centre0 = abs(float(st[32, 32, 0]))
    peak = 0.0
    for _ in range(75):                                 # 1.25 time units: the front crosses the 0.25 half-width
        st, _, _ = wave_frame(st, p.with_(strength=1.0))
        peak = max(peak, float(np.abs(st[28:36, 28:36, 0]).max()))
    note("|u| at the stone centre before / peak after 75 frames", f"{centre0:.3e} / {peak:.3e}")
    check("nothing at the centre at the strike", centre0, 0.0)
    check("waves reach the centre of the stone", float(peak < 1e-3), 0.0)
    check("field stays finite and inside U_CAP", float((~np.isfinite(st)).any() or np.abs(st[..., [0, 2]]).max() > float(wfm.U_CAP)), 0.0)


def test_force_range_to_1p5_scales_linearly():
    """T032: the Force dial now reaches 1.5; the response is linear in it."""
    rng = np.random.default_rng(21)
    tex = new_state(N, N); tex[..., 0] = 0.5 + 0.2 * rng.uniform(-1, 1, (N, N))
    p = Params(speed=0.25, damping=0.3, fast_fft=True)

    def run_with(k):
        st = new_state(N, N)
        for _ in range(30):
            st, _, _ = wave_frame(st, p.with_(force=k), force_tex=tex)
        return st
    a, b = run_with(1.0), run_with(1.5)
    scale = float(np.abs(b[..., 0]).max())
    check("force 1.5 = 1.5 x force 1 (relative)", float(np.abs(b[..., 0] - 1.5 * a[..., 0]).max()) / scale, 1e-5)


# ------------------------------------------------------------------ T035: LFO inlet, no exciter (Matt, 2026-11-04)
# lfo_tex is the texture on the second inlet; T is its R channel per pixel, raw 0..1 (lmode 0, uni) or 2 x - 1
# (lmode 1, bi). It is a pure time modulator: it scales the texture push and the strike, and pushes nothing alone.

def _flat(level, n=64):
    t = new_state(n, n)
    t[..., 0] = level
    return t


def test_nothing_connected_and_no_strike_stays_silent():
    """D7: with the exciter removed an untouched field stays exactly zero (it only rings after a strike)."""
    p = Params(speed=0.25, damping=0.2, edge=0.5, fast_fft=True)
    st = new_state(32, 32)
    for _ in range(30):
        st, _, _ = wave_frame(st, p)
    check("no exciter: an untouched field stays exactly zero", float(np.abs(st[..., :3]).max()), 0.0)


def test_lfo_time_function_is_uni_or_bi():
    t = new_state(8, 8)
    t[..., 0] = np.linspace(0, 1, 64, dtype=np.float32).reshape(8, 8)
    check("uni reads the LFO raw", float(np.abs(wfm.lfo_time(t, 0) - t[..., 0]).max()), 0.0)
    check("bi reads 2 x - 1", float(np.abs(wfm.lfo_time(t, 1) - (2 * t[..., 0] - 1)).max()), 1e-6)
    check("bi: mid-grey is neutral", abs(float(wfm.lfo_time(_flat(0.5, 8), 1)[0, 0])), 0.0)


def test_uniform_lfo_scales_the_point_strike():
    n = 64
    base = real_stage(new_state(n, n), Params(edge=0.0), strike=True)[..., 0]
    for lm, level, factor in ((0, 0.5, 0.5), (0, 0.0, 0.0), (0, 1.0, 1.0), (1, 0.5, 0.0), (1, 1.0, 1.0), (1, 0.0, -1.0)):
        out = real_stage(new_state(n, n), Params(edge=0.0, lmode=lm), strike=True,
                         lfo_tex=_flat(level, n))[..., 0]
        check(f"point strike x LFO {level:g} ({'bi' if lm else 'uni'}) = {factor:g} x the plain strike",
              float(np.abs(out - factor * base).max()), 1e-6)


def test_spatial_lfo_prints_its_pattern_on_the_outline_strike():
    n = 64
    tex = _square_tex(n)
    mask = wfm.outline_mask(tex)
    lfo = new_state(n, n)
    lfo[..., 0] = (np.arange(n, dtype=np.float32) / (n - 1))[None, :] * np.ones((n, 1), np.float32)   # ramp 0..1 left to right
    out = real_stage(new_state(n, n), Params(edge=0.0, force=0.0), force_tex=tex, strike=True, lfo_tex=lfo)[..., 0]
    check("outline strike x spatial LFO = OUTLINE_AMP * mask * ramp",
          float(np.abs(out - wfm.OUTLINE_AMP * mask * lfo[..., 0]).max()), 1e-6)
    check("the left edge of the stone (low ramp) strikes weaker than the right edge", float(out[32, 16] >= out[32, 47]), 0.0)


def test_lfo_pulses_the_texture_push():
    n = 64
    tex = _square_tex(n)                                # black outside (pushes down), white inside (pushes up)
    base = real_stage(new_state(n, n), Params(edge=0.0, force=1.0), force_tex=tex)[..., 2]
    check("no LFO: v = force * 2 (tex - 0.5) * dt",
          float(np.abs(base - 2 * (tex[..., 0] - 0.5) * (1 / 60)).max()), 1e-7)
    for lm, level, factor in ((0, 0.25, 0.25), (1, 0.75, 0.5), (1, 0.5, 0.0), (1, 0.0, -1.0)):
        out = real_stage(new_state(n, n), Params(edge=0.0, force=1.0, lmode=lm), force_tex=tex,
                         lfo_tex=_flat(level, n))[..., 2]
        check(f"push x LFO {level:g} ({'bi' if lm else 'uni'}) = {factor:g} x the plain push",
              float(np.abs(out - factor * base).max()), 1e-7)


def test_lfo_alone_pushes_nothing():
    """D9: the LFO is a time modulator, not a force field: with nothing on the force inlet it does not push."""
    out = real_stage(new_state(64, 64), Params(edge=0.0, force=1.5, lmode=1), lfo_tex=_flat(1.0))
    check("LFO with nothing on inlet 0 pushes nothing", float(np.abs(out[..., :3]).max()), 0.0)


def test_wave_frame_passes_the_lfo_through_and_the_response_is_linear_in_it():
    n = 64
    tex = _square_tex(n)
    p = Params(speed=0.25, damping=0.1, edge=0.0, force=0.0, fast_fft=True)

    def run_with(level):
        st, _, _ = wave_frame(new_state(n, n), p, force_tex=tex, strike=True, lfo_tex=_flat(level, n))
        for _ in range(10):
            st, _, _ = wave_frame(st, p, force_tex=tex, lfo_tex=_flat(level, n))
        return st
    a, b = run_with(1.0), run_with(0.5)
    scale = float(np.abs(a[..., 0]).max())
    check("LFO 0.5 gives half the field of LFO 1 after 10 frames (relative)",
          float(np.abs(b[..., 0] - 0.5 * a[..., 0]).max()) / scale, 1e-5)


# ------------------------------------------------------------------ T039: the held press (D11, Matt 2026-11-04)
# `strike` is a gate. While it is held u is pinned toward strength * amp * T by the outline / point weight and v is
# killed there: attack and decay are the luma of T over the held frames, sustain is the press length, release is the
# solver ringing out. One held frame on a field at rest is the old impulse (the strike tests above).

def test_held_press_pins_the_outline_to_the_enveloped_level_and_does_not_pile_up():
    n = 64
    tex = _square_tex(n)
    full = wfm.outline_mask(tex) == 1.0
    p = Params(speed=0.25, damping=0.2, edge=0.0, force=0.0, fast_fft=True)
    st = new_state(n, n)
    for f, level in enumerate((0.2, 0.9, 0.5, 0.5, 0.5, 0.8, 0.3, 0.3)):
        st, _, _ = wave_frame(st, p, force_tex=tex, strike=True, lfo_tex=_flat(level, n))
        want = wfm.OUTLINE_AMP * level
        check(f"held frame {f}: u on the outline = strength * amp * T ({want:.2f}), not a pile-up",
              float(np.abs(st[..., 0][full] - want).max()), 1e-5)
        check(f"held frame {f}: v is killed on the pinned texels", float(np.abs(st[..., 2][full]).max()), 0.0)
    check("the pinned texels exist (the test is not vacuous)", float(full.sum() < 50), 0.0)


def test_press_scales_with_strength_and_bi_makes_it_negative():
    n = 64
    tex = _square_tex(n)
    full = wfm.outline_mask(tex) == 1.0
    z = new_state(n, n)
    half = real_stage(z, Params(edge=0.0, force=0.0, strength=0.5), force_tex=tex, strike=True)[..., 0][full]
    check("strength 0.5 pins the outline at half the height", float(np.abs(half - 0.5 * wfm.OUTLINE_AMP).max()), 1e-6)
    neg = real_stage(z, Params(edge=0.0, force=0.0, lmode=1), force_tex=tex, strike=True, lfo_tex=_flat(0.0, n))[..., 0][full]
    check("bi with the LFO at 0 pins the outline at -OUTLINE_AMP (the other way)", float(np.abs(neg + wfm.OUTLINE_AMP).max()), 1e-6)


def test_release_lets_go_and_the_field_rings_out_without_gaining_energy():
    n = 64
    tex = _square_tex(n)
    full = wfm.outline_mask(tex) == 1.0
    p = Params(speed=0.25, damping=0.5, edge=0.0, force=0.0, fast_fft=True)
    st = new_state(n, n)
    for _ in range(10):
        st, _, _ = wave_frame(st, p, force_tex=tex, strike=True)
    e = [energy(st, p)]
    free = []
    for _ in range(30):
        st, _, _ = wave_frame(st, p, force_tex=tex)               # gate released
        e.append(energy(st, p))
        free.append(float(np.abs(st[..., 0][full] - wfm.OUTLINE_AMP).max()))
    check("after release the outline is no longer pinned (it moves off the held level)", float(max(free) < 0.01), 0.0)
    check("after release the energy never rises (damped, no edge)", max(max(b / a - 1.0 for a, b in zip(e[:-1], e[1:])), 0.0), 1e-6)
    check("the field stays finite and inside U_CAP", float((~np.isfinite(st)).any() or np.abs(st[..., [0, 2]]).max() > float(wfm.U_CAP)), 0.0)


def test_a_press_replaces_rather_than_adds_on_a_ringing_field():
    """The documented consequence of a pin: at a fully weighted texel u becomes the target, not u + target."""
    n = 64
    tex = _square_tex(n)
    full = wfm.outline_mask(tex) == 1.0
    ring = new_state(n, n)
    ring[..., 0] = 0.5
    out = real_stage(ring, Params(edge=0.0, force=0.0), force_tex=tex, strike=True)[..., 0]
    check("pinned texels become the target (1.0), not 0.5 + 1.0", float(np.abs(out[full] - wfm.OUTLINE_AMP).max()), 1e-6)
    check("unweighted texels keep the ring (0.5)", float(np.abs(out[~(wfm.outline_mask(tex) > 0)] - 0.5).max()), 1e-6)


def test_one_held_frame_on_a_field_at_rest_is_the_old_impulse():
    n = 64
    tex = _square_tex(n)
    out = real_stage(new_state(n, n), Params(edge=0.0, force=0.0), force_tex=tex, strike=True)
    check("one held frame at rest = strength * OUTLINE_AMP * mask", float(np.abs(out[..., 0] - wfm.OUTLINE_AMP * wfm.outline_mask(tex)).max()), 1e-6)
    pt = real_stage(new_state(n, n), Params(edge=0.0), strike=True)[..., 0]
    check("... and the point press = STRIKE_AMP * the Gaussian", float(np.abs(pt - wfm.STRIKE_AMP * _gauss(n, n, wfm.STRIKE_X, wfm.STRIKE_Y, wfm.EX_SIGMA)).max()), 1e-6)


def test_vecfield_crosses_the_waves_squarely_on_a_wide_frame():
    """A slanted wave, 3 across and 2 down the frame. Its crests in pixels run along (2 w, -3 h), so the vecfield, put
    in pixels, must have no part along them; its length in frame heights is tanh(c |slope per frame height|)."""
    n, kx, ky, gain = 256, 3, 2, 2.0
    x = (np.arange(n) + 0.5) / n
    ph = 2 * np.pi * (kx * x[None, :] + ky * x[:, None])
    t = new_state(n, n)
    t[..., 0] = np.sin(ph)
    for w, h in ((256, 256), (320, 180), (180, 320)):
        a = w / h
        crest = np.array([ky * w, -kx * h]) / np.hypot(ky * w, kx * h)     # k . (dx / w, dy / h) = 0 along a crest
        slope = 2 * np.pi * np.cos(ph) * np.hypot(kx / a, ky)              # per frame height, across the crests

        def look(aspect):
            v = encode_vec(t, gain, aspect).astype(np.float64)
            px, py = (v[..., 0] * 2 - 1) * w, (v[..., 1] * 2 - 1) * h
            ln = np.hypot(px, py)
            on = np.abs(slope) > 1.0
            return float((np.abs(px * crest[0] + py * crest[1]) / np.maximum(ln, 1e-9))[on].max()), ln / h, v
        along, length, v = look(a)
        check(f"{w}x{h}: part of the vector along a crest", along, 2e-3)
        if w >= h:
            check(f"{w}x{h}: length on screen", float(np.abs(length - np.tanh(gain * 0.05 * np.abs(slope))).max()), 2e-3)
        check(f"{w}x{h}: inside 0 to 1", float(v.min() < 0 or v.max() > 1), 0.0)
        if w != h:
            check(f"{w}x{h}: in 0 to 1 coordinates it misses", 0.0 if look(1.0)[0] > 0.2 else 1.0, 0.0)


def test_a_strike_spreads_in_a_circle_on_any_frame():
    """One strike at the centre, 60 frames. The height of the field at the same distance on screen, in frame heights, is the
    same across, down and along both diagonals; on a sheet that is only stretched it is not."""
    n = 256
    for aspect in (1.0, 16 / 9, 9 / 16):
        def uneven(p):
            st, _, _ = wave_frame(new_state(n, n), p, strike=True)
            for _ in range(60):
                st, _, _ = wave_frame(st, p)
            u = st[..., 0].astype(np.float64)
            r = np.linspace(0.02, 0.24, 60)                                    # frame heights; the wave is near 0.25
            rows = []
            for a in np.arange(8) * np.pi / 4:
                fx = (0.5 + r * np.cos(a) / aspect) * n - 0.5
                fy = (0.5 + r * np.sin(a)) * n - 0.5
                x0, y0 = np.floor(fx).astype(int), np.floor(fy).astype(int)
                tx, ty = fx - x0, fy - y0
                rows.append((u[y0, x0] * (1 - tx) + u[y0, x0 + 1] * tx) * (1 - ty)
                            + (u[y0 + 1, x0] * (1 - tx) + u[y0 + 1, x0 + 1] * tx) * ty)
            rows = np.array(rows)
            return float(np.ptp(rows, axis=0).max() / np.ptp(rows))
        p = Params(speed=0.25, damping=0.2, aspect=aspect, fast_fft=True)
        check(f"aspect {aspect:.2f}: spread over the eight directions", uneven(p), 0.05)
        if aspect != 1.0:
            check(f"aspect {aspect:.2f}: a stretched sheet misses", 0.0 if uneven(p.with_(aspect=1.0)) > 0.3 else 1.0, 0.0)


def test_the_absorbing_border_is_as_wide_across_as_down():
    """Edge's band on a 320 x 180 frame, counted in pixels at the middle of a side and of the top."""
    r = wfm.sponge_rate(180, 320, 1.0, 320 / 180)
    across, down = int((r[90, :160] > 0).sum()), int((r[:90, 160] > 0).sum())
    check("band widths in pixels", abs(across - down), 1.0)
    check("0.12 of the frame height", abs(down - 0.12 * 180), 1.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
