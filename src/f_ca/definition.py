"""
f_ca -- definition.py   (spec, plan, tasks: .specify/stable/f_ca/)

A generator that runs a grid cellular automaton: cells on a square grid are updated from their neighbors once per
generation. Outlet 0 is the cells, outlet 1 a trail that fades where cells have been.

Stage chain (the f_rulerow hold and step loop with one more stage), float32 state at one texel per cell:
    hold -> step -> half -> view        half -> hold (feedback)
  hold  keeps last frame's state (identity)
  step  one generation when the clock's count changes; a reset count seeds the grid
  half  Ising's second checkerboard color; for every other rule, a copy
  view  square cells at the render size, out1 cells, out2 trail; bypass blacks this stage only

`r draw` bangs step, half and view; the state arrives on cold inlets, so the loop advances once per frame. The
inlet's texture reaches step and half (their in3), through vs_inState, which sets src_seed: with Seed on Texture a
reset reads it (light is on). It is never drawn.

Clock (as f_rulerow): [vs_newTime] runs at speed / 1048576 cycles per second; its 0..1 phase times 1048576 is the
whole generation count `tick`. One generation per change, so at most one per frame.

Reset (the button, or the message `reset`) adds one to a count, reset_num. A change of the cells number (whole
cells) also adds one, so the grid restarts at the new size. A change between rule families (Life, Ising) adds one
too; the Life-family rules keep the grid.

Rule: five Life-family rules, then Ising (rule 5) and forest fire (rule 6). The dials `a` and `b` are shared and their labels follow the
rule: Life uses `a` as birth noise and hides `b`; Ising uses `a` as temperature (0..1 is 0..5)
and `b` as the field (0.5 is none); forest fire uses `a` as growth and `b` as lightning (0 is none), and its trail
follows the fire only. In Ising a patched texture also adds to the field per cell, whatever Seed says.

Sources: ideas/f_ca.md, through .specify/stable/f_ca/spec.md, where the comparison with the webgpgpu lessons is recorded
(idea only; no code or constants). Life and its family rules and checkerboard Ising are standard, from model
memory, not checked.
"""

_STATE = "@adapt 0 @dim 256 256 @type float32"    # resized to the grid by the raw boxes below
_GRID = ["step", "half"]

