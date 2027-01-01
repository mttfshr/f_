"""
src/f_menubar/bar.py -- the data behind package/patchers/f_menubar.maxpat (the horizontal module menu).
Read by build/generate_menubar.py; edit this and regenerate:

    build/py.sh build/generate_menubar.py            # write the patcher and the script's data block
    build/py.sh build/generate_menubar.py --check    # exit 1 if either is stale or a check fails

Which modules exist and their names come from src/f_modules/menu.py; descriptions from the README
Patches table.  Spec: .specify/f_menubar/spec.md.

MENUS   [(menu, [(section, "module module ..."), ...]), ...]  -- every menu module exactly once.
        Sections starting with a nabla are cyan, "Ⓣ " amber.  Names are sorted within a section,
        except "Ⓣ " sections, which keep the order written here (pipeline order).
NAMES   {module: name shown in the bar, where it differs from the f_modules menu}
PORTS   {tag: "module ..."}  -- vecfield / tensor inlets and outlets, for the hover line.  Entered by hand
        from docs/f-reference/module-inventory.md; not checked against the patchers.
WORDS   {module: extra search words}
LAUNCH_ONLY  modules f_Launch lists and the bar does not.  f_Launch takes its tabs and sections from here too.
"""

MENUS = [
    ("Generate", [
        ("Growth", "branch cgl crack fn gs ks meander rt rivalry wc"),
        ("Waves & flows", "faraday pendulum_field soap wave_field"),
        ("Cells", "bitfield ca rulerow sandpile substitution"),
        ("Geometry", "chladni quasi wavetable masonry weave"),
        ("Marks", "grain jam particles vf_seeds stipple vf_stamp"),
    ]),
    ("Fields", [
        ("\u2207 Make", "vf_fieldmap vf_flow vf_lk vf_repulse vf_vortex vf_vortex_multi vf_lbm"),
        ("\u2207 Change", "vf_fluid vf_ch vf_vorticity vf_potential vf_split"),
        ("\u2207 Draw", "vf_advect caustic vf_chroma vf_glow vf_prism vf_resonate vf_streak vf_warp"),
        ("\u24c9 Make", "tf_tensormap tf_strain tf_author nematic"),
        ("\u24c9 Change", "tf_blend tf_smooth tf_sharpen tf_axisflow"),
        ("\u24c9 Draw", "tf_aniso_blur tf_glyph tf_hatch tf_tracer"),
    ]),
    ("Image", [
        ("Warp", "droste lens mobius ngon poincare rain sirds stereo"),
        ("Filter", "blur convolve phasemag crossover dynamics"),
        ("Time", "slip timemap"),
        ("Color", "channel_grader hue_processor luma_processor tone_curve"),
        ("Combine", "blend splitscreen"),
        ("Print", "engrave vf_erode halftone separate"),
    ]),
    ("Utility", [
        ("Control", "brush firefly lfo pendulum_lfo util_vary"),
        ("Routing & measure", "util_matrix_2 texrouter util_profile singularities"),
        ("Audio", "attractor a_decorrelate a_purr a_ripple stylus"),
    ]),
]

NAMES = {"cgl": "Ginzburg-Landau"}

PORTS = {
    "\u2207 out": "branch cgl crack gs vf_lbm rt wave_field chladni quasi faraday vf_fieldmap vf_flow vf_lk "
                  "vf_repulse vf_vortex vf_vortex_multi rain",
    "\u2207 in/out": "vf_ch vf_fluid soap vf_vorticity vf_advect vf_prism vf_stamp",
    "\u2207 in": "sandpile jam particles vf_seeds caustic vf_chroma vf_glow vf_potential vf_resonate vf_streak "
                 "vf_warp engrave vf_erode singularities vf_split",
    "\u24c9 out": "nematic tf_tensormap tf_author",
    "\u24c9 in/out": "tf_blend tf_smooth tf_sharpen",
    "\u24c9 in": "tf_aniso_blur tf_glyph tf_hatch tf_tracer stipple",
    "\u2207 in \u00b7 \u24c9 out": "tf_strain",
    "\u24c9 in \u00b7 \u2207 out": "tf_axisflow",
}

# README modules that are not in the bar, filed for f_Launch only: {(tab, section): "f_ module ..."}
LAUNCH_ONLY = {
    ("Generate", "Geometry"): "cmap",
    ("Utility", "Audio"): "chladni_audio",
    ("Utility", "Menus"): "menubar modules search",
}

# names under the pictures in f_Launch for the LAUNCH_ONLY modules
LAUNCH_NAMES = {"tf_tracer": "Tracer", "cmap": "Cmap", "chladni_audio": "Chladni Audio", "menubar": "Menu Bar", "modules": "Modules",
                "search": "Search"}

WORDS = {
    "cgl": "complex spirals", "stylus": "sound audio synth picture to sound sonify wavetable", "gs": "reaction diffusion", "fn": "reaction diffusion excitable waves",
    "ks": "chaos flame", "nematic": "liquid crystal", "vf_lbm": "fluid flow obstacle", "vf_fluid": "smoke ink",
    "meander": "differential growth curve", "ca": "life automata", "rulerow": "automata wolfram", "bitfield": "bytebeat glitch", "ngon": "kaleidoscope",
    "poincare": "hyperbolic tiling", "droste": "escher spiral zoom", "sirds": "stereogram magic eye",
    "timemap": "slit scan delay", "halftone": "dots dither print", "engrave": "hatching lines",
    "tf_hatch": "hatching strokes", "tf_tracer": "dots outlines beads", "vf_lk": "optical flow motion", "vf_glow": "bloom", "vf_streak": "motion blur",
    "vf_prism": "dispersion rainbow", "vf_warp": "displace distort", "lfo": "modulation oscillator",
    "masonry": "brick wall", "firefly": "clocks triggers rhythm", "weave": "stripes lines", "grain": "noise", "chladni": "sand plate",
}
