#!/usr/bin/env python3
"""
build_patcher.py — generates f_ Vsynth bpatcher .maxpat JSON from a definition file.

Usage:
    python3 build/build_patcher.py src/f_stipple/definition.py

See build/spec.md for definition file schema.
"""

import copy
import json
import re
import sys
import importlib.util
from pathlib import Path

import layout as edit_layout   # edit-view (patching_rect) layout pass -- .specify/build_layout/
from skin import apply_skin    # one look for toggles and buttons -- .specify/ui_layout/
from arrange import arrange    # "arrange": a panel laid out by rows -- .specify/ui_layout/

# ---------------------------------------------------------------------------
# Styling constants
# ---------------------------------------------------------------------------
FONT        = "Ableton Sans Light"
FONT_TITLE  = 12.0
FONT_LABEL  = 9.5
DIAL_COLOR  = [0.8, 0.8, 0.8, 1.0]
BG_COLOR    = [0.0, 0.0, 0.0, 1.0]
BORDER_COLOR = [0.0, 0.03529411765, 0.2274509804, 1.0]

# Signal type label colors (used in header next to title)
SIGNAL_TYPE_COLORS = {
    "\u2207":  [ 0.350, 0.750, 0.950, 1.000 ],   # vecfield (the label says  \u2207 in / \u2207 out / \u2207 in/out); advect's cyan
    "T_":       [ 0.850, 0.550, 0.200, 1.000 ],   # f_tf_ family (tensor), distinct from vecfield
}
OBJ_SIGNAL_TYPE = "obj-8"  # reserved ID for signal type label
SIGNAL_FONT_SIZE = 11.0    # the title-bar type label (module titles are FONT_TITLE, 12)
SIGNAL_W   = 70.0          # label box width; the text is right-justified inside it
SIGNAL_GAP = 4.0           # space between the label's right edge and the bypass button
SIGNAL_Y   = 0.9           # puts an 11 pt label on the baseline of the 12 pt title (which sits at y = 0)
# The type dots (2026-10-17; columns 2026-11-22): a grid left of the module name, top row = the types of the module's
# inlets, bottom row = the types of its outlets.  Each side lists its distinct types (texture, vecfield, tensor, in
# that order), one dot per type, colored by type; column k holds the k-th type of each side, so a module whose
# inlets are textures and whose outlet is a vecfield shows ONE column: gray over cyan.  A side with fewer types than
# the other leaves its slot empty (nothing drawn), and there are as many columns as the longer side needs
# (dot_columns()); the module name moves up against the last one.  Types come from per-port tags in the definition
# (port_types()).
PORT_TYPES = ("texture", "vec", "tensor")          # column order
TITLE_GAP  = 1.5           # between the last dot column and the module name
TITLE_W    = 92.0
DOT_SIZE   = 5.0
DOT_GAP    = 2.0           # between the in row and the out row
DOT_COL_GAP = 1.5          # between columns
DOT_X      = 4.0
DOT_Y0     = 5.0           # first dot's top below the title box's top (the 12 px bypass-button band: y 5..17)
DOT_COLORS = {"texture": [0.28, 0.28, 0.28, 1.0],   # dim gray (Matt, 2026-11-22)
              "vec":     [0.350, 0.750, 0.950, 1.000],   # = SIGNAL_TYPE_COLORS["\u2207"]
              "tensor":  [0.850, 0.550, 0.200, 1.000]}   # = SIGNAL_TYPE_COLORS["T_"]
DOT_KIND   = {"texture": "texture", "vec": "vecfield", "tensor": "tensor"}
BORDER_BY_TYPE = False     # True colors the frame border by type too (tried 2026-10-17, replaced by the dots)

# ---------------------------------------------------------------------------
# Object ID scheme (deterministic)
# ---------------------------------------------------------------------------
OBJ_INLET       = "obj-1"
OBJ_OUTLET      = "obj-2"
OBJ_ROUTEPASS   = "obj-3"
OBJ_ROUTE       = "obj-4"
OBJ_PIX         = "obj-5"
OBJ_AUTOPATTR   = "obj-6"
OBJ_PANEL       = "obj-9"
OBJ_TITLE       = "obj-10"
OBJ_LOADBANG    = "obj-11"
OBJ_GETATTR     = "obj-12"
OBJ_THISPATCHER = "obj-13"
OBJ_ZLSLICE     = "obj-14"
OBJ_PRETAM      = "obj-15"
OBJ_MODULESIZE  = "obj-16"
# Dual-mode only:
OBJ_INSTATE     = "obj-17"
OBJ_SRCMODE_PRE = "obj-18"
# Header toggles (on/off params in the title bar) — fixed IDs; the first keeps the ids every module already has
def header_toggle_id(k):
    return "obj-19a" if k == 0 else f"obj-19a-{k}"

def header_toggle_pre_id(k):
    return "obj-19c" if k == 0 else f"obj-19c-{k}"

# Panel toggle (front/back panel switch) — fixed IDs, added 2026-07-15
OBJ_PANEL_TOGGLE    = "obj-19d"
OBJ_PANEL_TOGGLE_JS = "obj-19e"
# Type dots (2026-10-17) — fixed IDs
# one id per (side, column): 19f in/col 0, 19g out/col 0, 19h in/col 1, 19i out/col 1, 19j in/col 2, 19k out/col 2
OBJ_DOT = {(sd, k): f"obj-19{c}" for (k, sd), c in
           zip(((k, sd) for k in range(len(PORT_TYPES)) for sd in ("in", "out")), "fghijk")}

# mod_inlets "tag" (2026-11-01): the `route <tags>` that strips the tag off a named modulation texture
# arriving on the main inlet (ideas/named_mod_textures.md).  One per module, fed by the scalar route's
# reject outlet.  Id is fixed so tests and overrides can name it.
TAG_DEMUX   = "obj-4a"
# bypass IDs are dynamic — computed from n_ui_params in build()
UI_PARAM_BASE   = 20

def param_obj_id(n):
    return f"obj-{UI_PARAM_BASE + n * 3 + 0}"

def param_pre_id(n):
    return f"obj-{UI_PARAM_BASE + n * 3 + 1}"

def param_label_id(n):
    return f"obj-{UI_PARAM_BASE + n * 3 + 2}"

def bypass_jsui_id(n_ui_params):
    return f"obj-{UI_PARAM_BASE + n_ui_params * 3 + 0}"

def bypass_pre_id(n_ui_params):
    return f"obj-{UI_PARAM_BASE + n_ui_params * 3 + 1}"

# Range tier objects occupy obj-300+ to avoid all collisions
# Each param with range_tiers gets: 1 menu + 1 sel + N message boxes
# Allocation: obj-{300 + n*10 + 0} = menu, obj-{300 + n*10 + 1} = sel,
#             obj-{300 + n*10 + 2..} = messages (one per tier)
def range_menu_id(n):    return f"obj-{300 + n * 10 + 0}"
def range_sel_id(n):     return f"obj-{300 + n * 10 + 1}"
def range_msg_id(n, t):  return f"obj-{300 + n * 10 + 2 + t}"


# ---------------------------------------------------------------------------
# Box builders
# ---------------------------------------------------------------------------

def box(id, **kwargs):
    return {"box": {"id": id, **kwargs}}

def inlet_box(comment="texture / control"):
    return box(OBJ_INLET,
        maxclass="inlet", comment=comment, index=0,
        numinlets=0, numoutlets=1, outlettype=[""],
        patching_rect=[30.0, 30.0, 30.0, 30.0])

def outlet_box():
    """Single default outlet — used when definition has no 'outlets' key."""
    return box(OBJ_OUTLET,
        maxclass="outlet", comment="texture", index=0,
        numinlets=1, numoutlets=0,
        patching_rect=[30.0, 500.0, 30.0, 30.0])

def outlet_obj_id(i):
    """Outlet object ID for outlet index i. i=0 → obj-2 (primary), i>0 → obj-200+i."""
    return OBJ_OUTLET if i == 0 else f"obj-{200 + i}"

def outlet_boxes(outlets):
    """Generate outlet boxes for a list of outlet dicts: [{comment, color?}, ...]"""
    boxes = []
    for i, o in enumerate(outlets):
        obj_id = outlet_obj_id(i)
        kwargs = dict(
            maxclass="outlet", comment=o.get("comment", "texture out"), index=0,
            numinlets=1, numoutlets=0,
            patching_rect=[30.0 + i * 70.0, 500.0, 30.0, 30.0])
        if o.get("color"):
            kwargs["tricolor"] = o["color"]
        if o.get("hint"):
            kwargs["hint"] = o["hint"]
        boxes.append(box(obj_id, **kwargs))
    return boxes

def routepass_box():
    return box(OBJ_ROUTEPASS,
        maxclass="newobj",
        numinlets=3, numoutlets=3, outlettype=["", "", ""],
        patching_rect=[200.0, 90.0, 215.0, 22.0],
        text="routepass jit_gl_texture jit_matrix")

def route_token(p):
    """The message name a param answers to on the control inlet: its `route_name` if it has one,
    else its `name`.  f_vf_advect's `mix_pct` numbox answers to `mix` (route_name), as it ships."""
    return p.get("route_name", p["name"])


def route_box(ui_params, route_bypass=False, reject=False):
    # route_bypass: `bypass` is the first route token, so a `bypass 0/1` message reaches the bypass
    # jsui (build() wires route outlet 0 to it) and every param outlet is one higher.
    names = " ".join((["bypass"] if route_bypass else []) + [route_token(p) for p in ui_params])
    n = len(ui_params) + (1 if route_bypass else 0) + (1 if reject else 0)   # reject: the unmatched outlet
    return box(OBJ_ROUTE,
        maxclass="newobj",
        numinlets=1, numoutlets=n, outlettype=[""] * n,
        patching_rect=[200.0, 130.0, max(150.0, len(names) * 7.0), 22.0],
        text=f"route {names}")

def autopattr_box(prefix, varname=None):
    return box(OBJ_AUTOPATTR,
        maxclass="newobj",
        numinlets=1, numoutlets=4, outlettype=["", "", "", ""],
        patching_rect=[500.0, 500.0, 56.0, 22.0],
        text="autopattr",
        varname=varname or f"{prefix}_autopattr")

def bypass_jsui_box(obj_id, object_name, pw, saved=None):
    extra = {"saved_attribute_attributes": copy.deepcopy(saved)} if saved else {}
    return box(obj_id,
        maxclass="jsui",
        filename="bypass_toggle.js",
        hint="Bypass",
        numinlets=1, numoutlets=1, outlettype=[""],
        presentation=1,
        patching_rect=[pw - 22.0, 5.0, 18.0, 12.0],
        presentation_rect=[pw - 22.0, 5.0, 18.0, 12.0],
        valuepopuplabel=1,
        varname="bypass", **extra)

def bypass_attrui_box(obj_id):
    return box(obj_id,
        maxclass="attrui",
        attr="bypass",
        numinlets=1, numoutlets=1, outlettype=[""],
        patching_rect=[400.0, 60.0, 131.0, 22.0],
        style="")

def border_color_for(signal_type):
    """The frame's border color: the color of the module's type mark when the title-bar label carries exactly
    one kind (\u2207 = vecfield, T_ = tensor), else the standard dark blue (no label; or both kinds, the bridge
    f_tf_axisflow, which is left on the standard border for now).  2026-10-17."""
    if not BORDER_BY_TYPE:
        return list(BORDER_COLOR)
    marks = [m for m in SIGNAL_TYPE_COLORS if signal_type and m in signal_type]
    return list(SIGNAL_TYPE_COLORS[marks[0]]) if len(marks) == 1 else list(BORDER_COLOR)

def panel_box(pw, ph, border_color=None):
    return box(OBJ_PANEL,
        maxclass="panel",
        angle=270.0, background=1,
        bgcolor=BG_COLOR,
        border=1, bordercolor=border_color if border_color else BORDER_COLOR,
        mode=0,
        numinlets=1, numoutlets=0,
        patching_rect=[20.0, 20.0, pw, ph],
        presentation=1,
        presentation_rect=[0.0, 0.0, pw, ph],
        proportion=0.5)

def title_box(title, x):
    return box(OBJ_TITLE,
        maxclass="comment",
        fontname=FONT, fontsize=FONT_TITLE,
        numinlets=1, numoutlets=0,
        patching_rect=[20.0, 20.0, 80.0, 21.0],
        presentation=1,
        presentation_rect=[x, 0.0, TITLE_W, 21.0],
        text=title)

def signal_type_box(signal_type, button_x):
    """The type label in the title bar: 11 pt, right-justified, ending SIGNAL_GAP left of the bypass button
    (button_x = the button's left edge: pw - 22 by default, or wherever the definition's overrides put it)."""
    # Color is keyed on the first word, i.e. the first type mark: "\u2207 in" and "\u2207 out" are the
    # vecfield color, "T_ in" the tensor color, and "T_ in \u2207 out" is tensor-colored (direction
    # and the second mark are free text; 2026-09-24, marks instead of words 2026-10-17).
    color = SIGNAL_TYPE_COLORS.get(signal_type.split()[0], [0.6, 0.6, 0.6, 1.0])
    right = button_x - SIGNAL_GAP
    return box(OBJ_SIGNAL_TYPE,
        maxclass="comment",
        fontname=FONT, fontsize=SIGNAL_FONT_SIZE,
        textcolor=color,
        textjustification=2,
        numinlets=1, numoutlets=0,
        patching_rect=[20.0, 20.0, 60.0, 21.0],
        presentation=1,
        presentation_rect=[right - SIGNAL_W, SIGNAL_Y, SIGNAL_W, 21.0],
        text=signal_type)

def port_types(defn):
    """(in_types, out_types): the sets of PORT_TYPES present on each side, from per-port tags in the definition.
    Tags: `"type": "texture" | "vec" | "tensor"` on an entry of `mod_inlets` or `outlets`, and `"in_type"` for the
    main inlet.  Untagged ports are textures.  The main inlet is a texture for processor/dual/utility modules, and
    absent for a source (its main inlet carries control messages only) unless `in_type` says otherwise, and under
    `driving_inlet` it is mod_inlets[0], tagged like any other mod inlet.  Audio
    modules have no dots."""
    arch = str(defn.get("archetype", "processor"))
    if arch.startswith("audio_"):
        return set(), set()
    main = defn.get("in_type", None if arch == "source" else "texture")
    mods = list(defn.get("mod_inlets", []))
    if defn.get("driving_inlet") and mods:
        main = None                       # mod_inlets[0] IS the main inlet: its own tag counts, not a second texture
    ins = {main} if main else set()
    ins |= {m.get("type", "texture") for m in mods}
    outs = {o.get("type", "texture") for o in defn.get("outlets", [])} or {"texture"}
    bad = (ins | outs) - set(PORT_TYPES)
    if bad:
        raise ValueError(f"unknown port type {sorted(bad)}: use one of {PORT_TYPES}")
    return ins, outs

def side_types(types):
    """One side's distinct port types, in PORT_TYPES order."""
    return [t for t in PORT_TYPES if t in types]

def dot_columns(defn):
    """How many dot columns the module needs: the longer of its two sides' distinct-type lists (0 when none)."""
    ins, outs = port_types(defn)
    return max(len(ins), len(outs))

def title_x(defn):
    """Where the module name starts: just right of the last dot column (one column's worth for a module with none)."""
    n = max(1, dot_columns(defn))
    return DOT_X + n * DOT_SIZE + (n - 1) * DOT_COL_GAP + TITLE_GAP

def dot_boxes(defn, title_y):
    """The dots: for each side, the k-th distinct type of that side as a round panel in column k."""
    ins, outs = port_types(defn)
    boxes = []
    for side, types in (("in", ins), ("out", outs)):
        for k, t in enumerate(side_types(types)):
            x = DOT_X + k * (DOT_SIZE + DOT_COL_GAP)
            y = title_y + DOT_Y0 + (DOT_SIZE + DOT_GAP if side == "out" else 0.0)
            boxes.append(box(OBJ_DOT[(side, k)],
                maxclass="panel",
                background=0,           # foreground layer: background panels are drawn UNDER the frame panel
                bgcolor=list(DOT_COLORS[t]),
                border=0,
                mode=0,
                hint=("Takes " if side == "in" else "Outputs ") + DOT_KIND[t],
                numinlets=1, numoutlets=0,
                patching_rect=[20.0, 20.0, DOT_SIZE, DOT_SIZE],
                presentation=1,
                presentation_rect=[x, y, DOT_SIZE, DOT_SIZE],
                rounded=6))             # all dots are round: shapes were tried and read as noise (Matt, 2026-10-17)
    return boxes

def panel_toggle_boxes(panel_toggle, pw):
    """
    Generate the front/back panel-switch toggle button + its wired js
    object. Added 2026-07-15, generalized from f_lens's hand-built
    panel_toggle/lens_toggle.js mechanism. The actual per-module toggle
    JS *file* is written separately (see write_panel_toggle_js) — this
    function only returns the two patcher boxes.

    panel_toggle: {
        "front": [param_name, ...], "back": [param_name, ...],
        "front_label": str (shown when back panel active, default "front"),
        "back_label": str (shown when front panel active, default "back"),
        "js_filename": str (default "<prefix>_toggle.js", set by caller),
    }
    """
    front_label = panel_toggle.get("front_label", "front")
    back_label  = panel_toggle.get("back_label", "back")
    js_filename = panel_toggle["js_filename"]
    toggle = box(OBJ_PANEL_TOGGLE,
        maxclass="live.text",
        fontname=FONT,
        numinlets=1, numoutlets=2, outlettype=["", ""],
        parameter_enable=1,
        patching_rect=[700.0, 30.0, 36.0, 14.0],
        presentation=1,
        presentation_rect=[pw - 58.0, 3.125, 36.0, 15.75],
        rounded=4.0,
        saved_attribute_attributes={
            "valueof": {
                "parameter_enum":            [front_label, back_label],
                "parameter_initial":         [0.0],
                "parameter_initial_enable":  1,
                "parameter_linknames":       1,
                "parameter_longname":        "panel_toggle",
                "parameter_mmax":            1,
                "parameter_modmode":         0,
                "parameter_shortname":       "panel_toggle",
                "parameter_speedlim":        0.0,
                "parameter_type":            2,
            }
        },
        text=front_label,
        texton=back_label,
        varname="panel_toggle")
    js = box(OBJ_PANEL_TOGGLE_JS,
        maxclass="newobj", numinlets=1, numoutlets=1, outlettype=[""],
        patching_rect=[700.0, 62.0, 130.0, 22.0],
        saved_object_attributes={"filename": js_filename, "parameter_enable": 0},
        text=f"js {js_filename}")
    return [toggle, js]

def panel_toggle_js_content(front_params, back_params, front_extra=(), back_extra=()):
    """
    Generate the per-module toggle JS file content — same sendbox
    mechanism as the original hand-built lens_toggle.js, parameterized
    by the front/back varname lists instead of hardcoded. front_params/
    back_params are param-name lists; each name's dial/numbox/menu AND
    its label (varname f"lbl_{name}", per label_box's 2026-07-15 varname
    fix) both get toggled together.
    """
    def obj_list(names):
        items = []
        for n in names:
            items.append(n)
            items.append(f"lbl_{n}")
        return items

    front_objs = obj_list(front_params) + list(front_extra)     # extras have no label (glyph strips)
    back_objs  = obj_list(back_params) + list(back_extra)
    front_js = ", ".join(f'"{o}"' for o in front_objs)
    back_js  = ", ".join(f'"{o}"' for o in back_objs)
    return f"""// Auto-generated by build_patcher.py from a "panel_toggle" definition —
// do not hand-edit; regenerate from definition.py instead.
// Receives 0 (front panel) or 1 (back panel).
// Scripts presentation visibility via thispatcher script sendbox.

var FRONT_OBJS = [{front_js}];

var BACK_OBJS = [{back_js}];

function loadbang()   {{ setpanel(0); }}
function msg_int(v)   {{ setpanel(v); }}
function msg_float(v) {{ setpanel(Math.round(v)); }}

function setpanel(show_back) {{
    var i;
    for (i = 0; i < FRONT_OBJS.length; i++) {{
        outlet(0, "script", "sendbox", FRONT_OBJS[i], "hidden", show_back ? 1 : 0);
    }}
    for (i = 0; i < BACK_OBJS.length; i++) {{
        outlet(0, "script", "sendbox", BACK_OBJS[i], "hidden", show_back ? 0 : 1);
    }}
}}
"""

def modulesize_boxes():
    return [
        box(OBJ_LOADBANG,
            maxclass="newobj", numinlets=1, numoutlets=1, outlettype=[""],
            patching_rect=[600.0, 50.0, 60.0, 22.0], text="loadbang"),
        box(OBJ_GETATTR,
            maxclass="message", numinlets=2, numoutlets=1, outlettype=[""],
            patching_rect=[600.0, 80.0, 180.0, 22.0], text="getattr presentation_rect"),
        box(OBJ_THISPATCHER,
            maxclass="newobj", numinlets=1, numoutlets=4, outlettype=["","","",""],
            patching_rect=[600.0, 110.0, 80.0, 22.0], text="thispatcher"),
        box(OBJ_ZLSLICE,
            maxclass="newobj", numinlets=2, numoutlets=2, outlettype=["",""],
            patching_rect=[600.0, 140.0, 60.0, 22.0], text="zl slice 2"),
        box(OBJ_PRETAM,
            maxclass="newobj", numinlets=1, numoutlets=1, outlettype=[""],
            patching_rect=[600.0, 170.0, 80.0, 22.0], text="prepend tam"),
        box(OBJ_MODULESIZE,
            maxclass="newobj", numinlets=1, numoutlets=1, outlettype=[""],
            patching_rect=[600.0, 200.0, 100.0, 22.0],
            saved_object_attributes={"filename": "moduleSize.js", "parameter_enable": 0},
            text="js moduleSize.js"),
    ]

