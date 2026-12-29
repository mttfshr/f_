"""
f_dynamics -- definition.py

Audio-style dynamics per pixel (or per element of a 1x1 / 128x1 control texture): a float32 follower with separate attack
and release times in milliseconds, evaluated from elapsed time per draw. Phase 2 (2026-11-25) has Slew, Gate / Expander and Peak hold;
The Compressor mode and the sidechain inlet (Phase 3) are in; the `detector` menu is deferred (.specify/stable/f_dynamics/tasks.md). Outlets: processed texture, level texture (Rec.709 luma of the follower), gate
texture (0 in Slew). See .specify/stable/f_dynamics/{spec,plan,tasks}.md.

One pix, `@type float32`, `@adapt 0` following the render size (`render_dim`, size only: the codebox reads `norm`).
It computes the state AND the three outlets (plan ADR-5, T011) and has a fourth outlet that only feeds the loop:
    state out4 -> hold (identity, `@adapt 1`) -> state in3 (cold)       last draw's state
`r draw` is the state pix's hot inlet 0 and the source texture rides cold inlet 2 (the f_vf_stamp pattern), so the
state advances exactly once per draw, connected or not. The `mode` menu has three entries (Compressor / Limiter is appended in Phase 3); the `detector` menu is
deferred to Phase 3 with the sidechain.

Elapsed time (G3, T013): `r draw` -> [t b b] -> [timer] (right outlet reads the time since the last draw, left restarts
it) -> `prepend param dt_ms` -> the state pix. The codebox clamps dt to 250 ms. The timer and the pix both hang on
`r draw`, so the Param can lag the render by one draw at most.
Reset (G3, FR-011): the `reset` message, the panel button and a load (after 200 ms) hold the Param `reseed` at 1 for three
draw bangs (never a timer; the f_vf_ch pattern), during which the follower is the source. Bypass is the codebox Param
`bypass_gate` (never native @bypass): the source on all three outlets, and the state is written as the source, so the
follower starts from the input when bypass ends (G4).
Sidechain (Phase 3, T051): the mod inlet's vs_inState flag -> `prepend param src_sidechain` -> the state pix, and -> [route param] -> [route src_sidechain] -> [change] -> the reset trigger, so a connect or disconnect re-seeds (T016). Not yet: re-seed on a render-size change (G3; needs a trigger Matt has not seen in Max).

Verification: tests/modules/dynamics (mirror, test_dynamics.py, bench_dynamics.py).
"""
from pathlib import Path

_HERE = Path(__file__).resolve().parent

