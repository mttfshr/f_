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
    # Regrouped 2026-12-11 into the module families of ideas/territory_map.md section 4 (Matt: utility split from audio,
    # "this is now what the f_modules menu should look like"; G-menu).  The earlier placement history is in .specify/gates.md G-menu and git.
    # Patterns split 2026-12-22 (Matt): Solvers (state stepped from an equation), Cells (a rule per cell: automata, sandpile, tiles,
    # integer formulas), Patterns (drawn from a closed formula or table); Jam and Particles moved to Discrete Items.
    # PDE is gone: all its solvers sit in Solvers (fluid, lbm and ch moved there from ∇ Fields 2026-12-22, Matt).  Tensor Fields and Tensor Effects are one Tensor family.
    ("Solvers", [
        ("Branch", "branch", V),
        ("Cahn-Hilliard", "vf_ch", V),
        ("Complex Ginzburg-Landau", "cgl", V),
        ("Crack", "crack", V),
        ("FitzHugh-Nagumo", "fn", N),
        ("Fluid", "vf_fluid", V),
        ("Gray-Scott", "gs", V),
        ("Kuramoto-Sivashinsky", "ks", N),
        ("Lattice Boltzmann", "vf_lbm", V),
        ("Meander", "meander", N),
        ("Nematic", "nematic", T),
        ("Pendulum Field", "pendulum_field", N),
        ("Rayleigh-Taylor", "rt", V),
        ("Rivalry", "rivalry", N),
        ("Soap", "soap", V),
        ("Wave Field", "wave_field", V),
        ("Wilson-Cowan", "wc", N),
    ]),
    ("Cells", [
        ("Bitfield", "bitfield", N),
        ("Cell Grid", "ca", N),
        ("Rule Row", "rulerow", N),
        ("Sandpile", "sandpile", N),
        ("Substitution", "substitution", N),
    ]),
    ("Patterns", [
        ("Chladni", "chladni", V),
        ("Quasi", "quasi", V),
        ("Wavetable", "wavetable", N),
    ]),
    ("Discrete Items", [
        ("Grain", "grain", N),
        ("Jam", "jam", V),
        ("Masonry", "masonry", N),
        ("Particles", "particles", V),
        ("Seeds", "vf_seeds", V),
        ("Stipple", "stipple", N),
        ("Weave", "weave", N),
    ]),
    ("\u2207 Fields", [
        ("Faraday", "faraday", V),
        ("Fieldmap", "vf_fieldmap", V),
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
        ("Glow", "vf_glow", V),
        ("Potential", "vf_potential", V),
        ("Prism", "vf_prism", V),
        ("Resonate", "vf_resonate", V),
        ("Streak", "vf_streak", V),
        ("Warp", "vf_warp", V),
    ]),
    ("Tensor", [
        ("Tensormap", "tf_tensormap", T),
        ("Strain", "tf_strain", VT),
        ("Author", "tf_author", T),
        ("Tensor Blend", "tf_blend", T),
        ("Smooth", "tf_smooth", T),
        ("Sharpen", "tf_sharpen", T),
        ("Axis Flow", "tf_axisflow", VT),
        ("Aniso Blur", "tf_aniso_blur", T),
        ("Glyph", "tf_glyph", T),
        ("Hatch", "tf_hatch", T),
    ]),
    ("Space & Optics", [
        ("Convolve", "convolve", N),
        ("Droste", "droste", N),
        ("Lens", "lens", N),
        ("Mobius", "mobius", N),
        ("Ngon", "ngon", N),
        ("Phase Mag", "phasemag", N),
        ("Poincare", "poincare", N),
        ("Rain", "rain", V),
        ("SIRDS", "sirds", N),
        ("Slip", "slip", N),
        ("Stereo", "stereo", N),
        ("Timemap", "timemap", N),
    ]),
    ("Color / Tone", [
        ("Blend", "blend", N),
        ("Splitscreen", "splitscreen", N),
        ("Channel Grader", "channel_grader", N),
        ("Crossover", "crossover", N),
        ("Dynamics", "dynamics", N),
        ("Hue Processor", "hue_processor", N),
        ("Luma Processor", "luma_processor", N),
        ("Tone Curve", "tone_curve", N),
    ]),
    ("Print", [
        ("Engrave", "engrave", V),
        ("Erode", "vf_erode", N),
        ("Halftone", "halftone", N),
        ("Separate", "separate", N),
    ]),
    ("Adapters", [
        ("Singularities", "singularities", V),
        ("Split", "vf_split", V),
        ("Stamp", "vf_stamp", V),
    ]),
    ("Utility", [
        ("Brush", "brush", N),
        ("Firefly", "firefly", N),
        ("LFO", "lfo", N),
        ("Matrix 2", "util_matrix_2", N),
        ("Pendulum LFO", "pendulum_lfo", N),
        ("Profile", "util_profile", N),
        ("Tex Router", "texrouter", N),
        ("Vary", "util_vary", N),
    ]),
    ("Audio", [
        ("Attractor", "attractor", N),
        ("Decorrelate", "a_decorrelate", N),
        ("Purr", "a_purr", N),
        ("Ripple", "a_ripple", N),
        ("Stylus", "stylus", N),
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
    "f_menubar":       "the horizontal module menu (src/f_menubar/bar.py, build/generate_menubar.py)",
    "f_search":        "the module search, a separate bpatcher (2026-12-05); it loads f_addmod.js, not a menu entry",
    "f_cmap":          "Phase 1 built (codeboxes + patcher, 2026-10-27); menu placement, helpfile and reference doc are Phase 3",
}