def instate_boxes(state_param="src_mode", with_pre=True):
    out = [
        box(OBJ_INSTATE,
            maxclass="newobj", numinlets=1, numoutlets=2, outlettype=["",""],
            patching_rect=[200.0, 60.0, 80.0, 22.0], text="vs_inState"),
    ]
    if with_pre:
        text = f"prepend param {state_param}"
        out.append(box(OBJ_SRCMODE_PRE,
            maxclass="newobj", numinlets=1, numoutlets=1, outlettype=[""],
            patching_rect=[350.0, 60.0, 145.0 if state_param == "src_mode" else len(text) * 6.6, 22.0],
            text=text))
    return out

def range_tier_boxes(n, p):
    """
    Generate menu + sel + message boxes for a param with range_tiers.
    n         — param index (for ID and presentation position)
    p         — param dict with 'range_tiers' key. Each tier entry is either:
                  - a plain number `upper` (unipolar, min assumed 0.) — original form
                  - a (lower, upper) 2-tuple/list (bipolar, explicit min) — added 2026-07-15
                for the aberration/distortion/transmission/ghost_spacing bipolar tier work.
    Returns list of box dicts.
    """
    tiers    = p["range_tiers"]
    n_tiers  = len(tiers)
    col      = n % 5
    dial_x   = 4.0 + col * 37.0

    def tier_bounds(t):
        """Normalize a tier entry to (lower, upper)."""
        if isinstance(t, (tuple, list)):
            return t[0], t[1]
        return 0.0, t

    def tier_label(t):
        """Menu display string for a tier entry."""
        if isinstance(t, (tuple, list)):
            lo, hi = t
            return f"{lo}..{hi}"
        return str(t)

    # Menu — presentation: triangle-only (16x15) positioned right of dial label
    menu_items = [tier_label(t) for t in tiers]
    menu = box(range_menu_id(n),
        maxclass="live.menu",
        fontname=FONT,
        fontsize=9.0,
        numinlets=1, numoutlets=3,
        outlettype=["", "", "float"],
        parameter_enable=1,
        patching_rect=[500.0 + n * 120.0, 200.0, 100.0, 15.0],
        presentation=1,
        presentation_rect=[dial_x + 22.5, 21.5, 16.0, 15.0],
        saved_attribute_attributes={
            "valueof": {
                "parameter_enum":     menu_items,
                "parameter_longname": f"range_{p['name']}",
                "parameter_shortname": f"range_{p['name']}",
                "parameter_type":     2,
            }
        })

    # sel object — one outlet per tier
    sel_args = " ".join(str(i) for i in range(n_tiers))
    sel = box(range_sel_id(n),
        maxclass="newobj",
        numinlets=1, numoutlets=n_tiers,
        outlettype=[""] * n_tiers,
        patching_rect=[500.0 + n * 120.0, 240.0, 60.0, 22.0],
        text=f"sel {sel_args}")

    # One _parameter_range message per tier
    msgs = []
    for t, tier in enumerate(tiers):
        lower, upper = tier_bounds(tier)
        # Both bounds the way Max writes a float in a message box (`_max_float_text`): a whole number
        # is "1." not "1.0".  (The builder used to write "1.0" for the upper bound and every bipolar
        # lower bound, which Max rewrites on load: f_lens and f_vf_vorticity both showed it as drift.)
        msgs.append(box(range_msg_id(n, t),
            maxclass="message",
            numinlets=2, numoutlets=1, outlettype=[""],
            patching_rect=[500.0 + n * 120.0 + t * 150.0, 280.0 + t * 30.0,
                           134.0, 22.0],
            text=f"_parameter_range {_max_float_text(lower)} {_max_float_text(upper)}"))

    return [menu, sel] + msgs


def _max_float_text(x):
    """A float as Max writes it in a message box: a whole number is "1." (not "1.0", "-1." not "-1.0",
    "0." not "0.0"); anything else is its shortest repr ("0.2", "1.5")."""
    x = float(x)
    return f"{int(x)}." if x == int(x) else repr(x)


def _hint_kw(p):
    """A control's `hint` keyword.  A param with no "hint" key gets hint "" (what the builder has
    always written, and what the shipped builder-made patchers contain).  `"hint": None` writes no
    hint key at all, for hand-made controls whose shipped patch has none (f_vf_advect's dials,
    f_stereo's toggle)."""
    h = p.get("hint", "")
    return {} if h is None else {"hint": h}


def _color_expression(p):
    """A dial's `activedialcolor` theme expression ("themecolor.live_record"), "" unless the param
    says otherwise.  The resolved RGB is a presentation property (overrides); this is the string Max
    saves beside it, which `build/capture.py` cannot carry (it lives in saved_attribute_attributes).
    `"color_expression": None` writes no `activedialcolor` entry at all (a dial Max saved without one)."""
    e = p.get("color_expression", "")
    if e is not None and not isinstance(e, str):
        raise ValueError(f"param '{p['name']}': color_expression must be a string or None, not {e!r}")
    return e or ""


def _dial_saved(p, saved):
    """`saved` without its activedialcolor entry when the param says `"color_expression": None`."""
    if "color_expression" in p and p["color_expression"] is None:
        saved = {k: v for k, v in saved.items() if k != "activedialcolor"}
    return saved


def _modmode(p):
    """A float/int param's `parameter_modmode`: 3 (relative modulation, the dial standard) unless
    the param says otherwise, e.g. `"modmode": 0` (none) for f_droste's integer-sensitive n_arms.
    Max's modes are 0-4; anything else is a typo, so it is loud."""
    m = p.get("modmode", 3)
    if isinstance(m, bool) or not isinstance(m, int) or not 0 <= m <= 4:
        raise ValueError(f"param '{p['name']}': modmode must be an integer 0-4, not {m!r}")
    return m


def dial_box(n, p, object_name):
    col = n % 5
    row = n // 5
    x = 4.0 + col * 37.0
    y = 38.0 + row * 62.0
    return box(param_obj_id(n),
        maxclass="live.dial",
        activedialcolor=DIAL_COLOR,
        fontname=FONT,
        **_hint_kw(p),
        numinlets=1, numoutlets=2, outlettype=["", "float"],
        param_connect=f"{object_name}::{p['name']}",
        parameter_enable=1,
        patching_rect=[50.0 + n * 50.0, 80.0, 27.0, 43.0],
        presentation=1,
        presentation_rect=[x, y, 27.0, 43.0],
        saved_attribute_attributes=_dial_saved(p, {
            "activedialcolor": {"expression": _color_expression(p)},
            "valueof": {
                "parameter_initial": [float(p["default"])],
                "parameter_initial_enable": 1,
                "parameter_linknames": 1,
                "parameter_longname": p["name"],
                "parameter_mmax": float(p["max"]),
                "parameter_mmin": float(p["min"]),
                "parameter_modmode": _modmode(p),
                **({"parameter_exponent": float(p["exponent"])} if "exponent" in p else {}),
                "parameter_shortname": p["name"],
                "parameter_type": 0,
                "parameter_unitstyle": 1
            }
        }),
        showname=0, triangle=1, valuepopup=1, valuepopuplabel=1,
        varname=p["name"])

def numbox_box(n, p, object_name):
    col = n % 5
    row = n // 5
    x = 4.0 + col * 37.0
    y = 38.0 + row * 62.0
    ptype, unit = 0, 1                                          # Float
    if p["type"] == "int":                                      # whole-number display; Max's Int type holds only
        ptype, unit = int(p["max"] - p["min"] <= 255), 0        # 256 values, so a wider range stays type Float
    return box(param_obj_id(n),
        maxclass="live.numbox",
        fontname=FONT,
        **_hint_kw(p),
        numinlets=1, numoutlets=2, outlettype=["", "float"],
        param_connect=f"{object_name}::{p['name']}",
        parameter_enable=1,
        patching_rect=[50.0 + n * 50.0, 80.0, 44.0, 15.0],
        presentation=1,
        presentation_rect=[x, y, 34.0, 15.0],
        saved_attribute_attributes={
            "valueof": {
                "parameter_initial": [float(p["default"])],
                "parameter_initial_enable": 1,
                "parameter_linknames": 1,
                "parameter_longname": p["name"],
                "parameter_mmax": float(p["max"]),
                "parameter_mmin": float(p["min"]),
                "parameter_modmode": _modmode(p),
                "parameter_shortname": p["name"],
                "parameter_type": ptype,
                "parameter_unitstyle": unit
            }
        },
        varname=p["name"])

def text_button_box(n, p, object_name):
    col = n % 5
    row = n // 5
    x = 4.0 + col * 37.0
    y = 38.0 + row * 62.0
    options = p.get("options", ["Off", "On"])
    text_off = options[0]
    text_on  = options[1] if len(options) > 1 else options[0]
    w = max(35.0, max(len(text_off), len(text_on)) * 6.5 + 8.0)
    return box(param_obj_id(n),
        maxclass="live.text",
        fontname=FONT,
        fontsize=FONT_LABEL,
        **_hint_kw(p),
        numinlets=1, numoutlets=2, outlettype=["", ""],
        param_connect=f"{object_name}::{p['name']}",
        parameter_enable=1,
        patching_rect=[50.0 + n * 50.0, 80.0, w, 17.0],
        presentation=1,
        presentation_rect=[x - 4.0, y + 14.0, w, 17.0],
        text=text_off,
        texton=text_on,
        saved_attribute_attributes={
            "activebgcolor":   {"expression": ""},
            "activebgoncolor": {"expression": ""},
            "activetextcolor": {"expression": ""},
            "activetextoncolor": {"expression": ""},
            "bgoncolor":       {"expression": ""},
            "valueof": {
                "parameter_enum":           options,
                "parameter_initial":        [float(p["default"])],
                "parameter_initial_enable": 1,
                "parameter_linknames":      1,
                "parameter_longname":       p["name"],
                "parameter_mmax":           1.0,
                "parameter_mmin":           0.0,
                "parameter_modmode":        0,
                "parameter_shortname":      p["name"],
                "parameter_type":           1,
                "parameter_unitstyle":      0
            }
        },
        varname=p["name"])

def menu_box(n, p, object_name):
    col = n % 5
    row = n // 5
    x = 4.0 + col * 37.0
    y = 38.0 + row * 62.0
    options = p.get("options", [])
    return box(param_obj_id(n),
        maxclass="live.menu",
        fontname=FONT,
        **_hint_kw(p),
        numinlets=1, numoutlets=3, outlettype=["", "", "float"],
        param_connect=f"{object_name}::{p['name']}",
        parameter_enable=1,
        patching_rect=[50.0 + n * 50.0, 80.0, 60.0, 15.0],
        presentation=1,
        presentation_rect=[x - 4.0, y + 14.0, 45.0, 15.0],
        saved_attribute_attributes={
            "valueof": {
                "parameter_enum":           options,
                "parameter_initial":        [float(p["default"])],
                "parameter_initial_enable": 1,
                "parameter_linknames":      1,
                "parameter_longname":       p["name"],
                "parameter_mmax":           float(len(options) - 1),
                "parameter_mmin":           0.0,
                "parameter_modmode":        0,
                "parameter_shortname":      p["name"],
                "parameter_type":           2,
                "parameter_unitstyle":      0
            }
        },
        varname=p["name"])

def label_box(n, p):
    col = n % 5
    row = n // 5
    x = 4.0 + col * 37.0
    y = 20.0 + row * 62.0
    label = p.get("label", p["name"].replace("_", " ").title())
    return box(param_label_id(n),
        maxclass="comment",
        fontname=FONT, fontsize=FONT_LABEL,
        numinlets=1, numoutlets=0,
        patching_rect=[50.0 + n * 50.0, 130.0, 50.0, 18.0],
        presentation=1,
        presentation_rect=[x - 11.5, y, 50.0, 18.0],
        text=label,
        textjustification=1,
        varname=f"lbl_{p['name']}")

def attrui_box(obj_id, name, x, y):
    return box(obj_id,
        maxclass="attrui",
        attr=name,
        numinlets=1, numoutlets=1, outlettype=[""],
        patching_rect=[x, y, max(100.0, len(name) * 7.0 + 80.0), 22.0],
        style="")

def header_toggle_label(p):
    return p.get("header_label", p["name"].replace("_", " ").title())


def header_toggle_rects(toggles, pw):
    """Presentation rects of the title-bar toggles: definition order left to right, ending left of bypass."""
    rects, right = [], pw - 26.0
    for p in reversed(toggles):
        w = max(34.0, round(len(header_toggle_label(p)) * 5.2 + 12.0))
        rects.append([right - w, 3.0, w, 16.0])
        right -= w + 3.0
    return rects[::-1]


def header_toggle_box(k, p, object_name, rect):
    label = header_toggle_label(p)
    return box(header_toggle_id(k),
        maxclass="live.text",
        fontname=FONT,
        fontsize=FONT_LABEL,
        **_hint_kw(p),
        numinlets=1, numoutlets=2, outlettype=["", ""],
        param_connect=f"{object_name}::{p['name']}",
        parameter_enable=1,
        patching_rect=[450.0 + 60.0 * k, 60.0, rect[2], 16.0],
        presentation=1,
        presentation_rect=rect,
        text=label,
        texton=label,
        saved_attribute_attributes={
            "valueof": {
                "parameter_enum": ["off", "on"],
                "parameter_initial": [float(p["default"])],
                "parameter_initial_enable": 1,
                "parameter_linknames": 1,
                "parameter_longname": p["name"],
                "parameter_mmax": float(p["max"]),
                "parameter_mmin": float(p["min"]),
                "parameter_modmode": 0,
                "parameter_shortname": p["name"],
                "parameter_type": 1,
                "parameter_unitstyle": 0
            }
        },
        varname=p["name"])


# ---------------------------------------------------------------------------
# Modulation inlet boxes (vs_inState + vs_black per inlet)
# ---------------------------------------------------------------------------

def mod_inlet_obj_id(i):
    """Outer inlet object for modulation inlet i (0-based). Uses obj-100+ range."""
    return f"obj-{100 + i * 3 + 0}"

def mod_instate_obj_id(i):
    """vs_inState for modulation inlet i."""
    return f"obj-{100 + i * 3 + 1}"

# mod_inlets "static" (2026-11-14, f_halftone T035; plan ADR-10 "Blue texture load", design approved by Matt): a pix inlet fed
# from a file shipped with the package (in package/media/, found by name on Max's search path) instead of from an outer inlet.
# The entry gets no outer inlet and no vs_inState; at load, loadbang -> t b b reads the file into a jit.matrix (right outlet:
# `read <file>, bang`), the matrix goes into a jit.gl.texture, then the left outlet bangs the texture so it sends its name to the
# pix inlet.  VERIFIED IN MAX by Matt's word (2026-11-29, f_particles seed texture, worked live and in the benches); not separately tested:
# that the texture's name reaches the pix when the GL context does not exist yet at load, and that it keeps its data across a context rebuild.
STATIC_KEYS = {"file", "planes", "type", "dim"}


def static_obj_id(i, part):
    """Boxes of a static mod inlet i: part in ("load", "trig", "msg", "matrix", "tex")."""
    return f"obj-static{i}-{part}"


def static_texture_boxes(i, st):
    x, y = 30.0 + (i + 1) * 60.0, 30.0
    planes, typ, dim = st.get("planes", 4), st.get("type", "char"), st["dim"]
    return [
        box(static_obj_id(i, "load"), maxclass="newobj", numinlets=1, numoutlets=1, outlettype=["bang"],
            patching_rect=[x, y, 58.0, 22.0], text="loadbang"),
        box(static_obj_id(i, "trig"), maxclass="newobj", numinlets=1, numoutlets=2, outlettype=["bang", "bang"],
            patching_rect=[x, y + 30.0, 40.0, 22.0], text="t b b"),
        box(static_obj_id(i, "msg"), maxclass="message", numinlets=2, numoutlets=1, outlettype=[""],
            patching_rect=[x + 30.0, y + 60.0, 160.0, 22.0], text=f"read {st['file']}, bang"),
        box(static_obj_id(i, "matrix"), maxclass="newobj", numinlets=1, numoutlets=2, outlettype=["jit_matrix", ""],
            patching_rect=[x + 30.0, y + 90.0, 160.0, 22.0], text=f"jit.matrix {planes} {typ} {dim[0]} {dim[1]}"),
        box(static_obj_id(i, "tex"), maxclass="newobj", numinlets=1, numoutlets=2, outlettype=["jit_gl_texture", ""],
            patching_rect=[x, y + 120.0, 240.0, 22.0], text=f"jit.gl.texture vsynth @type {typ} @adapt 1 @filter nearest"),
    ]


def static_texture_lines(i):
    return [wire(static_obj_id(i, "load"), 0, static_obj_id(i, "trig"), 0),
            wire(static_obj_id(i, "trig"), 1, static_obj_id(i, "msg"), 0),
            wire(static_obj_id(i, "msg"), 0, static_obj_id(i, "matrix"), 0),
            wire(static_obj_id(i, "matrix"), 0, static_obj_id(i, "tex"), 0),
            wire(static_obj_id(i, "trig"), 0, static_obj_id(i, "tex"), 0)]


def mod_inlet_boxes(mod_inlets, driving_inlet=False):
    """Generate inlet + optional vs_inState boxes for each modulation inlet.
    If vs_instate is False, no vs_inState box is generated (inlet routes directly to pix).

    driving_inlet: when True, mod_inlets[0] is the module's primary driving
    texture and shares outer inlet 0 with inlet_box() (the "texture /
    control" inlet) instead of getting its own dedicated inlet object —
    mirrors the gen_subpatcher driving_inlet fix, which likewise omits a
    redundant channel rather than reindexing/sharing. Its vs_inState/
    state_param boxes (if declared) are still generated here; the wiring
    that sources them from OBJ_ROUTEPASS instead of a dedicated inlet
    lives in mod_inlet_lines(). Remaining mod_inlets shift down by one
    outer-inlet index (i instead of i+1).
    """
    boxes = []
    for i, mi in enumerate(mod_inlets):
        if "static" in mi:                     # fed from a shipped file: no outer inlet, no vs_inState
            boxes.extend(static_texture_boxes(i, mi["static"]))
            continue
        instate_id  = mod_instate_obj_id(i)
        label       = mi.get("label", f"mod {i+1}")
        use_instate = mi.get("vs_instate", True)
        # a tagged entry gets no outer inlet of its own: its texture arrives on the main inlet, tagged
        skip_inlet  = (driving_inlet and i == 0) or bool(mi.get("tag"))
        if not skip_inlet:
            inlet_id = mod_inlet_obj_id(i)
            index    = i if driving_inlet else i + 1
            boxes.append(box(inlet_id,
                maxclass="inlet", comment=label, index=0,
                numinlets=0, numoutlets=1, outlettype=[""],
                patching_rect=[30.0 + index * 60.0, 30.0, 30.0, 30.0]))
        if use_instate:
            boxes.append(box(instate_id,
                maxclass="newobj", numinlets=1, numoutlets=2, outlettype=["", ""],
                patching_rect=[30.0 + (i + 1) * 60.0, 80.0, 80.0, 22.0],
                text="vs_inState"))
    return boxes

def mod_state_pre_id(i):
    """prepend param <state_param> for modulation inlet i (when state_param present)."""
    return f"obj-{100 + i * 3 + 2}"

def mod_inlet_lines(mod_inlets, driving_inlet=False, fan=None):
    """Wire each modulation inlet → (vs_inState →) pix inlet N.
    vs_instate defaults True. When False, inlet wires directly to pix (no vs_inState).
    If a mod_inlet has a 'state_param' key, also wire vs_inState out1
    → prepend param <state_param> → pix in0 (message inlet).
    state_param requires vs_instate=True (validated in build()).

    driving_inlet: when True, mod_inlets[0] is the module's primary driving
    texture (not optional modulation) and shares pix inlet 0 with control
    messages, per Vsynth convention ("in[0] is the driving texture if
    needed, as well as all control messages"). mod_inlets[i] then wires to
    pix inlet i (not i+1). Use for generators whose core content comes
    from an external texture (e.g. f_vf_seeds), not for optional secondary
    modulation on an otherwise self-sufficient generator (e.g. f_vf_vortex,
    where pix inlet 0 is control-only and mod_inlets start at inlet 1).

    fan: {inlet index: {"texture": [(node id, inlet), ...], "state": [node id, ...]}} -- resolved by
    build() from a mod_inlet's "fanout" / "state_nodes" keys (multi-stage modules, T019).  "texture"
    replaces the default single feed of the primary pix; "state" replaces the primary as the target
    of the `prepend param <state_param>` (an empty list: the box is built, nothing follows it).
    """
    lines = []
    offset = 0 if driving_inlet else 1
    # a tagged entry is fed by the tag demux (TAG_DEMUX), one demux outlet per tag in declaration order
    tag_k = {i_: k_ for k_, i_ in enumerate(i2 for i2, m2 in enumerate(mod_inlets) if m2.get("tag"))}
    for i, mi in enumerate(mod_inlets):
        if "static" in mi:                     # the file's texture -> pix inlet i + offset
            lines.extend(static_texture_lines(i))
            lines.append(wire(static_obj_id(i, "tex"), 0, OBJ_PIX, i + offset))
            continue
        instate_id  = mod_instate_obj_id(i)
        use_instate = mi.get("vs_instate", True)
        # mod_inlets[0] under driving_inlet has no dedicated inlet object
        # (see mod_inlet_boxes) — it shares outer inlet 0, so its wiring
        # sources from OBJ_ROUTEPASS's texture outlet instead. build()
        # must not also emit its own unconditional OBJ_ROUTEPASS→pix
        # inlet-0 wire in this case (would double-feed pix inlet 0).
        is_driving_primary = driving_inlet and i == 0
        source_id = OBJ_ROUTEPASS if is_driving_primary else mod_inlet_obj_id(i)
        src_out = 0
        if i in tag_k:
            source_id, src_out = TAG_DEMUX, tag_k[i]
        f_ = (fan or {}).get(i, {})
        tex_targets = f_.get("texture") or [(OBJ_PIX, i + offset)]
        if use_instate:
            # source → vs_inState → pix inlet i+offset (or the "fanout" stages)
            lines.append(wire(source_id, src_out, instate_id, 0))
            for node_, inlet_ in tex_targets:
                lines.append(wire(instate_id, 0, node_, inlet_))
            # optional state_param feedback
            if mi.get("state_param"):
                pre_id = mod_state_pre_id(i)
                lines.append(wire(instate_id, 1, pre_id, 0))
                for node_ in (f_["state"] if "state" in f_ else [OBJ_PIX]):
                    lines.append(wire(pre_id, 0, node_, 0))
        else:
            # source → pix inlet i+offset directly (no vs_inState)
            for node_, inlet_ in tex_targets:
                lines.append(wire(source_id, src_out, node_, inlet_))
    return lines

