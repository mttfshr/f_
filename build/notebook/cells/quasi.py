"""quasi cell adapter: renders the stateless f_quasi mirror (tests/modules/quasi/quasi_mirror.py
unmodified). Not the Max patch. The module's zoom/drift clocks are frame-based rate dials; here
ctx.t plays the clock: zoom = zoom + zoom_rate * t wrapped, same for drift, exactly the module's
[x - floor(x)] wrap. View picks which outlet to show."""
import quasi_mirror as m


def init(ctx):
    return None


def render(state, ctx):
    n = ctx.n
    zoom = (float(ctx.params["zoom_rate"]) * ctx.t) % 1.0
    drift = (float(ctx.params["drift_rate"]) * ctx.t) % 1.0
    tex, vf, scal = m.render(
        n, n,
        bands=float(ctx.params["bands"]),
        gain=1.0,
        zoom=zoom, drift=drift,
        density=float(ctx.params["density"]),
        envelope=float(ctx.params["envelope"]),
        angle=float(ctx.params["angle"]),
    )
    view = ctx.params["view"]
    if view == "vecfield":
        # the mirror already encodes the vecfield (R,G = v*gain*0.5+0.5), so show it with gain 1
        return ctx.viz.vec_to_rgb(vf, 1.0)
    if view == "scalar":
        return ctx.viz.tex_to_rgb(scal)
    return ctx.viz.tex_to_rgb(tex)
