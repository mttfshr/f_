"""test_pendulum_field.py -- tier-1 tests for f_pendulum_field (tasks T004 to T008).

Spec: .specify/f_pendulum_field/spec.md; plan: .specify/f_pendulum_field/plan.md. Expected values come from
independent forms (textbook closed form from model memory, finite-difference Euler-Lagrange from positions,
normal modes), explicit-loop neighbor sums and float64 integrations, never from the mirror's own step.

Run:  tests/run.sh -q tests/modules/pendulum_field/test_pendulum_field.py     (slow rows: BENCH_SLOW=1)
"""
import sys

import numpy as np

import paths  # noqa: F401
from harness import check, note, run, slow  # noqa: E402
import pf_mirror as pf
from pf_mirror import F32, F64, PI


def _ok(name, ok):
    check(name, 0.0 if ok else 1.0, 0.5)


def _rand_state(n, seed=1, dtype=F64, wmax=3.0):
    r = np.random.default_rng(seed)
    t = r.uniform(-PI, PI, (2, n))
    w = r.uniform(-wmax, wmax, (2, n))
    return tuple(a.astype(dtype) for a in (t[0], t[1], w[0], w[1]))


# ------------------------------------------------------------------ T004 equations

def test_US2_accel_matches_textbook_form():
    """Textbook closed form (model memory): theta1'' and theta2'' with the 3 - cos 2d denominator."""
    t1, t2, w1, w2 = _rand_state(2000)
    d = t1 - t2
    den = 3 - np.cos(2 * d)
    b1 = (-3 * np.sin(t1) - np.sin(t1 - 2 * t2) - 2 * np.sin(d) * (w2 ** 2 + w1 ** 2 * np.cos(d))) / den
    b2 = 2 * np.sin(d) * (2 * w1 ** 2 + 2 * np.cos(t1) + w2 ** 2 * np.cos(d)) / den
    a1, a2 = pf.accel(t1, t2, w1, w2)
    check("a1 against the textbook form", np.abs(a1 - b1).max(), 1e-11)
    check("a2 against the textbook form", np.abs(a2 - b2).max(), 1e-11)


def _lagrangian(t1, t2, w1, w2):
    x1, y1 = np.sin(t1), -np.cos(t1)
    x2, y2 = x1 + np.sin(t2), y1 - np.cos(t2)
    vx1, vy1 = np.cos(t1) * w1, np.sin(t1) * w1
    vx2, vy2 = vx1 + np.cos(t2) * w2, vy1 + np.sin(t2) * w2
    return 0.5 * (vx1 ** 2 + vy1 ** 2) + 0.5 * (vx2 ** 2 + vy2 ** 2) - (y1 + y2 * 1.0) - y1 * 0.0 + 0.0 * x2 - 0.0


def _potential_from_positions(t1, t2):
    return (-np.cos(t1)) + (-np.cos(t1) - np.cos(t2))     # m g y1 + m g y2 with y1 = -cos t1, y2 = y1 - cos t2


def _L(t1, t2, w1, w2):
    x1, y1 = np.sin(t1), -np.cos(t1)
    y2 = y1 - np.cos(t2)
    vx1, vy1 = np.cos(t1) * w1, np.sin(t1) * w1
    vx2, vy2 = vx1 + np.cos(t2) * w2, vy1 + np.sin(t2) * w2
    return 0.5 * (vx1 ** 2 + vy1 ** 2) + 0.5 * (vx2 ** 2 + vy2 ** 2) - (y1 + y2)


