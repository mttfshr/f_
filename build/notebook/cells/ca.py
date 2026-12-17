"""ca cell adapter: steps tests/modules/ca/ca_mirror.py unmodified (f_ca, Cell Grid). Not the Max patch.

Class S. As in the module, a change of cells or of rule family (Life, Ising, forest fire) restarts the grid,
and a change between Life rules keeps it. No texture seed here.
"""
import ca_mirror as m

RULES = ["Life", "HighLife", "Day & Night", "Seeds", "Maze", "Ising", "Forest fire"]


def init(ctx):
    return {"state": None, "tick": 0, "owed": 0.0, "reset": ctx.seed, "shape": None}


def step(st, ctx):
    p = ctx.params
    rule, cells = RULES.index(p["rule"]), int(p["cells"])
    shape = (cells, max(rule - 4, 0))
    if shape != st["shape"]:
        if st["shape"] is not None:
            st["reset"] += 1
        st["shape"] = shape
        st["state"] = m.new_state(cells, cells)
    st["owed"] += p["speed"] / 60
    st["tick"] += int(st["owed"])
    st["owed"] -= int(st["owed"])
    st["state"] = m.generation(
        st["state"], cells=cells, width=ctx.n, height=ctx.n, rule_sel=rule, knob_a=p["a"], knob_b=p["b"],
        tick=st["tick"], reset_num=st["reset"], edge_off=int(p["edge"] == "off"))
    return st


def render(st, ctx):
    p = ctx.params
    cells_out, trail = m.view(st["state"], cells=int(p["cells"]), width=ctx.n, height=ctx.n, decay_amt=p["decay"])
    return ctx.viz.tex_to_rgb(cells_out if p["show"] == "cells" else trail)
