"""
f_convolve -- definition.py

Convolution of a texture with an impulse-response (IR) texture ("visual reverb"): every bright feature of the
source becomes a copy of the IR. Done by multiplying spectra on the repo's 256 x 256 GPU DFT, so the result is soft
by design (spec G3) and suits bold kernels (star, ring, disc, a living field) on sparse sources.
Spec, plan, tasks: .specify/f_convolve/. Mirror: tests/modules/convolve/convolve_mirror.py (Phase 0, 12/12).

Chain (a pure forward chain, no feedback, no frame delay; FR-006), every stage but `out` at a fixed 256 x 256 float32:

    source -> smin -> sfx -> sfy -\
                                   mul -> iy -> ix -> out (render size; also reads the source for mix and bypass)
    IR     -> imin -> ifx -> ify -/

  smin / imin   minify to the grid (source RGB; IR luma), Wrap fills the grid, Pad puts the half-size picture in the middle
  sfx sfy ifx ify   forward DFT pairs (the same fx / fy codeboxes; the IR transform is its own pair in v1, spec G8)
  mul           spectrum multiply, IR centered by (-1)^(kx + ky), normalized by its DC bin, delta if no IR connected
  iy ix         inverse DFT; ix keeps Re u, Im u, Re v (the R + iG / B packing)
  out           magnify to render size, gain, mix_pct against the dry source, clamp 0..1, bypass_gate

All pix `@adapt 0 @type float32`; only `out` follows the render size (`render_dim`). Bypass is the codebox Param
`bypass_gate` on `out` (the source on the outlet; the transform stages keep running, as f_vf_fluid's do).
Port numbers are 0-indexed: inlet 0 source, inlet 1 impulse response.

The Param is `edge_mode` (not `edge`) and the IR switch `ir_normalize`; the panel labels are Edge and Normalize.
`mix_pct` answers to `mix` on the control inlet (route_name), as in f_vf_advect.
"""
_G = "@adapt 0 @dim 256 256 @type float32"


def _stage(sid, gen, n_in, primary=False, attrs=_G):
    return {"id": sid, "name": f"#0_convolve_{sid}", "gen": gen, "n_inlets": n_in, "n_outlets": 1,
            "pix_attrs": attrs, "primary": primary}


patcher = {
    "name":      "f_convolve",
    "prefix":    "convolve",
    "title":     "Convolve",
    "archetype": "processor",

    "bypass_mode":   "param",
    "bypass_target": ["out"],

    "presentation_width":  150,
    "presentation_height": 120,

    "outlets": [{"comment": "texture out",
                 "hint": "The source convolved with the impulse response, soft (256 x 256 grid). Bypass: the source"}],

    "params": [
        {"name": "gain", "type": "float", "widget": "numbox", "min": 0.0, "max": 32.0, "default": 1.0, "exponent": 2.0,
         "label": "Gain", "pix_target": "out",
         "hint": "Linear multiplier on the convolved picture before the mix. A normalized IR on a sparse source peaks at "
                 "only a few percent of the source, so bold results often need 8 to 30"},
        {"name": "mix_pct", "route_name": "mix", "type": "float", "widget": "numbox", "min": 0.0, "max": 100.0,
         "default": 100.0, "label": "Mix", "pix_target": "out",
         "hint": "Dry / wet in percent: 0 is the source, 100 the convolved picture"},
        {"name": "edge_mode", "type": "menu", "options": ["Wrap", "Pad"], "default": 0, "label": "Edge",
         "pix_target": ["smin", "imin", "out"], "pix_shared_attrui": True,
         "hint": "Wrap: the frame is a torus, so a feature at the right edge leaks onto the left. Pad: picture and IR "
                 "are halved into the middle of the grid, so nothing wraps, at half the resolution"},
        {"name": "ir_normalize", "type": "header_toggle", "min": 0.0, "max": 1.0, "default": 1.0, "header_label": "Normalize",
         "pix_target": "mul",
         "hint": "On: the IR is divided by its sum so the picture keeps its brightness (a zero or negative sum counts "
                 "as no IR). Off: a raw IR brightens or darkens the picture by its sum"},
        {"name": "bypass", "type": "bypass"},

        # Driven by vs_inState (1 = IR inlet connected) and by the bypass jsui
        {"name": "src_ir", "type": "internal"},
        {"name": "bypass_gate", "type": "internal"},
    ],

    "inlet_comment": "source texture / control",
    "inlet_fanout": {"texture": [["smin", 1], ["out", 1]]},
    "draw_triggers": ["smin", "imin", "out"],
    "render_dim": {"size_stages": ["out"]},

    "mod_inlets": [
        {"type": "texture", "label": "impulse response texture (luma; none = no change)", "vs_instate": True,
         "state_param": "src_ir", "fanout": [["imin", 1]], "state_nodes": ["mul"]},
    ],

    "pix_chain": [
        _stage("smin", "codebox_min_src.gen", 2),
        _stage("sfx", "codebox_dft_fx.gen", 1),
        _stage("sfy", "codebox_dft_fy.gen", 1),
        _stage("imin", "codebox_min_ir.gen", 2),
        _stage("ifx", "codebox_dft_fx.gen", 1),
        _stage("ify", "codebox_dft_fy.gen", 1),
        _stage("mul", "codebox_mul.gen", 2),
        _stage("iy", "codebox_dft_iy.gen", 1),
        _stage("ix", "codebox_dft_ix.gen", 1),
        _stage("out", "codebox_out.gen", 3, primary=True),
    ],
    "pix_wires": [
        ["smin", 0, "sfx", 0], ["sfx", 0, "sfy", 0], ["sfy", 0, "mul", 0],
        ["imin", 0, "ifx", 0], ["ifx", 0, "ify", 0], ["ify", 0, "mul", 1],
        ["mul", 0, "iy", 0], ["iy", 0, "ix", 0], ["ix", 0, "out", 2],
    ],
}

# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {}
# END overrides

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "menus": ["edge_mode"],
    "rows": [],
    "glyphs": {"gain": "gain_bar", "mix_pct": "a_to_b"},
}