def test_US2_accel_matches_finite_difference_lagrange():
    """M a = dL/dq - (dp/dq) w, with p = dL/dw and every derivative a central difference of L from positions."""
    h = 1e-4
    t1, t2, w1, w2 = _rand_state(200, seed=5)
    q = [t1, t2]
    w = [w1, w2]

    def Lf(qq, ww):
        return _L(qq[0], qq[1], ww[0], ww[1])

    def d_dq(i, f, qq, ww):
        a = [x.copy() for x in qq]; b = [x.copy() for x in qq]
        a[i] = a[i] + h; b[i] = b[i] - h
        return (f(a, ww) - f(b, ww)) / (2 * h)

    def d_dw(i, f, qq, ww):
        a = [x.copy() for x in ww]; b = [x.copy() for x in ww]
        a[i] = a[i] + h; b[i] = b[i] - h
        return (f(qq, a) - f(qq, b)) / (2 * h)

    p = [lambda qq, ww, i=i: d_dw(i, Lf, qq, ww) for i in range(2)]
    M = [[d_dw(j, p[i], q, w) for j in range(2)] for i in range(2)]
    dpdq = [[d_dq(j, p[i], q, w) for j in range(2)] for i in range(2)]
    rhs = [d_dq(i, Lf, q, w) - sum(dpdq[i][j] * w[j] for j in range(2)) for i in range(2)]
    det = M[0][0] * M[1][1] - M[0][1] * M[1][0]
    b1 = (rhs[0] * M[1][1] - M[0][1] * rhs[1]) / det
    b2 = (M[0][0] * rhs[1] - M[1][0] * rhs[0]) / det
    a1, a2 = pf.accel(t1, t2, w1, w2)
    check("a1 against finite-difference Lagrange", np.abs(a1 - b1).max(), 1e-4)
    check("a2 against finite-difference Lagrange", np.abs(a2 - b2).max(), 1e-4)
    note("max accel", f"{max(np.abs(a1).max(), np.abs(a2).max()):.2f}")


def test_US2_energy_matches_positions():
    t1, t2, w1, w2 = _rand_state(500, seed=8)
    ref = _L(t1, t2, w1, w2)
    # E = T + V, T = L + V
    V = -2 * np.cos(t1) - np.cos(t2)
    T = ref + V
    check("energy against positions", np.abs(pf.energy(t1, t2, w1, w2) - (T + V)).max(), 1e-12)


def test_US2_normal_modes():
    """Small angles at rest: squared frequencies 2 - sqrt 2 and 2 + sqrt 2 (det(K - lam M) = 0, hand-derived)."""
    eps = 1e-6
    J = np.zeros((2, 2))
    for j in range(2):
        t = [0.0, 0.0]; t[j] = eps
        a1, a2 = pf.accel(np.array(t[0]), np.array(t[1]), np.array(0.0), np.array(0.0))
        J[:, j] = [float(a1) / eps, float(a2) / eps]
    lam = np.sort(np.linalg.eigvals(-J).real)
    check("lambda_1 = 2 - sqrt 2", abs(lam[0] - (2 - np.sqrt(2))), 1e-6)
    check("lambda_2 = 2 + sqrt 2", abs(lam[1] + 0 - (2 + np.sqrt(2))), 1e-6)


def _run_ref(y0, dt, n):
    y = tuple(a.copy() for a in y0)
    for _ in range(n):
        y = pf.rk4(y, dt)
    return y


def test_US2_rk4_order_and_energy():
    y0 = _rand_state(200, seed=2, wmax=1.5)
    T = 2.0
    ref = _run_ref(y0, T / 4096, 4096)
    errs = []
    for n in (64, 128):
        y = _run_ref(y0, T / n, n)
        errs.append(max(np.abs(a - b).max() for a, b in zip(y, ref)))
    ratio = errs[0] / errs[1]
    note("errors at dt 2/64, 2/128", f"{errs[0]:.2e}, {errs[1]:.2e}")
    check("order 4: halving dt divides the error by 16 (|ratio - 16|)", abs(ratio - 16), 5.0)
    e0 = pf.energy(*y0)
    y = _run_ref(y0, 0.001, 5000)
    check("float64 energy conserved at dt 0.001, 5 time units (max rel to 6)", np.abs(pf.energy(*y) - e0).max() / 6, 1e-9)


# ------------------------------------------------------------------ T005 coupling

def _loop_forces(t1, t2, k):
    H, W = t1.shape
    q1 = np.zeros_like(t1); q2 = np.zeros_like(t2)
    for y in range(H):
        for x in range(W):
            for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                yy, xx = (y + dy) % H, (x + dx) % W
                q1[y, x] += k * np.sin(t1[yy, xx] - t1[y, x])
                q2[y, x] += k * np.sin(t2[yy, xx] - t2[y, x])
    return q1, q2


def test_US3_neighbors_periodic_non_square():
    r = np.random.default_rng(4)
    t1 = r.uniform(-PI, PI, (5, 7)); t2 = r.uniform(-PI, PI, (5, 7))
    q1, q2 = pf.coupling_forces(t1, t2, 2.5)
    l1, l2 = _loop_forces(t1, t2, 2.5)
    check("forces against explicit modulo loops, 5 x 7", max(np.abs(q1 - l1).max(), np.abs(q2 - l2).max()), 1e-12)
    # a 2 pi shift of one neighbor changes nothing
    t1b = t1.copy(); t1b[2, 3] += 2 * PI
    q1b, _ = pf.coupling_forces(t1b, t2, 2.5)
    keep = np.ones((5, 7), bool); keep[2, 3] = False
    check("2 pi shift of one angle changes no force on the others", np.abs(q1b - q1)[keep].max(), 1e-9)


