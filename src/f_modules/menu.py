"""
src/f_modules/menu.py -- the data behind package/patchers/f_modules.maxpat (the module menu) and the
SIZES table in package/javascript/f_addmod.js.  Read by build/generate_menu.py; never hand-edit either
generated file, edit this and regenerate:

    build/py.sh build/generate_menu.py            # write both
    build/py.sh build/generate_menu.py --check    # exit 1 if either is stale or a check fails

(build_cleanup T020/T021, 2026-10-05.  Replaces tools/rebuild_modules_menu.py and
tools/append_nabla_menu.py, which hard-coded this table and edited the patcher in place.)

MARKS  {kind: category prefix}
    The type marks.  Module names carry no mark (since 2026-11-24 the colored dots in the tie bars show
    the kind).  A category whose label starts with a mark (a nabla, or "Tensor") is colored by it and holds
    only modules that carry that kind.

CATEGORIES  [(label, [(display, module, kinds), ...]), ...]
    In menu order.  `module` is the name without the f_ prefix (the file is f_<module>.maxpat).
    `kinds` is a tuple of mark kinds the module takes or produces: V (an f_vecfield), T (an f_tensor,
    see docs/f-reference/f_tensor_type.md), VT (both: f_tf_axisflow reads a tensor and writes a
    vecfield), or N (neither).  The category labels and their membership must match the README
    Patches table (the same table build/generate_launch.py reads), in the same order.  The module
    order WITHIN a category is alphabetical by display name (Tensor Fields runs in pipeline order: map, smooth, sharpen);
    the README table is alphabetical by patch name.  Regrouped 2026-10-22 (.specify/f_modules_menu/).

SIZE_OVERRIDES  {module: ([w, h], reason)}
    f_addmod.js inserts a module as a bpatcher of this size.  The size is the module's presentation
    panel rect, rounded to whole pixels, unless listed here: these are modules whose content extends
    past their panel.  An override equal to the panel size is a stale override and fails the check.

NOT_IN_MENU  {module: reason}
    Every shipped patcher must be in a category or here, so a new module cannot be forgotten.
"""

MARKS = {"vec": "\u2207", "tensor": "Tensor"}

# Suffix appended to a module's menu text for each kind it carries, vecfield first ("Axis Flow \u2207 \u24C9").
# Emoji circles (2026-11-24) made the live.menu stop rendering names in Max, so these are plain Unicode
# symbols; a live.menu item can't take a color.  \u24C9 (circled T) tried 2026-11-24, not yet seen in Max.
DOT_GLYPHS = {"vec": " \u2207", "tensor": " \u24C9"}

N = ()
V = ("vec",)
T = ("tensor",)
VT = ("vec", "tensor")

