"""rulerow cell adapter: steps tests/modules/rulerow/rulerow_mirror.py unmodified (f_rulerow). Not the Max patch.

Class S: the history is the state. As in the module, a change of cells restarts, a change of seed or a
Reseed takes a new start, and Spark flips the middle cell of the newest row. No texture seed here.
"""
import rulerow_mirror as m


def init(ctx):
    return {"state": m.new_state(), "reset": ctx.seed, "spark": 0, "cells": None}


def step(st, ctx):
    p = ctx.params
    if ctx.event == "spark":
        st["spark"] += 1
    cells = int(p["cells"])
    if st["cells"] is not None and cells != st["cells"]:
        st["reset"] += 1
    st["cells"] = cells
    st["state"] = m.step(
        st["state"],
        row_rule=int(p["rule"]),
        cells=cells,
        tick=int(ctx.t * p["speed"] / 60),
        reset_num=st["reset"],
        spark_num=st["spark"],
        seed_sel=int(p["seed"] == "random"),
        edge_off=int(p["edge"] == "off"),
    )
    return st


def render(st, ctx):
    return ctx.viz.tex_to_rgb(m.view(st["state"], cells=int(ctx.params["cells"]), width=ctx.n, height=ctx.n))
