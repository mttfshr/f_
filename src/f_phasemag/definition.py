"""
f_phasemag -- definition.py

Phase and magnitude swap between two textures: the magnitude of A (inlet 0) with the phase of B (inlet 1), per bin of the
repo's 256 x 256 GPU DFT. On a structured B the output reads as B's layout with A's grain (S1, overview.md; the swap reads
as the phase donor). Luma only in v1; the result is one gray image (spec G5).
Spec, plan, tasks: .specify/stable/f_phasemag/. Mirror: tests/modules/phasemag/phasemag_mirror.py (module(); 12/12, 2026-12-10).

Chain (a pure forward chain, no feedback, no frame delay; FR-006), every stage but `out` at a fixed 256 x 256 float32:

    A -> min -> fx -> fy -> swap -> iy -> ix -> out (render size; also reads A for mix and bypass)
    B -/

  min    minify both donors to the grid as luma, optional Hann window, pack vec(A, 0, B, 0); B unconnected = A
  fx fy  one forward pair transforms both donors (field u = A, field v = B)
  swap   per-bin magnitude and phase mix, no atan2; hybrid_pct; DC zeroed in Mid-gray
  iy ix  inverse DFT; ix keeps Re u only
  out    magnify to render size, gain, out_range base, mix_pct against the dry A, clamp 0..1, bypass_gate

All pix `@adapt 0 @type float32`; only `out` follows the render size (`render_dim`). Bypass is the codebox Param
`bypass_gate` on `out` (A on the outlet; the transform stages keep running, as f_convolve's do).
Port numbers are 0-indexed: inlet 0 A (magnitude donor), inlet 1 B (phase donor).

Param names: window and out_range are menus (Off / Hann; Mid-gray / Keep mean), hybrid_pct 0 to 100 (0 = pure swap).
`mix_pct` answers to `mix` on the control inlet (route_name), as in f_convolve.
"""
_G = "@adapt 0 @dim 256 256 @type float32"


def _stage(sid, gen, n_in, primary=False, attrs=_G):
    return {"id": sid, "name": f"#0_phasemag_{sid}", "gen": gen, "n_inlets": n_in, "n_outlets": 1,
            "pix_attrs": attrs, "primary": primary}


patcher = {
    "name":      "f_phasemag",
    "prefix":    "phasemag",
    "title":     "Phase Mag",
    "archetype": "processor",

    "bypass_mode":   "param",
    "bypass_target": ["out"],

    "presentation_width":  191,
    "presentation_height": 150,

    "outlets": [{"comment": "texture out",
                 "hint": "A's magnitude with B's phase, gray (256 x 256 grid, soft). Bypass: A"}],

    "params": [
        {"name": "hybrid_pct", "type": "float",  "min": 0.0, "max": 100.0, "default": 0.0,
         "label": "Hybrid", "pix_target": "swap",
         "hint": "0 is the pure swap: A's magnitude with B's phase. Toward 100 the magnitude moves from A to B while the "
                 "phase moves from B to A; 100 is the reverse swap (B's magnitude with A's phase)"},
        {"name": "window", "type": "menu", "options": ["Off", "Hann"], "default": 0, "label": "Window",
         "pix_target": "min",
         "hint": "Off: the sharper result, with a seam at the frame edge. Hann: both donors fade toward the edges "
                 "before the transform, which is smoother with less ringing, and darker toward the edges"},
        {"name": "out_range", "type": "menu", "options": ["Mid-gray", "Keep mean"], "default": 0, "label": "Range",
         "pix_target": ["swap", "out"], "pix_shared_attrui": True,
         "hint": "Mid-gray: the result's mean is removed and it is centered on gray. Keep mean: the level follows A "
                 "(a Hann window makes this dark)"},
        {"name": "gain", "type": "float", "widget": "numbox", "min": 0.0, "max": 32.0, "default": 1.0, "exponent": 2.0,
         "label": "Gain", "pix_target": "out",
         "hint": "Contrast of the signed result about its center before the mix; the result is clamped to 0..1"},
        {"name": "mix_pct", "route_name": "mix", "type": "float", "widget": "numbox", "min": 0.0, "max": 100.0,
         "default": 100.0, "label": "Mix", "pix_target": "out",
         "hint": "Dry / wet in percent: 0 is A, 100 the swapped picture"},
        {"name": "bypass", "type": "bypass"},

        # Driven by vs_inState (1 = inlet 1 connected) and by the bypass jsui
        {"name": "src_b", "type": "internal"},
        {"name": "bypass_gate", "type": "internal"},
    ],

    "inlet_comment": "A: magnitude donor texture / control",
    "inlet_fanout": {"texture": [["min", 1], ["out", 1]]},
    "draw_triggers": ["min", "out"],
    "render_dim": {"size_stages": ["out"]},

    "mod_inlets": [
        {"type": "texture", "label": "B: phase donor texture (none = A)", "vs_instate": True,
         "state_param": "src_b", "fanout": [["min", 2]], "state_nodes": ["min"]},
    ],

    "pix_chain": [
        _stage("min", "codebox_min.gen", 3),
        _stage("fx", "codebox_dft_fx.gen", 1),
        _stage("fy", "codebox_dft_fy.gen", 1),
        _stage("swap", "codebox_swap.gen", 1),
        _stage("iy", "codebox_dft_iy.gen", 1),
        _stage("ix", "codebox_dft_ix.gen", 1),
        _stage("out", "codebox_out.gen", 3, primary=True),
    ],
    "pix_wires": [
        ["min", 0, "fx", 0], ["fx", 0, "fy", 0], ["fy", 0, "swap", 0],
        ["swap", 0, "iy", 0], ["iy", 0, "ix", 0], ["ix", 0, "out", 2],
    ],
}

# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {}
# END overrides

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "menus": ["window", "out_range"],
    "cols": 3,
    "rows": [["hybrid_pct"]],
    "glyphs": {"hybrid_pct": "a_to_b", "gain": "gain_bar", "mix_pct": "a_to_b"},
}
