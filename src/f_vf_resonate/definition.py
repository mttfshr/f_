"""
f_vf_resonate -- definition.py

A vecfield consumer that filters the source along the field direction with the weights of an audio
filter: a resonant kernel (a decaying cosine, so edges shed fading ripples). Outlet 0 is the composite,
outlet 1 the isolated signed layer (float32, unclamped; the composite is clamped 0..1). With no field on
inlet 1 the `angle` dial supplies a uniform direction (G4). See .specify/f_vf_resonate/{spec,plan,tasks}.md.

Phase 4 (2026-11-25): Straight and Streamline walks (`walk` menu), Resonant and Comb kernels (`kernel` menu), `direction` 0/1/2, `jitter`, `color_mix`, `gain`,
`mix_pct`, bypass. The radius and frequency mod inlets (Phase 4) are in, each behind its own vs_inState; the panel split is `G-ui-density`, decided after the first look, so the
panel is the builder's automatic layout and carries no overrides yet.

One pix, `@type float32`, `@adapt 0` with the output following the render size (`render_dim`, NF-004).
`render_dim` is used for the output size only: taps are in UV units, so no width / height Param.
Bypass drives the codebox Param `bypass_gate` (never native @bypass), the source on both outlets (G20).
`phase` is in cycles; the codebox converts to the mirror's radians (twopi * phase).

Verification: tests/modules/vf_resonate (mirror, test_vf_resonate.py, bench_vf_resonate.py).
"""
from pathlib import Path

_HERE = Path(__file__).resolve().parent

