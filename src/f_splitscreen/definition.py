"""
f_splitscreen -- definition.py   (spec, plan, tasks: .specify/f_splitscreen/)

A compositing processor that divides the frame into up to four regions, one texture each: a rect split
(X, Y or XY, up to four quadrants), a rotated cross or unequal wedges (Angle), or concentric rings
about a pivot (Ring; 1 to 24 rings cycling the four inputs, each ring's radius read from a
profile texture -- a WFG's stripes drive the radar sweep directly, no line crossing the rings;
with no profile the rings spread evenly from the pivot to Radius). The split
positions are live, so a boundary can be dragged, LFO'd or animated. Outlet 0 is the composite, outlet 1 the packed region mask (R = A's area, G = B's, B = C's,
A = D's), for a downstream module to treat each region differently.

One stateless pix (float32, render size). Angles are true on screen (aspect-corrected). The `lines` menu
turns the second boundary off in Angle and Ring (two regions: A/B in reading order). Fit (Rect only)
remaps each input into its own region rectangle; outside Rect the control is inert. Feather and gap are
stated in pixels at 1080p and scale with the render height, so the 1 px default feather is one pixel at
any size. Unconnected region inlets are black (each inlet's vs_inState flag); the profile inlet reads
its R channel at every ring boundary and is inert unless a profile is connected; bypass passes input A
and neutralizes the mask.

Conventions and numbers: tests/modules/splitscreen/splitscreen_mirror.py (the docstring) and
bench_splitscreen.py (measured: the codebox matches the mirror at 0 to 1e-6; multi-ring cost 2.21 ms
default at 1080p, worst 3.78 ms with feather+gap+Fit on — T009/T081, Matt's call pending).

Sources: ideas/f_splitscreen.md (Matt's description and decisions, Q1-Q4 and D1-D4). The partition math
and the mask convention are the note's own; no external source. Menu family: Blend (beside f_blend).
"""
from pathlib import Path

_HERE = Path(__file__).resolve().parent