def mod_state_pre_boxes(mod_inlets):
    """Generate prepend param <state_param> boxes for mod inlets that declare one."""
    boxes = []
    for i, mi in enumerate(mod_inlets):
        if mi.get("state_param"):
            pre_id = mod_state_pre_id(i)
            boxes.append(box(pre_id,
                maxclass="newobj", numinlets=1, numoutlets=1, outlettype=[""],
                patching_rect=[30.0 + (i + 1) * 60.0, 130.0, 160.0, 22.0],
                text=f"prepend param {mi['state_param']}"))
    return boxes


# ---------------------------------------------------------------------------
# Gen subpatcher builder
# ---------------------------------------------------------------------------

def gen_subpatcher(codebox, archetype, mod_inlets=None, n_outlets=1, driving_inlet=False,
                   render_trigger="rdraw"):
    """
    mod_inlets: list of mod inlet dicts (from definition). When present,
    adds in 2, in 3, ... objects and wires them to codebox inlets 1, 2, ...
    The base in 1 (bang/render trigger) is always inlet 0 of the codebox.
    n_outlets: number of gen out objects (and codebox outlets) to generate.

    driving_inlet: when True, there is no separate bang-only "in 1" — the
    module's core content comes from an external texture, so mod_inlets[0]
    IS "in 1" (codebox inlet 0), mod_inlets[1] is "in 2" (inlet 1), etc.
    Per Vsynth convention: inlet 0 carries the driving texture plus all
    control messages, never a phantom control-only channel. Do not set
    this for generators with true optional modulation on an otherwise
    self-sufficient base (e.g. f_vf_vortex) — there, the bang-only in 1
    is correct.
    """
    mod_inlets = mod_inlets or []
    boxes = []
    lines = []

    if not driving_inlet:
        boxes.append({"box": {
            "id": "gen-obj-1", "maxclass": "newobj",
            "numinlets": 0, "numoutlets": 1, "outlettype": [""],
            "patching_rect": [22.0, 30.0, 28.0, 22.0], "text": "in 1"
        }})

    # Extra gen inlet objects for modulation (in 2, in 3, ...) — or, when
    # driving_inlet, these ARE the primary content inlets (in 1, in 2, ...)
    for i, _ in enumerate(mod_inlets):
        gen_in_id = f"gen-obj-{10 + i}"
        in_num = i + 1 if driving_inlet else i + 2
        boxes.append({"box": {
            "id": gen_in_id, "maxclass": "newobj",
            "numinlets": 0, "numoutlets": 1, "outlettype": [""],
            "patching_rect": [80.0 + i * 58.0, 30.0, 28.0, 22.0],
            "text": f"in {in_num}"
        }})

    # Total codebox inlets: driving_inlet has no separate bang tap, so it's
    # just len(mod_inlets); otherwise 1 (base bang) + len(mod_inlets).
    n_codebox_inlets = len(mod_inlets) if driving_inlet else 1 + len(mod_inlets)

    if archetype == "source" and not mod_inlets:
        if render_trigger == "inlet":
            raise ValueError('render_trigger "inlet" needs mod_inlets: without them the gen '
                             "r draw is wired into the codebox, and omitting it is untested")
        # Original source: in 1 + r draw + codebox
        # r draw fires every render frame in the Vsynth GL context — required for
        # self-generating patches that need no upstream texture to render.
        boxes.append({"box": {
            "id": "gen-obj-2", "maxclass": "newobj",
            "numinlets": 0, "numoutlets": 1, "outlettype": [""],
            "patching_rect": [120.0, 30.0, 40.0, 22.0], "text": "r draw"
        }})
        codebox_outlettype = [""] * n_outlets
        boxes.append({"box": {
            "code": codebox,
            "fontface": 0, "fontname": "<Monospaced>", "fontsize": 12.0,
            "id": "gen-obj-3", "maxclass": "codebox",
            "numinlets": 2, "numoutlets": n_outlets, "outlettype": codebox_outlettype,
            "patching_rect": [22.0, 80.0, 550.0, 380.0]
        }})
        for k in range(n_outlets):
            out_id = f"gen-obj-{4 + k}"
            boxes.append({"box": {
                "id": out_id, "maxclass": "newobj",
                "numinlets": 1, "numoutlets": 0,
                "patching_rect": [22.0 + k * 60.0, 490.0, 35.0, 22.0],
                "text": f"out {k + 1}"
            }})
        lines = [
            {"patchline": {"destination": ["gen-obj-3", 0], "source": ["gen-obj-1", 0]}},
            {"patchline": {"destination": ["gen-obj-3", 1], "source": ["gen-obj-2", 0]}},
        ]
        for k in range(n_outlets):
            lines.append({"patchline": {"destination": [f"gen-obj-{4 + k}", 0], "source": ["gen-obj-3", k]}})
    elif archetype == "source" and mod_inlets:
        # Source with modulation inlets: add r draw for render trigger, unless the module
        # is driven from its inlet alone (render_trigger "inlet"; it is not wired to the
        # codebox, so omitting it changes nothing inside the gen patcher)
        if render_trigger == "rdraw":
            boxes.append({"box": {
                "id": "gen-obj-2", "maxclass": "newobj",
                "numinlets": 0, "numoutlets": 1, "outlettype": [""],
                "patching_rect": [120.0, 30.0, 40.0, 22.0], "text": "r draw"
            }})
        codebox_id = "gen-obj-3"
        codebox_outlettype = [""] * n_outlets
        boxes.append({"box": {
            "code": codebox,
            "fontface": 0, "fontname": "<Monospaced>", "fontsize": 12.0,
            "id": codebox_id, "maxclass": "codebox",
            "numinlets": n_codebox_inlets, "numoutlets": n_outlets, "outlettype": codebox_outlettype,
            "patching_rect": [22.0, 80.0, 550.0, 380.0]
        }})
        for k in range(n_outlets):
            out_id = f"gen-obj-{4 + k}"
            boxes.append({"box": {
                "id": out_id, "maxclass": "newobj",
                "numinlets": 1, "numoutlets": 0,
                "patching_rect": [22.0 + k * 60.0, 490.0, 35.0, 22.0],
                "text": f"out {k + 1}"
            }})
        if not driving_inlet:
            lines.append({"patchline": {"destination": [codebox_id, 0], "source": ["gen-obj-1", 0]}})
        # r draw (gen-obj-2) exists free-standing — its presence triggers gen each frame
        # it is NOT wired to the codebox
        cb_offset = 0 if driving_inlet else 1
        for i in range(len(mod_inlets)):
            gen_in_id = f"gen-obj-{10 + i}"
            lines.append({"patchline": {"destination": [codebox_id, i + cb_offset], "source": [gen_in_id, 0]}})
        for k in range(n_outlets):
            lines.append({"patchline": {"destination": [f"gen-obj-{4 + k}", 0], "source": [codebox_id, k]}})
    else:
        # processor and dual
        # 2026-10-17 fix (live session, five f_tf modules): this branch now
        # honors driving_inlet exactly like the source branch — the previous
        # unconditional `gen-obj-1 → codebox[0]` line referenced an `in 1`
        # box that driving_inlet never creates ("patchcord source not
        # found: deleting patchcord" on load), and with n_codebox_inlets =
        # 1 + len(mod_inlets) the LAST gen inlet (in 2) landed on an
        # unconnected codebox input, breaking the sampler type at compile
        # ("type is not a sampler") → the pix fell back to passthrough of
        # its first texture. Fix: mirror gen_subpatcher's driving_inlet
        # conventions — no gen-obj-1, in_num = i+1, codebox inlets =
        # len(mod_inlets), cb_offset = 0.
        n_codebox_inlets = len(mod_inlets) if driving_inlet else 1 + len(mod_inlets)
        codebox_id = "gen-obj-2"
        codebox_outlettype = [""] * n_outlets
        boxes.append({"box": {
            "code": codebox,
            "fontface": 0, "fontname": "<Monospaced>", "fontsize": 12.0,
            "id": codebox_id, "maxclass": "codebox",
            "numinlets": n_codebox_inlets, "numoutlets": n_outlets, "outlettype": codebox_outlettype,
            "patching_rect": [22.0, 80.0, 550.0, 380.0]
        }})
        for k in range(n_outlets):
            out_id = f"gen-obj-{3 + k}"
            boxes.append({"box": {
                "id": out_id, "maxclass": "newobj",
                "numinlets": 1, "numoutlets": 0,
                "patching_rect": [22.0 + k * 60.0, 490.0, 35.0, 22.0],
                "text": f"out {k + 1}"
            }})
        if not driving_inlet:
            lines.append({"patchline": {"destination": [codebox_id, 0], "source": ["gen-obj-1", 0]}})
        cb_offset = 0 if driving_inlet else 1
        for i in range(len(mod_inlets)):
            gen_in_id = f"gen-obj-{10 + i}"
            lines.append({"patchline": {"destination": [codebox_id, i + cb_offset], "source": [gen_in_id, 0]}})
        for k in range(n_outlets):
            lines.append({"patchline": {"destination": [f"gen-obj-{3 + k}", 0], "source": [codebox_id, k]}})

    return {
        "fileversion": 1,
        "appversion": {"major": 9, "minor": 1, "revision": 4,
                       "architecture": "x64", "modernui": 1},
        "classnamespace": "jit.gen",
        "rect": [100.0, 100.0, 700.0, 600.0],
        "boxes": boxes,
        "lines": lines
    }


# ---------------------------------------------------------------------------
# jit.gl.pix box
# ---------------------------------------------------------------------------

def pix_text(name, type_attr, adapt_attr, pix_context="arg"):
    """The jit.gl.pix object text.  Default: the context as the first argument
    (`jit.gl.pix vsynth @name X ...`, what the builder has always written).  "drawto": the older
    form with the context as an attribute (`jit.gl.pix @name X @drawto vsynth ...`) that the
    oldest modules ship with (f_channel_grader, f_hue_processor, f_luma_processor, f_tone_curve)."""
    if pix_context == "drawto":
        return f"jit.gl.pix @name {name} @drawto vsynth{type_attr}{adapt_attr}"
    return f"jit.gl.pix vsynth @name {name}{type_attr}{adapt_attr}"


def pix_box(p, object_name, codebox, archetype, mod_inlets=None, pix_type=None, outlets=None, adapt=False, driving_inlet=False,
            render_trigger="rdraw", pix_context="arg", varname=None, pix_attrs=None):
    mod_inlets = mod_inlets or []
    outlets    = outlets or [{"comment": "texture out"}]
    type_attr  = f" @type {pix_type}" if pix_type else ""
    adapt_attr = " @adapt 1" if adapt else ""
    # pix_attrs (2026-10-30): the pix's attributes as one verbatim string, in place of the generated `@type` /
    # `@adapt`, as a pix_chain node's `pix_attrs` (f_tf_glyph: "@adapt 0 @dim 256 256 @type float32", sized by render_dim).
    if pix_attrs is not None:
        if not isinstance(pix_attrs, str) or not pix_attrs.strip():
            raise ValueError(f"pix_attrs must be a non-empty string, not {pix_attrs!r}")
        if pix_type or adapt:
            raise ValueError("pix_attrs replaces pix_type/pix_adapt; give one or the other")
        if "@name" in pix_attrs:
            raise ValueError("pix_attrs must not set @name (object_name does)")
        type_attr, adapt_attr = " " + pix_attrs.strip(), ""
    n_outer_inlets = len(mod_inlets) if driving_inlet else 1 + len(mod_inlets)
    n_outlets      = len(outlets)
    outlettype     = ["jit_gl_texture"] * n_outlets + [""]
    return box(OBJ_PIX,
        maxclass="newobj",
        numinlets=n_outer_inlets, numoutlets=n_outlets + 1,
        outlettype=outlettype,
        patcher=gen_subpatcher(codebox, archetype, mod_inlets, n_outlets, driving_inlet=driving_inlet,
                               render_trigger=render_trigger),
        patching_rect=[200.0, 380.0, max(200.0, len(object_name) * 8.0 + 80.0), 22.0],
        text=pix_text(object_name, type_attr, adapt_attr, pix_context),
        varname=varname or object_name)

# ---------------------------------------------------------------------------
# Multi-pix chain support
# ---------------------------------------------------------------------------

def gen_identity():
    """Trivial identity gen: in 1 → out 1. Used for pass_pix nodes."""
    return {
        "fileversion": 1,
        "appversion": {"major": 9, "minor": 1, "revision": 4,
                       "architecture": "x64", "modernui": 1},
        "classnamespace": "jit.gen",
        "rect": [100.0, 100.0, 400.0, 300.0],
        "boxes": [
            {"box": {"id": "gen-obj-1", "maxclass": "newobj",
                     "numinlets": 0, "numoutlets": 1, "outlettype": [""],
                     "patching_rect": [22.0, 30.0, 28.0, 22.0], "text": "in 1"}},
            {"box": {"id": "gen-obj-2", "maxclass": "newobj",
                     "numinlets": 1, "numoutlets": 0,
                     "patching_rect": [22.0, 100.0, 35.0, 22.0], "text": "out 1"}},
        ],
        "lines": [
            {"patchline": {"source": ["gen-obj-1", 0], "destination": ["gen-obj-2", 0]}}
        ]
    }


def chain_id_base(n_ui_params):
    """First obj id of the support pix nodes: obj-50, unless the per-param objects (dial, attrui,
    label per widget, then the bypass pair) reach it -- from 10 widgets up they occupy obj-50 and
    beyond, and a support pix with the same id silently garbles the patcher (f_vf_seeds, 13
    widgets, T019).  The base then moves to the first id after the bypass pair.  Below 10 widgets it
    is 50, so every existing module's ids are unchanged."""
    return max(50, UI_PARAM_BASE + n_ui_params * 3 + 2)


def chain_pix_obj_id(node, base=50):
    """Return obj-id for a pix_chain node. Primary → OBJ_PIX; support → obj-<base>+."""
    if node["primary"]:
        return OBJ_PIX
    return f"obj-{base + node['_support_index']}"


def build_pix_chain(defn, def_dir, id_base=50):
    """
    Build boxes and cross-pix wires for a pix_chain definition.

    Returns (chain_boxes, chain_lines, primary_obj_id, primary_node, id_to_obj)
      chain_boxes    — jit.gl.pix box dicts for all nodes
      chain_lines    — patchlines for pix_wires cross-wiring only
      primary_obj_id — obj-id of the primary pix
      primary_node   — the primary node dict
      id_to_obj      — {chain node "id": obj-id}, for params targeting a
                        support node via "pix_target" (added 2026-07-15,
                        for f_lens halation — see param loop in build())
    """
    chain      = [dict(n) for n in defn["pix_chain"]]  # shallow copy to annotate
    wires_spec = defn.get("pix_wires", [])

    # Annotate support index (position among non-primary nodes, in chain order)
    support_idx = 0
    for node in chain:
        if node["primary"]:
            node["_support_index"] = None
        else:
            node["_support_index"] = support_idx
            support_idx += 1

    if id_base + support_idx > 100:
        raise ValueError(f"pix_chain: {support_idx} support nodes from obj-{id_base} would reach the "
                         f"module-inlet ids (obj-100+); too many widgets and stages for the id scheme")
    id_to_obj      = {node["id"]: chain_pix_obj_id(node, id_base) for node in chain}
    primary_node   = next(n for n in chain if n["primary"])
    primary_obj_id = id_to_obj[primary_node["id"]]

    chain_boxes = []
    for node in chain:
        obj_id     = id_to_obj[node["id"]]
        name       = node["name"]
        pix_type   = node.get("pix_type")
        adapt      = node.get("adapt", False)
        n_in       = node["n_inlets"]
        n_out      = node["n_outlets"]
        type_attr  = f" @type {pix_type}" if pix_type else ""
        adapt_attr = " @adapt 1" if adapt else ""
        # pix_attrs: the node's attributes as one verbatim string, in place of the generated
        # `@type` / `@adapt` (f_vf_fluid's solver stages: "@adapt 0 @dim 256 256 @type float32").
        if "pix_attrs" in node:
            pa = node["pix_attrs"]
            if not isinstance(pa, str) or not pa.strip():
                raise ValueError(f"pix_chain node '{node['id']}': pix_attrs must be a non-empty string, not {pa!r}")
            if pix_type or adapt:
                raise ValueError(f"pix_chain node '{node['id']}': pix_attrs replaces pix_type/adapt; give one or the other")
            if "@name" in pa:
                raise ValueError(f"pix_chain node '{node['id']}': pix_attrs must not set @name (the node's `name` does)")
            type_attr, adapt_attr = " " + pa.strip(), ""
        outlettype = ["jit_gl_texture"] * n_out + [""]

        gen_spec = node.get("gen", "")
        if "gen_code" in node:
            # gen_code: the node's codebox as an inline string, in place of a `gen` filename (T019: the
            # two search halves of f_vf_seeds are one template rendered with different hash salts, which
            # a definition can do itself)
            if gen_spec:
                raise ValueError(f"pix_chain node '{node['id']}': give gen or gen_code, not both")
            if not isinstance(node["gen_code"], str) or not node["gen_code"].strip():
                raise ValueError(f"pix_chain node '{node['id']}': gen_code must be a non-empty string")
            gen = gen_subpatcher(node["gen_code"], "processor",
                                 mod_inlets=[{}] * (n_in - 1), n_outlets=n_out)
        elif gen_spec == "pass":
            gen = gen_identity()
        else:
            cb_path = def_dir / gen_spec
            codebox = cb_path.read_text()
            # Processor-style gen; extra inlets beyond in1 are mod_inlet placeholders
            gen = gen_subpatcher(codebox, "processor",
                                 mod_inlets=[{}] * (n_in - 1),
                                 n_outlets=n_out)

        y_rect = (380.0 + node["_support_index"] * 60.0
                  if not node["primary"] else 380.0)
        chain_boxes.append(box(obj_id,
            maxclass="newobj",
            numinlets=n_in, numoutlets=n_out + 1,
            outlettype=outlettype,
            patcher=gen,
            patching_rect=[200.0, y_rect, max(200.0, len(name) * 8.0 + 80.0), 22.0],
            text=pix_text(name, type_attr, adapt_attr, defn.get("pix_context", "arg")),
            varname=name))

    # Cross-pix wires from pix_wires spec
    chain_lines = []
    for w in wires_spec:
        src_id, src_out, dst_id, dst_in = w
        chain_lines.append({"patchline": {
            "source":      [id_to_obj[src_id], src_out],
            "destination": [id_to_obj[dst_id], dst_in],
        }})

    return chain_boxes, chain_lines, primary_obj_id, primary_node, id_to_obj


# ---------------------------------------------------------------------------
# Patchline builder
# ---------------------------------------------------------------------------

def wire(src_id, src_outlet, dst_id, dst_inlet):
    return {"patchline": {
        "source": [src_id, src_outlet],
        "destination": [dst_id, dst_inlet]
    }}


# ---------------------------------------------------------------------------
# gate_button: a held press (build/spec.md, "gate_button"; f_wave_field T042, f_vf_stamp ADR-2)
# ---------------------------------------------------------------------------

def gate_id(name, role):
    """Object id of one box of a gate_button.  Fixed, so raw_lines can reach `press` and `release`."""
    return f"obj-gate-{name}-{role}"