patcher = {
    "name":        "f_ca",
    "prefix":      "ca",
    "title":       "Cell Grid",
    "archetype":   "source",

    "render_dim": {
        "width_param":  "width",
        "height_param": "height",
        "param_stages": ["step", "half", "primary"],
        "size_stages":  ["primary"],
    },
    "bypass_mode": "param",             # jsui -> prepend param bypass_gate -> view (the primary)
    "draw_triggers": ["step", "half", "view"],

    "inlet_comment": "seed texture (Seed: Texture; Ising: field) / control",
    "inlet_fanout": {"texture": [["step", 2], ["half", 2]], "state": _GRID, "state_param": "src_seed"},

    "presentation_width":  190,
    "presentation_height": 188,

    "params": [
        {"name": "rule_sel", "type": "menu", "route_name": "rule",
         "options": ["Life", "HighLife", "Day & Night", "Seeds", "Maze", "Ising", "Forest fire"], "default": 0,
         "label": "Rule", "pix_target": "step",
         "hint": "A Life-family rule, Ising spins or a forest fire. Changing between Life rules keeps the grid; other changes restart it"},
        {"name": "knob_a", "type": "float", "route_name": "a", "min": 0, "max": 1, "default": 0, "label": "Noise",
         "pix_target": _GRID,
         "hint": "Life: chance that an off cell turns on by itself. Ising: temperature, critical near 0.45. Forest: growth"},
        {"name": "knob_b", "type": "float", "route_name": "b", "min": 0, "max": 1, "default": 0.5, "label": "",
         "pix_target": _GRID, "hint": "Ising: field, pushing cells off (below 0.5) or on. Forest: lightning, 0 is none. Unused by Life"},
        {"name": "speed", "type": "float", "min": 0, "max": 60, "default": 30, "label": "Speed", "pix_wire": False,
         "hint": "Generations per second, at most one per frame. 0 holds"},
        {"name": "cells", "type": "float", "widget": "numbox", "min": 1, "max": 3840, "default": 256, "label": "Cells",
         "pix_target": ["step", "half", "view"], "hint": "Square cells across the width, up to one per render pixel. A change restarts the grid"},
        {"name": "trail_keep", "type": "float", "widget": "numbox", "route_name": "trail", "min": 0, "max": 1, "default": 0.9,
         "label": "Trail", "pix_target": "view",
         "hint": "How much of the trail (outlet 1) is left after each generation. 1 never fades"},
        {"name": "decay_amt", "type": "float", "widget": "numbox", "route_name": "decay", "min": 0, "max": 1,
         "default": 0, "label": "Decay", "pix_target": "view",
         "hint": "Cells that stay put slowly fade from the main outlet; higher is faster, 0 off. The rules still count them"},
        {"name": "density", "type": "float", "widget": "numbox", "min": 0, "max": 1, "default": 0.35, "label": "Density",
         "pix_target": "step", "hint": "Share of cells on in a random start, at the next reset"},
        {"name": "seed_sel", "type": "menu", "route_name": "seed", "options": ["Random", "Texture"], "default": 0,
         "label": "Seed", "pix_target": "step",
         "hint": "What a reset starts from: random cells, or the light cells of a patched texture"},
        {"name": "edge_off", "type": "menu", "route_name": "edge", "options": ["Wrap", "Off"], "default": 0,
         "label": "Edge", "pix_target": _GRID,
         "hint": "What lies beyond the edges: the other side of the grid, or off cells"},
        {"name": "reset", "type": "raw_ui"},
        {"name": "bypass", "type": "bypass"},

        {"name": "tick",        "type": "internal"},
        {"name": "src_seed",    "type": "internal"},
        {"name": "reset_num",   "type": "internal", "pix_target": _GRID},
        {"name": "bypass_gate", "type": "internal"},
        {"name": "width",       "type": "internal"},
        {"name": "height",      "type": "internal"},
    ],

    "outlets": [{"comment": "cells"}, {"comment": "trail"}],

    "pix_chain": [
        {"id": "hold", "name": "#0_ca_hold", "gen": "pass",              "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": _STATE, "primary": False},
        {"id": "step", "name": "#0_ca_step", "gen": "codebox_step.gen",  "n_inlets": 3, "n_outlets": 1,
         "pix_attrs": _STATE, "primary": False},
        {"id": "half", "name": "#0_ca_half", "gen": "codebox_half.gen",  "n_inlets": 3, "n_outlets": 1,
         "pix_attrs": _STATE, "primary": False},
        {"id": "view", "name": "#0_ca_view", "gen": "codebox_view.gen",  "n_inlets": 2, "n_outlets": 2,
         "pix_attrs": "@adapt 0 @dim 256 256 @type char", "primary": True},
    ],
    "pix_wires": [
        ["hold", 0, "step", 1],     # previous state (cold)
        ["step", 0, "half", 1],     # step -> half (cold)
        ["half", 0, "hold", 0],     # feedback edge
        ["half", 0, "view", 1],     # state -> view (cold)
    ],
}


# ---- raw boxes: the clock, reset and the rule family ------------------------------------------------------------------
# A widget's id is obj-(20 + 3n), n = its place among the panel params; support pix follow in chain order.
_UI = [p["name"] for p in patcher["params"] if p["type"] in ("float", "int", "menu")]
_CHAIN = [s["id"] for s in patcher["pix_chain"] if not s["primary"]]
_BASE = max(50, 20 + 3 * len(_UI) + 2)      # the builder moves the support pix up from 10 widgets (chain_id_base)
_PIX = {n: f"obj-{_BASE + i}" for i, n in enumerate(_CHAIN)}


def _widget(name):
    return f"obj-{20 + 3 * _UI.index(name)}"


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
    _line(_widget("speed"), 0, 4, 0),
    _line(4, 0, 5, 2),
    _line(5, 0, 6, 0),
    _line(6, 1, 7, 0),                     # the list after the word `time`
    _line(7, 0, 8, 0),
    _line(8, 0, _PIX["step"], 0),
    _line(8, 0, _PIX["half"], 0),
]


# reset: the button (or the route's message) bangs a counter, whose next value goes to the two grid stages.
# [i] sends its stored value, so it starts one past the codebox default (reset_num 1): the first press must
# already be a change.
_ROUTE = "obj-4"
_RESET_OUTLET = 10      # route: rule a b speed cells trail decay density seed edge reset
_HINT = "Clear the grid and its trail and start again from the seed"

