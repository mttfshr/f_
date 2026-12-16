"""
f_pendulum_field -- definition.py

A double pendulum in every texel of a grid of about TEXELS texels shaped like the frame (g = l = m = 1, released from
rest). 16 chained stages each advance every pendulum by one fixed RK4 step of DT = 0.02 (codebox_step.gen); how many of
the 16 run in a frame comes from `speed` (steps per second) through a small accumulator in the patcher. `coupling`
(sine springs) and `sync` (velocity difference) tie each pendulum to its four periodic neighbors. A generator.
See .specify/f_pendulum_field/{spec,plan,tasks}.md.

Stage chain (the f_gs / f_cgl shape):
    hold -> pass -> s01 -> ... -> s16 -> wr -> hold            state loop, once per frame
                                  s16 -> fa <-> holdA           first-flip time loop
    wr, fa -> enc (render size) -> outlet 0
The `r draw` bang goes to pass and enc (draw_triggers); the state returns on a cold inlet, so the loop advances once per
rendered frame.

Steps per second (D3): [r draw] -> cpuclock -> frame time (clamped to 100 ms) -> acc += speed * dt -> n = min(floor(acc), 16);
`param n_steps n` goes to the 16 stages (stage idx runs while idx < n_steps), the running step count times DT goes to `fa`
as t_now. `reset` (button, message or load) reseeds (closed form, no hash, no salt) and zeroes the accumulator and the count.
Bypass: black, alpha 1, the solver keeps running.

Phases 1 and 2 of tasks.md are built together here (the aux loop, three views, speed and spread); coupling and sync are
wired too (Phase 3 is their live look).
"""

# Grid budget: about this many texels with the frame's aspect (640 x 360 at 16:9). bench_pendulum_field_cost.py
# (2026-12-15): all upper bounds, the frame sum at most 6 to 7 ms, so the 5 ms target is neither confirmed nor refuted.
TEXELS = 230400
DT = 0.02          # in codebox_step.gen; chosen by the NF-003 measurement (tasks T007)
N_STEPS = 16
_STATE = "@adapt 0 @dim 640 360 @type float32"
STEPS = [f"s{i:02d}" for i in range(1, N_STEPS + 1)]

_STEP_SRC = open(__file__.rsplit("/", 1)[0] + "/codebox_step.gen").read()
assert _STEP_SRC.count("Param idx(0);") == 1


def _stage_code(i):
    """The step codebox for stage i: the `Param idx` line (a declaration) goes, `idx = i;` follows the last Param."""
    head, tail = _STEP_SRC.split("Param grid_h(360);\n")
    lines = [l for l in head.split("\n") if not l.startswith("Param idx(")]
    return "\n".join(lines) + f"Param grid_h(360);\nidx = {i};\n" + tail


def _node(node_id, gen, n_inlets, attrs=_STATE, primary=False, code=None):
    d = {"id": node_id, "name": f"#0_pf_{node_id}", "n_inlets": n_inlets, "n_outlets": 1,
         "pix_attrs": attrs, "primary": primary}
    if code is not None:
        d["gen_code"] = code
    else:
        d["gen"] = gen
    return d


def _to_steps(name, **kw):
    return {"name": name, "pix_target": list(STEPS), "pix_shared_attrui": True, **kw}


