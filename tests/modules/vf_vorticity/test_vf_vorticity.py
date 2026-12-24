"""Tier-1 checks of the f_vf_vorticity mirror against closed forms.

Run:  tests/run.sh tests/modules/vf_vorticity/test_vf_vorticity.py
"""
import sys

import numpy as np

from harness import check, run  # noqa: E402
import vf_vorticity_mirror as m  # noqa: E402

N = 64


def ok(label, cond):
    check(label, 0.0 if cond else 1.0, 0.5)


def _wave(amp=0.05):
    """vx = 0, vy = amp * sin(2 pi x)."""
    x = (np.arange(N) + 0.5) / N
    t = np.full((N, N, 4), 0.5, np.float32)
    t[..., 1] = 0.5 + 0.5 * amp * np.sin(2 * np.pi * x)[None, :]
    t[..., 3] = 1.0
    return t


def test_uniform_field_gets_no_force():
    f = np.full((N, N, 4), 0.7, np.float32)
    f[..., 2], f[..., 3] = 0.5, 1.0
    ok("unchanged", np.allclose(m.vf_vorticity(f, confinement=1.0), f, atol=1e-6))


def test_zero_confinement_and_bypass_pass_the_field():
    ok("confinement 0", np.allclose(m.vf_vorticity(_wave(), confinement=0.0), _wave(), atol=1e-6))
    ok("bypass", np.allclose(m.vf_vorticity(_wave(), confinement=1.0, bypass=1.0), _wave(), atol=1e-6))


def test_sine_shear_force_matches_the_closed_form():
    # discrete curl = amp * sin(2 pi s) / s * cos(2 pi x); the force is along y, signed by sin(2 pi x)
    amp, c, s = 0.05, 0.5, 1.0 / N
    x = (np.arange(N) + 0.5) / N
    curl = amp * np.sin(2 * np.pi * s) / s * np.cos(2 * np.pi * x)
    want = c * np.sign(np.sin(2 * np.pi * x)) * curl
    got = (m.vf_vorticity(_wave(amp), confinement=c) - _wave(amp)) * 2.0
    check("force y", np.abs(got[..., 1] - want[None, :]).max(), 1e-3)
    check("force x", np.abs(got[..., 0]).max(), 1e-3)


def test_manual_step_equal_to_the_render_size_is_render():
    ok("same", np.allclose(m.vf_vorticity(_wave(), step_mode=3, step_n=N), m.vf_vorticity(_wave()), atol=1e-7))


def _screen_field(h, w, flow):
    """Encode a flow given on screen: flow(X, Y) -> (across, down), positions and vectors in frame heights from the centre."""
    a = w / h
    X, Y = np.meshgrid(((np.arange(w) + 0.5) / w - 0.5) * a, (np.arange(h) + 0.5) / h - 0.5)
    fx, fy = flow(X, Y)
    t = np.full((h, w, 4), 0.5, np.float32)
    t[..., 0], t[..., 1], t[..., 3] = 0.5 + 0.5 * fx / a, 0.5 + 0.5 * fy, 1.0
    return t, X, Y


def _screen_push(h, w, field, c, **kw):
    """What the module adds, on screen in frame heights."""
    d = (m.vf_vorticity(field, confinement=c, **kw) - field).astype(np.float64) * 2.0
    return d[..., 0] * w / h, d[..., 1]


def test_a_round_swirl_on_a_wide_frame_is_pushed_along_its_own_turn():
    """A swirl that is round on screen, across = -Y q, down = X q with q = b exp(-r2 / 2 s2). By hand: curl = b (2 - r2/s2) e,
    its slope runs along the radius, inward while r < 2 s, so the push is c * curl along the swirl's own turn. Checked on a
    square, a wide and a tall frame, for each Step that is a real step."""
    s, b, c = 0.12, 0.2, 0.5
    for h, w in ((360, 360), (360, 640), (640, 360)):
        def swirl(X, Y):
            q = b * np.exp(-(X * X + Y * Y) / (2 * s * s))
            return -Y * q, X * q
        field, X, Y = _screen_field(h, w, swirl)
        r = np.hypot(X, Y)
        use = (r > 0.03) & (r < 1.7 * s)
        curl = b * (2 - r * r / (s * s)) * np.exp(-r * r / (2 * s * s))
        want = (-Y / r * c * curl, X / r * c * curl)

        def miss(**kw):
            px, py = _screen_push(h, w, field, c, **kw)
            return float(np.hypot(px - want[0], py - want[1])[use].max() / (2 * b * c))
        for mode in (0, 2, 3):
            check(f"{w}x{h}, Step {mode}: push vs the closed form", miss(step_mode=mode, step_n=200.0), 0.03)
        if w != h:
            ok(f"{w}x{h}: worked out in 0 to 1 coordinates it misses", miss(width=h, height=h) > 0.2)


def test_a_stretched_flow_without_swirl_gets_no_push_on_a_wide_frame():
    """The slope of a hill has no curl. Drawn on a wide frame its x is a fraction of the width, which is not swirl."""
    h, w = 180, 320
    hill = lambda X, Y: (0.2 * np.cos(5 * X) * np.sin(4 * Y) * 5 / 4, 0.2 * np.sin(5 * X) * np.cos(4 * Y))
    field, _, _ = _screen_field(h, w, hill)

    def push(**kw):
        px, py = _screen_push(h, w, field, 0.1, **kw)
        return float(np.hypot(px, py)[4:-4, 4:-4].max())
    check("no push", push(), 2e-3)
    ok("worked out in 0 to 1 coordinates it reads as swirl", push(width=h, height=h) > 0.05)


if __name__ == "__main__":
    sys.exit(run(globals()))
