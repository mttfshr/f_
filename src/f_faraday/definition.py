"""
f_faraday -- definition.py   (spec, plan and tasks in .specify/stable/f_faraday/)

A shaken sheet of liquid (Faraday waves), played by pitch and loudness: pitch sets how many waves cross the frame, loudness
whether they stand and how high. Stripes, squares (Square) or a hexagonal layout of dots (Skew). A generator.

  inlet 0   control messages: hz, amp, note (MIDI; 0 is silence), square, skew, sway, speed, reset
  inlet 1   picture, optional: its brightness sets the loudness from place to place
  outlet 0  height, gray
  outlet 1  the slope as an f_vecfield

Stage chain (256 x 256, one step a frame, the state is kept as a spectrum):
    hold -> pass -> spec -> iy -> ix -> real -> fx -> fy -> hold      (the last cord is the feedback)
    ix -> enc (render size) -> outlets
The `r draw` bang goes to pass and enc (draw_triggers); the state returns on a cold inlet, so the loop advances once per
rendered frame.

Around the chain, on every `r draw` (raw boxes below): the noise counter, the frame's length in seconds, the loudness with
the note's on or off, its rise since the last frame (the jolt, on for one frame), and the phase of the sway.

Verification: tests/modules/faraday (mirror 12 tests, bench_faraday.py the codeboxes, bench_faraday_module.py this patcher).
"""


def _node(i, gen, n_in, n_out=1, primary=False):
    dim = "" if primary else " @dim 256 256"
    return {"id": i, "name": f"#0_faraday_{i}", "gen": gen, "n_inlets": n_in, "n_outlets": n_out,
            "pix_attrs": f"@adapt 0{dim} @type float32", "primary": primary}


_CHAIN = [
    _node("hold", "pass", 1),
    _node("pass", "codebox_pass.gen", 2),
    _node("spec", "codebox_spec.gen", 1),
    _node("iy", "codebox_dft_iy.gen", 1),
    _node("ix", "codebox_dft_ix.gen", 1),
    _node("real", "codebox_real.gen", 2),
    _node("fx", "codebox_dft_fx.gen", 1),
    _node("fy", "codebox_dft_fy.gen", 1),
    _node("enc", "codebox_enc.gen", 2, n_out=2, primary=True),
]

