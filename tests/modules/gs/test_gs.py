"""test_gs.py -- tier-1 NumPy mirror tests for the not-yet-built f_gs module (tasks T006 to T009).

Spec: .specify/stable/f_gs/spec.md. Expected values come from closed forms, hand arithmetic, an RK4 integration,
or the stepper spike's observations (ideas/f_rd_stepper_spike.md), never from the mirror's own functions.

Stability sweep (T008) runs at 128 x 128 (the step is local, so the limit does not depend on the grid)
for T = 1000 model time units with no clamp. "Alive" = max u above 0.15 at the end; "checkerboard" = the
share of v's spectral power above 0.375 cycles per texel on both axes.

Long runs (T009, 256 x 256, h 3): max u 0.35 to 0.42, which set GAIN 2.4 and GRAD_K 10.

Run:  tests/run.sh -q tests/modules/gs/test_gs.py      (slow rows: BENCH_SLOW=1)
"""
import sys

import numpy as np

import paths  # noqa: F401
from harness import check, note, run, slow  # noqa: E402
import gs_mirror as gs
from gs_mirror import F32


def _rand_uv(n, dtype=np.float64, seed=3):
    r = np.random.default_rng(seed)
    return r.random((n, n)).astype(dtype) * 0.5, r.random((n, n)).astype(dtype)


def _check_true(name, ok):
    check(name, 0.0 if ok else 1.0, 0.5)


# ------------------------------------------------------------------ T006 one step

def test_US1_background_is_fixed():
    st = gs.state_tex(np.zeros((32, 32), F32), np.ones((32, 32), F32))
    for reg in range(4):
        out = gs.step_stage(st, regime=reg)
        check(f"(0, 1) stays, regime {reg}", float(np.abs(out - st).max()), 0.0)


def test_US1_one_step_by_hand():
    """One texel of a uniform field, Gliders (a 0.014, b 0.054), h 3, rate 2 (dt 0.9), worked by hand."""
    st = gs.state_tex(np.full((8, 8), 0.3, F32), np.full((8, 8), 0.5, F32))
    out = gs.step_stage(st, regime=0, h=3.0, rate=2.0)
    u = 0.3 + 0.9 * (0.045 - 0.068 * 0.3)        # u^2 v = 0.045
    v = 0.5 + 0.9 * (0.014 * 0.5 - 0.045)
    check("u", float(np.abs(out[..., 0] - u).max()), 1e-6)
    check("v", float(np.abs(out[..., 1] - v).max()), 1e-6)


def test_US1_uniform_field_follows_the_reaction_ode():
    a, b = 0.037, 0.06

    def f(y):
        u, v = y
        return np.array([u * u * v - (a + b) * u, a * (1 - v) - u * u * v])

    y, dt = np.array([0.4, 0.6]), 0.1
    for _ in range(200):                        # T = 20, RK4
        k1 = f(y)
        k2 = f(y + 0.5 * dt * k1)
        k3 = f(y + 0.5 * dt * k2)
        k4 = f(y + dt * k3)
        y = y + dt * (k1 + 2 * k2 + 2 * k3 + k4) / 6
    u, v = np.full((4, 4), 0.4), np.full((4, 4), 0.6)
    for _ in range(20000):                      # T = 20, Euler at dt 1e-3
        u, v = gs.step_uv(u, v, a, b, 3.0, 1e-3)
    check("u against RK4", float(np.abs(u - y[0]).max()), 1e-4)
    check("v against RK4", float(np.abs(v - y[1]).max()), 1e-4)