patcher = {
    "name":          "f_splitscreen",
    "prefix":        "ss",
    "object_name":   "#0_ss_pix",
    "title":         "Splitscreen",
    "archetype":     "processor",
    "driving_inlet": True,
    "bypass_mode":   "param",

    "presentation_width":  190,
    "presentation_height": 300,

    "codebox":   (_HERE / "codebox_split.gen").open(newline="").read(),
    "pix_attrs": "@adapt 0 @dim 256 256 @type float32",
    "render_dim": {"size_stages": ["primary"]},

    "outlets": [
        {"comment": "composite texture",
         "hint": "The frame split into up to four regions, one input each (A top-left, B top-right, "
                 "C bottom-left, D bottom-right at Rect defaults; reading order in the other modes). "
                 "Feather softens the boundaries; Gap draws a divider. Bypass: input A"},
        {"comment": "region mask (R = A, G = B, B = C, A = D)",
         "hint": "One packed texture marking each region's area; the four channels sum to 1 everywhere, "
                 "so a downstream module can weight, key or grade per region. Bypass: A's channel = 1"},
    ],

    "inlet_comment": "picture A / control",

    "mod_inlets": [
        {"label": "picture A (region A)", "vs_instate": True, "state_param": "src_a"},
        {"label": "picture B (region B, none = black)", "vs_instate": True, "state_param": "src_b"},
        {"label": "picture C (region C, none = black)", "vs_instate": True, "state_param": "src_c"},
        {"label": "picture D (region D, none = black)", "vs_instate": True, "state_param": "src_d"},
        {"label": "ring profile (R channel; radius per ring; Index or Wavy)",
         "vs_instate": False},
    ],

    "params": [
        {"name": "split_mode", "type": "menu", "options": ["Rect", "Angle", "Ring"], "default": 0,
         "label": "Mode",
         "hint": "Rect: axis-aligned splits (the Axes menu picks X, Y or both). Angle: two lines through "
                 "the pivot at screen-true angles, a rotated cross or unequal wedges. Ring: concentric "
                 "rings about the pivot (1 to 24 rings cycling the inputs, radii set by the profile "
                 "inlet), no line crossing them"},
        {"name": "split_axes", "type": "menu", "options": ["X", "Y", "XY"], "default": 2, "label": "Axes",
         "hint": "Rect only. X: one vertical line, regions A left / B right. Y: one horizontal line, A "
                 "above / B below. XY: four quadrants A, B, C, D in reading order"},
        {"name": "split_lines", "type": "menu", "options": ["One", "Two"], "default": 1, "label": "Lines",
         "hint": "Angle: One runs only Angle 2's line (two wedges, A/B). Rect and Ring ignore this "
                 "(Ring's rings never have a line crossing them)"},
        {"name": "split_x", "type": "float", "min": 0.0, "max": 1.0, "default": 0.5, "label": "X",
         "hint": "The pivot's horizontal position, 0 to 1 across. In Rect it is the X split; in Angle and "
                 "Ring both lines and the disc center follow it"},
        {"name": "split_y", "type": "float", "min": 0.0, "max": 1.0, "default": 0.5, "label": "Y",
         "hint": "The pivot's vertical position, 0 to 1 down. In Rect it is the Y split"},
        {"name": "angle1", "type": "float", "min": 0.0, "max": 360.0, "default": 0.0, "label": "Angle 1",
         "widget": "numbox",
         "hint": "Angle: the second boundary line's angle in degrees on screen (0 horizontal). With Lines "
                 "One it is turned off and Angle 2's line runs alone. Unused in Rect and Ring"},
        {"name": "angle2", "type": "float", "min": 0.0, "max": 360.0, "default": 270.0, "label": "Angle 2",
         "widget": "numbox",
         "hint": "Angle mode's first boundary (the low bit of the region index): at the 0/270 defaults "
                 "Angle reproduces Rect XY exactly, labels included"},
        {"name": "ring_r", "type": "float", "min": 0.0, "max": 1.0, "default": 0.5, "label": "Radius",
         "widget": "numbox",
         "hint": "Ring only: the OUTERMOST boundary's radius, a screen-true circle about the pivot "
                 "(0.5 is half the frame height)"},
        {"name": "rings", "type": "int", "min": 1, "max": 24, "default": 1, "label": "Rings",
         "widget": "numbox",
         "hint": "Ring only: the ring count. Ring k's radius is Radius x Thickness x the profile "
                 "texture's column k, so a WFG's vertical stripes are the ring radii; the inputs "
                 "cycle A, B, C, D outermost inward and the region beyond the outermost ring "
                 "continues the cycle. With no profile connected the rings spread evenly from "
                 "the pivot to Radius"},
        {"name": "thickness_px", "type": "float", "min": 0.0, "max": 1.0, "default": 1.0, "label": "Thickness",
         "widget": "numbox",
         "hint": "Ring only: a global scale on every ring's radius -- radius = Radius x Thickness x "
                 "the profile column's brightness, so at 1 a white (full-height) WFG stripe puts its "
                 "ring exactly at Radius, at 0.5 halfway to the pivot. With no profile the rings "
                 "spread evenly and Thickness is inert"},
        {"name": "profile_mode", "type": "menu", "options": ["Index", "Wavy"], "default": 0, "label": "Profile",
         "hint": "Ring only, how the profile inlet's texture is read. Index: every point of a boundary "
                 "samples one column (u = band / (rings + 1)); the rings stay circles whose thickness "
                 "animates per band. Wavy: the column also moves with the pixel's angle around the "
                 "pivot (u + Wavy x angle/2pi), so boundaries undulate radially"},
        {"name": "wavy_amp", "type": "float", "min": 0.0, "max": 0.5, "default": 0.08, "label": "Wavy",
         "widget": "numbox",
         "hint": "Wavy profile mode only: how far the boundary column shifts over one full turn, in "
                 "fractions of the profile's width. 0 is circles; 0.08 is a gentle wobble. Sharp "
                 "stripe columns turn the undulation into a radial staircase -- smooth profiles "
                 "give round wavy rings"},
        {"name": "feather_px", "type": "float", "min": 0.0, "max": 100.0, "default": 1.0, "label": "Feather",
         "widget": "numbox",
         "hint": "Boundary softness in pixels at 1080p (scaled with the render height). The default 1 px "
                 "keeps angled cuts from aliasing; 0 is a hard cut"},
        {"name": "gap_px", "type": "float", "min": 0.0, "max": 100.0, "default": 0.0, "label": "Gap",
         "widget": "numbox",
         "hint": "A divider drawn along every active boundary, this many pixels at 1080p, in the gap "
                 "color below. 0 draws nothing"},
        {"name": "gap_r", "type": "float", "min": 0.0, "max": 1.0, "default": 0.0, "label": "Gap R",
         "widget": "numbox", "ui": False,
         "hint": "Divider color, red 0-1"},
        {"name": "gap_g", "type": "float", "min": 0.0, "max": 1.0, "default": 0.0, "label": "Gap G",
         "widget": "numbox", "ui": False,
         "hint": "Divider color, green 0-1"},
        {"name": "gap_b", "type": "float", "min": 0.0, "max": 1.0, "default": 0.0, "label": "Gap B",
         "widget": "numbox", "ui": False,
         "hint": "Divider color, blue 0-1"},
        {"name": "fit_mode", "type": "menu", "options": ["Reveal", "Fit"], "default": 0, "label": "Fit",
         "hint": "Reveal: each region is a window onto its full-frame input. Fit (Rect only): each input "
                 "is remapped to fill its own region, a multi-viewport. In Angle and Ring Fit does "
                 "nothing (a wedge has no natural rectangle)"},
        {"name": "bypass", "type": "bypass"},

        # Driven by vs_inState (1 = inlet connected) and by the bypass jsui
        {"name": "src_a",       "type": "internal"},
        {"name": "src_b",       "type": "internal"},
        {"name": "src_c",       "type": "internal"},
        {"name": "src_d",       "type": "internal"},
        {"name": "bypass_gate", "type": "internal"},
    ],
}

