"""fluid cell adapter: steps tests/modules/fluid/fluid_mirror.py unmodified (spectral
incompressible-flow velocity solver, f_vf_fluid). Not the Max patch.

The solver state is a 256-class velocity vecfield (u, iu, v, iv). The display is the
mirror's own `enc` (the vecfield encode stage), shown with the shared hue-by-direction
map. `fft='np'` is the fast FFT path the mirror's build notes name for long runs.
"""
import fluid_mirror as m
import numpy as np

F32 = np.float32


def _params(ctx):
    return m.Params(
        dt=float(ctx.params["dt"]),
        force=float(ctx.params["force"]),
        viscosity=float(ctx.params["viscosity"]),
        project=1.0,
        drag=float(ctx.params["drag"]),
        gain=float(ctx.params["gain"]),
        drift=float(ctx.params["drift"]),
        src_vecfield=1.0,
        taps=8.0,
        bypass_gate=0.0,
    )


def _seed_vortices(n, seed):
    """A few smoothed random vortices so the cell shows swirls at load, before the
    force has had time to stir the rest state the module itself starts from."""
    rng = np.random.RandomState(seed)
    x, y = np.meshgrid((np.arange(n, dtype=F32) + F32(0.5)) / F32(n),
                       (np.arange(n, dtype=F32) + F32(0.5)) / F32(n), indexing="xy")
    u = np.zeros((n, n), np.float64)
    v = np.zeros((n, n), np.float64)
    for _ in range(5):
        cx, cy, r, s = rng.rand(), rng.rand(), 0.08 + 0.15 * rng.rand(), rng.choice([-1.0, 1.0])
        dx, dy = x - cx, y - cy
        d2 = dx * dx + dy * dy + 1e-4 * np.ones_like(x)
        g = np.exp(-d2 / (2 * r * r))
        w = s * 0.8 * g
        u += -dy * w / np.sqrt(d2)
        v += dx * w / np.sqrt(d2)
    tex = np.zeros((n, n, 4), F32)
    tex[..., 0], tex[..., 2] = np.clip(u, -1, 1), np.clip(v, -1, 1)
    return tex


def _strike(ctx):
    """A short-lived impulse: one fresh random vortex pair, encoded as a real
    f_vecfield (B = 0.5, the mirror's content gate) at solver resolution."""
    n = ctx.n
    rng = np.random.RandomState(1013 * ctx.t + 7)
    st = np.zeros((n, n, 4), F32)
    x, y = np.meshgrid((np.arange(n, dtype=F32) + F32(0.5)) / F32(n),
                       (np.arange(n, dtype=F32) + F32(0.5)) / F32(n), indexing="xy")
    u = np.zeros((n, n), np.float64)
    v = np.zeros((n, n), np.float64)
    for _ in range(2):
        cx, cy, r = rng.rand(), rng.rand(), 0.1 + 0.12 * rng.rand()
        s = rng.choice([-1.0, 1.0])
        dx, dy = x - cx, y - cy
        g = np.exp(-((dx * dx + dy * dy) / (2 * r * r)).astype(np.float64))
        u += -dy * s * g
        v += dx * s * g
    st[..., 0] = np.clip(u * 0.5 + 0.5, 0, 1).astype(F32)      # R = v * 0.5 + 0.5
    st[..., 1] = np.clip(v * 0.5 + 0.5, 0, 1).astype(F32)      # G
    st[..., 2] = F32(0.5)                                       # B = 0.5: a real vecfield
    st[..., 3] = F32(1.0)
    return st


def init(ctx):
    return {"s": _seed_vortices(ctx.n, ctx.seed)}


def step(state, ctx):
    force = ctx.src if ctx.src is not None else None
    if ctx.event == "strike":
        force = _strike(ctx)
    p = _params(ctx)
    s = state["s"]
    for _ in range(int(ctx.params["steps"])):
        s = m.step(s, force, p, fft="np")
    state["s"] = s
    return state


def render(state, ctx):
    tex = m.enc(None, state["s"], 1.0, 0.0, 1.0, size=(ctx.n, ctx.n))
    return ctx.viz.vec_to_rgb(tex, gain=float(ctx.params["dgain"]))


def info(state, ctx):
    return "flow energy %.3f" % m.energy(state["s"])
