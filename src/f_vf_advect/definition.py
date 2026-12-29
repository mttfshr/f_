"""
f_vf_advect — definition.py

Temporal fluid advection via f_vecfield.
Accumulates flow across frames using a pass_pix / advect_pix feedback loop (Pattern 1).

Two jit.gl.pix inside one bpatcher:
  pass_pix   — holds the previous advected frame for feedback; also owns `separate` and `mode`
               (the shipped pass codebox is real code, not an identity)
  advect_pix — primary; reads source (in1), vecfield (in2), previous frame (in3)

Outlets:
  0 — composite (wet/dry blended, `gain` then `mix_pct`)
  1 — advected  (raw accumulation pre-mix)
  2 — vecfield  (gradient of the accumulated flow; under bypass it mixes to the vecfield input, or to neutral 0.5 when unconnected)

Rewritten 2026-10-05 (build_cleanup T014) from the shipped, hand-edited patcher. This file, its
codeboxes and the old `build_advect.py` all predated the July dry/wet/gain work (mix_amt -> gain +
mix_pct, `mode` as a menu, `separate`, the third outlet), which went into the patch by hand. The
codeboxes in this directory are now the shipped ones byte for byte, and `build_patcher.py` builds
this definition directly (build_advect.py is retired). The patch reproduces exactly, so it is off
the never-regenerate list; there is nothing to regenerate (a rebuild would only renumber ids and
reformat what Max last saved).

`mix_pct` answers to `mix` on the control inlet (route_name): that is what ships. Other modules'
`mix_pct` answers to `mix_pct`; see build_cleanup/tasks.md T014.
"""

patcher = {
    # Identity
    "name":               "f_vf_advect",
    "prefix":             "vfadvect",
    "title":              "Advect",

    # Presentation
    "presentation_width":  190,
    "presentation_height": 199,

    # Archetype — processor: source texture on in0
    "archetype": "processor",

    # Bypass drives the codebox Param `bypass_gate` of the state stage (jsui -> `prepend param bypass_gate`
    # -> state pix), not the native @bypass, which skips the shader and flips out2/out3.  Every outlet
    # mixes to its passthrough, so a bypassed module is a passthrough (Matt, 2026-10-05; plan.md item 10).
    # bypass_target defaults to the primary (state); the pass stage has no outlets to gate.
    "bypass_mode": "param",

    # Multi-pix chain
    "pix_chain": [
        {
            "id":        "pass",
            "name":      "#0_advect_pass",
            "gen":       "codebox_advect_pass.gen",   # relative to src/f_vf_advect/
            "n_inlets":  1,
            "n_outlets": 1,
            "pix_type":  "float32",
            "adapt":     True,
            "primary":   False,
        },
        {
            "id":        "state",
            "name":      "#0_advect_pix",
            "gen":       "codebox_advect.gen",
            "n_inlets":  3,
            "n_outlets": 3,
            "pix_type":  "float32",
            "adapt":     True,
            "primary":   True,
        },
    ],

    # Cross-pix feedback wiring
    # [src_id, src_outlet, dst_id, dst_inlet]
    "pix_wires": [
        ["state", 0, "pass",  0],   # state out0 → pass in0  (feedback loop)
        ["pass",  0, "state", 2],   # pass out0  → state in2 (previous frame)
    ],

    # The render size, for the vecfield outlet's x (a fraction of the frame width) and its even sampling step.
    # `dim` reads 1 in a live pix. The stages still follow the source texture (@adapt 1): no size_stages.
    "render_dim": {
        "width_param":  "width",
        "height_param": "height",
        "param_stages": ["state"],
    },

    # Vecfield inlet — vs_inState gates src_vecfield (suppresses vs_black displacement)
    "mod_inlets": [
        {
            "type": "vec",
            "label":       "vecfield: carries the picture",
            "vs_instate":  True,
            "state_param": "src_vecfield",
        },
    ],

    # Outlets
    "outlets": [
        {"comment": "composite"},
        {"comment": "advected"},
        {"type": "vec", "comment": "vecfield: the gradient of the accumulated picture"},
    ],

    # Params.  `"hint": None` = the shipped control has no hint key at all (build/spec.md).
    "params": [
        {"name": "dt",        "type": "float", "min": 0.0, "max": 0.05, "default": 0.01, "label": "dt", "hint": None},
        {"name": "decay",     "type": "float", "min": 0.8, "max": 1.5,  "default": 0.97, "label": "Decay", "hint": "How much of the last frame survives each frame. Above 1.0 it amplifies (excitable). Trail stretches how long this takes"},
        # Inject: the exponent only changes the dial's feel (more travel for the small values that matter);
        # values, range and behavior are unchanged.  With Trail on it is the settled ink level: Inject / 0.03.
        {"name": "injection", "type": "float", "widget": "numbox", "min": 0.0, "max": 0.2,  "default": 0.02, "label": "Inject",
         "exponent": 3.0,
         "hint": "How much of the source is added each frame. A still source settles at Inject / (1 - Decay), whatever Trail is set to"},
        {"name": "gain",      "type": "float", "widget": "numbox", "min": 0.0, "max": 4.0,  "default": 1.0,  "label": "Gain", "hint": None},
        {
            "name": "mix_pct", "type": "float", "min": 0.0, "max": 100.0, "default": 100.0,
            "label": "Mix", "widget": "numbox", "route_name": "mix",
            "hint": "Wet/dry crossfade -- 0=source only, 100=fully advected",
        },
        # separate and mode live in the pass pix's codebox, not the primary's
        {"name": "separate",  "type": "float", "widget": "numbox", "min": -2.0, "max": 2.0, "default": 0.0, "label": "Separate",
         "hint": None, "pix_target": "pass"},
        {"name": "mode",      "type": "menu", "options": ["Ride", "Hold", "Snap"], "default": 0,
         "label": "Mode", "hint": None, "pix_target": "pass"},
        # Trail goes last of the controls so every existing dial keeps its slot on the panel
        {"name": "trail",     "type": "float", "widget": "numbox", "min": 0.0, "max": 120.0, "default": 0.0, "label": "Trail",
         "exponent": 3.0,
         "hint": "How many times longer trails last than Decay alone makes them: 0 = off (exactly the classic loop), 1 = twice as long, 3 = four times, 9 = ten times. The settled brightness stays the same, so longer trails do not wash out. Has no effect at Decay 1.0 (nothing fades there)"},
        {"name": "src_vecfield", "type": "internal"},
        {"name": "width",        "type": "internal"},
        {"name": "height",       "type": "internal"},
        {"name": "bypass",       "type": "bypass"},
    ],
}

# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    "decay.ctl": {"presentation_rect": [41.0, 38.0, 27.0, 43.0]},
    "decay.label": {"presentation_rect": [29.5, 20.0, 50.0, 18.0]},
    "dt.ctl": {"presentation_rect": [4.0, 38.0, 27.0, 43.0]},
    "dt.label": {"presentation_rect": [-7.5, 20.0, 50.0, 18.0]},
    "gain.ctl": {"presentation_rect": [41.0, 126.0, 34.0, 15.0]},
    "gain.label": {"presentation_rect": [29.5, 95.0, 50.0, 18.0]},
    "injection.ctl": {"presentation_rect": [4.0, 126.0, 34.0, 15.0]},
    "injection.label": {"presentation_rect": [-7.5, 95.0, 50.0, 18.0]},
    "mix_pct.ctl": {"presentation_rect": [78.0, 126.0, 34.0, 15.0]},
    "mix_pct.label": {"presentation_rect": [66.5, 95.0, 50.0, 18.0]},
    "mode.ctl": {"presentation_rect": [4.0, 177.0, 45.0, 15.0]},
    "mode.label": {"presentation_rect": [-7.5, 146.0, 50.0, 18.0]},
    "separate.ctl": {"presentation_rect": [115.0, 126.0, 34.0, 15.0]},
    "separate.label": {"presentation_rect": [103.5, 95.0, 50.0, 18.0]},
    "trail.ctl": {"presentation_rect": [78.0, 177.0, 34.0, 15.0]},
    "trail.label": {"presentation_rect": [66.5, 146.0, 50.0, 18.0]},
}
# END overrides

# Panel glyphs (2026-12-16, ideas/ui_design_concepts.md "Panel visuals"): below each dial, above each number box.
patcher["glyph_strips"] = [
    {"y": 81.0, "glyphs": [("dt", "speed_arrow", 3.5), ("decay", "persist", 40.5)]},
    {"y": 113.0, "glyphs": [("injection", "deposit", 7.0), ("gain", "gain_bar", 44.0), ("mix_pct", "a_to_b", 81.0), ("separate", "split", 118.0)]},
    {"y": 164.0, "glyphs": [("trail", "trail", 81.0)]},
]

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "menus": ["mode"],
    "rows": [["dt", "decay"], ["injection", "separate", "trail"]],
}
