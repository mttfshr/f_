"""
f_fn -- definition.py   (spec, plan, tasks: .specify/stable/f_fn/)

A stimulus-driven excitable medium (FitzHugh-Nagumo, forward Euler): it rests until it is kicked. A picture patched on
inlet 1 (its change from frame to frame, or its brightness) launches waves that travel, collide, annihilate and leave a
refractory tail. A generator: unpatched it runs a spiral pair. Outlet 0 is the wave picture (gray u, or the Phase look: the hue is the
(u, v) angle from rest), outlet 1 the recovery variable (v) in gray. Built on the f_gs layout: a periodic grid of about TEXELS texels shaped like the frame,
8 substeps a frame, upsampled to the render size.

Stage chain (float32 on the grid):
    hold -> pass (in 2) ; stim -> pass (in 3) ; stim -> hstim -> stim (in 3, its own last output)
    pass -> s01 -> ... -> s08 -> hold (feedback) ; s08 -> enc, encv (render size)
  stim   luma of the stimulus picture now against last frame's: R luma, G kick, B valid
  pass   reseed, or a fresh texel, takes the seed; adds the kick; Noise kicks
  s01-08 one FitzHugh-Nagumo substep each
`r draw` goes to a [t b b b b b]: the frame counter, then stim, pass, enc, encv (right to left), so the kick is ready
before the pass runs. The state and the kick arrive on cold inlets.

Reset (button, message or load) reseeds (`reseed` is 1 for three draws, as f_gs) and counts reset_num up. frame_n is the
draw count since the last reset; both are in the Noise hash. Bypass: black on both outlets, the solver keeps running.

Verification: tests/modules/fn/ (mirror, bench_fn.py). Kinetics from model memory; see the spec Sources.
"""

TEXELS = 230400          # the f_gs grid: about this many texels, the frame's aspect (640 x 360 at 16:9)
_STATE = "@adapt 0 @dim 640 360 @type float32"
STEPS = [f"s{i:02d}" for i in range(1, 9)]


def _node(node_id, gen, n_inlets, attrs=_STATE, primary=False):
    return {"id": node_id, "name": f"#0_fn_{node_id}", "gen": gen, "n_inlets": n_inlets, "n_outlets": 1,
            "pix_attrs": attrs, "primary": primary}


def _to_steps(name, **kw):
    return {"name": name, "pix_target": list(STEPS), "pix_shared_attrui": True, **kw}


