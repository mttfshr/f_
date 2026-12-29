"""
f_rivalry -- definition.py   (spec, plan, tasks: .specify/stable/f_rivalry/)

A generator in which two pictures compete for every point of the frame. The winner tires (adapts) and loses to the other,
so patches flip between the pictures and dominance spreads in waves. Outlet 0 is the picture, outlet 1 the dominance map.
Nothing patched draws two built-in gratings.

Stage chain (the f_sandpile hold and step loop, with a seed stage and a tag loop for the reset), float32 at one texel per
cell:
    hold -> seed -> s0 -> s1 -> s2 -> s3        seed, s0 .. s3 -> hold and view (state, cold; the latest texture wins)
    seed out1 (reset tag) -> htag -> seed in3
  hold   keeps the state of the last stage that ran this frame for the next frame (a copy; banged after the steps)
  seed   a reset (the tag is behind the reset count) replaces the state with small random dominance; else a copy
  s0-s3  one competition step each; stage k is banged only when k < n_steps, so idle stages cost nothing
  htag   keeps the seed's tag texture (the last reset count applied, plus 2) for the next frame
  view   the picture at the render size, out1 picture, out2 dominance map
  seam   (the primary) the view's picture plus the Seamless correction; passes the dominance map; bypass blacks both outlets

Seamless mode (Matt, 2026-12-18; .specify/stable/f_gradmix/, D4): the picture rebuilt from the mixed gradients, so the patches are not
cut-outs. Stages gmw, gmd, gmr, gfx, gfy, gsv, giy, gix run only while Seamless is On (a spigot on their bangs): gmw rivalry's own
weight at the 256 x 256 grid centers, gmd the difference A - B on the grid, gmr the right-hand side - div(D grad w), gfx gfy a
forward transform (R + iG and B + iL packed), gsv the divide by the Laplacian symbol, giy gix the inverse; seam adds the
magnified correction to the view's picture. Stage codeboxes: codebox_gm_*.gen (the transforms made by gen_dft.py).

The stages must be banged in order, so the source archetype's own trigger is not used (render_trigger "inlet"): `r draw`
feeds a [t b b b b b b b b], whose outlets fire right to left: the clock, seed, s0 to s3 (each through a [spigot] opened
by [> k] on n_steps), hold, gmw and gmd (each through a [spigot] opened by the Seamless menu), view. The state, the tag and the pictures arrive on cold inlets.

Inlets, each through vs_inState, which sets a connected flag (src_a, src_b); none is drawn:
  0  picture A (optional), with the control messages
  1  picture B (optional)
An unpatched inlet is its own built-in grating (made in the view; the steps drive it with luma 1).

Clock (the patcher's, from f_ca): [vs_newTime] runs at rate / 1048576 cycles per second; its 0..1 phase times 1048576 is
the whole step count `cur`. At each draw the clock sends tick_base (the count at the last draw), n_steps (the difference
modulo 1048576, at most 4; more than four owed are dropped) and the view's gratings phase (cur / 1024, a whole 1024
cycles per wrap). Stage k is pinned once at load (stage_k 0 to 3). Stage k hashes step tick_base + k.

Reset (the button, or the message `reset`) adds one to a count, reset_num. A change of the cells number also adds one,
so the grid restarts at the new size.

Sources: ideas/rivalry.md, through .specify/stable/f_rivalry/spec.md. The competition model (mutual inhibition, slow adaptation,
neighbor coupling, noise) is from model memory, not checked; its constants were chosen in the NumPy mirror. The loop,
clock, sizing and reset follow f_ca and f_sandpile (our own code).
"""

_STATE = "@adapt 0 @dim 256 256 @type float32"    # resized to the grid by the raw boxes below
_GRID = "@adapt 0 @dim 256 256 @type float32"     # the Seamless solve grid: a fixed 256 x 256
_STEPS = ["s0", "s1", "s2", "s3"]
_FQ = ["fpa", "fpb"]                              # Frequency mode: the picture stages (A and B reduced, mirrored, packed)

