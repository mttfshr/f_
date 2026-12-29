"""
f_rt -- definition.py   (spec .specify/stable/f_rt/spec.md, plan and tasks beside it)

Rayleigh-Taylor fingers: a heavy fluid over a light one, simulated with the module's own spectral flow solver (256x256)
and density field (512x512). One clean release (Drop) or a feed that never stops (Pour), falling down the frame or
inward from a ring, or starting from a picture (Image: brightness is density, the colors ride along). Pour in Image feeds the picture as it is now, all of it above Thresh. A generator: a
texture on the inlet is optional; in Down and Ring it bends the starting boundary.

Physics = Finger (spec amendment A1): Saffman-Taylor fingers. Thin fluid is injected at the middle into a thick one
(the picture in Image); Buoyancy, labeled Drive, is the rate, Viscosity the ratio, Ripples the grain of the plate.
The flow state is then only the divergence-free part, with the vorticity in G; the radial source is added by dye and enc.
In Finger with Image there is no middle source (spec A2): the picture's parts darker than Cut are the sources and the
rest draws the fluid out, the brightest most (Invert swaps light and dark); the state then holds the whole flow.

  outlet 0  the look (color ramp or gray)
  outlet 1  the flow velocity as an f_vecfield
  outlet 2  the density, gray

Stage chain:
    seed -> dye (in 4)                                    banged only while a drop is held
    vhold -> dye (in 2), adv (in 2), enc (in 2)           velocity of the last frame
    dhold -> dye (in 3)                                   density of the last frame
    dye -> adv -> fx -> fy -> spec -> iy -> ix -> vhold   (feedback)
    dye -> dhold, enc (in 3)

`r draw` goes through [t b b]: the right outlet counts frames since the last drop (and bangs `seed` first, so the dye
stage reads this frame's starting density), the left bangs `dye`. A drop holds `load` 1 for three draw bangs (never a
timer), the f_ks reset: if rendering has not started the drop waits. `drop` is a button, a message, and fires on load.

Aspect: the codeboxes take `aspect` (W / H), computed here from Vsynth's `dim W H`. `render_dim` sizes `enc` and the density stages.

Verification: tests/modules/rt (mirror, 17 tests), bench_rt.py (codeboxes on the GPU, 10/10 2026-12-20).
"""


def _node(i, gen, n_in, size=256, n_out=1, primary=False):
    dim = "" if primary else f" @dim {size} {size}"
    return {"id": i, "name": f"#0_rt_{i}", "gen": gen, "n_inlets": n_in, "n_outlets": n_out,
            "pix_attrs": f"@adapt 0{dim} @type float32", "primary": primary}


_CHAIN = [
    _node("dhold", "pass", 1, 512),
    _node("vhold", "pass", 1),
    _node("seed", "codebox_seed.gen", 2, 512),
    _node("dye", "codebox_dye.gen", 5, 512),
    _node("adv", "codebox_adv.gen", 3),
    _node("fx", "codebox_dft_fx.gen", 1),
    _node("fy", "codebox_dft_fy.gen", 1),
    _node("spec", "codebox_spec.gen", 1),
    _node("iy", "codebox_dft_iy.gen", 1),
    _node("ix", "codebox_dft_ix.gen", 1),
    _node("enc", "codebox_enc.gen", 3, n_out=3, primary=True),
]