patcher = {
    "name":        "f_fn",
    "prefix":      "fn",
    "title":       "FitzHugh-Nagumo",
    "archetype":   "source",
    "render_trigger": "inlet",          # the raw [t b b b b b] below bangs the stages in order
    "pix_type":    "float32",

    "presentation_width":  190,
    "presentation_height": 252,

    "outlets": [{"comment": "waves (u)"}, {"comment": "recovery (v)"}],
    "outlet_source": {1: ["encv", 0]},

    "params": [
        _to_steps("excitability", type="float", min=0.0, max=1.0, default=0.8, label="Excite", pix_attr="excite_amt",
                  hint="How easily a kick starts a wave. High sits near the edge of oscillating; low lets spirals die out"),
        _to_steps("recovery", type="float", min=0.01, max=0.1, default=0.08, label="Recover", pix_attr="eps_rec",
                  hint="How fast it recovers after a wave. Low gives long tails and slow spirals"),
        {"name": "curl", "type": "float", "min": 0.0, "max": 1.0, "default": 0.75, "label": "Curl", "pix_wire": False,
         "hint": "How tight the pattern is on screen: 0 wide loose spirals, 1 tight close ones. Sets the grid size (320 to 800 cells across), so it restarts the picture; the speed does not change"},
        _to_steps("rate", type="float", min=0.0, max=1.0, default=1.0, label="Rate", pix_attr="step_rate",
                  hint="Speed: 0 holds the picture; 1 is the fastest stable step"),
        {"name": "gain", "type": "float", "widget": "numbox", "min": 0.0, "max": 10.0, "default": 3.0, "label": "Gain",
         "pix_target": "stim", "hint": "How hard the stimulus kicks. Low gain ignores small changes"},
        {"name": "floor", "type": "float", "widget": "numbox", "min": 0.0, "max": 0.5, "default": 0.02, "label": "Floor",
         "pix_target": "stim", "pix_attr": "floor_amt", "hint": "Changes smaller than this are ignored (camera noise)"},
        {"name": "noise", "type": "float", "widget": "numbox", "min": 0.0, "max": 0.05, "default": 0.002, "label": "Noise",
         "pix_target": "pass", "pix_attr": "noise_rate", "hint": "Random kicks per block per frame, in Noise life only"},
        {"name": "mode", "type": "menu", "options": ["Difference", "Level", "Trigger"], "default": 0, "label": "Stimulus",
         "pix_target": "stim", "pix_attr": "stim_mode",
         "hint": "Difference: what changes from frame to frame kicks it. Level: brightness above Floor kicks it every frame. Trigger: brightness kicks it once, when it first rises above Floor"},
        {"name": "life", "type": "menu", "options": ["Auto", "Reactive", "Seeded", "Noise"], "default": 0, "label": "Life",
         "pix_target": "pass",
         "hint": "Auto: a spiral pair when no stimulus is patched, else Reactive. Reactive rests when nothing moves. Seeded: a spiral pair. Noise: slow random kicks"},
        {"name": "look", "type": "menu", "options": ["Gray", "Phase"], "default": 1, "label": "Look", "pix_target": "enc",
         "pix_attr": "look_mode",
         "hint": "Gray: the wave height. Phase: color by where each point is in the wave cycle, rest black, front, plateau and tail each a hue"},
        {"name": "hue", "type": "float", "widget": "numbox", "min": 0.0, "max": 360.0, "default": 0.0, "label": "Hue",
         "pix_target": "enc", "pix_attr": "hue_off", "hint": "Turns the palette around the color wheel, in degrees (Phase look)"},
        {"name": "pattern", "type": "menu", "options": ["Spirals", "Rings", "Waves"], "default": 0, "label": "Pattern",
         "pix_target": "pass", "pix_attr": "seed_pattern",
         "hint": "The shape a reset starts from in Seeded life: spiral cores, rings from a point, or straight waves"},
        {"name": "cores", "type": "float", "widget": "numbox", "min": 1.0, "max": 6.0, "default": 1.0, "label": "Cores",
         "pix_target": "pass", "pix_attr": "seed_cores",
         "hint": "How many cores across the frame (neighbors turn opposite ways). Takes effect at the next reset"},
        {"name": "reset", "type": "raw_ui"},
        {"name": "bypass", "type": "bypass"},

        {"name": "reseed", "type": "internal", "pix_target": "pass"},
        {"name": "reset_num", "type": "internal", "pix_target": "pass"},
        {"name": "frame_n", "type": "internal", "pix_target": "pass"},
        {"name": "src_stim", "type": "internal"},
        {"name": "bypass_gate", "type": "internal"},
        {"name": "grid_w", "type": "internal"},
        {"name": "grid_h", "type": "internal"},
    ],

    "inlet_comment": "control",
    "mod_inlets": [
        {"label":       "stimulus picture (optional; its change or brightness kicks the medium)",
         "state_param": "src_stim",
         "fanout":      [["stim", 1]],
         "state_nodes": ["pass"]},
    ],
    "bypass_mode": "param",
    "bypass_target": ["enc", "encv"],
    "render_dim": {"size_stages": ["enc", "encv"]},     # the grid is sized by the raw boxes below (the Curl control)

    "pix_chain": [
        _node("hold", "pass", 1),
        _node("stim", "codebox_stim.gen", 3),
        _node("hstim", "pass", 1),
        _node("pass", "codebox_pass.gen", 3),
        *[_node(s, "codebox_step.gen", 1) for s in STEPS],
        _node("enc", "codebox_enc.gen", 2, attrs="@adapt 0 @type float32", primary=True),
        _node("encv", "codebox_encv.gen", 2, attrs="@adapt 0 @type float32"),
    ],
    "pix_wires": [
        ["hold", 0, "pass", 1],                                      # previous state (cold)
        ["stim", 0, "pass", 2],                                      # the kick (cold)
        ["stim", 0, "hstim", 0],                                     # keep this frame's luma
        ["hstim", 0, "stim", 2],                                     # and give it back next frame (cold)
        ["pass", 0, STEPS[0], 0],
        *[[a, 0, b, 0] for a, b in zip(STEPS, STEPS[1:])],
        [STEPS[-1], 0, "hold", 0],                                   # feedback edge
        [STEPS[-1], 0, "enc", 1],
        [STEPS[-1], 0, "encv", 1],
    ],
}


