# Demo plan (2026-12-26)

Drafted by Claude from the module inventory and status table, offline. Nothing built; no pairing tried.
Matt, 2026-12-26: the demos are the new first tab of `f_Launch`, each with a brief name and description; plan
to build all 25. Headings, names and order below are Claude's proposal. Earlier demos: `.specify/demos/archive/`.

## The demos

Numbers are those of the first draft. Patcher: `package/examples/f_demo_<file>.maxpat`.

### Flow

| # | Name | Description | Modules (`f_`) | File |
|---|---|---|---|---|
| 1 | One field, three ways | One swirl bends, smears and focuses a picture | vf_vortex, vf_warp, vf_advect, caustic | one_field |
| 2 | Stir with your hands | Camera movement leaves swirls that keep going | vf_lk, vf_fluid, vf_advect | stir |
| 12 | Around an obstacle | Swirls peel off behind a disc in a steady wind | vf_lbm, vf_advect, vf_warp | wake |
| 10 | Fluids that won't mix | Two fluids curl together and never blend | vf_vortex, vf_fluid, vf_ch, vf_advect | two_fluids |
| 11 | Fingers and plumes | Heavy sinks through light, carrying color | rt | plumes |

### Materials

| # | Name | Description | Modules (`f_`) | File |
|---|---|---|---|---|
| 3 | Soap film | A draining film to pop and shove | soap, vf_warp, vf_advect | soap |
| 4 | Rain on glass | Drops run and bend the picture behind | rain, vf_warp | rain |
| 5 | Cracking paint | Cracks push the picture and glow as they open | crack, vf_warp, vf_glow | cracks |
| 9 | Shaken dish | Pitch changes a lattice of focused light | faraday, caustic | dish |
| 7 | Singing plate | Sand gathers into figures as the note changes | chladni, particles | sand |
| 16 | Wet ink | Three pens paint on wet paper and the ink bleeds | vf_erode, vf_vortex | ink |

### Paint & print

| # | Name | Description | Modules (`f_`) | File |
|---|---|---|---|---|
| 6 | Living brushwork | Swimming defects drag the strokes around | nematic, tf_hatch, singularities | brushwork |
| 19 | Strokes that follow | Brush lines follow edges in a moving picture | tf_tensormap, tf_author, tf_blend, tf_hatch | strokes |
| 15 | Three-ink press | A picture splits into inks and prints | separate, halftone, engrave | press |
| 24 | Crowded marks | Discs jam and slip, each carrying a mark | vf_vortex, jam, vf_seeds | crowd |

### Picture effects

| # | Name | Description | Modules (`f_`) | File |
|---|---|---|---|---|
| 8 | Endless zoom | Spiral recursion and a hyperbolic tiling | droste, poincare, mobius | zoom |
| 14 | Motion echoes | Waves decide how old each part of the picture is | fn, timemap | echoes |
| 20 | Compressor for light | Audio dynamics on pixels: trails and cut-outs | dynamics | dynamics |
| 21 | Coarse and fine | Treat big shapes and texture separately | crossover, halftone | bands |
| 22 | Pick one color | Change one hue or tone and hold the rest | hue_processor, luma_processor, tone_curve | selective |

### Growth, rules & chaos

| # | Name | Description | Modules (`f_`) | File |
|---|---|---|---|---|
| 13 | A tree seeks light | Branches grow toward the bright spots | branch, vf_glow, vf_warp | tree |
| 17 | One byte, one world | One number sets the whole pattern of a rule | rulerow, substitution, bitfield | one_byte |
| 18 | Avalanches and fire | Small local rules, large events | sandpile, vf_vortex, ca | avalanche |
| 25 | Order into chaos | Thousands of pendulums drift into chaos | pendulum_field, timemap | pendulums |
| 23 | One pendulum, many knobs | A chaotic pendulum plays several controls | pendulum_lfo, quasi, vf_warp, hue_processor | modulate |

## Patch rules

- One sentence at the top: what to watch. One to three controls marked "play this". A preset or two.
- Moves on load where it can. No stock filter looks.
- The source has detail the effect can act on (fine bars worked for demo 1; a soft gradient showed nothing).
- Show an effect's own layer outlet when the composite hides it. Judge each demo from a running screenshot
  before handing it over.
- Hard black and white bars suit bends and folds; soft-edged pictures suit lenses (rain).
- Close an open demo before reopening a rebuilt one: Max reloads it without its opening settings.
- A drawn moving picture needs a parameter that is not a single letter (`t` never changed).
- `f_rulerow` starts black until a spark sent after load.
- `f_vf_erode` creeps (a few percent of the frame a second, seen live): show painting and soaking, not running water.
- `f_chladni` draws only when a picture arrives on inlet 0: give it a clock source.
- Shared frame (render, output, presets) taken from `package/javascript/f_newpatch.js`.
- Written once by script or by hand; after Matt saves it from Max, the saved patch is the truth (no regeneration).

## Sources (Matt, 2026-12-26)

Picture-driven demos are fed by Vsynth's generators; no media files ship. Candidates per the Vsynth
inventory (not opened in Max): `vs_wfg_3`, `vs_wfg_rad`, `vs_wfg_shapes`, `sources_noise`,
`sources_oscillator`, `sources_color`. The camera (`sources_cam`) only where movement is the point (demo 2).

## The launcher tab

- First tab, `Demos`: text only, two columns, headings as above. Left: Flow, Materials. Right: the other three.
- Each row: name (click opens the demo) and description; hover lists the modules.
- Data in `src/f_demos/demos.py`, read by `build/generate_launch.py`. Names 28 characters, descriptions 60.
- Only built demos are listed; a heading appears with its first demo.
- `tests/build/test_launch.py`: allow the extra tab; listed demos and `package/examples/f_demo_*.maxpat` match.

## Phases

0. Groundwork (done offline 2026-12-26, Claude; `test_launch.py` 12/12): old demos moved to
   `.specify/demos/archive/`, the `Demos` tab, demo 1. The tab opens it (`loadunique` finds `package/examples/`; Claude, in Max).
   Owed: Matt's look at the reworked demo. No preset storage in demo 1 yet.
1. Demos 2 to 8. Built 2026-12-26 (Claude): six seen running in Max; `stir` not seen with a camera. Matt's look open. Demos 9 to 25 (all the rest) built 2026-12-26 and seen running in Max by Claude; `ink` reworked 2026-12-26 around Feed on moving pens.
2. Flow and Materials remainder: 12, 10, 11, 9, 16.
3. Paint & print: 19, 15, 24.
4. Picture effects: 14, 20, 21, 22.
5. Growth, rules & chaos: 13, 17, 18, 25, 23.

Per demo: check ports and params in `docs/f-reference/`, build, Matt looks live and saves presets, then it is
listed and its `status.md` row updated. Commit per phase.

## Open

- `CLAUDE.md` and `status.md` require a demo row for every patcher; that conflicts with no 1:1 coverage.
- Frame rate of the longer chains: not measured.
- `status.md` and `spec.md` still describe the archived demos; `docs/guides/install.md` mentions `f_demo_` patches.

## Not covered

Paused or parked modules, audio modules (not heard), README ⚠ modules, and `f_cgl`, `f_ks`, `f_gs`, `f_wc`,
`f_rivalry`, `f_wavetable`, `f_slip`, `f_sirds`, `f_stereo`, `f_ngon`, `f_lens`, `f_splitscreen`, `f_grain`,
`f_masonry`, `f_weave`, `f_stipple`, `f_lfo`, `f_texrouter` and other vecfield and adapter modules.
