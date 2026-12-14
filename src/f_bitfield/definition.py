"""
f_bitfield -- definition.py   (spec, plan, tasks: .specify/f_bitfield/)

A generator that draws small integer formulas, one value per cell, low 8 bits kept, after the idea of
bytebeat (Ville-Matias Heikkila, "viznut", and others). The formulas here are our own or plain
operators (spec D1): XOR, AND, OR, blocks, two counters, base digits.

One outlet. Archetype `dual` (vs_inState on the inlet, `r draw` renders every frame; the texture is
not read yet), size from Vsynth (`render_dim`, `@adapt 0`). Bypass is `bypass_gate`: black.

Clock (D3, per second): Vsynth's [vs_newTime], wired as in f_wavetable, runs at speed / 1048576
cycles per second; its 0..1 phase times 1048576 is the whole step count `time_step`.

Formula menu: choosing an entry loads that formula's starting `num_a` and `bit_mask` and renames the
`num_a` label. `num_a` keeps one dial range for every formula (the codebox clamps it), so a preset
recall cannot be clipped by a range that has not switched yet.

Sources: ideas/bytebeat_video.md. Bytebeat: Kasser Synths' article
https://kassersynths.com/bytebeat-one-line-music-history-psg-fm/ (read through a summary; took the
idea). Threshold: Wikipedia "Munching square" and MathWorld "Munching Squares" (took the idea).
Modulus: maxwelldemon.com and hackaday.com on modular arithmetic patterns (search summaries; took the
idea). No source's formula or code is used.
"""
from pathlib import Path

_HERE = Path(__file__).parent

patcher = {
    "name":        "f_bitfield",
    "prefix":      "bitfield",
    "object_name": "#0_bitfield_pix",
    "title":       "Bitfield",
    "archetype":   "dual",

    "pix_attrs":   "@adapt 0 @dim 256 256 @type char",
    "render_dim": {
        "width_param":  "width",
        "height_param": "height",
        "param_stages": ["primary"],
        "size_stages":  ["primary"],
    },
    "bypass_mode": "param",

    "presentation_width":  190,
    "presentation_height": 150,

    "params": [
        {"name": "formula_sel", "type": "menu", "route_name": "formula",
         "options": ["XOR", "AND", "OR", "Blocks", "Two counters", "Base digits"], "default": 0, "label": "Formula",
         "hint": "What each cell computes. Choosing one loads its starting numbers"},
        {"name": "num_a", "type": "float", "route_name": "num", "min": 0, "max": 32, "default": 0, "label": "Shift",
         "hint": "XOR, AND, OR: shift of y. Blocks: block size 2^n. Two counters: period difference. Base digits: the base"},
        {"name": "cells", "type": "float", "min": 1, "max": 512, "default": 256, "label": "Cells",
         "hint": "Square cells across the width"},
        {"name": "speed", "type": "float", "min": 0, "max": 600, "default": 60, "label": "Speed", "pix_wire": False,
         "hint": "Time steps per second. 0 holds the picture"},
        {"name": "bit_mask", "type": "int", "route_name": "mask", "min": 0, "max": 255, "default": 255, "label": "Mask",
         "hint": "Which of the 8 bits are kept"},
        {"name": "mod_n", "type": "int", "route_name": "modulus", "min": 0, "max": 256, "default": 0, "label": "Mod",
         "hint": "Wrap the result at this number. 0 is off"},
        {"name": "thresh_at", "type": "int", "route_name": "threshold", "min": 0, "max": 255, "default": 0, "label": "Thresh",
         "hint": "Light below this value, dark above. 0 is off"},
        {"name": "bit_show", "type": "int", "route_name": "bit", "min": 0, "max": 8, "default": 0, "label": "Bit",
         "hint": "Show one bit, 1 (finest) to 8. Wins over Thresh. 0 is off"},
        {"name": "color_on", "type": "header_toggle", "route_name": "color", "min": 0.0, "max": 1.0, "default": 0.0,
         "label": "Color", "hint": "The same value three times, a third of its range apart"},
        {"name": "bypass", "type": "bypass"},

        {"name": "time_step",   "type": "internal"},
        {"name": "src_mode",    "type": "internal"},
        {"name": "bypass_gate", "type": "internal"},
        {"name": "width",       "type": "internal"},
        {"name": "height",      "type": "internal"},
    ],

    "outlets": [{"comment": "pattern"}],

    "codebox": (_HERE / "codebox_bitfield.gen").open(newline="").read(),
}