CATEGORIES = [
    ("Patterns", [
        ("Chladni", "chladni", V),
        ("Grain", "grain", N),
        ("LFO", "lfo", N),
        ("Masonry", "masonry", N),
        ("Ngon", "ngon", N),
        ("Quasi", "quasi", V),
        ("Seeds", "vf_seeds", V),
        ("Stipple", "stipple", N),
        ("Wavetable", "wavetable", N),  # placed by Claude 2026-11-25 (T033, G20: Patterns beside LFO, a generator); G-menu is Matt's to move
        ("Weave", "weave", N),          # no vecfield input since 2026-11-01 (inlet retired, signal_type removed)
    ]),
    # PDE: generators and fields whose state is the solution of a PDE.  Created 2026-11-27 on Matt's go
    # (ideas/visualpde_survey.md): holds f_ks and f_wc (from Patterns), f_cgl (placed in Patterns the same day),
    # f_vf_ch and f_wave_field (from ∇ Fields).  f_nematic moved in from Patterns the same day (Matt), and f_vf_fluid and f_vf_lbm (fluid solvers; Matt 2026-11-27).
    ("PDE", [
        ("Cahn-Hilliard", "vf_ch", V),
        ("Complex Ginzburg-Landau", "cgl", V),
        ("Fluid", "vf_fluid", V),
        ("Kuramoto-Sivashinsky", "ks", N),
        ("Lattice Boltzmann", "vf_lbm", V),
        ("Nematic", "nematic", T),
        ("Wave Field", "wave_field", V),
        ("Wilson-Cowan", "wc", N),
    ]),
    ("Space & Optics", [
        ("Droste", "droste", N),
        ("Lens", "lens", N),
        ("Mobius", "mobius", N),
        ("Poincare", "poincare", N),
        ("SIRDS", "sirds", N),
        ("Stereo", "stereo", N),
        ("Convolve", "convolve", N),       # placed by Claude 2026-12-09 (T031, provisional, spec G12): a texture processor beside Timemap; G-menu is Matt's to move
        ("Phase Mag", "phasemag", N),      # placed by Claude 2026-12-10 (T033, provisional, spec G11): beside Convolve; G-menu is Matt's to move
        ("Timemap", "timemap", N),        # placed by Claude 2026-12-06 (provisional, G-menu is Matt's to move): a processor that resamples the picture, across time
    ]),
    ("Color / Tone", [
        ("Blend", "blend", N),             # placed by Claude 2026-12-10 (spec G14, a two-texture mixer beside Crossover); G-menu is Matt's to move
        ("Channel Grader", "channel_grader", N),
        ("Crossover", "crossover", N),     # placed by Claude 2026-11-25 (T033, G18: a texture processor beside Dynamics); G-menu is Matt's to move
        ("Dynamics", "dynamics", N),       # placed by Claude 2026-11-25 (T033, G9: a temporal texture processor, like Smooth); G-menu is Matt's to move
        ("Erode", "vf_erode", N),          # placed by Claude 2026-11-10 next to Separate (print-styles); G-menu is Matt's to move
        ("Halftone", "halftone", N),       # placed by Claude 2026-11-14 (T040) next to Separate and Erode (print-styles); G-menu is Matt's to move
        ("Hue Processor", "hue_processor", N),
        ("Luma Processor", "luma_processor", N),
        ("Separate", "separate", N),       # placed by Claude 2026-11-08 (T040, T011 preliminary); G-menu is Matt's to move
        ("Tone Curve", "tone_curve", N),
    ]),
    ("\u2207 Fields", [
        ("Flow", "vf_flow", V),
        ("Lucas Kanade", "vf_lk", V),
        ("Repulse", "vf_repulse", V),
        ("Vortex", "vf_vortex", V),
        ("Vortex Multi", "vf_vortex_multi", V),
        ("Vorticity", "vf_vorticity", V),
    ]),
    ("\u2207 Effects", [
        ("Advect", "vf_advect", V),
        ("Caustic", "caustic", V),
        ("Chroma", "vf_chroma", V),
        ("Engrave", "engrave", V),         # placed on Matt's word 2026-12-09: it takes a vecfield on inlet 1 and steers its lines by it
        ("Glow", "vf_glow", V),
        ("Particles", "particles", V),   # placed by Claude 2026-11-29 (spec D9 held by G-menu): takes a field and composites with a source, like Caustic; Matt moves it
        ("Prism", "vf_prism", V),
        ("Resonate", "vf_resonate", V),    # placed by Claude 2026-11-25 (T033); G-menu is Matt's to move
        ("Streak", "vf_streak", V),
        ("Warp", "vf_warp", V),
    ]),
    ("Tensor Fields", [
        ("Tensormap", "tf_tensormap", T),
        ("Smooth", "tf_smooth", T),
        ("Sharpen", "tf_sharpen", T),
    ]),
    ("Tensor Effects", [
        ("Aniso Blur", "tf_aniso_blur", T),
        ("Glyph", "tf_glyph", T),
        ("Hatch", "tf_hatch", T),
    ]),
    ("Adapters", [
        ("Axis Flow", "tf_axisflow", VT),
        ("Fieldmap", "vf_fieldmap", V),
        ("Potential", "vf_potential", V),
        ("Singularities", "singularities", V),  # placed by Claude 2026-11-29 as "Cores" (T040, D9), renamed 2026-12-05: reads a vecfield, outputs marks, like Stamp; G-menu is Matt's to move
        ("Split", "vf_split", V),
        ("Stamp", "vf_stamp", V),          # placed by Claude 2026-11-06 on Matt's "complete phase 3"; G8 / G-menu are his to move
    ]),
    ("Routing / Mod", [
        ("Matrix 2", "util_matrix_2", N),
        ("Profile", "util_profile", N),
        ("Vary", "util_vary", N),
        ("Tex Router", "texrouter", N),
    ]),
    ("Audio", [
        ("Decorrelate", "a_decorrelate", N),   # placed by Claude 2026-11-16 (audio archetype Phase D, G-audio decision of Matt's); G-menu is Matt's to move
        ("Purr", "a_purr", N),
        ("Ripple", "a_ripple", N),
    ]),
]