patcher["raw_boxes"] += [
    {"box": {"id": "obj-raw-20", "maxclass": "button", "patching_rect": [700.0, 320.0, 24.0, 24.0],
             "presentation": 1, "presentation_rect": [156.0, 24.0, 24.0, 24.0], "numinlets": 1, "numoutlets": 1,
             "outlettype": ["bang"], "varname": "reset_button", "hint": _HINT, "annotation": _HINT}},
    {"box": {"id": "obj-raw-21", "maxclass": "comment", "patching_rect": [730.0, 320.0, 50.0, 18.0],
             "presentation": 1, "presentation_rect": [151.0, 49.0, 34.0, 18.0], "fontname": "Ableton Sans Light",
             "fontsize": 9.5, "numinlets": 1, "numoutlets": 0, "text": "Reset", "textjustification": 1,
             "varname": "lbl_reset"}},
    _obj(22, "i 2", 2, 1, [700.0, 380.0, 30.0, 22.0], ["int"]),
    _obj(23, "+ 1", 2, 1, [740.0, 410.0, 30.0, 22.0], ["int"]),
    _obj(24, "prepend param reset_num", 1, 1, [700.0, 440.0, 150.0, 22.0]),
]
patcher["raw_lines"] += [
    _line(_ROUTE, _RESET_OUTLET, 22, 0),
    _line(20, 0, 22, 0),
    _line(22, 0, 23, 0),
    _line(23, 0, 22, 1),                   # keep the next value
    _line(22, 0, 24, 0),
    _line(24, 0, _PIX["step"], 0),
    _line(24, 0, _PIX["half"], 0),
]


# a new cell count restarts the grid; so does a change of rule family (0..4 Life, 5 Ising, 6 forest = 0, 1, 2)
patcher["raw_boxes"] += [
    _obj(40, "expr int($f1 + 0.5)", 1, 1, [1060.0, 320.0, 110.0, 22.0], ["int"]),
    _obj(41, "change", 1, 3, [1060.0, 350.0, 50.0, 22.0], ["", "int", "int"]),
    _obj(42, "t b", 1, 1, [1060.0, 380.0, 30.0, 22.0], ["bang"]),
    _obj(43, "expr ($i1 >= 5) + ($i1 >= 6)", 1, 1, [1200.0, 320.0, 90.0, 22.0], ["int"]),
    _obj(44, "change", 1, 3, [1200.0, 350.0, 50.0, 22.0], ["", "int", "int"]),
    _obj(45, "t b", 1, 1, [1200.0, 380.0, 30.0, 22.0], ["bang"]),
]
patcher["raw_lines"] += [
    _line(_widget("cells"), 0, 40, 0),
    _line(40, 0, 41, 0),
    _line(41, 0, 42, 0),
    _line(42, 0, 22, 0),                   # the reset counter
    _line(_widget("rule_sel"), 0, 43, 0),
    _line(43, 0, 44, 0),
    _line(44, 0, 45, 0),
    _line(45, 0, 22, 0),
]


# the shared dials' labels follow the rule family (obj-raw-43, above). A widget's label is its control's id + 2
def _label(name):
    return f"obj-{22 + 3 * _UI.index(name)}"


def _msg(i, text, rect):
    return {"box": {"id": f"obj-raw-{i}", "maxclass": "message", "text": text, "numinlets": 2, "numoutlets": 1,
                    "outlettype": [""], "patching_rect": rect}}


patcher["raw_boxes"] += [
    _obj(46, "select 0 1 2", 3, 4, [1340.0, 320.0, 80.0, 22.0], ["bang", "bang", "bang", ""]),
    _msg(47, "set Temp", [1340.0, 360.0, 60.0, 22.0]),
    _msg(48, "set Field", [1410.0, 360.0, 60.0, 22.0]),
    _msg(49, "set Noise", [1480.0, 360.0, 60.0, 22.0]),
    # Life does not use `b`: its dial and label are hidden there
    _msg(50, "script sendbox knob_b hidden 1, script sendbox lbl_knob_b hidden 1", [1340.0, 420.0, 380.0, 22.0]),
    _msg(53, "script sendbox knob_b hidden 0, script sendbox lbl_knob_b hidden 0", [1340.0, 450.0, 380.0, 22.0]),
    _obj(54, "thispatcher", 1, 2, [1340.0, 480.0, 70.0, 22.0]),
    _msg(51, "set Grow", [1590.0, 360.0, 60.0, 22.0]),
    _msg(52, "set Lightning", [1660.0, 360.0, 80.0, 22.0]),
]
patcher["raw_lines"] += [
    _line(43, 0, 46, 0),
    _line(46, 0, 49, 0),                   # 0, Life: Noise and a blank
    _line(46, 0, 50, 0),
    _line(46, 1, 47, 0),                   # 1, Ising: Temp and Field
    _line(46, 1, 48, 0),
    _line(46, 2, 51, 0),                   # 2, forest: Grow and Lightning
    _line(46, 2, 52, 0),
    _line(47, 0, _label("knob_a"), 0),
    _line(49, 0, _label("knob_a"), 0),
    _line(51, 0, _label("knob_a"), 0),
    _line(48, 0, _label("knob_b"), 0),
    _line(46, 1, 53, 0),
    _line(46, 2, 53, 0),
    _line(50, 0, 54, 0),
    _line(53, 0, 54, 0),
    _line(2, 0, 43, 0),                    # at load, if the menu has said nothing: the family it holds (Life)
    _line(52, 0, _label("knob_b"), 0),
]


