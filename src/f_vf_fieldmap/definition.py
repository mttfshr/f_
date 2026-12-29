patcher = {
    "name":               "f_vf_fieldmap",
    "prefix":             "fieldmap",
    "object_name":        "#0_fieldmap_pix",
    "title":              "Fieldmap",
    "archetype":          "processor",
    "pix_type":           "float32",

    # Bypass drives the codebox Param `bypass_gate`, not the native @bypass, which skips the shader
    # and would send the raw input texture downstream as a vecfield (G-bypass-native, Matt 2026-11-06).
    "bypass_mode":        "param",

    # 2026-12-22: `scale` is a fraction of the frame height on both axes, so the step is the same number of pixels each way
    # (it was a fraction of each axis, which made the sideways part 16/9 too strong on a wide frame). The size comes from
    # `r dim` because `dim` reads 1 in a live pix. The output still follows the input texture: no size_stages.
    "render_dim": {
        "width_param":  "width",
        "height_param": "height",
        "param_stages": ["primary"],
    },

    "presentation_width":  100,
    "presentation_height": 93,

    "outlets": [
        {"type": "vec", "comment": "vecfield: the gradient of the picture's brightness"},
    ],

    "params": [
        {"name": "gain",     "type": "float", "widget": "numbox", "min": -10.0, "max": 10.0, "default": 4.0,  "label": "Gain",   "hint": "Gradient magnitude scale. Calibrate to input contrast."},
        {"name": "scale",    "type": "float", "min": -0.05, "max": 0.05,  "default": 0.004, "label": "Scale",  "hint": "Central difference step size, as a fraction of the frame height. Low=fine, High=coarse."},
        {"name": "rotate",   "type": "float", "min": -180.0, "max": 180.0, "default": 0.0, "label": "Rotate", "hint": "Rotate gradient vector in degrees."},
        {"name": "thresh",   "type": "float", "min": -2.0,  "max": 2.0,   "default": 0.0,  "label": "Thresh", "hint": "Suppress field below source luma threshold."},
        {"name": "width",    "type": "internal"},
        {"name": "height",   "type": "internal"},
        {"name": "bypass",   "type": "bypass"},
    ],

    "codebox": """\
Param gain(4.0);
Param scale(0.004);
Param rotate(0.0);
Param thresh(0.0);
Param bypass_gate(0.0);
Param width(640);
Param height(640);

// the step across, in the same pixels as the step down
sx = scale * height / max(width, 1.0);

// inset UV by the step to keep neighbor samples within bounds
suv_x = norm.x * (1.0 - 2.0 * sx) + sx;
suv_y = norm.y * (1.0 - 2.0 * scale) + scale;

L_center = sample(in1, vec(suv_x, suv_y)).x * 0.299 + sample(in1, vec(suv_x, suv_y)).y * 0.587 + sample(in1, vec(suv_x, suv_y)).z * 0.114;
L_right  = sample(in1, vec(suv_x + sx, suv_y)).x * 0.299 + sample(in1, vec(suv_x + sx, suv_y)).y * 0.587 + sample(in1, vec(suv_x + sx, suv_y)).z * 0.114;
L_left   = sample(in1, vec(suv_x - sx, suv_y)).x * 0.299 + sample(in1, vec(suv_x - sx, suv_y)).y * 0.587 + sample(in1, vec(suv_x - sx, suv_y)).z * 0.114;
L_down   = sample(in1, vec(suv_x, suv_y + scale)).x * 0.299 + sample(in1, vec(suv_x, suv_y + scale)).y * 0.587 + sample(in1, vec(suv_x, suv_y + scale)).z * 0.114;
L_up     = sample(in1, vec(suv_x, suv_y - scale)).x * 0.299 + sample(in1, vec(suv_x, suv_y - scale)).y * 0.587 + sample(in1, vec(suv_x, suv_y - scale)).z * 0.114;

gx = (L_right - L_left) * gain;
gy = (L_down  - L_up)   * gain;

angle = rotate * pi / 180.0;
cos_r = cos(angle);
sin_r = sin(angle);
gx2 = gx * cos_r - gy * sin_r;
gy2 = gx * sin_r + gy * cos_r;

// the outlet's x is a fraction of the frame width, so a slope of one length on screen is a smaller x on a wide frame
gx2 = gx2 / (width / max(height, 1.0));

// Direction-preserving limit: when the larger component exceeds 1 the vector is scaled so it is exactly 1; a
// per-channel clamp collapsed every direction to one of four diagonals at high gain. Output within +-1 is unchanged.
kk = 1.0 / max(max(abs(gx2), abs(gy2)), 1.0);
field   = vec(gx2 * kk * 0.5 + 0.5, gy2 * kk * 0.5 + 0.5, 0.5, 1.0);
neutral = vec(0.5, 0.5, 0.5, 1.0);

threshed = mix(field, neutral, step(L_center, thresh));

out1 = mix(threshed, neutral, bypass_gate);""",
}

# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    "bypass_jsui": {"presentation_rect": [129.0, 5.0, 18.0, 12.0]},
    "panel": {"presentation_rect": [0.0, 0.0, 150.0, 101.0]},
}
# END overrides

# Panel glyphs (2026-12-16, ideas/ui_design_concepts.md "Panel visuals"): below each dial, above each number box.
patcher["glyph_strips"] = [
    {"y": 81.0, "glyphs": [("gain", "push_sign", 3.5), ("scale", "window", 40.5), ("rotate", "hatch_angle", 77.5), ("thresh", "threshold", 114.5)]},
]

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "cols": 3,
    "rows": [["scale", "rotate", "thresh"]],
}