patcher = {
    "name":   "f_faraday",
    "prefix": "faraday",
    "title":  "Faraday",

    "archetype": "source",
    "pix_type":  "float32",

    "outlets": [{"comment": "height"}, {"type": "vec", "comment": "vecfield: the slope of the surface, uphill"}],

    "presentation_width":  190,
    "presentation_height": 150,

    # Dials for what is played, a number box for the sway's rate, Restart beside it.
    "params": [
        {"name": "pitch", "type": "float", "route_name": "hz", "min": 82.0, "max": 880.0, "default": 165.0,
         "label": "Pitch", "pix_target": "spec",
         "hint": "Pitch in Hz: higher puts more, finer waves across the frame (7 at 110 Hz). Messages: hz, or note (MIDI)"},
        {"name": "loud", "type": "float", "route_name": "amp", "min": 0.0, "max": 1.0, "default": 0.6,
         "label": "Loudness", "pix_wire": False,
         "hint": "How hard the sheet is shaken. Below 0.2 it goes flat; a sudden rise jolts it. Message: amp"},
        {"name": "square", "type": "float", "min": 0.0, "max": 1.0, "default": 1.0, "label": "Square",
         "pix_target": "real", "hint": "0 gives stripes, 1 a grid of squares"},
        {"name": "skew", "type": "float", "min": 0.0, "max": 1.0, "default": 0.0, "label": "Skew",
         "pix_target": "real", "hint": "Favors peaks over hollows: dots in a hexagonal layout take over (turn Square down)"},
        {"name": "sway", "type": "float", "min": 0.0, "max": 1.0, "default": 0.1, "label": "Sway",
         "pix_target": "enc", "hint": "How far the waves rise and fall in place. 1 turns the surface over, peaks to hollows and back"},
        {"name": "speed", "type": "float",  "min": 0.0, "max": 4.0, "default": 0.5, "label": "Speed",
         "pix_wire": False, "hint": "Sways per second"},
        {"name": "note", "type": "raw_ui"},
        {"name": "reset", "type": "raw_ui"},
        {"name": "bypass", "type": "bypass"},

        # Driven by the module itself (`prepend param ...`), never by the route
        {"name": "reset_gate", "type": "internal"},
        {"name": "rise", "type": "internal"},
        {"name": "salt", "type": "internal"},
        {"name": "dt", "type": "internal"},
        {"name": "turn", "type": "internal"},
        {"name": "src_pic", "type": "internal"},
        {"name": "width", "type": "internal"},
        {"name": "height", "type": "internal"},
        {"name": "bypass_gate", "type": "internal"},
    ],

    "inlet_comment": "control",
    "mod_inlets": [
        {"label":       "picture (optional; its brightness sets the loudness from place to place)",
         "state_param": "src_pic",
         "fanout":      [["real", 1]],
         "state_nodes": ["real"]},
    ],
    "draw_triggers": ["pass", "enc"],
    "bypass_mode": "param",             # on enc only: the solver keeps running underneath
    "render_dim": {"size_stages": ["enc"], "width_param": "width", "height_param": "height",
                   "param_stages": ["spec", "enc"]},

    "pix_chain": _CHAIN,
    "pix_wires": [
        ["hold", 0, "pass", 1],         # last frame's state (cold)
        ["pass", 0, "spec", 0], ["spec", 0, "iy", 0], ["iy", 0, "ix", 0], ["ix", 0, "real", 0],
        ["real", 0, "fx", 0], ["fx", 0, "fy", 0],
        ["fy", 0, "hold", 0],           # feedback edge
        ["ix", 0, "enc", 1],            # height and slopes (cold)
    ],
}


# ---- raw boxes: restart, and what happens on every frame ------------------------------------------------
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


# Builder ids: the support stages from obj-50 in chain order, enc obj-5, the route obj-4, widget k at obj-(20 + 3k)
_PIX = {n["id"]: f"obj-{50 + i}" for i, n in enumerate(c for c in _CHAIN if not c["primary"])}
_PIX["enc"] = "obj-5"
_ROUTE, _PITCH, _LOUD, _SPEED = "obj-4", "obj-20", "obj-23", "obj-35"
_OUT_NOTE, _OUT_RESET = 6, 7            # route outlets: hz amp square skew sway speed = 0..5, note 6, reset 7

