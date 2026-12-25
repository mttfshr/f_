"""soap cell adapter: steps tests/modules/soap/soap_mirror.py unmodified (f_soap: flow, holes, thickness, color; its Clock is the
script's twin). Not the Max patch.

The frame is square and the flow runs on fixed["long"] cells a side, the film on twice that; the module uses 256 along the long side.
One step of 1/30 s a frame, the longest the module takes. The vecfield inlet (Push in) and Flow out are left at their defaults.
"""
import numpy as np

import soap_mirror as m

DT = 1 / 30


def _dials(ctx):
    p = ctx.params
    return m.Dials(drain=float(p["drain"]), feed=float(p["feed"]), weight=float(p["weight"]), lamp=float(p["light"] == "lamp"))


def init(ctx):
    rnd = np.random.RandomState(ctx.seed % 2 ** 31)
    clock = m.Clock(aspect=1., long=int(ctx.fixed["long"]), rnd=rnd.random_sample)
    film = m.Soap(aspect=1., long=int(ctx.fixed["long"]), d=_dials(ctx), seed=clock.seed)
    return {"soap": film, "clock": clock, "tables": {"white": m.table(0), "lamp": m.table(1)}}


def step(state, ctx):
    p, soap, clock = ctx.params, state["soap"], state["clock"]
    soap.d = _dials(ctx)
    clock.tilt, clock.heal = float(p["tilt"]), float(p["heal"])
    if ctx.event == "pop":
        clock.pop(.2 + .6 * clock.rnd(), .2 + .6 * clock.rnd())
    elif ctx.event == "push":
        side = 1 if clock.rnd() < .5 else -1
        clock.push(.5 - .25 * side, .3 + .4 * clock.rnd(), .3 * side, .2 * (clock.rnd() - .5))
    elif ctx.event == "fresh":
        clock.restart()
    _advance(soap, clock.frame(DT), ctx.src if p["picture"] == "shapes film" else None, ctx.src if p["picture"] == "mask" else None)
    return state


def _advance(s, n, picture, mask):
    """Soap.step, stage for stage, but the input is read once a cell: it is the film's own size here, so there is nothing to average."""
    walls = None if mask is None else m.wall(mask, 2 * s.w, 2 * s.h, n, taps=1)
    st = m.carry(s.flow, s.film, None, n, s.d, walls=walls)
    mw, mh = m.modes(s.w, s.h)
    st = m.spec(m.transform("fy", m.transform("fx", st, mw), mh), n, s.w, s.h)
    st = m.transform("ix", m.transform("iy", st, s.h), s.w)
    new = m.hole(s.holes, s.film, n)
    s.film = m.film(s.film, s.holes, new, st, picture, n, s.d, taps=1, walls=walls)
    s.flow, s.holes = st, new


def render(state, ctx):
    p, soap = ctx.params, state["soap"]
    color, gray, flow = m.look(soap.film, state["tables"][p["light"]], soap.flow, ctx.n, ctx.n, soap.d,
                               mask=ctx.src if p["picture"] == "mask" else None)
    if p["show"] == "flow":
        return ctx.viz.vec_to_rgb(flow, gain=10.0)
    return ctx.viz.tex_to_rgb(color if p["show"] == "film" else gray)


def info(state, ctx):
    return "%.2f microns thick on average" % float(state["soap"].film[..., 0].mean())
