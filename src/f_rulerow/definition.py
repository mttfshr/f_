"""
f_rulerow -- definition.py   (spec, plan, tasks: .specify/stable/f_rulerow/)

A generator that draws one-row (elementary) cellular automata: each row of on / off cells makes the next by a
rule number 0-255, and the screen scrolls the history, so a change of rule stays visible as a section.

Stage chain (the f_wave_field hold and step loop), history at a fixed 512x512 float32:
    hold -> step -> view        step -> hold (feedback)
  hold  keeps last frame's state (identity)
  step  one row on when the clock's row count changes; reset and spark are counts too
  view  square cells at the render size, newest row at the bottom; bypass blacks this stage only

`r draw` bangs step and view; the feedback arrives on a cold inlet, so the loop advances once per frame.
One outlet. The inlet's texture reaches only the step stage (its in3), through vs_inState, which sets src_seed: with
Seed on Texture, reset and spark read the texture's middle row. It is never drawn.

Clock (as f_bitfield): [vs_newTime] runs at speed / 1048576 cycles per second; its 0..1 phase times 1048576 is
the whole row count `tick`. One row per change, so at most one row per frame.

Reset and spark (buttons, or the messages `reset` and `spark`) each add one to a count, reset_num or spark_num.
Spark flips the middle cell of the newest row: a solid row stays solid under every rule, so it is the way back
that keeps the bands above. A change of the cells number (whole cells) also adds one to reset_num, so the history
restarts. Seed (one cell, random or texture) takes effect at the next reset; Edge (wrap or off) from the next row.

Sources: ideas/f_ca.md, "Rule-number automata". Rule-number automata with Wolfram's numbering and the modular
hash of the random seed are standard techniques, from model memory, not checked. No outside code is used.
"""
from pathlib import Path

_HERE = Path(__file__).parent

_STATE = "@adapt 0 @dim 512 512 @type float32"

