"""vf_lbm cell adapter: steps tests/modules/vf_lbm/vf_lbm_mirror.py unmodified.
D2Q9 BGK lattice Boltzmann channel flow around an obstacle; display is the
mirror's FR-008 velocity encode (R = ux, G = uy, 0.5 = zero, gain-limited).

The mirror has no init: the state is built from equilibrium + pack (per the
architect's note), on the mirror's literal 192 x 108 lattice, with a disc
obstacle mask and the Zou/He inflow velocity U0. Display planes are resized to
the render size by nearest-neighbor tile indexing (a plain magnification).
"""
import math

import numpy as np

import vf_lbm_mirror as m

# Mirror solver lattice is fixed (192, 108) per the codeboxes/doc.
LW, LH = 192, 108


def _mask_lattice(n, radius_frac, cx_frac=0.3, cy_frac=0.5):
    """Disc obstacle on the solver lattice, first/last columns clear (per the
    module: a covered outflow column drains mass). y flips to put row 0 at the
    bottom (gpu_sim texture convention)."""
    Y, X = np.mgrid[0:LH, 0:LW]
    cy = cy_frac * LH
    cx = cx_frac * LW
    sy = np.abs((Y + 0.5) - cy) / LH
    sx = np.abs((X + 0.5) - cx) / LW
    mask = (sx * sx + sy * sy) < radius_frac * radius_frac
    mask[:, 0] = False
    mask[:, -1] = False
    return mask


def _state(U0, tilt_deg, seed):
    rho = np.ones((LH, LW), dtype=np.float32)
    th = math.radians(max(min(tilt_deg, 30.0), -30.0))
    ux = np.float32(U0) * math.cos(th)
    uy = np.float32(U0) * math.sin(th)
    f = m.equilibrium(rho, np.full((LH, LW), ux, np.float32),
                      np.full((LH, LW), uy, np.float32))
    # tiny sideways ripple to break symmetry (per the doc's seed note); phase,
    # wave number and sign come from the seed so a reseed starts a new pattern.
    rs = np.random.RandomState(seed & 0x7FFFFFFF)
    k = 0.2 + 0.2 * rs.random_sample()
    phase = 6.2831853 * rs.random_sample()
    sign = 1.0 if rs.random_sample() < 0.5 else -1.0
    X = (np.arange(LW, dtype=np.float32) + 0.5)
    ripple = sign * 0.02 * np.float32(U0) * np.sin(np.float32(k) * X + np.float32(phase))[None, :]
    for i in range(9):
        f[i] = f[i] + ripple * np.float32(m.E[i, 1])
    return m.pack(f)


def init(ctx):
    U0 = float(ctx.params["wind"])
    tilt = float(ctx.params["tilt"])
    state = {
        "planes": _state(U0, tilt, ctx.seed),
        "mask": _mask_lattice(LW, float(ctx.params["radius"]),
                              float(ctx.fixed.get("obstacle_x", 0.3))),
        "L0": np.float32(m.omega_from_nu(float(ctx.params["visc"]))),
        "age": 0,
    }
    return state


def step(state, ctx):
    omega = m.omega_from_nu(float(ctx.params["visc"]))
    if ctx.event == "strike":
        state["planes"] = _state(float(ctx.params["wind"]),
                                 float(ctx.params["tilt"]),
                                 (int(ctx.seed) + 101) & 0x7FFF)
        state["age"] = 0
    tilt = float(ctx.params["tilt"])
    U0 = float(ctx.params["wind"])
    if U0 < 0.02:  # mirror's inflow edge is rough below ~0.02; keep a floor
        U0 = 0.02
    for _ in range(int(ctx.params["steps"])):
        state["planes"], enc = m.lbm_step(state["planes"], state["mask"],
                                          omega, U0, 3.0, tilt=tilt)
        state["age"] += 1
    return state


def render(state, ctx):
    planes = state["planes"]
    gain = float(ctx.params["gain"])
    view = str(ctx.params["view"])
    if view == "macro":
        f = m.unpack(planes)
        rho, ux, uy = m.macro(f)
        enc = np.zeros((LH, LW, 4), np.float32)
        enc[..., 0] = 0.5 + np.clip(gain * ux, -0.45, 0.45)
        enc[..., 1] = 0.5 + np.clip(gain * uy, -0.45, 0.45)
        enc[..., 2] = 0.5
        enc[..., 3] = 1.0
        tex = enc
    else:
        tex = m.encode(planes, gain)
    # nearest-neighbor magnification from the 192x108 lattice to ctx.n
    yi = ((np.arange(ctx.n) + 0.5) * LH // ctx.n).astype(int)
    xi = ((np.arange(ctx.n) + 0.5) * LW // ctx.n).astype(int)
    up = tex[yi][:, xi]
    return ctx.viz.tex_to_rgb(up)


def info(state, ctx):
    f = m.unpack(state["planes"])
    rho, ux, uy = m.macro(f)
    return "age %d | peak|u| %.3f | rho %.2f" % (
        state["age"], float(np.max(np.hypot(ux, uy))), float(rho.mean()))
