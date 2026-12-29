"""
f_gs -- definition.py

Gray-Scott reaction-diffusion generator: two chemicals on a periodic grid of about TEXELS texels shaped
like the frame (square texels at any aspect ratio), 32 forward Euler substeps per
rendered frame. Gliders, maze, worms and dividing spots grow from seed patches. A generator. Inlet 1 is a parameter map; outlet 0 the pattern, outlet 1 its gradient (vecfield).
See .specify/stable/f_gs/{spec,plan,tasks}.md.

Built: the solver and look outlet (T011 to T013), the map inlet and `mix` (T020, T023), the gradient outlet (T025).

Stage chain (the f_cgl shape):
    hold -> pass (in 2) ; pass -> s01 -> ... -> s32 -> hold (feedback) ; s32 -> enc, encg (render size)
The `r draw` bang goes to pass, enc and encg (draw_triggers); the state returns on a cold inlet, so the loop advances
once per rendered frame.

`reset` (button, message or load) reseeds with a new `salt` (the f_cgl raw block). `drop` is a held press
(gate_button) that stamps four patches while held; each press counts `drop_salt` up, so it lands somewhere new.
Bypass: black, alpha 1, the solver keeps running.

Verification: tests/modules/gs/ (mirror, bench_gs.py, bench_gs_module.py).
"""

# Grid budget: the solver grid has about this many texels and the frame's aspect ratio (640 x 360 at 16:9).
# bench_gs_cost.py 2026-12-14: substep cost is only an upper bound, about the same at 341x192 and 640x360
# (16 substeps <= 4.2 ms), and <= 4.8 ms at 960x540. The frame total is not resolved. The initial @dim and the grid_w / grid_h Param defaults match it.
TEXELS = 230400
_STATE = "@adapt 0 @dim 640 360 @type float32"
STEPS = [f"s{i:02d}" for i in range(1, 33)]     # 32 substeps a frame; `rate` 0..2, 1 = the speed of 16 full steps


def _node(node_id, gen, n_inlets, attrs=_STATE, primary=False):
    return {"id": node_id, "name": f"#0_gs_{node_id}", "gen": gen, "n_inlets": n_inlets, "n_outlets": 1,
            "pix_attrs": attrs, "primary": primary}


def _to_steps(name, **kw):
    return {"name": name, "pix_target": list(STEPS), "pix_shared_attrui": True, **kw}


patcher = {
    "name":               "f_gs",
    "prefix":             "gs",
    "title":              "Gray-Scott",

    "presentation_width":  155,
    "presentation_height": 142,

    "archetype": "source",
    "pix_type":  "float32",

    "outlets": [{"comment": "pattern (u)"}, {"type": "vec", "comment": "vecfield: the gradient of u, toward more u"}],
    "outlet_source": {1: ["encg", 0]},

    "params": [
        _to_steps("regime", type="float", min=0.0, max=4.0, default=0.0, label="Regime",
                  hint="0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; in between blends the neighbors"),
        _to_steps("scale", type="float", min=1.0, max=6.0, default=3.0, label="Scale", pix_attr="cell_h",
                  hint="Feature size: larger is finer; below 2 the pattern also evolves much more slowly"),
        _to_steps("rate", type="float", min=0.0, max=2.0, default=1.0, label="Rate", pix_attr="step_rate",
                  hint="Speed: 0 holds the picture, 2 is the fastest"),
        {"name": "gain", "type": "float", "widget": "numbox", "min": 0.0, "max": 10.0, "default": 2.4,
         "label": "Gain", "pix_target": "enc", "hint": "Brightness of the pattern"},
        _to_steps("mix", type="float", widget="numbox", min=0.0, max=100.0, default=100.0, label="Mix", pix_attr="mix_pct",
                  hint="How far a connected map steers feed and kill: 0 = regime dial only, 100 = the map"),
        {"name": "reset", "type": "raw_ui"},
        {"name": "drop", "type": "gate_button", "label": "Drop", "gate_param": "drop_gate",
         "rect": [116.0, 96.0, 28.0, 28.0], "label_rect": [111.0, 78.0, 38.0, 18.0],
         "release_draws": 2, "origin": [520.0, 320.0],
         "hint": "Stamp new patches into the running field (keeps stamping while held)"},
        {"name": "bypass", "type": "bypass"},

        # Driven by raw boxes / the gate_button (`prepend param ...`), never by the route
        {"name": "reseed", "type": "internal"},
        {"name": "salt", "type": "internal"},
        {"name": "drop_gate", "type": "internal", "pix_target": "pass"},
        {"name": "drop_salt", "type": "internal"},
        # Driven by the map inlet's vs_inState
        {"name": "src_map", "type": "internal"},
        # Driven by the bypass jsui
        {"name": "bypass_gate", "type": "internal"},
        # Driven by the render size (render_dim "area")
        {"name": "grid_w", "type": "internal"},
        {"name": "grid_h", "type": "internal"},
    ],

    "inlet_comment": "control",
    "mod_inlets": [
        {"label":       "parameter map (R = feed, G = kill; black or unconnected = the regime dial)",
         "vs_instate":  True,
         "state_param": "src_map",
         "fanout":      [[s, 1] for s in STEPS],
         "state_nodes": STEPS},
    ],
    "draw_triggers": ["pass", "enc", "encg"],
    "bypass_mode": "param",
    "bypass_target": ["enc", "encg"],
    "render_dim": {
        "size_stages": ["enc", "encg"],
        "area": {"texels": TEXELS, "width_param": "grid_w", "height_param": "grid_h",
                 "param_stages": ["pass", *STEPS, "enc", "encg"], "stages": ["hold", "pass", *STEPS]},
    },

    # chain order fixes the object ids the raw cords name: hold obj-50, pass obj-51
    "pix_chain": [
        _node("hold", "pass", 1),
        _node("pass", "codebox_pass.gen", 2),
        *[_node(s, "codebox_step.gen", 2) for s in STEPS],
        _node("enc", "codebox_enc.gen", 2, attrs="@adapt 0 @type float32", primary=True),
        _node("encg", "codebox_encg.gen", 2, attrs="@adapt 0 @type float32"),
    ],
    "pix_wires": [
        ["hold", 0, "pass", 1],                                      # previous state (cold)
        ["pass", 0, STEPS[0], 0],
        *[[a, 0, b, 0] for a, b in zip(STEPS, STEPS[1:])],
        [STEPS[-1], 0, "hold", 0],                                   # feedback edge
        [STEPS[-1], 0, "enc", 1],                                    # state -> encode (cold)
        [STEPS[-1], 0, "encg", 1],                                   # state -> gradient (cold)
    ],
}


