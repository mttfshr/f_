"""
f_sandpile -- definition.py   (spec, plan, tasks: .specify/stable/f_sandpile/)

A generator that runs an Abelian sandpile: grains are dropped on a grid, a cell with four or more gives one to each
side neighbor per four, and grains that cross the edge are lost. Outlet 0 is the grain heights, outlet 1 the
topplings with a fading trail.

Stage chain (the f_ca hold and step loop with two map stages and four step stages), float32 at one texel per cell:
    maps_a -> maps_b -> s1..s4 and view (cold)        hold -> s1 -> s2 -> s3 -> s4 -> view        s4 -> hold
  maps_a  rain weight and lump size per cell, from the rain map and the threshold image
  maps_b  adds the mask and the wind (the vecfield times the wind dial); maps_a's output arriving renders it
  hold    keeps last frame's state (identity)
  s1-4    one codebox; each applies one generation if one is still owed. A frame owes at most four
  view    square cells at the render size, out1 heights, out2 topplings; bypass blacks this stage only

The stages must be banged in order, so they do not use draw_triggers (Max would order the bangs by box position)
or the source archetype's own trigger (render_trigger "inlet"): `r draw` feeds a [t b b b b b b], whose outlets
fire right to left: maps_a, s1 to s4, view. The state and the maps arrive on cold inlets.

Inlets, each through vs_inState, which sets a connected flag; none is drawn:
  0  rain map (brighter gets more grains), with the control messages
  1  threshold image (brighter cells topple in larger lumps)
  2  mask (dark is outside the pile)
  3  wind vecfield

Clock (as f_ca): [vs_newTime] runs at speed / 1048576 cycles per second; its 0..1 phase times 1048576 is the whole
generation count `tick`.

Reset (the button, or the message `reset`) adds one to a count, reset_num. A change of the cells number also adds
one, so the grid restarts at the new size.

Sources: ideas/sandpile.md, through .specify/stable/f_sandpile/spec.md. The Abelian sandpile is standard, from model
memory, not checked. The loop, clock, sizing and reset follow f_ca (our own code).
"""

_STATE = "@adapt 0 @dim 256 256 @type float32"    # resized to the grid by the raw boxes below
_STEPS = ["s1", "s2", "s3", "s4"]