patcher = {
    "name":               "f_pendulum_field",
    "prefix":             "pf",
    "title":              "Pendulum Field",

    "presentation_width":  226,
    "presentation_height": 130,

    "archetype": "source",
    "pix_type":  "float32",

    "outlets": [{"comment": "pattern"}, {"comment": "state (R, G wrapped angles over 2 pi + 1/2; B, A speeds as 1/2 + 1/2 tanh(w/4)): a modulation texture, not a vecfield"}],
    "outlet_source": {1: ["encs", 0]},

    "params": [
        {"name": "view", "type": "menu", "options": ["Angle", "Speed", "Flip time"], "default": 0,
         "label": "View", "pix_attr": "look", "pix_target": "enc",
         "hint": "Angle: hue from the first arm, brightness from the second. Speed: how fast the arms swing. Flip time: when the second arm first went over the top. Changing it does not restart the run"},
        {"name": "speed", "type": "float", "min": 0.0, "max": 960.0, "default": 50.0, "label": "Speed", "pix_wire": False,
         "hint": "Pendulum steps per second (fixed step, up to 16 a frame): 0 holds the picture; above 16 times the frame rate it saturates"},
        {"name": "spread", "type": "float", "min": 0.01, "max": 1.0, "default": 1.0, "label": "Spread", "pix_target": "pass",
         "hint": "How far apart the starting angles are across the frame: 1 is the full map; takes effect at the next reset"},
        _to_steps("coupling", type="float", min=0.0, max=20.0, default=0.0, label="Couple",
                  hint="Sine springs between each pendulum and its four neighbors: 0 is independent cells"),
        _to_steps("sync", type="float", min=0.0, max=4.0, default=0.0, label="Sync",
                  hint="Pulls neighbors' speeds together: high values settle the frame into one state"),
        _to_steps("damp", type="float", min=0.0, max=5.0, default=0.0, label="Damp",
                  hint="Friction: the pendulums slow and settle toward hanging; 0 keeps all the energy"),
        {"name": "gain", "type": "float", "widget": "numbox", "min": 0.0, "max": 10.0, "default": 1.0,
         "label": "Gain", "pix_target": "enc", "hint": "Brightness of the view"},
        {"name": "push", "type": "float", "widget": "numbox", "min": 0.0, "max": 10.0, "default": 0.0,
         "label": "Push", "pix_target": "pass",
         "hint": "How hard a connected picture twists the pendulums: gray is no push, red and green steer the two arms; 0 ignores the picture"},
        {"name": "kick_amt", "type": "float", "widget": "numbox", "min": 0.0, "max": 20.0, "default": 6.0,
         "label": "Hit", "pix_target": "pass", "hint": "How hard the Kick button hits"},
        {"name": "reset", "type": "raw_ui"},
        {"name": "kick", "type": "gate_button", "label": "Kick", "gate_param": "kick_gate",
         "rect": [120.0, 96.0, 28.0, 28.0], "label_rect": [115.0, 78.0, 38.0, 18.0],
         "release_draws": 2, "origin": [700.0, 320.0],
         "hint": "Hit four patches of the running field with a burst of speed (keeps hitting while held)"},
        {"name": "bypass", "type": "bypass"},

        # Driven by raw boxes (`prepend param ...`), never by the route
        {"name": "reseed", "type": "internal"},
        {"name": "kick_gate", "type": "internal", "pix_target": "pass"},
        {"name": "kick_salt", "type": "internal"},
        # Driven by the picture inlet's vs_inState (1 when a picture is connected)
        {"name": "src_torque", "type": "internal"},
        {"name": "src_img", "type": "internal"},
        {"name": "n_steps", "type": "internal"},
        {"name": "t_now", "type": "internal"},
        # Driven by the bypass jsui
        {"name": "bypass_gate", "type": "internal"},
        # Driven by the render size (render_dim "area")
        {"name": "grid_w", "type": "internal"},
        {"name": "grid_h", "type": "internal"},
    ],

    "inlet_comment": "control",
    "mod_inlets": [
        {"label":       "torque picture (R and G push the two arms, mid-gray = none; unconnected = no push)",
         "vs_instate":  True,
         "state_param": "src_torque",
         "fanout":      [["pass", 2]],
         "state_nodes": ["pass"]},
    {"label":       "angles picture (R to theta1, G to theta2 at reset and reseed; unconnected = the gradient)",
         "vs_instate":  True,
         "state_param": "src_img",
         "fanout":      [["pass", 3]],
         "state_nodes": ["pass"]},
    ],
    "draw_triggers": ["pass", "enc", "encs"],
    "bypass_mode": "param",
    "bypass_target": ["enc", "encs"],
    "render_dim": {
        "size_stages": ["enc", "encs"],
        "area": {"texels": TEXELS, "width_param": "grid_w", "height_param": "grid_h",
                 "param_stages": ["pass", *STEPS, "enc", "encs"], "stages": ["hold", "pass", *STEPS, "wr", "holdA", "fa"]},
    },

    # chain order fixes the object ids the raw cords name: hold obj-50, pass obj-51 (read the built patcher: see _CHAIN0)
    "pix_chain": [
        _node("hold", "pass", 1),
        _node("pass", "codebox_pass.gen", 4),
        *[_node(s, None, 1, code=_stage_code(i)) for i, s in enumerate(STEPS)],
        _node("wr", "codebox_wrap.gen", 1),
        _node("holdA", "pass", 1),
        _node("fa", "codebox_flip.gen", 2),
        _node("enc", "codebox_enc.gen", 3, attrs="@adapt 0 @type float32", primary=True),
        _node("encs", "codebox_encs.gen", 2, attrs="@adapt 0 @type float32"),
    ],
    "pix_wires": [
        ["hold", 0, "pass", 1],                                      # previous state (cold)
        ["pass", 0, STEPS[0], 0],
        *[[a, 0, b, 0] for a, b in zip(STEPS, STEPS[1:])],
        [STEPS[-1], 0, "wr", 0],
        ["wr", 0, "hold", 0],                                        # feedback edge
        [STEPS[-1], 0, "fa", 0],                                     # unwrapped state -> flip detection (hot)
        ["holdA", 0, "fa", 1],                                       # previous aux (cold)
        ["fa", 0, "holdA", 0],                                       # aux feedback edge
        ["wr", 0, "enc", 1],                                         # wrapped state -> encode (cold)
        ["fa", 0, "enc", 2],                                         # aux -> encode (cold)
        ["wr", 0, "encs", 1],                                        # wrapped state -> state outlet (cold)
    ],
}