patcher = {
    "name":        "f_rivalry",
    "prefix":      "rv",
    "title":       "Rivalry",
    "archetype":   "source",
    "render_trigger": "inlet",          # the raw t box below bangs the stages in order

    "render_dim": {
        "width_param":  "width",
        "height_param": "height",
        "param_stages": ["seed", *_STEPS, "gmw", "gmd", *_FQ, "view", "primary"],
        "size_stages":  ["view", "primary"],
    },
    "bypass_mode": "param",             # jsui -> prepend param bypass_gate -> view and seam (each blacks its outlets)
    "bypass_target": ["view", "seam"],

    "inlet_comment": "picture A (optional) / control",
    "inlet_fanout": {"texture": [[s, 2] for s in _STEPS] + [["view", 2], ["gmd", 1], ["fpa", 1], ["fpb", 1]], "state": [*_STEPS, "view", "gmd", *_FQ],
                     "state_param": "src_a"},
    "mod_inlets": [
        {"label": "picture B (optional)", "state_param": "src_b",
         "fanout": [[s, 3] for s in _STEPS] + [["view", 3], ["gmd", 2], ["fpa", 2], ["fpb", 2]], "state_nodes": [*_STEPS, "view", "gmd", *_FQ]},
    ],

    "presentation_width":  190,
    "presentation_height": 252,

    "params": [
        {"name": "p_rivalry", "type": "float", "route_name": "rivalry", "min": 0, "max": 1, "default": 0.3333,
         "label": "Rivalry", "pix_target": _STEPS,
         "hint": "How hard each picture pushes the other down. 0 a steady blend, in the middle patches alternate, high one picture holds the frame"},
        {"name": "p_adapt", "type": "float", "route_name": "adapt", "min": 0, "max": 1, "default": 0.5,
         "label": "Adapt", "pix_target": _STEPS,
         "hint": "How fast the winner tires. 0 never alternates; higher flips sooner"},
        {"name": "p_coupling", "type": "float", "route_name": "coupling", "min": 0, "max": 1, "default": 0.3333,
         "label": "Coupling", "pix_target": _STEPS,
         "hint": "How far a flip spreads. 0 is speckle, high gives wide patches with travelling edges"},
        {"name": "p_noise", "type": "float", "route_name": "noise", "min": 0, "max": 1, "default": 0.2,
         "label": "Noise", "pix_target": _STEPS,
         "hint": "Random push per cell and step that starts the flips. A small floor stays at 0"},
        {"name": "p_balance", "type": "float", "route_name": "balance", "min": -1, "max": 1, "default": 0,
         "label": "Balance", "pix_target": _STEPS,
         "hint": "Bias toward picture A (below 0 toward B). Past about half the other picture rarely shows"},
        {"name": "rate", "type": "float", "min": 0, "max": 60, "default": 60, "label": "Rate", "pix_wire": False,
         "hint": "Steps per second, at most four per frame. 0 holds"},
        {"name": "p_soft", "type": "float", "widget": "numbox", "route_name": "soft", "min": 0, "max": 1, "default": 0.3,
         "label": "Soft", "pix_target": ["view", "gmw"], "hint": "Width of the patch edge in the picture. 0 is hard-edged"},
        {"name": "cells", "type": "float", "widget": "numbox", "min": 16, "max": 512, "default": 256, "label": "Cells",
         "pix_target": ["seed", *_STEPS, "view", "gmw"], "hint": "Cells across the width (capped at the render width). A change restarts"},
        {"name": "seam_on", "type": "menu", "options": ["Pixels", "Seamless", "Frequency"], "default": 0, "route_name": "mode", "label": "Mode",
         "pix_target": "seam",
         "hint": "Pixels: each point shows one picture or the other. Seamless: the picture is rebuilt from the mixed gradients, so patch edges carry no hard step. Frequency: the pictures compete bin by bin in frequency, so structure from one carries detail from the other; the dominance map shows the competition over frequency, and Cells is ignored"},
        {"name": "seam_color", "type": "menu", "options": ["Per channel", "Luminance"], "default": 0, "route_name": "color",
         "label": "Color", "pix_target": "seam",
         "hint": "Seamless only (Frequency is always per channel). Per channel: each color channel is rebuilt on its own. Luminance: only the brightness is rebuilt, the hue stays the plain mix's"},
        {"name": "mix_pct", "type": "float", "widget": "numbox", "route_name": "mix", "min": 0, "max": 100, "default": 100,
         "label": "Mix", "pix_target": "seam", "hint": "Seamless and Frequency. 0 is the plain picture (the 50/50 mix in Frequency), 100 the full effect"},
        {"name": "reset", "type": "raw_ui"},
        {"name": "bypass", "type": "bypass"},

        {"name": "src_a",       "type": "internal"},
        {"name": "src_b",       "type": "internal"},
        {"name": "reset_num",   "type": "internal", "pix_target": ["seed", *_STEPS]},
        {"name": "bypass_gate", "type": "internal"},
        {"name": "width",       "type": "internal"},
        {"name": "height",      "type": "internal"},
    ],

    "outlets": [{"comment": "picture"}, {"comment": "dominance map (A white, B black)"}],

    "pix_chain": [
        {"id": "hold", "name": "#0_rv_hold", "gen": "codebox_hold.gen",   "n_inlets": 2, "n_outlets": 1,
         "pix_attrs": _STATE, "primary": False},
        {"id": "seed", "name": "#0_rv_seed", "gen": "codebox_seed.gen",   "n_inlets": 3, "n_outlets": 2,
         "pix_attrs": _STATE, "primary": False},
        *[{"id": s, "name": f"#0_rv_{s}", "gen": "codebox_step.gen",      "n_inlets": 4, "n_outlets": 1,
           "pix_attrs": _STATE, "primary": False} for s in _STEPS],
        {"id": "htag", "name": "#0_rv_htag", "gen": "pass",               "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": _STATE, "primary": False},
        {"id": "gmw", "name": "#0_rv_gmw", "gen": "codebox_gm_w.gen",           "n_inlets": 2, "n_outlets": 1,
         "pix_attrs": _GRID, "primary": False},
        {"id": "gmd", "name": "#0_rv_gmd", "gen": "codebox_gm_mind.gen",        "n_inlets": 3, "n_outlets": 1,
         "pix_attrs": _GRID, "primary": False},
        {"id": "gmr", "name": "#0_rv_gmr", "gen": "codebox_gm_rhs.gen",         "n_inlets": 2, "n_outlets": 1,
         "pix_attrs": _GRID, "primary": False},
        {"id": "gfx", "name": "#0_rv_gfx", "gen": "codebox_gm_dft_fx.gen",      "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": _GRID, "primary": False},
        {"id": "gfy", "name": "#0_rv_gfy", "gen": "codebox_gm_dft_fy.gen",      "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": _GRID, "primary": False},
        {"id": "gsv", "name": "#0_rv_gsv", "gen": "codebox_gm_solve.gen",       "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": _GRID, "primary": False},
        {"id": "giy", "name": "#0_rv_giy", "gen": "codebox_gm_dft_iy.gen",      "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": _GRID, "primary": False},
        {"id": "gix", "name": "#0_rv_gix", "gen": "codebox_gm_dft_ix.gen",      "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": _GRID, "primary": False},
        {"id": "fwh", "name": "#0_rv_fwh", "gen": "codebox_fq_wth.gen",         "n_inlets": 2, "n_outlets": 1,
         "pix_attrs": _GRID, "primary": False},
        {"id": "fwv", "name": "#0_rv_fwv", "gen": "codebox_fq_wtv.gen",         "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": _GRID, "primary": False},
        {"id": "fpa", "name": "#0_rv_fpa", "gen": "codebox_fq_pica.gen",        "n_inlets": 3, "n_outlets": 1,
         "pix_attrs": _GRID, "primary": False},
        {"id": "fpb", "name": "#0_rv_fpb", "gen": "codebox_fq_picb.gen",        "n_inlets": 3, "n_outlets": 1,
         "pix_attrs": _GRID, "primary": False},
        *[{"id": i, "name": f"#0_rv_{i}", "gen": g, "n_inlets": 1, "n_outlets": 1, "pix_attrs": _GRID, "primary": False}
          for i, g in (("ffx1", "codebox_gm_dft_fx.gen"), ("ffy1", "codebox_gm_dft_fy.gen"), ("ffx2", "codebox_gm_dft_fx.gen"),
                       ("ffy2", "codebox_gm_dft_fy.gen"))],
        {"id": "fbn", "name": "#0_rv_fbn", "gen": "codebox_fq_bin.gen",         "n_inlets": 3, "n_outlets": 1,
         "pix_attrs": _GRID, "primary": False},
        {"id": "fiy", "name": "#0_rv_fiy", "gen": "codebox_gm_dft_iy.gen",      "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": _GRID, "primary": False},
        {"id": "fix", "name": "#0_rv_fix", "gen": "codebox_gm_dft_ix.gen",      "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": _GRID, "primary": False},
        {"id": "view", "name": "#0_rv_view", "gen": "codebox_view.gen",   "n_inlets": 4, "n_outlets": 2,
         "pix_attrs": "@adapt 0 @dim 256 256 @type char", "primary": False},
        {"id": "seam", "name": "#0_rv_seam", "gen": "codebox_gm_seam.gen", "n_inlets": 3, "n_outlets": 2,
         "pix_attrs": "@adapt 0 @dim 256 256 @type char", "primary": True},
    ],
    "pix_wires": [
        ["hold", 0, "seed", 1],     # previous state (cold)
        ["seed", 0, "s0", 1],
        ["s0", 0, "s1", 1],
        ["s1", 0, "s2", 1],
        ["s2", 0, "s3", 1],
        # hold and view take the state from whichever stage ran last this frame (all cold; the latest texture wins)
        *[[s, 0, "hold", 1] for s in ("seed", *_STEPS)],
        *[[s, 0, "view", 1] for s in ("seed", *_STEPS)],
        *[[s, 0, "gmw", 1] for s in ("seed", *_STEPS)],     # the Seamless weight reads the same state (cold)
        ["gmw", 0, "gmr", 1],       # weight grid (cold; gmw runs before gmd)
        ["gmd", 0, "gmr", 0],       # the difference grid drives the chain
        ["gmr", 0, "gfx", 0], ["gfx", 0, "gfy", 0], ["gfy", 0, "gsv", 0], ["gsv", 0, "giy", 0], ["giy", 0, "gix", 0],
        ["view", 0, "seam", 0],     # the plain picture drives the last stage
        ["gix", 0, "seam", 1],      # the correction grid (cold; the solve ran before the view)
        # Frequency mode: weights from the spectrum state (cold), pictures through two forward chains, the bin stage (hot on
        # the first chain), one inverse chain; the result grid goes to seam's cold inlet (only one mode's chain runs)
        *[[s, 0, "fwh", 1] for s in ("seed", *_STEPS)],
        ["fwh", 0, "fwv", 0], ["fwv", 0, "fbn", 2],
        ["fpb", 0, "ffx2", 0], ["ffx2", 0, "ffy2", 0], ["ffy2", 0, "fbn", 1],
        ["fpa", 0, "ffx1", 0], ["ffx1", 0, "ffy1", 0], ["ffy1", 0, "fbn", 0],
        ["fbn", 0, "fiy", 0], ["fiy", 0, "fix", 0], ["fix", 0, "seam", 1],
        ["view", 1, "seam", 2],     # the dominance map
        ["seed", 1, "htag", 0],     # the reset tag, held for the next frame
        ["htag", 0, "seed", 2],
    ],
}