# BEGIN overrides (build/capture.py rewrites only this block)
# Layout (Claude, offline, unlooked-at): the three menus top-left in a row (Mode, Axes,
# Fit), then the two ridden dials X and Y beside each other, then the setting numboxes in
# two rows (Angle 1, Angle 2, Radius, Rings; Thickness, Profile, Wavy), then Feather and
# Gap on a third row. The gap R/G/B numboxes are ui=False (correctness settings, no panel
# slot). 2026-12-18: the multi-ring row (Rings numbox, Thickness, Profile menu, Wavy);
# Feather/Gap moved to y=262; presentation_height 252 -> 300.
patcher["overrides"] = {
    "split_mode.ctl": {"presentation_rect": [4.0, 42.0, 56.0, 15.0]},
    "split_mode.label": {"presentation_rect": [-7.5, 24.0, 50.0, 18.0]},
    "split_axes.ctl": {"presentation_rect": [66.0, 42.0, 56.0, 15.0]},
    "split_axes.label": {"presentation_rect": [58.5, 24.0, 50.0, 18.0]},
    "split_lines.ctl": {"presentation_rect": [128.0, 42.0, 56.0, 15.0]},
    "split_lines.label": {"presentation_rect": [120.5, 24.0, 50.0, 18.0]},
    "split_x.ctl": {"presentation_rect": [12.0, 106.0, 27.0, 43.0]},
    "split_x.label": {"presentation_rect": [3.0, 88.0, 46.0, 18.0]},
    "split_y.ctl": {"presentation_rect": [58.0, 106.0, 27.0, 43.0]},
    "split_y.label": {"presentation_rect": [49.0, 88.0, 46.0, 18.0]},
    "fit_mode.ctl": {"presentation_rect": [128.0, 106.0, 56.0, 15.0]},
    "fit_mode.label": {"presentation_rect": [120.5, 88.0, 50.0, 18.0]},
    "angle1.ctl": {"presentation_rect": [6.0, 166.0, 40.0, 15.0]},
    "angle1.label": {"presentation_rect": [-7.5, 148.0, 50.0, 18.0]},
    "angle2.ctl": {"presentation_rect": [52.0, 166.0, 40.0, 15.0]},
    "angle2.label": {"presentation_rect": [41.5, 148.0, 50.0, 18.0]},
    "ring_r.ctl": {"presentation_rect": [98.0, 166.0, 40.0, 15.0]},
    "ring_r.label": {"presentation_rect": [90.5, 148.0, 50.0, 18.0]},
    "rings.ctl": {"presentation_rect": [144.0, 166.0, 40.0, 15.0]},
    "rings.label": {"presentation_rect": [136.5, 148.0, 50.0, 18.0]},
    "thickness_px.ctl": {"presentation_rect": [6.0, 214.0, 40.0, 15.0]},
    "thickness_px.label": {"presentation_rect": [-7.5, 196.0, 50.0, 18.0]},
    "profile_mode.ctl": {"presentation_rect": [52.0, 214.0, 56.0, 15.0]},
    "profile_mode.label": {"presentation_rect": [47.5, 196.0, 50.0, 18.0]},
    "wavy_amp.ctl": {"presentation_rect": [114.0, 214.0, 40.0, 15.0]},
    "wavy_amp.label": {"presentation_rect": [106.5, 196.0, 50.0, 18.0]},
    "feather_px.ctl": {"presentation_rect": [6.0, 262.0, 40.0, 15.0]},
    "feather_px.label": {"presentation_rect": [-7.5, 244.0, 50.0, 18.0]},
    "gap_px.ctl": {"presentation_rect": [52.0, 262.0, 40.0, 15.0]},
    "gap_px.label": {"presentation_rect": [47.5, 244.0, 50.0, 18.0]},
}
# END overrides

# Panel glyphs (ideas/ui_design_concepts.md "Panel visuals"): the two ridden dials
patcher["glyph_strips"] = [
    {"y": 152.0, "glyphs": [("split_x", "split", 11.5), ("split_y", "split", 57.5)]},
]