patcher = {
    "name":        "f_sandpile",
    "prefix":      "sp",
    "title":       "Sandpile",
    "archetype":   "source",
    "render_trigger": "inlet",          # the raw t box below bangs the stages in order

    "render_dim": {
        "width_param":  "width",
        "height_param": "height",
        "param_stages": ["maps_a", "maps_b", *_STEPS, "primary"],
        "size_stages":  ["primary"],
    },
    "bypass_mode": "param",             # jsui -> prepend param bypass_gate -> view (the primary)

    "inlet_comment": "rain map texture (brighter gets more grains) / control",
    "inlet_fanout": {"texture": [["maps_a", 1]], "state": ["maps_a"], "state_param": "src_map"},
    "mod_inlets": [
        {"label": "threshold image (brighter topples in larger lumps)", "state_param": "src_thr",
         "fanout": [["maps_a", 2]], "state_nodes": ["maps_a", "view"]},
        {"label": "mask texture (dark is outside the pile)", "state_param": "src_mask",
         "fanout": [["maps_b", 1]], "state_nodes": ["maps_b"]},
        {"type": "vec", "label": "vecfield: the wind", "state_param": "src_wind", "fanout": [["maps_b", 2]], "state_nodes": ["maps_b"]},
    ],

    "presentation_width":  190,
    "presentation_height": 212,

    "params": [
        {"name": "start_sel", "type": "menu", "route_name": "start", "options": ["Random", "Empty", "Level 2", "Level 3"], "default": 0,
         "label": "Start", "pix_target": _STEPS,
         "hint": "What a reset starts from: random, empty, or level sand (branching until rain roughens it). Applies at reset"},
        {"name": "spread_amt", "type": "float", "route_name": "spread", "min": 0, "max": 1, "default": 1,
         "label": "Spread", "pix_target": _STEPS,
         "hint": "Where grains land: 0 the middle cell, 1 the whole grid, between a circle. Rain sets the total"},
        {"name": "rain_knob", "type": "float", "route_name": "rain", "min": 0, "max": 1, "default": 0.4,
         "label": "Rain", "pix_target": _STEPS,
         "hint": "Grains dropped per generation over the whole grid: 64 x the value cubed. 0.4 is about 4"},
        {"name": "speed", "type": "float", "min": 0, "max": 240, "default": 60, "label": "Speed", "pix_wire": False,
         "hint": "Generations per second, at most four per frame. 0 holds"},
        {"name": "depth_amt", "type": "float", "route_name": "depth", "min": 0, "max": 1, "default": 0.5,
         "label": "Depth", "pix_target": ["maps_a", "view"],
         "hint": "How far the threshold image (inlet 1) raises the lumps: cells hold up to three times as much"},
        {"name": "wind_amt", "type": "float", "route_name": "wind", "min": 0, "max": 1, "default": 1, "label": "Wind",
         "pix_target": "maps_b",
         "hint": "Strength of the patched vecfield: topplings send more grains the way it points. No vecfield, no wind"},
        {"name": "leak_amt", "type": "float", "route_name": "leak", "min": 0, "max": 1, "default": 0, "label": "Leak",
         "pix_target": _STEPS, "hint": "Some moving grains vanish, so avalanches get smaller. 1 loses one in ten"},
        {"name": "cells", "type": "float", "widget": "numbox", "min": 1, "max": 3840, "default": 256, "label": "Cells",
         "pix_target": ["maps_a", "maps_b", *_STEPS, "view"],
         "hint": "Square cells across the width, up to one per render pixel. A change restarts the grid"},
        {"name": "trail_keep", "type": "float", "widget": "numbox", "route_name": "trail", "min": 0, "max": 1,
         "default": 0.9, "label": "Trail", "pix_target": "view",
         "hint": "How much of the trail (outlet 1) is left after each generation. 1 never fades"},
        {"name": "decay_amt", "type": "float", "widget": "numbox", "route_name": "decay", "min": 0, "max": 1,
         "default": 0, "label": "Decay", "pix_target": [*_STEPS, "view"],
         "hint": "Cells that stop toppling fade out of outlet 0, then start over from the Start choice. 0 is off"},
        {"name": "reset", "type": "raw_ui"},
        {"name": "bypass", "type": "bypass"},

        {"name": "tick",        "type": "internal"},
        {"name": "src_map",     "type": "internal"},
        {"name": "src_thr",     "type": "internal"},
        {"name": "src_mask",    "type": "internal"},
        {"name": "src_wind",    "type": "internal"},
        {"name": "reset_num",   "type": "internal", "pix_target": _STEPS},
        {"name": "bypass_gate", "type": "internal"},
        {"name": "width",       "type": "internal"},
        {"name": "height",      "type": "internal"},
    ],

    "outlets": [{"comment": "grain heights"}, {"comment": "topplings"}],

    "pix_chain": [
        {"id": "maps_a", "name": "#0_sp_maps_a", "gen": "codebox_maps_a.gen", "n_inlets": 3, "n_outlets": 1,
         "pix_attrs": _STATE, "primary": False},
        {"id": "maps_b", "name": "#0_sp_maps_b", "gen": "codebox_maps_b.gen", "n_inlets": 3, "n_outlets": 1,
         "pix_attrs": _STATE, "primary": False},
        {"id": "hold", "name": "#0_sp_hold", "gen": "pass",             "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": _STATE, "primary": False},
        *[{"id": s, "name": f"#0_sp_{s}", "gen": "codebox_step.gen",    "n_inlets": 3, "n_outlets": 1,
           "pix_attrs": _STATE, "primary": False} for s in _STEPS],
        {"id": "view", "name": "#0_sp_view", "gen": "codebox_view.gen", "n_inlets": 3, "n_outlets": 2,
         "pix_attrs": "@adapt 0 @dim 256 256 @type char", "primary": True},
    ],
    "pix_wires": [
        ["maps_a", 0, "maps_b", 0],                     # hot: renders maps_b
        *[["maps_b", 0, s, 2] for s in _STEPS],         # maps (cold)
        ["maps_b", 0, "view", 2],
        ["hold", 0, "s1", 1],       # previous state (cold)
        ["s1", 0, "s2", 1],
        ["s2", 0, "s3", 1],
        ["s3", 0, "s4", 1],
        ["s4", 0, "hold", 0],       # feedback edge
        ["s4", 0, "view", 1],       # state -> view (cold)
    ],
}


# ---- raw boxes: the draw order, the clock and reset -------------------------------------------------------------------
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


_RDRAW = 9              # our own `r draw`