def gate_button_parts(p, targets, route_outlet, draw_from=None, load_from=None):
    """The boxes and cords of a held press, as (boxes, lines).

    A panel face behind a transparent `ubutton` (a plain button reports no release):
        mouse-down -> PRESS, mouse-up -> RELEASE; the message: bare = tap, 1 = PRESS, 0 = RELEASE
        PRESS   = [t b b]: right `100` -> [i] right inlet (cancels a pending release), left `param <gate> 1`
        RELEASE = `0` -> [i] right inlet; draw -> [i] -> [+ 1] -> [i]; [i] -> [sel N] -> `param <gate> 0`
    so a release lands on draw bang N + 1 after it: counters, never timers.  `100` also fires on load: [i] starts
    at 0, so the counter would otherwise reach [sel N] once with nothing pending.

    The rects are offsets from `origin` and are part of the behaviour: where a cord fans out, Max fires by
    destination position, and drift ignores patching_rect, so moving them is not a cosmetic change.
    """
    name, gate, n = p["name"], p["gate_param"], p.get("release_draws", 2)
    ox, oy = p.get("origin", [30.0, 320.0])
    g = lambda role: gate_id(name, role)
    rect = lambda x, y, w, h: [ox + x, oy + y, w, h]

    def obj(role, text, nin, nout, r, otypes=None):
        return box(g(role), maxclass="newobj", patching_rect=r, text=text, numinlets=nin, numoutlets=nout,
                   outlettype=otypes or [""] * nout)

    def msg(role, text, r):
        return box(g(role), maxclass="message", patching_rect=r, text=text, numinlets=2, numoutlets=1,
                   outlettype=[""])

    boxes = [
        box(g("face"), maxclass="panel", patching_rect=rect(0.0, 0.0, 24.0, 24.0), numinlets=1, numoutlets=0,
            background=1, ignoreclick=1, border=2, bordercolor=[0.55, 0.55, 0.55, 1.0],
            bgcolor=[0.2, 0.2, 0.2, 1.0], rounded=14, presentation=1, presentation_rect=list(p["rect"]),
            varname=f"{name}_face"),
        box(g("button"), maxclass="ubutton", patching_rect=rect(0.0, 0.0, 24.0, 24.0), numinlets=1, numoutlets=4,
            outlettype=["bang", "bang", "", "int"], hltcolor=[1.0, 1.0, 1.0, 0.45], presentation=1,
            presentation_rect=list(p["rect"]), varname=f"{name}_button", hint=p["hint"]),
        # A foreground outline over the face: the face is a background-layer panel, which Max draws under the frame (the
        # button was invisible, Matt 2026-11-18); this one draws, is transparent, and lets clicks through (ignoreclick).
        box(g("outline"), maxclass="panel", patching_rect=rect(0.0, 0.0, 24.0, 24.0), numinlets=1, numoutlets=0,
            background=0, ignoreclick=1, border=1, bordercolor=[0.75, 0.75, 0.75, 1.0], bgcolor=[0.0, 0.0, 0.0, 0.0],
            rounded=14, presentation=1, presentation_rect=list(p["rect"]), varname=f"{name}_outline"),
        box(g("label"), maxclass="comment", patching_rect=rect(0.0, 26.0, 50.0, 18.0), fontname="Ableton Sans Light",
            fontsize=9.5, numinlets=1, numoutlets=0, presentation=1, presentation_rect=list(p["label_rect"]),
            text=p["label"], textjustification=1, varname=f"lbl_{name}"),
        obj("sel", "sel bang 1 0", 1, 4, rect(0.0, 230.0, 90.0, 22.0), ["bang", "bang", "bang", ""]),
        obj("tap", "t b b", 1, 2, rect(0.0, 265.0, 40.0, 22.0), ["bang", "bang"]),
        obj("press", "t b b", 1, 2, rect(60.0, 300.0, 40.0, 22.0), ["bang", "bang"]),
        msg("release", "0", rect(0.0, 335.0, 30.0, 22.0)),
        msg("on", f"param {gate} 1", rect(60.0, 335.0, 120.0, 22.0)),
        msg("arm", "100", rect(200.0, 335.0, 36.0, 22.0)),
        obj("count", "i", 2, 1, rect(270.0, 230.0, 30.0, 22.0), ["int"]),
        obj("add", "+ 1", 2, 1, rect(310.0, 260.0, 30.0, 22.0), ["int"]),
        obj("match", f"sel {n}", 2, 2, rect(270.0, 290.0, 40.0, 22.0), ["bang", ""]),
        msg("off", f"param {gate} 0", rect(270.0, 320.0, 120.0, 22.0)),
    ]
    if draw_from is None:
        boxes.append(obj("draw", "r draw", 0, 1, rect(270.0, 200.0, 50.0, 22.0)))
        draw_from = g("draw")
    if load_from is None:
        boxes.append(obj("load", "loadbang", 1, 1, rect(200.0, 305.0, 60.0, 22.0), ["bang"]))
        load_from = g("load")

    lines = [
        wire(OBJ_ROUTE, route_outlet, g("sel"), 0),
        wire(g("button"), 1, g("press"), 0), wire(g("button"), 0, g("release"), 0),
        wire(g("sel"), 0, g("tap"), 0), wire(g("sel"), 1, g("press"), 0), wire(g("sel"), 2, g("release"), 0),
        wire(g("tap"), 1, g("press"), 0), wire(g("tap"), 0, g("release"), 0),
        wire(g("press"), 1, g("arm"), 0), wire(g("arm"), 0, g("count"), 1),
        wire(g("press"), 0, g("on"), 0),
        wire(g("release"), 0, g("count"), 1),
        wire(draw_from, 0, g("count"), 0), wire(g("count"), 0, g("add"), 0), wire(g("add"), 0, g("count"), 1),
        wire(g("count"), 0, g("match"), 0), wire(g("match"), 0, g("off"), 0),
        wire(load_from, 0, g("arm"), 0),
    ]
    for t in targets:
        lines += [wire(g("on"), 0, t, 0), wire(g("off"), 0, t, 0)]
    return boxes, lines

# ---------------------------------------------------------------------------
# Main builder
# ---------------------------------------------------------------------------

def assign_roles(ui_params, header_toggles, mod_inlets, outlets, pix_ids,
                 bp_jsui_id, bp_pre_id, extra_attruis=()):
    """
    {box_id: (role, idx)} for the edit-view layout pass (build/layout.py).
    Kept separate from box() so box output is unchanged; roles are never serialized.
    Ids that don't correspond to a box in this build are harmless (the pass keys off
    the boxes actually present).  Boxes NOT listed here (raw_boxes) go to the overflow area.
    """
    r = {OBJ_INLET: ("inlet", None), OBJ_ROUTEPASS: ("routepass", None),
         OBJ_ROUTE: ("route", None), OBJ_AUTOPATTR: ("autopattr", None),
         OBJ_PANEL: ("panel", None), OBJ_TITLE: ("title", None),
         OBJ_SIGNAL_TYPE: ("signal_type", None),
         **{oid: ("dot_%s_%d" % (sd, k), None) for (sd, k), oid in OBJ_DOT.items()},
         OBJ_LOADBANG: ("loadbang", None), OBJ_GETATTR: ("getattr", None),
         OBJ_THISPATCHER: ("thispatcher", None), OBJ_ZLSLICE: ("zlslice", None),
         OBJ_PRETAM: ("pretam", None), OBJ_MODULESIZE: ("modulesize", None),
         OBJ_INSTATE: ("instate", None), OBJ_SRCMODE_PRE: ("srcmode_pre", None),
         OBJ_PANEL_TOGGLE: ("panel_toggle", None),
         OBJ_PANEL_TOGGLE_JS: ("panel_toggle_js", None),
         "obj-20a": ("rdraw", None),          # `r draw` (source archetype), local id in build()
         bp_jsui_id: ("bypass_jsui", None), bp_pre_id: ("bypass_pre", None)}
    for i in range(len(outlets)):
        r[outlet_obj_id(i)] = ("outlet", i)
    for pid in pix_ids:
        r[pid] = ("pix", None)
    for n, p in enumerate(ui_params):
        r[param_obj_id(n)] = ("ctl", n)
        r[param_pre_id(n)] = ("pre", n)
        r[param_label_id(n)] = ("label", n)
        if p.get("range_tiers"):
            r[range_menu_id(n)] = ("range_menu", n)
            r[range_sel_id(n)] = ("range_sel", n)
            for t in range(len(p["range_tiers"])):
                r[range_msg_id(n, t)] = ("range_msg", (n, t))
    for k in range(len(header_toggles)):     # header toggles take the columns after the params
        r[header_toggle_id(k)] = ("ctl", len(ui_params) + k)
        r[header_toggle_pre_id(k)] = ("pre", len(ui_params) + k)
    seen = {}                                # extra attruis of pix_target lists: (param index, k-th extra)
    for aid, n, _ in extra_attruis:
        r[aid] = ("pre_extra", (n, seen.setdefault(n, 0)))
        seen[n] += 1
    for i in range(len(mod_inlets)):
        tagged = bool(mod_inlets[i].get("tag"))      # a tagged entry has no outer inlet box: its role is harmless
        r[mod_inlet_obj_id(i)] = ("mod_inlet", i)
        r[mod_instate_obj_id(i)] = ("tag_instate" if tagged else "mod_instate", i)
        r[mod_state_pre_id(i)] = ("tag_statepre" if tagged else "mod_statepre", i)
    if any(mi.get("tag") for mi in mod_inlets):
        r[TAG_DEMUX] = ("tag_demux", None)
    return r


def element_keys(roles, ui_params, header_toggles):
    """{key: box_id}: a stable, name-based key for every generated box, for `overrides`.

    Param-indexed roles use the parameter's NAME (`gain.ctl`, `gain.label`, `gain.pre`), not
    its position, so reordering params does not move an override.  Singletons keep their
    role name (`panel`, `title`, `signal_type`, `bypass_jsui`, `route`, ...); repeated ones
    take an index (`outlet.0`, `mod_inlet.1`, `pix.0`).  raw_boxes have no key."""
    names = [p["name"] for p in ui_params] + [p["name"] for p in header_toggles]
    keys, pix_n = {}, 0
    for box_id, (role, idx) in roles.items():
        if role in ("ctl", "label", "pre", "range_menu", "range_sel"):
            key = f"{names[idx]}.{role}"
        elif role == "range_msg":
            key = f"{names[idx[0]]}.range_msg.{idx[1]}"
        elif role == "pre_extra":
            key = f"{names[idx[0]]}.pre_extra.{idx[1]}"
        elif role in ("outlet", "mod_inlet", "mod_instate", "mod_statepre", "tag_instate", "tag_statepre"):
            key = f"{role}.{idx}"
        elif role == "pix":
            key, pix_n = f"pix.{pix_n}", pix_n + 1
        else:
            key = role
        if key in keys:
            raise ValueError(f"duplicate element key {key!r} (parameter names must be unique)")
        keys[key] = box_id
    return keys


# Properties an override may not set: identity, structure, and the edit-view layout
# (patching_rect is regenerated every build, never hand-kept).
OVERRIDE_DENY = {"id", "maxclass", "patching_rect", "patcher"}


def apply_overrides(boxes, keys, overrides):
    """Apply `definition["overrides"]` = {element_key: {property: value}} to the generated
    boxes, in place.  A value of None removes the property.  Loud on every mistake: an
    unknown element, an element that this build did not generate, a denied property."""
    by_id = {b["box"]["id"]: b["box"] for b in boxes}
    for key, props in overrides.items():
        if key not in keys:
            raise ValueError(f"overrides: unknown element {key!r}; known elements: {sorted(keys)}")
        box = by_id.get(keys[key])
        if box is None:
            raise ValueError(f"overrides: element {key!r} is not part of this build")
        if not isinstance(props, dict) or not props:
            raise ValueError(f"overrides[{key!r}] must be a non-empty dict of properties")
        for prop, value in props.items():
            if prop in OVERRIDE_DENY:
                raise ValueError(f"overrides[{key!r}]: {prop!r} cannot be overridden "
                                 f"(denied: {sorted(OVERRIDE_DENY)})")
            if value is None:
                box.pop(prop, None)
            else:
                box[prop] = copy.deepcopy(value)


MENU_ROW_Y     = 20.0      # top of the first row's labels, just under the title bar
MENU_ROW_PITCH = 36.0      # label (16) + control (16) + gap


def apply_menu_row(boxes, keys, names, ui_params, pw):
    """"menu_row": [param, ...] -- those menus (or named-choice buttons) in a row below the title and above
    everything else, label over control, wrapping when the panel is full.  Every other presented box below
    the title bar moves down by the rows' height and the panel grows to match, so a hand-placed layout
    keeps its shape."""
    by_id = {b["box"]["id"]: b["box"] for b in boxes}
    types = {p["name"]: p["type"] for p in ui_params}
    bad = [n for n in names if types.get(n) not in ("menu", "text_button")]
    if bad or len(set(names)) != len(names):
        raise ValueError(f"menu_row: every entry must be a different menu or text_button param, not {bad or names}")
    cells, x, row = [], 4.0, 0
    for n in names:
        ctl = by_id[keys[f"{n}.ctl"]]
        lab = by_id.get(keys.get(f"{n}.label"))
        _, _, w, h = ctl["presentation_rect"]
        slot = max(w, len(lab["text"]) * 5.0 if lab else 0.0) + 6.0
        if x + slot > pw - 2.0 and x > 4.0:
            x, row = 4.0, row + 1
        cells.append((ctl, lab, x, slot, w, h, row))
        x += slot
    shift = MENU_ROW_PITCH * (row + 1)

    panels = [b for b in by_id.values() if b.get("maxclass") == "panel" and b.get("presentation")]
    frame = max(panels, key=lambda b: b["presentation_rect"][2] * b["presentation_rect"][3])
    for b in by_id.values():
        if b is frame or not b.get("presentation") or "presentation_rect" not in b:
            continue
        x_, y_, w_, h_ = b["presentation_rect"]
        if b.get("varname") == "graph":
            args = b["jsarguments"]                 # kind, closed height, open height, width[, "inline"]
            if "inline" not in args:
                b["jsarguments"] = [args[0], args[1] + shift, args[2] + shift] + args[3:]
        if y_ >= MENU_ROW_Y - 1.0:
            b["presentation_rect"] = [x_, y_ + shift, w_, h_]
    fx, fy, fw, fh = frame["presentation_rect"]
    frame["presentation_rect"] = [fx, fy, fw, fh + shift]

    for ctl, lab, x, slot, w, h, row in cells:
        top = MENU_ROW_Y + MENU_ROW_PITCH * row
        ctl["presentation_rect"] = [x + (slot - w) / 2.0, top + 16.0, w, h]
        if lab:
            lab["presentation_rect"] = [x + slot / 2.0 - 25.0, top, 50.0, 18.0]
            lab["textjustification"] = 1


def check_port_order(boxes):
    """Max rewrites every inlet/outlet `index` to 0 on save and orders ports by patching_rect
    x (build_cleanup/T008 round-trip), so the builder writes index 0 and the x order IS the
    port order.  Raise if the generated ports are not in strictly increasing x order, which
    would silently reorder them the first time the patcher is opened in Max."""
    for mc in ("inlet", "outlet"):
        ports = [(b["box"]["id"], b["box"]["patching_rect"][0]) for b in boxes
                 if b["box"].get("maxclass") == mc]
        xs = [x for _, x in ports]
        if xs != sorted(xs) or len(set(xs)) != len(xs):
            raise ValueError(f"{mc}s must have strictly increasing patching_rect x, in port "
                             f"order (Max orders ports by x): {ports}")