# ---- reset, the step accumulator and the count (raw boxes) ------------------------------------------------
#   button / `reset` message / load --> [t b b b]
#       right : 0 -> [i] right inlet           restart the frame count
#       middle: `param reseed 1` -> pass and fa     reseed the state, clear the flip times
#       left  : zero the accumulator remainder and the step count
#   [r draw] -> [i] -> [+ 1] -> [i] ; [i] -> [sel 2] -> `param reseed 0` -> pass and fa
# reseed stays 1 for three draw bangs (never a timer): if rendering is not running yet the reseed waits.
#
# Accumulator, on every [r draw]:
#   [cpuclock] -> [t f f]: right outlet -> [expr dt] (hot), left outlet -> [expr dt] right inlet (the new "previous time")
#   [expr min(max($f1-$f2,0),100)] -> ms of this frame
#   [expr $f1 * $f2 / 1000. + $f3]: $f2 = speed (cold), $f3 = the remainder (cold)        -> steps owed
#   [t f f]: right -> [expr $f1 - floor($f1)] -> the remainder inlet; left -> [expr min(floor($f1), 16)] -> n
#   n -> [t f f]: right -> `n_steps $1` -> the 16 stages ; left -> [+ ] with its own output on its right inlet (count)
#   count -> [expr $f1 * 0.02] -> `param t_now` -> fa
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


# Object ids of the chain stages: read from the built patcher (the builder moves the base when widget ids would collide).
_CHAIN0 = 50
_ID = {n["id"]: f"obj-{_CHAIN0 + i}" for i, n in enumerate(patcher["pix_chain"])}
_PASS, _FA = _ID["pass"], _ID["fa"]
_ROUTE_RESET, _ROUTE_SPEED = 9, 1        # route outlets in param order: view 0, speed 1, spread 2, coupling 3, sync 4, damp 5, gain 6, push 7, kick_amt 8, reset 9, kick 10

