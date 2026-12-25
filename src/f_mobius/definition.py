# f_mobius patcher definition
# Input to tools/build_patcher.py
# Last updated: 2026-06-15

CODEBOX = """\
Param cx(0.5);
Param cy(0.5);
Param rotate(0.0);
Param zoom(0.5);
Param invert(0.0);
Param bypass(0.0);

TWO_PI = 6.28318530717959;

// offset to transformation center
zx = norm.x - cx;
zy = norm.y - cy;

// identity path: rotate + zoom
angle = rotate * TWO_PI;
scale = pow(10.0, (zoom - 0.5) * 5.0);
cos_a = cos(angle);
sin_a = sin(angle);
rot_x = (cos_a * zx - sin_a * zy) * scale;
rot_y = (sin_a * zx + cos_a * zy) * scale;

// inversion path: 1/z = conjugate(z) / |z|^2, singularity guarded
mag_sq = max(zx*zx + zy*zy, 0.0001);
inv_x = zx / mag_sq;
inv_y = -zy / mag_sq;

// blend
out_x = mix(rot_x, inv_x, invert);
out_y = mix(rot_y, inv_y, invert);

// offset back + repeat wrap
uv_x = fract(out_x + cx);
uv_y = fract(out_y + cy);

// sample + bypass
effect_out = sample(in1, vec(uv_x, uv_y, 0));
out1 = mix(effect_out, sample(in1, norm), bypass);"""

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
        {"name": "cx",     "type": "float", "min": 0.0, "max": 1.0,  "default": 0.5, "label": "cx",     "hint": "Center of the transform, left to right"},
        {"name": "cy",     "type": "float", "min": 0.0, "max": 1.0,  "default": 0.5, "label": "cy",     "hint": "Center of the transform, along y"},
        {"name": "rotate", "type": "float", "min": 0.0, "max": 1.0,  "default": 0.0, "label": "rot",    "hint": "Rotation about the center; 0 to 1 is a full turn"},
        {"name": "zoom",   "type": "float", "min": 0.0, "max": 1.0,  "default": 0.5, "label": "zoom",  "hint": "Scale about the center; 0.5 is unchanged"},
        {"name": "invert", "type": "float", "min": 0.0, "max": 10.0, "default": 0.0, "label": "inv",    "hint": "Circle inversion about the center: 0 is off, 1 is fully inverted, above 1 overshoots"},
        {"name": "bypass", "type": "bypass"},
    ],

    "outlets": [{"comment": "texture"}],

    "codebox": CODEBOX,
}

# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    "bypass_jsui": {"presentation_rect": [167.0, 5.0, 18.0, 12.0]},
    "cx.ctl": {"presentation_rect": [8.0, 20.0, 27.0, 43.0]},
    "cx.label": {"presentation_rect": [8.0, 77.0, 36.0, 18.0], "textjustification": None},
    "cy.ctl": {"presentation_rect": [43.0, 20.0, 27.0, 43.0]},
    "cy.label": {"presentation_rect": [43.0, 77.0, 36.0, 18.0], "textjustification": None},
    "invert.ctl": {"presentation_rect": [148.0, 20.0, 27.0, 43.0]},
    "invert.label": {"presentation_rect": [148.0, 77.0, 36.0, 18.0], "textjustification": None},
    "rotate.ctl": {"presentation_rect": [78.0, 20.0, 27.0, 43.0]},
    "rotate.label": {"presentation_rect": [78.0, 77.0, 36.0, 18.0], "textjustification": None},
    "title": {"presentation_rect": [10.5, 5.0, 82.5, 21.0]},
    "zoom.ctl": {"presentation_rect": [113.0, 20.0, 27.0, 43.0]},
    "zoom.label": {"presentation_rect": [113.0, 77.0, 36.0, 18.0], "textjustification": None},
}
# END overrides

# Panel glyphs (2026-12-16, ideas/ui_design_concepts.md "Panel visuals"): below each dial, above each number box.
patcher["glyph_strips"] = [
    {"y": 63.0, "glyphs": [("cx", "pos_x", 7.5), ("cy", "pos_y", 42.5), ("invert", "inversion", 147.5)]},
]
