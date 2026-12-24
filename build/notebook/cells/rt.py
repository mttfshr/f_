"""rt cell adapter: steps tests/modules/rt/rt_mirror.py unmodified (f_rt: seed, dye, spectral flow solve, encode).
Not the Max patch.

The flow runs on a grid of fixed["sol"] and the density at the cell's size; the module uses 256 and the render size.
A change of physics, shape or ripples drops again, where the module waits for its Drop button.
"""
import rt_mirror as m


def _params(ctx, salt=0, frame=0):
    p = ctx.params
    return m.Params(buoyancy=float(p["drive"]), viscosity=float(p["viscosity"]), ripples=int(round(p["ripples"])),
                    pour=p["mode"] == "pour", ring=p["shape"] == "ring", image=p["shape"] == "image",
                    finger=p["physics"] == "finger", from_light=p["invert"] == "on", salt=salt, frame=frame)


def _start(ctx):
    p = ctx.params
    return (p["physics"], p["shape"], int(round(p["ripples"])))


def init(ctx):
    sim = m.Sim(_params(ctx, salt=ctx.seed % m.SALT_WRAP), ctx.src, sol=int(ctx.fixed["sol"]), dye=ctx.n)
    return {"sim": sim, "vel": sim.vel, "dye": sim.dye, "start": _start(ctx)}


def step(state, ctx):
    sim = state["sim"]
    sim.p, sim.picture = _params(ctx, sim.p.salt, sim.p.frame), ctx.src
    if ctx.event == "drop" or state["start"] != _start(ctx):
        sim.drop()
        state["start"] = _start(ctx)
    sim.step()
    state["vel"], state["dye"] = sim.vel, sim.dye
    return state


def render(state, ctx):
    look, flow, dens = m.enc(state["vel"], state["dye"], state["sim"].p, (ctx.n, ctx.n))
    show = ctx.params["show"]
    if show == "flow":
        return ctx.viz.vec_to_rgb(flow, gain=8.0)
    return ctx.viz.tex_to_rgb(look if show == "color" else dens)


def info(state, ctx):
    return "%.0f %% of the frame filled" % (100 * float(state["dye"][..., 0].mean()))