def test_US1_fourier_mode_decays_by_the_stencil_factor():
    """No reaction (a = b = 0, one species zero): a mode shrinks by 1 - D dt lambda / h^2 per step,
    lambda = 4 (sin^2(pi mx / n) + sin^2(pi my / n))."""
    n, mx, my, h, dt = 64, 5, 11, 2.0, 0.2
    y, x = np.mgrid[0:n, 0:n]
    mode = np.cos(2 * np.pi * (mx * x + my * y) / n)
    lam = 4 * (np.sin(np.pi * mx / n) ** 2 + np.sin(np.pi * my / n) ** 2)
    zero = np.zeros((n, n))
    u1, v1 = gs.step_uv(0.5 + 0.1 * mode, zero, 0.0, 0.0, h, dt)
    check("u mode (D = 1)", float(np.abs(u1 - (0.5 + 0.1 * mode * (1 - dt * lam / h ** 2))).max()), 1e-12)
    check("v untouched", float(np.abs(v1).max()), 0.0)
    u2, v2 = gs.step_uv(zero, 0.5 + 0.1 * mode, 0.0, 0.0, h, dt)
    check("v mode (D = 2)", float(np.abs(v2 - (0.5 + 0.1 * mode * (1 - 2 * dt * lam / h ** 2))).max()), 1e-12)


def test_US1_wraps_across_both_edges():
    n = 16
    u, v = np.zeros((n, n)), np.zeros((n, n))
    u[0, 0] = 1.0
    u1, _ = gs.step_uv(u, v, 0.0, 0.0, 2.0, 0.4)
    for name, at in (("left edge", (0, n - 1)), ("top edge", (n - 1, 0)), ("right", (0, 1)), ("down", (1, 0))):
        check(name, abs(float(u1[at]) - 0.1), 1e-12)      # dt / h^2 = 0.1
    check("mass kept", abs(float(u1.sum()) - 1.0), 1e-12)


def test_US1_time_step_table():
    for h, want in ((2.0, 0.4), (2.5, 0.65), (3.0, 0.9), (3.5, 0.95), (4.0, 1.0)):
        check(f"dt_max({h})", abs(gs.dt_max(h) - want), 1e-12)
    check("rate 0 holds", gs.step_dt(3.0, 0.0), 0.0)
    worst = max(gs.dt_max(h) / (h * h / 8) for h in np.linspace(2, 4, 201))
    note("largest dt_max as a share of the diffusion limit h^2/8", f"{worst:.3f}")
    check("share of the diffusion limit", worst, 0.85)


def test_US2_rate_zero_holds_the_picture():
    u, v = _rand_uv(32, F32)
    st = gs.state_tex(u, v)
    check("rate 0", float(np.abs(gs.step_stage(st, rate=0.0) - st).max()), 0.0)