def test_US3_k0_independent_and_k_local():
    r = np.random.default_rng(6)
    y = tuple(r.uniform(-1, 1, (6, 9)) for _ in range(4))
    y2 = tuple(a.copy() for a in y)
    y2[0][2, 3] += 0.3
    for k, allowed in ((0.0, {(2, 3)}), (3.0, {(2, 3), (1, 3), (3, 3), (2, 2), (2, 4)})):
        a = pf.step(y, pf.DT, k)
        b = pf.step(y2, pf.DT, k)
        diff = np.zeros((6, 9), bool)
        for u, v in zip(a, b):
            diff |= (u != v)
        got = {tuple(p) for p in np.argwhere(diff)}
        _ok(f"k = {k:g}: one perturbed texel changes only {len(allowed)} texels after one step ({sorted(got)})", got == allowed)


def test_US3_lattice_energy_bounded():
    r = np.random.default_rng(7)
    y = tuple(r.uniform(-1.5, 1.5, (6, 8)) for _ in range(4))
    k = 2.0
    E0 = pf.lattice_energy(y, k)
    worst = 0.0
    for i in range(5000):
        y = pf.step(y, 0.002, k)
        if i % 250 == 0:
            worst = max(worst, abs(pf.lattice_energy(y, k) - E0))
    note("max lattice energy error over 10 time units", f"{worst:.2e} (total scale {6 * 48})")
    check("lattice energy error relative to 6 per site", worst / (6 * 48), 1e-3)


def test_US3_kick_stability_sweep():
    """No clamp. Float32, dt 0.01, 3000 steps; finite and |omega| bounded for k up to the dial maximum."""
    r = np.random.default_rng(9)
    for k in (0.0, 5.0, 10.0, 20.0, 40.0):
        y = tuple(r.uniform(-PI, PI, (12, 16)).astype(F32) for _ in range(2)) + tuple(np.zeros((12, 16), F32) for _ in range(2))
        for i in range(3000):
            y = pf.step(y, 0.01, k)
            if i % 16 == 15:
                y = pf.wrap_stage(y)
        fin = all(np.isfinite(a).all() for a in y)
        wmax = max(float(np.abs(y[2]).max()), float(np.abs(y[3]).max())) if fin else float("inf")
        note(f"k = {k:g}", f"finite {fin}, max |omega| {wmax:.1f}")
        _ok(f"k = {k:g} stays finite and |omega| < 60", fin and wmax < 60)


def _mismatch(y):
    return float(np.mean([np.abs(a - np.roll(a, 1, ax)).mean() for a in y for ax in (0, 1)]))


def test_US3_synchronization_needs_the_sync_term():
    """Neighbor mismatch of all four state variables after 60 time units, 24 x 16 grid, float64.
    Finding (T005, 2026-12-15; run at dt 0.01, sync 5): sine springs alone (sync 0) never synchronize (a Hamiltonian lattice has no
    dissipation); the velocity-difference term `sync` does. Criterion fixed beforehand: at spread 0.5, sync 5
    (with k 20 or with k 0) ends below 0.1 of the k = 0, sync = 0 mismatch."""
    res = {}
    for spread in (0.5, 1.0):
        for k, sync in ((0.0, 0.0), (20.0, 0.0), (20.0, 5.0), (0.0, 5.0)):
            y = pf.seed(24, 16, spread, F64)
            y, _, _ = pf.run_frames(y, 375, 16, 0.01, k, sync=sync)
            res[(spread, k, sync)] = _mismatch(y)
            note(f"spread {spread}, k {k:g}, sync {sync:g}: neighbor mismatch", f"{res[(spread, k, sync)]:.4f}")
    base = res[(0.5, 0.0, 0.0)]
    _ok("spread 0.5, springs only: no synchronization (mismatch not below the uncoupled value)", res[(0.5, 20.0, 0.0)] >= base)
    _ok("spread 0.5, sync 5 with k 20: mismatch < 0.1 of uncoupled", res[(0.5, 20.0, 5.0)] < 0.1 * base)
    _ok("spread 0.5, sync 5 alone: mismatch < 0.1 of uncoupled", res[(0.5, 0.0, 5.0)] < 0.1 * base)
    note("spread 1, sync 5 with k 20 / uncoupled", f"{res[(1.0, 20.0, 5.0)] / res[(1.0, 0.0, 0.0)]:.3f}")


