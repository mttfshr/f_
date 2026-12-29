"""
f_splitscreen -- definition.py   (spec, plan, tasks: .specify/stable/f_splitscreen/)

A compositing processor that divides the frame into up to four regions, one texture each: a rect split
(X, Y or XY, up to four quadrants), a rotated cross or unequal wedges (Angle), or concentric rings
about a pivot (Ring; a profile texture read as a polar map: across = radius, down = angle, so vertical stripes are circles,
diagonal ones spirals, and scrolling it moves or rotates them; its brightness picks the input. With no profile, 1 to 24 even rings). The split
positions are live, so a boundary can be dragged, LFO'd or animated. Outlet 0 is the composite, outlet 1 the packed region mask (R = A's area, G = B's, B = C's,
A = D's), for a downstream module to treat each region differently.

One stateless pix (float32, render size). Angles are true on screen (aspect-corrected). The Split menu picks one
line or both (one line: regions A/B). Fit (Rect only)
remaps each input into its own region rectangle; outside Rect the control is inert. Feather and gap are
stated in pixels at 1080p and scale with the render height, so the 1 px default feather is one pixel at
any size. Unconnected region inlets are black (each inlet's vs_inState flag, the profile inlet included);
bypass passes input A and neutralizes the mask.

Conventions and numbers: tests/modules/splitscreen/splitscreen_mirror.py (the docstring) and
bench_splitscreen.py (measured: the codebox matches the mirror at 0 to 1e-6).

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
    "presentation_height": 270,

    "codebox":   (_HERE / "codebox_split.gen").open(newline="").read(),
    "pix_attrs": "@adapt 0 @dim 256 256 @type float32",
    "render_dim": {"width_param": "render_w", "height_param": "render_h",
                   "param_stages": ["primary"], "size_stages": ["primary"]},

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
        {"label": "ring profile (R channel; polar map: x = radius, y = angle)", "vs_instate": True, "state_param": "src_p"},
    ],

    "params": [
        {"name": "split_mode", "type": "menu", "options": ["Rect", "Angle", "Ring", "Spiral", "Stripes"], "default": 0,
         "label": "Mode",
         "hint": "Rect: axis-aligned splits (the Split menu picks X, Y or both). Angle: two lines through "
                 "the pivot at screen-true angles, a rotated cross or unequal wedges. Ring: concentric "
                 "rings about the pivot (1 to 24 rings cycling the inputs, radii set by the profile "
                 "inlet), no line crossing them. Spiral: the same regions wound into turning arms. Stripes: scrolling parallel bands, or bands read from the profile inlet"},
        {"name": "split_axes", "type": "menu", "options": ["X", "Y", "XY"], "default": 2, "label": "Split",
         "hint": "Rect and Angle. X: one line (vertical in Rect, Angle 2's line in Angle). Y: one line "
                 "(horizontal in Rect, Angle 1's line in Angle). XY: both, four regions A, B, C, D. One "
                 "line always uses inputs A and B. The other modes ignore this"},
        {"name": "split_x", "type": "float", "min": 0.0, "max": 1.0, "default": 0.5, "label": "X",
         "widget": "numbox",
         "hint": "The pivot's horizontal position, 0 to 1 across. In Rect it is the X split; in Angle and "
                 "Ring both lines and the disc center follow it"},
        {"name": "split_y", "type": "float", "min": 0.0, "max": 1.0, "default": 0.5, "label": "Y",
         "widget": "numbox",
         "hint": "The pivot's vertical position, 0 to 1 down. In Rect it is the Y split"},
        {"name": "angle1", "type": "float", "min": 0.0, "max": 360.0, "default": 0.0, "label": "Angle 1",
         "hint": "Stripes: their direction. Angle: the second line's angle in degrees on screen (0 horizontal). Used by Split Y and XY"},
        {"name": "angle2", "type": "float", "min": 0.0, "max": 360.0, "default": 270.0, "label": "Angle 2",
         "hint": "Angle: the first line's angle in degrees on screen. Used by Split X and XY. At the 0/270 "
                 "defaults Angle reproduces Rect exactly, labels included"},
        {"name": "ring_r", "type": "float", "min": 0.0, "max": 1.0, "default": 0.5, "label": "Radius",
         "widget": "numbox",
         "hint": "Ring and Spiral: the radius one profile width covers (the pattern repeats beyond it); with "
                 "no profile, the outermost even ring. 0.5 is half the frame height"},
        {"name": "rings", "type": "int", "min": 1, "max": 24, "default": 1, "label": "Rings",
         "widget": "numbox",
         "hint": "Stripes (labelled Bands): stripes per frame height, with no profile. Spiral: how tightly the bands pack. Ring, with nothing on the profile inlet: that many even rings inside Radius, A at "
                 "the center, cycling A, B, C, D outward, with one more region beyond. Ignored when a "
                 "profile is connected"},
        {"name": "arms", "type": "int", "min": -8, "max": 8, "default": 1, "label": "Arms",
         "widget": "numbox",
         "hint": "Spiral only: how far it winds. Each arm carries every connected picture once; negative winds the "
                 "other way, 0 gives circles"},
        {"name": "speed", "type": "float", "min": -2.0, "max": 2.0, "default": 0.25, "label": "Speed",
         "widget": "numbox", "pix_wire": False,
         "hint": "Spiral: turns per second, positive clockwise. Stripes: stripes per second. 0 holds still"},
        {"name": "feather_px", "type": "float", "min": 0.0, "max": 100.0, "default": 1.0, "label": "Feather",
         "widget": "numbox",
         "hint": "Boundary softness in pixels at 1080p (scaled with the render height). The default 1 px "
                 "keeps angled cuts from aliasing; 0 is a hard cut"},
        {"name": "gap_px", "type": "float", "min": 0.0, "max": 100.0, "default": 0.0, "label": "Gap",
         "widget": "numbox",
         "hint": "A divider drawn along every active boundary, this many pixels at 1080p on each side of it. "
                 "Black unless gap_r, gap_g, gap_b are sent. 0 draws nothing"},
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
                 "is remapped to fill its own region, a multi-viewport. In the other modes Fit does "
                 "nothing (a wedge has no natural rectangle)"},
        {"name": "bypass", "type": "bypass"},

        # Driven by vs_inState (1 = inlet connected) and by the bypass jsui
        {"name": "src_a",       "type": "internal"},
        {"name": "src_b",       "type": "internal"},
        {"name": "src_c",       "type": "internal"},
        {"name": "src_d",       "type": "internal"},
        {"name": "src_p",       "type": "internal"},
        # Driven by the clock below (speed, integrated)
        {"name": "spin",        "type": "internal"},
        {"name": "bypass_gate", "type": "internal"},
        # Driven by the render size (render_dim)
        {"name": "render_w",    "type": "internal"},
        {"name": "render_h",    "type": "internal"},
    ],
}

# BEGIN overrides (build/capture.py rewrites only this block)
# Menus on top, then dials, then number boxes (Matt, 2026-12-19).
patcher["overrides"] = {
    "split_mode.ctl": {"presentation_rect": [6.0, 40.0, 56.0, 15.0]},
    "split_mode.label": {"presentation_rect": [9.0, 22.0, 50.0, 18.0]},
    "split_axes.ctl": {"presentation_rect": [67.0, 40.0, 56.0, 15.0]},
    "split_axes.label": {"presentation_rect": [70.0, 22.0, 50.0, 18.0]},
    "fit_mode.ctl": {"presentation_rect": [128.0, 40.0, 56.0, 15.0]},
    "fit_mode.label": {"presentation_rect": [131.0, 22.0, 50.0, 18.0]},
    "arms.ctl": {"presentation_rect": [133.0, 140.0, 34.0, 15.0]},
    "arms.label": {"presentation_rect": [125.0, 122.0, 50.0, 18.0]},
    "speed.ctl": {"presentation_rect": [133.0, 176.0, 34.0, 15.0]},
    "speed.label": {"presentation_rect": [125.0, 158.0, 50.0, 18.0]},
    "split_x.ctl": {"presentation_rect": [98.0, 96.0, 34.0, 15.0]},
    "split_x.label": {"presentation_rect": [90.0, 78.0, 50.0, 18.0]},
    "split_y.ctl": {"presentation_rect": [138.0, 96.0, 34.0, 15.0]},
    "split_y.label": {"presentation_rect": [130.0, 78.0, 50.0, 18.0]},
    "ring_r.ctl": {"presentation_rect": [10.0, 247.0, 34.0, 15.0]},
    "ring_r.label": {"presentation_rect": [2.0, 214.0, 50.0, 18.0]},
    "angle1.ctl": {"presentation_rect": [21.5, 148.0, 27.0, 43.0]},
    "angle1.label": {"presentation_rect": [10.0, 130.0, 50.0, 18.0]},
    "angle2.ctl": {"presentation_rect": [81.5, 148.0, 27.0, 43.0]},
    "angle2.label": {"presentation_rect": [70.0, 130.0, 50.0, 18.0]},
    "rings.ctl": {"presentation_rect": [55.0, 247.0, 34.0, 15.0]},
    "rings.label": {"presentation_rect": [47.0, 214.0, 50.0, 18.0]},
    "feather_px.ctl": {"presentation_rect": [100.0, 247.0, 34.0, 15.0]},
    "feather_px.label": {"presentation_rect": [92.0, 214.0, 50.0, 18.0]},
    "gap_px.ctl": {"presentation_rect": [145.0, 247.0, 34.0, 15.0]},
    "gap_px.label": {"presentation_rect": [137.0, 214.0, 50.0, 18.0]},
}
# END overrides

# The pivot pad: Vsynth's vsc_center_ctrl (drag to place, double-click to recenter), as f_vf_vortex_multi uses.
# It emits `center x y` with y flipped against its inlet, so the value fed back in is 1 - Y. The two gates stop the
# pad and the number boxes from echoing each other (and from rounding X / Y to the pad's 127 steps).
def _obj(i, text, nin, nout, x, y):
    return {"box": {"id": "obj-pad-%d" % i, "maxclass": "newobj", "text": text, "numinlets": nin,
                    "numoutlets": nout, "outlettype": [""] * nout, "patching_rect": [x, y, 90.0, 22.0]}}


def _wire(src, so, dst, di):
    ref = lambda v: "obj-pad-%d" % v if isinstance(v, int) else v
    return {"patchline": {"source": [ref(src), so], "destination": [ref(dst), di]}}


def _widget(name):
    names = [q["name"] for q in patcher["params"] if q["type"] not in ("bypass", "internal")]
    return "obj-%d" % (20 + 3 * names.index(name))       # the builder's control ids, as in f_fn


patcher["raw_boxes"] = [
    {"box": {"id": "obj-pad-0", "maxclass": "bpatcher", "name": "vsc_center_ctrl.maxpat", "numinlets": 1,
             "numoutlets": 1, "outlettype": [""], "bgmode": 0, "border": 0, "clickthrough": 0, "lockeddragscroll": 0,
             "offset": [0.0, 0.0], "viewvisibility": 1, "varname": "center_pad",
             "patching_rect": [700.0, 40.0, 60.0, 60.0], "presentation": 1,
             "presentation_rect": [17.0, 62.0, 60.0, 60.0]}},
    # pad -> X / Y
    _obj(1, "gate 1 1", 2, 1, 700.0, 110.0),
    _obj(2, "route center", 2, 2, 700.0, 140.0),
    _obj(3, "t b l b", 1, 3, 700.0, 170.0),
    _obj(4, "unpack f f", 1, 2, 700.0, 230.0),
    _obj(5, "t 0", 1, 1, 860.0, 200.0),
    _obj(6, "t 1", 1, 1, 760.0, 200.0),
    # X / Y -> pad
    _obj(7, "!- 1.", 2, 1, 920.0, 40.0),
    _obj(8, "pak 0.5 0.5", 2, 1, 860.0, 70.0),
    _obj(9, "gate 1 1", 2, 1, 860.0, 110.0),
    _obj(10, "t b l b", 1, 3, 860.0, 140.0),
    _obj(11, "t 0", 1, 1, 1020.0, 170.0),
    _obj(12, "t 1", 1, 1, 960.0, 170.0),
]
patcher["raw_lines"] = [
    _wire(0, 0, 1, 1), _wire(1, 0, 2, 0), _wire(2, 0, 3, 0),
    _wire(3, 2, 5, 0), _wire(5, 0, 9, 0),                     # first: close the X/Y -> pad gate
    _wire(3, 1, 4, 0),                                        # then set the boxes
    _wire(4, 0, _widget("split_x"), 0), _wire(4, 1, _widget("split_y"), 0),
    _wire(3, 0, 6, 0), _wire(6, 0, 9, 0),                     # last: reopen
    _wire(_widget("split_x"), 0, 8, 0), _wire(_widget("split_y"), 0, 7, 0), _wire(7, 0, 8, 1),
    _wire(8, 0, 9, 1), _wire(9, 0, 10, 0),
    _wire(10, 2, 11, 0), _wire(11, 0, 1, 0),                  # first: close the pad -> X/Y gate
    _wire(10, 1, 0, 0),
    _wire(10, 0, 12, 0), _wire(12, 0, 1, 0),
]

# Only the controls the Mode uses are shown (Matt, 2026-12-19); the rest of each row stays where it is. The Mode
# menu drives `script show / hide` on each control and its label; f_dial_glyphs.js skips a hidden control's glyph.
_MODE_CONTROLS = {"split_axes": (0, 1), "fit_mode": (0,), "angle1": (1, 4), "angle2": (1,), "ring_r": (2, 3), "rings": (2, 3, 4),
                  "arms": (3,), "speed": (3, 4)}


# The layout per mode: the pad and X / Y never move. Only Angle has the dial row (below the pad), so Rect and Ring
# pull the number boxes up by 84 px, packed left (Ring's four across). The static overrides are Angle's rows with
# Ring's columns, so nothing overlaps in the built patcher; a loadbang re-sends the Mode to lay it out.
_NUM_COLUMNS = {0: {"feather_px": 35, "gap_px": 95}, 1: {"feather_px": 35, "gap_px": 95},
                2: {"ring_r": 27, "rings": 72, "feather_px": 117, "gap_px": 162},
                3: {"arms": 27, "speed": 72, "rings": 117, "ring_r": 162, "feather_px": 27, "gap_px": 72},
                4: {"rings": 27, "speed": 72, "feather_px": 117, "gap_px": 162}}
_SECOND_ROW = {3: ("feather_px", "gap_px")}           # Spiral has six boxes: these two sit 58 px lower


def _place(box, x, y, w, h):
    return "script sendbox %s presentation_rect %g %g %g %g" % (box, x, y, w, h)


def _label(name, c, y):
    return _place("lbl_" + name, min(max(c - 25, 0), 140), y, 50, 18)


def _visibility(mode):
    cmds = ["script %s %s" % ("show" if mode in modes else "hide", box)
            for name, modes in _MODE_CONTROLS.items() for box in (name, "lbl_" + name)]
    cmds += ["script %s glyphs_1" % ("show" if mode in (2, 3) else "hide")]
    up = 0 if mode in (1, 4) else 84                  # the dial row is in use
    cmds += ["script send lbl_rings set %s" % ("Bands" if mode == 4 else "Rings")]
    low = {name: 58 if name in _SECOND_ROW.get(mode, ()) else 0 for name in _NUM_COLUMNS[mode]}
    for name, c in _NUM_COLUMNS[mode].items():
        y = low[name] - up
        cmds += [_place(name, c - 17, 247 + y, 34, 15), _label(name, c, 214 + y)]
    for strip, name in (("glyphs_1", "ring_r"), ("glyphs_2", "feather_px"), ("glyphs_3", "gap_px")):
        c = _NUM_COLUMNS[mode].get(name)
        if c is not None:
            cmds += [_place(strip, c - 17, 232 - up + low[name], 34, 12)]
    return {"box": {"id": "obj-vis-%d" % mode, "maxclass": "message", "text": ", ".join(cmds), "numinlets": 2,
                    "numoutlets": 1, "outlettype": [""], "patching_rect": [700.0, 320.0 + mode * 30.0, 300.0, 22.0]}}


patcher["raw_boxes"] += [
    {"box": {"id": "obj-vis-sel", "maxclass": "newobj", "text": "sel 0 1 2 3 4", "numinlets": 1, "numoutlets": 6,
             "outlettype": ["bang", "bang", "bang", "bang", "bang", ""], "patching_rect": [700.0, 290.0, 70.0, 22.0]}},
    {"box": {"id": "obj-vis-this", "maxclass": "newobj", "text": "thispatcher", "numinlets": 1, "numoutlets": 2,
             "outlettype": ["", ""], "patching_rect": [700.0, 420.0, 70.0, 22.0]}},
    _visibility(0), _visibility(1), _visibility(2), _visibility(3), _visibility(4),
]
patcher["raw_boxes"] += [
    {"box": {"id": "obj-vis-load", "maxclass": "newobj", "text": "loadbang", "numinlets": 1, "numoutlets": 1,
             "outlettype": ["bang"], "patching_rect": [700.0, 230.0, 60.0, 22.0]}},
    {"box": {"id": "obj-vis-defer", "maxclass": "newobj", "text": "deferlow", "numinlets": 1, "numoutlets": 1,
             "outlettype": [""], "patching_rect": [700.0, 260.0, 60.0, 22.0]}},
]
patcher["raw_lines"] += [_wire("obj-vis-load", 0, "obj-vis-defer", 0),
                         _wire("obj-vis-defer", 0, _widget("split_mode"), 0)]
patcher["raw_lines"] += [_wire(_widget("split_mode"), 0, "obj-vis-sel", 0)]
patcher["raw_lines"] += [_wire("obj-vis-sel", m, "obj-vis-%d" % m, 0) for m in range(5)]
patcher["raw_lines"] += [_wire("obj-vis-%d" % m, 0, "obj-vis-this", 0) for m in range(5)]

# The Spiral clock, as f_ca's: vs_newTime runs at speed / 1048576 cycles a second, so its phase times 1048576 is the
# turns made so far (negative speeds count down).
def _clock(i, text, nin, nout, x, y):
    return {"box": {"id": "obj-clk-%d" % i, "maxclass": "newobj", "text": text, "numinlets": nin,
                    "numoutlets": nout, "outlettype": [""] * nout, "patching_rect": [x, y, 150.0, 22.0]}}


patcher["raw_boxes"] += [
    _clock(1, "loadbang", 1, 1, 1040.0, 40.0),
    _clock(2, "1", 2, 1, 1040.0, 70.0),
    _clock(3, "/ 1048576.", 2, 1, 1130.0, 70.0),
    _clock(4, "vs_newTime", 3, 1, 1040.0, 110.0),
    _clock(5, "zl slice 1", 2, 2, 1040.0, 140.0),
    _clock(6, "expr $f1 * 1048576.", 1, 1, 1040.0, 170.0),
    _clock(7, "prepend param spin", 1, 1, 1040.0, 200.0),
]
patcher["raw_lines"] += [
    _wire("obj-clk-1", 0, "obj-clk-2", 0),
    _wire("obj-clk-2", 0, "obj-clk-4", 0), _wire("obj-clk-2", 0, "obj-clk-4", 1),
    _wire(_widget("speed"), 0, "obj-clk-3", 0), _wire("obj-clk-3", 0, "obj-clk-4", 2),
    _wire("obj-clk-4", 0, "obj-clk-5", 0), _wire("obj-clk-5", 1, "obj-clk-6", 0),
    _wire("obj-clk-6", 0, "obj-clk-7", 0), _wire("obj-clk-7", 0, "obj-5", 0),       # obj-5: the pix
]

# Panel glyphs (ideas/ui_design_concepts.md "Panel visuals"): below a dial, above a number box
patcher["glyph_strips"] = [
    {"y": 194.0, "glyphs": [("angle1", "hatch_angle", 21.0), ("angle2", "hatch_angle", 81.0)]},
    {"y": 232.0, "x": 10.0, "w": 34.0, "glyphs": [("ring_r", "ring_radius", 13.0)]},
    {"y": 232.0, "x": 100.0, "w": 34.0, "glyphs": [("feather_px", "soft_edge", 103.0)]},
    {"y": 232.0, "x": 145.0, "w": 34.0, "glyphs": [("gap_px", "gap_split", 148.0)]},
]

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here. Three even columns: the XY pad with
# X / Y beside it, the two angles, then the ring / spiral settings and the edge settings.
patcher["arrange"] = {
    "cols": 3,
    "pitch": 62,
    "menus": ["split_mode", "split_axes", "fit_mode"],
    "align_menus": True,
    "pad": "center_pad",
    "rows": [["center_pad", "split_x", "split_y"],
             ["angle1", "angle2"],
             ["ring_r", "rings", "arms"],
             ["speed", "feather_px", "gap_px"]],
    "glyphs": {"split_x": "pos_x", "split_y": "pos_y", "rings": "rings", "arms": "arms", "speed": "signed_rate"},
}
