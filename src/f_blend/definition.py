"""
f_blend -- definition.py

Image-editor blend modes (26, including the basic ones vs_blendmode_mixer also has: Matt, 2026-12-29), float32, one pass: inlet 0 the base, inlet 1 the blend layer,
the mixer's In 1 / In 2 level dials (-1 to 1), a Master dial on the result (0 to 1), `mode` menu, `range` Clamp or Unbounded. Spec, plan, tasks: .specify/stable/f_blend/.
Mirror: tests/modules/blend/blend_mirror.py (Phase 0). Formulas: W3C Compositing and Blending Level 1 for Color Burn / Dodge, Overlay, Soft / Hard
Light and the four HSL modes; the others are spec table G4 (Pin Light, Hard Mix, Darker / Lighter Color unverified against another editor).

One pix (`@adapt 0 @type float32`, sized by `render_dim`), driving_inlet: in1 the base, in2 the blend layer, each with its own
vs_inState (src_blend = 1 when inlet 1 is connected; nothing connected gives the base). Bypass is the codebox Param
`bypass_gate` (the base on the outlet). Ports are 0-indexed: inlet 0 base, inlet 1 blend layer, outlet 0 result.
"""
from pathlib import Path

_HERE = Path(__file__).resolve().parent

MODES = [
    "Additive", "Dissolve", "Darken", "Multiply", "Color Burn", "Linear Burn", "Darker Color",
    "Lighten", "Screen", "Color Dodge", "Lighter Color",
    "Overlay", "Soft Light", "Hard Light", "Vivid Light", "Linear Light", "Pin Light", "Hard Mix",
    "Difference", "Exclusion", "Subtract", "Divide",
    "Hue", "Saturation", "Color", "Luminosity",
]

patcher = {
    "name":          "f_blend",
    "prefix":        "blend",
    "object_name":   "#0_blend_pix",
    "title":         "Blend",
    "archetype":     "processor",
    "driving_inlet": True,
    "bypass_mode":   "param",

    "presentation_width":  190,
    "presentation_height": 136,

    "codebox":   (_HERE / "codebox_blend.gen").open(newline="").read(),
    "pix_attrs": "@adapt 0 @dim 256 256 @type float32",
    "render_dim": {"size_stages": ["primary"]},

    "outlets": [
        {"comment": "blended texture",
         "hint": "The base (inlet 0) blended with the blend layer (inlet 1) by the chosen mode, times Master. "
                 "Float32; clamped to 0..1 unless Range is Unbounded. Nothing on inlet 1: the base. Bypass: the base"},
    ],

    "mod_inlets": [
        {"label": "base texture", "vs_instate": True},
        {"label": "blend layer texture (none = base unchanged)", "vs_instate": True, "state_param": "src_blend"},
    ],

    "params": [
        {"name": "lvl_a", "route_name": "in1", "type": "float", "min": -1.0, "max": 1.0, "default": 1.0, "label": "In 1",
         "hint": "Level of the base (inlet 0), -1 to 1, multiplied in before the mode (as vs_blendmode_mixer's In 1). 1 = as is, "
                 "0 = black, negative inverts the sign (it only shows with Range Unbounded or in a mode that brings it back above 0)"},
        {"name": "lvl_b", "route_name": "in2", "type": "float", "min": -1.0, "max": 1.0, "default": 1.0, "label": "In 2",
         "hint": "Level of the blend layer (inlet 1), -1 to 1, multiplied in before the mode (as vs_blendmode_mixer's In 2)"},
        {"name": "master", "type": "float", "min": 0.0, "max": 1.0, "default": 1.0, "label": "Master",
         "hint": "Level of the result, 0 to 1, as vs_blendmode_mixer's Master: 1 as is, 0 black"},
        {"name": "mode", "type": "menu", "options": MODES, "default": 11, "label": "Mode",
         "hint": "The blend mode, in the usual order. "
                 "Color Burn / Dodge, Overlay, Soft Light, "
                 "Hard Light and the four Hue / Saturation / Color / Luminosity modes follow the W3C Compositing and Blending "
                 "formulas (Soft Light is the W3C form). Linear Burn / Light, Vivid Light, Pin Light, Hard Mix and Divide are per "
                 "channel; Darker / Lighter Color pick a whole pixel by luma. Dissolve takes the blend layer's pixel at random "
                 "places, as many as Share says"},
        {"name": "range_mode", "type": "menu", "options": ["Clamp", "Unbounded"], "default": 0, "label": "Range",
         "hint": "Clamp: the result is held to 0..1 (the usual behavior). Unbounded: no clamp, so Linear Light above "
                 "1 and Linear Burn below 0 survive for later modules (Divide by black becomes very large). The Hue, "
                 "Saturation, Color and Luminosity modes stay in range either way"},
        {"name": "dissolve_share", "type": "float", "min": 0.0, "max": 100.0, "default": 50.0, "label": "Share",
         "widget": "numbox",
         "hint": "Dissolve only: the share of pixels taken from the blend layer, in percent"},
        {"name": "dissolve_seed", "type": "float", "min": 0.0, "max": 100.0, "default": 0.0, "label": "Seed",
         "widget": "numbox",
         "hint": "Dissolve only: changes the random pattern. The pattern is fixed in time and depends on the render size"},
        {"name": "bypass", "type": "bypass"},

        # Driven by vs_inState (1 = inlet 1 connected) and by the bypass jsui
        {"name": "src_blend", "type": "internal"},
        {"name": "bypass_gate", "type": "internal"},
    ],
}

# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    # The mixer's layout (vs_blendmode_mixer: In 1, In 2, Master dials over a mode menu), plus Range and Seed on the right
    # (Claude, offline, unlooked-at)
    "lvl_a.ctl": {"presentation_rect": [4.0, 38.0, 27.0, 43.0]},
    "lvl_a.label": {"presentation_rect": [-7.5, 20.0, 50.0, 18.0]},
    "lvl_b.ctl": {"presentation_rect": [41.0, 38.0, 27.0, 43.0]},
    "lvl_b.label": {"presentation_rect": [29.5, 20.0, 50.0, 18.0]},
    "master.ctl": {"presentation_rect": [78.0, 38.0, 27.0, 43.0]},
    "master.label": {"presentation_rect": [66.5, 20.0, 50.0, 18.0]},
    "mode.ctl": {"presentation_rect": [4.0, 102.0, 110.0, 15.0]},
    "mode.label": {"presentation_rect": [-7.5, 84.0, 50.0, 18.0]},
    "range_mode.ctl": {"presentation_rect": [122.0, 38.0, 62.0, 15.0]},
    "range_mode.label": {"presentation_rect": [116.5, 20.0, 50.0, 18.0]},
    "dissolve_seed.ctl": {"presentation_rect": [122.0, 76.0, 34.0, 15.0]},
    "dissolve_seed.label": {"presentation_rect": [116.5, 58.0, 50.0, 18.0]},
}
# END overrides

# Collapsible drawing under the panel (2026-12-16, build/spec.md "panel_graph")
patcher["panel_graph"] = {"kind": "blend", "height": 96}

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "graph_top": True,
    "cols": 3,
    "pitch": 50,
    "pair": [],
    "menus": ["mode", "range_mode"],
    "rows": [["lvl_a", "lvl_b", "master"]],
    "inline": ["dissolve_share", "dissolve_seed"],     # one line under the dials (Matt, 2026-12-29)
}


# Share and Seed act only in Dissolve, so they are hidden in the other modes (Matt, 2026-12-29). The Mode menu drives
# `script sendbox ... hidden` on each box and its label, as f_splitscreen does; a loadbang re-sends the Mode.
def _box(i, maxclass, text, nout, x, y, w=60.0):
    return {"box": {"id": "obj-vis-%d" % i, "maxclass": maxclass, "text": text, "numinlets": 2 if maxclass == "message" else 1,
                    "numoutlets": nout, "outlettype": [""] * nout, "patching_rect": [x, y, w, 22.0]}}


def _wire(src, so, dst):
    return {"patchline": {"source": [src, so], "destination": [dst, 0]}}


_MODE_CTL = "obj-%d" % (20 + 3 * [p["name"] for p in patcher["params"]
                                  if p["type"] not in ("bypass", "internal")].index("mode"))
patcher["raw_boxes"] = [
    _box(1, "newobj", "loadbang", 1, 700.0, 230.0),
    _box(2, "newobj", "deferlow", 1, 700.0, 260.0),
    _box(3, "newobj", "!= %d" % MODES.index("Dissolve"), 1, 700.0, 290.0),
    _box(4, "message", ", ".join("script sendbox %s hidden $1" % n for name in ("dissolve_share", "dissolve_seed")
                                 for n in (name, "lbl_" + name)), 1, 700.0, 320.0, 420.0),
    _box(5, "newobj", "thispatcher", 2, 700.0, 350.0, 70.0),
]
patcher["raw_lines"] = [
    _wire("obj-vis-1", 0, "obj-vis-2"), _wire("obj-vis-2", 0, _MODE_CTL), _wire(_MODE_CTL, 0, "obj-vis-3"),
    _wire("obj-vis-3", 0, "obj-vis-4"), _wire("obj-vis-4", 0, "obj-vis-5"),
]