def test_US3_sync_dial_range_stable():
    """sync up to the dial maximum stays finite and bounded in float32, no clamp, with springs at 20."""
    r = np.random.default_rng(10)
    for sync in (2.0, pf.SYNC_MAX):  # at pf.DT
        y = tuple(r.uniform(-PI, PI, (12, 16)).astype(F32) for _ in range(2)) + tuple(np.zeros((12, 16), F32) for _ in range(2))
        for i in range(3000):
            y = pf.step(y, pf.DT, 20.0, sync=sync)
            if i % 16 == 15:
                y = pf.wrap_stage(y)
        fin = all(np.isfinite(a).all() for a in y)
        _ok(f"sync {sync:g} finite and |omega| < 60", fin and max(float(np.abs(y[2]).max()), float(np.abs(y[3]).max())) < 60)


# ------------------------------------------------------------------ T006 seed, wrap, flip

def test_US1_seed_closed_form():
    w, h = 8, 4
    t1, t2, w1, w2 = pf.seed(w, h, 1.0, F64)
    check("corner theta1 (0, 0) = pi(2 * 0.5/8 - 1)", abs(t1[0, 0] - PI * (2 * 0.5 / 8 - 1)), 1e-12)
    check("corner theta2 (3, 7) = pi(2 * 3.5/4 - 1)", abs(t2[3, 7] - PI * (2 * 3.5 / 4 - 1)), 1e-12)
    check("theta1 varies along x only", np.abs(t1 - t1[0:1, :]).max(), 0.0)
    check("theta2 varies along y only", np.abs(t2 - t2[:, 0:1]).max(), 0.0)
    s05 = pf.seed(w, h, 0.5, F64)
    check("spread scales the angles", np.abs(s05[0] - 0.5 * t1).max(), 1e-12)
    a = pf.seed(w, h, 0.7); b = pf.seed(w, h, 0.7)
    check("two seeds are identical", max(np.abs(p - q).max() for p, q in zip(a, b)), 0.0)
    check("velocities start at 0", float(np.abs(w1).max() + np.abs(w2).max()), 0.0)


def test_US1_pass_heal():
    w, h = 6, 4
    sd = pf.seed(w, h, 1.0)
    prev = tuple(np.full((h, w), 0.25, F32) for _ in range(4))
    out = pf.pass_stage(prev, 0, 1.0, w, h)
    check("a live state is held", max(np.abs(a - b).max() for a, b in zip(out, prev)), 0.0)
    out = pf.pass_stage(prev, 1, 1.0, w, h)
    check("reseed gives the seed", max(np.abs(a - b).max() for a, b in zip(out, sd)), 0.0)
    zero = tuple(np.zeros((h, w), F32) for _ in range(4))
    out = pf.pass_stage(zero, 0, 1.0, w, h)
    check("all-zero heals to the seed", max(np.abs(a - b).max() for a, b in zip(out, sd)), 0.0)
    bad = tuple(a.copy() for a in prev); bad[2][1, 1] = np.nan
    out = pf.pass_stage(bad, 0, 1.0, w, h)
    check("a non-finite texel is reseeded, the rest held",
          max(abs(out[i][1, 1] - sd[i][1, 1]) for i in range(4)) + float(np.abs(out[0][0, 0] - 0.25)), 0.0)


def test_US1_wrap():
    x = np.linspace(-40, 40, 20001).astype(F64)
    wx = pf.wrap(x)
    _ok("range (-pi, pi]", bool((wx > -PI - 1e-12).all() and (wx <= PI + 1e-12).all()))
    check("idempotent", np.abs(pf.wrap(wx) - wx).max(), 1e-12)
    check("same sin and cos", max(np.abs(np.sin(wx) - np.sin(x)).max(), np.abs(np.cos(wx) - np.cos(x)).max()), 1e-9)