# ---- raw boxes: the clock and the formula menu's starting numbers ------------------------------------
# Ids follow the builder: widget obj-(20 + 3n), its label obj-(22 + 3n), n = place among the panel params.
_UI = [p["name"] for p in patcher["params"] if p["type"] in ("float", "int", "menu")]
_PIX = "obj-5"


def _ctl(name):
    return f"obj-{20 + 3 * _UI.index(name)}"


def _lbl(name):
    return f"obj-{22 + 3 * _UI.index(name)}"


def _box(i, cls, rect, **kw):
    b = {"id": f"obj-raw-{i}", "maxclass": cls, "patching_rect": rect}
    b.update(kw)
    return {"box": b}


def _obj(i, text, nin, nout, rect, otypes=None):
    return _box(i, "newobj", rect, text=text, numinlets=nin, numoutlets=nout, outlettype=otypes or [""] * nout)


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
    _obj(9, "sel 0 1 2 3 4 5", 7, 7, [700.0, 320.0, 110.0, 22.0], ["bang"] * 6 + [""]),
    _obj(10, "unpack s i i", 1, 3, [700.0, 500.0, 90.0, 22.0], ["", "int", "int"]),
    _obj(11, "prepend set", 1, 1, [700.0, 540.0, 80.0, 22.0]),
]
# label, num_a, mask for each menu entry
_STARTS = ["Shift 0 255", "Shift 0 255", "Shift 0 255", "Block 5 7", "Diff 1 255", "Base 3 255"]
patcher["raw_boxes"] += [
    _box(12 + k, "message", [700.0 + 85.0 * (k % 3), 360.0 + 30.0 * (k // 3), 80.0, 22.0],
         text=text, numinlets=2, numoutlets=1, outlettype=[""])
    for k, text in enumerate(_STARTS)
]
patcher["raw_lines"] = [
    _line(1, 0, _PIX, 0),                  # r draw -> the pix (render trigger)
    _line(2, 0, 3, 0),
    _line(3, 0, 5, 0),                     # shape
    _line(3, 0, 5, 1),                     # freq
    _line(_ctl("speed"), 0, 4, 0),
    _line(4, 0, 5, 2),
    _line(5, 0, 6, 0),
    _line(6, 1, 7, 0),                     # the list after the word `time`
    _line(7, 0, 8, 0),
    _line(8, 0, _PIX, 0),
    _line(_ctl("formula_sel"), 0, 9, 0),
    _line(10, 2, _ctl("bit_mask"), 0),
    _line(10, 1, _ctl("num_a"), 0),
    _line(10, 0, 11, 0),
    _line(11, 0, _lbl("num_a"), 0),
]
for _k in range(6):
    patcher["raw_lines"] += [_line(9, _k, 12 + _k, 0), _line(12 + _k, 0, 10, 0)]


def _at(x, y, w, h):
    return {"presentation_rect": [float(x), float(y), float(w), float(h)]}


# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    "formula_sel.ctl": _at(8, 22, 174, 15),
    "formula_sel.label": {"presentation": 0},
    "num_a.label": _at(10, 42, 50, 18), "num_a.ctl": _at(21, 60, 27, 43),
    "cells.label": _at(70, 42, 50, 18), "cells.ctl": _at(81, 60, 27, 43),
    "speed.label": _at(130, 42, 50, 18), "speed.ctl": _at(141, 60, 27, 43),
    "bit_mask.label": _at(1, 108, 50, 18), "bit_mask.ctl": _at(9, 126, 34, 15),
    "mod_n.label": _at(47, 108, 50, 18), "mod_n.ctl": _at(55, 126, 34, 15),
    "thresh_at.label": _at(93, 108, 50, 18), "thresh_at.ctl": _at(101, 126, 34, 15),
    "bit_show.label": _at(139, 108, 50, 18), "bit_show.ctl": _at(147, 126, 34, 15),
}
# END overrides