def test_US3_map_sets_feed_and_kill_and_black_uses_the_menu():
    n = 32
    u, v = _rand_uv(n, F32)
    st = gs.state_tex(u, v)
    m = np.zeros((n, n, 4), F32)
    m[:, n // 2:, 0], m[:, n // 2:, 1] = 0.5, 0.25          # feed 0.05, kill 0.055; left half black
    out = gs.step_stage(st, regime=1, map_tex=m)
    menu = gs.step_stage(st, regime=1)
    eu, ev = gs.step_uv(u, v, 0.05, 0.055, 3.0, F32(0.9))
    check("black half equals the menu", float(np.abs(out[:, :n // 2] - menu[:, :n // 2]).max()), 0.0)
    check("colored half u", float(np.abs(out[:, n // 2:, 0] - eu[:, n // 2:]).max()), 1e-6)
    check("colored half v", float(np.abs(out[:, n // 2:, 1] - ev[:, n // 2:]).max()), 1e-6)


def test_US3_mix_blends_from_the_regime_to_the_map():
    n = 32
    u, v = _rand_uv(n, F32)
    st = gs.state_tex(u, v)
    m = np.zeros((n, n, 4), F32)
    m[..., 0], m[..., 1] = 0.5, 0.25
    a0, b0 = gs.feed_kill(1)
    for mix, a, b in ((0.0, a0, b0), (25.0, 0.75 * a0 + 0.25 * 0.05, 0.75 * b0 + 0.25 * 0.055), (100.0, 0.05, 0.055)):
        out = gs.step_stage(st, regime=1, map_tex=m, mix=mix)
        eu, ev = gs.step_uv(u, v, a, b, 3.0, F32(0.9))
        check(f"mix {mix:g}: max error", float(max(np.abs(out[..., 0] - eu).max(), np.abs(out[..., 1] - ev).max())), 1e-6)


def test_US3_map_non_finite_counts_as_black():
    n = 32
    u, v = _rand_uv(n, F32)
    st = gs.state_tex(u, v)
    m = np.zeros((n, n, 4), F32)
    m[..., 0], m[..., 1] = np.nan, np.inf
    out = gs.step_stage(st, regime=1, map_tex=m)
    check("NaN / inf map equals the menu", float(np.abs(out - gs.step_stage(st, regime=1)).max()), 0.0)


# ------------------------------------------------------------------ T007 seed stage

def _seed(n=64, salt=0):
    return gs.seed_field(n, n, gs.positions(gs.N_SEED, n, salt), salt)


def test_US1_dead_texels_heal_to_the_seed_field():
    n = 64
    seed, none = _seed(n), np.zeros((n, n), bool)
    dead = np.zeros((n, n, 4), F32)
    check("all dead -> seed field", float(np.abs(gs.pass_stage(dead, seed, none) - seed).max()), 0.0)
    u, v = _rand_uv(n, F32)
    st = gs.state_tex(u, v)
    st[3, 4, :2] = 0.0
    st[5, 6, 0] = np.nan
    st[5, 6, 1] = 0.0
    out = gs.pass_stage(st, seed, none)
    for at in ((3, 4), (5, 6)):
        check(f"texel {at} healed", float(np.abs(out[at] - seed[at]).max()), 0.0)
    other = np.ones((n, n), bool)
    other[3, 4] = other[5, 6] = False
    check("every other texel held", float(np.abs(out[other] - st[other]).max()), 0.0)
    check("a heal is not the background everywhere", 0.0 if (seed[..., 0] > 0).any() else 1.0, 0.5)


def test_US1_drop_changes_only_its_patches():
    n = 64
    u, v = _rand_uv(n, F32)
    st, seed = gs.state_tex(u, v), _seed(n)
    mask = gs.patch_mask(n, n, gs.positions(gs.N_DROP, n, 7))
    out = gs.pass_stage(st, seed, mask, drop_gate=1)
    check("patches at (0.5, 0.25)", float(np.abs(out[mask][:, :2] - np.array([0.5, 0.25])).max()), 0.0)
    check("rest held", float(np.abs(out[~mask] - st[~mask]).max()), 0.0)
    check("gate off changes nothing", float(np.abs(gs.pass_stage(st, seed, mask) - st).max()), 0.0)
    other = gs.patch_mask(n, n, gs.positions(gs.N_DROP, n, 8))
    _check_true("a new salt moves the patches", (other != mask).any())


def test_US1_reset_is_background_plus_twenty_patches():
    n = 256
    xy = gs.positions(gs.N_SEED, n, 1)
    seed = gs.seed_field(n, n, xy, 1)
    st = gs.state_tex(*_rand_uv(n, F32))
    out = gs.pass_stage(st, seed, np.zeros((n, n), bool), reseed=1)
    check("reseed returns the seed field", float(np.abs(out - seed).max()), 0.0)
    u, v = out[..., 0], out[..., 1]
    inside = gs.patch_mask(n, n, xy)
    check("background u", float(np.abs(u[~inside]).max()), 0.0)
    check("background v", float(np.abs(v[~inside] - 1).max()), 0.0)
    _check_true("patch u in [0.5, 0.51]", bool((u[inside] >= 0.5).all() and (u[inside] <= 0.51).all()))
    _check_true("patch area at most 20 squares", 100 < int(inside.sum()) <= 2000)
    corner = gs.patch_mask(32, 32, [(28, 30)])
    _check_true("a patch wraps both edges", bool(corner[1, 2] and corner[31, 29] and int(corner.sum()) == 100))


def test_US1_grid_follows_the_frame_shape():
    for w, h, want in ((1920, 1080, (640, 360)), (1080, 1920, (360, 640)), (640, 640, (480, 480)), (3840, 1080, (905, 255))):
        gw, gh = gs.grid_size(w, h)
        _check_true(f"{w}x{h} -> {want}", (gw, gh) == want)
        check(f"{w}x{h}: texel aspect", abs((w / gw) / (h / gh) - 1.0), 0.005)


def test_US2_regime_blends_between_neighbors():
    for i, (a, b) in enumerate(gs.REGIMES):
        got = gs.feed_kill(i)
        _check_true(f"regime {i} is the table pair", got[0] == F32(a) and got[1] == F32(b))
    for i in range(len(gs.REGIMES) - 1):
        got, want = gs.feed_kill(i + 0.5), np.mean(gs.REGIMES[i:i + 2], axis=0)
        check(f"regime {i + 0.5:g} is halfway", float(np.abs(np.array(got) - want).max()), 1e-7)
    _check_true("out of range clamps", gs.feed_kill(-1) == gs.feed_kill(0) and gs.feed_kill(9) == gs.feed_kill(4))


# ------------------------------------------------------------------ encodes (closed forms)

def test_US1_look_encode():
    u, v = _rand_uv(32, F32)
    st = gs.state_tex(u, v)
    check("1:1 is u * gain", float(np.abs(gs.look_encode(st, 32, 32, gain=2.0)[..., 0] - 2 * u).max()), 1e-6)
    flat = gs.state_tex(np.full((32, 32), 0.25, F32), v)
    check("flat at an odd size", float(np.abs(gs.look_encode(flat, 45, 71, gain=2.0)[..., :3] - 0.5).max()), 1e-6)
    off = gs.look_encode(st, 45, 71, bypass_gate=1)
    check("bypass black", float(np.abs(off[..., :3]).max() + np.abs(off[..., 3] - 1).max()), 0.0)


def test_US4_gradient_encode():
    n, k, amp = 64, 3, 0.1
    x = np.arange(n)
    u = (0.3 + amp * np.sin(2 * np.pi * k * x / n)).astype(F32)[None, :].repeat(n, 0)
    out = gs.grad_encode(gs.state_tex(u, np.ones_like(u)), n, n, k=5.0)
    d = amp * np.cos(2 * np.pi * k * x / n) * np.sin(2 * np.pi * k / n)      # central difference of a sine
    check("x component", float(np.abs(out[0, :, 0] - (0.5 + 2.5 * d)).max()), 1e-5)
    check("y component neutral", float(np.abs(out[..., 1] - 0.5).max()), 0.0)
    flat = gs.grad_encode(gs.state_tex(np.full((32, 32), 0.3, F32), np.ones((32, 32), F32)), 45, 71)
    check("flat field neutral", float(np.abs(flat[..., :3] - 0.5).max()), 0.0)
    down = gs.grad_encode(gs.state_tex(u.T.copy(), np.ones_like(u)), n, n, k=5.0)
    check("y is down", float(np.abs(down[:, 0, 1] - (0.5 + 2.5 * d)).max()), 1e-5)
    wide = gs.grad_encode(gs.state_tex(np.tile(u, (1, 2)), np.ones((n, 2 * n), F32)), n, 2 * n, k=5.0)
    check("a grid twice as wide: x is half, a fraction of the frame width",
          float(np.abs(wide[0, :n, 0] - (0.5 + 1.25 * d)).max()), 1e-5)


# ------------------------------------------------------------------ T008 stability of the interpolated step

H_SWEEP = np.concatenate([np.arange(1.0, 4.01, 0.25), [4.5, 5.0, 5.5, 6.0]])
CORNERS = [(a, b) for a in (0.0, 0.1) for b in (0.04, 0.1)]
N_SWEEP, T_SWEEP = 128, 1000.0


def _run_free(a, b, h, dt, T, n=N_SWEEP):
    """No clamp. Returns (finite, u, v)."""
    s = gs.seed_field(n, n, gs.positions(5 * (n // N_SWEEP) ** 2, n, 1), 1)
    u, v = s[..., 0], s[..., 1]
    with np.errstate(all="ignore"):
        for i in range(int(round(T / dt))):
            u, v = gs.step_uv(u, v, a, b, h, F32(dt), clamp=False)
            if i % 100 == 99 and not (np.abs(u).max() < 10 and np.abs(v).max() < 10):
                return False, u, v
    return bool(np.abs(u).max() < 10 and np.abs(v).max() < 10), u, v


def _checkerboard(v):
    if v.std() < 1e-4:                  # uniform: the spectrum is roundoff, not a pattern
        return 0.0
    p = np.abs(np.fft.fft2(v - v.mean())) ** 2
    f = np.abs(np.fft.fftfreq(v.shape[0]))
    corner = p[np.ix_(f > 0.375, f > 0.375)].sum()
    return float(corner / p.sum())


def test_US2_checkerboard_measure_sees_a_checkerboard():
    y, x = np.mgrid[0:64, 0:64]
    board = 0.5 + 0.001 * (-1.0) ** (x + y)
    check("share of a true checkerboard", abs(_checkerboard(board) - 1.0), 1e-6)


def test_US2_stable_and_alive_across_scale():
    cases = [(gs.REGIME_NAMES[i], ab) for i, ab in enumerate(gs.REGIMES)]
    cases += [(f"map a={a} b={b}", (a, b)) for a, b in CORNERS]
    for name, (a, b) in cases:
        alive, worst_max, worst_cb, finite = {}, 0.0, 0.0, True
        for h in H_SWEEP:
            # below h 2 the features are up to 3 times wider than at h 3, so the grid doubles to hold as many
            ok, u, v = _run_free(a, b, float(h), gs.dt_max(h), T_SWEEP, n=2 * N_SWEEP if h < 2 else N_SWEEP)
            finite &= ok
            if ok:
                worst_max = max(worst_max, float(np.abs(u).max()), float(np.abs(v).max()))
                worst_cb = max(worst_cb, _checkerboard(v))
                alive[float(h)] = bool(u.max() > 0.15)
        note(f"{name}: max |u|,|v| {worst_max:.3f}, checkerboard {worst_cb:.1e}, alive at h",
             " ".join(f"{h:g}" for h, on in alive.items() if on) or "none")
        _check_true(f"{name}: finite at every h", finite)
        check(f"{name}: largest value", worst_max, 2.0)
        check(f"{name}: checkerboard share", worst_cb, 1e-3)
        if alive.get(3.0):
            _check_true(f"{name}: alive at every h where h = 3 lives", all(alive.values()))


def test_US2_control_over_the_limit_blows_up():
    a, b = gs.REGIMES[2]
    for h in (1.0, 2.0, 3.0, 4.0):
        ok, _, _ = _run_free(a, b, h, 1.2 * h * h / 8, T_SWEEP)
        _check_true(f"1.2 h^2/8 blows up at h {h:g}", not ok)


# ------------------------------------------------------------------ T009 long runs

@slow
def test_US2_every_regime_survives_10000():
    """Success criterion 2, at 256 x 256, h 3, rate 1, with the clamp the module has."""
    for i, (a, b) in enumerate(gs.REGIMES):
        s = _seed(256, 1)
        u, v = s[..., 0], s[..., 1]
        dt = F32(gs.dt_max(3.0))
        steps = int(round(10000 / float(dt)))
        for k in range(steps):
            u, v = gs.step_uv(u, v, a, b, 3.0, dt)
            if k == steps - int(round(100 / float(dt))):
                prev = u.copy()
        gx = 0.5 * (np.roll(u, -1, 1) - np.roll(u, 1, 1))
        note(f"{gs.REGIME_NAMES[i]}: max u, 99th pct |du/dx|, change over last 100",
             f"{u.max():.3f}, {np.percentile(np.abs(gx), 99):.4f}, {np.abs(u - prev).mean():.4f}")
        _check_true(f"{gs.REGIME_NAMES[i]}: non-empty", bool((u > 0.15).mean() > 0.001))
        if i == 0:
            check("gliders still changing", -float(np.abs(u - prev).mean()), -0.003)


if __name__ == "__main__":
    sys.exit(run(globals()))
