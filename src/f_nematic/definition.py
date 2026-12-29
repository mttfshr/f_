"""
f_nematic -- definition.py

An emergent oriented-texture generator whose outlets are f_ tensors: an active nematic (level C: Q-tensor with an overdamped Stokes
flow, spec .specify/stable/f_nematic/spec.md, Decisions N1 to N22 accepted by Matt 2026-11-27) on a 128 x 128 float32 periodic solver,
plus level A (an analytic kinematic defect field) as a `source` mode. Nothing needs to drive it. No texture inlet.
Plan ADR-3 (stage chain) and ADR-4 (step cap); idea note and spike: ideas/f_nematic.md, ideas/f_nematic_spike.py.

Stage chain (the f_ks / f_vf_fluid pattern; the state is (q1, 0, q2, 0), two real fields per texture):
    hold -> pass (in 1) ; seed -> pass (in 2)
    pass -> fx -> fy -> flow -> iy -> ix -> rhs -> fx2 -> fy2 -> upd -> iy2 -> ix2 -> nl      (nl -> hold: the feedback edge)
    rhs also reads hold (in 2) and seed (in 3): it re-resolves the state exactly as pass does (reseed, zero self-heal), because a cord
    fan-out from pass has no guaranteed order.   nl -> enc (render resolution, 3 outlets)
  seed  hash noise (Param salt)       pass  hold last state, or reseed with the quench (Param reseed)
  fx/fy forward DFT of q              flow  Stokes flow per bin (Params zeta, gam, L)
  iy/ix inverse DFT, real             rhs   advection, corotation, strain, Landau term: q + dt rhs (Params zeta, lam, rate, L, reseed)
  fx2/fy2 forward DFT                 upd   per-bin implicit elastic term 1 / (1 + dt k^2) (Params zeta, lam, rate, L)
  iy2/ix2 inverse DFT, real           nl    containment (non-finite zapped, +/-1.5)
  enc   render-res periodic upsample of q (or the analytic level A field), emission of three outlets, bypass gate
Gradient scheme (b) of plan ADR-3: vorticity and strain from central differences of u in real space (8 separable DFT passes), chosen after
Phase 0 showed its defect statistics equal the spike's spectral gradients' (tasks.md "Phase 0 findings").

Controls: `zeta` activity (sustained above about 0.3; defect density about proportional), `align` flow alignment lambda (signed; the sign matters
only with it), `gamma` friction (flow screening; 0.1 to 1: Phase 0 swept 0.05 to 1, the clamp is hit below 0.1 at the top step), `scale` the
domain size L in core units (dx = L / 128), `rate` the time step per frame, whose range ends at the 0.2 ceiling Matt set 2026-11-27; the effective
step is also capped by activity (min(rate, 0.4 / (zeta (1 + |lambda|))), in the stages). `source` Active / Kinematic; `defects`, `orbit` (level A);
`look` the schlieren polarizer angle. `reset` re-quenches (button, message, load). Bypass is `bypass_gate`: raw the neutral tensor, packed the
neutral, schlieren black; the solver keeps running underneath. Outputs follow the render size (render_dim).

Verification: tests/modules/nematic (mirror) and tests/modules/nematic/bench_nematic.py (stages on the GPU).
"""
from pathlib import Path

_HERE = Path(__file__).parent

F128 = "@adapt 0 @dim 128 128 @type float32"


