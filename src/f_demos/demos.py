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
        ("4. Patterns that grow",
         "Simple rules that build shapes by themselves.", [
            ("patterns", "Patterns that grow", "Four local rules build shapes from noise", "cgl ks gs wc"),
            ("one_byte", "One byte, one world", "One number sets the whole pattern of a rule",
             "rulerow substitution bitfield"),
            ("avalanche", "Avalanches and fire", "Small local rules, large events", "sandpile vf_vortex ca"),
            ("tree", "A tree seeks light", "Branches grow toward the bright spots", "branch vf_glow vf_warp"),
            ("meander", "A line that fills the light", "It grows where it is bright and never crosses",
             "meander blend"),
            ("cracks", "Cracking paint", "Cracks push the picture and glow as they open", "crack vf_warp vf_glow"),
        ]),
    ],
    [
        ("5. Waves and rhythm",
         "Ripples, swings and pulses that can drive other things.", [
            ("waves", "Waves and rivals", "Ripples bend stripes, then two pictures compete",
             "wave_field wavetable rivalry"),
            ("dish", "Shaken dish", "Pitch changes a lattice of focused light", "faraday caustic"),
            ("sand", "Singing plate", "Sand gathers into figures as the note changes", "chladni particles"),
            ("pendulums", "Order into chaos", "Thousands of pendulums drift into chaos", "pendulum_field timemap"),
            ("firefly", "Clocks that find a rhythm", "Eight clocks nudge each other and drop ripples",
             "firefly wave_field"),
            ("modulate", "One pendulum, many knobs", "A chaotic pendulum plays several controls",
             "pendulum_lfo quasi vf_warp hue_processor util_matrix_2 util_vary"),
        ]),
        ("Side trip: Bend space",
         "Spirals, tilings, lenses and globes.", [
            ("uv_what", "What is UV space?", "Where each pixel looks, and what polar does to it", "droste"),
            ("zoom", "Endless zoom", "Spiral recursion and a hyperbolic tiling", "droste poincare mobius"),
            ("lens", "Lens and dome", "Grade, mirror, bend, then wrap onto a globe",
             "channel_grader ngon lens stereo"),
            ("hidden", "Hidden depth", "A stereogram with shapes moving inside", "sirds"),
        ]),
        ("Side trip: Picture tools",
         "Color, detail, delay, mixing and print.", [
            ("selective", "Pick one color", "Change one hue or tone and hold the rest",
             "hue_processor luma_processor tone_curve"),
            ("bands", "Coarse and fine", "Treat big shapes and texture separately", "crossover halftone"),
            ("dynamics", "Compressor for light", "Audio dynamics on pixels: trails and cut-outs", "dynamics"),
            ("echoes", "Motion echoes", "Waves decide how old each part of the picture is", "fn timemap"),
            ("sync", "Losing sync", "Rows slide, roll and recover like a bad signal", "slip util_profile"),
            ("route", "Cut, route and combine", "Four pictures switched, cut into wedges, blended",
             "texrouter splitscreen blend"),
            ("transplant", "Frequency transplant", "One picture borrows another's shapes or grain",
             "convolve phasemag"),
            ("press", "Three-ink press", "A picture splits into inks and prints", "separate halftone engrave"),
        ]),
        ("Side trip: Sound",
         "Pictures and circuits you can hear.", [
            ("stylus", "Play a picture", "A circle through a moving picture is the sound", "stylus lfo"),
            ("attractor", "Hear and see chaos", "One dial from a steady tone to chaos", "attractor lfo"),
            ("hear", "Hear it", "A purr and test tones; starts silent",
             "a_purr a_ripple a_decorrelate chladni_audio"),
        ]),
        ("Examples",
         "Patches to open and take apart, in any order.", [
            ("rain", "Rain on glass", "Drops run and bend the picture behind", "rain vf_warp"),
            ("woven", "Laid and woven", "Bricks, threads, grain and dots",
             "masonry vf_flow vf_warp weave vf_potential vf_vortex_multi grain stipple"),
            ("crowd", "Crowded marks", "Discs jam and slip, each carrying a mark", "vf_vortex jam vf_seeds"),
            ("whirls", "Streaks and echoes", "Three ways to draw dots along three whirls",
             "vf_vortex_multi vf_streak vf_resonate vf_vorticity vf_advect"),
            ("tensor_what", "What is a tensor field?", "A line with no head at every pixel",
             "tf_author tf_glyph tf_hatch"),
            ("brush", "Strokes with any brush", "A picture stamps every stroke", "brush tf_tensormap tf_hatch"),
            ("stretch", "Where flow stretches", "Strokes show where swirls pull a fluid apart",
             "vf_vortex_multi tf_strain tf_hatch tf_tensormap tf_axisflow vf_advect"),
            ("brushwork", "Living brushwork", "Swimming defects drag the strokes around",
             "nematic tf_hatch singularities"),
            ("settle", "Settling the grain", "Smooth, sharpen or blur along a picture's lines",
             "tf_tensormap tf_glyph tf_smooth tf_sharpen tf_aniso_blur"),
            ("soap", "Soap film", "A draining film to pop and shove", "soap vf_warp vf_advect"),
            ("two_fluids", "Fluids that won't mix", "Two fluids curl together and never blend",
             "vf_vortex vf_fluid vf_ch vf_advect"),
            ("plumes", "Fingers and plumes", "Heavy sinks through light, carrying color", "rt"),
            ("ink", "Wet ink", "Three pens paint on wet paper and the ink bleeds", "vf_erode vf_vortex"),
        ]),
    ],
]