def build_render_dim(rd, chain_id_to_obj, primary_obj_id, params, pix_chain, primary_pix_attrs=""):
    """The render-size plumbing (definition key `render_dim`, added 2026-10-29).

    WHY: `dim` reads 1 inside a live Vsynth jit.gl.pix, regardless of @adapt/@type (tensormap T012,
    probe 2026-10-16), so a codebox cannot read the render size.  Vsynth broadcasts `dim W H`
    (vs_render: `pak dim i i` -> `s dim`) and answers `r trig_res` by re-sending it; every module that
    needs the size takes it from there (f_wc: `r dim` -> `route dim` -> `unpack` -> `prepend param`).
    This generates that chain so a definition declares it instead of hand-wiring raw_boxes:

        "render_dim": {
            "width_param":  "width",    # codebox Param set from W   (declared in params, type "internal")
            "height_param": "height",   # codebox Param set from H   (likewise)
            "param_stages": ["e2"],     # pix nodes that get both Params   ("primary" = the primary pix)
            "size_stages":  ["e1", "e2", "e3"],   # pix nodes whose OUTPUT follows the render size:
        }                               # `r dim` goes into them; they must be `@adapt 0` (pix_attrs)

    Any of the two groups may be omitted, not both.  `loadbang -> s trig_res` asks Vsynth for the current
    size at load (without it a module added after the render started never receives a value).

    `param_stages` is a list of node ids that each get BOTH params, or (2026-10-30) a dict
    `{"width": [ids], "height": [ids]}` giving each Param only the stages that declare it (a stage that does not
    declare a Param should not be sent it: f_tf_tensormap's two blur passes read one axis each).

    OPTIONAL `"downsample"` (2026-10-30, f_tf_hatch's texture pre-stage): a SEPARABLE downsample by an integer
    factor F, as two pix stages (H pass: width -> ow, height kept; V pass: height -> oh):

        "downsample": {"factor": 4,
                       "width_param": "ow",  "h_stage": "pre_h",   # ow = max(1, W // F): Param + the H stage's width
                       "height_param": "oh", "v_stage": "pre_v"}   # oh = max(1, H // F): Param + the V stage's height

    Generates `expr max(1\\, $i1/F)` for each axis, `prepend param ow|oh` into h_stage|v_stage, and
    `pack` -> `prepend dim` so h_stage's output is ow x H and v_stage's is ow x oh (both `@adapt 0`, in pix_attrs).
    The two params are declared in "params" with type "internal", like width_param/height_param.

    OPTIONAL `"area"` (2026-12-14, f_gs): a fixed-budget grid with the frame's shape, so texels stay square at any
    aspect ratio:

        "area": {"texels": 230400,
                 "width_param": "grid_w", "height_param": "grid_h",
                 "param_stages": ["pass", "s01", "enc"],   # get both Params
                 "stages": ["hold", "pass", "s01"]}        # OUTPUT is resized to grid_w x grid_h (`@adapt 0`)

    grid_w = int(sqrt(texels * W / H) + 0.5), grid_h likewise with H / W; `prepend dim` sends them to "stages".
    Returns (boxes, lines) in the raw_boxes/raw_lines shape; ids are `obj-rd-N`."""
    if not isinstance(rd, dict):
        raise ValueError(f"render_dim must be a dict, not {rd!r}")
    unknown = sorted(set(rd) - {"width_param", "height_param", "param_stages", "size_stages", "downsample", "atlas_stages", "area"})
    if unknown:
        raise ValueError(f"render_dim: unknown key(s) {unknown} (allowed: width_param, height_param, "
                         f"param_stages, size_stages, downsample, atlas_stages, area)")
    atlas = rd.get("atlas_stages", [])
    ds = rd.get("downsample")
    area = rd.get("area")
    wp, hp = rd.get("width_param"), rd.get("height_param")
    param_stages, size_stages = rd.get("param_stages", []), rd.get("size_stages", [])
    if not (wp or hp or param_stages or size_stages or ds or atlas or area):
        raise ValueError("render_dim: declare param_stages (with width_param and height_param), size_stages, atlas_stages, downsample and/or area")
    if bool(wp) != bool(hp):
        raise ValueError("render_dim: width_param and height_param go together (one `unpack` feeds both)")
    if bool(wp) != bool(param_stages):
        raise ValueError("render_dim: width_param/height_param need param_stages (the pix nodes that receive them), and "
                         "param_stages needs the two param names")
    declared = {p["name"]: p for p in params}
    for nm in (wp, hp):
        if nm and (nm not in declared or declared[nm].get("type") != "internal"):
            raise ValueError(f"render_dim: {nm!r} must be declared in params with type 'internal' "
                             f"(Vsynth drives it; it is not a control)")
    if wp and wp == hp:
        raise ValueError("render_dim: width_param and height_param must differ")
    chain_nodes = {n["id"]: n for n in pix_chain}
    if ds is not None:
        need = {"factor", "width_param", "height_param", "h_stage", "v_stage"}
        if not isinstance(ds, dict) or set(ds) != need:
            raise ValueError(f"render_dim downsample: a dict with exactly the keys {sorted(need)}, not {ds!r}")
        if not isinstance(ds["factor"], int) or isinstance(ds["factor"], bool) or ds["factor"] < 2:
            raise ValueError(f"render_dim downsample: factor must be an integer >= 2, not {ds['factor']!r}")
        if ds["width_param"] == ds["height_param"]:
            raise ValueError("render_dim downsample: width_param and height_param must differ")
        for nm in (ds["width_param"], ds["height_param"]):
            if nm not in declared or declared[nm].get("type") != "internal":
                raise ValueError(f"render_dim downsample: {nm!r} must be declared in params with type 'internal'")
        for key in ("h_stage", "v_stage"):
            ref = ds[key]
            if ref not in chain_id_to_obj:
                raise ValueError(f"render_dim downsample {key}: unknown node {ref!r} (pix_chain ids: {sorted(chain_id_to_obj)})")
            if "@adapt 0" not in chain_nodes[ref].get("pix_attrs", ""):
                raise ValueError(f"render_dim downsample {key}: node {ref!r} must set pix_attrs with '@adapt 0' "
                                 f"(its output size is set by a `dim` message)")
        if ds["h_stage"] == ds["v_stage"]:
            raise ValueError("render_dim downsample: h_stage and v_stage must be different nodes")

    def nodes(spec, what):
        items = [spec] if isinstance(spec, str) else list(spec)
        if not items or len(set(items)) != len(items) or not all(isinstance(i, str) and i for i in items):
            raise ValueError(f"render_dim {what}: a non-empty list of distinct node ids, not {spec!r}")
        out = []
        for ref in items:
            if ref == "primary":
                out.append(primary_obj_id)
            elif ref in chain_id_to_obj:
                out.append(chain_id_to_obj[ref])
            else:
                raise ValueError(f"render_dim {what}: unknown node {ref!r} (pix_chain ids: "
                                 f"{sorted(chain_id_to_obj)}, or 'primary')")
        return out

    if area is not None:
        need = {"texels", "width_param", "height_param", "param_stages", "stages"}
        if not isinstance(area, dict) or set(area) != need:
            raise ValueError(f"render_dim area: a dict with exactly the keys {sorted(need)}, not {area!r}")
        if not isinstance(area["texels"], int) or isinstance(area["texels"], bool) or area["texels"] < 256:
            raise ValueError(f"render_dim area: texels must be an integer >= 256, not {area['texels']!r}")
        if area["width_param"] == area["height_param"]:
            raise ValueError("render_dim area: width_param and height_param must differ")
        for nm in (area["width_param"], area["height_param"]):
            if nm not in declared or declared[nm].get("type") != "internal":
                raise ValueError(f"render_dim area: {nm!r} must be declared in params with type 'internal'")
        for ref in area["stages"]:
            if ref not in chain_nodes or "@adapt 0" not in chain_nodes[ref].get("pix_attrs", ""):
                raise ValueError(f"render_dim area: node {ref!r} must be a pix_chain node with '@adapt 0' in pix_attrs")
        area_dim = nodes(area["stages"], "area['stages']")
        area_par = nodes(area["param_stages"], "area['param_stages']")

    if isinstance(param_stages, dict):
        # per-Param targets (2026-10-30): width goes only to the stages that declare Param width, height likewise
        if set(param_stages) != {"width", "height"}:
            raise ValueError("render_dim param_stages as a dict needs exactly the keys 'width' and 'height' "
                             f"(the stages that get each Param), not {sorted(param_stages)}")
        pw_objs = nodes(param_stages["width"], "param_stages['width']")
        ph_objs = nodes(param_stages["height"], "param_stages['height']")
    else:
        pw_objs = ph_objs = nodes(param_stages, "param_stages") if param_stages else []
    s_objs = nodes(size_stages, "size_stages") if size_stages else []
    for ref in ([size_stages] if isinstance(size_stages, str) else size_stages):
        node = chain_nodes.get(ref)
        if ref == "primary" and "@adapt 0" not in (primary_pix_attrs or ""):
            raise ValueError("render_dim size_stages: 'primary' must set pix_attrs with '@adapt 0' (definition key "
                             "`pix_attrs` for a single-pix module, the primary node's `pix_attrs` in a pix_chain)")
        if node is not None and "@adapt 0" not in node.get("pix_attrs", ""):
            raise ValueError(f"render_dim size_stages: node {ref!r} must set pix_attrs with '@adapt 0' (with adapt on "
                             f"the output follows the INPUT and the `dim` message is ignored; see jit.gl.pix @adapt)")

    def box(i, text, nin, nout, rect, otypes=None):
        return {"box": {"id": f"obj-rd-{i}", "maxclass": "newobj", "patching_rect": rect, "text": text,
                        "numinlets": nin, "numoutlets": nout, "outlettype": otypes or [""] * nout}}

    def line(src, so, dst, di):
        ref = lambda o: o if isinstance(o, str) else f"obj-rd-{o}"
        return {"patchline": {"source": [ref(src), so], "destination": [ref(dst), di]}}

    boxes = [box(0, "r dim", 0, 1, [480.0, 320.0, 40.0, 22.0]),
             box(5, "loadbang", 1, 1, [620.0, 320.0, 60.0, 22.0], ["bang"]),
             box(6, "s trig_res", 1, 0, [620.0, 350.0, 70.0, 22.0], [])]
    lines = [line(5, 0, 6, 0)]
    for o in s_objs:
        lines.append(line(0, 0, o, 0))                       # r dim -> the pix: its output follows the render size
    if wp or ds or atlas or area:
        boxes += [box(1, "route dim", 1, 2, [530.0, 320.0, 60.0, 22.0]),
                  box(2, "unpack i i", 1, 2, [530.0, 350.0, 60.0, 22.0], ["int", "int"])]
        lines += [line(0, 0, 1, 0), line(1, 0, 2, 0)]
    if wp:
        boxes += [box(3, f"prepend param {wp}", 1, 1, [480.0, 380.0, 120.0, 22.0]),
                  box(4, f"prepend param {hp}", 1, 1, [610.0, 380.0, 120.0, 22.0])]
        lines += [line(2, 0, 3, 0), line(2, 1, 4, 0)]
        lines += [line(3, 0, o, 0) for o in pw_objs]
        lines += [line(4, 0, o, 0) for o in ph_objs]
    if area:
        n = area["texels"]
        # unpack fires H first (cold inlets of both exprs), then W: grid_h's box sits to the right of grid_w's so it
        # computes first and lands in pack's cold inlet before grid_w fires pack.
        boxes += [box(30, f"expr int(sqrt({n}. * $i1 / $i2) + 0.5)", 2, 1, [830.0, 620.0, 220.0, 22.0]),
                  box(31, f"expr int(sqrt({n}. * $i2 / $i1) + 0.5)", 2, 1, [1060.0, 620.0, 220.0, 22.0]),
                  box(32, f"prepend param {area['width_param']}", 1, 1, [830.0, 650.0, 140.0, 22.0]),
                  box(33, f"prepend param {area['height_param']}", 1, 1, [1060.0, 650.0, 140.0, 22.0]),
                  box(34, "pack 0 0", 2, 1, [830.0, 680.0, 60.0, 22.0]),
                  box(35, "prepend dim", 1, 1, [830.0, 710.0, 80.0, 22.0])]
        lines += [line(2, 1, 30, 1), line(2, 1, 31, 1), line(2, 0, 30, 0), line(2, 0, 31, 0),
                  line(31, 0, 33, 0), line(31, 0, 34, 1), line(30, 0, 32, 0), line(30, 0, 34, 0),
                  line(34, 0, 35, 0)]
        lines += [line(32, 0, o, 0) for o in area_par] + [line(33, 0, o, 0) for o in area_par]
        lines += [line(35, 0, o, 0) for o in area_dim]
    if atlas:
        # atlas_stages (2026-11-10, f_vf_erode): a state atlas is the render size with two planes stacked vertically, W x 2H.
        # unpack fires H (right) first: expr 2H lands in pack's cold right inlet, then W fires pack once.
        a_objs = nodes(atlas, "atlas_stages")
        for ref in atlas:
            if "@adapt 0" not in chain_nodes[ref].get("pix_attrs", ""):
                raise ValueError(f"render_dim atlas_stages: node {ref!r} must set pix_attrs with '@adapt 0'")
        boxes += [box(20, "expr $i1*2", 1, 1, [830.0, 500.0, 80.0, 22.0]),
                  box(21, "pack 0 0", 2, 1, [830.0, 530.0, 60.0, 22.0]),
                  box(22, "prepend dim", 1, 1, [830.0, 560.0, 80.0, 22.0])]
        lines += [line(2, 1, 20, 0), line(20, 0, 21, 1), line(2, 0, 21, 0), line(21, 0, 22, 0)]
        lines += [line(22, 0, o, 0) for o in a_objs]
    if ds:
        F, hs, vs = ds["factor"], chain_id_to_obj[ds["h_stage"]], chain_id_to_obj[ds["v_stage"]]
        # unpack fires its RIGHT outlet (H) first, then the left (W): H reaches every cold right inlet before W
        # reaches a hot left inlet, so each `pack` emits once with both values current.
        boxes += [box(10, f"expr max(1\\, $i1/{F})", 1, 1, [830.0, 380.0, 120.0, 22.0]),     # ow
                  box(11, f"expr max(1\\, $i1/{F})", 1, 1, [960.0, 380.0, 120.0, 22.0]),     # oh
                  box(12, f"prepend param {ds['width_param']}", 1, 1, [830.0, 410.0, 120.0, 22.0]),
                  box(13, f"prepend param {ds['height_param']}", 1, 1, [960.0, 410.0, 120.0, 22.0]),
                  box(14, "pack 0 0", 2, 1, [830.0, 440.0, 60.0, 22.0]),                        # ow, H   -> h_stage dim
                  box(15, "prepend dim", 1, 1, [830.0, 470.0, 80.0, 22.0]),
                  box(16, "pack 0 0", 2, 1, [960.0, 440.0, 60.0, 22.0]),                        # ow, oh  -> v_stage dim
                  box(17, "prepend dim", 1, 1, [960.0, 470.0, 80.0, 22.0])]
        lines += [line(2, 0, 10, 0), line(2, 1, 11, 0), line(2, 1, 14, 1),
                  line(10, 0, 12, 0), line(10, 0, 14, 0), line(10, 0, 16, 0),
                  line(11, 0, 13, 0), line(11, 0, 16, 1),
                  line(12, 0, hs, 0), line(13, 0, vs, 0),
                  line(14, 0, 15, 0), line(15, 0, hs, 0),
                  line(16, 0, 17, 0), line(17, 0, vs, 0)]
    return boxes, lines


def glyph_strip_boxes(defn):
    """"glyph_strips": one f_dial_glyphs.js jsui per panel row, a small glyph beside each control that is also its
    drag handle.  Ranges come from the params.  Returns boxes in the raw_boxes shape (ids obj-glyphs-N):

        "glyph_strips": [{"y": 95.0, "glyphs": [(control, glyph, x), ...]}, ...]

    A strip on one face of a panel_toggle panel says which with "page": "front" / "back", so it hides with it.
    y is the strip's top in the panel, x the left edge of the 28 x 12 glyph (both in panel pixels). A strip's
    optional "x" moves its left edge and "w" sets its width, to clear a control at the side.  Keep a strip clear of the controls,
    or it takes their clicks."""
    params = {p["name"]: p for p in defn["params"] if "min" in p}
    panel = defn.get("overrides", {}).get("panel", {}).get("presentation_rect")     # a hand-sized frame is narrower
    width = float(panel[2] if panel else defn["presentation_width"])
    boxes = []
    for r, strip in enumerate(defn["glyph_strips"]):
        args = []
        left = float(strip.get("x", 0.0))           # a strip starting right of 0 leaves what is left of it clickable
        for name, glyph, x in strip["glyphs"]:
            if name not in params:
                raise ValueError(f"glyph_strips: {name!r} is not a param with a range")
            args += [name, glyph, params[name]["min"], params[name]["max"], x - left, 0.0]
        span = float(strip.get("w", width - left))  # a narrower strip leaves what is right of it clickable
        boxes.append({"box": {"id": "obj-glyphs-%d" % r, "maxclass": "jsui", "filename": "f_dial_glyphs.js",
                              "jsarguments": args, "numinlets": 1, "numoutlets": 0, "border": 0,
                              "varname": "glyphs_%d" % r, "patching_rect": [400.0, 700.0 + r * 20.0, span, 12.0],
                              "presentation": 1, "presentation_rect": [left, strip["y"], span, 12.0]}})
    return boxes


def panel_graph_box(defn):
    """"panel_graph": the collapsible drawing under a panel -- one f_panel_graph.js jsui.

        "panel_graph": {"kind": "dynamics", "height": 100}

    kind is a key of DRAW in package/javascript/f_panel_graph.js; height is what opening adds. presentation_height
    (and a hand-sized `panel` frame) include the 12 px bar the module shows when closed.

    With "rect": [x, y, w, h] the drawing sits in the panel instead: no bar, never closed, and `height` is
    the height it is drawn at before being scaled into the rect."""
    pg = defn["panel_graph"]
    panel = defn.get("overrides", {}).get("panel", {}).get("presentation_rect")
    width = float(panel[2] if panel else defn["presentation_width"])
    closed = float(panel[3] if panel else defn["presentation_height"])
    args = [pg["kind"], closed, closed + pg["height"], width]
    if "rect" in pg:
        args = [pg["kind"], 0.0, float(pg["height"]), width, "inline"]
        x, y, w, h = (float(v) for v in pg["rect"])
    else:
        x, y, w, h = 0.0, closed - 12.0, width, 12.0 + pg["height"]
    return {"box": {"id": "obj-graph", "maxclass": "jsui", "filename": "f_panel_graph.js",
                    "jsarguments": args, "numinlets": 1, "numoutlets": 0,
                    "border": 0, "varname": "graph", "patching_rect": [400.0, 760.0, w, h],
                    "presentation": 1, "presentation_rect": [x, y, w, h]}}


