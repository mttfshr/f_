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


if __name__ == "__main__":
    sys.exit(run(globals()))