# ---- raw boxes: draw order, clock, reset, grid size ------------------------------------------------------------------
# A widget's id is obj-(20 + 3n), n = its place among the panel params; support pix follow in chain order.
_UI = [p["name"] for p in patcher["params"] if p["type"] in ("float", "int", "menu")]
_CHAIN = [s["id"] for s in patcher["pix_chain"] if not s["primary"]]
_GRIDSTAGES = ["hold", "seed", *_STEPS, "htag"]     # the stages that follow the cell grid size (the `dim` message)
_BASE = max(50, 20 + 3 * len(_UI) + 2)      # the builder moves the support pix up from 10 widgets (chain_id_base)
_PIX = {n: f"obj-{_BASE + i}" for i, n in enumerate(_CHAIN)}
_VIEW = _PIX["view"]
_SEAM = "obj-5"                             # the primary pix


def _widget(name):
    return f"obj-{20 + 3 * _UI.index(name)}"


def _obj(i, text, nin, nout, rect, otypes=None):
    return {"box": {"id": f"obj-raw-{i}", "maxclass": "newobj", "text": text, "numinlets": nin,
                    "numoutlets": nout, "outlettype": otypes or [""] * nout, "patching_rect": rect}}


def _msg(i, text, rect):
    return {"box": {"id": f"obj-raw-{i}", "maxclass": "message", "text": text, "numinlets": 2, "numoutlets": 1,
                    "outlettype": [""], "patching_rect": rect}}