patcher = {
    "name":        "f_rulerow",
    "prefix":      "rulerow",
    "title":       "Rule Row",
    "archetype":   "source",

    "render_dim": {
        "width_param":  "width",
        "height_param": "height",
        "param_stages": ["primary"],
        "size_stages":  ["primary"],
    },
    "bypass_mode": "param",             # jsui -> prepend param bypass_gate -> view (the primary)
    "draw_triggers": ["step", "view"],

    "inlet_comment": "seed texture (Seed: Texture) / control",
    "inlet_fanout": {"texture": [["step", 2]], "state": ["step"], "state_param": "src_seed"},

    "presentation_width":  190,
    "presentation_height": 144,

    "params": [
        {"name": "row_rule", "type": "float", "route_name": "rule", "min": 0, "max": 255, "default": 30,
         "label": "Rule", "pix_target": "step",
         "hint": "Which of the 8 neighborhoods of the row above turn a cell on. A change applies from the next row"},
        {"name": "speed", "type": "float", "min": 0, "max": 60, "default": 30, "label": "Speed", "pix_wire": False,
         "hint": "Rows per second, at most one per frame. 0 holds"},
        {"name": "cells", "type": "float", "min": 1, "max": 512, "default": 256, "label": "Cells",
         "pix_target": ["step", "view"], "hint": "Square cells across the width"},
        {"name": "seed_sel", "type": "menu", "route_name": "seed", "options": ["Cell", "Random", "Texture"], "default": 0,
         "label": "Seed", "pix_target": "step",
         "hint": "What the history starts from, at the next reset: one cell in the middle, a random row, or the middle row of a patched texture (light is on)"},
        {"name": "edge_off", "type": "menu", "route_name": "edge", "options": ["Wrap", "Off"], "default": 0,
         "label": "Edge", "pix_target": "step",
         "hint": "What lies beyond the side edges: the other side of the row, or off cells"},
        {"name": "reset", "type": "raw_ui"},
        {"name": "spark", "type": "raw_ui"},
        {"name": "bypass", "type": "bypass"},

        {"name": "tick",        "type": "internal"},
        {"name": "src_seed",    "type": "internal"},
        {"name": "reset_num",   "type": "internal", "pix_target": "step"},
        {"name": "spark_num",   "type": "internal", "pix_target": "step"},
        {"name": "bypass_gate", "type": "internal"},
        {"name": "width",       "type": "internal"},
        {"name": "height",      "type": "internal"},
    ],

    "outlets": [{"comment": "history"}],

    "pix_chain": [
        {"id": "hold", "name": "#0_rulerow_hold", "gen": "pass",              "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": _STATE, "primary": False},
        {"id": "step", "name": "#0_rulerow_step", "gen": "codebox_step.gen",  "n_inlets": 3, "n_outlets": 1,
         "pix_attrs": _STATE, "primary": False},
        {"id": "view", "name": "#0_rulerow_view", "gen": "codebox_view.gen",  "n_inlets": 2, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @dim 256 256 @type char", "primary": True},
    ],
    "pix_wires": [
        ["hold", 0, "step", 1],     # previous state (cold)
        ["step", 0, "hold", 0],     # feedback edge
        ["step", 0, "view", 1],     # state -> view (cold)
    ],
}


# ---- raw boxes: the clock, reset and spark ----------------------------------------------------------------------------
# A widget's id is obj-(20 + 3n), n = its place among the panel params; support pix are obj-50+ in chain order.
_UI = [p["name"] for p in patcher["params"] if p["type"] in ("float", "int", "menu")]
_STEP = "obj-51"


def _obj(i, text, nin, nout, rect, otypes=None):
    return {"box": {"id": f"obj-raw-{i}", "maxclass": "newobj", "text": text, "numinlets": nin,
                    "numoutlets": nout, "outlettype": otypes or [""] * nout, "patching_rect": rect}}


def _line(src, so, dst, di):
    ref = lambda o: o if isinstance(o, str) else f"obj-raw-{o}"
    return {"patchline": {"source": [ref(src), so], "destination": [ref(dst), di]}}


patcher["raw_boxes"] = [
    _obj(2, "loadbang", 0, 1, [500.0, 360.0, 60.0, 22.0], ["bang"]),
    _obj(3, "1", 2, 1, [500.0, 400.0, 30.0, 22.0]),
    _obj(4, "/ 1048576.", 2, 1, [590.0, 400.0, 70.0, 22.0], ["float"]),
    _obj(5, "vs_newTime", 3, 1, [500.0, 440.0, 80.0, 22.0]),
    _obj(6, "zl slice 1", 2, 2, [500.0, 480.0, 70.0, 22.0]),
    _obj(7, "expr int($f1 * 1048576)", 1, 1, [500.0, 520.0, 150.0, 22.0], ["int"]),
    _obj(8, "prepend param tick", 1, 1, [500.0, 560.0, 150.0, 22.0]),
]

patcher["raw_lines"] = [
    _line(2, 0, 3, 0),
    _line(3, 0, 5, 0),                     # shape
    _line(3, 0, 5, 1),                     # freq
    _line(f"obj-{20 + 3 * _UI.index('speed')}", 0, 4, 0),
    _line(4, 0, 5, 2),
    _line(5, 0, 6, 0),
    _line(6, 1, 7, 0),                     # the list after the word `time`
    _line(7, 0, 8, 0),
    _line(8, 0, _STEP, 0),
]


# reset and spark: a button (or the route's message) bangs a counter, whose next value goes to the step stage.
# [i] sends its stored value, so it starts one past the codebox default (reset_num 1, spark_num 0): the first
# press must already be a change.
_ROUTE = "obj-4"


def _ui(i, cls, rect, shown, **kw):
    return {"box": {"id": f"obj-raw-{i}", "maxclass": cls, "patching_rect": rect, "presentation": 1,
                    "presentation_rect": shown, **kw}}


for _k, (_name, _start, _x, _hint) in enumerate([
        ("reset", 2, 127.0, "Clear the screen and start again from one cell"),
        ("spark", 1, 158.0, "Flip the middle cell of the newest row: restarts a solid row, keeps the history")]):
    _b = 20 + 10 * _k
    _px = 700.0 + 180.0 * _k
    patcher["raw_boxes"] += [
        _ui(_b, "button", [_px, 320.0, 24.0, 24.0], [_x, 112.0, 24.0, 24.0], numinlets=1, numoutlets=1,
            outlettype=["bang"], varname=f"{_name}_button", hint=_hint, annotation=_hint),
        _ui(_b + 1, "comment", [_px + 30.0, 320.0, 50.0, 18.0], [_x - 5.0, 96.0, 34.0, 18.0],
            fontname="Ableton Sans Light", fontsize=9.5, numinlets=1, numoutlets=0, text=_name.capitalize(),
            textjustification=1, varname=f"lbl_{_name}"),
        _obj(_b + 2, f"i {_start}", 2, 1, [_px, 380.0, 30.0, 22.0], ["int"]),
        _obj(_b + 3, "+ 1", 2, 1, [_px + 40.0, 410.0, 30.0, 22.0], ["int"]),
        _obj(_b + 4, f"prepend param {_name}_num", 1, 1, [_px, 440.0, 150.0, 22.0]),
    ]
    patcher["raw_lines"] += [
        _line(_ROUTE, 5 + _k, _b + 2, 0),      # route: rule speed cells seed edge reset spark
        _line(_b, 0, _b + 2, 0),
        _line(_b + 2, 0, _b + 3, 0),
        _line(_b + 3, 0, _b + 2, 1),           # keep the next value
        _line(_b + 2, 0, _b + 4, 0),
        _line(_b + 4, 0, _STEP, 0),
    ]


# a new cell count restarts the history: the rows kept were computed at another width
patcher["raw_boxes"] += [
    _obj(40, "expr int($f1 + 0.5)", 1, 1, [1060.0, 320.0, 110.0, 22.0], ["int"]),
    _obj(41, "change", 1, 3, [1060.0, 350.0, 50.0, 22.0], ["", "int", "int"]),
    _obj(42, "t b", 1, 1, [1060.0, 380.0, 30.0, 22.0], ["bang"]),
]
patcher["raw_lines"] += [
    _line(f"obj-{20 + 3 * _UI.index('cells')}", 0, 40, 0),
    _line(40, 0, 41, 0),
    _line(41, 0, 42, 0),
    _line(42, 0, 22, 0),                   # the reset counter
]


def _at(x, y, w, h):
    return {"presentation_rect": [float(x), float(y), float(w), float(h)]}


# three primary dials; under them the two menus and the two buttons
# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    "row_rule.label": _at(10, 22, 50, 18), "row_rule.ctl": _at(21, 40, 27, 43),
    "speed.label": _at(70, 22, 50, 18), "speed.ctl": _at(81, 40, 27, 43),
    "cells.label": _at(130, 22, 50, 18), "cells.ctl": _at(141, 40, 27, 43),
    "seed_sel.label": _at(10, 96, 50, 18), "seed_sel.ctl": _at(6, 116, 62, 15),
    "edge_off.label": _at(68, 96, 50, 18), "edge_off.ctl": _at(72, 116, 46, 15),
}
# END overrides

# Panel glyphs (ideas/ui_design_concepts.md "Panel visuals"): one under each dial
patcher["glyph_strips"] = [
    {"y": 83.0, "glyphs": [("row_rule", "rule_bits", 20.5), ("speed", "speed_arrow", 80.5), ("cells", "cell_count", 140.5)]},
]

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "cols": 3,
    "menus": ["seed_sel", "edge_off"],
    "rows": [["row_rule", "speed", "cells"]],
    "buttons": ["reset", "spark"],
}