patcher = {
    "name":        "f_nematic",
    "prefix":      "nematic",
    "title":       "Nematic",
    "archetype":   "source",
    "pix_type":    "float32",

    "presentation_width":  190,
    "presentation_height": 170,

    "outlets": [
        {"type": "tensor", "comment": "tensor (raw Jxx, Jxy, Jyy; trace 1, strength 1)",
         "color": [0.85, 0.55, 0.2, 1.0],
         "hint": "Raw tensor at strength 1: R = Jxx, G = Jxy*0.5 + 0.5, B = Jyy, A = 1. Trace 1, coherence = S. The structure axis runs along the director. Neutral (zero tensor) = (0, 0.5, 0, 1). Set a consumer's own strength dial to 1."},
        {"type": "tensor", "comment": "tensor packed (cos2t, sin2t, trace, coherence)",
         "color": [0.85, 0.35, 0.55, 1.0],
         "hint": "Packed: R = cos(2 theta)*0.5+0.5, G = sin(2 theta)*0.5+0.5, B = trace (1), A = coherence = S. Angle-DOUBLED: do not feed R/G to sign-sensitive consumers. Neutral = (0.5, 0.5, 0, 0)."},
        {"comment": "schlieren look"},
    ],

    "params": [
        {"name": "zeta",    "type": "float", "min": 0.0,   "max": 4.0,  "default": 2.0, "label": "Active",
         "pix_target": ["flow", "rhs", "upd"],
         "hint": "Activity. Sustained above about 0.3; defect density roughly proportional. The step shrinks as it rises, so the apparent speed saturates"},
        {"name": "align",   "type": "float", "min": -1.0,  "max": 1.0,  "default": 0.0, "label": "Align", "pix_attr": "lam",
         "pix_target": ["rhs", "upd"],
         "hint": "Flow alignment (lambda). 0: the sign of Active does not matter. Positive halves the defect density, negative raises it"},
        {"name": "gamma",   "type": "float", "min": 0.1,   "max": 1.0,  "default": 0.1, "label": "Friction", "pix_attr": "gam",
         "pix_target": "flow",
         "hint": "Flow friction (screening length). Low: long swirls, more defects, a stronger flow. High: shorter, calmer, more ordered"},
        {"name": "scale",   "type": "float", "min": 48.0,  "max": 192.0, "default": 64.0, "label": "Scale", "pix_attr": "L",
         "pix_target": ["flow", "rhs", "upd"],
         "hint": "Domain size in core sizes (dx = scale / 128). Bigger = more, finer defects in the frame"},
        {"name": "rate",    "type": "float", "min": 0.0,   "max": 0.2,  "default": 0.2, "label": "Rate",
         "pix_target": ["rhs", "upd"],
         "hint": "Time step per frame. The top is the ceiling; at high activity the step is also capped by it"},
        {"name": "defects", "type": "int",   "widget": "numbox", "min": 1, "max": 4, "default": 2, "label": "Pairs", "pix_target": "enc",
         "hint": "Kinematic mode: number of +1/2 and -1/2 defect pairs (net charge zero)"},
        {"name": "orbit",   "type": "float", "widget": "numbox", "min": -0.02, "max": 0.02, "default": 0.002, "label": "Orbit",
         "pix_wire": False,
         "hint": "Kinematic mode: turns of the orbit phase per frame, either direction. 0 freezes the defects exactly"},
        {"name": "look",    "type": "float", "min": 0.0, "max": 180.0, "default": 0.0, "label": "Look", "pix_target": "enc",
         "hint": "Polarizer angle of the schlieren outlet (degrees)"},
        {"name": "source",  "type": "text_button", "options": ["Active", "Kinem"], "default": 0, "label": "Source", "pix_target": "enc",
         "hint": "Active: the self-sustaining active nematic. Kinem: an analytic field of moving +1/2 and -1/2 defect pairs (the solver still runs underneath)"},
        {"name": "reset", "type": "raw_ui"},
        {"name": "bypass", "type": "bypass"},

        # Driven by the module's own logic (`prepend param ...`), never by the route
        {"name": "reseed", "type": "internal", "pix_target": ["pass", "rhs"]},
        {"name": "salt", "type": "internal", "pix_target": "seed"},
        {"name": "ph", "type": "internal", "pix_target": "enc"},
        {"name": "bypass_gate", "type": "internal"},
        {"name": "width", "type": "internal"},
        {"name": "height", "type": "internal"},
    ],

    "inlet_comment": "control",
    "draw_triggers": ["seed", "pass", "enc"],
    "bypass_mode": "param",

    "render_dim": {
        "width_param":  "width",
        "height_param": "height",
        "param_stages": ["enc"],
        "size_stages":  ["enc"],
    },

    "pix_chain": [
        {"id": "hold", "name": "#0_nematic_hold", "gen": "pass",               "n_inlets": 1, "n_outlets": 1, "pix_attrs": F128, "primary": False},
        {"id": "seed", "name": "#0_nematic_seed", "gen": "codebox_seed.gen",   "n_inlets": 1, "n_outlets": 1, "pix_attrs": F128, "primary": False},
        {"id": "pass", "name": "#0_nematic_pass", "gen": "codebox_pass.gen",   "n_inlets": 3, "n_outlets": 1, "pix_attrs": F128, "primary": False},
        {"id": "fx",   "name": "#0_nematic_fx",   "gen": "codebox_dft_fx.gen", "n_inlets": 1, "n_outlets": 1, "pix_attrs": F128, "primary": False},
        {"id": "fy",   "name": "#0_nematic_fy",   "gen": "codebox_dft_fy.gen", "n_inlets": 1, "n_outlets": 1, "pix_attrs": F128, "primary": False},
        {"id": "flow", "name": "#0_nematic_flow", "gen": "codebox_flow.gen",   "n_inlets": 1, "n_outlets": 1, "pix_attrs": F128, "primary": False},
        {"id": "iy",   "name": "#0_nematic_iy",   "gen": "codebox_dft_iy.gen", "n_inlets": 1, "n_outlets": 1, "pix_attrs": F128, "primary": False},
        {"id": "ix",   "name": "#0_nematic_ix",   "gen": "codebox_dft_ix.gen", "n_inlets": 1, "n_outlets": 1, "pix_attrs": F128, "primary": False},
        {"id": "rhs",  "name": "#0_nematic_rhs",  "gen": "codebox_rhs.gen",    "n_inlets": 3, "n_outlets": 1, "pix_attrs": F128, "primary": False},
        {"id": "fx2",  "name": "#0_nematic_fx2",  "gen": "codebox_dft_fx.gen", "n_inlets": 1, "n_outlets": 1, "pix_attrs": F128, "primary": False},
        {"id": "fy2",  "name": "#0_nematic_fy2",  "gen": "codebox_dft_fy.gen", "n_inlets": 1, "n_outlets": 1, "pix_attrs": F128, "primary": False},
        {"id": "upd",  "name": "#0_nematic_upd",  "gen": "codebox_upd.gen",    "n_inlets": 1, "n_outlets": 1, "pix_attrs": F128, "primary": False},
        {"id": "iy2",  "name": "#0_nematic_iy2",  "gen": "codebox_dft_iy.gen", "n_inlets": 1, "n_outlets": 1, "pix_attrs": F128, "primary": False},
        {"id": "ix2",  "name": "#0_nematic_ix2",  "gen": "codebox_dft_ix.gen", "n_inlets": 1, "n_outlets": 1, "pix_attrs": F128, "primary": False},
        {"id": "nl",   "name": "#0_nematic_nl",   "gen": "codebox_nl.gen",     "n_inlets": 1, "n_outlets": 1, "pix_attrs": F128, "primary": False},
        {"id": "enc",  "name": "#0_nematic_enc",  "gen": "codebox_enc.gen",    "n_inlets": 2, "n_outlets": 3,
         "pix_attrs": "@adapt 0 @type float32", "primary": True},
    ],
    "pix_wires": [
        ["hold", 0, "pass", 1],     # previous state (cold)
        ["seed", 0, "pass", 2],     # noise (cold)
        ["hold", 0, "rhs", 1],      # previous state (cold): rhs re-resolves the state as pass does
        ["seed", 0, "rhs", 2],      # noise (cold)
        ["pass", 0, "fx", 0], ["fx", 0, "fy", 0], ["fy", 0, "flow", 0],
        ["flow", 0, "iy", 0], ["iy", 0, "ix", 0], ["ix", 0, "rhs", 0],
        ["rhs", 0, "fx2", 0], ["fx2", 0, "fy2", 0], ["fy2", 0, "upd", 0],
        ["upd", 0, "iy2", 0], ["iy2", 0, "ix2", 0], ["ix2", 0, "nl", 0],
        ["nl", 0, "hold", 0],       # feedback edge
        ["nl", 0, "enc", 1],        # state -> encode (cold)
    ],
}


