# f_mobius patcher definition
# Input to tools/build_patcher.py
# Last updated: 2026-12-27

from pathlib import Path

CODEBOX = (Path(__file__).parent / "codebox_mobius.gen").read_text()

patcher = {
    "name":        "f_mobius",
    "prefix":      "mob",
    "object_name": "#0_mob_pix",
    "title":       "Möbius",
    "archetype":   "processor",
    "pix_type":    "char",
    "route_bypass": True,   # the oldest modules route a `bypass 0/1` message to the toggle

    "presentation_width":  185,
    "presentation_height": 103,

    "params": [
        {"name": "cx",     "type": "float", "min": 0.0, "max": 1.0,  "default": 0.5, "label": "Cx",     "hint": "Center of the transform, left to right"},
        {"name": "cy",     "type": "float", "min": 0.0, "max": 1.0,  "default": 0.5, "label": "Cy",     "hint": "Center of the transform, along y"},
        {"name": "rotate", "type": "float", "min": 0.0, "max": 1.0,  "default": 0.0, "label": "Rot",    "hint": "Rotation about the center; 0 to 1 is a full turn"},
        {"name": "zoom",   "type": "float", "min": 0.0, "max": 1.0,  "default": 0.5, "label": "Zoom",  "hint": "Scale about the center; 0.5 is unchanged"},
        {"name": "invert", "type": "float", "min": 0.0, "max": 1.0,  "default": 0.0, "label": "Inv",    "hint": "Circle inversion about the center: 0 is off, 1 is fully inverted. The range is 0-1 under Möbius; Joukowski goes to 10 and overshoots above 1"},
        {"name": "inv_path", "type": "text_button", "options": ["Möbius", "Joukowski"], "default": 0, "label": "Path",
         "hint": "How Inv gets from 0 to 1. Möbius: a Möbius transform all the way, circles stay circles. Joukowski: a straight blend of the two ends; circles become ellipses and the picture folds over itself"},
        {"name": "bypass", "type": "bypass"},
    ],

    "outlets": [{"comment": "texture"}],

    "codebox": CODEBOX,
}

# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    "bypass_jsui": {"presentation_rect": [167.0, 5.0, 18.0, 12.0]},
    "cx.ctl": {"presentation_rect": [8.0, 36.0, 27.0, 43.0]},
    "cx.label": {"presentation_rect": [12.0, 21.0, 35.0, 18.0], "textjustification": None},
    "cy.ctl": {"presentation_rect": [43.0, 36.0, 27.0, 43.0]},
    "cy.label": {"presentation_rect": [47.0, 21.0, 35.0, 18.0], "textjustification": None},
    "invert.ctl": {"presentation_rect": [148.0, 36.0, 27.0, 43.0]},
    "invert.label": {"presentation_rect": [150.0, 21.0, 35.0, 18.0], "textjustification": None},
    "inv_path.ctl": {"presentation_rect": [96.0, 3.0, 66.0, 17.0]},
    "rotate.ctl": {"presentation_rect": [78.0, 36.0, 27.0, 43.0]},
    "rotate.label": {"presentation_rect": [79.0, 21.0, 35.0, 18.0], "textjustification": None},
    "title": {"presentation_rect": [10.5, 5.0, 82.5, 21.0]},
    "zoom.ctl": {"presentation_rect": [113.0, 36.0, 27.0, 43.0]},
    "zoom.label": {"presentation_rect": [111.0, 21.0, 35.0, 18.0], "textjustification": None},
}
# END overrides

# Panel glyphs (2026-12-16, ideas/ui_design_concepts.md "Panel visuals"): below each dial, above each number box.
patcher["glyph_strips"] = [
    {"y": 79.0, "glyphs": [("cx", "pos_x", 7.5), ("cy", "pos_y", 42.5), ("invert", "inversion", 147.5)]},
]

# Inv's range follows Path (Matt, 2026-12-27): 0-1 under Möbius, 0-10 under Joukowski. The dial is bang-ed after
# the range change so the pix gets the value the new range leaves it.
def _widget(name):
    names = [q["name"] for q in patcher["params"] if q["type"] not in ("bypass", "internal")]
    return "obj-%d" % (20 + 3 * names.index(name))


def _range_msg(i, upper, y):
    return {"box": {"id": "obj-rng-%d" % i, "maxclass": "message", "text": "_parameter_range 0. %d., bang" % upper,
                    "numinlets": 2, "numoutlets": 1, "outlettype": [""], "patching_rect": [700.0, y, 200.0, 22.0]}}


patcher["raw_boxes"] = [
    {"box": {"id": "obj-rng-sel", "maxclass": "newobj", "text": "sel 0 1", "numinlets": 1, "numoutlets": 3,
             "outlettype": ["bang", "bang", ""], "patching_rect": [700.0, 40.0, 50.0, 22.0]}},
    _range_msg(0, 1, 70.0),
    _range_msg(1, 10, 100.0),
]
patcher["raw_lines"] = [
    {"patchline": {"source": [_widget("inv_path"), 0], "destination": ["obj-rng-sel", 0]}},
    {"patchline": {"source": ["obj-rng-sel", 0], "destination": ["obj-rng-0", 0]}},
    {"patchline": {"source": ["obj-rng-sel", 1], "destination": ["obj-rng-1", 0]}},
    {"patchline": {"source": ["obj-rng-0", 0], "destination": [_widget("invert"), 0]}},
    {"patchline": {"source": ["obj-rng-1", 0], "destination": [_widget("invert"), 0]}},
]

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "menus": ["inv_path"],
    "rows": [["cx", "cy", "rotate", "zoom", "invert"]],
    "glyphs": {"rotate": "hatch_angle", "zoom": "two_sizes"},
}