def build(defn, debug=None, side_files=None):
    """Build a patcher dict from a definition. Pure: nothing is written to disk.

    Files the build also generates (today: the panel_toggle JS) are put into
    `side_files`, a {Path: str} dict the caller may pass in; main() writes them
    next to the patcher. Without it they are dropped, so a check or test that
    only wants the patcher can never overwrite a shipped file."""
    if side_files is None:
        side_files = {}
    if str(defn.get("archetype", "")).startswith("audio_"):
        built = build_audio(defn, debug=debug, side_files=side_files)  # audio branch: build/spec.md "Audio archetypes"
        apply_skin(built["patcher"]["boxes"])
        if "panel_graph" in defn:
            built["patcher"]["boxes"].append(panel_graph_box(defn))
        return built
    if "panel_graph" in defn:
        defn = dict(defn, raw_boxes=list(defn.get("raw_boxes", [])) + [panel_graph_box(defn)])
    if "glyph_strips" in defn:             # appended to raw_boxes, so they are placed and checked as those are
        defn = dict(defn, raw_boxes=list(defn.get("raw_boxes", [])) + glyph_strip_boxes(defn))
    name        = defn["name"]
    prefix      = defn["prefix"]
    title       = defn["title"]
    pw          = float(defn["presentation_width"])
    ph          = float(defn["presentation_height"])
    all_params  = defn["params"]
    mod_inlets  = defn.get("mod_inlets", [])
    outlets     = defn.get("outlets", [{"comment": "texture out"}])

    # render_trigger (source archetype): "rdraw" (default) adds an `r draw` box wired to the pix
    # as a per-frame render trigger; "inlet" omits it, so the module renders only when the
    # texture arriving at its main inlet (routepass out 0) drives the pix.  Finished modules
    # such as f_vf_vortex ship that way (build_cleanup T013, Matt 2026-10-05).
    render_trigger = defn.get("render_trigger", "rdraw")
    if render_trigger not in ("rdraw", "inlet"):
        raise ValueError(f'render_trigger must be "rdraw" or "inlet", not {render_trigger!r}')
    if render_trigger == "inlet" and defn.get("archetype") != "source":
        raise ValueError('render_trigger "inlet" applies to the source archetype only')

    # route_bypass: the `bypass 1` control message is routed to the bypass jsui, as in the nine
    # oldest modules.  Off by default: generated modules do not route it (skills/vsynth-bpatcher
    # decision 2026-09-23); the key exists so the oldest modules reproduce from their definitions.
    route_bypass = defn.get("route_bypass", False)
    if not isinstance(route_bypass, bool):
        raise ValueError(f"route_bypass must be True or False, not {route_bypass!r}")
    rb = 1 if route_bypass else 0    # route outlet offset: outlet 0 is `bypass` when it is routed

    # route_first: the control inlet feeds the `route` and the route's unmatched (reject) outlet
    # feeds `routepass`, the reverse of the default (inlet -> routepass -> route).  f_grain ships
    # that way; no other module does.  Adds the reject outlet to the route box.
    route_first = defn.get("route_first", False)
    if not isinstance(route_first, bool):
        raise ValueError(f"route_first must be True or False, not {route_first!r}")

    # route_reject_to_pix: the route's reject (unmatched) outlet feeds the primary pix's inlet 0, so
    # messages no route token claims reach the pix.  The oldest modules ship that way.  It uses the
    # reject outlet, so it cannot be combined with route_first.
    route_reject_to_pix = defn.get("route_reject_to_pix", False)
    if not isinstance(route_reject_to_pix, bool):
        raise ValueError(f"route_reject_to_pix must be True or False, not {route_reject_to_pix!r}")
    if route_reject_to_pix and route_first:
        raise ValueError("route_reject_to_pix and route_first both use the route's reject outlet")

    # pix_context: how the jit.gl.pix object text names its context, "arg" (default) or "drawto".
    pix_context = defn.get("pix_context", "arg")
    if pix_context not in ("arg", "drawto"):
        raise ValueError(f'pix_context must be "arg" or "drawto", not {pix_context!r}')

    # legacy: state of objects that were re-created in Max, kept so a patch can stay byte-faithful
    # instead of being regenerated: {"pix_varname": str, "autopattr_varname": str,
    # "bypass_jsui_saved": dict, "control_valueof": {param: {valueof key: value or None}},
    # "control_box": {param: {box property: value or None}},
    # "element_valueof" / "element_box": the same for ANY generated element by its override key
    # ("aberration.range_menu", "panel_toggle"), applied after `overrides`}.  The pix
    # varname is also what every control's param_connect names (that is how Max wrote it).
    # `control_valueof` patches a control's saved `valueof` (None removes a key): leftovers such as a
    # default shortname or a missing initial value.  Default-off; delete an entry when the module is
    # next regenerated.
    legacy = defn.get("legacy", {})
    if not isinstance(legacy, dict):
        raise ValueError(f"legacy must be a dict, not {legacy!r}")
    unknown = sorted(set(legacy) - {"pix_varname", "autopattr_varname", "bypass_jsui_saved", "control_valueof", "control_box",
                              "element_valueof", "element_box"})
    if unknown:
        raise ValueError(f"legacy: unknown key(s) {unknown} (allowed: pix_varname, autopattr_varname, "
                         f"bypass_jsui_saved, control_valueof, control_box, element_valueof, element_box)")
    cvo = legacy.get("control_valueof", {})
    if not isinstance(cvo, dict) or not all(isinstance(k, str) and isinstance(v, dict) for k, v in cvo.items()):
        raise ValueError("legacy.control_valueof must be {param name: {valueof key: value}}")
    no_param = sorted(set(cvo) - {p["name"] for p in defn["params"]})
    if no_param:
        raise ValueError(f"legacy.control_valueof names params that do not exist: {no_param}")
    cbx = legacy.get("control_box", {})
    if not isinstance(cbx, dict) or not all(isinstance(k, str) and isinstance(v, dict) for k, v in cbx.items()):
        raise ValueError("legacy.control_box must be {param name: {box property: value}}")
    no_param = sorted(set(cbx) - {p["name"] for p in defn["params"]})
    if no_param:
        raise ValueError(f"legacy.control_box names params that do not exist: {no_param}")
    if any(k in ("id", "maxclass", "patching_rect", "patcher") for v in cbx.values() for k in v):
        raise ValueError("legacy.control_box cannot set id, maxclass, patching_rect or patcher")
    for lk in ("element_valueof", "element_box"):
        ev = legacy.get(lk, {})
        if not isinstance(ev, dict) or not all(isinstance(k, str) and isinstance(v, dict) and v for k, v in ev.items()):
            raise ValueError(f"legacy.{lk} must be {{element key: {{property: value}}}} (non-empty dicts)")
    for k in ("pix_varname", "autopattr_varname"):
        if k in legacy and (not isinstance(legacy[k], str) or not legacy[k]):
            raise ValueError(f"legacy.{k} must be a non-empty string, not {legacy[k]!r}")
    if "bypass_jsui_saved" in legacy and not isinstance(legacy["bypass_jsui_saved"], dict):
        raise ValueError("legacy.bypass_jsui_saved must be a dict")
    if "pix_varname" in legacy and defn.get("pix_chain"):
        raise ValueError("legacy.pix_varname applies to a single-pix module, not a pix_chain")

    # inlet_comment: the main inlet's comment, "texture / control" unless the module differs.
    inlet_comment = defn.get("inlet_comment", "texture / control")
    if not isinstance(inlet_comment, str):
        raise ValueError(f"inlet_comment must be a string, not {inlet_comment!r}")

    # pix_wire (per param): False = the control gets its route outlet and widget but no attrui
    # and no cord to a pix; the module wires it itself via raw_boxes/raw_lines (f_grain's
    # `persistence` feeds the era-clock chain, not a Param).
    for p in defn["params"]:
        if "pix_wire" in p and not isinstance(p["pix_wire"], bool):
            raise ValueError(f"param '{p['name']}': pix_wire must be True or False, not {p['pix_wire']!r}")

    # route_name (per param): the message the control answers to, when it is not the param's name.
    # It is a route token, so it must be one word, unique, and not `bypass` (reserved).
    tokens = [route_token(p) for p in all_params if p["type"] in ("float", "int", "menu", "text_button",
                                                                   "header_toggle", "raw_ui", "gate_button")]
    for p in all_params:
        if "route_name" in p:
            t = p["route_name"]
            if not isinstance(t, str) or t != t.strip() or len(t.split()) != 1:
                raise ValueError(f"param '{p['name']}': route_name must be a single word, not {t!r}")
            if t == "bypass":
                raise ValueError(f"param '{p['name']}': route_name cannot be 'bypass' (reserved for the bypass toggle)")
    dup = sorted({t for t in tokens if tokens.count(t) > 1})
    if dup:
        raise ValueError(f"route tokens must be unique, but {dup} appear more than once "
                         f"(a param's name, or its route_name)")

    # mod_inlets "tag" (2026-11-01, f_weave; ideas/named_mod_textures.md): a modulation texture that arrives
    # on the module's MAIN inlet, tagged with a name (`<tag> jit_gl_texture <name>`, made upstream with
    # `prepend <tag>`).  A tagged entry gets no outer inlet; a `route <tags>` fed by the scalar route's reject
    # outlet strips the tag and hands each texture to its own vs_inState -> pix inlet.  Default-off and loud.
    tags = []                                                  # [(mod_inlets index, tag)]
    for i_, mi_ in enumerate(mod_inlets or []):
        if "tag" not in mi_:
            continue
        t_ = mi_["tag"]
        if not isinstance(t_, str) or not t_ or t_ != t_.strip() or len(t_.split()) != 1:
            raise ValueError(f"mod_inlets[{i_}].tag must be a single word, not {t_!r}")
        tags.append((i_, t_))
    if tags:
        if route_first or route_reject_to_pix:
            raise ValueError("mod_inlets tag uses the route's reject outlet, so it cannot be combined with "
                             "route_first or route_reject_to_pix")
        if defn.get("driving_inlet", False) and tags[0][0] == 0:
            raise ValueError("mod_inlets[0] is the driving texture under driving_inlet; it cannot carry a tag")
        tag_names = [t_ for _, t_ in tags]
        dup_tags = sorted({t_ for t_ in tag_names if tag_names.count(t_) > 1})
        if dup_tags:
            raise ValueError(f"mod_inlets tags must be unique, but {dup_tags} appear more than once")
        clash = sorted(set(tag_names) & (set(tokens) | {"bypass"}))
        if clash:
            raise ValueError(f"mod_inlets tag {clash} is also a route token (a param name, route_name or `bypass`): "
                             f"a tagged texture would be claimed by the scalar route first")

    # Validate: vs_instate:False and state_param are mutually exclusive
    for mi in mod_inlets:
        if not mi.get("vs_instate", True) and mi.get("state_param"):
            raise ValueError(f"mod_inlet '{mi.get('label')}': vs_instate:False and state_param are mutually exclusive")

    # Separate param types
    ui_params       = [p for p in all_params if p["type"] in ("float", "int", "menu", "text_button")]
    header_toggles  = [p for p in all_params if p["type"] == "header_toggle"]
    internal_params = [p for p in all_params if p["type"] == "internal"]
    # raw_ui: reserves a route outlet (dispatched by name) but generates NO
    # dial/label/attrui/pix-wire — the param's UI and downstream wiring are
    # supplied verbatim via definition.py's raw_boxes/raw_lines instead.
    # Added 2026-07-15 for f_lens's tilt-shift params, which have real UI
    # and route dispatch but target a secondary non-primary object
    # (jit.fx.cf.tiltshift) via bespoke per-param transform logic (e.g.
    # lens_tiltcenter.js combining tilt_axis+tilt_pos) that doesn't fit a
    # generic "downstream target" schema. See ideas/build_patcher_schema_gaps.md.
    # A gate_button shares their slot, in definition order, so a raw_ui after it keeps its route outlet.
    raw_ui_params   = [p for p in all_params if p["type"] in ("raw_ui", "gate_button")]
    gate_buttons    = [p for p in all_params if p["type"] == "gate_button"]
    # bypass is handled separately

    # Route param names = ui params + header toggles + raw_ui params (in that
    # order) — raw_ui params still need a route outlet, just no generated UI.
    route_params = ui_params + header_toggles + raw_ui_params

    # bypass IDs — placed after all per-param objects
    bp_jsui_id = bypass_jsui_id(len(ui_params))
    bp_pre_id  = bypass_pre_id(len(ui_params))

    # ---------------------------------------------------------------------------
    # Pix box(es) — single-pix or pix_chain path
    # ---------------------------------------------------------------------------
    pix_chain = defn.get("pix_chain")

    if pix_chain:
        # Multi-pix path
        def_dir = Path(defn.get("_def_path", ".")).parent
        chain_boxes, chain_lines, primary_obj_id, primary_node, chain_id_to_obj = build_pix_chain(defn, def_dir, chain_id_base(len(ui_params)))
        object_name = primary_node["name"]   # @name of primary pix — used for param_connect
        archetype   = defn.get("archetype", "processor")
        pix_boxes_to_add = chain_boxes
        extra_pix_lines  = chain_lines
    else:
        # Single-pix path (existing behavior)
        object_name = defn["object_name"]
        archetype   = defn["archetype"]
        codebox     = defn["codebox"]
        pix_type    = defn.get("pix_type", None)
        driving_inlet = defn.get("driving_inlet", False)
        primary_obj_id   = OBJ_PIX
        pix_boxes_to_add = [pix_box(prefix, object_name, codebox, archetype,
                                    mod_inlets, pix_type, outlets,
                                    adapt=defn.get("pix_adapt", False),
                                    driving_inlet=driving_inlet,
                                    render_trigger=render_trigger,
                                    pix_context=pix_context,
                                    varname=legacy.get("pix_varname"),
                                    pix_attrs=defn.get("pix_attrs"))]
        extra_pix_lines  = []
        chain_id_to_obj  = {}

    # ---------------------------------------------------------------------------
    # Multi-stage schema keys (build_cleanup T016/T017, 2026-10-05).  All default-off.
    #   pix_target: str | list   a param drives one stage, or several (the first one is the stage
    #                            its widget's param_connect names; each further one gets an extra
    #                            attrui fed from the widget)
    #   ui: False (per param)    a route token and an attrui with no widget, label or panel slot
    #   inlet_fanout             the module's texture inlet reaches several stages (see below)
    #   draw_triggers            stages that take a bang from `r draw` on inlet 0
    #   bypass_mode: "param"     the bypass toggle drives a codebox Param, not the native @bypass
    # A node reference is a pix_chain node id or the id of a raw_boxes object; anything else is loud.
    # ---------------------------------------------------------------------------
    raw_ids = {b["box"]["id"] for b in defn.get("raw_boxes", [])}

    def node_ref(ref, what):
        if not isinstance(ref, str) or not ref:
            raise ValueError(f"{what}: a node reference must be a non-empty string, not {ref!r}")
        if ref in chain_id_to_obj:
            return chain_id_to_obj[ref]
        if ref in raw_ids:
            return ref
        raise ValueError(f"{what}: unknown node {ref!r} (pix_chain ids: {sorted(chain_id_to_obj)}; "
                         f"raw_boxes ids: {sorted(raw_ids)})")

    def node_refs(spec, what):
        """str | list of str -> list of object ids (non-empty, no repeats)."""
        items = [spec] if isinstance(spec, str) else spec
        if not isinstance(items, list) or not items:
            raise ValueError(f"{what}: must be a node id or a non-empty list of node ids, not {spec!r}")
        out = [node_ref(r, what) for r in items]
        if len(set(out)) != len(out):
            raise ValueError(f"{what}: repeats a node ({spec!r})")
        return out

    def pix_targets_of(p):
        """The object ids a param drives: [primary] by default, else its pix_target node(s)."""
        pt = p.get("pix_target")
        if pt is None:
            return [primary_obj_id]
        if isinstance(pt, str):                       # the single-id form, unchanged: a chain id, else a literal id
            return [chain_id_to_obj.get(pt, pt)]
        return node_refs(pt, f"param '{p['name']}': pix_target")

    for p in all_params:
        if "ui" in p and not isinstance(p["ui"], bool):
            raise ValueError(f"param '{p['name']}': ui must be True or False, not {p['ui']!r}")
        if p.get("ui") is False and p["type"] not in ("float", "int"):
            raise ValueError(f"param '{p['name']}': ui False applies to float and int params only")
        if isinstance(p.get("pix_target"), list):
            pix_targets_of(p)                         # validates the list
        # T019 (f_vf_seeds): one attrui reaching several stages, an attrui bound to another attribute
        # than the param's name, and a range menu read from another outlet
        if "pix_shared_attrui" in p:
            if not isinstance(p["pix_shared_attrui"], bool):
                raise ValueError(f"param '{p['name']}': pix_shared_attrui must be True or False, "
                                 f"not {p['pix_shared_attrui']!r}")
            if p["pix_shared_attrui"] and not (isinstance(p.get("pix_target"), list) and len(p["pix_target"]) > 1):
                raise ValueError(f"param '{p['name']}': pix_shared_attrui needs a pix_target list of "
                                 f"two or more stages")
            if p["pix_shared_attrui"] and (p.get("ui") is False or p.get("pix_wire", True) is False):
                raise ValueError(f"param '{p['name']}': pix_shared_attrui cannot be combined with "
                                 f"ui False or pix_wire False")
        if "pix_attr" in p:
            if not isinstance(p["pix_attr"], str) or not p["pix_attr"].isidentifier():
                raise ValueError(f"param '{p['name']}': pix_attr must be an attribute name, not {p['pix_attr']!r}")
            if p["pix_attr"] == p["name"]:
                raise ValueError(f"param '{p['name']}': pix_attr equals the param name; drop it")
            if p.get("pix_wire", True) is False:
                raise ValueError(f"param '{p['name']}': pix_attr needs an attrui; not with pix_wire False")
        if "range_menu_outlet" in p:
            if not p.get("range_tiers"):
                raise ValueError(f"param '{p['name']}': range_menu_outlet applies to a param with range_tiers")
            if p["range_menu_outlet"] not in (0, 1, 2) or isinstance(p["range_menu_outlet"], bool):
                raise ValueError(f"param '{p['name']}': range_menu_outlet must be 0, 1 or 2 (the "
                                 f"live.menu's outlets), not {p['range_menu_outlet']!r}")

    def extra_stages(p):
        """The stages of a pix_target list that get an attrui of their own (none when shared)."""
        return [] if p.get("pix_shared_attrui") else pix_targets_of(p)[1:]

    # mod_inlets "fanout" / "state_nodes" (T019): a mod inlet's texture, and its connected-flag prepend,
    # reach several stages instead of the primary pix.
    mod_fan = {}
    for i_, mi_ in enumerate(mod_inlets or []):
        what = f"mod_inlets[{i_}]"
        unknown = set(mi_) - {"label", "vs_instate", "state_param", "fanout", "state_nodes", "tag", "static", "type"}
        if unknown:
            raise ValueError(f"{what}: unknown key(s) {sorted(unknown)}")
        if "static" in mi_:
            st = mi_["static"]
            others = sorted(set(mi_) - {"label", "static"})
            if others:
                raise ValueError(f"{what}: a static entry takes only label and static, not {others}")
            if defn.get("driving_inlet", False) and i_ == 0:
                raise ValueError(f"{what}: the driving texture cannot be static")
            if not isinstance(st, dict) or set(st) - STATIC_KEYS or "file" not in st or "dim" not in st:
                raise ValueError(f"{what}.static must be a dict with file and dim (and optional planes, type), not {st!r}")
            f_ = st["file"]
            if not isinstance(f_, str) or not f_ or len(f_.split()) != 1 or "/" in f_:
                raise ValueError(f"{what}.static.file must be a bare file name without spaces, not {f_!r}")
            d_ = st["dim"]
            if not (isinstance(d_, (list, tuple)) and len(d_) == 2 and all(isinstance(v, int) and v > 0 for v in d_)):
                raise ValueError(f"{what}.static.dim must be two positive ints, not {d_!r}")
            if st.get("type", "char") not in ("char", "long", "float32", "float64"):
                raise ValueError(f"{what}.static.type must be char, long, float32 or float64, not {st.get('type')!r}")
            if st.get("planes", 4) not in (1, 2, 3, 4):
                raise ValueError(f"{what}.static.planes must be 1 to 4, not {st.get('planes')!r}")
            if not (Path(__file__).parent.parent / "package" / "media" / f_).exists():
                raise ValueError(f"{what}.static.file {f_!r} is not in package/media/")
        if "fanout" in mi_:
            fo = mi_["fanout"]
            if (not isinstance(fo, list) or not fo
                    or not all(isinstance(t, (list, tuple)) and len(t) == 2 and isinstance(t[1], int)
                               and not isinstance(t[1], bool) and t[1] >= 0 for t in fo)):
                raise ValueError(f"{what}.fanout must be a non-empty list of [node, inlet] pairs")
            mod_fan.setdefault(i_, {})["texture"] = [(node_ref(n_, f"{what}.fanout"), k_) for n_, k_ in fo]
        if "state_nodes" in mi_:
            if not mi_.get("state_param"):
                raise ValueError(f"{what}.state_nodes needs a state_param (it names where the "
                                 f"`prepend param <state_param>` goes)")
            sn = mi_["state_nodes"]
            if not isinstance(sn, list):
                raise ValueError(f"{what}.state_nodes must be a list of node ids ([] = nowhere), not {sn!r}")
            targets_ = [node_ref(n_, f"{what}.state_nodes") for n_ in sn]
            if len(set(targets_)) != len(targets_):
                raise ValueError(f"{what}.state_nodes repeats a node ({sn!r})")
            mod_fan.setdefault(i_, {})["state"] = targets_

    inlet_fanout = defn.get("inlet_fanout")
    fan_texture, fan_state, fan_param = [], [], "src_mode"
    if inlet_fanout is not None:
        if not isinstance(inlet_fanout, dict) or set(inlet_fanout) - {"texture", "state", "state_param"}:
            raise ValueError("inlet_fanout must be {'texture': [[node, inlet], ...], 'state': [node, ...], "
                             f"'state_param': name}}, not {inlet_fanout!r}")
        tex = inlet_fanout.get("texture")
        if (not isinstance(tex, list) or (not tex and inlet_fanout != {"texture": []})      # [] alone: a texture here goes nowhere
                or not all(isinstance(t, (list, tuple)) and len(t) == 2 and isinstance(t[1], int) for t in tex)):
            raise ValueError("inlet_fanout.texture must be a non-empty list of [node, inlet] pairs")
        fan_texture = [(node_ref(n_, "inlet_fanout.texture"), i_) for n_, i_ in tex]
        fan_state = node_refs(inlet_fanout["state"], "inlet_fanout.state") if inlet_fanout.get("state") else []
        fan_param = inlet_fanout.get("state_param", "src_mode")
        if not isinstance(fan_param, str) or not fan_param.isidentifier():
            raise ValueError(f"inlet_fanout.state_param must be a Param name, not {fan_param!r}")

    draw_triggers = defn.get("draw_triggers")
    draw_targets = node_refs(draw_triggers, "draw_triggers") if draw_triggers is not None else []

    # bypass_mode "param": jsui -> `prepend param <bypass_param>` -> the target stage(s); the target's
    # codebox must declare that Param (else the toggle would silently do nothing).  The Param is never
    # named `bypass`: that is the native attribute, and the whole point of this mode is to avoid it.
    bypass_mode = defn.get("bypass_mode", "native")
    if bypass_mode not in ("native", "param"):
        raise ValueError(f'bypass_mode must be "native" or "param", not {bypass_mode!r}')
    bypass_param = defn.get("bypass_param", "bypass_gate")
    bypass_targets = [primary_obj_id]
    if bypass_mode == "native":
        if "bypass_param" in defn:
            raise ValueError('bypass_param applies to bypass_mode "param" only')
        if "bypass_target" in defn:
            # native, several stages (T019, f_vf_seeds): the toggle's attrui @bypass is wired to each
            # listed stage instead of only the primary
            bypass_targets = node_refs(defn["bypass_target"], "bypass_target")
    else:
        if not isinstance(bypass_param, str) or not bypass_param.isidentifier() or bypass_param == "bypass":
            raise ValueError(f"bypass_param must be a Param name other than 'bypass', not {bypass_param!r}")
        if "bypass_target" in defn:
            bypass_targets = node_refs(defn["bypass_target"], "bypass_target")
        # find each target's codebox text (single pix: the definition's; chain node: its .gen file)
        codes = {}
        if pix_chain:
            for nd in pix_chain:
                oid = chain_id_to_obj[nd["id"]]
                gp = nd.get("gen", "")
                if "gen_code" in nd:
                    codes[oid] = nd["gen_code"]
                else:
                    codes[oid] = "" if gp == "pass" else (Path(defn.get("_def_path", ".")).parent / gp).read_text()
        else:
            codes[primary_obj_id] = defn["codebox"]
        for oid in bypass_targets:
            if oid in codes and not re.search(rf"\bParam\s+{re.escape(bypass_param)}\s*\(", codes[oid]):
                raise ValueError(f"bypass_mode 'param': the codebox of {oid} does not declare "
                                 f"`Param {bypass_param}(...)`, so the toggle would do nothing")

    # Build boxes — pix must come before bypass jsui (param_connect dependency)
    boxes = []
    boxes.append(inlet_box(inlet_comment))
    boxes.extend(outlet_boxes(outlets))
    boxes.append(routepass_box())
    boxes.append(route_box(route_params, route_bypass, route_first or route_reject_to_pix or bool(tags)))
    boxes.extend(pix_boxes_to_add)
    boxes.append(autopattr_box(prefix, legacy.get("autopattr_varname")))
    boxes.append(panel_box(pw, ph, border_color_for(defn.get("signal_type"))))
    boxes.append(title_box(title, title_x(defn)))
    signal_type = defn.get("signal_type")
    if signal_type:
        button_x = defn.get("overrides", {}).get("bypass_jsui", {}).get("presentation_rect", [pw - 22.0])[0]
        if header_toggles:                 # the title-bar toggles sit left of bypass: end the type label left of them
            button_x = min(button_x, header_toggle_rects(header_toggles, pw)[0][0])
        boxes.append(signal_type_box(signal_type, button_x))
    title_y = defn.get("overrides", {}).get("title", {}).get("presentation_rect", [0.0, 0.0])[1]
    boxes.extend(dot_boxes(defn, title_y))
    boxes.extend(modulesize_boxes())

    panel_toggle = defn.get("panel_toggle")
    if panel_toggle:
        pt = dict(panel_toggle)
        pt.setdefault("js_filename", f"{prefix}_toggle.js")
        boxes.extend(panel_toggle_boxes(pt, pw))
        # The generated per-module toggle JS is a side file: recorded for
        # main() to write, never written here (build() is pure). Path is
        # relative to this script (build/../package/javascript/), not cwd.
        pages = {side: ["glyphs_%d" % r for r, s in enumerate(defn.get("glyph_strips", [])) if s.get("page") == side]
                 for side in ("front", "back")}
        js_content = panel_toggle_js_content(pt.get("front", []), pt.get("back", []), pages["front"], pages["back"])
        js_path = Path(__file__).parent.parent / "package" / "javascript" / pt["js_filename"]
        side_files[js_path] = js_content

    if archetype == "dual" or fan_texture:
        boxes.extend(instate_boxes(fan_param, with_pre=(inlet_fanout is None or bool(fan_state))))

    # r draw — the source archetype's render trigger, and/or per-stage draw_triggers
    OBJ_RDRAW = "obj-20a"
    if (archetype == "source" and render_trigger == "rdraw") or draw_targets:
        boxes.append(box(OBJ_RDRAW,
            maxclass="newobj", numinlets=0, numoutlets=1, outlettype=[""],
            patching_rect=[400.0, 30.0, 50.0, 22.0], text="r draw"))

    # Modulation inlet boxes (inlet + optional vs_inState per mod inlet, plus state prepends)
    if mod_inlets:
        boxes.extend(mod_inlet_boxes(mod_inlets, driving_inlet=defn.get("driving_inlet", False)))
        boxes.extend(mod_state_pre_boxes(mod_inlets))
    if tags:                                   # the tag demux: `<tag> jit_gl_texture <name>` -> `jit_gl_texture <name>`
        boxes.append(box(TAG_DEMUX,
            maxclass="newobj", numinlets=1, numoutlets=len(tags) + 1, outlettype=[""] * (len(tags) + 1),
            patching_rect=[400.0, 120.0, 200.0, 22.0], text="route " + " ".join(t_ for _, t_ in tags)))

    # Per-param boxes (grid — float and int only).  A control's param_connect names the pix it
    # drives: the @name of its `pix_target` node when that is a pix_chain node (f_vf_advect's
    # `separate` / `mode` drive the pass pix), else the primary pix.  A raw-object pix_target
    # (f_lens) has no known @name here and keeps the primary's, as before.
    chain_names = {nd["id"]: nd["name"] for nd in (pix_chain or [])}
    connect_name = legacy.get("pix_varname", object_name)            # what param_connect names
    extra_attruis = []                         # (attrui id, param index, target obj id): pix_target lists
    for n, p in enumerate(ui_params):
        pt_ = p.get("pix_target")
        pname = chain_names.get(pt_[0] if isinstance(pt_, list) else pt_, connect_name)   # the pix this control drives
        if p.get("ui") is False and p.get("pix_wire", True) is False:
            continue        # route token only: no widget, no attrui, no cord; the module wires the outlet itself (f_wavetable's sync messages)
        if p.get("ui") is False:
            # route token + attrui, no widget / label / panel slot (f_vf_fluid's `taps`); the attrui
            # carries the param's varname so a route token still has a box of its name to reach
            attr_ = attrui_box(param_pre_id(n), p.get("pix_attr", p["name"]), 50.0 + n * 50.0, 170.0 + n * 30.0)
            attr_["box"]["varname"] = p["name"]
            boxes.append(attr_)
            for extra in extra_stages(p):
                aid = f"obj-{700 + len(extra_attruis)}"
                boxes.append(attrui_box(aid, p.get("pix_attr", p["name"]), 400.0, 170.0 + 30.0 * len(extra_attruis)))
                extra_attruis.append((aid, n, extra))
            continue
        if p["type"] == "float" and p.get("widget") == "numbox":
            # opt-in override for the library's mix/dry-wet crossfade
            # convention (vsynth-bpatcher/SKILL.md) -- live.numbox instead
            # of the float-param default live.dial
            boxes.append(numbox_box(n, p, pname))
        elif p["type"] == "float":
            boxes.append(dial_box(n, p, pname))
        elif p["type"] == "int":
            boxes.append(numbox_box(n, p, pname))
        elif p["type"] == "menu":
            boxes.append(menu_box(n, p, pname))
        elif p["type"] == "text_button":
            boxes.append(text_button_box(n, p, pname))
        if p["name"] in cvo:                       # legacy.control_valueof: patch the saved valueof
            vo = boxes[-1]["box"]["saved_attribute_attributes"]["valueof"]
            for k, v in cvo[p["name"]].items():
                if v is None:
                    vo.pop(k, None)
                else:
                    vo[k] = copy.deepcopy(v)
        if p["name"] in cbx:                       # legacy.control_box: patch top-level box properties
            for k, v in cbx[p["name"]].items():
                if v is None:
                    boxes[-1]["box"].pop(k, None)
                else:
                    boxes[-1]["box"][k] = copy.deepcopy(v)
        if p.get("pix_wire", True):
            boxes.append(attrui_box(param_pre_id(n), p.get("pix_attr", p["name"]),
                                    50.0 + n * 50.0, 170.0 + n * 30.0))
            for extra in extra_stages(p):           # pix_target list: one more attrui per further stage
                aid = f"obj-{700 + len(extra_attruis)}"
                boxes.append(attrui_box(aid, p.get("pix_attr", p["name"]), 400.0, 170.0 + 30.0 * len(extra_attruis)))
                extra_attruis.append((aid, n, extra))
        if p["type"] != "text_button" and not ("label" in p and p["label"] is None):
            boxes.append(label_box(n, p))   # "label": None = no label box (a shared or hand-made label)
        if p.get("range_tiers"):
            boxes.extend(range_tier_boxes(n, p))

    # Header toggle boxes (e.g. proc_mode) — rendered in header, wired via route. Like a dial, a header
    # toggle may name ONE pix_target stage (2026-10-25, f_wc' Freeze drives nl); default: primary.
    for k, (p, rect_) in enumerate(zip(header_toggles, header_toggle_rects(header_toggles, pw))):
        if isinstance(p.get("pix_target"), list):
            raise ValueError(f"header_toggle '{p['name']}': pix_target must be one stage, not a list")
        ht_name = chain_names.get(p.get("pix_target"), connect_name)     # the pix this toggle drives
        boxes.append(header_toggle_box(k, p, ht_name, rect_))
        boxes.append(attrui_box(header_toggle_pre_id(k), p.get("pix_attr", p["name"]), 500.0 + 160.0 * k, 230.0))

    # bypass jsui and prepend LAST — must come after pix in boxes list
    boxes.append(bypass_jsui_box(bp_jsui_id, object_name, pw, legacy.get("bypass_jsui_saved")))
    if bypass_mode == "param":
        # not the native attribute: a `prepend param <name>` that sets a codebox Param (T017)
        ptxt = f"prepend param {bypass_param}"
        boxes.append(box(bp_pre_id, maxclass="newobj", numinlets=1, numoutlets=1, outlettype=[""],
                         patching_rect=[400.0, 60.0, len(ptxt) * 5.24, 22.0], text=ptxt))
    else:
        boxes.append(bypass_attrui_box(bp_pre_id))

    # Build patchlines
    lines = []

    # inlet → routepass (route_first: inlet → route)
    lines.append(wire(OBJ_INLET, 0, OBJ_ROUTE if route_first else OBJ_ROUTEPASS, 0))

    if inlet_fanout is not None and not fan_texture:
        pass                                      # a control-only inlet (f_crack): no cord from routepass out0
    elif inlet_fanout is not None:
        # routepass out0 → vs_inState → the stages in inlet_fanout.texture (cold inlets); vs_inState's
        # connected flag → prepend param <state_param> → inlet 0 of each stage in inlet_fanout.state
        lines.append(wire(OBJ_ROUTEPASS, 0, OBJ_INSTATE, 0))
        for node_, inlet_ in fan_texture:
            lines.append(wire(OBJ_INSTATE, 0, node_, inlet_))
        if fan_state:
            lines.append(wire(OBJ_INSTATE, 1, OBJ_SRCMODE_PRE, 0))
            for node_ in fan_state:
                lines.append(wire(OBJ_SRCMODE_PRE, 0, node_, 0))
    elif archetype == "dual":
        # routepass out0 → vs_inState → primary pix
        lines.append(wire(OBJ_ROUTEPASS, 0, OBJ_INSTATE, 0))
        lines.append(wire(OBJ_INSTATE, 0, primary_obj_id, 0))
        lines.append(wire(OBJ_INSTATE, 1, OBJ_SRCMODE_PRE, 0))
        lines.append(wire(OBJ_SRCMODE_PRE, 0, primary_obj_id, 0))
    elif archetype == "source":
        # routepass out0 → primary pix (texture trigger) — suppressed when
        # driving_inlet + mod_inlets are present, since mod_inlet_lines()
        # already sources mod_inlets[0] from OBJ_ROUTEPASS directly (this
        # avoids double-feeding pix inlet 0 from two separate wires)
        if not (defn.get("driving_inlet", False) and mod_inlets):
            lines.append(wire(OBJ_ROUTEPASS, 0, primary_obj_id, 0))
        # r draw → pix inlet 0 (render trigger for self-generating patches)
        if render_trigger == "rdraw":
            lines.append(wire("obj-20a", 0, primary_obj_id, 0))
    else:
        # routepass out0 → primary pix
        lines.append(wire(OBJ_ROUTEPASS, 0, primary_obj_id, 0))

    # draw_triggers: `r draw` → inlet 0 of each listed stage (once per frame; f_vf_fluid)
    for node_ in draw_targets:
        w_ = wire(OBJ_RDRAW, 0, node_, 0)
        if w_ not in lines:                       # the source archetype may already feed the primary
            lines.append(w_)

    # route_reject_to_pix: the route's reject outlet → the primary pix
    if route_reject_to_pix:
        lines.append(wire(OBJ_ROUTE, len(route_params) + rb, primary_obj_id, 0))

    # mod_inlets tag: the route's reject outlet → the tag demux
    if tags:
        lines.append(wire(OBJ_ROUTE, len(route_params) + rb, TAG_DEMUX, 0))

    # routepass out2 (unmatched) → route (route_first: route's reject outlet → routepass)
    if route_first:
        lines.append(wire(OBJ_ROUTE, len(route_params) + rb, OBJ_ROUTEPASS, 0))
    else:
        lines.append(wire(OBJ_ROUTEPASS, 2, OBJ_ROUTE, 0))

    # primary pix outN → outletN (one wire per outlet), unless overridden.
    # outlet_source_override: {outlet_index: raw_object_id} — when a raw_boxes
    # object sits between the primary pix and this outlet (e.g. f_lens's
    # tiltshift, downstream of lens_pix), skip the direct wire here; the
    # pix→raw-object and raw-object→outlet wires are supplied via raw_lines
    # instead. Added 2026-07-15, see raw_ui_params note above.
    outlet_overrides = defn.get("outlet_source_override", {})
    # outlet_source: {outlet_index: [node, node_outlet]} -- this outlet is fed by that stage's outlet
    # instead of the primary's (f_vf_seeds' seed coord comes from the merge stage; T019)
    outlet_source = defn.get("outlet_source", {})
    if not isinstance(outlet_source, dict):
        raise ValueError(f"outlet_source must be {{outlet_index: [node, node_outlet]}}, not {outlet_source!r}")
    chain_n_out = {nd_["id"]: nd_["n_outlets"] for nd_ in (pix_chain or [])}
    outlet_src_wires = {}
    for oi_, spec_ in outlet_source.items():
        if not isinstance(oi_, int) or isinstance(oi_, bool) or not 0 <= oi_ < len(outlets):
            raise ValueError(f"outlet_source: outlet {oi_!r} does not exist (the module has {len(outlets)})")
        if oi_ in outlet_overrides:
            raise ValueError(f"outlet_source: outlet {oi_} is also in outlet_source_override; give one")
        if (not isinstance(spec_, (list, tuple)) or len(spec_) != 2 or not isinstance(spec_[1], int)
                or isinstance(spec_[1], bool) or spec_[1] < 0):
            raise ValueError(f"outlet_source[{oi_}] must be [node, node_outlet], not {spec_!r}")
        if spec_[0] in chain_n_out and spec_[1] >= chain_n_out[spec_[0]]:
            raise ValueError(f"outlet_source[{oi_}]: node {spec_[0]!r} has {chain_n_out[spec_[0]]} "
                             f"outlet(s), not an outlet {spec_[1]}")
        outlet_src_wires[oi_] = (node_ref(spec_[0], f"outlet_source[{oi_}]"), spec_[1])
    for i in range(len(outlets)):
        if i in outlet_src_wires:
            lines.append(wire(outlet_src_wires[i][0], outlet_src_wires[i][1], outlet_obj_id(i), 0))
        elif i not in outlet_overrides:
            lines.append(wire(primary_obj_id, i, outlet_obj_id(i), 0))

    # modulation inlets → (vs_inState →) primary pix
    if mod_inlets:
        lines.extend(mod_inlet_lines(mod_inlets, driving_inlet=defn.get("driving_inlet", False),
                                     fan=mod_fan))

    # bypass jsui → prepend bypass → primary pix
    lines.append(wire(bp_jsui_id, 0, bp_pre_id, 0))
    for node_ in bypass_targets:                 # native: the primary pix; param mode: bypass_target
        lines.append(wire(bp_pre_id, 0, node_, 0))
    if route_bypass:                 # route's `bypass` outlet → the jsui, so the message flips the toggle
        lines.append(wire(OBJ_ROUTE, 0, bp_jsui_id, 0))

    # panel_toggle → js → thispatcher (reuses the same thispatcher object
    # modulesize already wires up for its own getattr flow — a thispatcher
    # object just executes whatever properly-formed message it receives,
    # regardless of source, so sharing it is safe)
    if panel_toggle:
        lines.append(wire(OBJ_PANEL_TOGGLE, 0, OBJ_PANEL_TOGGLE_JS, 0))
        lines.append(wire(OBJ_PANEL_TOGGLE_JS, 0, OBJ_THISPATCHER, 0))

    # cross-pix wires (pix_chain only)
    lines.extend(extra_pix_lines)

    # moduleSize chain
    lines.append(wire(OBJ_LOADBANG, 0, OBJ_GETATTR, 0))
    lines.append(wire(OBJ_GETATTR, 0, OBJ_THISPATCHER, 0))
    lines.append(wire(OBJ_THISPATCHER, 0, OBJ_ZLSLICE, 0))
    lines.append(wire(OBJ_ZLSLICE, 1, OBJ_PRETAM, 0))
    lines.append(wire(OBJ_PRETAM, 0, OBJ_MODULESIZE, 0))

    # route outlets → grid controls → prepends → primary pix (or a support
    # pix node, if the param declares "pix_target": "<chain node id>" —
    # added 2026-07-15 for f_lens halation, a pix_chain support node with
    # its own independently-dialed params, unlike the standard pix_chain
    # case where only the primary node is ever a param target)
    for n, p in enumerate(ui_params):
        # pix_target resolution: a pix_chain node id (looked up via
        # chain_id_to_obj) OR, if not found there, treated as a literal
        # object id directly — added 2026-07-15 to also support params
        # targeting a manually-declared raw_boxes object (e.g. f_lens's
        # halation pix), without requiring the primary pix itself to be
        # restructured into a pix_chain.
        target = pix_targets_of(p)[0]      # a pix_target list: the first stage; the rest get extra attruis
        if p.get("ui") is False and p.get("pix_wire", True) is False:
            continue                       # route token only
        if p.get("ui") is False:           # no widget: the route outlet feeds the attrui directly
            lines.append(wire(OBJ_ROUTE, n + rb, param_pre_id(n), 0))
            lines.append(wire(param_pre_id(n), 0, target, 0))
            continue
        lines.append(wire(OBJ_ROUTE, n + rb, param_obj_id(n), 0))
        if p.get("pix_wire", True):
            lines.append(wire(param_obj_id(n), 0, param_pre_id(n), 0))
            lines.append(wire(param_pre_id(n), 0, target, 0))
            if p.get("pix_shared_attrui"):          # ONE attrui fans out to every stage of the list
                for shared_ in pix_targets_of(p)[1:]:
                    lines.append(wire(param_pre_id(n), 0, shared_, 0))
        if p.get("range_tiers"):
            # menu → sel (outlet 0 unless range_menu_outlet names another)
            lines.append(wire(range_menu_id(n), p.get("range_menu_outlet", 0), range_sel_id(n), 0))
            # sel outN → messageN → dial
            for t in range(len(p["range_tiers"])):
                lines.append(wire(range_sel_id(n), t, range_msg_id(n, t), 0))
                lines.append(wire(range_msg_id(n, t), 0, param_obj_id(n), 0))

    # extra attruis of pix_target lists: fed from the widget (the route outlet when there is none)
    for aid_, n_, target_ in extra_attruis:
        src_ = (OBJ_ROUTE, n_ + rb) if ui_params[n_].get("ui") is False else (param_obj_id(n_), 0)
        lines.append(wire(src_[0], src_[1], aid_, 0))
        lines.append(wire(aid_, 0, target_, 0))

    # route outlets → header toggles → prepends → primary pix
    for k, p in enumerate(header_toggles):     # header toggles come after ui_params in route
        lines.append(wire(OBJ_ROUTE, len(ui_params) + k + rb, header_toggle_id(k), 0))
        lines.append(wire(header_toggle_id(k), 0, header_toggle_pre_id(k), 0))
        lines.append(wire(header_toggle_pre_id(k), 0, pix_targets_of(p)[0], 0))   # primary unless pix_target

    # parameters block — grid params + header toggles (not bypass jsui)
    params_block = {}
    for n, p in enumerate(ui_params):
        if p.get("ui") is not False:
            params_block[param_obj_id(n)] = [p["name"], p["name"], 0]
    for k, p in enumerate(header_toggles):
        params_block[header_toggle_id(k)] = [p["name"], p["name"], 0]
    if panel_toggle:
        params_block[OBJ_PANEL_TOGGLE] = ["panel_toggle", "panel_toggle", 0]
    params_block["parameterbanks"] = {"0": {
        "index": 0, "name": "",
        "parameters": ["-","-","-","-","-","-","-","-"],
        "buttons":    ["-","-","-","-","-","-","-","-"]
    }}
    params_block["inherited_shortname"] = 1

    # raw_boxes / raw_lines: verbatim box/patchline dicts (already in the
    # exact {"box": {...}} / {"patchline": {...}} wrapper shape used
    # throughout this file), appended unmodified. Added 2026-07-15 for
    # content the schema doesn't (yet) model generically — see raw_ui_params
    # note above. Author is responsible for using object IDs that don't
    # collide with any schema-generated ID (UI_PARAM_BASE-derived, fixed
    # constants, range-tier obj-300+ range, etc.) — extract-and-remap from
    # a working reference file rather than hand-picking IDs from scratch.
    if "render_dim" in defn:
        # the primary pix's attrs: the definition's `pix_attrs` (single-pix module) or the primary chain node's
        _prim_attrs = (next((n.get("pix_attrs", "") for n in defn["pix_chain"] if n.get("primary")), "")
                       if defn.get("pix_chain") else defn.get("pix_attrs", ""))
        _rd_boxes, _rd_lines = build_render_dim(defn["render_dim"], chain_id_to_obj, primary_obj_id,
                                                defn.get("params", []), defn.get("pix_chain", []),
                                                primary_pix_attrs=_prim_attrs)
        boxes.extend(_rd_boxes)
        lines.extend(_rd_lines)
    # gate_button: the held press (build/spec.md).  gate_param names a declared internal param, whose pix_target
    # is where the `param <gate> 0/1` messages go.  draw_from / load_from share a module's own `r draw` / `loadbang`.
    declared_params = {p["name"]: p for p in all_params}
    for p in gate_buttons:
        what = f"gate_button '{p['name']}'"
        for key in ("gate_param", "label", "hint", "rect", "label_rect"):
            if key not in p:
                raise ValueError(f"{what}: {key} is required")
        gp = declared_params.get(p["gate_param"])
        if gp is None or gp["type"] != "internal":
            raise ValueError(f"{what}: gate_param {p['gate_param']!r} must be a declared internal param")
        n_ = p.get("release_draws", 2)
        if not isinstance(n_, int) or isinstance(n_, bool) or n_ < 1:
            raise ValueError(f"{what}: release_draws must be a whole number of at least 1, not {n_!r}")
        _shared = {k: node_ref(p[k], f"{what}: {k}") if k in p else None for k in ("draw_from", "load_from")}
        _g_boxes, _g_lines = gate_button_parts(p, pix_targets_of(gp), route_params.index(p) + rb, **_shared)
        boxes.extend(_g_boxes)
        lines.extend(_g_lines)
    boxes.extend(defn.get("raw_boxes", []))
    lines.extend(defn.get("raw_lines", []))
    # raw_parameters: {obj_id: [longname, shortname, 0]} for raw_boxes objects
    # that need autopattr state persistence (must use the same remapped IDs
    # as the corresponding raw_boxes entries).
    params_block.update(defn.get("raw_parameters", {}))

    # Roles, and from them the element keys that `overrides` address (build/spec.md,
    # "Overrides").  Computed always: they must not depend on `edit_layout`.
    roles = assign_roles(ui_params, header_toggles, mod_inlets, outlets,
                         [b["box"]["id"] for b in pix_boxes_to_add],
                         bp_jsui_id, bp_pre_id, extra_attruis)
    keys = element_keys(roles, ui_params, header_toggles)
    if debug is not None:
        debug["roles"] = roles              # tests/build/test_layout.py reads this; never serialized
        debug["element_keys"] = keys
    # Hand-tuned presentation state, applied to the generated boxes.  Before the layout
    # pass, which only ever rewrites patching_rect (a property overrides may not touch).
    if defn.get("overrides"):
        apply_overrides(boxes, keys, defn["overrides"])
    # legacy.element_box / element_valueof: re-created-object leftovers on any element (after overrides)
    if legacy.get("element_box"):
        apply_overrides(boxes, keys, legacy["element_box"])
    if legacy.get("element_valueof"):
        by_id = {b["box"]["id"]: b["box"] for b in boxes}
        for key, vals in legacy["element_valueof"].items():
            if key not in keys:
                raise ValueError(f"legacy.element_valueof: unknown element {key!r}; known elements: {sorted(keys)}")
            box_ = by_id.get(keys[key])
            if box_ is None:
                raise ValueError(f"legacy.element_valueof: element {key!r} is not part of this build")
            vo = box_.get("saved_attribute_attributes", {}).get("valueof")
            if vo is None:
                raise ValueError(f"legacy.element_valueof: element {key!r} has no saved valueof block")
            for k, v in vals.items():
                if v is None:
                    vo.pop(k, None)
                else:
                    vo[k] = copy.deepcopy(v)

    apply_skin(boxes)
    if defn.get("menu_row"):
        apply_menu_row(boxes, keys, defn["menu_row"], ui_params, pw)
    if defn.get("arrange"):
        arrange(boxes, keys, defn["arrange"], defn)

    # Edit-view layout pass (.specify/build_layout/spec.md): rewrites patching_rect ONLY.
    # Opt out per module with "edit_layout": False in definition.py. Self-verifying:
    # anything other than patching_rect changing raises.
    if defn.get("edit_layout", True):
        snap = edit_layout.snapshot(boxes, lines)
        edit_layout.layout_edit_view(boxes, lines, roles)
        edit_layout.assert_unchanged(snap, boxes, lines)

    check_port_order(boxes)

    # Two boxes with one id garble every cord that names it, and nothing downstream says so
    # (f_vf_seeds' 13 dials landed on the support pix ids, T019): fail the build instead.
    seen_ids = {}
    for b_ in boxes:
        bid = b_["box"]["id"]
        if bid in seen_ids:
            raise ValueError(f"duplicate box id {bid}: {seen_ids[bid]} and "
                             f"{b_['box'].get('varname') or b_['box'].get('text') or b_['box'].get('maxclass')}")
        seen_ids[bid] = b_["box"].get("varname") or b_["box"].get("text") or b_["box"].get("maxclass")

    patcher = {
        "fileversion": 1,
        "appversion": {"major": 9, "minor": 1, "revision": 4,
                       "architecture": "x64", "modernui": 1},
        "classnamespace": "box",
        "rect": [100.0, 100.0, 800.0, 600.0],
        "openinpresentation": 1,
        "boxes": boxes,
        "lines": lines,
        "parameters": params_block,
        "autosave": 0
    }

    return {"patcher": patcher}