def _line(src, so, dst, di):
    ref = lambda o: o if isinstance(o, str) else f"obj-raw-{o}"
    return {"patchline": {"source": [ref(src), so], "destination": [ref(dst), di]}}


# draw order: [t b x 13] fires right to left: the clock (30), seed, s0 .. s3, hold, gmw, gmd (spigots opened while Seamless is
# the mode), fwh, fpb, fpa (spigots opened while Frequency is the mode; fpa last, its chain ends in the hot inlet of fbn), view;
# the rest of each chain is driven by the textures). A step stage's bang
# passes a [spigot] that is open only when the stage has work (k < n_steps), so idle stages do not render
patcher["raw_boxes"] = [
    _obj(9, "r draw", 0, 1, [500.0, 240.0, 50.0, 22.0]),
    _obj(1, "t b b b b b b b b b b b b b", 1, 13, [500.0, 280.0, 190.0, 22.0], ["bang"] * 13),
    *[_obj(80 + k, "spigot", 2, 1, [500.0 + 60 * k, 310.0, 50.0, 22.0]) for k in range(4)],
    _obj(90, "spigot", 2, 1, [760.0, 310.0, 50.0, 22.0]),      # gmw, open while Seamless is On
    _obj(91, "spigot", 2, 1, [820.0, 310.0, 50.0, 22.0]),      # gmd
    _obj(92, "spigot", 2, 1, [880.0, 310.0, 50.0, 22.0]),      # fwh, open while Frequency is on
    _obj(93, "spigot", 2, 1, [940.0, 310.0, 50.0, 22.0]),      # fpb
    _obj(94, "spigot", 2, 1, [1000.0, 310.0, 50.0, 22.0]),     # fpa
    *[_obj(84 + k, f"> {k}", 2, 1, [900.0 + 50 * k, 660.0, 40.0, 22.0], ["int"]) for k in range(4)],
]
patcher["raw_lines"] = [
    _line(9, 0, 1, 0),
    _line(1, 12, 30, 0),
    _line(1, 11, _PIX["seed"], 0),
    *[_line(1, 10 - k, 80 + k, 0) for k in range(4)],
    *[_line(80 + k, 0, _PIX[s], 0) for k, s in enumerate(_STEPS)],
    *[_line(84 + k, 0, 80 + k, 1) for k in range(4)],
    _line(1, 6, _PIX["hold"], 0),
    _line(1, 5, 90, 0),
    _line(90, 0, _PIX["gmw"], 0),
    _line(1, 4, 91, 0),
    _line(91, 0, _PIX["gmd"], 0),
    _line(1, 3, 92, 0), _line(92, 0, _PIX["fwh"], 0),
    _line(1, 2, 93, 0), _line(93, 0, _PIX["fpb"], 0),
    _line(1, 1, 94, 0), _line(94, 0, _PIX["fpa"], 0),
    _line(1, 0, _VIEW, 0),
]