patcher = {
    "name":               "f_dynamics",
    "prefix":             "dynamics",
    "object_name":        "#0_dynamics_state",
    "title":              "Dynamics",
    "archetype":          "processor",
    "bypass_mode":        "param",

    "presentation_width":  190,
    "presentation_height": 174,

    "outlets": [
        {"comment": "processed", "hint": "Slew and Peak hold: the follower, per channel, unclamped float32. Gate: the gated source. Bypass: the source."},
        {"comment": "level", "color": [0.6196078431372549, 0.9529411764705882, 0.6588235294117647, 1.0],
         "hint": "Rec.709 luma of the follower (Gate: of the source), replicated to RGB, A = 1 (float32, unclamped). Bypass: the source."},
        {"comment": "gate", "color": [0.6196078431372549, 0.9529411764705882, 0.6588235294117647, 1.0],
         "hint": "Gate: the gate flag, 0 or 1 replicated to RGB, A = 1. 0 in Slew and Peak hold. Bypass: the source."},
    ],

    "params": [
        {"name": "mode", "type": "menu", "options": ["Slew", "Gate", "Peak hold", "Compressor"], "default": 0, "label": "Mode",
         "hint": "Slew: each channel follows its input with an attack and a release. Gate: a luma gate with hysteresis and "
                 "hold scales the source (an expander when Ratio is low). Peak hold: rises, holds, then falls. Compressor: turns the source down where the level is above Threshold, by Ratio"},
        {"name": "attack",  "type": "float", "min": 0.0, "max": 2000.0, "default": 10.0, "label": "Attack",
         "hint": "Rise time constant in milliseconds: how fast a pixel follows its input upward. 0 = at once. "
                 "Reaches 63% of a step in this time"},
        {"name": "release", "type": "float", "min": 0.0, "max": 5000.0, "default": 250.0, "label": "Release",
         "hint": "Fall time constant in milliseconds: how fast a pixel follows its input downward. 0 = at once"},
        {"name": "threshold", "type": "float", "min": 0.0, "max": 1.0, "default": 0.5, "label": "Thresh",
         "hint": "Gate: linear luma level (Rec.709) where the gate opens, with Hysteresis centered on it. Compressor: the level above which the gain falls"},
        {"name": "ratio", "type": "float", "min": 1.0, "max": 100.0, "default": 4.0, "label": "Ratio",
         "hint": "Compressor: input change per output change above Threshold (4 = a quarter). Gate: how steeply a closed gate pulls a quiet pixel down: gain = (level / Threshold) ^ (Ratio - 1). "
                 "100 behaves as a hard gate"},
        {"name": "hold", "type": "float", "widget": "numbox", "min": 0.0, "max": 2000.0, "default": 100.0, "label": "Hold",
         "hint": "Gate and Peak hold: milliseconds the gate stays open after the level last reached the open threshold "
                 "(Gate) or the peak stays put (Peak hold) before the release starts"},
        {"name": "hysteresis", "type": "float", "widget": "numbox", "min": 0.0, "max": 0.5, "default": 0.1, "label": "Hyst",
         "hint": "Gate: total width of the band around Threshold. Opens above Threshold + half, closes below Threshold - half"},
        {"name": "floor_gain", "type": "float", "widget": "numbox", "min": 0.0, "max": 1.0, "default": 0.0, "label": "Floor",
         "hint": "Gate: the lowest gain a closed gate applies to the source. 0 = black, 1 = no gating"},
        {"name": "knee", "type": "float", "widget": "numbox", "min": 0.0, "max": 0.5, "default": 0.1, "label": "Knee",
         "hint": "Compressor: width of the soft knee around Threshold, linear level. 0 = a hard corner"},
        {"name": "makeup", "type": "float", "widget": "numbox", "min": 0.0, "max": 4.0, "default": 1.0, "label": "Makeup",
         "hint": "Compressor: a gain multiplier applied after the compression. The result is clamped to 0 to 1"},
        {"name": "reset",   "type": "raw_ui"},
        {"name": "bypass",  "type": "bypass"},

        # Driven by the module's own timer and reset logic (`prepend param ...`), never by the route
        {"name": "dt_ms",   "type": "internal"},
        {"name": "reseed",  "type": "internal"},
        # Set by the sidechain inlet's vs_inState via `prepend param` (1 = something is connected)
        {"name": "src_sidechain", "type": "internal"},
        # Driven by the bypass jsui (`prepend param bypass_gate`)
        {"name": "bypass_gate", "type": "internal"},
    ],

    "inlet_comment": "texture / control",
    "mod_inlets": [
        {"label": "sidechain texture (optional; detector when connected)", "vs_instate": True,
         "state_param": "src_sidechain", "fanout": [["state", 3]], "state_nodes": ["state"]},
    ],
    "inlet_fanout": {"texture": [["state", 1]]},
    "draw_triggers": ["state"],

    "render_dim": {"size_stages": ["state"]},

    "pix_chain": [
        {"id": "state", "name": "#0_dynamics_state", "gen": "codebox_state.gen", "n_inlets": 4, "n_outlets": 4,
         "pix_attrs": "@adapt 0 @dim 256 256 @type float32", "primary": True},
        {"id": "hold",  "name": "#0_dynamics_hold",  "gen": "pass", "n_inlets": 1, "n_outlets": 1,
         "pix_type": "float32", "adapt": True, "primary": False},
    ],
    "pix_wires": [
        ["state", 3, "hold", 0],     # state (outlet 4 of the codebox) -> hold
        ["hold",  0, "state", 2],    # last draw's state -> state in3 (cold)
    ],
}


# ---- elapsed time and reset (raw boxes) --------------------------------------------------------------------------
#   [r draw] -> [t b b]:  right -> [timer] right inlet (elapsed since the last draw) -> [prepend param dt_ms] -> state
#                         left  -> [timer] left inlet (restart)
#   reset: the route's `reset` outlet, the button, and loadbang -> delay 200 -> [t b b b]
#       right : 0 -> [i] right inlet (restart the draw count)       middle: `param reseed 1` -> state
#   [r draw] -> [i] -> [+ 1] -> [i] ; [i] -> [sel 3] -> `param reseed 0` -> state       (three draw bangs, as f_vf_ch)
# Ids: the state pix is the primary (obj-5) and the route obj-4; `reset` is the route's LAST outlet, after the two dials.
_N_CONTROLS = sum(1 for _p in patcher["params"] if _p["type"] in ("float", "int", "menu"))
_N_HEADER = sum(1 for _p in patcher["params"] if _p["type"] == "header_toggle")
_STATE = "obj-5"
_SC_FLAG = "obj-102"       # the sidechain inlet's `prepend param src_sidechain` (builder id; checked at build)


def _box(i, cls, rect, **kw):
    b = {"id": f"obj-raw-{i}", "maxclass": cls, "patching_rect": rect}
    b.update(kw)
    return {"box": b}


def _obj(i, text, nin, nout, rect, otypes=None):
    return _box(i, "newobj", rect, text=text, numinlets=nin, numoutlets=nout,
                outlettype=otypes or [""] * nout)


def _msg(i, text, rect):
    return _box(i, "message", rect, text=text, numinlets=2, numoutlets=1, outlettype=[""])