# ---- raw boxes: the reset logic and the orbit clock ------------------------------------------------------
#   reset: button / `reset` message / load --> [t b b b]   right: 0 -> [i] right inlet (restart the frame count);
#     middle: `param reseed 1` -> pass and rhs; left: [counter] -> prepend param salt -> seed (a new noise pattern each reset)
#   [r draw] -> [i] -> [+ 1] -> [i] ; [i] -> [sel 2] -> `param reseed 0` -> pass and rhs   (reseed stays 1 for three draw bangs, never a timer)
#   clock: [r draw] -> [f] -> [+ orbit] -> [expr $f1 - floor($f1)] -> [f] right inlet and -> [prepend param ph] -> enc (obj-5, the primary)
# Support pix ids are obj-50 ... in chain order (build/spec.md): hold 50, seed 51, pass 52, fx 53, fy 54, flow 55, iy 56, ix 57, rhs 58.
_PASS, _SEED, _RHS, _ENC = "obj-52", "obj-51", "obj-58", "obj-5"
_UI = [p["name"] for p in patcher["params"] if p["type"] in ("float", "int")]
_UI_BASE = 20


def _dial(name):
    return f"obj-{_UI_BASE + 3 * _UI.index(name)}"


def _box(i, cls, rect, **kw):
    b = {"id": f"obj-raw-{i}", "maxclass": cls, "patching_rect": rect}
    b.update(kw)
    return {"box": b}