# ---------------------------------------------------------------------------
# Audio archetypes (build/spec.md "Audio archetypes", signed off 2026-11-16)
# ---------------------------------------------------------------------------
# A separate branch from build(): none of the texture machinery (routepass, route, vs_inState,
# jit.gl.pix, moduleSize chain) applies.  Phase A: `audio_gen` only.

AUDIO_ARCHETYPES = ("audio_gen", "audio_pfft")
AUDIO_CORE = {"audio_gen": "gen", "audio_pfft": "pfft"}
AUDIO_COL_PITCH = 46.0     # presentation column pitch: wider than the texture grid (37) so a live.menu (45 wide) fits
AUDIO_COLUMNS   = 7        # default dial columns
AUDIO_ROW_PITCH = 62.0
AUDIO_BYPASS_W  = 40.0

def audio_gen_subpatcher(codebox, n_outlets=1):
    """The dsp.gen patcher inside gen~: `in 1` -> codebox -> `out 1`.  `in 1` is the (optional) audio input
    and also what gives gen~ its message inlet, as in the shipped f_a_ripple prototype."""
    boxes = [
        {"box": {"id": "obj-1", "maxclass": "newobj", "numinlets": 0, "numoutlets": 1, "outlettype": [""],
                 "patching_rect": [40.0, 1.0, 28.0, 22.0], "text": "in 1"}},
        {"box": {"code": codebox, "fontface": 0, "fontname": "<Monospaced>", "fontsize": 11.0,
                 "id": "obj-2", "maxclass": "codebox", "numinlets": 1, "numoutlets": n_outlets,
                 "outlettype": [""] * n_outlets, "patching_rect": [40.0, 40.0, 760.0, 560.0]}},
    ]
    lines = [{"patchline": {"destination": ["obj-2", 0], "source": ["obj-1", 0]}}]
    for k in range(n_outlets):
        boxes.append({"box": {"id": f"obj-{3 + k}", "maxclass": "newobj", "numinlets": 1, "numoutlets": 0,
                              "patching_rect": [40.0 + k * 160.0, 610.0, 40.0, 22.0], "text": f"out {k + 1}"}})
        lines.append({"patchline": {"destination": [f"obj-{3 + k}", 0], "source": ["obj-2", k]}})
    return {"fileversion": 1,
            "appversion": {"major": 9, "minor": 1, "revision": 4, "architecture": "x64", "modernui": 1},
            "classnamespace": "dsp.gen", "rect": [900.0, 300.0, 820.0, 620.0],
            "boxes": boxes, "lines": lines}