patcher = {
    "name":   "f_rt",
    "prefix": "rt",
    "title":  "Rayleigh-Taylor",

    "archetype": "dual",            # vs_inState on the first inlet; no src_mode (a black picture bends nothing)
    "pix_type":  "float32",

    "presentation_width":  190,
    "presentation_height": 190,
    "inlet_comment":       "picture / control",

    "outlets": [
        {"comment": "look"},
        {"type": "vec", "comment": "vecfield: the flow velocity", "signal_type": "float32"},
        {"comment": "density"},
    ],

    # Panel by role: menus, then dials, then the number box; the drop button sits with the dials.
    "params": [
        {"name": "finger", "type": "menu", "route_name": "physics", "options": ["Weight", "Finger"], "default": 0,
         "label": "Physics", "pix_target": ["seed", "dye", "adv", "spec", "ix", "enc"],
         "hint": "Weight: heavy fluid falls through light. Finger: thin fluid is pushed from the middle into thick and branches (the picture, in Image). Takes full effect at the next drop"},
        {"name": "pour_on", "type": "menu", "route_name": "mode", "options": ["Drop", "Pour"], "default": 0,
         "label": "Mode", "pix_target": "dye",
         "hint": "Drop: one clean release. Pour: heavy fluid is fed on one side and drained on the other, so it never stops. No effect in Finger"},
        {"name": "shape_mode", "type": "menu", "route_name": "shape", "options": ["Down", "Ring", "Image"], "default": 0,
         "label": "Shape", "pix_target": ["seed", "dye", "adv", "enc"],
         "hint": "Down: a heavy slab falling down the frame. Ring: a heavy ring with fingers growing inward. Image: the picture on the inlet is the fluid, bright parts heavy, colors carried (Pour keeps feeding it in, see Thresh). Takes full effect at the next drop"},
        {"name": "gray_on", "type": "menu", "route_name": "look", "options": ["Color", "Gray"], "default": 0,
         "label": "Look", "pix_target": "enc",
         "hint": "What the first outlet shows: the density through a color ramp, or gray"},
        {"name": "buoyancy", "type": "float", "min": 0.0, "max": 1.0, "default": 0.5, "label": "Drive",
         "pix_target": ["adv", "dye", "enc"],
         "hint": "Weight: how hard the heavy fluid is pulled, the speed of the fall. Finger: how fast thin fluid is injected. 0 holds still"},
        {"name": "viscosity", "type": "float", "min": 0.0, "max": 1.0, "default": 0.3, "label": "Viscosity",
         "pix_target": ["spec", "adv"],
         "hint": "Weight: low gives thin curling fingers, high fat calm ones. Finger: how much thicker the outer fluid is; higher branches more"},
        {"name": "ripples", "type": "float", "min": 5.0, "max": 24.0, "default": 9.0, "label": "Ripples",
         "pix_target": ["seed", "adv"],
         "hint": "Weight: ripples on the starting boundary (per frame height). Finger: how fine the plate's roughness is. Takes effect at the next drop"},
        {"name": "flow_gain", "type": "float", "widget": "numbox", "route_name": "flow", "min": 0.0, "max": 8.0,
         "default": 1.0, "label": "Flow", "pix_target": "enc",
         "hint": "Strength of the velocity outlet. The simulation is not changed"},
        {"name": "pour_thresh", "type": "float", "widget": "numbox", "route_name": "threshold", "min": 0.0, "max": 1.0,
         "default": 0.0, "label": "Thresh", "pix_target": "dye",
         "hint": "Pour in Image: only parts of the picture at least this bright (dark, with Invert) are fed in. 0 feeds the whole picture"},
        {"name": "cut", "type": "float", "widget": "numbox", "route_name": "cut", "min": 0.0, "max": 1.0,
         "default": 0.35, "label": "Cut", "pix_target": ["seed", "dye", "adv"],
         "hint": "Finger in Image: parts of the picture darker than this are where the fluid comes from (lighter than 1 - this, inverted)"},
        {"name": "bend", "type": "float", "widget": "numbox", "route_name": "bend", "min": 0.0, "max": 1.0,
         "default": 0.0, "label": "Bend", "pix_target": "seed",
         "hint": "Down and Ring: how far the picture's brightness pushes the starting edge. 0 ignores the picture. Takes effect at the next drop"},
        {"name": "drop", "type": "raw_ui"},
        {"name": "invert", "type": "raw_ui"},
        {"name": "bypass", "type": "bypass"},

        # Driven by the module itself (`prepend param ...`), never by the route
        {"name": "load", "type": "internal"},
        {"name": "from_light", "type": "internal"},
        {"name": "salt", "type": "internal"},
        {"name": "src_ph", "type": "internal"},
        {"name": "aspect", "type": "internal"},
        {"name": "dye_w", "type": "internal"},
        {"name": "dye_h", "type": "internal"},
        {"name": "bypass_gate", "type": "internal"},
    ],

    "bypass_mode": "param",             # jsui -> prepend param bypass_gate -> enc (the primary)
    "inlet_fanout": {"texture": [["seed", 1], ["dye", 4], ["adv", 2]]},
    "draw_triggers": ["enc"],
    # the density stages run at the render size (the solver stays 256): seed, dye and its hold are resized
    "render_dim": {"size_stages": ["enc", "seed", "dye", "dhold"], "width_param": "dye_w", "height_param": "dye_h",
                   "param_stages": ["dye", "enc"]},

    "pix_chain": _CHAIN,
    "pix_wires": [
        ["vhold", 0, "dye", 1], ["vhold", 0, "adv", 1], ["vhold", 0, "enc", 1],
        ["dhold", 0, "dye", 2],
        ["seed", 0, "dye", 3],
        ["dye", 0, "adv", 0], ["dye", 0, "dhold", 0], ["dye", 0, "enc", 2],
        ["adv", 0, "fx", 0], ["fx", 0, "fy", 0], ["fy", 0, "spec", 0],
        ["spec", 0, "iy", 0], ["iy", 0, "ix", 0],
        ["ix", 0, "vhold", 0],          # feedback edge
    ],
    # Ripples is a whole number: the dial is saved as an Int parameter
    "legacy": {"control_valueof": {"ripples": {"parameter_type": 1, "parameter_unitstyle": 0}}},
}