# clock: vs_newTime runs at rate / 1048576 cycles per second (as f_ca); its phase times 1048576 is the step count `cur`
patcher["raw_boxes"] += [
    _obj(2, "loadbang", 0, 1, [500.0, 340.0, 60.0, 22.0], ["bang"]),
    _obj(3, "1", 2, 1, [500.0, 370.0, 30.0, 22.0]),
    _obj(4, "/ 1048576.", 2, 1, [590.0, 370.0, 70.0, 22.0], ["float"]),
    _obj(5, "vs_newTime", 3, 1, [500.0, 400.0, 80.0, 22.0]),
    _obj(6, "zl slice 1", 2, 2, [500.0, 430.0, 70.0, 22.0]),
    _obj(7, "expr int($f1 * 1048576)", 1, 1, [500.0, 460.0, 150.0, 22.0], ["int"]),
]
patcher["raw_lines"] += [
    _line(2, 0, 3, 0),
    _line(3, 0, 5, 0),                     # shape
    _line(3, 0, 5, 1),                     # freq
    _line(_widget("rate"), 0, 4, 0),
    _line(4, 0, 5, 2),
    _line(5, 0, 6, 0),
    _line(6, 1, 7, 0),                     # the list after the word `time`
]

# at each draw: tick_base = the count at the last draw (`last`); n_steps = (cur - last) mod 1048576, at most 4; then
# last = cur. The right (first) outlet of [t b b] reads `last` into the difference's cold inlet before `cur` arrives.
patcher["raw_boxes"] += [
    _obj(30, "t b b", 1, 2, [700.0, 240.0, 40.0, 22.0], ["bang", "bang"]),
    _obj(31, "i", 2, 1, [700.0, 460.0, 30.0, 22.0], ["int"]),                  # cur, stored cold from the clock
    _obj(32, "i", 2, 1, [800.0, 280.0, 30.0, 22.0], ["int"]),                  # last
    _obj(33, "t i i", 1, 2, [700.0, 500.0, 40.0, 22.0], ["int", "int"]),
    _obj(34, "expr ($i1 - $i2 + 1048576) % 1048576", 2, 1, [700.0, 540.0, 210.0, 22.0], ["int"]),
    _obj(35, "prepend param tick_base", 1, 1, [800.0, 320.0, 140.0, 22.0]),
    _obj(36, "minimum 4", 2, 1, [700.0, 580.0, 50.0, 22.0], ["int"]),
    _obj(37, "prepend param n_steps", 1, 1, [700.0, 620.0, 130.0, 22.0]),
    _obj(38, "expr $i1 / 1024.", 1, 1, [900.0, 540.0, 100.0, 22.0], ["float"]),
    _obj(39, "prepend param phase", 1, 1, [900.0, 580.0, 120.0, 22.0]),
]
patcher["raw_lines"] += [
    _line(7, 0, 31, 1),                    # cur, cold
    _line(30, 1, 32, 0),                   # first: read last
    _line(32, 0, 34, 1),
    _line(32, 0, 35, 0),
    *[_line(35, 0, _PIX[s], 0) for s in _STEPS],
    _line(30, 0, 31, 0),                   # then: read cur
    _line(31, 0, 33, 0),
    _line(33, 1, 34, 0),                   # first: the difference
    _line(34, 0, 36, 0),
    _line(36, 0, 37, 0),
    *[_line(36, 0, 84 + k, 0) for k in range(4)],      # which step stages have work this frame
    *[_line(37, 0, _PIX[s], 0) for s in _STEPS],
    _line(33, 0, 32, 1),                   # then: last = cur
    _line(33, 0, 38, 0),
    _line(38, 0, 39, 0),
    _line(39, 0, _VIEW, 0),
    _line(39, 0, _PIX["gmd"], 0),
    _line(39, 0, _PIX["fpa"], 0),
    _line(39, 0, _PIX["fpb"], 0),
]