def test_US1_flip_once_at_the_right_frame():
    """Against a float64 reference at dt/10 with a continuous unwrapped angle: the module's flip time (frame end)
    is within one frame of the reference crossing, for texels that flipped and did not return inside a frame."""
    w, h = 16, 12
    dt, n = 0.01, 16
    y = pf.seed(w, h, 1.0, F64)
    ref = tuple(a.copy() for a in y)
    aux = np.zeros((h, w))
    ref_t = np.zeros((h, w))
    total = 0
    for frame in range(60):
        y_prev_total = total
        for i in range(n):
            y = pf.step(y, dt, 0.0, i, n)
        total += n
        for _ in range(n * 10):
            ref = pf.rk4(ref, dt / 10)
            hit = (np.abs(ref[1]) > PI) & (ref_t == 0)
            ref_t = np.where(hit, (total - n) * dt + 0.0, ref_t)   # placeholder replaced below
        aux_prev = aux.copy()
        aux = pf.flip_stage(y, aux, total * dt)
        y = pf.wrap_stage(y)
        _ok_once = (aux[aux_prev > 0] == aux_prev[aux_prev > 0]).all()
        if not _ok_once:
            raise AssertionError("a flip time changed after being set")
    # recompute exact reference crossing times with their own clock
    ref = pf.seed(w, h, 1.0, F64)
    t_ref = np.zeros((h, w))
    for s in range(60 * n * 10):
        ref = pf.rk4(ref, dt / 10)
        hit = (np.abs(ref[1]) > PI) & (t_ref == 0)
        t_ref = np.where(hit, (s + 1) * dt / 10, t_ref)
    both = (aux > 0) & (t_ref > 0)
    lag = (aux - t_ref)[both]
    note("texels flipped (module, reference)", f"{int((aux > 0).sum())}, {int((t_ref > 0).sum())} of {w * h}")
    _ok("module flip is never before the reference", bool((lag > -0.02).all()))
    _ok("module flip within one frame (0.16) of the reference for 95% of texels", bool((lag <= 0.16 + 0.02).mean() >= 0.95))
    miss = int(((t_ref > 0) & (aux == 0)).sum())
    note("reference flipped, module did not (returned inside a frame or chaos)", miss)
    _ok("fewer than 3% of texels disagree on whether they flipped", (miss + int(((t_ref == 0) & (aux > 0)).sum())) / (w * h) < 0.03)
    z = pf.flip_stage(y, aux, 1.0, reseed=1)
    check("reseed clears the flip times", float(np.abs(z).max()), 0.0)


# ------------------------------------------------------------------ T007, T008 (slow)

def _sample_ics(n, seed=11, dtype=F64):
    r = np.random.default_rng(seed)
    t = r.uniform(-PI, PI, (2, n))
    z = np.zeros(n)
    return tuple(a.astype(dtype) for a in (t[0], t[1], z, z))


def _drift_run(dt, steps, dtype, n=4096, frame=16):
    y = _sample_ics(n, dtype=dtype)
    e0 = pf.energy(*[a.astype(F64) for a in y])
    dty = dtype(dt)
    for s in range(steps):
        y = pf.rk4(y, dty)
        if s % frame == frame - 1:
            y = pf.wrap_stage(y)
    e1 = pf.energy(*[a.astype(F64) for a in y])
    return np.abs(e1 - e0) / 6


def _flip_times(dt, horizon, dtype, n=4096):
    y = _sample_ics(n, dtype=dtype)
    first = np.full(n, np.nan)
    steps = int(round(horizon / dt))
    dty = dtype(dt)
    for s in range(steps):
        y = pf.rk4(y, dty)
        hit = (np.abs(y[1]) > PI) & np.isnan(first)
        first[hit] = (s + 1) * dt
        if s % 16 == 15:
            # wrap keeps precision, but a flip is judged on the unwrapped angle; track by unwrapping theta2 only
            pass
    return first


def _ks(a, b, horizon):
    grid = np.linspace(0, horizon, 241)
    fa = np.array([(a <= g).mean() if True else 0 for g in grid])
    fb = np.array([(b <= g).mean() for g in grid])
    return float(np.abs(fa - fb).max())


@slow
def test_NF003_energy_drift_by_dt():
    """T007. 4096 rest states over the full map, one minute at top speed = 57,600 steps, coupling 0."""
    for dt in (0.005, 0.01, 0.02):
        for dtype in (F32, F64):
            e = _drift_run(dt, 57600, dtype)
            note(f"dt {dt}, {dtype.__name__}: median, p99, max |dE|/6",
                 f"{np.median(e):.2e}, {np.percentile(e, 99):.2e}, {e.max():.2e}")
    # The decision (largest dt passing median <= 1e-4, p99 <= 1e-3, max <= 1e-2, float32) is read from the notes above.