# ---- raw boxes: drop logic, pour drift, aspect ----------------------------------------------------------
# The builder numbers the support pix in chain order (build/spec.md); enc, the primary, is obj-5. The first number is
# build_patcher.chain_id_base: 50 below ten panel widgets, 55 with the eleven here. The contract test catches a mismatch.
_OBJ = {n["id"]: f"obj-{55 + i}" for i, n in enumerate(c for c in _CHAIN if not c["primary"])}


def _box(i, cls, rect, **kw):
    b = {"id": f"obj-raw-{i}", "maxclass": cls, "patching_rect": rect}
    b.update(kw)
    return {"box": b}


def _obj(i, text, nin, nout, rect, otypes=None):
    return _box(i, "newobj", rect, text=text, numinlets=nin, numoutlets=nout, outlettype=otypes or [""] * nout)


def _msg(i, text, rect):
    return _box(i, "message", rect, text=text, numinlets=2, numoutlets=1, outlettype=[""])


def _line(src, so, dst, di):
    ref = lambda o: o if isinstance(o, str) else f"obj-raw-{o}"      # int = a raw box, str = a full id
    return {"patchline": {"source": [ref(src), so], "destination": [ref(dst), di]}}


#   button / `drop` message / load --> [t b b b]
#       right : 0 -> [i] right inlet                restart the frame count
#       middle: `param load 1` -> dye, adv          hold the starting density, clear the flow
#       left  : [counter] -> % 1000 -> salt -> seed  a new ripple pattern each drop
#   [r draw] -> [t b b]
#       right : [i] -> [+ 1] -> [i]; [i] -> [split 0 2] -> [t b] -> seed     frames 0, 1, 2
#                                  [i] -> [sel 3] -> `param load 0` -> dye, adv
#       left  : dye
patcher["raw_boxes"] = [
    _box(1, "button", [90.0, 320.0, 24.0, 24.0], numinlets=1, numoutlets=1, outlettype=["bang"],
         parameter_enable=0, presentation=1, presentation_rect=[148.0, 88.0, 28.0, 28.0], varname="drop_button",
         hint="Drop: clear the flow and release a new starting boundary"),
    _box(2, "comment", [90.0, 346.0, 50.0, 18.0], fontname="Ableton Sans Light", fontsize=9.5,
         numinlets=1, numoutlets=0, presentation=1, presentation_rect=[137.0, 62.0, 50.0, 18.0],
         text="Drop", textjustification=1, varname="lbl_drop"),
    # Invert (spec A2): a toggle of its own, since it reaches three stages
    _box(40, "live.text", [760.0, 320.0, 48.0, 16.0], numinlets=1, numoutlets=2, outlettype=["", ""], parameter_enable=1,
         mode=1, text="Invert", texton="Invert",
         presentation=1, presentation_rect=[160.0, 164.0, 20.0, 20.0], varname="invert_toggle",
         hint="Invert, in Image. Weight: dark parts are heavy instead of light. Finger: light parts are the sources",
         saved_attribute_attributes={"valueof": {
             "parameter_initial": [0.0], "parameter_initial_enable": 1, "parameter_linknames": 1,
             "parameter_longname": "invert", "parameter_shortname": "invert", "parameter_mmin": 0.0,
             "parameter_mmax": 1.0, "parameter_modmode": 0, "parameter_type": 2, "parameter_unitstyle": 0,
             "parameter_enum": ["off", "on"]}}),
    _obj(42, "prepend param from_light", 1, 1, [760.0, 380.0, 150.0, 22.0]),
    _obj(3, "t b b b", 1, 3, [90.0, 380.0, 52.0, 22.0], ["bang", "bang", "bang"]),
    _obj(4, "loadbang", 1, 1, [200.0, 330.0, 60.0, 22.0], ["bang"]),
    _obj(5, "delay 200", 2, 1, [200.0, 355.0, 60.0, 22.0], ["bang"]),
    _msg(6, "0", [150.0, 420.0, 30.0, 22.0]),
    _msg(7, "param load 1", [90.0, 420.0, 80.0, 22.0]),
    _obj(8, "counter", 5, 4, [30.0, 420.0, 50.0, 22.0], ["int", "", "", "int"]),
    _obj(9, "% 1000", 2, 1, [30.0, 450.0, 50.0, 22.0], ["int"]),
    _obj(10, "prepend param salt", 1, 1, [30.0, 480.0, 110.0, 22.0]),
    _obj(11, "r draw", 0, 1, [260.0, 390.0, 50.0, 22.0]),
    _obj(12, "t b b", 1, 2, [260.0, 420.0, 45.0, 22.0], ["bang", "bang"]),
    _obj(13, "i", 2, 1, [300.0, 450.0, 30.0, 22.0], ["int"]),
    _obj(14, "+ 1", 2, 1, [340.0, 480.0, 30.0, 22.0], ["int"]),
    _obj(15, "split 0 2", 3, 2, [300.0, 510.0, 60.0, 22.0], ["int", "int"]),
    _obj(16, "t b", 1, 1, [300.0, 540.0, 30.0, 22.0], ["bang"]),
    _obj(17, "sel 3", 2, 2, [380.0, 510.0, 40.0, 22.0], ["bang", ""]),
    _msg(18, "param load 0", [380.0, 540.0, 85.0, 22.0]),
    # pour drift: frames -> turns. 100000 frames is 70 turns, so the 1.7x and 2.3x terms wrap without a jump
    _obj(20, "r draw", 0, 1, [500.0, 390.0, 50.0, 22.0]),
    _obj(21, "counter 0 99999", 5, 4, [500.0, 420.0, 100.0, 22.0], ["int", "", "", "int"]),
    _obj(22, "* 0.0007", 2, 1, [500.0, 450.0, 60.0, 22.0], ["float"]),
    _obj(23, "prepend param src_ph", 1, 1, [500.0, 480.0, 130.0, 22.0]),
    # aspect from Vsynth's `dim W H`: unpack fires H first (cold), then W
    _obj(30, "r dim", 0, 1, [660.0, 390.0, 40.0, 22.0]),
    _obj(31, "route dim", 1, 2, [660.0, 420.0, 60.0, 22.0]),
    _obj(32, "unpack i i", 1, 2, [660.0, 450.0, 60.0, 22.0], ["int", "int"]),
    _obj(33, "expr $f1 / $f2", 2, 1, [660.0, 480.0, 90.0, 22.0], ["float"]),
    _obj(34, "prepend param aspect", 1, 1, [660.0, 510.0, 130.0, 22.0]),
]
_ROUTE_DROP = 11                     # route outlet: after the ten panel params
_ROUTE_INVERT = 12                   # ... then `invert`
patcher["raw_lines"] = [
    _line("obj-4", _ROUTE_DROP, 3, 0),                      # `drop` message
    _line("obj-4", _ROUTE_INVERT, 40, 0),                   # `invert 0|1` message sets the toggle
    _line(40, 0, 42, 0), _line(42, 0, _OBJ["seed"], 0), _line(42, 0, _OBJ["dye"], 0),
    _line(42, 0, _OBJ["adv"], 0),
    _line(1, 0, 3, 0),                                      # button
    _line(4, 0, 5, 0), _line(5, 0, 3, 0),                   # loadbang -> delay
    _line(3, 2, 6, 0), _line(6, 0, 13, 1),                  # restart the count
    _line(3, 1, 7, 0), _line(7, 0, _OBJ["dye"], 0), _line(7, 0, _OBJ["adv"], 0),
    _line(3, 0, 8, 0), _line(8, 0, 9, 0), _line(9, 0, 10, 0), _line(10, 0, _OBJ["seed"], 0), _line(10, 0, _OBJ["adv"], 0),
    _line(11, 0, 12, 0),
    _line(12, 1, 13, 0), _line(13, 0, 14, 0), _line(14, 0, 13, 1),       # count frames
    _line(13, 0, 15, 0), _line(15, 0, 16, 0), _line(16, 0, _OBJ["seed"], 0),
    _line(13, 0, 17, 0), _line(17, 0, 18, 0), _line(18, 0, _OBJ["dye"], 0), _line(18, 0, _OBJ["adv"], 0),
    _line(12, 0, _OBJ["dye"], 0),                           # the frame tick for the chain
    _line(20, 0, 21, 0), _line(21, 0, 22, 0), _line(22, 0, 23, 0), _line(23, 0, _OBJ["dye"], 0),
    _line(30, 0, 31, 0), _line(31, 0, 32, 0),
    _line(32, 1, 33, 1), _line(32, 0, 33, 0), _line(33, 0, 34, 0),
    _line(34, 0, _OBJ["seed"], 0), _line(34, 0, _OBJ["dye"], 0),
    _line(34, 0, _OBJ["adv"], 0), _line(34, 0, _OBJ["spec"], 0), _line(34, 0, "obj-5", 0),
]