patcher = {
    "name":               "f_vf_resonate",
    "prefix":             "vfresonate",
    "object_name":        "#0_vfresonate_pix",
    "title":              "Resonate",
    "archetype":          "processor",
    "bypass_mode":        "param",

    "presentation_width":  190,
    "presentation_height": 196,     # 16 controls: three rows; the real split is G-ui-density

    # The signed layer needs float32 (G6); the output follows the render size (NF-004).
    "pix_attrs": "@adapt 0 @dim 256 256 @type float32",
    "render_dim": {
        "size_stages": ["primary"],
    },

    "outlets": [
        {"comment": "composite", "hint": "Source plus the resonant layer times gain, clamped 0 to 1, "
                                          "blended by mix. Bypass: the source."},
        {"comment": "layer", "color": [0.6196078431372549, 0.9529411764705882, 0.6588235294117647, 1.0],
         "hint": "The isolated signed layer: unclamped, so negative lobes next to an edge survive "
                 "(float32). Bypass: the source."},
    ],

    # Inlet 1: vecfield (optional; with nothing on it the `angle` dial sets the direction)
    # Inlet 2: radius mod (red channel, additive and scaled by radius); inlet 3: frequency mod (red, multiplicative)
    "mod_inlets": [
        {"type": "vec", "label": "vecfield: the direction the filter runs", "state_param": "src_vecfield"},
        {"label": "radius mod", "state_param": "src_radius_mod"},
        {"label": "freq mod", "state_param": "src_freq_mod"},
    ],

    "params": [
        {"name": "radius",     "type": "float", "min": 0.0,    "max": 0.3,   "default": 0.1,  "label": "Radius",
         "hint": "Reach of the walk in UV at field magnitude 1; the N taps spread over it"},
        {"name": "freq",       "type": "float", "min": 0.0,    "max": 16.0,  "default": 4.0,  "label": "Freq",
         "hint": "Ripples per reach (cycles per reach). Clamped to taps / 2 (Nyquist)"},
        {"name": "decay",      "type": "float", "min": 0.0,    "max": 10.0,  "default": 2.0,  "label": "Decay",
         "hint": "Damping in e-folds per reach. 0 = undamped ripple; Q = pi * freq / decay"},
        {"name": "phase",      "type": "float", "widget": "numbox", "min": 0.0, "max": 1.0, "default": 0.0, "label": "Phase",
         "hint": "Phase of the cosine, in cycles"},
        {"name": "taps",       "type": "int",   "widget": "numbox", "min": 4, "max": 64, "default": 32, "label": "Taps",
         "hint": "Taps along the walk (the loop bound). More taps = finer ripple, more cost"},
        {"name": "direction",  "type": "int",   "min": 0,      "max": 2,     "default": 0,    "label": "Dir",
         "hint": "0 = both sides, 1 = forward (+field, a trail), 2 = backward"},
        {"name": "spacing",    "type": "int",   "widget": "numbox", "min": 1, "max": 16, "default": 3, "label": "Space",
         "hint": "Comb: steps between echoes (a step is radius / taps); echo m sits at m * spacing steps"},
        {"name": "echoes",     "type": "int",   "widget": "numbox", "min": 1, "max": 16, "default": 4, "label": "Echoes",
         "hint": "Comb: number of copies, the original included"},
        {"name": "echo_decay", "type": "float", "widget": "numbox", "min": -1.0, "max": 1.0, "default": 0.5, "label": "E.Decay",
         "hint": "Comb: weight of echo m is echo_decay^m; negative alternates sign (odd teeth). Normalized by the sum of |weights|, so it stays bounded"},
        {"name": "angle",      "type": "float",  "min": -180.0, "max": 180.0, "default": 0.0, "label": "Angle",
         "hint": "Direction in degrees where there is no field (nothing on inlet 1, or a black texel)"},
        {"name": "jitter",     "type": "float", "widget": "numbox", "min": 0.0, "max": 1.0, "default": 1.0, "label": "Jitter",
         "hint": "Per-pixel dither of the tap positions (hides banding at long reach, smears fast ripples). 0 = exact"},
        {"name": "color_mix",  "type": "float", "widget": "numbox", "min": 0.0, "max": 1.0, "default": 0.0, "label": "Color",
         "hint": "0 = full-color layer, 1 = luma only (Rec. 709)"},
        {"name": "gain",       "type": "float", "widget": "numbox", "min": 0.0, "max": 1.5, "default": 0.8, "label": "Gain",
         "hint": "Layer intensity added to the source"},
        {"name": "mix_pct",    "type": "float", "widget": "numbox", "min": 0.0, "max": 100.0, "default": 100.0, "label": "Mix",
         "hint": "Blend toward the driven (source + layer) state. Internal Param named mix_pct (mix is a codebox operator)"},
        {"name": "kernel",     "type": "text_button", "options": ["Reson", "Comb"], "default": 0, "label": "Kernel",
         "hint": "Resonant: a decaying cosine, edges shed fading ripples. Comb: evenly spaced fading copies of an edge (feedforward echoes)"},
        {"name": "walk",       "type": "text_button", "options": ["Straight", "Stream"], "default": 0, "label": "Walk",
         "hint": "Straight: one field read per pixel, a line along it. Stream: the field is re-read at every step, so the taps follow the field's curves (the tap positions are the streamline; both sides are its reflection through the pixel)"},
        {"name": "src_vecfield", "type": "internal"},
        {"name": "src_radius_mod", "type": "internal"},
        {"name": "src_freq_mod", "type": "internal"},
        {"name": "bypass",     "type": "bypass"},
    ],

    "codebox": (_HERE / "codebox_resonate.gen").open().read(),
}

# The two mode buttons sit in the title bar (as f_weave's mode controls); the builder's default slot for a
# text button falls outside this panel. The rest of the layout is the builder's grid, provisional (G-ui-density).
patcher["overrides"] = {
    "kernel.ctl": {"presentation_rect": [74.0, 2.0, 42.0, 16.0]},
    "walk.ctl": {"presentation_rect": [118.0, 2.0, 46.0, 16.0]},
}

# Collapsible drawing under the panel (2026-12-16, build/spec.md "panel_graph")
patcher["panel_graph"] = {"kind": "resonate", "height": 90}

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "graph_top": True,
    "menus": ["kernel", "walk"],
    "rows": [["radius", "freq", "decay", "angle"], ["phase", "direction", "spacing", "echoes", "taps"],
             ["echo_decay", "jitter", "color_mix"]],
}