patcher["raw_boxes"] = [
    _obj(9, "r draw", 0, 1, [500.0, 260.0, 50.0, 22.0]),
    _obj(1, "t b b b b b b", 1, 6, [500.0, 300.0, 100.0, 22.0], ["bang"] * 6),
    _obj(2, "loadbang", 0, 1, [500.0, 360.0, 60.0, 22.0], ["bang"]),
    _obj(3, "1", 2, 1, [500.0, 400.0, 30.0, 22.0]),
    _obj(4, "/ 1048576.", 2, 1, [590.0, 400.0, 70.0, 22.0], ["float"]),
    _obj(5, "vs_newTime", 3, 1, [500.0, 440.0, 80.0, 22.0]),
    _obj(6, "zl slice 1", 2, 2, [500.0, 480.0, 70.0, 22.0]),
    _obj(7, "expr int($f1 * 1048576)", 1, 1, [500.0, 520.0, 150.0, 22.0], ["int"]),
    _obj(8, "prepend param tick", 1, 1, [500.0, 560.0, 150.0, 22.0]),
]

patcher["raw_lines"] = [
    _line(_RDRAW, 0, 1, 0),
    _line(1, 5, _PIX["maps_a"], 0),        # right to left: the maps first
    *[_line(1, 4 - k, _PIX[s], 0) for k, s in enumerate(_STEPS)],
    _line(1, 0, "obj-5", 0),               # then the view (the primary pix)
    _line(2, 0, 3, 0),
    _line(3, 0, 5, 0),                     # shape
    _line(3, 0, 5, 1),                     # freq
    _line(_widget("speed"), 0, 4, 0),
    _line(4, 0, 5, 2),
    _line(5, 0, 6, 0),
    _line(6, 1, 7, 0),                     # the list after the word `time`
    _line(7, 0, 8, 0),
    *[_line(8, 0, _PIX[s], 0) for s in _STEPS],
]


# reset: the button (or the route's message) bangs a counter, whose next value goes to the two grid stages.
# [i] sends its stored value, so it starts one past the codebox default (reset_num 1): the first press must
# already be a change.
_ROUTE = "obj-4"
_RESET_OUTLET = 10      # route: start spread rain speed depth wind leak cells trail decay reset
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
    *[_line(24, 0, _PIX[s], 0) for s in _STEPS],
]


# a new cell count restarts the grid
patcher["raw_boxes"] += [
    _obj(40, "expr int($f1 + 0.5)", 1, 1, [1060.0, 320.0, 110.0, 22.0], ["int"]),
    _obj(41, "change", 1, 3, [1060.0, 350.0, 50.0, 22.0], ["", "int", "int"]),
    _obj(42, "t b", 1, 1, [1060.0, 380.0, 30.0, 22.0], ["bang"]),
]
patcher["raw_lines"] += [
    _line(_widget("cells"), 0, 40, 0),
    _line(40, 0, 41, 0),
    _line(41, 0, 42, 0),
    _line(42, 0, 22, 0),                   # the reset counter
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
    *[_line(67, 0, _PIX[s], 0) for s in _CHAIN],    # maps, state and steps
]


def _at(x, y, w, h):
    return {"presentation_rect": [float(x), float(y), float(w), float(h)]}


# the Start menu; dials rain, speed, depth, then spread, wind, leak; numboxes cells, trail, decay
# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    "start_sel.label": _at(8, 24, 34, 18), "start_sel.ctl": _at(44, 25, 98, 15),
    "rain_knob.label": _at(3, 46, 46, 18), "rain_knob.ctl": _at(12, 64, 27, 43),
    "speed.label": _at(49, 46, 46, 18), "speed.ctl": _at(58, 64, 27, 43),
    "depth_amt.label": _at(95, 46, 46, 18), "depth_amt.ctl": _at(104, 64, 27, 43),
    "spread_amt.label": _at(3, 110, 46, 18), "spread_amt.ctl": _at(12, 128, 27, 43),
    "wind_amt.label": _at(49, 110, 46, 18), "wind_amt.ctl": _at(58, 128, 27, 43),
    "leak_amt.label": _at(95, 110, 46, 18), "leak_amt.ctl": _at(104, 128, 27, 43),
    "cells.label": _at(3, 174, 46, 18), "cells.ctl": _at(6, 192, 40, 15),
    "trail_keep.label": _at(49, 174, 46, 18), "trail_keep.ctl": _at(52, 192, 40, 15),
    "decay_amt.label": _at(95, 174, 46, 18), "decay_amt.ctl": _at(98, 192, 40, 15),
}
# END overrides

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "cols": 3,
    "pitch": 48,
    "menus": ["start_sel"],
    "rows": [["rain_knob", "speed", "depth_amt"], ["spread_amt", "wind_amt", "leak_amt"],
             ["cells", "trail_keep", "decay_amt"]],
    "buttons": ["reset"],
}
