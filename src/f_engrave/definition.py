# f_engrave patcher definition: area-defined engraving (aligned phasor kernels), revision 2
# Input to build/build_patcher.py
# Spec, plan, tasks: .specify/f_engrave/   Mirror: tests/modules/engrave/engrave_mirror.py   Created: 2026-12-07
#
# CHAIN:  pre_h -> pre_v -> mask_h -> mask_v -> field -> align -> hold -> phase -> draw
#   pre    blurred luminance, 640 x 360 (cuts the tone levels; also the tone)
#   mask   the eight level masks (two textures), blurred, 320 x 180 (their gradient bends the lines around an area)
#   field  line axis and level per texel, 640 x 360
#   align  (primary) a FIXED 320 x 180 float32 state texture, one texel per line kernel; one sweep per frame,
#          fed back through hold.
#   phase  render size: sums the 3 x 3 kernels around each pixel (split from draw for the statement budget)
#   draw   render size: dots, dashes, lines, cross set, outline -> print and ink mask
#
# Inlet 0 is the picture. Unconnected, the output is black.
# Inlet 1 is an optional vecfield that steers the lines; unconnected, it does nothing (src_vec gate).
# BYPASS: param, on draw only: the picture passes through; the chain keeps running underneath.
#
# Panel (ideas/ui_design_concepts.md, "Panel visuals", 2026-12-16): the five controls Matt rides are dials with a
# glyph below (Pitch, Length, Angle, Order, Lattice); the rest are a glyph above a number box. The glyphs are
# f_dial_glyphs.js strips, one per row: they read the controls by scripting name and drag them.


def _p(name, label, lo, hi, default, targets, hint, numbox=True):
    d = {"name": name, "type": "float", "min": lo, "max": hi, "default": default, "label": label,
         "pix_target": targets, "hint": hint}
    if numbox:
        d["widget"] = "numbox"
    return d


def _stage(node, n_inlets, size, n_outlets=1, primary=False):
    return {"id": node, "name": "#0_engrave_" + node, "gen": "codebox_%s.gen" % node, "n_inlets": n_inlets,
            "n_outlets": n_outlets, "pix_attrs": "@adapt 0 @dim %d %d @type float32" % size, "primary": primary}


# Panel layout. Row 0 is the dials; the other rows are groups of number boxes, each with a caption. The builder's
# grid follows list order (5 columns), so the list is sorted by ROWS; overrides then place every row by hand.
ROWS = [
    ("LINE",       ["pitch", "stroke_len", "line_angle", "order", "lattice"]),
    ("AREAS",      ["areas", "soften", "angle_spread", "bend", "outline"]),
    ("INK",        ["marks", "swell", "hairline", "spacing", "cross_hatch"]),
    ("TONE RANGE", ["tone_lo", "tone_hi", "tone_falloff", "field_amt", "drift"]),
]
_ORDER = [n for _, names in ROWS for n in names]

# control -> (glyph in f_dial_glyphs.js, the dial range it is drawn over)
GLYPHS = {
    "pitch": ("line_pitch", 0.006, 0.05), "stroke_len": ("dash_length", 0.0, 3.0),
    "line_angle": ("hatch_angle", -180.0, 180.0), "order": ("agreement", 0.0, 1.0),
    "lattice": ("lines_to_dots", 0.0, 1.0),
    "areas": ("steps", 2.0, 8.0), "soften": ("soft_edge", 0.002, 0.03), "angle_spread": ("spread", 0.0, 1.0),
    "bend": ("bend", 0.0, 2.0), "outline": ("outline", 0.0, 1.0),
    "marks": ("mark_mix", 0.0, 1.0), "swell": ("swell", 0.5, 3.0), "hairline": ("thickness", 0.0, 0.3),
    "spacing": ("spacing_follow", 0.0, 1.0), "cross_hatch": ("cross", 0.0, 1.0),
    "tone_lo": ("range_lo", 0.0, 1.0), "tone_hi": ("range_hi", 0.0, 1.0), "tone_falloff": ("soft_range", 0.0, 1.0),
    "field_amt": ("push_arrows", 0.0, 1.0), "drift": ("shift", 0.0, 1.0),
}


def _grouped(params):
    ui = {p["name"]: p for p in params if p["name"] in _ORDER}
    assert sorted(ui) == sorted(_ORDER), "ROWS must name every panel param exactly once"
    return [ui[n] for n in _ORDER] + [p for p in params if p["name"] not in ui]


_PANEL_W, _PANEL_H = 190, 289
_CAPTION_H = 11
_CAPTION_COLOR = [0.55, 0.55, 0.55, 1.0]
_ROW_CAPTION_Y = [21.0, 110.0, 169.0, 228.0]
_ROW_LABEL_Y = [34.0, 121.0, 180.0, 239.0]
_ROW_CTL_Y = [52.0, 150.0, 209.0, 268.0]          # row 0 is dials, the others number boxes
_ROW_GLYPH_Y = [95.0, 137.0, 196.0, 255.0]        # below the dials, above the number boxes


