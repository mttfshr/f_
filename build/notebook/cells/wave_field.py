"""wave_field cell adapter: steps tests/modules/wave_field/wave_field_mirror.py unmodified (np.fft path).
Not the Max patch. The repeating strike is the adapter's: the module itself rings once and decays."""
import wave_field_mirror as m


def _params(ctx):
    p = ctx.params
    return m.Params(speed=float(p["speed"]), damping=float(p["damping"]), dispersion=float(p["dispersion"]),
                    edge=float(p["edge"]), gain=float(p["gain"]), fast_fft=True)


def init(ctx):
    p = _params(ctx)
    return m.struck_state(ctx.n, ctx.n, p), None, None


def step(state, ctx):
    field = state[0]
    auto = ctx.params["strikes"] == "repeating" and ctx.t > 0 and ctx.t % 90 == 0
    force = ctx.src if ctx.params["where"] == "picture outlines" else None
    return m.wave_frame(field, _params(ctx), force_tex=force, strike=auto or ctx.event == "strike")


def render(state, ctx):
    field, luma, vec = state
    if luma is None:
        p = _params(ctx)
        luma, vec = m.encode_luma(field, p.gain), m.encode_vec(field, p.gain)
    if ctx.params["view"] == "vecfield":
        return ctx.viz.vec_to_rgb(vec)
    return ctx.viz.tex_to_rgb(luma)
