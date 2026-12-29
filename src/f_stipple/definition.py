# f_stipple patcher definition
# Input to build/build_patcher.py
# 2026-12-24: tensor inlet (inlet 1) and Follow; the codebox moved to codebox_stipple.gen (.specify/stable/f_stipple/plan_tensor.md)
# Three outlets: composite, stipple mask, displaced source
# proc_mode header toggle removed — displacement is always available on out3

from pathlib import Path

_HERE = Path(__file__).parent

patcher = {
    # Identity
    "name":                "f_stipple",
    "prefix":              "stipple",
    "object_name":         "#0_stipple_pix",
    "title":               "Stipple",

    # Archetype: "source", "processor", or "dual"
    "archetype":           "dual",

    # Output follows the render size (2026-11-01, Matt: render_dim, size_stages only). Live (Matt, 2026-11-01),
    # unconnected source mode was a solid frame flipping white/black around threshold 0.2; INFERRED cause: the pix
    # adapted to vs_black, a 1x1 texture, so it drew one constant pixel (not probed). `@adapt 0` plus `r dim` -> the
    # pix sets the size in both modes. width / height (2026-12-24): the followed lines are drawn in pixels.
    # A connected texture is assumed render-sized (the 2026-10-30 convention).
    "pix_attrs":           "@adapt 0 @dim 256 256",
    "render_dim":          {"width_param": "width", "height_param": "height",
                            "param_stages": ["primary"], "size_stages": ["primary"]},

    # Empty is told by content in the codebox (plan_tensor.md ADR-6), so no state_param.
    "mod_inlets": [
        {"type": "tensor", "label": "tensor, raw (optional): the grain follows its lines"},
    ],

    # Bypass drives the codebox Param `bypass_gate` (jsui -> `prepend param bypass_gate` -> pix),
    # not the native @bypass, which skips the shader and flips secondary outlets.  Every outlet
    # mixes to its passthrough, so a bypassed module is a passthrough (Matt, 2026-10-05; plan.md item 10).
    "bypass_mode":        "param",

    # Presentation panel size
    "presentation_width":  191,
    "presentation_height": 160,

    "outlets": [
        {"comment": "composite"},
        {"comment": "stipple mask"},
        {"comment": "displaced"},
    ],

    # Params — ordered left to right in UI
    # bypass is always last and handled specially (jsui)
    # internal params generate no UI objects
    "params": [
        {"name": "freq",         "type": "float", "widget": "numbox", "min": 0.0,   "max": 20.0,  "default": 2.0,  "label": "Freq",     "hint": "Hash field spatial frequency"},
        {"name": "coarseness",   "type": "float", "min": 1.0,   "max": 100.0, "default": 20.0, "label": "Coarse.",  "hint": "Grain period scale — higher = chunkier grains"},
        {"name": "anisotropy",   "type": "float", "min": 0.0,   "max": 4.0,   "default": 0.5,  "label": "Aniso.",   "hint": "0=isotropic grain  1=parallel lines  >1=expressive aliasing"},
        {"name": "angle",        "type": "float", "min": -360.0,"max": 360.0, "default": 0.0,  "label": "Angle",    "hint": "Orientation of along/across coordinate frame"},
        {"name": "zoom",         "type": "float", "widget": "numbox", "min": 0.1,   "max": 4.0,   "default": 1.0,  "label": "Zoom",     "hint": "Scales viewport into hash field — same character, bigger or smaller"},
        {"name": "threshold",    "type": "float", "min": 0.0,   "max": 2.0,   "default": 0.5,  "label": "Thresh.",  "hint": "Dither bias / displacement amount"},
        {"name": "colorize",     "type": "float", "widget": "numbox", "min": 0.0,   "max": 1.0,   "default": 0.0,  "label": "Colorize", "hint": "0=monochrome dither output  1=inherit input color"},
        {"name": "along_phase",  "type": "float", "widget": "numbox", "min": -1.0,  "max": 1.0,   "default": 0.0,  "label": "Along",    "hint": "Hash field offset along angle axis; drive externally for drift"},
        {"name": "across_phase", "type": "float", "widget": "numbox", "min": -1.0,  "max": 1.0,   "default": 0.0,  "label": "Across",   "hint": "Hash field offset perpendicular to angle axis; drive externally for drift"},
        {"name": "softness",     "type": "float", "widget": "numbox", "min": 0.0,   "max": 2.0,   "default": 0.1,  "label": "Soft.",    "hint": "Smoothstep width at comparison boundary"},
        {"name": "follow",       "type": "float", "widget": "numbox", "min": 0.0,   "max": 1.0,   "default": 1.0,  "label": "Follow",
         "hint": "How much of the grain follows the tensor on inlet 1; Angle turns it, Aniso. sets how line-like it gets. Does nothing with no tensor"},
        {"name": "src_mode",     "type": "internal"},  # driven by vs_inState, not user-facing
        {"name": "width",        "type": "internal"},  # render size (render_dim)
        {"name": "height",       "type": "internal"},
        {"name": "bypass",       "type": "bypass"},    # always last; rendered as bypass_toggle.js jsui
    ],

    "codebox": (_HERE / "codebox_stipple.gen").read_text(),
}