def _obj(i, text, nin, nout, rect, otypes=None):
    return _box(i, "newobj", rect, text=text, numinlets=nin, numoutlets=nout, outlettype=otypes or [""] * nout)


def _msg(i, text, rect):
    return _box(i, "message", rect, text=text, numinlets=2, numoutlets=1, outlettype=[""])


def _line(src, so, dst, di):
    ref = lambda o: o if isinstance(o, str) else f"obj-raw-{o}"
    return {"patchline": {"source": [ref(src), so], "destination": [ref(dst), di]}}


patcher["raw_boxes"] = [
    _obj(15, "r dim", 0, 1, [330.0, 320.0, 40.0, 22.0]),
    _box(1, "button", [90.0, 320.0, 24.0, 24.0], numinlets=1, numoutlets=1, outlettype=["bang"],
         presentation=1, presentation_rect=[160.0, 113.0, 24.0, 24.0], varname="reset_button",
         hint="Re-quench the field from fresh noise"),
    _box(2, "comment", [90.0, 346.0, 50.0, 18.0], fontname="Ableton Sans Light", fontsize=9.5,
         numinlets=1, numoutlets=0, presentation=1, presentation_rect=[154.0, 95.0, 36.0, 18.0],
         text="Reset", textjustification=1, varname="lbl_reset"),
    _obj(3, "t b b b", 1, 3, [90.0, 380.0, 52.0, 22.0], ["bang", "bang", "bang"]),
    _obj(4, "loadbang", 1, 1, [200.0, 330.0, 60.0, 22.0], ["bang"]),
    _obj(5, "delay 200", 2, 1, [200.0, 355.0, 60.0, 22.0], ["bang"]),
    _msg(6, "0", [150.0, 420.0, 30.0, 22.0]),
    _msg(7, "param reseed 1", [90.0, 420.0, 80.0, 22.0]),
    _obj(8, "counter", 5, 4, [30.0, 420.0, 50.0, 22.0], ["int", "", "", "int"]),
    _obj(9, "prepend param salt", 1, 1, [30.0, 450.0, 110.0, 22.0]),
    _obj(10, "r draw", 0, 1, [260.0, 420.0, 50.0, 22.0]),
    _obj(11, "i", 2, 1, [260.0, 450.0, 30.0, 22.0], ["int"]),
    _obj(12, "+ 1", 2, 1, [300.0, 480.0, 30.0, 22.0], ["int"]),
    _obj(13, "sel 2", 2, 2, [260.0, 480.0, 40.0, 22.0], ["bang", ""]),
    _msg(14, "param reseed 0", [260.0, 510.0, 85.0, 22.0]),
    _obj(20, "r draw", 0, 1, [500.0, 320.0, 50.0, 22.0]),
    _obj(21, "f", 2, 1, [500.0, 360.0, 30.0, 22.0], ["float"]),
    _obj(22, "+ 0.", 2, 1, [500.0, 400.0, 40.0, 22.0], ["float"]),
    _obj(23, "expr $f1 - floor($f1)", 1, 1, [500.0, 440.0, 120.0, 22.0], ["float"]),
    _obj(24, "prepend param ph", 1, 1, [500.0, 480.0, 120.0, 22.0]),
]
patcher["raw_lines"] = [
    _line(15, 0, "obj-5", 0),        # r dim -> enc: the output follows the render size
    _line("obj-4", 9, 3, 0),         # route: `reset` is the 10th token, outlet 9
    _line(1, 0, 3, 0),               # button -> trigger
    _line(4, 0, 5, 0), _line(5, 0, 3, 0),     # loadbang -> delay -> trigger
    _line(3, 2, 6, 0), _line(6, 0, 11, 1),    # trigger right -> 0 -> [i] right inlet
    _line(3, 1, 7, 0), _line(7, 0, _PASS, 0), _line(7, 0, _RHS, 0),    # trigger middle -> reseed 1 -> pass and rhs
    _line(3, 0, 8, 0), _line(8, 0, 9, 0), _line(9, 0, _SEED, 0),       # trigger left -> counter -> salt
    _line(10, 0, 11, 0), _line(11, 0, 12, 0), _line(12, 0, 11, 1),     # draw -> [i] -> +1 -> [i]
    _line(11, 0, 13, 0), _line(13, 0, 14, 0), _line(14, 0, _PASS, 0), _line(14, 0, _RHS, 0),   # sel 2 -> reseed 0
    _line(20, 0, 21, 0), _line(21, 0, 22, 0), _line(22, 0, 23, 0), _line(23, 0, 21, 1), _line(23, 0, 24, 0),
    _line(24, 0, _ENC, 0),
    _line(_dial("orbit"), 0, 22, 1),
]