# pinned once at load: which step each stage is, and the gratings' spatial frequency
patcher["raw_boxes"] += [
    *[_msg(70 + k, f"param stage_k {k}", [1100.0, 240.0 + 30 * k, 90.0, 22.0]) for k in range(4)],
    _msg(74, "param grat_freq 12", [1100.0, 380.0, 110.0, 22.0]),
]
patcher["raw_lines"] += [
    *[_line(2, 0, 70 + k, 0) for k in range(5)],
    *[_line(70 + k, 0, _PIX[s], 0) for k, s in enumerate(_STEPS)],
    _line(74, 0, _VIEW, 0),
    _line(74, 0, _PIX["gmd"], 0),
    _line(74, 0, _PIX["fpa"], 0),
    _line(74, 0, _PIX["fpb"], 0),
]

# reset: the button (or the route's message) bangs a counter, whose next value goes to the seed and the steps.
# [i] sends its stored value, so it starts one past the codebox default (reset_num 1): the first press must
# already be a change.
_ROUTE = "obj-4"
_RESET_OUTLET = 11      # route: rivalry adapt coupling noise balance rate soft cells mode color mix reset (checked in the built patcher)
_HINT = "Start again from a new random state"

patcher["raw_boxes"] += [
    {"box": {"id": "obj-raw-20", "maxclass": "button", "patching_rect": [1300.0, 320.0, 24.0, 24.0],
             "presentation": 1, "presentation_rect": [156.0, 24.0, 24.0, 24.0], "numinlets": 1, "numoutlets": 1,
             "outlettype": ["bang"], "varname": "reset_button", "hint": _HINT, "annotation": _HINT}},
    {"box": {"id": "obj-raw-21", "maxclass": "comment", "patching_rect": [1330.0, 320.0, 50.0, 18.0],
             "presentation": 1, "presentation_rect": [151.0, 49.0, 34.0, 18.0], "fontname": "Ableton Sans Light",
             "fontsize": 9.5, "numinlets": 1, "numoutlets": 0, "text": "Reset", "textjustification": 1,
             "varname": "lbl_reset"}},
    _obj(22, "i 2", 2, 1, [1300.0, 380.0, 30.0, 22.0], ["int"]),
    _obj(23, "+ 1", 2, 1, [1340.0, 410.0, 30.0, 22.0], ["int"]),
    _obj(24, "prepend param reset_num", 1, 1, [1300.0, 440.0, 150.0, 22.0]),
]
patcher["raw_lines"] += [
    _line(_ROUTE, _RESET_OUTLET, 22, 0),
    _line(20, 0, 22, 0),
    _line(22, 0, 23, 0),
    _line(23, 0, 22, 1),                   # keep the next value
    _line(22, 0, 24, 0),
    _line(24, 0, _PIX["seed"], 0),
    *[_line(24, 0, _PIX[s], 0) for s in _STEPS],
]