#   Restart: button / `reset` / load --> [t b b]
#       right : 0 -> [i] right inlet                restart the frame count
#       left  : `param reset_gate 1` -> pass         clear the state
#   Every frame: [r draw] -> [t b b b b], from the right:
#       3  [i] -> [+ 1] -> [i]; [i] -> [sel 2] -> [t b b]: `param reset_gate 0`; 0 -> last loudness and sway phase.
#          Three draws, never a timer: if rendering has not started the restart waits. The jolt then comes from flat.
#       2  loudness [f] -> [* note on] -> [t f f f]: right `param loud`; middle rise = max(now - last, 0) -> `param rise`;
#          left now -> last. rise is not 0 for exactly one frame, because the next draw sends 0.
#       1  [counter 0 1023] -> `param salt`           new noise each frame
#       0  [cpuclock] -> seconds since the last draw -> `param dt`; phase = fract(phase + speed dt) -> `param turn`
#   note: above 0 -> [mtof] -> the Pitch dial; 0 turns the note off. Any new pitch turns it on again.
patcher["raw_boxes"] = [
    _box(1, "button", [90.0, 320.0, 24.0, 24.0], numinlets=1, numoutlets=1, outlettype=["bang"], parameter_enable=0,
         presentation=1, presentation_rect=[44.0, 113.0, 28.0, 28.0], varname="reset_button",
         hint="Flatten the sheet and let the waves grow again"),
    _box(2, "comment", [90.0, 346.0, 50.0, 18.0], fontname="Ableton Sans Light", fontsize=9.5,
         numinlets=1, numoutlets=0, presentation=1, presentation_rect=[33.0, 95.0, 50.0, 18.0],
         text="Restart", textjustification=1, varname="lbl_reset"),
    _obj(3, "t b b", 1, 2, [90.0, 380.0, 40.0, 22.0], ["bang", "bang"]),
    _obj(4, "loadbang", 1, 1, [200.0, 330.0, 60.0, 22.0], ["bang"]),
    _obj(5, "delay 200", 2, 1, [200.0, 355.0, 60.0, 22.0], ["bang"]),
    _msg(6, "0", [150.0, 420.0, 30.0, 22.0]),
    _msg(7, "param reset_gate 1", [20.0, 420.0, 115.0, 22.0]),
    _obj(10, "r draw", 0, 1, [420.0, 330.0, 50.0, 22.0]),
    _obj(11, "t b b b b", 1, 4, [420.0, 360.0, 60.0, 22.0], ["bang", "bang", "bang", "bang"]),
    # 3: the restart count
    _obj(12, "i", 2, 1, [150.0, 450.0, 30.0, 22.0], ["int"]),
    _obj(13, "+ 1", 2, 1, [200.0, 480.0, 30.0, 22.0], ["int"]),
    _obj(14, "sel 2", 2, 2, [150.0, 480.0, 40.0, 22.0], ["bang", ""]),
    _obj(15, "t b b", 1, 2, [150.0, 510.0, 40.0, 22.0], ["bang", "bang"]),
    _msg(16, "param reset_gate 0", [20.0, 540.0, 115.0, 22.0]),
    _msg(17, "0.", [180.0, 540.0, 30.0, 22.0]),
    # 2: loudness and the jolt
    _obj(20, "f 0.6", 2, 1, [300.0, 420.0, 40.0, 22.0], ["float"]),
    _obj(21, "* 1.", 2, 1, [300.0, 450.0, 40.0, 22.0], ["float"]),
    _obj(22, "t f f f", 1, 3, [300.0, 480.0, 50.0, 22.0], ["float", "float", "float"]),
    _obj(23, "change -1.", 1, 3, [360.0, 510.0, 65.0, 22.0], ["", "int", "int"]),
    _obj(24, "prepend param loud", 1, 1, [360.0, 540.0, 115.0, 22.0]),
    _obj(25, "expr max($f1-$f2,0.)", 2, 1, [230.0, 570.0, 120.0, 22.0], ["float"]),
    _obj(26, "change 0.", 1, 3, [230.0, 600.0, 60.0, 22.0], ["", "int", "int"]),
    _obj(27, "prepend param rise", 1, 1, [230.0, 630.0, 110.0, 22.0]),
    # 1: new noise each frame
    _obj(30, "counter 0 1023", 5, 4, [500.0, 420.0, 95.0, 22.0], ["int", "", "", "int"]),
    _obj(31, "prepend param salt", 1, 1, [500.0, 450.0, 110.0, 22.0]),
    # 0: the clock, counted as at most .1 s a frame (the codeboxes stop at 1/30)
    _obj(40, "cpuclock", 1, 1, [640.0, 420.0, 60.0, 22.0], ["float"]),
    _obj(41, "t f f", 1, 2, [640.0, 450.0, 40.0, 22.0], ["float", "float"]),
    _obj(42, "expr min(max($f1-$f2,0.),100.)*0.001", 2, 1, [660.0, 480.0, 215.0, 22.0], ["float"]),
    _obj(43, "t f f", 1, 2, [660.0, 510.0, 40.0, 22.0], ["float", "float"]),
    _obj(44, "prepend param dt", 1, 1, [760.0, 540.0, 100.0, 22.0]),
    _obj(45, "expr $f1*$f2+$f3-floor($f1*$f2+$f3)", 3, 1, [660.0, 570.0, 220.0, 22.0], ["float"]),
    _obj(46, "t f f", 1, 2, [660.0, 600.0, 40.0, 22.0], ["float", "float"]),
    _obj(47, "prepend param turn", 1, 1, [660.0, 630.0, 110.0, 22.0]),
    # note
    _obj(50, "if $f1 > 0. then $f1 else out2 0.", 1, 2, [900.0, 420.0, 180.0, 22.0]),
    _obj(51, "mtof", 1, 1, [900.0, 450.0, 40.0, 22.0]),
    _obj(52, "t b", 1, 1, [900.0, 510.0, 30.0, 22.0], ["bang"]),
    _msg(53, "1.", [900.0, 540.0, 30.0, 22.0]),
]
patcher["raw_lines"] = [
    _line(_ROUTE, _OUT_RESET, 3, 0), _line(1, 0, 3, 0), _line(4, 0, 5, 0), _line(5, 0, 3, 0),
    _line(3, 1, 6, 0), _line(6, 0, 12, 1),
    _line(3, 0, 7, 0), _line(7, 0, _PIX["pass"], 0),
    _line(10, 0, 11, 0),
    _line(11, 3, 12, 0), _line(12, 0, 13, 0), _line(13, 0, 12, 1), _line(12, 0, 14, 0),
    _line(14, 0, 15, 0), _line(15, 0, 16, 0), _line(16, 0, _PIX["pass"], 0),
    _line(15, 1, 17, 0), _line(17, 0, 25, 1), _line(17, 0, 45, 2),
    _line(_LOUD, 0, 20, 1), _line(11, 2, 20, 0), _line(20, 0, 21, 0), _line(21, 0, 22, 0),
    _line(22, 2, 23, 0), _line(23, 0, 24, 0), _line(24, 0, _PIX["spec"], 0), _line(24, 0, _PIX["real"], 0),
    _line(22, 1, 25, 0), _line(25, 0, 26, 0), _line(26, 0, 27, 0), _line(27, 0, _PIX["spec"], 0),
    _line(22, 0, 25, 1),
    _line(11, 1, 30, 0), _line(30, 0, 31, 0), _line(31, 0, _PIX["spec"], 0), _line(31, 0, _PIX["real"], 0),
    _line(11, 0, 40, 0), _line(40, 0, 41, 0), _line(41, 1, 42, 0), _line(41, 0, 42, 1), _line(42, 0, 43, 0),
    _line(43, 1, 44, 0), _line(44, 0, _PIX["spec"], 0), _line(44, 0, _PIX["real"], 0),
    _line(43, 0, 45, 0), _line(_SPEED, 0, 45, 1), _line(45, 0, 46, 0), _line(46, 1, 45, 2),
    _line(46, 0, 47, 0), _line(47, 0, _PIX["enc"], 0),
    _line(_ROUTE, _OUT_NOTE, 50, 0), _line(50, 0, 51, 0), _line(51, 0, _PITCH, 0), _line(50, 1, 21, 1),
    _line(_PITCH, 0, 52, 0), _line(52, 0, 53, 0), _line(53, 0, 21, 1),
]

# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    "speed.ctl": {"presentation_rect": [4.0, 126.0, 34.0, 15.0]},
    "speed.label": {"presentation_rect": [2.0, 95.0, 38.0, 18.0]},
}
# END overrides

# Panel glyphs (ideas/ui_design_concepts.md "Panel visuals"): below each dial, above the number box.
patcher["glyph_strips"] = [
    {"y": 81.0, "glyphs": [("pitch", "noise_freq", 3.5), ("loud", "pulse_height", 40.5), ("square", "cross", 77.5),
                           ("skew", "lines_to_dots", 114.5), ("sway", "wobble", 151.5)]},
    {"y": 113.0, "w": 40.0, "glyphs": [("speed", "speed_arrow", 7.0)]},
]

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "pitch": 40,
    "cols": 6,
    "rows": [["pitch", "loud", "square", "skew", "sway", "speed"]],
    "buttons": ["reset"],
}