@slow
def test_NF003_flip_distribution_by_dt():
    """T007. KS distance of flip times across dt and dt/2, and float32 against float64 at dt; horizon 60 time units."""
    hz = 60.0
    for dt in (0.005, 0.01, 0.02):
        a = _flip_times(dt, hz, F64)
        b = _flip_times(dt / 2, hz, F64)
        c = _flip_times(dt, hz, F32)
        note(f"dt {dt}: KS(dt, dt/2), KS(f32, f64), flipped fraction",
             f"{_ks(np.nan_to_num(a, nan=1e9), np.nan_to_num(b, nan=1e9), hz):.3f}, "
             f"{_ks(np.nan_to_num(a, nan=1e9), np.nan_to_num(c, nan=1e9), hz):.3f}, {np.isfinite(a).mean():.3f}")


@slow
def test_NF002_chaos_curve():
    """T008. float32 against float64 divergence per step for the energetic and the calm region."""
    n = 4096
    base = _sample_ics(n, seed=13)
    hot = np.maximum(np.abs(base[0]), np.abs(base[1])) > 2.0
    calm = np.maximum(np.abs(base[0]), np.abs(base[1])) < 0.8
    y64 = tuple(a.copy() for a in base)
    y32 = tuple(a.astype(F32) for a in base)
    marks = {1, 10, 25, 50, 100, 200, 400, 800, 1600}
    for s in range(1, 1601):
        y64 = pf.rk4(y64, pf.DT)
        y32 = pf.rk4(y32, pf.DT)
        if s % 16 == 0:
            y64 = pf.wrap_stage(y64); y32 = pf.wrap_stage(y32)
        if s in marks:
            d = np.maximum.reduce([np.abs(a.astype(F64) - b) for a, b in zip(y32, y64)])
            note(f"step {s}: median, p99 divergence (hot {int(hot.sum())} | calm {int(calm.sum())})",
                 f"{np.median(d[hot]):.1e}, {np.percentile(d[hot], 99):.1e} | {np.median(d[calm]):.1e}, {np.percentile(d[calm], 99):.1e}")


# ------------------------------------------------------------------ controls after the first look: damp, kick, torque
def test_damp_factor_and_energy_loss():
    y = _rand_state(500, seed=11, dtype=F32)
    z = pf.damp_stage(y, pf.DT, 0.5)
    f = 1.0 - 0.5 * pf.DT
    check("angles untouched, speeds times 1 - damp dt", float(max(np.abs(z[0] - y[0]).max(), np.abs(z[1] - y[1]).max(),
          np.abs(z[2] - f * y[2]).max(), np.abs(z[3] - f * y[3]).max())), 1e-6)
    z0 = pf.step(y, damp=0.0)
    check("damp 0 is the undamped step exactly", float(max(np.abs(a - b).max() for a, b in zip(z0, pf.rk4(y, pf.DT)))), 0.0)
    # energy never rises over 20 time units at damp 0.3, and a swinging cell comes to rest by 150 units at damp 1
    y64 = _rand_state(300, seed=12, dtype=F64)
    e_prev = pf.energy(*y64)
    worst = 0.0
    for _ in range(1000):
        y64 = pf.step(y64, damp=0.3)
        e = pf.energy(*y64)
        worst = max(worst, float((e - e_prev).max()))
        e_prev = e
    check("energy does not rise at damp 0.3 (max step increase, below RK4 noise 1e-9)", worst, 1e-9)
    y64 = _rand_state(300, seed=13, dtype=F64)
    for _ in range(7500):
        y64 = pf.step(y64, damp=1.0)
    check("at rest after 150 units at damp 1 (max |w|)", float(max(np.abs(y64[2]).max(), np.abs(y64[3]).max())), 1e-3)


def test_torque_matches_a_linear_solve():
    y = _rand_state(200, seed=21, dtype=F64)
    q1 = np.random.default_rng(22).uniform(-5, 5, 200)
    q2 = np.random.default_rng(23).uniform(-5, 5, 200)
    z = pf.torque_stage(y, q1, q2, n=7)
    err = 0.0
    for i in range(200):
        d = y[0][i] - y[1][i]
        m = np.array([[2.0, np.cos(d)], [np.cos(d), 1.0]])
        dw = np.linalg.solve(m, np.array([q1[i], q2[i]])) * 7 * pf.DT
        err = max(err, abs(z[2][i] - y[2][i] - dw[0]), abs(z[3][i] - y[3][i] - dw[1]))
    check("w += n dt M^-1 Q vs np.linalg.solve", err, 1e-12)
    z0 = pf.torque_stage(y, q1, q2, n=0)
    check("n_steps 0 changes nothing", float(max(np.abs(a - b).max() for a, b in zip(z0, y))), 0.0)
    q = pf.torque_from_texture((np.full(4, 0.5), np.full(4, 0.5)), 3.0)
    check("mid-gray is zero torque", float(np.abs(q[0]).max() + np.abs(q[1]).max()), 0.0)
    q = pf.torque_from_texture((np.array([0.0, 1.0]), np.array([1.0, 0.25])), 2.0)
    _ok("R 0 -> -push, R 1 -> +push, G 0.25 -> -push/2", np.allclose([q[0][0], q[0][1], q[1][1]], [-2, 2, -1]))


