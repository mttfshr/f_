"""
f_cgl -- definition.py

Complex Ginzburg-Landau generator on the GPU: dA/dt = A + (1 + i c1) lap A - (1 + i c3)|A|^2 A, a complex
field A (two floats per texel) on a periodic 256x256 grid, evolving forever with no forcing. Phase maps to
hue and amplitude to luma: spiral waves, defects that nucleate and annihilate, and a KS-like phase
turbulence just past the Benjamin-Feir line. A generator: no texture inlet. See .specify/stable/f_cgl/{spec,plan,tasks}.md.

Phases 1 and 2 (T020-T024, T030): the solver chain and ONE look outlet with the view menu (Hue+Luma, Phase,
Amplitude, Gradient), twist and gain. Phase 3 (T040): a second outlet carries A itself as a vecfield (stage encv).

Stage chain (the f_ks pattern), solver stages at a fixed 256x256 float32:
    hold -> pass (in 1) ; seed -> pass (in 2)
    pass -> fx -> fy -> spec -> iy -> ix -> nl      (nl -> hold feedback)
                                              nl -> enc (render resolution)
  seed  two hash noises (Param salt)    pass  hold last state, or reseed (Params reseed, seedmode); self-heals (0,0)
  fx/fy/iy/ix  separable DFT (ix keeps the complex result)   spec  complex per-bin step (Params dt, L, c1, eps)
  nl    exact cubic step + containment (Params dt, c1, eps)   enc  render-res periodic upsample + readout gain
                                                               + the four views + bypass gate (Params dt, L, look, twist, gain, bypass_gate)
  encv  render-res periodic upsample + readout gain + A as a vecfield + bypass gate (Params dt, bypass_gate)

c3 is never a control: both spec and nl derive it, c3 = clamp((eps - 1) / c1, -3, 2) (spec D2, D3), so the
dials are c1 and eps (eps = 1 + c1 c3; eps = 0 is the Benjamin-Feir line).  The solver evolves in the frame
co-rotating with the uniform state (D14) and carries the Strang mid-step state; enc scales A by exp(dt / 2) (D15a).

The `r draw` bang goes to seed, pass and enc (draw_triggers); the feedback and the noise arrive on cold inlets,
so the loop advances exactly once per rendered frame.  The output size follows the render size (`r dim` into
enc, @adapt 0: the vs_mixer_3 convention).  `reset` (a button, a `reset` message or load) reseeds from the
selected seed (Noise or Uniform), with a new `salt` each time.  Bypass: black, alpha 1, the solver keeps running.

Verification: tests/modules/cgl (mirror, tests) and, once benched, bench_cgl.py (GPU against mirror).
Panel layout is PROVISIONAL (builder grid; the reset button and label are placed by hand): T025 is Matt's first look.
"""