# a new cell count restarts the grid
patcher["raw_boxes"] += [
    _obj(40, "expr int($f1 + 0.5)", 1, 1, [1060.0, 320.0, 110.0, 22.0], ["int"]),
    _obj(41, "change", 1, 3, [1060.0, 350.0, 50.0, 22.0], ["", "int", "int"]),
    _obj(42, "t b", 1, 1, [1060.0, 380.0, 30.0, 22.0], ["bang"]),
]
patcher["raw_lines"] += [
    _line(_widget("cells"), 0, 40, 0),
    _line(40, 0, 41, 0),
    _line(41, 0, 42, 0),
    _line(42, 0, 22, 0),                   # the reset counter
]

# the state textures are sized to the grid: `cells` across (no more than the render width) by enough rows to cover
# the render, the same numbers the codeboxes compute from cells, width and height
_N = "min(max($i1\\, 1)\\, $i2)"
patcher["raw_boxes"] += [
    _obj(60, "r dim", 0, 1, [1760.0, 320.0, 40.0, 22.0]),
    _obj(61, "route dim", 2, 2, [1760.0, 350.0, 60.0, 22.0]),
    _obj(62, "unpack 0 0", 1, 2, [1760.0, 380.0, 70.0, 22.0], ["int", "int"]),
    _obj(63, "pak 256 256 256", 3, 1, [1760.0, 410.0, 100.0, 22.0]),
    _obj(64, f"expr {_N}", 2, 1, [1760.0, 450.0, 170.0, 22.0], ["int"]),
    _obj(65, f"expr ({_N} * $i3 + $i2 - 1) / $i2", 3, 1, [1940.0, 450.0, 260.0, 22.0], ["int"]),
    _obj(66, "pak 256 256", 2, 1, [1760.0, 490.0, 70.0, 22.0]),
    _obj(67, "prepend dim", 1, 1, [1760.0, 520.0, 80.0, 22.0]),
]
patcher["raw_lines"] += [
    _line(60, 0, 61, 0),
    _line(61, 0, 62, 0),
    _line(62, 0, 63, 1),
    _line(62, 1, 63, 2),
    _line(40, 0, 63, 0),                   # the whole cell count, from the cells control
    _line(63, 0, 64, 0),
    _line(63, 0, 65, 0),
    _line(64, 0, 66, 0),
    _line(65, 0, 66, 1),
    _line(66, 0, 67, 0),
    _line(67, 0, 99, 0),
    *[_line(99, 0, _PIX[s], 0) for s in _GRIDSTAGES],    # hold, seed, steps and the tag hold (not while Frequency fixes the grid)
]