# ---- reset logic and the drop salt (raw boxes) ----------------------------------------------------------
#   button / `reset` message / load --> [t b b b]
#       right : 0 -> [i] right inlet           restart the frame count
#       middle: `param reseed 1` -> pass       reseed the state
#       left  : [counter] -> prepend param salt -> pass
#   [r draw] -> [i] -> [+ 1] -> [i] ; [i] -> [sel 2] -> `param reseed 0` -> pass
# reseed stays 1 for three draw bangs (never a timer): if rendering is not running yet the reseed waits.
#   drop press -> [counter] -> prepend param drop_salt -> pass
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


_PASS = "obj-51"

patcher["raw_boxes"] = [
    _box(1, "button", [90.0, 320.0, 24.0, 24.0], numinlets=1, numoutlets=1, outlettype=["bang"],
         presentation=1, presentation_rect=[82.0, 96.0, 28.0, 28.0], varname="reset_button",
         hint="Restart from new seed patches"),
    _box(2, "comment", [90.0, 346.0, 50.0, 18.0], fontname="Ableton Sans Light", fontsize=9.5,
         numinlets=1, numoutlets=0, presentation=1, presentation_rect=[77.0, 78.0, 38.0, 18.0],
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
    _obj(15, "counter", 5, 4, [400.0, 660.0, 50.0, 22.0], ["int", "", "", "int"]),
    _obj(16, "prepend param drop_salt", 1, 1, [400.0, 690.0, 140.0, 22.0]),
]
patcher["raw_lines"] = [
    _line("obj-4", 5, 3, 0),         # route: `reset` (outlets: regime, scale, rate, gain, mix, reset, drop)
    _line(1, 0, 3, 0),               # button -> trigger
    _line(4, 0, 5, 0), _line(5, 0, 3, 0),     # loadbang -> delay -> trigger
    _line(3, 2, 6, 0), _line(6, 0, 11, 1),    # trigger right -> 0 -> [i] right inlet
    _line(3, 1, 7, 0), _line(7, 0, _PASS, 0),    # trigger middle -> reseed 1 -> pass
    _line(3, 0, 8, 0), _line(8, 0, 9, 0), _line(9, 0, _PASS, 0),   # trigger left -> counter -> salt
    _line(10, 0, 11, 0), _line(11, 0, 12, 0), _line(12, 0, 11, 1),    # draw -> [i] -> +1 -> [i]
    _line(11, 0, 13, 0), _line(13, 0, 14, 0), _line(14, 0, _PASS, 0),   # sel 2 -> reseed 0 -> pass
    _line("obj-gate-drop-press", 0, 15, 0), _line(15, 0, 16, 0), _line(16, 0, _PASS, 0),
]

# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    # widget roles: the dial row comes first, so the gain numbox sits on the second row
    "gain.ctl":   {"presentation_rect": [4.0, 100.0, 34.0, 15.0]},
    "gain.label": {"presentation_rect": [2.0, 82.0, 38.0, 18.0]},
    "mix.ctl":    {"presentation_rect": [42.0, 100.0, 34.0, 15.0]},
    "mix.label":  {"presentation_rect": [40.0, 82.0, 38.0, 18.0]},
}
# END overrides

# Collapsible drawing under the panel (2026-12-16, build/spec.md "panel_graph")
patcher["panel_graph"] = {"kind": "gs", "height": 48}

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "glyphs": {"gain": "gain_bar", "mix": "a_to_b"},
    "graph_top": True,
    "pair": ["gain", "mix"],
    "rows": [["regime", "scale", "rate"]],
    "buttons": ["drop", "reset"],
}