patcher = {
    "name":               "f_cgl",
    "prefix":             "cgl",
    "title":              "Complex Ginzburg-Landau",

    "presentation_width":  190,
    "presentation_height": 140,

    "archetype": "source",
    "pix_type":  "float32",

    "outlets": [
        {"comment": "pattern (hue + luma)"},
        {"type": "vec", "comment": "vecfield: the complex field A, real part across, imaginary part down"},
    ],
    "outlet_source": {1: ["encv", 0]},          # outlet 1 comes from the vecfield encode stage

    "params": [
        {"name": "c1", "type": "float", "min": 0.5, "max": 4.0, "default": 2.0,
         "label": "Swirl", "pix_target": ["spec", "nl"],
         "hint": "Swirl (c1): how much the waves twist. Low = calm, high = spiral-rich"},
        {"name": "eps", "type": "float", "min": -1.5, "max": 0.5, "default": -1.0,
         "label": "Calm", "pix_target": ["spec", "nl"],
         "hint": "Calm (eps): just below 0 = smooth, slowly churning waves; turn down for more defects. eps = 1 + c1 c3, the distance past the Benjamin-Feir line"},
        {"name": "scale", "type": "float", "min": 10.0, "max": 200.0, "default": 200.0,
         "label": "Scale", "pix_attr": "L", "pix_target": ["spec", "enc"],
         "hint": "Domain size: bigger = finer grain, more spirals and defects across the frame"},
        {"name": "rate", "type": "float", "min": 0.0, "max": 0.2, "default": 0.1,
         "label": "Rate", "pix_attr": "dt", "pix_target": ["spec", "nl", "enc", "encv"],
         "hint": "Time step per frame: how fast the pattern evolves"},
        {"name": "seed", "type": "menu", "options": ["Noise", "Uniform"], "default": 0,
         "label": "Seed", "pix_attr": "seedmode", "pix_target": "pass",
         "hint": "Noise: many defects from the start. Uniform: starts defect-free (needed for phase turbulence)"},
        {"name": "view", "type": "menu", "options": ["Hue+Luma", "Phase", "Amplitude", "Gradient"], "default": 0,
         "label": "View", "pix_attr": "look", "pix_target": "enc",
         "hint": "Hue+Luma: phase as hue, amplitude as brightness. Phase: hue only. Amplitude: brightness only. Gradient: how fast the phase changes (shows phase turbulence)"},
        {"name": "twist", "type": "int", "min": 1, "max": 4, "default": 1, "label": "Twist", "pix_target": "enc",
         "hint": "Hue cycles faster: the phase is multiplied by this (1 to 4)"},
        {"name": "gain", "type": "float", "widget": "numbox", "min": 0.0, "max": 20.0, "default": 5.0, "label": "Gain", "pix_target": "enc",
         "hint": "Gradient view contrast"},
        {"name": "reset", "type": "raw_ui"},
        {"name": "bypass", "type": "bypass"},

        # Driven by the module's own reset logic (`prepend param ...`), never by the route
        {"name": "reseed", "type": "internal"},
        {"name": "salt", "type": "internal"},
        # Driven by the bypass jsui (`prepend param bypass_gate`)
        {"name": "bypass_gate", "type": "internal"},
    ],

    "inlet_comment": "control",
    "draw_triggers": ["seed", "pass", "enc", "encv"],
    "bypass_mode": "param",             # jsui -> prepend param bypass_gate -> enc and encv
    "bypass_target": ["enc", "encv"],

    "pix_chain": [
        {"id": "hold", "name": "#0_cgl_hold", "gen": "pass",              "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @dim 256 256 @type float32", "primary": False},
        {"id": "seed", "name": "#0_cgl_seed", "gen": "codebox_seed.gen",  "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @dim 256 256 @type float32", "primary": False},
        {"id": "pass", "name": "#0_cgl_pass", "gen": "codebox_pass.gen",  "n_inlets": 3, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @dim 256 256 @type float32", "primary": False},
        {"id": "fx",   "name": "#0_cgl_fx",   "gen": "codebox_dft_fx.gen", "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @dim 256 256 @type float32", "primary": False},
        {"id": "fy",   "name": "#0_cgl_fy",   "gen": "codebox_dft_fy.gen", "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @dim 256 256 @type float32", "primary": False},
        {"id": "spec", "name": "#0_cgl_spec", "gen": "codebox_spec.gen",  "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @dim 256 256 @type float32", "primary": False},
        {"id": "iy",   "name": "#0_cgl_iy",   "gen": "codebox_dft_iy.gen", "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @dim 256 256 @type float32", "primary": False},
        {"id": "ix",   "name": "#0_cgl_ix",   "gen": "codebox_dft_ix.gen", "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @dim 256 256 @type float32", "primary": False},
        {"id": "nl",   "name": "#0_cgl_nl",   "gen": "codebox_nl.gen",    "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @dim 256 256 @type float32", "primary": False},
        {"id": "enc",  "name": "#0_cgl_enc",  "gen": "codebox_enc.gen",   "n_inlets": 2, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @type float32", "primary": True},
        {"id": "encv", "name": "#0_cgl_encv", "gen": "codebox_encv.gen", "n_inlets": 2, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @type float32", "primary": False},
    ],
    "pix_wires": [
        ["hold", 0, "pass", 1],     # previous state (cold)
        ["seed", 0, "pass", 2],     # noise (cold)
        ["pass", 0, "fx", 0], ["fx", 0, "fy", 0], ["fy", 0, "spec", 0],
        ["spec", 0, "iy", 0], ["iy", 0, "ix", 0], ["ix", 0, "nl", 0],
        ["nl", 0, "hold", 0],       # feedback edge
        ["nl", 0, "enc", 1],        # state -> encode (cold)
        ["nl", 0, "encv", 1],       # state -> vecfield encode (cold)
    ],
}

# Codebox Params that are not a UI control: which stage holds them (the internal ones are driven by raw
# boxes through `prepend param <name>`; see the reset logic).
_STAGES_OF = {"reseed": "pass", "salt": "seed"}
for _p in patcher["params"]:
    if _p["name"] in _STAGES_OF:
        _p["pix_target"] = _STAGES_OF[_p["name"]]


# ---- reset logic (raw boxes), the f_ks block ------------------------------------------------------------
#   button / `reset` message / load --> [t b b b]
#       right : 0 -> [i] right inlet           restart the frame count
#       middle: `param reseed 1` -> pass       reseed the state
#       left  : [counter] -> prepend param salt -> seed     a new noise pattern each reset
#   [r draw] -> [i] -> [+ 1] -> [i] ; [i] -> [sel 2] -> `param reseed 0` -> pass
# reseed stays 1 for three draw bangs (never a timer): if rendering is not running yet the reseed waits,
# and at least two rendered frames see it.  Object ids: pass obj-52, seed obj-51 (chain order, build/spec.md).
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
    # render size: the vs_mixer_3 convention (@adapt 0, `r dim` -> the pix); the message is "dim W H"
    _obj(15, "r dim", 0, 1, [330.0, 320.0, 40.0, 22.0]),
    _box(1, "button", [90.0, 320.0, 24.0, 24.0], numinlets=1, numoutlets=1, outlettype=["bang"],
         presentation=1, presentation_rect=[150.0, 96.0, 28.0, 28.0], varname="reset_button",
         hint="Reseed the field from fresh noise"),
    _box(2, "comment", [90.0, 346.0, 50.0, 18.0], fontname="Ableton Sans Light", fontsize=9.5,
         numinlets=1, numoutlets=0, presentation=1, presentation_rect=[139.0, 78.0, 50.0, 18.0],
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
]
patcher["raw_lines"] = [
    _line(15, 0, "obj-5", 0),        # r dim -> enc: the output follows the render size
    _line(15, 0, "obj-59", 0),       # r dim -> encv (support pix 10 of the chain, id obj-59): the same
    _line("obj-4", 8, 3, 0),         # route: `reset` -> trigger   (route outlet 8: c1, eps, scale, rate, seed, view, twist, gain, reset)
    _line(1, 0, 3, 0),               # button -> trigger
    _line(4, 0, 5, 0), _line(5, 0, 3, 0),     # loadbang -> delay -> trigger
    _line(3, 2, 6, 0), _line(6, 0, 11, 1),    # trigger right -> 0 -> [i] right inlet
    _line(3, 1, 7, 0), _line(7, 0, "obj-52", 0),    # trigger middle -> reseed 1 -> pass
    _line(3, 0, 8, 0), _line(8, 0, 9, 0), _line(9, 0, "obj-51", 0),   # trigger left -> counter -> salt
    _line(10, 0, 11, 0), _line(11, 0, 12, 0), _line(12, 0, 11, 1),    # draw -> [i] -> +1 -> [i]
    _line(11, 0, 13, 0), _line(13, 0, 14, 0), _line(14, 0, "obj-52", 0),   # sel 2 -> reseed 0 -> pass
]

# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {}
# END overrides

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "glyphs": {"gain": "gain_bar", "twist": "hue_cycles"},
    "menus": ["seed", "view"],
    "rows": [["c1", "eps", "scale", "rate"], ["twist"]],
    "buttons": ["reset"],
}