def _line(src, so, dst, di):
    ref = lambda o: o if isinstance(o, str) else f"obj-raw-{o}"      # int = a raw box, str = a full id
    return {"patchline": {"source": [ref(src), so], "destination": [ref(dst), di]}}


patcher["raw_boxes"] = [
    _box(1, "button", [90.0, 320.0, 24.0, 24.0], numinlets=1, numoutlets=1, outlettype=["bang"],
         presentation=1, presentation_rect=[4.0, 137.0, 20.0, 20.0], varname="reset_button",
         hint="Reset: the follower starts from the next frame instead of ramping from its old value"),
    _box(2, "comment", [90.0, 346.0, 50.0, 18.0], fontname="Ableton Sans Light", fontsize=9.5,
         numinlets=1, numoutlets=0, presentation=1, presentation_rect=[-11.0, 120.0, 50.0, 18.0],
         text="Reset", textjustification=1, varname="lbl_reset"),
    _obj(3, "t b b b", 1, 3, [90.0, 380.0, 52.0, 22.0], ["bang", "bang", "bang"]),
    _obj(4, "loadbang", 1, 1, [200.0, 330.0, 60.0, 22.0], ["bang"]),
    _obj(5, "delay 200", 2, 1, [200.0, 355.0, 60.0, 22.0], ["bang"]),
    _msg(6, "0", [150.0, 420.0, 30.0, 22.0]),
    _msg(7, "param reseed 1", [90.0, 420.0, 80.0, 22.0]),
    _obj(10, "r draw", 0, 1, [260.0, 420.0, 50.0, 22.0]),
    _obj(11, "i", 2, 1, [260.0, 450.0, 30.0, 22.0], ["int"]),
    _obj(12, "+ 1", 2, 1, [300.0, 480.0, 30.0, 22.0], ["int"]),
    _obj(13, "sel 3", 2, 2, [260.0, 480.0, 40.0, 22.0], ["bang", ""]),
    _msg(14, "param reseed 0", [260.0, 510.0, 85.0, 22.0]),
    # elapsed time per draw
    _obj(20, "r draw", 0, 1, [460.0, 420.0, 50.0, 22.0]),
    _obj(21, "t b b", 1, 2, [460.0, 450.0, 40.0, 22.0], ["bang", "bang"]),
    _obj(22, "timer", 2, 1, [460.0, 480.0, 40.0, 22.0], ["float"]),
    _obj(23, "prepend param dt_ms", 1, 1, [460.0, 510.0, 120.0, 22.0]),
    # sidechain connect / disconnect re-seeds (T016): the flag's `param src_sidechain N` -> change -> the reset trigger
    _obj(30, "route param", 1, 2, [660.0, 420.0, 70.0, 22.0]),
    _obj(31, "route src_sidechain", 1, 2, [660.0, 450.0, 110.0, 22.0]),
    _obj(32, "change", 1, 3, [660.0, 480.0, 50.0, 22.0], ["int", "int", "int"]),
]
patcher["raw_lines"] = [
    _line("obj-4", _N_CONTROLS + _N_HEADER, 3, 0),   # route: `reset` -> trigger (its last outlet)
    _line(1, 0, 3, 0),               # button -> trigger
    _line(4, 0, 5, 0), _line(5, 0, 3, 0),     # loadbang -> delay -> trigger
    _line(3, 2, 6, 0), _line(6, 0, 11, 1),    # trigger right -> 0 -> [i] right inlet
    _line(3, 1, 7, 0), _line(7, 0, _STATE, 0),      # trigger middle -> reseed 1 -> state
    _line(10, 0, 11, 0), _line(11, 0, 12, 0), _line(12, 0, 11, 1),    # draw -> [i] -> +1 -> [i]
    _line(11, 0, 13, 0), _line(13, 0, 14, 0), _line(14, 0, _STATE, 0),  # sel 3 -> reseed 0 -> state
    _line(20, 0, 21, 0),             # draw -> trigger
    _line(21, 1, 22, 1), _line(21, 0, 22, 0),   # right: read elapsed; left: restart
    _line(22, 0, 23, 0), _line(23, 0, _STATE, 0),   # elapsed -> `param dt_ms` -> state
    _line(_SC_FLAG, 0, 30, 0), _line(30, 0, 31, 0), _line(31, 0, 32, 0), _line(32, 0, 3, 0),   # flag change -> reset trigger
]

# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    "mode.ctl": {"presentation_rect": [2.0, 40.0, 40.0, 15.0]},
    "mode.label": {"presentation_rect": [-3.0, 20.0, 50.0, 18.0]},
}
# END overrides

# Collapsible drawing under the panel (2026-12-16, build/spec.md "panel_graph")
patcher["panel_graph"] = {"kind": "dynamics", "height": 100}

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "graph_top": True,
    "spread": True,
    "menus": ["mode"],
    "rows": [["attack", "release", "threshold", "ratio"], ["hold", "hysteresis", "floor_gain", "knee", "makeup"]],
    "buttons": ["reset"],
}
