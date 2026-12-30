"""
src/f_demos/demos.py -- the data behind the Lessons tab of package/extras/f_Launch.maxpat and the site's /f/demos page.
Read by build/generate_launch.py and build/export_notebook.py; edit this and regenerate:

    build/py.sh build/generate_launch.py

COLUMNS  [column, ...]; a column is [(heading, intro, [(file, name, description, "module ..."), ...]), ...].
         The numbered headings are a path, read down the left column and then the right: each chapter uses the
         ones before it. The side trips and Examples can be opened in any order. The reader is assumed to know Vsynth; the
         intro says what the heading is about.
         A demo is package/examples/f_demo_<file>.maxpat and is listed only once that patch exists.
Plan and order of work: .specify/demos/list.md.
"""

COLUMNS = [
    [
        ("0. Orientation",
         "What f_ adds inside Vsynth, and how to read it.", [
            ("vsynth", "f_ and Vsynth", "Same render, cords and textures, plus new data types", "vf_vortex vf_warp"),
            ("types", "Signal types and notation", "The panel dots, channel encoding and names",
             "tf_tensormap tf_axisflow vf_warp"),
            ("crossed", "Mismatched inlet types", "What each type does in the wrong inlet",
             "vf_vortex vf_warp halftone tf_glyph tf_tensormap"),
        ]),
        ("1. Vecfields and displacement",
         "A vecfield stores a 2D vector per pixel, used to displace a picture.", [
            ("two_cords", "Displacement and vecfields", "Separate x and y maps, or one vecfield",
             "vf_warp vf_vortex"),
            ("vec_what", "Vecfield basics", "One field shown as color, arrows and warp",
             "vf_vortex vf_seeds vf_warp"),
            ("which_way", "Warp displacement direction", "Why the image moves opposite to the vectors", "vf_warp vf_seeds"),
            ("fields", "Vecfields from luminance", "Gradient and repulsion fields from a picture",
             "vf_fieldmap vf_repulse vf_warp vf_seeds"),
            ("one_field", "Three uses of one vecfield", "Warp, advection and caustics from one vortex",
             "vf_vortex vf_warp vf_advect caustic"),
        ]),
        ("2. Advection and fluids",
         "Feedback advection and fluid solvers that transport a picture.", [
            ("carry", "Advection by feedback", "Small offsets accumulate over frames",
             "vf_advect vf_warp vf_seeds lfo"),
            ("lasts", "Persistent flow with Fluid", "Velocity persists after forcing stops",
             "vf_fluid vf_vortex vf_advect"),
            ("stir", "Camera motion as fluid force", "Optical flow from a camera drives a fluid",
             "vf_lk vf_fluid vf_advect"),
            ("stamp", "Stamped dye and force", "One shape injects color and force",
             "vf_stamp vf_fluid vf_advect"),
            ("wake", "Flow past an obstacle", "Vortex shedding behind a solid shape",
             "vf_lbm vf_advect"),
            ("two_fluids", "Phase separation in flow", "Cahn-Hilliard fluids stirred by two vortices",
             "vf_vortex vf_fluid vf_ch vf_advect"),
        ]),
        ("3. Tensor fields",
         "An orientation per pixel, for strokes that follow edges.", [
            ("compare", "Vectors vs. orientations", "Why opposite edge gradients share one orientation",
             "vf_fieldmap tf_tensormap vf_seeds tf_glyph"),
            ("grain_read", "Edge orientation analysis", "Glyphs show local orientation and confidence",
             "tf_tensormap tf_glyph"),
            ("strokes", "Hatching along edges", "Strokes follow edge orientation",
             "tf_tensormap tf_hatch"),
            ("draw_lines", "Authored tensor fields", "Blending an authored field with a measured one",
             "tf_tensormap tf_author tf_blend tf_hatch"),
            ("along", "Advection along orientations", "Axisflow converts orientations to vectors",
             "tf_tensormap tf_axisflow vf_seeds vf_advect"),
        ]),
        ("4. Rule-based systems",
         "A rule makes the pattern; a signal or picture steers it.", [
            ("ca_mod", "Automata as modulation", "Rule Row history displaces one picture and masks another",
             "rulerow"),
            ("ca_field", "Grid automata and fields", "A picture biases Ising cells; they switch two pictures",
             "ca"),
            ("gs_map", "Reaction-diffusion maps", "A picture sets feed and kill; the slope warps a grid",
             "gs vf_warp"),
            ("tree", "Growth guided by light", "Branches follow moving light and carry color along",
             "branch vf_advect"),
            ("crack_force", "Cracks as a force field", "Cracks push and drag a picture and flash as they open",
             "crack vf_warp vf_advect"),
        ]),
    ],
    [
        ("5. Modulation",
         "One moving source drives several things.", [
            ("shared_mod", "Shared modulation sources", "One slow signal moves all three stages of a feedback chain",
             "vf_advect vf_vortex ngon"),
            ("chaos_mod", "Chaotic modulation", "A double pendulum's four values drive zoom, warp and color",
             "pendulum_lfo quasi vf_warp hue_processor"),
            ("osc_trig", "Coupled-oscillator triggers", "Eight clocks strike a wave field and restart two systems",
             "firefly wave_field gs branch vf_warp"),
            ("sim_source", "Simulations as sources", "A wave field's height shades a picture, its slope bends it",
             "wave_field vf_warp blend"),
            ("autonomous", "Autonomous patches", "A chain from chapters 1 to 4, run by clocks and a pendulum",
             "firefly pendulum_lfo gs vf_vortex vf_advect tf_tensormap tf_hatch"),
        ]),
        ("6. Coordinate transforms",
         "Change where each pixel samples.", [
            ("uv_what", "UV coordinates and polar", "Where each pixel samples, and reading that as polar", "droste"),
            ("zoom", "Recursive and conformal maps", "A spiral and a tiling, bent before or after they repeat",
             "droste poincare mobius"),
            ("lens", "Lens and dome projection", "Fold with mirrors, bend with a lens, project on a sphere",
             "channel_grader ngon lens stereo"),
        ]),
        ("7. Image processing",
         "Separate, delay, mix and print color and detail.", [
            ("selective", "Selective color and tone", "Select by brightness, then by hue, then by tone",
             "hue_processor luma_processor tone_curve"),
            ("bands", "Frequency-band processing", "Screen the broad shapes and keep the fine detail sharp",
             "crossover halftone blend"),
            ("echoes", "Per-pixel time delay", "A second picture chooses how old each pixel is", "fn timemap"),
            ("sync", "Scanline displacement", "Slide the rows, then light the ones that moved", "slip blend"),
            ("route", "Routing and compositing", "Switch four pictures, then wedge and blend them",
             "texrouter splitscreen blend"),
            ("transplant", "Convolution and phase swap", "Stamp a shape on every dot; swap two pictures' phase",
             "convolve phasemag"),
            ("press", "Color separation and print", "Split into three inks, screen them, engrave one", "separate halftone engrave"),
        ]),
        ("8. Sound",
         "Pictures and circuits you can hear.", [
            ("stylus", "Image as waveform", "Repeats in a picture set the harmonics of its sound", "stylus ngon"),
            ("attractor", "Chaotic circuits as audio", "A circuit makes sound and figure; a picture pushes it", "attractor"),
            ("sand", "Chladni figures", "One note, heard as a tone and seen as sand", "chladni particles"),
        ]),
        ("Examples",
         "Patches to open and take apart, in any order.", [
            ("dish", "Faraday waves and caustics", "Waves on a liquid focus light into a lattice", "faraday caustic"),
            ("pendulums", "Pendulum field", "A double pendulum at every pixel delays a picture", "pendulum_field timemap"),
            ("rain", "Rain on glass", "Simulated drops refract the picture behind them", "rain vf_warp"),
            ("woven", "Pattern and texture modules", "Masonry, Weave, Grain and Stipple",
             "masonry vf_flow vf_warp weave vf_potential vf_vortex_multi grain stipple"),
            ("crowd", "Jammed particle marks", "A particle simulation, with a mark on each disc", "vf_vortex jam vf_seeds"),
            ("whirls", "Streamline dot styles", "Three ways to draw dots along a vecfield",
             "vf_vortex_multi vf_streak vf_resonate vf_vorticity vf_advect"),
            ("brush", "Custom brush strokes", "Hatch strokes stamped with a brush picture", "brush tf_tensormap tf_hatch"),
            ("stretch", "Strain visualization", "Stretch, spread and spin of a vecfield",
             "vf_vortex_multi tf_strain tf_hatch tf_tensormap tf_axisflow vf_advect"),
            ("brushwork", "Nematic-driven strokes", "A simulated nematic field steers brush strokes",
             "nematic tf_hatch singularities"),
            ("settle", "Tensor-guided filtering", "Smooth or sharpen a tensor field, or blur along it",
             "tf_tensormap tf_glyph tf_smooth tf_sharpen tf_aniso_blur"),
            ("soap", "Soap film simulation", "A draining film whose flow moves a picture", "soap vf_warp vf_advect"),
        ]),
    ],
]