# ---- raw boxes: draw order, reset, frame count -----------------------------------------------------------------------
# A widget's id is obj-(20 + 3n), n = its place among the panel params; support pix follow in chain order.
_UI = [p["name"] for p in patcher["params"] if p["type"] in ("float", "int", "menu")]
_CHAIN = [s["id"] for s in patcher["pix_chain"] if not s["primary"]]
_BASE = max(50, 20 + 3 * len(_UI) + 2)      # the builder moves the support pix up from 10 widgets (chain_id_base)
_PIX = {n: f"obj-{_BASE + i}" for i, n in enumerate(_CHAIN)}
_ENC = "obj-5"                              # the primary pix
_ENCV = _PIX["encv"]                       # a chain stage (only the primary is outside it)


def _widget(name):
    return f"obj-{20 + 3 * _UI.index(name)}"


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


_PASS = _PIX["pass"]
_RESET_OUTLET = 13      # route: excitability recovery curl rate gain floor noise mode life look hue pattern cores reset

# draw: [t b b b b b] fires right to left: the frame counter, stim, pass, enc, encv
#   [r draw] -> counter [i] -> [+ 1] -> [i] ; [i] -> frame_n ; [i] -> [sel 2] -> `param reseed 0` (reseed stays 1 for three draws)
#   button / `reset` message / load -> [t b b b]: right 0 -> [i] right inlet (restart the count), middle `param reseed 1`,
#   left [counter] -> reset_num
patcher["raw_boxes"] = [
    _obj(10, "r draw", 0, 1, [260.0, 420.0, 50.0, 22.0]),
    _obj(11, "t b b b b b", 1, 5, [260.0, 450.0, 110.0, 22.0], ["bang"] * 5),
    _obj(12, "i", 2, 1, [400.0, 480.0, 30.0, 22.0], ["int"]),
    _obj(13, "+ 1", 2, 1, [440.0, 510.0, 30.0, 22.0], ["int"]),
    _obj(14, "sel 2", 2, 2, [400.0, 540.0, 40.0, 22.0], ["bang", ""]),
    _msg(15, "param reseed 0", [400.0, 570.0, 85.0, 22.0]),
    _obj(16, "prepend param frame_n", 1, 1, [500.0, 510.0, 140.0, 22.0]),
    _box(1, "button", [90.0, 320.0, 24.0, 24.0], numinlets=1, numoutlets=1, outlettype=["bang"], presentation=1,
         presentation_rect=[156.0, 24.0, 24.0, 24.0], varname="reset_button", hint="Restart from a new seed"),
    _box(2, "comment", [90.0, 346.0, 50.0, 18.0], fontname="Ableton Sans Light", fontsize=9.5, numinlets=1, numoutlets=0,
         presentation=1, presentation_rect=[151.0, 49.0, 34.0, 18.0], text="Reset", textjustification=1, varname="lbl_reset"),
    _obj(3, "t b b b", 1, 3, [90.0, 380.0, 52.0, 22.0], ["bang", "bang", "bang"]),
    _obj(4, "loadbang", 1, 1, [200.0, 330.0, 60.0, 22.0], ["bang"]),
    _obj(5, "delay 200", 2, 1, [200.0, 355.0, 60.0, 22.0], ["bang"]),
    _msg(6, "0", [150.0, 420.0, 30.0, 22.0]),
    _msg(7, "param reseed 1", [90.0, 420.0, 80.0, 22.0]),
    _obj(8, "counter", 5, 4, [30.0, 420.0, 50.0, 22.0], ["int", "", "", "int"]),
    _obj(9, "prepend param reset_num", 1, 1, [30.0, 450.0, 150.0, 22.0]),
]
patcher["raw_lines"] = [
    _line(10, 0, 11, 0),
    _line(11, 4, 12, 0),                       # first: the frame counter
    _line(11, 3, _PIX["stim"], 0),             # then the stimulus stage, the pass, and the two encoders
    _line(11, 2, _PASS, 0),
    _line(11, 1, _ENC, 0),
    _line(11, 0, _ENCV, 0),
    _line(12, 0, 13, 0), _line(13, 0, 12, 1),
    _line(12, 0, 14, 0), _line(14, 0, 15, 0), _line(15, 0, _PASS, 0),
    _line(12, 0, 16, 0), _line(16, 0, _PASS, 0),
    _line("obj-4", _RESET_OUTLET, 3, 0),       # route: `reset`
    _line(1, 0, 3, 0),                         # button -> trigger
    _line(4, 0, 5, 0), _line(5, 0, 3, 0),      # loadbang -> delay -> trigger
    _line(3, 2, 6, 0), _line(6, 0, 12, 1),     # right: 0 -> [i] right inlet
    _line(3, 1, 7, 0), _line(7, 0, _PASS, 0),  # middle: reseed 1 -> pass
    _line(3, 0, 8, 0), _line(8, 0, 9, 0), _line(9, 0, _PASS, 0),   # left: counter -> reset_num
]