def test_kick_patches():
    w, h = 96, 64
    b = pf.kick_bump(w, h, salt=3)
    check("bump peaks at exactly 1", float(abs(b.max() - 1.0)), 1e-6)
    n_on = int((b > 0).sum())
    # four cones of radius 12 texels: each covers about pi R^2 = 452 texels (the open disk, less where they overlap)
    _ok(f"area of four cones about 4 pi R^2 ({n_on} texels)", 1500 < n_on < 4 * 460)
    b2 = pf.kick_bump(w, h, salt=4)
    _ok("a new salt lands elsewhere", float(np.abs(b - b2).max()) > 0.5)
    b3 = pf.kick_bump(w, h, salt=3)
    check("same salt, same patches", float(np.abs(b - b3).max()), 0.0)
    # explicit loop for the cone of the first patch, periodic distance
    cx = int(np.floor(pf.hash2(101, 3 * 7 + 41) * F32(w))); cy = int(np.floor(pf.hash2(103, 3 * 13 + 59) * F32(h)))
    err = 0.0
    for iy in range(h):
        for ix in range(w):
            dx = min(abs(ix - cx), w - abs(ix - cx)); dy = min(abs(iy - cy), h - abs(iy - cy))
            c1 = max(1 - np.hypot(dx, dy) / pf.KICK_R, 0.0)
            err = max(err, c1 - b[iy, ix])        # the max of four cones is never below one of them
    _ok("each patch's cone is below the bump everywhere", err < 1e-5)
    y = _rand_state(w * h, seed=31, dtype=F32)
    y = tuple(a.reshape(h, w) for a in y)
    z = pf.kick_stage(y, 6.0, 3)
    far = b == 0
    check("texels outside the patches are untouched", float(np.abs(z[2][far] - y[2][far]).max() + np.abs(z[3][far] - y[3][far]).max()), 0.0)
    check("inside, both speeds get amt times the bump", float(np.abs((z[2] - y[2]) - 6.0 * b).max()), 1e-5)
    check("angles untouched", float(np.abs(z[0] - y[0]).max() + np.abs(z[1] - y[1]).max()), 0.0)


# ------------------------------------------------------------------ Phase 5 and 6 (US4, US5)

def test_US4_angles_picture_seed():
    w, h = 24, 16
    u = (np.arange(w) + 0.5) / w
    v = (np.arange(h) + 0.5) / h
    pic = np.stack([np.broadcast_to(u, (h, w)), np.broadcast_to(v[:, None], (h, w)), np.zeros((h, w)), np.ones((h, w))], -1)
    s = pf.seed_from_picture(pic, 0.6)
    g = pf.seed(w, h, 0.6, F64)
    check("a picture equal to the gradient gives the gradient seed", float(max(np.abs(a - b).max() for a, b in zip(s, g))), 1e-6)
    s = pf.seed_from_picture(np.stack([np.zeros((2, 2)), np.ones((2, 2)), np.zeros((2, 2)), np.ones((2, 2))], -1), 0.5)
    _ok("R 0 -> -pi spread, G 1 -> +pi spread, omega 0", np.allclose([s[0][0, 0], s[1][0, 0]], [-PI * 0.5, PI * 0.5]) and not s[2].any() and not s[3].any())
    s = pf.seed_from_picture(np.full((2, 2, 4), 0.5), 1.0)
    check("mid-gray is the hanging position", float(np.abs(s[0]).max() + np.abs(s[1]).max()), 1e-12)
    prev = pf.seed(w, h, 1.0)
    live = tuple(a + F32(0.3) for a in prev)
    out = pf.pass_stage(live, 1, 1.0, w, h, picture=pic)
    ref = pf.seed_from_picture(pic, 1.0, F32)
    check("reseed with a picture takes the picture", float(max(np.abs(a - b).max() for a, b in zip(out, ref))), 0.0)
    out = pf.pass_stage(live, 0, 1.0, w, h, picture=pic)
    check("no reseed holds a live state", float(max(np.abs(a - b).max() for a, b in zip(out, live))), 0.0)
    empty = np.zeros((h, w, 4))
    out = pf.pass_stage(live, 1, 1.0, w, h, picture=empty)
    check("an all-zero picture (nothing connected) gives the gradient seed", float(max(np.abs(a - b).max() for a, b in zip(out, pf.seed(w, h, 1.0)))), 0.0)
    a = pf.pass_stage(live, 1, 1.0, w, h, picture=pic)
    b = pf.pass_stage(live, 1, 1.0, w, h, picture=pic)
    check("two reseeds from one picture are equal", float(max(np.abs(x - y).max() for x, y in zip(a, b))), 0.0)