# ---- panel glyphs (2026-12-16, ideas/ui_design_concepts.md "Panel visuals") -------------------------------
# Every dial gets a glyph below it; the second row moves down 13 px to make room. Widget types are unchanged.
# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    "defects.ctl": {"presentation_rect": [4.0, 113.0, 34.0, 15.0]},
    "defects.label": {"presentation_rect": [-7.5, 95.0, 50.0, 18.0]},
    "look.ctl": {"presentation_rect": [78.0, 113.0, 27.0, 43.0]},
    "look.label": {"presentation_rect": [66.5, 95.0, 50.0, 18.0]},
    "orbit.ctl": {"presentation_rect": [41.0, 113.0, 34.0, 15.0]},
    "orbit.label": {"presentation_rect": [29.5, 95.0, 50.0, 18.0]},
    "source.ctl": {"presentation_rect": [111.0, 127.0, 47.0, 17.0]},
}
# END overrides
patcher["glyph_strips"] = [
    {"y": 81.0, "glyphs": [(n, g, 3.5 + i * 37.0) for i, (n, g) in enumerate(
        [("zeta", "stir"), ("align", "defects_fewer"), ("gamma", "swirl_calm"), ("scale", "grain_count"),
         ("rate", "speed_arrow")])]},
    {"y": 156.0, "glyphs": [("look", "hatch_angle", 77.5)]},
]

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "menus": ["source"],
    "rows": [["zeta", "align", "gamma"], ["scale", "rate", "look"], [None, "defects", "orbit"]],
    "buttons": ["reset"],
    "glyphs": {"defects": "two_marks", "orbit": "curl"},
}