# the solver grid: `curl` sets the cells across (320 * 2.5 ^ curl, a multiple of 16), the height follows the render's aspect.
# [r dim] -> W, H; the cells go through [change] to [i], whose [t i i] fires the height first (expr, then the right inlet of
# [pack]) and then the width (so [pack] fires once, to `dim` for the grid stages). A new render size resends the cells.
_GRID_STAGES = ["hold", "stim", "hstim", "pass", *STEPS]
_GRID_PARAMS = [_PIX[n] for n in ("pass", *STEPS, "encv")] + [_ENC]
patcher["raw_boxes"] += [
    _obj(50, "r dim", 0, 1, [1100.0, 420.0, 40.0, 22.0]),
    _obj(51, "route dim", 1, 2, [1100.0, 450.0, 60.0, 22.0]),
    _obj(52, "unpack 0 0", 1, 2, [1100.0, 480.0, 70.0, 22.0], ["int", "int"]),
    _obj(62, "t b i", 1, 2, [1100.0, 510.0, 40.0, 22.0], ["bang", "int"]),
    _obj(53, "expr int(320. * pow(2.5, $f1) / 16. + 0.5) * 16", 1, 1, [1250.0, 420.0, 290.0, 22.0], ["int"]),
    _obj(54, "change", 1, 3, [1250.0, 450.0, 50.0, 22.0], ["", "int", "int"]),
    _obj(55, "i 640", 2, 1, [1250.0, 480.0, 40.0, 22.0], ["int"]),
    _obj(56, "t i i", 1, 2, [1250.0, 510.0, 40.0, 22.0], ["int", "int"]),
    _obj(57, "expr max(int($i1 * $i3 / max($i2, 1) + 0.5), 1)", 3, 1, [1330.0, 540.0, 300.0, 22.0], ["int"]),
    _obj(58, "prepend param grid_w", 1, 1, [1250.0, 580.0, 140.0, 22.0]),
    _obj(59, "prepend param grid_h", 1, 1, [1420.0, 580.0, 140.0, 22.0]),
    _obj(60, "pack 0 0", 2, 1, [1250.0, 620.0, 60.0, 22.0]),
    _obj(61, "prepend dim", 1, 1, [1250.0, 650.0, 80.0, 22.0]),
]
patcher["raw_lines"] += [
    _line(50, 0, 51, 0), _line(51, 0, 52, 0),
    _line(52, 1, 57, 2),                       # H, cold (right outlet fires first)
    _line(52, 0, 62, 0),                       # W: stored, then the cells are resent
    _line(62, 1, 57, 1), _line(62, 0, 55, 0),
    _line(_widget("curl"), 0, 53, 0), _line(53, 0, 54, 0), _line(54, 0, 55, 0), _line(55, 0, 56, 0),
    _line(56, 1, 57, 0),                       # first: the height
    _line(57, 0, 59, 0), _line(57, 0, 60, 1),
    _line(56, 0, 58, 0), _line(56, 0, 60, 0),  # then the width
    _line(60, 0, 61, 0),
    *[_line(58, 0, o, 0) for o in _GRID_PARAMS], *[_line(59, 0, o, 0) for o in _GRID_PARAMS],
    *[_line(61, 0, _PIX[n], 0) for n in _GRID_STAGES],
]