# the mode menu: [== 1] opens the Seamless spigots; the rest sets Frequency up in order: freq_mode on the state stages and the
# view, the spigots, then the grid size (a fixed 256 x 256 in Frequency; the cells numbers again otherwise), then a restart
patcher["raw_boxes"] += [
    _obj(95, "== 1", 2, 1, [1420.0, 240.0, 40.0, 22.0], ["int"]),
    _obj(96, "== 2", 2, 1, [1480.0, 240.0, 40.0, 22.0], ["int"]),
    _obj(97, "prepend param freq_mode", 1, 1, [1480.0, 340.0, 150.0, 22.0]),
    _obj(99, "spigot", 2, 1, [1760.0, 560.0, 50.0, 22.0]),         # the cells-derived dim message, closed in Frequency
    _obj(100, "== 0", 2, 1, [1640.0, 340.0, 40.0, 22.0], ["int"]),
    _msg(101, "dim 256 256", [1480.0, 440.0, 80.0, 22.0]),
    _obj(102, "sel 1 0", 1, 3, [1480.0, 400.0, 60.0, 22.0], ["bang", "bang", ""]),
    _obj(103, "t b i i", 1, 3, [1480.0, 280.0, 60.0, 22.0], ["bang", "int", "int"]),
    _obj(104, "1", 2, 1, [1700.0, 520.0, 30.0, 22.0]),             # at load the dim path is open
]
patcher["raw_lines"] += [
    _line(_widget("seam_on"), 0, 95, 0),
    _line(95, 0, 90, 1),
    _line(95, 0, 91, 1),
    _line(_widget("seam_on"), 0, 96, 0),
    _line(96, 0, 103, 0),
    _line(103, 2, 97, 0),
    *[_line(97, 0, _PIX[s], 0) for s in ("seed", *_STEPS, "view")],
    _line(103, 2, 92, 1), _line(103, 2, 93, 1), _line(103, 2, 94, 1),
    _line(103, 2, 100, 0), _line(100, 0, 99, 1),
    _line(103, 1, 102, 0),
    _line(102, 0, 101, 0),
    *[_line(101, 0, _PIX[s], 0) for s in _GRIDSTAGES],
    _line(102, 1, 40, 0),                  # leaving Frequency: the cells-derived dims again (bang: the stored value)
    _line(103, 0, 22, 0),                  # a mode change restarts the state
    _line(2, 0, 104, 0),
    _line(104, 0, 99, 1),
]


def _at(x, y, w, h):
    return {"presentation_rect": [float(x), float(y), float(w), float(h)]}


# menus first (Seamless, Color; the reset button sits at the right), then six dials in two rows (rivalry, adapt, coupling;
# noise, balance, rate), then three numboxes (soft, cells, mix)
# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    "seam_on.label": _at(3, 24, 60, 18), "seam_on.ctl": _at(3, 42, 60, 15),
    "seam_color.label": _at(75, 24, 46, 18), "seam_color.ctl": _at(75, 42, 70, 15),
    "p_rivalry.label": _at(3, 62, 46, 18), "p_rivalry.ctl": _at(12, 80, 27, 43),
    "p_adapt.label": _at(49, 62, 46, 18), "p_adapt.ctl": _at(58, 80, 27, 43),
    "p_coupling.label": _at(95, 62, 46, 18), "p_coupling.ctl": _at(104, 80, 27, 43),
    "p_noise.label": _at(3, 138, 46, 18), "p_noise.ctl": _at(12, 156, 27, 43),
    "p_balance.label": _at(49, 138, 46, 18), "p_balance.ctl": _at(58, 156, 27, 43),
    "rate.label": _at(95, 138, 46, 18), "rate.ctl": _at(104, 156, 27, 43),
    "p_soft.label": _at(3, 214, 46, 18), "p_soft.ctl": _at(6, 232, 40, 15),
    "cells.label": _at(49, 214, 46, 18), "cells.ctl": _at(52, 232, 40, 15),
    "mix_pct.label": _at(95, 214, 46, 18), "mix_pct.ctl": _at(98, 232, 40, 15),
}
# END overrides

# Panel glyphs (ideas/ui_design_concepts.md "Panel visuals"): one under each dial
patcher["glyph_strips"] = [
    {"y": 123.0, "glyphs": [("p_rivalry", "hard_lines", 11.5), ("p_adapt", "fade_tail", 57.5),
                           ("p_coupling", "agreement", 103.5)]},
    {"y": 199.0, "glyphs": [("p_noise", "grain_count", 11.5), ("p_balance", "a_to_b", 57.5),
                            ("rate", "speed_arrow", 103.5)]},
]

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "menus": ["seam_on", "seam_color"],
    "rows": [["p_rivalry", "p_adapt", "p_coupling"], ["p_noise", "p_balance", "rate"], [None, "p_soft", "cells"]],
    "buttons": ["reset"],
}
