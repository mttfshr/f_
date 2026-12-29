"""
f_wavetable -- definition.py   (spec .specify/f_wavetable/{spec,plan,tasks}.md; decisions confirmed by Matt 2026-11-25)

A waveform generator whose waveform is a texture: x is one cycle, y is a stack of frames, `position` scans the frames, an
optional second table is crossfaded in (`blend`), and Additive mode reads the same row as harmonic amplitudes. FM, PM and PWM
inlets as vs_wfg_3. With nothing patched it draws stripes from a built-in table (sine, triangle, saw, pulse).

  outlet 1  the waveform, 0..1 (float32)
  outlet 2  1 - outlet 1

Archetype `dual`: inlet 0 is table A through vs_inState (src_mode 0 = nothing patched = the built-in table); `r draw` renders
every frame; the output follows the render size (`render_dim`, `@adapt 0`). Dedicated optional inlets, each behind its own
vs_inState: table B (b_on), position mod, FM, PM, PWM (unconnected = black = no modulation). Bypass is `bypass_gate`:
outlet 1 black, outlet 2 white (a generator has no source; to be checked against the contract bench, T015).

Accumulate (User Story 9, T083; Matt's design 2026-11-26): `phase_mode` Stateless / Accumulate. In Accumulate each pixel keeps its
own phase (a float32 W x H state, R phase, A load flag), stepped once per frame by the `step` stage: `phi += rate + rate_gain *
FM texture`, then pulled toward the seed (`phase`, flat) by `leak` the short way round the cycle; `reset` puts it back on the
seed (press edge). Stage chain (after f_vf_erode's hold idiom):
    hold -> step -> hold   (step -> hold is the feedback, cold);   step -> primary inlet 7 (the state, cold)
The FM texture reaches the primary (Stateless FM) and `step` (the rate input). While Stateless the step reseeds every frame (D7);
bypass keeps the state running (D8). The module's outer inlets stay six; the primary has seven pix inlets.

Table size: a codebox cannot read a texture's size, so `table_w` / `table_h` are controls (default 128 x 1, the f_util_profile
row). Set them to the table's real size; a wrong size reads the wrong texels.

Sync (T050): messages from Vsynth's vs_sync reach the route only (no panel control), as in vs_wfg_3: `sync_lock` 0 to 3 presets
the rotation to 0 / 45 / 90 / 135 (expr 45. * $f1 -> the rotation dial); `time` (division index) and `sync_invert` go through
[vs_oldTime] (a coll of timediv.txt ratios, sign flipped by the invert flag) into the speed dial.

Time (G7, T050): `speed` feeds Vsynth's [vs_newTime] (inlets shape, freq, speed; it reads `r vs_ntime` and `r trig_res`, so a
global reset needs no wiring) whose `time $1` message loses its word in [zl slice 1] and becomes `param time_clk`. Shape and freq inlets get a loadbang 1, which
selects the same output branch as vs_wfg_3 with a nonzero shape. NOT wired: sync_lock / sync_invert (in vs_wfg_3 sync_lock
presets the angle 0/45/90/135 and sync_invert flips the speed, through vs_sync / vs_oldTime; traced offline 2026-11-25).

Verification: tests/modules/wavetable (mirror, 28 tests), tests/modules/wavetable/bench_wavetable.py (the codebox on the GPU).
"""
from pathlib import Path

_HERE = Path(__file__).parent