# the state textures are sized to the grid: `cells` across (no more than the render width) by enough rows to cover
# the render, the same numbers the codeboxes compute from cells, width and height
_N = "min(max($i1\\, 1)\\, $i2)"
patcher["raw_boxes"] += [
    _obj(60, "r dim", 0, 1, [1760.0, 320.0, 40.0, 22.0]),
    _obj(61, "route dim", 2, 2, [1760.0, 350.0, 60.0, 22.0]),
    _obj(62, "unpack 0 0", 1, 2, [1760.0, 380.0, 70.0, 22.0], ["int", "int"]),
    _obj(63, "pak 256 256 256", 3, 1, [1760.0, 410.0, 100.0, 22.0]),
    _obj(64, f"expr {_N}", 2, 1, [1760.0, 450.0, 170.0, 22.0], ["int"]),
    _obj(65, f"expr ({_N} * $i3 + $i2 - 1) / $i2", 3, 1, [1940.0, 450.0, 260.0, 22.0], ["int"]),
    _obj(66, "pak 256 256", 2, 1, [1760.0, 490.0, 70.0, 22.0]),
    _obj(67, "prepend dim", 1, 1, [1760.0, 520.0, 80.0, 22.0]),
]
patcher["raw_lines"] += [
    _line(60, 0, 61, 0),
    _line(61, 0, 62, 0),
    _line(62, 0, 63, 1),
    _line(62, 1, 63, 2),
    _line(40, 0, 63, 0),                   # the whole cell count, from the cells dial
    _line(63, 0, 64, 0),
    _line(63, 0, 65, 0),
    _line(64, 0, 66, 0),
    _line(65, 0, 66, 1),
    _line(66, 0, 67, 0),
    _line(67, 0, _PIX["hold"], 0),
    _line(67, 0, _PIX["step"], 0),
    _line(67, 0, _PIX["half"], 0),
]


def _at(x, y, w, h):
    return {"presentation_rect": [float(x), float(y), float(w), float(h)]}


# the rule menu with reset at the top right; the two other menus; three dials (speed, a, b, so the hidden `b` of the
# Life rules leaves no hole); four numboxes
# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    "rule_sel.label": _at(8, 24, 34, 18), "rule_sel.ctl": _at(44, 25, 98, 15),
    "seed_sel.label": _at(10, 44, 50, 18), "seed_sel.ctl": _at(6, 64, 62, 15),
    "edge_off.label": _at(68, 44, 50, 18), "edge_off.ctl": _at(72, 64, 46, 15),
    "speed.label": _at(3, 86, 46, 18), "speed.ctl": _at(12, 104, 27, 43),
    "knob_a.label": _at(49, 86, 46, 18), "knob_a.ctl": _at(58, 104, 27, 43),
    "knob_b.label": _at(95, 86, 46, 18), "knob_b.ctl": _at(104, 104, 27, 43),
    "cells.label": _at(3, 150, 46, 18), "cells.ctl": _at(6, 168, 40, 15),
    "decay_amt.label": _at(49, 150, 46, 18), "decay_amt.ctl": _at(52, 168, 40, 15),
    "trail_keep.label": _at(95, 150, 46, 18), "trail_keep.ctl": _at(98, 168, 40, 15),
    "density.label": _at(141, 150, 46, 18), "density.ctl": _at(144, 168, 40, 15),
}
# END overrides

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "menus": ["rule_sel", "seed_sel", "edge_off"],
    "rows": [["speed", "knob_a", "knob_b"], ["cells", "trail_keep", "decay_amt", "density"]],
    "buttons": ["reset"],
}