def test_US5_state_encode():
    w, h = 20, 12
    y = _rand_state(w * h, seed=31, dtype=F32, wmax=6.0)
    y = tuple(a.reshape(h, w) for a in y)
    out = pf.state_encode(y, h, w)
    th1 = (out[..., 0].astype(F64) - 0.5) * 2 * PI
    th2 = (out[..., 1].astype(F64) - 0.5) * 2 * PI
    wrapped = lambda a: (a.astype(F64) + PI) % (2 * PI) - PI
    d1 = np.abs((th1 - wrapped(y[0]) + PI) % (2 * PI) - PI).max()
    d2 = np.abs((th2 - wrapped(y[1]) + PI) % (2 * PI) - PI).max()
    check("at the grid size R and G decode to the angles", float(max(d1, d2)), 2e-5)
    b = 0.5 + 0.5 * np.tanh(y[2].astype(F64) / 4)
    a = 0.5 + 0.5 * np.tanh(y[3].astype(F64) / 4)
    check("at the grid size B and A are 1/2 + 1/2 tanh(w/4)", float(max(np.abs(out[..., 2] - b).max(), np.abs(out[..., 3] - a).max())), 2e-6)
    # an explicit-loop bilinear blend at a different size (float64, shortest angular difference from tap 0)
    oh, ow = 29, 41
    out = pf.state_encode(y, oh, ow)
    err = 0.0
    for oy in range(0, oh, 7):
        for ox in range(0, ow, 5):
            fx, fy = (ox + 0.5) / ow * w - 0.5, (oy + 0.5) / oh * h - 0.5
            x0, y0 = int(np.floor(fx)), int(np.floor(fy))
            tx, ty = fx - x0, fy - y0
            taps = [((x0 + dx) % w, (y0 + dy) % h, (tx if dx else 1 - tx) * (ty if dy else 1 - ty)) for dy in (0, 1) for dx in (0, 1)]
            rx, ry = taps[0][0], taps[0][1]
            for c in (0, 1):
                ref = float(y[c][ry, rx])
                rel = sum(wg * ((float(y[c][yy, xx]) - ref + PI) % (2 * PI) - PI) for xx, yy, wg in taps)
                ang = (ref + rel + PI) % (2 * PI) - PI
                err = max(err, abs(((out[oy, ox, c] - 0.5) * 2 * PI - ang + PI) % (2 * PI) - PI))
            for c in (2, 3):
                v = sum(wg * (0.5 + 0.5 * np.tanh(float(y[c][yy, xx]) / 4)) for xx, yy, wg in taps)
                err = max(err, abs(out[oy, ox, c] - v))
    check("blend against an explicit four-tap loop", float(err), 3e-5)
    seam = tuple(np.zeros((4, 4), F32) for _ in range(4))
    seam[0][:, :2] = F32(3.1)
    seam[0][:, 2:] = F32(-3.1)
    o = pf.state_encode(seam, 4, 8)
    ang = np.abs((o[..., 0].astype(F64) - 0.5) * 2 * PI)
    check("across the +-pi seam the blend stays near pi, never near 0 (min |theta| over the seam columns)", float(max(0.0, 3.0 - ang[:, 3:5].min())), 0.0)
    off = pf.state_encode(y, oh, ow, bypass=1)
    check("bypass is the neutral 0.5 on every channel", float(np.abs(off - 0.5).max()), 0.0)
    _ok("outputs inside [0, 1]", float(out.min()) >= 0 and float(out.max()) <= 1)


if __name__ == "__main__":
    sys.exit(run(globals()))
