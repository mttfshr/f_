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
        ("Flow", [
            ("one_field", "One field, three ways", "One swirl bends, smears and focuses a picture",
             "vf_vortex vf_warp vf_advect caustic"),
            ("stir", "Stir with your hands", "Camera movement leaves swirls that keep going",
             "vf_lk vf_fluid vf_advect"),
            ("wake", "Around an obstacle", "Swirls peel off behind a disc in a steady wind", "vf_lbm vf_advect vf_warp"),
            ("two_fluids", "Fluids that won't mix", "Two fluids curl together and never blend",
             "vf_vortex vf_fluid vf_ch vf_advect"),
            ("plumes", "Fingers and plumes", "Heavy sinks through light, carrying color", "rt"),
        ]),
        ("Materials", [
            ("soap", "Soap film", "A draining film to pop and shove", "soap vf_warp vf_advect"),
            ("rain", "Rain on glass", "Drops run and bend the picture behind", "rain vf_warp"),
            ("cracks", "Cracking paint", "Cracks push the picture and glow as they open", "crack vf_warp vf_glow"),
            ("dish", "Shaken dish", "Pitch changes a lattice of focused light", "faraday caustic"),
            ("sand", "Singing plate", "Sand gathers into figures as the note changes", "chladni particles"),
            ("ink", "Wet ink", "Three pens paint on wet paper and the ink bleeds", "vf_erode vf_vortex"),
        ]),
    ],
    [
        ("Paint & print", [
            ("brushwork", "Living brushwork", "Swimming defects drag the strokes around",
             "nematic tf_hatch singularities"),
            ("strokes", "Strokes that follow", "Brush lines follow edges in a moving picture",
             "tf_tensormap tf_author tf_blend tf_hatch"),
            ("press", "Three-ink press", "A picture splits into inks and prints", "separate halftone engrave"),
            ("crowd", "Crowded marks", "Discs jam and slip, each carrying a mark", "vf_vortex jam vf_seeds"),
        ]),
        ("Picture effects", [
            ("zoom", "Endless zoom", "Spiral recursion and a hyperbolic tiling", "droste poincare mobius"),
            ("echoes", "Motion echoes", "Waves decide how old each part of the picture is", "fn timemap"),
            ("dynamics", "Compressor for light", "Audio dynamics on pixels: trails and cut-outs", "dynamics"),
            ("bands", "Coarse and fine", "Treat big shapes and texture separately", "crossover halftone"),
            ("selective", "Pick one color", "Change one hue or tone and hold the rest",
             "hue_processor luma_processor tone_curve"),
        ]),
        ("Growth, rules & chaos", [
            ("tree", "A tree seeks light", "Branches grow toward the bright spots", "branch vf_glow vf_warp"),
            ("one_byte", "One byte, one world", "One number sets the whole pattern of a rule", "rulerow substitution bitfield"),
            ("avalanche", "Avalanches and fire", "Small local rules, large events", "sandpile vf_vortex ca"),
            ("pendulums", "Order into chaos", "Thousands of pendulums drift into chaos",
             "pendulum_field timemap"),
            ("modulate", "One pendulum, many knobs", "A chaotic pendulum plays several controls",
             "pendulum_lfo quasi vf_warp hue_processor"),
        ]),
    ],
]
