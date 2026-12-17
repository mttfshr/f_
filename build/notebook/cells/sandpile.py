"""sandpile cell adapter: runs tests/modules/sandpile/sandpile_mirror.py unmodified (f_sandpile). Not the Max patch.

Class S: the grid and the generation count are the state. The module has four texture inlets; here one picture
takes one job at a time (rain map, lumps or mask) and the second source is the wind vecfield.
"""
import numpy as np

import sandpile_mirror as m

CELLS = 128


def _maps(ctx):
    use = ctx.params["picture"]
    size = dict(cells=CELLS, width=CELLS, height=CELLS)
    a = m.maps_a(ctx.src, ctx.src, depth_amt=0.5, src_map=int(use == "rain"), src_thr=int(use == "lumps"), **size)
    return m.maps_b(a, ctx.src, ctx.src2, wind_amt=ctx.params["wind"], src_mask=int(use == "mask"), src_wind=1, **size)


def init(ctx):
    return {"state": m.new_state(CELLS, CELLS), "tick": 0, "owed": 0.0, "maps": None, "reset": ctx.seed}


def step(st, ctx):
    p = ctx.params
    st["maps"] = _maps(ctx)
    st["owed"] += p["speed"] / 60
    st["tick"] += int(st["owed"])
    st["owed"] -= int(st["owed"])
    st["state"] = m.frame(
        st["state"], st["maps"], cells=CELLS, width=CELLS, height=CELLS,
        rain_knob=p["rain"], spread_amt=p["spread"],
        start_sel=["random", "empty", "level 2", "level 3"].index(p["start"]),
        decay_amt=p["decay"], tick=st["tick"], reset_num=st["reset"],
    )
    return st


def render(st, ctx):
    heights, topplings = m.view(
        st["state"], st["maps"], cells=CELLS, width=ctx.n, height=ctx.n, decay_amt=ctx.params["decay"],
        src_thr=int(ctx.params["picture"] == "lumps"))
    return ctx.viz.tex_to_rgb(heights if ctx.params["show"] == "heights" else topplings)
