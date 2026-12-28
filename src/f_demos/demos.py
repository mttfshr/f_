"""
src/f_demos/demos.py -- the data behind the Demos tab of package/extras/f_Launch.maxpat.
Read by build/generate_launch.py; edit this and regenerate:

    build/py.sh build/generate_launch.py

COLUMNS  [column, ...]; a column is [(heading, [(file, name, description, "module ..."), ...]), ...].
         A demo is package/examples/f_demo_<file>.maxpat and is listed only once that patch exists.
Plan and order of work: .specify/demos/list.md.
"""

COLUMNS = [
    [
        ("Start here", [
            ("uv_what", "What is UV space?", "Where each pixel looks, and what polar does to it",
             "droste"),
            ("vec_what", "What is a vecfield?", "An arrow at every pixel, seen three ways",
             "vf_vortex vf_seeds vf_warp"),
            ("one_field", "What a vecfield can do", "One swirl bends, smears and focuses a picture",
             "vf_vortex vf_warp vf_advect caustic"),
            ("tensor_what", "What is a tensor field?", "A line with no head at every pixel",
             "tf_author tf_glyph tf_hatch"),
            ("strokes", "What a tensor field can do", "Brush lines follow edges in a moving picture",
             "tf_tensormap tf_author tf_blend tf_hatch"),
            ("compare", "Texture, vecfield, tensor", "One soft bar read three ways",
             "vf_fieldmap tf_tensormap vf_seeds tf_glyph"),
            ("crossed", "Crossed wires", "What a field does in the wrong inlet",
             "vf_vortex vf_warp halftone tf_glyph tf_tensormap"),
        ]),
        ("Flow", [
            ("stir", "Stir with your hands", "Camera movement leaves swirls that keep going",
             "vf_lk vf_fluid vf_advect"),
            ("wake", "Around an obstacle", "Swirls peel off behind a disc in a steady wind", "vf_lbm vf_advect vf_warp"),
            ("two_fluids", "Fluids that won't mix", "Two fluids curl together and never blend",
             "vf_vortex vf_fluid vf_ch vf_advect"),
            ("plumes", "Fingers and plumes", "Heavy sinks through light, carrying color", "rt"),
            ("stretch", "Where flow stretches", "Strokes show where swirls pull a fluid apart",
             "vf_vortex_multi tf_strain tf_hatch tf_tensormap tf_axisflow vf_advect"),
            ("fields", "Fields from pictures", "One picture becomes pushes that bend and split",
             "vf_fieldmap vf_repulse vf_split vf_prism vf_warp"),
            ("stamp", "Stamp and swirl", "Moving dots stamp ink, stir fluid and leave echoes",
             "vf_stamp vf_fluid vf_vorticity vf_vortex_multi vf_streak vf_resonate"),
        ]),
        ("Materials", [
            ("soap", "Soap film", "A draining film to pop and shove", "soap vf_warp vf_advect"),
            ("rain", "Rain on glass", "Drops run and bend the picture behind", "rain vf_warp"),
            ("cracks", "Cracking paint", "Cracks push the picture and glow as they open", "crack vf_warp vf_glow"),
            ("dish", "Shaken dish", "Pitch changes a lattice of focused light", "faraday caustic"),
            ("sand", "Singing plate", "Sand gathers into figures as the note changes", "chladni particles"),
            ("ink", "Wet ink", "Three pens paint on wet paper and the ink bleeds", "vf_erode vf_vortex"),
            ("woven", "Laid and woven", "Bricks, threads, grain and dots",
             "masonry vf_flow vf_warp weave vf_potential vf_vortex_multi grain stipple"),
        ]),
    ],
    [
        ("Paint & print", [
            ("brushwork", "Living brushwork", "Swimming defects drag the strokes around",
             "nematic tf_hatch singularities"),
            ("brush", "Strokes with any brush", "A picture stamps every stroke", "brush tf_tensormap tf_hatch"),
            ("press", "Three-ink press", "A picture splits into inks and prints", "separate halftone engrave"),
            ("crowd", "Crowded marks", "Discs jam and slip, each carrying a mark", "vf_vortex jam vf_seeds"),
            ("grain_read", "Reading the grain", "Little ellipses show which way edges run",
             "tf_tensormap tf_glyph tf_smooth tf_sharpen tf_aniso_blur"),
        ]),
        ("Picture effects", [
            ("zoom", "Endless zoom", "Spiral recursion and a hyperbolic tiling", "droste poincare mobius"),
            ("echoes", "Motion echoes", "Waves decide how old each part of the picture is", "fn timemap"),
            ("dynamics", "Compressor for light", "Audio dynamics on pixels: trails and cut-outs", "dynamics"),
            ("bands", "Coarse and fine", "Treat big shapes and texture separately", "crossover halftone"),
            ("selective", "Pick one color", "Change one hue or tone and hold the rest",
             "hue_processor luma_processor tone_curve"),
            ("lens", "Lens and dome", "Grade, mirror, bend, then wrap onto a globe",
             "channel_grader ngon lens stereo"),
            ("route", "Cut, route and combine", "Four pictures switched, cut into wedges, blended",
             "texrouter splitscreen blend"),
            ("transplant", "Frequency transplant", "One picture borrows another's shapes or grain",
             "convolve phasemag"),
            ("hidden", "Hidden depth", "A stereogram with shapes moving inside",
             "sirds"),
            ("sync", "Losing sync", "Rows slide, roll and recover like a bad signal",
             "slip util_profile"),
        ]),
        ("Growth, rules & chaos", [
            ("tree", "A tree seeks light", "Branches grow toward the bright spots", "branch vf_glow vf_warp"),
            ("one_byte", "One byte, one world", "One number sets the whole pattern of a rule", "rulerow substitution bitfield"),
            ("avalanche", "Avalanches and fire", "Small local rules, large events", "sandpile vf_vortex ca"),
            ("pendulums", "Order into chaos", "Thousands of pendulums drift into chaos",
             "pendulum_field timemap"),
            ("modulate", "One pendulum, many knobs", "A chaotic pendulum plays several controls",
             "pendulum_lfo quasi vf_warp hue_processor util_matrix_2 util_vary"),
            ("patterns", "Patterns that grow", "Four local rules build shapes from noise",
             "cgl ks gs wc"),
            ("firefly", "Clocks that find a rhythm", "Eight clocks nudge each other and drop ripples",
             "firefly wave_field"),
            ("meander", "A line that fills the light", "It grows where it is bright and never crosses",
             "meander blend"),
            ("waves", "Waves and rivals", "Ripples bend stripes, then two pictures compete",
             "wave_field wavetable rivalry"),
        ]),
        ("Sound", [
            ("hear", "Hear it", "A purr and test tones; starts silent",
             "a_purr a_ripple a_decorrelate chladni_audio"),
            ("stylus", "Play a picture", "A circle through a moving picture is the sound",
             "stylus lfo"),
            ("attractor", "Hear and see chaos", "One dial from a steady tone to chaos",
             "attractor lfo"),
        ]),
    ],
]