def _layout_overrides():
    ov = {}
    for r, (_, names) in enumerate(ROWS):
        for c, n in enumerate(names):
            x = 4.0 + c * 37.0
            ov[n + ".label"] = {"presentation_rect": [x - 11.5, _ROW_LABEL_Y[r], 50.0, 18.0]}
            ov[n + ".ctl"] = {"presentation_rect": [x, _ROW_CTL_Y[r]] + ([27.0, 43.0] if r == 0 else [34.0, 15.0])}
    return ov


def _caption(i, text, x, y, w):
    return {"box": {"id": "obj-cap-%d" % i, "maxclass": "comment", "numinlets": 1, "numoutlets": 0,
                    "fontname": "Ableton Sans Light", "fontsize": 8.5, "text": text, "textcolor": _CAPTION_COLOR,
                    "patching_rect": [20.0 + i * 70.0, 700.0, w, 14.0], "presentation": 1,
                    "presentation_rect": [x, y, w, float(_CAPTION_H + 2)], "varname": "cap_%d" % i}}


def _glyph_boxes():
    """One strip per row, clear of the controls: the glyphs are drag handles, so a strip over a control would take its clicks."""
    boxes = []
    for r, (_, names) in enumerate(ROWS):
        args = []
        for c, n in enumerate(names):
            x = 4.0 + c * 37.0 + (-0.5 if r == 0 else 3.0)     # centered under a 27 px dial / over a 34 px box
            glyph, lo, hi = GLYPHS[n]
            args += [n, glyph, lo, hi, x, 0.0]
        boxes.append({"box": {"id": "obj-glyphs-%d" % r, "maxclass": "jsui", "filename": "f_dial_glyphs.js",
                              "jsarguments": args, "numinlets": 1, "numoutlets": 0, "border": 0,
                              "varname": "glyphs_%d" % r, "patching_rect": [400.0, 700.0 + r * 20.0, float(_PANEL_W), 12.0],
                              "presentation": 1, "presentation_rect": [0.0, _ROW_GLYPH_Y[r], float(_PANEL_W), 12.0]}})
    return boxes


_CAPTIONS = [_caption(0, "LINE", 4.0, _ROW_CAPTION_Y[0], 60.0),
             _caption(1, "AREAS", 4.0, _ROW_CAPTION_Y[1], 60.0),
             _caption(2, "INK", 4.0, _ROW_CAPTION_Y[2], 60.0),
             _caption(3, "TONE RANGE", 4.0, _ROW_CAPTION_Y[3], 80.0),
             _caption(4, "FLOW", 115.0, _ROW_CAPTION_Y[3], 60.0)]


