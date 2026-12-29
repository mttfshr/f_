"""
f_substitution -- definition.py   (spec, plan, tasks: .specify/stable/f_substitution/)

A generator that draws substitution tiles: two symbols, each expanding into a 2 x 2 block of symbols
at every level. The whole table is one byte, the rule. Levels can use different rules (rule + level x
step), and the rules drift over time, one bit at a time, coarse levels least often.

One outlet. Archetype `dual` as f_quasi (the inlet's texture is never read), `r draw` renders every
frame, size from Vsynth (`render_dim`, `@adapt 0`). Bypass is `bypass_gate`: black.

Clock (as f_bitfield): [vs_newTime] runs at speed / 1048576 cycles per second; its 0..1 phase times
1048576 is the whole step count `time_step`.

Sources: ideas/substitution_tiles.md. Substitution systems, Thue-Morse and Gray code are standard
techniques, from model memory, not checked. No outside code is used.
"""
from pathlib import Path

_HERE = Path(__file__).parent

patcher = {
    "name":        "f_substitution",
    "prefix":      "substitution",
    "object_name": "#0_substitution_pix",
    "title":       "Substitution",
    "archetype":   "dual",

    "pix_attrs":   "@adapt 0 @dim 256 256 @type char",
    "render_dim": {
        "width_param":  "width",
        "height_param": "height",
        "param_stages": ["primary"],
        "size_stages":  ["primary"],
    },
    "bypass_mode": "param",

    "inlet_comment": "control",

    "presentation_width":  190,
    "presentation_height": 148,

    "params": [
        {"name": "sub_rule", "type": "float", "route_name": "rule", "min": 0, "max": 255, "default": 150,
         "label": "Rule", "hint": "Which block each of the two symbols turns into"},
        {"name": "speed", "type": "float", "min": 0, "max": 30, "default": 0, "label": "Speed", "pix_wire": False,
         "hint": "Changes per second at the finest level; each coarser level changes half as often. 0 holds"},
        {"name": "cells", "type": "float", "min": 1, "max": 512, "default": 64, "label": "Cells",
         "hint": "Square cells across the width"},
        {"name": "sub_levels", "type": "int", "route_name": "levels", "min": 1, "max": 9, "default": 6,
         "label": "Levels", "hint": "How many times the blocks expand. The figure is 2 to this many cells square"},
        {"name": "level_step", "type": "int", "route_name": "step", "min": 0, "max": 255, "default": 0,
         "label": "Step", "hint": "Each level uses the rule plus this much more than the one below. 0 is one rule throughout"},
        {"name": "start_sym", "type": "header_toggle", "route_name": "start", "min": 0.0, "max": 1.0, "default": 0.0,
         "label": "Start B", "header_label": "Start B", "hint": "Which symbol the expansion begins with"},
        {"name": "bypass", "type": "bypass"},

        {"name": "time_step",   "type": "internal"},
        {"name": "src_mode",    "type": "internal"},
        {"name": "bypass_gate", "type": "internal"},
        {"name": "width",       "type": "internal"},
        {"name": "height",      "type": "internal"},
    ],

    "outlets": [{"comment": "pattern"}],

    "codebox": (_HERE / "codebox_substitution.gen").open(newline="").read(),
}


# ---- raw boxes: the clock ----------------------------------------------------------------------------
# A widget's id is obj-(20 + 3n), n = its place among the panel params; the single pix is obj-5.
_UI = [p["name"] for p in patcher["params"] if p["type"] in ("float", "int")]
_PIX = "obj-5"


def _obj(i, text, nin, nout, rect, otypes=None):
    return {"box": {"id": f"obj-raw-{i}", "maxclass": "newobj", "text": text, "numinlets": nin,
                    "numoutlets": nout, "outlettype": otypes or [""] * nout, "patching_rect": rect}}


def _line(src, so, dst, di):
    ref = lambda o: o if isinstance(o, str) else f"obj-raw-{o}"
    return {"patchline": {"source": [ref(src), so], "destination": [ref(dst), di]}}


patcher["raw_boxes"] = [
    _obj(1, "r draw", 0, 1, [500.0, 320.0, 50.0, 22.0]),
    _obj(2, "loadbang", 0, 1, [500.0, 360.0, 60.0, 22.0], ["bang"]),
    _obj(3, "1", 2, 1, [500.0, 400.0, 30.0, 22.0]),
    _obj(4, "/ 1048576.", 2, 1, [590.0, 400.0, 70.0, 22.0], ["float"]),
    _obj(5, "vs_newTime", 3, 1, [500.0, 440.0, 80.0, 22.0]),
    _obj(6, "zl slice 1", 2, 2, [500.0, 480.0, 70.0, 22.0]),
    _obj(7, "expr int($f1 * 1048576)", 1, 1, [500.0, 520.0, 150.0, 22.0], ["int"]),
    _obj(8, "prepend param time_step", 1, 1, [500.0, 560.0, 150.0, 22.0]),
]

patcher["raw_lines"] = [
    _line(1, 0, _PIX, 0),                  # r draw -> the pix (render trigger)
    _line(2, 0, 3, 0),
    _line(3, 0, 5, 0),                     # shape
    _line(3, 0, 5, 1),                     # freq
    _line(f"obj-{20 + 3 * _UI.index('speed')}", 0, 4, 0),
    _line(4, 0, 5, 2),
    _line(5, 0, 6, 0),
    _line(6, 1, 7, 0),                     # the list after the word `time`
    _line(7, 0, 8, 0),
    _line(8, 0, _PIX, 0),
]


def _at(x, y, w, h):
    return {"presentation_rect": [float(x), float(y), float(w), float(h)]}


# three primary dials on the first row, the two number boxes under them
# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    "sub_rule.label": _at(10, 22, 50, 18), "sub_rule.ctl": _at(21, 40, 27, 43),
    "speed.label": _at(70, 22, 50, 18), "speed.ctl": _at(81, 40, 27, 43),
    "cells.label": _at(130, 22, 50, 18), "cells.ctl": _at(141, 40, 27, 43),
    "sub_levels.label": _at(40, 96, 50, 18), "sub_levels.ctl": _at(48, 114, 34, 15),
    "level_step.label": _at(100, 96, 50, 18), "level_step.ctl": _at(108, 114, 34, 15),
}
# END overrides

# Panel glyphs (ideas/ui_design_concepts.md "Panel visuals"): one under each dial
patcher["glyph_strips"] = [
    {"y": 83.0, "glyphs": [("sub_rule", "two_blocks", 20.5), ("speed", "speed_arrow", 80.5), ("cells", "cell_count", 140.5)]},
]

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "cols": 3,
    "rows": [["sub_rule", "speed", "cells"], ["sub_levels", "level_step"]],
}