# Render trigger for source mode (2026-11-01, Matt: gated; per-module raw_lines).
# Unconnected, vs_inState emits nothing the pix would draw from (f_quasi's bug: it rendered nothing with no input),
# so source mode needs its own per-frame trigger. `r draw` -> [gate 1 1] -> pix inlet 0. The gate STARTS OPEN
# (vs_inState's connected flag is a [change], whose first 0 is suppressed, so nothing may arrive at load) and the
# flag closes it while a texture is patched in: [== 0] turns connected 1 into closed 0. The texture itself then
# triggers the pix, so a connected stipple renders once per frame, not twice.
# vs_inState is obj-17 and the pix obj-5 in a built dual module (tests/modules/stipple/test_stipple_static.py checks).
_PIX = "obj-5"
_INSTATE = "obj-17"


def _obj(i, text, nin, nout, rect):
    return {"box": {"id": f"obj-raw-{i}", "maxclass": "newobj", "patching_rect": rect, "text": text,
                    "numinlets": nin, "numoutlets": nout, "outlettype": [""] * nout}}


def _line(src, so, dst, di):
    ref = lambda o: o if isinstance(o, str) else f"obj-raw-{o}"      # int = a raw box, str = a full id
    return {"patchline": {"source": [ref(src), so], "destination": [ref(dst), di]}}


patcher["raw_boxes"] = [
    _obj(1, "r draw",    0, 1, [1220.0, 120.0, 50.0, 22.0]),
    _obj(2, "gate 1 1",  2, 1, [1220.0, 220.0, 55.0, 22.0]),    # open at load; control inlet 0, data inlet 1
    _obj(3, "== 0",      2, 1, [1290.0, 170.0, 40.0, 22.0]),    # connected flag -> 1 when NOTHING is connected
]
patcher["raw_lines"] = [
    _line(_INSTATE, 1, 3, 0),     # vs_inState connected flag -> [== 0]
    _line(3, 0, 2, 0),            # unconnected (1) opens, connected (0) closes the gate
    _line(1, 0, 2, 1),            # r draw -> the gate's data inlet
    _line(2, 0, _PIX, 0),         # gate -> the pix (a bang renders it, as f_quasi's `r draw` does)
]

# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    "across_phase.ctl": {"presentation_rect": [152.0, 100.0, 34.0, 15.0]},
    "across_phase.label": {"presentation_rect": [140.5, 82.0, 50.0, 18.0]},
    "along_phase.ctl": {"presentation_rect": [115.0, 100.0, 34.0, 15.0]},
    "along_phase.label": {"presentation_rect": [103.5, 82.0, 50.0, 18.0]},
    "angle.ctl": {"presentation_rect": [78.0, 38.0, 27.0, 43.0]},
    "angle.label": {"presentation_rect": [66.5, 20.0, 50.0, 18.0]},
    "anisotropy.ctl": {"presentation_rect": [41.0, 38.0, 27.0, 43.0]},
    "anisotropy.label": {"presentation_rect": [29.5, 20.0, 50.0, 18.0]},
    "coarseness.ctl": {"presentation_rect": [4.0, 38.0, 27.0, 43.0]},
    "coarseness.label": {"presentation_rect": [-7.5, 20.0, 50.0, 18.0]},
    "colorize.ctl": {"presentation_rect": [78.0, 100.0, 34.0, 15.0]},
    "colorize.label": {"presentation_rect": [66.5, 82.0, 50.0, 18.0]},
    "freq.ctl": {"presentation_rect": [4.0, 100.0, 34.0, 15.0]},
    "freq.label": {"presentation_rect": [-7.5, 82.0, 50.0, 18.0]},
    "follow.ctl": {"presentation_rect": [41.0, 138.0, 34.0, 15.0]},
    "follow.label": {"presentation_rect": [29.5, 120.0, 50.0, 18.0]},
    "softness.ctl": {"presentation_rect": [4.0, 138.0, 34.0, 15.0]},
    "softness.label": {"presentation_rect": [-7.5, 120.0, 50.0, 18.0]},
    "threshold.ctl": {"presentation_rect": [115.0, 38.0, 27.0, 43.0]},
    "threshold.label": {"presentation_rect": [103.5, 20.0, 50.0, 18.0]},
    "zoom.ctl": {"presentation_rect": [41.0, 100.0, 34.0, 15.0]},
    "zoom.label": {"presentation_rect": [29.5, 82.0, 50.0, 18.0]},
}
# END overrides

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "glyphs": {"coarseness": "grain_size", "anisotropy": "stretched", "angle": "hatch_angle", "threshold": "dither_bias"},
    "rows": [["coarseness", "anisotropy", "angle", "threshold"], ["freq", "zoom", "colorize", "softness"],
             ["along_phase", "across_phase", "follow"]],
}
