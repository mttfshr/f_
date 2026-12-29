# f_tf_author patcher definition
# Input to build/build_patcher.py.  Spec, plan, tasks: .specify/stable/f_tf_author/.  Created 2026-12-24.
#
# A tensor field set by hand: one angle plus up to four points that bend the lines.  One stage:
#   r draw -> author (in 1);  inlet 1, mask -> vs_inState -> author (in 2), its flag -> src_mask;  author -> the two outlets
# Inlet 0 takes messages only (inlet_fanout with no texture).  `dim` reads 1 in a live pix, so the size comes through render_dim.
#
# The eight positions are number boxes left off the panel; the pad (package/javascript/f_points_pad.js) reads and moves them by
# scripting name, so messages, presets and drags all meet in the same controls (plan ADR-6).

_KEYS = "abcd"
_TYPES = ["Off", "Loop", "Delta", "Whorl", "Cross"]
_START = {"a": (1, 0.5, 0.35), "b": (2, 0.5, 0.7), "c": (0, 0.25, 0.5), "d": (0, 0.75, 0.5)}


def _type(i, k):
    return {"name": f"type_{k}", "type": "menu", "options": _TYPES, "default": _START[k][0], "label": str(i + 1), "route_name": f"type{i + 1}",
            "hint": f"Point {i + 1}. Loop: lines bend around the end of a line. Delta: three sets of lines meet. "
                    "Whorl: a star, spiral or rings, depending on Angle. Cross: four sets of lines meet"}


def _position(i, k, axis):
    way, end = (("across", "left"), ("down", "top"))[axis]
    return {"name": f"{'xy'[axis]}_{k}", "type": "float", "widget": "numbox", "min": -0.5, "max": 1.5, "default": _START[k][1 + axis],
            "label": f"{'XY'[axis]}{i + 1}", "route_name": f"{'xy'[axis]}{i + 1}",
            "hint": f"How far {way} point {i + 1} is, 0 to 1 from the {end}. Drag it on the pad"}


patcher = {
    "name":        "f_tf_author",
    "prefix":      "author",
    "object_name": "#0_author_pix",
    "title":       "Author",
    "archetype":   "source",
    "bypass_mode": "param",

    "presentation_width":  133,
    "presentation_height": 212,

    "inlet_comment": "control",
    "inlet_fanout":  {"texture": []},
    "draw_triggers": ["author"],          # with inlet_fanout, a source's `r draw` is made but not wired
    "mod_inlets":    [{"label": "mask picture (optional): bright = full strength, black = none", "state_param": "src_mask"}],

    "render_dim": {
        "width_param":  "width",
        "height_param": "height",
        "param_stages": {"width": ["author"], "height": ["author"]},
        "size_stages":  ["author"],
    },

    "pix_chain": [{"id": "author", "name": "#0_author_pix", "gen": "codebox_author.gen", "n_inlets": 2, "n_outlets": 2,
                   "pix_attrs": "@adapt 0 @dim 256 256 @type float32", "primary": True}],
    "pix_wires": [],

    "outlets": [
        {"type": "tensor", "comment": "tensor (raw Jxx, Jxy, Jyy)", "color": [0.85, 0.55, 0.2, 1.0],
         "hint": "Raw tensor for Hatch, Glyph, Smooth, Sharpen and Aniso Blur. Strength is 1, times the mask. Neutral = (0, 0.5, 0, 1)."},
        {"type": "tensor", "comment": "tensor packed (cos2t, sin2t, strength, directionality)", "color": [0.85, 0.35, 0.55, 1.0],
         "hint": "For Axis Flow, or as mattes: B is strength, A is directionality. The angle is doubled, so R and G are not a vecfield. Neutral = (0.5, 0.5, 0, 0)."},
    ],

    "params": [
        *[_type(i, k) for i, k in enumerate(_KEYS)],
        {"name": "angle", "type": "float", "min": 0.0, "max": 180.0, "default": 0.0, "label": "Angle",
         "hint": "Turns every line, clockwise. With no points on, it is the angle the marks lie at. 180 is the same as 0"},
        {"name": "stretch", "type": "float", "min": 0.0, "max": 1.0, "default": 1.0, "label": "Stretch",
         "hint": "How one-directional the field is: 1 gives needles in Glyph, 0 gives circles and no direction"},
        {"name": "core", "type": "float", "min": 0.0, "max": 0.3, "default": 0.04, "exponent": 2.0, "label": "Core",
         "hint": "Size of the soft spot at each point, as a fraction of the frame height. Direction fades out there"},
        *[_position(i, k, axis) for i, k in enumerate(_KEYS) for axis in (0, 1)],
        {"name": "width", "type": "internal"},
        {"name": "height", "type": "internal"},
        {"name": "src_mask", "type": "internal"},
        {"name": "bypass", "type": "bypass"},
    ],

    "raw_boxes": [
        {"box": {"id": "obj-raw-pad", "maxclass": "jsui", "filename": "f_points_pad.js", "numinlets": 1, "numoutlets": 0,
                 "border": 0, "parameter_enable": 0, "patching_rect": [900.0, 400.0, 125.0, 75.0], "presentation": 1,
                 "presentation_rect": [4.0, 133.0, 125.0, 75.0], "varname": "points_pad",
                 "hint": "Drag a point to move it. Shift = fine. A point turned Off is hidden"}},
    ],
}

# The four Type menus on top, then the dials, then the pad (spec D5).
_COL = (4.0, 69.0)
patcher["overrides"] = {
    "bypass_jsui": {"presentation_rect": [109.0, 5.0, 18.0, 12.0]},
    **{f"type_{k}.label": {"presentation_rect": [_COL[i % 2] - 3.0, 22.0 + 18.0 * (i // 2), 16.0, 18.0]} for i, k in enumerate(_KEYS)},
    **{f"type_{k}.ctl": {"presentation_rect": [_COL[i % 2] + 11.0, 24.0 + 18.0 * (i // 2), 48.0, 15.0]} for i, k in enumerate(_KEYS)},
    "angle.label":   {"presentation_rect": [-3.5, 58.0, 50.0, 18.0]},
    "angle.ctl":     {"presentation_rect": [8.0, 74.0, 27.0, 43.0]},
    "stretch.label": {"presentation_rect": [41.5, 58.0, 50.0, 18.0]},
    "stretch.ctl":   {"presentation_rect": [53.0, 74.0, 27.0, 43.0]},
    "core.label":    {"presentation_rect": [90.0, 58.0, 43.0, 18.0]},
    "core.ctl":      {"presentation_rect": [98.0, 74.0, 27.0, 43.0]},
    **{f"{a}_{k}.{part}": {"presentation": 0} for a in "xy" for k in _KEYS for part in ("label", "ctl")},
}

patcher["glyph_strips"] = [
    {"y": 118.0, "glyphs": [("angle", "hatch_angle", 7.5), ("stretch", "stretched", 52.5), ("core", "soft_dot", 97.5)]},
]

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "cols": 5,
    "spread": True,
    "menus": ["type_a", "type_b", "type_c", "type_d"],
    "rows": [["angle", "stretch", "core"]],
    "below": ["points_pad"],
}