patcher["raw_boxes"] = [
    _box(1, "button", [90.0, 320.0, 24.0, 24.0], numinlets=1, numoutlets=1, outlettype=["bang"],
         presentation=1, presentation_rect=[154.0, 96.0, 28.0, 28.0], varname="reset_button",
         hint="Restart from the starting angles"),
    _box(2, "comment", [90.0, 346.0, 50.0, 18.0], fontname="Ableton Sans Light", fontsize=9.5,
         numinlets=1, numoutlets=0, presentation=1, presentation_rect=[149.0, 78.0, 38.0, 18.0],
         text="Reset", textjustification=1, varname="lbl_reset"),
    _obj(3, "t b b b", 1, 3, [90.0, 380.0, 52.0, 22.0], ["bang", "bang", "bang"]),
    _obj(4, "loadbang", 1, 1, [200.0, 330.0, 60.0, 22.0], ["bang"]),
    _obj(5, "delay 200", 2, 1, [200.0, 355.0, 60.0, 22.0], ["bang"]),
    _msg(6, "0", [150.0, 420.0, 30.0, 22.0]),
    _msg(7, "param reseed 1", [90.0, 420.0, 80.0, 22.0]),
    _obj(10, "r draw", 0, 1, [260.0, 420.0, 50.0, 22.0]),
    _obj(11, "i", 2, 1, [260.0, 450.0, 30.0, 22.0], ["int"]),
    _obj(12, "+ 1", 2, 1, [300.0, 480.0, 30.0, 22.0], ["int"]),
    _obj(13, "sel 2", 2, 2, [260.0, 480.0, 40.0, 22.0], ["bang", ""]),
    _msg(14, "param reseed 0", [260.0, 510.0, 85.0, 22.0]),
    # accumulator
    _obj(20, "r draw", 0, 1, [420.0, 330.0, 50.0, 22.0]),
    _obj(21, "cpuclock", 1, 1, [420.0, 360.0, 60.0, 22.0], ["float"]),
    _obj(22, "t f f", 1, 2, [420.0, 390.0, 40.0, 22.0], ["float", "float"]),
    _obj(23, "expr min(max($f1-$f2,0),100)", 2, 1, [440.0, 420.0, 170.0, 22.0], ["float"]),
    _obj(24, "expr $f1 * $f2 / 1000. + $f3", 3, 1, [440.0, 450.0, 170.0, 22.0], ["float"]),
    _obj(25, "t f f", 1, 2, [440.0, 480.0, 40.0, 22.0], ["float", "float"]),
    _obj(26, "expr $f1 - floor($f1)", 1, 1, [500.0, 510.0, 120.0, 22.0], ["float"]),
    _obj(27, "expr min(floor($f1), 16)", 1, 1, [440.0, 510.0, 150.0, 22.0], ["float"]),
    _obj(28, "t f f", 1, 2, [440.0, 540.0, 40.0, 22.0], ["float", "float"]),
    _obj(29, "prepend param n_steps", 1, 1, [500.0, 570.0, 130.0, 22.0]),
    _obj(30, "+", 2, 1, [440.0, 570.0, 30.0, 22.0], ["float"]),
    _obj(31, "expr $f1 * 0.02", 1, 1, [440.0, 600.0, 100.0, 22.0], ["float"]),
    _obj(32, "prepend param t_now", 1, 1, [440.0, 630.0, 120.0, 22.0]),
    _msg(33, "0", [330.0, 420.0, 30.0, 22.0]),
    _msg(34, "50", [640.0, 400.0, 30.0, 22.0]),
    _obj(35, "loadbang", 1, 1, [640.0, 370.0, 60.0, 22.0], ["bang"]),
    _obj(36, "counter", 5, 4, [700.0, 380.0, 50.0, 22.0], ["int", "", "", "int"]),
    _obj(37, "prepend param kick_salt", 1, 1, [700.0, 410.0, 140.0, 22.0]),
]
patcher["raw_lines"] = [
    _line("obj-4", _ROUTE_RESET, 3, 0),                    # route `reset` -> trigger
    _line(1, 0, 3, 0),                                     # button -> trigger
    _line(4, 0, 5, 0), _line(5, 0, 3, 0),                  # loadbang -> delay -> trigger
    _line(3, 2, 6, 0), _line(6, 0, 11, 1),                 # trigger right -> 0 -> [i] right inlet
    _line(3, 1, 7, 0), _line(7, 0, _PASS, 0), _line(7, 0, _FA, 0),        # trigger middle -> reseed 1 -> pass, fa
    _line(3, 0, 33, 0), _line(33, 0, 24, 2), _line(33, 0, 30, 1),         # trigger left -> 0 -> remainder, count
    _line(10, 0, 11, 0), _line(11, 0, 12, 0), _line(12, 0, 11, 1),        # draw -> [i] -> +1 -> [i]
    _line(11, 0, 13, 0), _line(13, 0, 14, 0), _line(14, 0, _PASS, 0), _line(14, 0, _FA, 0),   # sel 2 -> reseed 0
    # accumulator
    _line(20, 0, 21, 0), _line(21, 0, 22, 0),
    _line(22, 1, 23, 0), _line(22, 0, 23, 1),              # right outlet first: this frame's ms; left: store the time
    _line(23, 0, 24, 0),
    _line("obj-4", _ROUTE_SPEED, 24, 1), _line(35, 0, 34, 0), _line(34, 0, 24, 1),
    _line(24, 0, 25, 0), _line(25, 1, 26, 0), _line(26, 0, 24, 2),        # remainder back
    _line(25, 0, 27, 0), _line(27, 0, 28, 0),
    _line(28, 1, 29, 0),                                   # n -> prepend param n_steps
    _line(28, 0, 30, 0), _line(30, 0, 30, 1),              # count += n
    _line(30, 0, 31, 0), _line(31, 0, 32, 0), _line(32, 0, _FA, 0),       # t_now -> fa
    *[_line(29, 0, _ID[s], 0) for s in STEPS], _line(29, 0, _PASS, 0),      # n_steps also reaches pass (the torque scales with it)
    _line("obj-gate-kick-press", 0, 36, 0), _line(36, 0, 37, 0), _line(37, 0, _PASS, 0),    # each kick press moves the patches
]

# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    # widget roles: the dial row first; the numboxes (gain, push, kick) and the two buttons on the second row
    "damp.ctl":     {"presentation_rect": [189.0, 38.0, 27.0, 43.0]},
    "damp.label":   {"presentation_rect": [177.5, 20.0, 50.0, 18.0]},
    "gain.ctl":     {"presentation_rect": [4.0, 100.0, 34.0, 15.0]},
    "gain.label":   {"presentation_rect": [2.0, 82.0, 38.0, 18.0]},
    "push.ctl":     {"presentation_rect": [43.0, 100.0, 34.0, 15.0]},
    "push.label":   {"presentation_rect": [41.0, 82.0, 38.0, 18.0]},
    "kick_amt.ctl":   {"presentation_rect": [82.0, 100.0, 34.0, 15.0]},
    "kick_amt.label": {"presentation_rect": [80.0, 82.0, 38.0, 18.0]},
}
# END overrides