AUDIO_PFFT_STAGE_MSG = {"mix": "obj-112", "gain": "obj-114", "bypass": "obj-116"}   # the `$1 <ms>` message boxes of the shell's line~ stages


def _audio_pfft_inputs(defn, n_outs, audio_in):
    """Validate and load the hand-kept files of an audio_pfft definition: (fragment dict, inner text, inner name, latency)."""
    if n_outs != 1:
        raise ValueError("audio_pfft: one outlet~ (audio_outputs has one entry)")
    if not audio_in:
        raise ValueError("audio_pfft: audio_in must be True (a spectral processor has an input)")
    for k in ("inner", "fragment", "latency_samples", "fft"):
        if k not in defn:
            raise ValueError(f"audio_pfft: {k!r} is required")
    lat = defn["latency_samples"]
    if isinstance(lat, bool) or not isinstance(lat, int) or lat < 1:
        raise ValueError(f"audio_pfft: latency_samples must be a positive whole number, not {lat!r}")
    fft = defn["fft"]
    if not (isinstance(fft, list) and len(fft) == 2 and all(isinstance(v, int) and v > 0 for v in fft)):
        raise ValueError(f"audio_pfft: fft must be [size, overlap], not {fft!r}")
    base = Path(defn["_def_path"]).parent if "_def_path" in defn else None
    if base is None:
        raise ValueError("audio_pfft: the definition must come from load_definition() (the inner file and fragment are read relative to it)")
    inner_path, frag_path = base / defn["inner"], base / defn["fragment"]
    for pth in (inner_path, frag_path):
        if not pth.is_file():
            raise ValueError(f"audio_pfft: file not found: {pth}")
    frag = json.loads(frag_path.read_text())
    ids = [b["box"]["id"] for b in frag["boxes"]]
    if len(set(ids)) != len(ids) or any(not i.startswith("frag-") for i in ids):
        raise ValueError("audio_pfft: fragment box ids must be unique and prefixed 'frag-'")
    idset = set(ids)
    for l in frag["lines"]:
        for end in (l["patchline"]["source"][0], l["patchline"]["destination"][0]):
            if end not in idset:
                raise ValueError(f"audio_pfft: fragment cord names a missing box {end}")
    for key, targets in frag["attach"].items():
        for tgt, _inl in targets:
            if tgt not in idset:
                raise ValueError(f"audio_pfft: fragment attach {key} names a missing box {tgt}")
    return frag, inner_path.read_text(), f"{defn['name']}_inner", lat    # the shipped copy is <name>_inner.maxpat


def _audio_pfft_shell(defn, inner_name, latency, audio_in, out_id):
    """The audio path around the pfft~: pfft~ (obj-3), a latency-matched dry delay, the mix stage, an optional tanh~,
    the gain, and the bypass crossfade to the delayed dry.  mix, gain and bypass are signals (`$1 <ms>` -> line~)."""
    size, overlap = defn["fft"]
    def nb(id, text, ni, no, ot, x, y, w=60.0):
        return box(id, maxclass="newobj", text=text, numinlets=ni, numoutlets=no, outlettype=ot,
                   fontname=FONT, fontsize=12.0, patching_rect=[x, y, w, 22.0])
    def msg(id, text, x, y):
        return box(id, maxclass="message", text=text, numinlets=1, numoutlets=1, outlettype=[""],
                   fontname=FONT, fontsize=12.0, patching_rect=[x, y, 50.0, 22.0])
    sig = ["signal"]
    boxes = [
        nb("obj-3", f"pfft~ {inner_name} {size} {overlap} 0 0 args ---", 1, 1, sig, 20.0, 290.0, 230.0),
        nb("obj-100", f"delay~ {latency} {latency}", 2, 1, sig, 280.0, 290.0, 110.0),
        nb("obj-101", "*~", 2, 1, sig, 20.0, 330.0, 40.0),
        nb("obj-102", "!-~ 1.", 2, 1, sig, 100.0, 330.0, 50.0),
        nb("obj-103", "*~", 2, 1, sig, 280.0, 330.0, 40.0),
        nb("obj-104", "+~", 2, 1, sig, 20.0, 360.0, 40.0),
    ]
    prev = "obj-104"
    if defn.get("safety_tanh", True):
        boxes.append(nb("obj-105", "tanh~", 1, 1, sig, 20.0, 390.0, 50.0))
        prev = "obj-105"
    boxes += [
        nb("obj-106", "*~", 2, 1, sig, 20.0, 420.0, 40.0),
        nb("obj-107", "!-~ 1.", 2, 1, sig, 100.0, 420.0, 50.0),
        nb("obj-108", "*~", 2, 1, sig, 20.0, 450.0, 40.0),
        nb("obj-109", "*~", 2, 1, sig, 280.0, 450.0, 40.0),
        nb("obj-110", "+~", 2, 1, sig, 20.0, 480.0, 40.0),
        nb("obj-111", "line~", 2, 1, sig, 100.0, 380.0, 50.0), msg("obj-112", "$1 20", 100.0, 360.0),
        nb("obj-113", "line~", 2, 1, sig, 160.0, 380.0, 50.0), msg("obj-114", "$1 20", 160.0, 360.0),
        nb("obj-115", "line~", 2, 1, sig, 220.0, 380.0, 50.0), msg("obj-116", "$1 5", 220.0, 360.0),
    ]
    w = wire
    lines = [
        w("obj-1", 0, "obj-3", 0), w("obj-1", 0, "obj-100", 0),
        w("obj-3", 0, "obj-101", 0), w("obj-111", 0, "obj-101", 1),                  # wet * mix
        w("obj-111", 0, "obj-102", 0), w("obj-100", 0, "obj-103", 0), w("obj-102", 0, "obj-103", 1),   # dry_delayed * (1 - mix)
        w("obj-101", 0, "obj-104", 0), w("obj-103", 0, "obj-104", 1),
        w("obj-112", 0, "obj-111", 0), w("obj-114", 0, "obj-113", 0), w("obj-116", 0, "obj-115", 0),
        w(prev, 0, "obj-106", 0), w("obj-113", 0, "obj-106", 1),                        # gain
    ]
    if prev == "obj-105":
        lines.append(w("obj-104", 0, "obj-105", 0))
    lines += [
        w("obj-115", 0, "obj-107", 0), w("obj-106", 0, "obj-108", 0), w("obj-107", 0, "obj-108", 1),     # processed * (1 - bypass)
        w("obj-100", 0, "obj-109", 0), w("obj-115", 0, "obj-109", 1),                                   # dry_delayed * bypass
        w("obj-108", 0, "obj-110", 0), w("obj-109", 0, "obj-110", 1),
        w("obj-110", 0, out_id, 0),
    ]
    return boxes, lines


def _audio_pfft_fragment(frag, dx=0.0, dy=420.0):
    """The hand-kept control fragment, spliced verbatim below the shell (patching_rect shifted only)."""
    boxes = copy.deepcopy(frag["boxes"])
    for b in boxes:
        r = b["box"]["patching_rect"]
        b["box"]["patching_rect"] = [r[0] + dx, r[1] + dy, r[2], r[3]]
    return boxes, copy.deepcopy(frag["lines"])


def build_audio(defn, debug=None, side_files=None):
    """Build an audio module's patcher dict.  Pure, like build().  `audio_gen`: one `inlet` (audio in when `audio_in`,
    control messages always), one `outlet` per `audio_outputs` entry, a `gen~` holding the codebox, one `prepend <name>` per control into gen~ inlet 0, a live.*
    control grid (presentation), panel, title, `autopattr`, and a Bypass toggle into the `bypass_gate`
    Param.  No test rigs: those live in a standalone patch outside the module."""
    if side_files is None:
        side_files = {}
    arch = defn["archetype"]
    if arch not in AUDIO_ARCHETYPES:
        raise ValueError(f"archetype {arch!r} is not built yet (audio archetypes built: {AUDIO_ARCHETYPES})")
    if defn.get("core", AUDIO_CORE[arch]) != AUDIO_CORE[arch]:
        raise ValueError(f"{arch}: core must be {AUDIO_CORE[arch]!r}, not {defn.get('core')!r}")
    pfft = arch == "audio_pfft"
    for k in ("overrides", "legacy", "mod_inlets", "pix_chain", "raw_boxes", "panel_toggle"):
        if defn.get(k):
            raise ValueError(f"{arch}: {k!r} is not supported by the audio branch")
    name, prefix, title = defn["name"], defn["prefix"], defn["title"]
    pw, ph = float(defn["presentation_width"]), float(defn["presentation_height"])
    params = defn["params"]
    code = defn.get("codebox", "")
    audio_in = bool(defn.get("audio_in", False))
    in_comment = defn.get("audio_in_comment", "audio in")
    out_comments = defn.get("audio_outputs", ["audio out"])      # one outlet~ per entry (a comment each)
    if not (isinstance(out_comments, list) and out_comments and all(isinstance(c_, str) for c_ in out_comments)):
        raise ValueError(f"audio_outputs must be a non-empty list of comment strings, not {out_comments!r}")
    n_outs = len(out_comments)
    columns = int(defn.get("columns", AUDIO_COLUMNS))
    core_name = "core"

    declared = set(re.findall(r"\bParam\s+(\w+)\s*\(", code))
    if not pfft:
        used_outs = {int(m) for m in re.findall(r"\bout(\d+)\s*=", code)}
        if used_outs != set(range(1, n_outs + 1)):
            raise ValueError(f"{arch}: the codebox assigns out{sorted(used_outs)} but audio_outputs has {n_outs} entries "
                             f"(out1..out{n_outs} must each be assigned)")
        if "bypass_gate" not in declared:
            raise ValueError(f"{arch}: the codebox must declare `Param bypass_gate(...)` (bypass convention, G-audio Q3)")
    else:
        frag, inner_text, inner_name, latency = _audio_pfft_inputs(defn, n_outs, audio_in)
        attach = frag["attach"]
        stages = {p["stage"]: p["name"] for p in params if "stage" in p}
        if set(stages) != {"mix", "gain"}:
            raise ValueError(f"{arch}: params must include one with stage 'mix' and one with stage 'gain', found {sorted(stages)}")
        for p in params:
            key = f"param:{p['name']}"
            if "stage" in p and key in attach:
                raise ValueError(f"param '{p['name']}': a shell stage ({p['stage']}) cannot also have an attach")
            if "stage" not in p and key not in attach:
                raise ValueError(f"param '{p['name']}': no attach {key!r} in the fragment and no stage, so the control would do nothing")
        known = {f"param:{p['name']}" for p in params}
        for key in attach:
            if key not in known:
                raise ValueError(f"fragment attach {key!r} names no param")
    names = [p["name"] for p in params]
    if len(set(names)) != len(names):
        raise ValueError(f"{arch}: duplicate param names")
    for p in params:
        if p["type"] not in ("float", "int", "menu"):
            raise ValueError(f"param '{p['name']}': the audio branch builds float, int and menu controls, not {p['type']!r}")
        if not pfft and p["name"] not in declared:
            raise ValueError(f"param '{p['name']}': the codebox has no `Param {p['name']}(...)`, so the control would do nothing")
        if p["name"] == "bypass_gate":
            raise ValueError("bypass_gate is the shell's bypass; do not list it in params")

    boxes, lines = [], []
    # Ports are `inlet` / `outlet` objects (they carry signals too; Max has no inlet~ / outlet~ objects).  A generator
    # has one inlet, for control messages (`<param> <value>`, `bypass 0/1`).  A processor has two: the audio input
    # (obj-1, left, so a signal is never fanned out to a route) and the control messages (obj-5, right).
    ctl_in = OBJ_INLET
    boxes.append(inlet_box(in_comment if audio_in else "control messages (<param> <value>, bypass 0/1)"))
    boxes[-1]["box"]["patching_rect"] = [20.0, 20.0, 30.0, 30.0]
    if audio_in:
        ctl_in = "obj-5"
        boxes.append(box(ctl_in, maxclass="inlet", comment="control messages (<param> <value>, bypass 0/1)", index=0,
                         numinlets=0, numoutlets=1, outlettype=[""], patching_rect=[90.0, 20.0, 30.0, 30.0]))
    out_ids = [outlet_obj_id(i) for i in range(n_outs)]
    for i, oid in enumerate(out_ids):
        boxes.append(box(oid, maxclass="outlet", comment=out_comments[i], index=0, numinlets=1, numoutlets=0,
                         patching_rect=[20.0 + i * 70.0, 480.0, 30.0, 30.0]))
    if not pfft:
        boxes.append(box("obj-3", maxclass="newobj", text="gen~", varname=core_name,
                         numinlets=1, numoutlets=n_outs, outlettype=["signal"] * n_outs,
                         patching_rect=[20.0, 330.0, 60.0, 22.0],
                         patcher=audio_gen_subpatcher(code, n_outs)))
        for i, oid in enumerate(out_ids):
            lines.append(wire("obj-3", i, oid, 0))
        if audio_in:
            lines.append(wire(OBJ_INLET, 0, "obj-3", 0))
    # control messages: inlet -> route bypass <params> -> each control's inlet (the control then drives the core)
    route_names = ["bypass"] + [route_token(q) for q in params]
    if len(set(route_names)) != len(route_names):
        raise ValueError(f"{arch}: param names collide as route tokens (and `bypass` is reserved)")
    boxes.append(box(OBJ_ROUTE, maxclass="newobj", text="route " + " ".join(route_names), numinlets=1,
                     numoutlets=len(route_names), outlettype=[""] * len(route_names), fontname=FONT, fontsize=12.0,
                     patching_rect=[20.0, 70.0, max(150.0, len(route_names) * 7.0), 22.0]))
    lines.append(wire(ctl_in, 0, OBJ_ROUTE, 0))
    boxes.append(autopattr_box(prefix))
    boxes.append(panel_box(pw, ph))
    boxes.append(title_box(title, title_x(defn)))

    params_block = {}
    for n, p in enumerate(params):
        if p["type"] == "float":
            b = dial_box(n, p, core_name)
        elif p["type"] == "int":
            b = numbox_box(n, p, core_name)
        else:
            b = menu_box(n, p, core_name)
        bx = b["box"]
        bx.pop("param_connect")                    # that names a jit.gl.pix Param; here the value goes by `prepend`
        col, row = n % columns, n // columns
        dx = col * AUDIO_COL_PITCH - (n % 5) * 37.0
        dy = (row - n // 5) * AUDIO_ROW_PITCH
        r = bx["presentation_rect"]; bx["presentation_rect"] = [r[0] + dx, r[1] + dy, r[2], r[3]]
        bx["patching_rect"] = [20.0 + n * 90.0, 60.0, bx["patching_rect"][2], bx["patching_rect"][3]]
        boxes.append(b)
        lines.append(wire(OBJ_ROUTE, n + 1, param_obj_id(n), 0))
        lb = label_box(n, p)
        r = lb["box"]["presentation_rect"]; lb["box"]["presentation_rect"] = [r[0] + dx, r[1] + dy, r[2], r[3]]
        lb["box"]["patching_rect"] = [20.0 + n * 90.0, 30.0, 70.0, 18.0]
        boxes.append(lb)
        if not pfft:
            pre = f"prepend {p['name']}"
            boxes.append(box(param_pre_id(n), maxclass="newobj", text=pre, numinlets=1, numoutlets=1, outlettype=[""],
                             patching_rect=[20.0 + n * 90.0, 110.0 + (n % 2) * 40.0, 8.0 * len(pre) + 8.0, 22.0]))
            lines.append(wire(param_obj_id(n), 0, param_pre_id(n), 0))
            lines.append(wire(param_pre_id(n), 0, "obj-3", 0))
        elif "stage" in p:
            lines.append(wire(param_obj_id(n), 0, AUDIO_PFFT_STAGE_MSG[p["stage"]], 0))
        else:
            for tgt, inl in attach[f"param:{p['name']}"]:
                lines.append(wire(param_obj_id(n), 0, tgt, inl))
        params_block[param_obj_id(n)] = [p["name"], p["name"], 0]

    # Bypass: a toggle in the title bar -> `prepend bypass_gate` -> the core
    k = len(params)
    byp, byp_pre = bypass_jsui_id(k), bypass_pre_id(k)
    boxes.append(box(byp, maxclass="live.text", fontname=FONT, fontsize=FONT_LABEL, mode=1,
        hint="Bypass: mutes the output (a generator's neutral is silence), slewed over about 5 ms",
        numinlets=1, numoutlets=2, outlettype=["", ""], parameter_enable=1,
        patching_rect=[20.0 + k * 90.0, 60.0, AUDIO_BYPASS_W, 15.0],
        presentation=1, presentation_rect=[pw - AUDIO_BYPASS_W - 4.0, 2.0, AUDIO_BYPASS_W, 15.0],
        text="Bypass", texton="Bypass",
        saved_attribute_attributes={"valueof": {
            "parameter_enum": ["Off", "On"], "parameter_initial": [0.0], "parameter_initial_enable": 1,
            "parameter_linknames": 1, "parameter_longname": "bypass", "parameter_mmax": 1.0, "parameter_mmin": 0.0,
            "parameter_modmode": 0, "parameter_shortname": "bypass", "parameter_type": 1, "parameter_unitstyle": 0}},
        varname="bypass"))
    if not pfft:
        boxes.append(box(byp_pre, maxclass="newobj", text="prepend bypass_gate", numinlets=1, numoutlets=1, outlettype=[""],
                         patching_rect=[20.0 + k * 90.0, 110.0 + (k % 2) * 40.0, 150.0, 22.0]))
        lines.append(wire(byp, 0, byp_pre, 0))
        lines.append(wire(byp_pre, 0, "obj-3", 0))
    else:
        lines.append(wire(byp, 0, AUDIO_PFFT_STAGE_MSG["bypass"], 0))
        inner_name_file = f"{inner_name}.maxpat"
        sb, sl = _audio_pfft_shell(defn, inner_name, latency, audio_in, out_ids[0])
        boxes.extend(sb)
        lines.extend(sl)
        fb, fl = _audio_pfft_fragment(frag)
        boxes.extend(fb)
        lines.extend(fl)
        side_files[Path(__file__).parent.parent / "package" / "patchers" / inner_name_file] = inner_text
    lines.append(wire(OBJ_ROUTE, 0, byp, 0))
    params_block[byp] = ["bypass", "bypass", 0]
    params_block["parameterbanks"] = {"0": {"index": 0, "name": "", "parameters": ["-"] * 8, "buttons": ["-"] * 8}}
    params_block["inherited_shortname"] = 1

    check_port_order(boxes)
    seen = set()
    for b_ in boxes:
        if b_["box"]["id"] in seen:
            raise ValueError(f"duplicate box id {b_['box']['id']}")
        seen.add(b_["box"]["id"])
    if debug is not None:
        debug["archetype"] = arch
    return {"patcher": {
        "fileversion": 1,
        "appversion": {"major": 9, "minor": 1, "revision": 4, "architecture": "x64", "modernui": 1},
        "classnamespace": "box", "rect": [100.0, 100.0, 800.0, 600.0], "openinpresentation": 1,
        "boxes": boxes, "lines": lines, "parameters": params_block, "autosave": 0}}


# ---------------------------------------------------------------------------
# Entry point
# ---------------------------------------------------------------------------

def load_definition(path):
    spec = importlib.util.spec_from_file_location("definition", path)
    mod  = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    defn = mod.patcher
    defn["_def_path"] = str(Path(path).resolve())
    return defn

def main():
    if "--capture" in sys.argv:             # build/capture.py: write hand-tuned state back
        import capture
        return capture.main([a for a in sys.argv[1:] if a != "--capture"])
    if len(sys.argv) < 2:
        print("Usage: python3 build/build_patcher.py src/f_<name>/definition.py")
        sys.exit(1)

    def_path  = Path(sys.argv[1])
    defn      = load_definition(def_path)
    side_files = {}
    result    = build(defn, side_files=side_files)

    repo_root = Path(__file__).parent.parent
    out_path  = repo_root / "package" / "patchers" / f"{defn['name']}.maxpat"

    with open(out_path, "w") as f:
        json.dump(result, f, indent="\t")
    print(f"Written: {out_path}")

    for path, content in side_files.items():
        Path(path).write_text(content)
        print(f"Written: {path}")

if __name__ == "__main__":
    main()
