"""ks cell adapter: steps tests/modules/ks/ks_mirror.py unmodified (Kuramoto-Sivashinsky). Not the Max patch.

fast_fft=True swaps the GPU-order pass-DFT chain for np.fft (the mirror's own docstring: for long runs; its tests
check the two equal at N = 32). The display is the mirror's `encode`, a bounded half-range map of u.
"""
import ks_mirror as m


def _p(ctx):
    return m.Params(rate=float(ctx.params["rate"]), L=float(ctx.fixed["L"]), fast_fft=True)


def init(ctx):
    return m.seed_state(ctx.n, ctx.n, ctx.seed)


def step(state, ctx):
    p = _p(ctx)
    for _ in range(int(ctx.params["steps"])):
        state, _display = m.ks_frame(state, p)
    return state


def render(state, ctx):
    # gain is display only: u is scaled before the mirror's encode (0.5 + 0.25 u), so small early amplitudes show.
    u = state.copy()
    u[..., 0] *= float(ctx.params["gain"])
    return ctx.viz.tex_to_rgb(m.encode(u, sharp=float(ctx.params["sharp"])))