def _at(x, y, w, h):
    return {"presentation_rect": [float(x), float(y), float(w), float(h)]}


# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    "finger.label": _at(3, 24, 45, 18), "finger.ctl": _at(3, 42, 45, 15),
    "pour_on.label": _at(49, 24, 45, 18), "pour_on.ctl": _at(49, 42, 45, 15),
    "shape_mode.label": _at(95, 24, 45, 18), "shape_mode.ctl": _at(95, 42, 45, 15),
    "gray_on.label": _at(141, 24, 45, 18), "gray_on.ctl": _at(141, 42, 45, 15),
    "buoyancy.label": _at(0, 62, 46, 18), "buoyancy.ctl": _at(9, 80, 27, 43),
    "viscosity.label": _at(45, 62, 48, 18), "viscosity.ctl": _at(55, 80, 27, 43),
    "ripples.label": _at(91, 62, 46, 18), "ripples.ctl": _at(100, 80, 27, 43),
    "flow_gain.label": _at(1, 137, 38, 18), "flow_gain.ctl": _at(5, 167, 30, 15),
    "pour_thresh.label": _at(38, 137, 40, 18), "pour_thresh.ctl": _at(43, 167, 30, 15),
    "cut.label": _at(76, 137, 38, 18), "cut.ctl": _at(80, 167, 30, 15),
    "bend.label": _at(112, 137, 38, 18), "bend.ctl": _at(117, 167, 30, 15),
}
# END overrides

# Panel glyphs (ideas/ui_design_concepts.md "Panel visuals"): below each dial, above each number box.
patcher["glyph_strips"] = [
    {"y": 123.0, "glyphs": [("buoyancy", "speed_arrow", 8.5), ("viscosity", "swirl_calm", 54.5),
                            ("ripples", "noise_freq", 99.5)]},
    {"y": 155.0, "glyphs": [("flow_gain", "gain_bar", 6.0), ("pour_thresh", "threshold", 44.0),
                            ("cut", "threshold", 81.0), ("bend", "bend", 118.0)]},
]

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "title": ["invert_toggle"],
    "menus": ["finger", "pour_on", "shape_mode", "gray_on"],
    "rows": [["buoyancy", "viscosity", "ripples"], ["flow_gain", "pour_thresh", "cut", "bend"]],
    "buttons": ["drop"],
}