patcher = {
    "name":        "f_wavetable",
    "prefix":      "wavetable",
    "object_name": "#0_wavetable_pix",
    "title":       "Wavetable",
    "archetype":   "dual",

    "render_dim": {
        "width_param":  "width",
        "height_param": "height",
        "param_stages": ["primary"],
        "size_stages":  ["primary", "hold", "step"],
    },
    "bypass_mode": "param",
    "draw_triggers": ["hold"],

    "presentation_width":  227,
    "presentation_height": 284,

    "inlet_comment": "table A (texture: x = one cycle, y = frames) / control",
    "mod_inlets": [
        {"label": "table B (optional; crossfaded in by blend)", "state_param": "b_on"},
        {"label": "position modulation (optional; added to position, 0..1)"},
        {"label": "FM (optional; Stateless: frequency scaled by 1 + fm * input. Accumulate: the per-pixel rate input)",
         "fanout": [["primary", 3], ["step", 1]]},
        {"label": "PM (optional; phase shifted by pm * input)"},
        {"label": "PWM (optional; warps the cycle: a pulse-width skew)"},
    ],

    "params": [
        {"name": "wt_mode", "type": "menu", "options": ["Wavetable", "Additive"], "default": 0, "label": "Mode",
         "hint": "Wavetable: the table row is the waveform. Additive: texel k of the row is the amplitude of harmonic k"},
        {"name": "tbl_pol", "type": "menu", "options": ["Unipolar", "Bipolar"], "default": 0, "label": "Table",
         "hint": "Unipolar: table values 0..1 as given. Bipolar: -1..1 mapped to 0..1. Applies to a patched table, not the built-in one"},
        {"name": "freq", "type": "float", "min": 0.0, "max": 40.0, "default": 6.0, "label": "Freq",
         "hint": "Cycles across the frame height (aspect-correct stripes)"},
        {"name": "rotation", "type": "float", "min": 0.0, "max": 360.0, "default": 0.0, "label": "Rot",
         "hint": "Rotates the stripes (degrees)"},
        {"name": "frame_pos", "route_name": "position", "type": "float", "min": 0.0, "max": 1.0, "default": 0.0, "label": "Pos",
         "hint": "Frame scan: 0 is the first row of the table, 1 the last, linear between. Clamps. The position inlet adds to it"},
        {"name": "tbl_blend", "route_name": "blend", "type": "float", "widget": "numbox", "min": 0.0, "max": 1.0, "default": 0.0, "label": "Blend",
         "hint": "0 is table A, 1 is table B. No effect without a table on the second inlet"},
        {"name": "harmonics", "type": "float", "widget": "numbox", "min": 1.0, "max": 64.0, "default": 16.0, "label": "Harm",
         "hint": "Additive: how many harmonics are summed (the sum is normalized, so the wave stays 0..1)"},
        {"name": "fm", "type": "float", "min": 0.0, "max": 5.0, "default": 0.0, "label": "FM",
         "hint": "FM depth: frequency times 1 + fm * the FM inlet"},
        {"name": "pm", "type": "float", "min": 0.0, "max": 5.0, "default": 0.0, "label": "PM",
         "hint": "PM depth: phase shifted by pm * the PM inlet, in cycles"},
        {"name": "pwm", "type": "float", "min": -1.0, "max": 1.0, "default": 0.0, "label": "PWM",
         "hint": "PWM depth: pulse-width skew of the cycle by pwm * the PWM inlet; 0 is the plain read"},
        {"name": "phase", "type": "float", "widget": "numbox", "min": 0.0, "max": 1.0, "default": 0.0, "label": "Phase",
         "pix_target": ["primary", "step"],
         "hint": "Stateless: phase offset in cycles. Accumulate: the starting phase every pixel resets and leaks to (read as given)"},
        {"name": "speed", "type": "float", "widget": "numbox", "min": -10.0, "max": 10.0, "default": 0.0, "label": "Speed", "pix_wire": False,
         "hint": "Animation speed through vs_newTime (global time times speed, wrapped), either direction. 0 freezes. trig_res resets it"},
        {"name": "table_w", "type": "int", "min": 1, "max": 4096, "default": 128, "label": "Tbl W",
         "hint": "Width of the table texture in texels (a codebox cannot read it). 128 is an f_util_profile row"},
        {"name": "table_h", "type": "int", "min": 1, "max": 4096, "default": 1, "label": "Tbl H",
         "hint": "Height of the table texture in texels (the number of frames)"},
        # Messages from Vsynth's [vs_sync] module (no panel control here; they answer to the route only, as in vs_wfg_3)
        {"name": "sync_lock",   "type": "int", "min": 0, "max": 3, "default": 0, "label": "Sync lock", "ui": False, "pix_wire": False,
         "hint": "From vs_sync: 0 to 3 presets the angle to 0, 45, 90, 135 degrees"},
        {"name": "sync_invert", "type": "int", "min": 0, "max": 1, "default": 0, "label": "Sync inv", "ui": False, "pix_wire": False,
         "hint": "From vs_sync: 1 flips the sign of the speed set by the time division"},
        {"name": "time_div",    "type": "int", "min": 0, "max": 10, "default": 0, "label": "Sync time", "route_name": "time", "ui": False, "pix_wire": False,
         "hint": "From vs_sync: time division index into timediv.txt (0, 1/16, 1/5 ... 10, negative); sets speed through vs_oldTime"},
        # Accumulate (T083, D1 to D8). Ranges and defaults are PROVISIONAL (set at the first look, T086).
        {"name": "phase_mode", "type": "text_button", "options": ["Stateless", "Accumulate"], "default": 0, "label": "Phase",
         "pix_target": ["primary", "step"],
         "hint": "Stateless: the phase is the stripe ramp plus time (Freq, Rot, Speed). Accumulate: every pixel keeps its own phase; the FM inlet is its rate (Rate, Gain, Leak, Reset) and the Phase number is the starting phase. Switching to Accumulate starts from the flat seed"},
        {"name": "rate", "type": "float", "widget": "numbox", "min": -0.1, "max": 0.1, "default": 0.01, "label": "Rate",
         "pix_target": "step",
         "hint": "Accumulate only: phase added to every pixel each frame, in cycles per frame (60 fps assumed). 0.01 is about 0.6 cycles per second. PROVISIONAL"},
        {"name": "rate_gain", "type": "float", "widget": "numbox", "min": -0.1, "max": 0.1, "default": 0.05, "label": "R.gain",
         "pix_target": "step",
         "hint": "Accumulate only: how much the FM texture adds to the rate, in cycles per frame at full white. Negative runs the other way. PROVISIONAL"},
        {"name": "leak", "type": "float", "widget": "numbox", "min": 0.0, "max": 1.0, "default": 0.02, "label": "Leak",
         "pix_target": "step",
         "hint": "Accumulate only: how fast each pixel's phase relaxes to the starting phase, the short way round the cycle. 0 never; 1 snaps back each frame. About 1 / Leak frames to fade. PROVISIONAL"},
        {"name": "reset", "type": "gate_button", "label": "Reset", "gate_param": "reset_gate",
         "rect": [8.0, 250.0, 32.0, 32.0], "label_rect": [-1.0, 232.0, 50.0, 18.0],
         "hint": "Accumulate only: put every pixel back on the starting phase. Holding does not reset again"},
        {"name": "bypass", "type": "bypass"},

        {"name": "reset_gate",  "type": "internal", "pix_target": "step"},
        {"name": "time_clk",    "type": "internal"},
        {"name": "src_mode",    "type": "internal"},
        {"name": "b_on",        "type": "internal"},
        {"name": "bypass_gate", "type": "internal"},
        {"name": "width",       "type": "internal"},
        {"name": "height",      "type": "internal"},
    ],

    "outlets": [
        {"comment": "waveform (0..1)", "signal_type": "float32"},
        {"comment": "inverted waveform (1 - outlet 1)", "signal_type": "float32"},
    ],

    "pix_chain": [
        {"id": "hold",    "name": "#0_wavetable_hold", "gen": "codebox_hold.gen", "n_inlets": 2, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @dim 256 256 @type float32", "primary": False},
        {"id": "step",    "name": "#0_wavetable_step", "gen": "codebox_step.gen", "n_inlets": 2, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @dim 256 256 @type float32", "primary": False},
        {"id": "primary", "name": "#0_wavetable_pix",  "gen": "codebox_wavetable.gen", "n_inlets": 7, "n_outlets": 2,
         "pix_attrs": "@adapt 0 @dim 256 256 @type float32", "primary": True},
    ],

    # [src_id, src_outlet, dst_id, dst_inlet]
    "pix_wires": [
        ["hold", 0, "step", 0],           # the state: step's one hot inlet
        ["step", 0, "hold", 1],           # feedback edge: cold inlet (the draw bang is the hot one)
        ["step", 0, "primary", 6],        # state -> the primary's seventh inlet (cold)
    ],
}

# ---- time (raw boxes): [loadbang] -> [1] -> vs_newTime shape and freq; speed dial -> vs_newTime; time $1 -> param time_clk
_UI = [p["name"] for p in patcher["params"] if p["type"] in ("float", "int", "menu")]
_UI_BASE = 20
_PIX = "obj-5"
_ROUTE = "obj-4"       # the control `route`; its outlets follow the control params in order: sync_lock 14, sync_invert 15, time 16


def _dial(name):
    return f"obj-{_UI_BASE + 3 * _UI.index(name)}"


def _box(i, cls, rect, **kw):
    b = {"id": f"obj-raw-{i}", "maxclass": cls, "patching_rect": rect}
    b.update(kw)
    return {"box": b}


def _obj(i, text, nin, nout, rect, otypes=None):
    return _box(i, "newobj", rect, text=text, numinlets=nin, numoutlets=nout, outlettype=otypes or [""] * nout)


def _line(src, so, dst, di):
    ref = lambda o: o if isinstance(o, str) else f"obj-raw-{o}"
    return {"patchline": {"source": [ref(src), so], "destination": [ref(dst), di]}}


patcher["raw_boxes"] = [
    _obj(1, "r draw", 0, 1, [500.0, 320.0, 50.0, 22.0]),
    _obj(2, "loadbang", 0, 1, [500.0, 360.0, 60.0, 22.0], ["bang"]),
    _obj(3, "1", 2, 1, [500.0, 400.0, 30.0, 22.0]),
    _obj(4, "vs_newTime", 3, 1, [500.0, 440.0, 80.0, 22.0]),
    _obj(5, "zl slice 1", 2, 2, [500.0, 480.0, 70.0, 22.0]),
    _obj(6, "prepend param time_clk", 1, 1, [500.0, 520.0, 140.0, 22.0]),
    _obj(7, "expr 45. * $f1", 1, 1, [700.0, 360.0, 100.0, 22.0], ["float"]),      # sync_lock 0..3 -> 0, 45, 90, 135 degrees
    _obj(8, "vs_oldTime", 2, 1, [700.0, 440.0, 80.0, 22.0]),                      # invert flag, time index -> speed
]
patcher["raw_lines"] = [
    _line(2, 0, 3, 0),
    _line(3, 0, 4, 0),             # shape
    _line(3, 0, 4, 1),             # freq
    _line(_dial("speed"), 0, 4, 2),
    _line(4, 0, 5, 0),
    _line(5, 1, 6, 0),         # the list after the word `time`
    _line(6, 0, _PIX, 0),
    _line(_ROUTE, 14, 7, 0),       # sync_lock -> angle preset -> the rotation dial (as vs_wfg_3's oldSync -> angle)
    _line(7, 0, _dial("rotation"), 0),
    _line(_ROUTE, 15, 8, 0),       # sync_invert -> vs_oldTime
    _line(_ROUTE, 16, 8, 1),       # time (division index) -> vs_oldTime
    _line(8, 0, _dial("speed"), 0),
    _line(1, 0, _PIX, 0),          # r draw -> the pix (render trigger; vs_black alone does not draw)
]


# Accumulate controls (T084, Matt's design 2026-11-26; rules from vsynth-bpatcher "Widget roles and panel layout"):
#   phase_mode  text_button in the title bar, like f_vf_erode's Polarity: rule 2a (a discrete choice of two) and the character switch.
#   rate        numbox, rule 1 secondary (tuned, like `speed`).      rate_gain  numbox, rule 2b (a companion amount, `gain`).
#   leak        numbox, rule 1 secondary (tunes how long the memory lasts).   reset  gate_button (a held press, like Wet).
# Rule 3 (no numbox on the first row) holds: all four sit in a new fourth row under the existing three. The seven existing dials
# predate the rule and are left as they are (rule 4). Accumulate-only and Stateless-only controls are not hidden by mode: the
# rules do not cover mode-dependent params, so the hints say which mode each belongs to.
_ROW4 = 224.0
patcher["overrides"] = {
    "phase_mode.ctl": {"presentation_rect": [108.0, 2.0, 78.0, 17.0]},
    "rate.ctl":       {"presentation_rect": [78.0, _ROW4, 34.0, 15.0]},
    "rate.label":     {"presentation_rect": [66.5, _ROW4 - 18.0, 50.0, 18.0]},
    "rate_gain.ctl":  {"presentation_rect": [115.0, _ROW4, 34.0, 15.0]},
    "rate_gain.label": {"presentation_rect": [103.5, _ROW4 - 18.0, 50.0, 18.0]},
    "leak.ctl":       {"presentation_rect": [152.0, _ROW4, 34.0, 15.0]},
    "leak.label":     {"presentation_rect": [140.5, _ROW4 - 18.0, 50.0, 18.0]},
}

# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    "fm.ctl": {"presentation_rect": [78.0, 113.0, 27.0, 43.0]},
    "fm.label": {"presentation_rect": [66.5, 95.0, 50.0, 18.0]},
    "harmonics.ctl": {"presentation_rect": [41.0, 113.0, 34.0, 15.0]},
    "harmonics.label": {"presentation_rect": [29.5, 95.0, 50.0, 18.0]},
    "leak.ctl": {"presentation_rect": [152.0, 250.0, 34.0, 15.0]},
    "leak.label": {"presentation_rect": [140.5, 232.0, 50.0, 18.0]},
    "phase.ctl": {"presentation_rect": [4.0, 188.0, 34.0, 15.0]},
    "phase.label": {"presentation_rect": [-7.5, 170.0, 50.0, 18.0]},
    "phase_mode.ctl": {"presentation_rect": [108.0, 2.0, 78.0, 17.0]},
    "pm.ctl": {"presentation_rect": [115.0, 113.0, 27.0, 43.0]},
    "pm.label": {"presentation_rect": [103.5, 95.0, 50.0, 18.0]},
    "pwm.ctl": {"presentation_rect": [152.0, 113.0, 27.0, 43.0]},
    "pwm.label": {"presentation_rect": [140.5, 95.0, 50.0, 18.0]},
    "rate.ctl": {"presentation_rect": [78.0, 250.0, 34.0, 15.0]},
    "rate.label": {"presentation_rect": [66.5, 232.0, 50.0, 18.0]},
    "rate_gain.ctl": {"presentation_rect": [115.0, 250.0, 34.0, 15.0]},
    "rate_gain.label": {"presentation_rect": [103.5, 232.0, 50.0, 18.0]},
    "speed.ctl": {"presentation_rect": [41.0, 188.0, 34.0, 15.0]},
    "speed.label": {"presentation_rect": [29.5, 170.0, 50.0, 18.0]},
    "table_h.ctl": {"presentation_rect": [115.0, 188.0, 34.0, 15.0]},
    "table_h.label": {"presentation_rect": [103.5, 170.0, 50.0, 18.0]},
    "table_w.ctl": {"presentation_rect": [78.0, 188.0, 34.0, 15.0]},
    "table_w.label": {"presentation_rect": [66.5, 170.0, 50.0, 18.0]},
    "tbl_blend.ctl": {"presentation_rect": [4.0, 113.0, 27.0, 43.0]},
    "tbl_blend.label": {"presentation_rect": [-7.5, 95.0, 50.0, 18.0]},
}
# END overrides

# Panel glyphs (2026-12-16, ideas/ui_design_concepts.md "Panel visuals"): below each dial, above each number box.
patcher["glyph_strips"] = [
    {"y": 81.0, "glyphs": [("freq", "line_count", 77.5), ("rotation", "hatch_angle", 114.5), ("frame_pos", "a_to_b", 151.5)]},
    {"y": 156.0, "glyphs": [("tbl_blend", "a_to_b", 3.5), ("harmonics", "octaves", 44.0)]},
]

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "menus": ["wt_mode", "tbl_pol", "phase_mode"],
    "rows": [["freq", "rotation", "frame_pos", "fm", "pm", "pwm"],
             ["tbl_blend", "harmonics", "phase", "speed", "table_w", "table_h"], ["rate", "rate_gain", "leak"]],
    "buttons": ["reset"],
    "glyphs": {"fm": "freq_mod", "pm": "wave_shift", "pwm": "pulse_width", "phase": "wave_shift", "speed": "speed_arrow",
               "table_w": "cell_count", "table_h": "cell_count", "rate": "speed_arrow", "rate_gain": "gain_bar",
               "leak": "fade_tail"},
}