patcher = {
    "name":        "f_engrave",
    "prefix":      "engrave",
    "object_name": "#0_engrave_pix",
    "title":       "Engrave",
    "archetype":   "processor",
    "inlet_comment": "picture / control",
    "bypass_mode": "param",
    "bypass_target": "draw",

    "render_dim": {
        "width_param":  "width",
        "height_param": "height",
        "param_stages": ["pre_h", "mask_h", "field", "align", "phase", "draw"],
        "size_stages":  ["phase", "draw"],
    },

    "presentation_width":  _PANEL_W,
    "presentation_height": _PANEL_H,

    "pix_chain": [
        _stage("pre_h", 1, (640, 360)),
        _stage("pre_v", 1, (640, 360)),
        _stage("mask_h", 1, (320, 180), n_outlets=2),
        _stage("mask_v", 2, (320, 180), n_outlets=2),
        _stage("field", 4, (640, 360)),
        _stage("align", 2, (320, 180), primary=True),
        _stage("hold", 1, (320, 180)),
        _stage("phase", 3, (256, 256)),
        _stage("draw", 4, (256, 256), n_outlets=4),
    ],

    "pix_wires": [
        ["pre_h",  0, "pre_v",  0],
        ["pre_v",  0, "mask_h", 0],
        ["pre_v",  0, "field",  2],
        ["pre_v",  0, "phase",  2],
        ["pre_v",  0, "draw",   2],
        ["mask_h", 0, "mask_v", 0],
        ["mask_h", 1, "mask_v", 1],
        ["mask_v", 1, "field",  1],
        ["mask_v", 0, "field",  0],
        ["field",  0, "align",  0],
        ["field",  0, "phase",  1],
        ["field",  0, "draw",   1],
        ["align",  0, "hold",   0],
        ["hold",   0, "align",  1],   # previous state (feedback)
        ["hold",   0, "phase",  0],
        ["phase",  0, "draw",   0],
    ],

    "inlet_fanout": {"texture": [["pre_h", 0], ["draw", 3]], "state": ["draw"], "state_param": "src_picture"},

    "mod_inlets": [
        {"type": "vec", "label": "vecfield: lines run along it", "vs_instate": True, "state_param": "src_vec",
         "fanout": [["field", 3]], "state_nodes": ["field"]},
    ],

    "outlets": [
        {"comment": "print", "color": [0.55, 0.55, 0.55, 1.0],
         "hint": "Dark ink on warm paper. float32, 0 to 1."},
        {"comment": "ink mask", "color": [0.55, 0.55, 0.55, 1.0],
         "hint": "The ink alone: 1 where there is ink. For coloring or compositing the engraving yourself."},
        {"comment": "across", "color": [0.55, 0.55, 0.55, 1.0],
         "hint": "Position across the lines as a sawtooth, 0 to 1 per line, 0.5 on a line's center. Periodic, so it is not a continuous coordinate."},
        {"comment": "along", "color": [0.55, 0.55, 0.55, 1.0],
         "hint": "Position along the lines as a sawtooth, 0 to 1 per mark period. Periodic."},
    ],
    "outlet_source": {0: ["draw", 0], 1: ["draw", 1], 2: ["draw", 2], 3: ["draw", 3]},

    "params": _grouped([
        _p("pitch", "Pitch", 0.006, 0.05, 0.0095, ["align", "phase", "draw"],
           "Line spacing in frame heights. The lines take a few seconds to settle after a change.", numbox=False),
        _p("stroke_len", "Length", 0.0, 3.0, 1.0, ["align", "phase", "draw"],
           "Length of all marks: 0 = short flicks, 1 = medium, 3 = long, unbroken lines.",
           numbox=False),
        _p("line_angle", "Angle", -180.0, 180.0, 0.0, ["field"],
           "Turns the line directions of all areas, in degrees.", numbox=False),
        _p("angle_spread", "Spread", 0.0, 1.0, 1.0, ["field"],
           "How different the areas' line directions are. 1 = each area its own direction, 0 = every area the same (then turned by Angle)."),
        _p("marks", "Marks", 0.0, 1.0, 1.0, ["draw"],
           "Mix of marks by tone: dots in the lights, dashes in the middle, lines in the darks. 0 = one kind."),
        _p("areas", "Areas", 2.0, 8.0, 4.0, ["mask_h", "field", "phase", "draw"],
           "Number of tone levels the picture is cut into (2 to 8). Each has its own line direction."),
        _p("soften", "Soften", 0.002, 0.03, 0.005, ["pre_h", "pre_v"],
           "Blur before the areas are cut, in frame heights. Higher = larger, simpler areas."),
        _p("spacing", "Spacing", 0.0, 1.0, 1.0, ["field"],
           "Line spacing follows tone: tighter in the darks, wider in the lights. 0 = even spacing."),
        _p("bend", "Bend", 0.0, 2.0, 0.8, ["field"],
           "How much the lines bend to follow the shape of their area."),
        _p("field_amt", "Field", 0.0, 1.0, 1.0, ["field"],
           "How strongly the vecfield on inlet 1 steers the lines. No effect when nothing is connected."),
        _p("order", "Order", 0.0, 1.0, 1.0, ["align"],
           "How strongly neighboring lines agree. 1 = clean stripes, lower = broken, grainy strokes, 0 = Gabor-style noise that still follows the areas.", numbox=False),
        _p("drift", "Drift", 0.0, 1.0, 0.0, ["draw"],
           "Slides the lines across by this many line spacings, wrapping at 1. Drive it with a ramp to make the lines flow."),
        _p("outline", "Outline", 0.0, 1.0, 0.9, ["draw"],
           "Thin line around each area. 0 removes it."),
        _p("swell", "Swell", 0.5, 3.0, 1.6, ["draw"],
           "How line width grows with darkness. Higher = thinner until the deep darks."),
        _p("hairline", "Hairline", 0.0, 0.3, 0.08, ["draw"],
           "Thinnest line width, as a fraction of the pitch."),
        _p("tone_lo", "Tone Lo", 0.0, 1.0, 0.0, ["draw"],
           "Lowest tone drawn, as in f_tone_curve's breakpoints (swapped handles are sorted). Stack modules with different ranges so each tone band has its own look."),
        _p("tone_hi", "Tone Hi", 0.0, 1.0, 1.0, ["draw"],
           "Highest tone drawn. 0 to 1 draws everything."),
        _p("tone_falloff", "Falloff", 0.0, 1.0, 0.0, ["draw"],
           "Softness of the range's edges, as Edge Falloff in f_tone_curve. 0 = a hard step."),
        _p("lattice", "Lattice", 0.0, 1.0, 0.0, ["align", "phase", "draw"],
           "Lines to dots: 0 = lines, 1 = a dot lattice that follows the areas and the vecfield, dot size from tone. Lattice defects appear where a field has a singularity.", numbox=False),
        _p("cross_hatch", "Cross", 0.0, 1.0, 1.0, ["draw"],
           "Second set of lines across the darkest tones."),
        {"name": "src_picture", "type": "internal"},
        {"name": "src_vec", "type": "internal"},
        {"name": "width", "type": "internal"},
        {"name": "height", "type": "internal"},
        {"name": "bypass", "type": "bypass"},
    ]),
    "raw_boxes": _CAPTIONS + _glyph_boxes(),
    "overrides": _layout_overrides(),
}