def _at(x, y, w, h):
    return {"presentation_rect": [float(x), float(y), float(w), float(h)]}


# menus first (stimulus, life; look, pattern), then four dials in a row (excite, recover, curl, rate), then numboxes (gain,
# floor, noise; hue, cores); the reset button sits at the right of the first menu row
# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    "mode.label": _at(3, 24, 60, 18), "mode.ctl": _at(3, 42, 80, 15),
    "life.label": _at(95, 24, 46, 18), "life.ctl": _at(95, 42, 55, 15),
    "look.label": _at(3, 60, 60, 18), "look.ctl": _at(3, 78, 80, 15),
    "pattern.label": _at(95, 60, 50, 18), "pattern.ctl": _at(95, 78, 55, 15),
    "excitability.label": _at(3, 96, 46, 18), "excitability.ctl": _at(12, 114, 27, 43),
    "recovery.label": _at(49, 96, 46, 18), "recovery.ctl": _at(58, 114, 27, 43),
    "curl.label": _at(95, 96, 46, 18), "curl.ctl": _at(104, 114, 27, 43),
    "rate.label": _at(141, 96, 46, 18), "rate.ctl": _at(150, 114, 27, 43),
    "gain.label": _at(3, 176, 46, 18), "gain.ctl": _at(6, 194, 40, 15),
    "floor.label": _at(49, 176, 46, 18), "floor.ctl": _at(52, 194, 40, 15),
    "noise.label": _at(95, 176, 46, 18), "noise.ctl": _at(98, 194, 40, 15),
    "hue.label": _at(3, 212, 46, 18), "hue.ctl": _at(6, 230, 40, 15),
    "cores.label": _at(49, 212, 46, 18), "cores.ctl": _at(52, 230, 40, 15),
}
# END overrides

# Panel glyphs (ideas/ui_design_concepts.md "Panel visuals"): one under each dial; numboxes and menus have names that say it
patcher["glyph_strips"] = [
    {"y": 157.0, "glyphs": [("excitability", "trigger_level", 11.5), ("recovery", "fade_tail", 57.5),
                            ("curl", "tight_spiral", 103.5), ("rate", "speed_arrow", 149.5)]},
]

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "menus": ["mode", "life", "look", "pattern"],
    "rows": [["excitability", "recovery", "curl", "rate"], ["floor", "noise", "hue", "cores"]],
    "buttons": ["reset"],
    "glyphs": {},
}