# Recipes: a tenth dropdown that places a row of modules, left to right in signal order (nothing is wired;
# build/generate_menu.py, addrecipe in package/javascript/f_addmod.js).  (display, [modules]); every module
# must be one of the menu modules above and a recipe needs at least two.  Most come from the module sets in
# package/examples/f_demo_*.maxpat (ordered along the signal path from docs/f-reference/module-inventory.md);
# "Tensor Advect" is not from a demo.  Added 2026-10-22; prune or reorder freely.
# Switched off 2026-11-22 (Matt: remove the Recipes section for now, revisit soon). The list is kept below as
# _RECIPES_PARKED; set RECIPES = _RECIPES_PARKED to bring the dropdown back (no other change is needed here).
RECIPES = []

_RECIPES_PARKED = [
    ("Fieldmap Seeds", ["vf_fieldmap", "vf_seeds"]),                              # f_demo_seeds
    ("Fieldmap Streak", ["vf_fieldmap", "vf_streak"]),                            # f_demo_streak
    ("Fluid Caustic", ["ngon", "vf_fieldmap", "vf_fluid", "caustic"]),            # f_demo_caustic2
    ("Chladni Glow", ["chladni", "vf_fieldmap", "vf_glow"]),                      # f_demo_chladni
    ("Grain Warp", ["grain", "vf_fieldmap", "vf_warp"]),                          # f_demo_warp
    ("Masonry Repulse", ["masonry", "vf_repulse", "vf_advect"]),                  # f_demo_repulse
    ("Motion Prism", ["masonry", "vf_lk", "vf_prism"]),                 # f_demo_prism-masonry
    ("Ngon Flow", ["ngon", "vf_flow", "vf_advect"]),                              # f_demo_ngon
    ("Repulse Caustic", ["vf_repulse", "caustic", "lens"]),                       # f_demo_lens
    ("SIRDS", ["grain", "sirds", "stereo"]),                                      # f_demo_sirds
    ("Tensor Advect", ["tf_tensormap", "tf_axisflow", "vf_advect"]),              # no demo
    ("Vorticity Fluid", ["vf_fieldmap", "vf_fluid", "vf_vorticity"]),             # f_demo_vorticity
]

SIZE_OVERRIDES = {
    "chladni":         ([299, 234], "its dials and plate view extend past the 227 x 164 panel"),
    "vf_vortex_multi": ([191, 284], "one pixel wider and taller than its 190 x 283 panel, as shipped"),
    "vf_seeds":        ([190, 205], "its bottom dials sit below the 160 px panel (HANDOFF, small items)"),
}

NOT_IN_MENU = {
    "f_modules":       "the menu itself",
    "f_chladni_audio": "audio companion of f_chladni, not a Vsynth bpatcher (README marks it)",
    "f_search":        "the module search, a separate bpatcher (2026-12-05); it loads f_addmod.js, not a menu entry",
    "f_cmap":          "Phase 1 built (codeboxes + patcher, 2026-10-27); menu placement, helpfile and reference doc are Phase 3",
}
