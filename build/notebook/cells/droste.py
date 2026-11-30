"""droste cell adapter: calls tests/modules/droste/droste_mirror.py unmodified (f_droste log-polar zoom).
Stateless class P: render does the whole pass from ctx.src."""
import droste_mirror as m


def init(ctx):
    return None


def render(state, ctx):
    time_s = ctx.t / 60.0 * float(ctx.params["speed"])
    out = m.droste_pass(
        ctx.src,
        zoom=float(ctx.params["zoom"]),
        n_arms=float(ctx.params["n_arms"]),
        time_s=time_s,
        twist=float(ctx.params["twist"]),
        rotation=float(ctx.params["rotation"]),
    )
    return ctx.viz.tex_to_rgb(out)
