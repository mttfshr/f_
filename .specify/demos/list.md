# Demo plan (2026-12-26)

## The learning path (2026-12-28, Matt's go; replaces the headings and order below)

**Still being rethought (Matt, 2026-12-28):** the curriculum and its contents are open, and no lesson counts as passed. The
order below is the launcher as it stands. The agreed goals and the chapter drafts are in [curriculum.md](curriculum.md). Settle what each lesson teaches first; wording, then cords, come after.

Reader: someone who knows Vsynth and has done some of the lessons in the Vsynth Launcher (Matt, 2026-12-28). So the
path leaves out what those lessons teach and starts from what they do not: fields, fluids, edge lines, growth.
The data is `src/f_demos/demos.py`. Five numbered chapters, read in order: vecfields, flow, tensors, growth, waves.
Three side trips, in any order: Bend space, Picture tools, Sound; then Examples, which teach no step (2026-12-28). Each heading has a line saying what it is about; lines
naming the related Vsynth lesson were tried and dropped (Matt, 2026-12-28). What the lessons cover was read offline by
Claude, 2026-12-28, in the installed package's `patchers/launcher_help/`. Order within chapters is Claude's proposal. The tab has not been looked at in Max.

**Bridge demo built 2026-12-28** (`two_cords`, first in chapter 1; Claude, seen running in Max; Matt's look open): two
`vs_wfg_3` into `vs_displacement`; the same two packed into red and green by `vs_rgb_mixer` and sent down one cord to
`f_vf_warp`; then an `f_vf_vortex` swirl. Seen: at equal amounts (XM, YM and Gain 0.06) the first two match except at
the edges (Displacement wraps, Warp stretches). Displacement must be on **Bipolar** for mid gray to mean no push; it
loads on Polar, where black is no push. Builder: `scratch/demos/two_cords.py` (local).

**Name (Matt, 2026-12-28):** the launcher tab is called **Lessons**; they are lessons, not demos. Files, folders and the
`f_demo_` patch names keep "demo". The site's page is titled Lessons too (changed locally in
mattfisher.io, not published) and keeps the address `/f/demos`.

**Wording (Matt, 2026-12-28):** no line in a demo or the launcher suggests that `f_` compares with, improves on or
replaces core Vsynth. Say what each tool is for; they are different tools for different purposes.

Next, not built:

- **Vsynth context:** apart from render and preview the demos use only `vs_wfg_3` (17) and the camera (1), `two_cords` aside. Rework about
  one per chapter to sit in a patch a Vsynth user would make.
- **"Next" button and "builds on" line** in each demo, once the order is settled (touches every patch).
- **Site:** `demos.json` now carries `intro` per heading; `/f/demos` gets the order at its next export and does not
  show the line until the page is changed.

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

## Voice (Matt, 2026-12-28)

Adults to adults: one Vsynth user showing another something useful. Not a classroom.

- Say what happens and why. Don't tell people to watch, notice or try, and don't build up to a reveal.
- Use the terms they already have (Gain, x and y, input, output, LFO) rather than a simplified stand-in.
- Labels name the thing: "Arrow direction", not "Point the arrows (play this)".
- Before: "The arrows all point one way. Watch the disc: it slides the other way."
  After: "Warp moves the picture against the arrows. Here's why."

Also show what causes a change: a control or LFO that moves something in the lesson is on screen, with its cord.

## Core Vsynth modules (Matt, 2026-12-28)

Use core Vsynth modules in the lessons wherever it seems natural: sources, LFOs, mixers, color, feedback, the things a
Vsynth user would reach for anyway. Prefer one to a hand-written `jit.gl.pix` when it does the job. Don't add one just to
have it there, and don't compare it with an `f_` module. What exists: `docs/vsynth-reference/module-inventory.md`.

Tried in chapter 1 (Claude, in Max, 2026-12-28). Kept: `vs_lfo` on Gain in `which_way`; `vs_wfg_3` bars in `vec_what`.
`vs_lfo` straight into the Vortex mod inlets in `vec_what`, `one_field` and `two_cords` (one cord, set by its Amt; the Vortex
pad shows only the dials, so keep the dial itself off 0).
Not kept, in `fields`: `vs_wfg_rad` and `vs_wfg_shapes` fill the frame, so Fieldmap and Repulse look alike; bars show only
sideways pushes, the grid both. Not tried: `sources_color` for the white in `which_way` (its cords would run back up).

## Size (Matt, 2026-12-28)

Keep a lesson compact; not every screen is as large as Matt's. Target (Claude's numbers): patcher window at most 1160 wide and
720 high, everything the lesson needs inside it. Max adds about 70 and 90 around that, so it fits a 1440 x 900 screen.
Put modules side by side and carry a cord up and over between them; use `vs_lfo` (75 x 74) unless the lesson needs `f_lfo`.

## Tidy the cords (Matt, 2026-12-28)

A step in every demo, after the wording settles and before Matt sees it. `build/check_cords.py` lists cords that cross
or run behind text or a panel, and `f_` modules cut off by their box (show every panel in full; Matt, 2026-12-28); it is a report, so judge each one. The model is `f_demo_two_cords`.

- Put each source above the inlet it feeds, so the cord drops straight. Order sources left to right as the inlets are.
- Send a cord on from the source's preview, so it does not run behind that preview.
- Repeat a small source picture in each column (fed by a hidden cord) rather than run long diagonals.
- Where one source feeds two modules, use level runs (`midpoints`) at separate heights in an open band above the panels.
- Keep headings and notes out of that band, and indent a heading that a cord drops past.
- Two sources that each feed the same two modules must cross once. Make it a right angle in open space.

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
- No `vs_render` in a lesson (Matt, 2026-12-29): a second one gets its own window. On load the lesson sends `check`
  to `js f_render_check.js` (into `pcontrol`), with `r draw` gated into the same script; it uses a Render that is
  running or open, and otherwise opens the Vsynth launcher. Copy those hidden boxes from any lesson.
- Shared frame (output, presets) taken from `package/javascript/f_newpatch.js`.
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

## Coverage: thirteen more demos (Matt, 2026-12-26)

Every module appears in at least one demo. **Built 2026-12-26 (Claude)**, each opened in Max and judged from a running
screenshot; names, headings and file names are Claude's choice. Per-demo notes are in [status.md](status.md).

| # | Name | Heading | Modules (`f_`) | File |
|---|---|---|---|---|
| 26 | Patterns that grow | Growth, rules & chaos | cgl, ks, gs, wc | patterns |
| 27 | Waves and rivals | Growth, rules & chaos | wave_field, wavetable, rivalry | waves |
| 28 | Laid and woven | Materials | masonry, vf_flow, vf_warp, weave, vf_potential, vf_vortex_multi, grain, stipple | woven |
| 29 | Fields from pictures | Flow | vf_fieldmap, vf_repulse, vf_split, vf_prism, vf_warp | fields |
| 30 | Stamp and swirl | Flow | vf_stamp, vf_fluid, vf_vorticity, vf_vortex_multi, vf_streak, vf_resonate | stamp |
| 31 | Reading the grain | Paint & print | tf_tensormap, tf_glyph, tf_smooth, tf_sharpen, tf_aniso_blur | grain_read |
| 32 | Where flow stretches | Flow | vf_vortex_multi, tf_strain, tf_hatch, tf_tensormap, tf_axisflow, vf_advect | stretch |
| 33 | Lens and dome | Picture effects | channel_grader, ngon, lens, stereo | lens |
| 34 | Cut, route and combine | Picture effects | texrouter, splitscreen, blend | route |
| 35 | Frequency transplant | Picture effects | convolve, phasemag | transplant |
| 36 | Hidden depth | Picture effects | sirds | hidden |
| 37 | Losing sync | Picture effects | slip, util_profile | sync |
| 38 | Hear it | Sound | a_purr, a_ripple, a_decorrelate, chladni_audio | hear |

Demo 23 (`modulate`) also has util_vary and util_matrix_2 (added by editing the committed patch).

Left out: paused (`f_cmap`, `f_vf_chroma`), internal parts (`f_a_decorrelate_inner`, `f_util_vary_row`,
`f_modules`), and the editing tools `f_menubar` and `f_search` (Claude's call, not confirmed).

Found while building (2026-12-26, seen live by Claude unless marked):

- `f_chladni_audio` has nothing to drive (it sends `m0amp`-`m7amp`, which `f_chladni` no longer takes), so demo 38 only
  draws its eight levels. Its panel shows seven of the eight bands at the size in `f_addmod.js` or 190 high.
- No module takes `f_util_matrix_2`'s `<param> <source> <amount>` messages from outside, so demo 23 does the routing
  itself with `switch` objects. Its grid has a third column, C, that has no source.
- `f_vf_stamp` shows nothing until `stamp` is pressed; `f_vf_potential` fed by `f_vf_flow` is flat (unit length).
- `f_vf_resonate`'s Resonant kernel showed no visible effect on moving dots; the demo uses Comb.
- Builder for 26 to 38: `scratch/demos/coverage_batch.py` (local, untracked). Demo 23: `add_utils_modulate.py`, run once.
- The audio demo starts silent (Volume 0). Sound has not been played or heard.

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

- Frame rate of the longer chains: not measured.
- `spec.md` still describes the archived demos; `docs/guides/install.md` mentions `f_demo_` patches.

**Strokes with any brush** (`brush`, Paint & print; built 2026-12-28, Claude): the same Hatch strokes plain and stamped with
`f_brush`. Builder: `scratch/demos/brush.py` (local).

## Intro group (built 2026-12-27, Matt's look open)

Matt, 2026-12-27: the demos are shown in two places, `f_Launch` and the site's `/f/demos` page, and their audience is
people new to `f_` who want an introduction to the landscape. So the list and each demo are to be assessed for that
reader. First addition: a **Start here** group, at the top of both (both read `src/f_demos/demos.py`), explaining what
is unusual in `f_`: at least two demos each for vecfields and tensor fields (what it is, what it can do) and one
comparing a texture, a vecfield and a tensor field. Proposed, for Matt to change:

| Order | Demo | Shows | Modules | Work |
|---|---|---|---|---|
| 1 | What is a vecfield? | An arrow at every pixel: the same field as raw color, as oriented marks, and as a push on a grid. Drag the swirl's center. | vf_vortex vf_seeds vf_warp | new |
| 2 | What a vecfield can do | One swirl bends, smears and focuses a picture | the `one_field` demo, moved | rework its labels |
| 3 | What is a tensor field? | A line with no head, and how sure it is: angles set by hand, drawn as ellipses and as strokes | tf_author tf_glyph tf_hatch | new |
| 4 | What a tensor field can do | Brush lines follow the edges of a moving picture | the `strokes` demo, moved | check it reads alone |
| 5 | Texture, vecfield, tensor | One bright bar, three rows. Texture: one number a pixel. Vecfield: the arrows point opposite ways on its two sides. Tensor: the lines on both sides agree. | vf_fieldmap tf_tensormap vf_seeds tf_glyph | new |

Built as planned ("Intro demos first", Matt, 2026-12-27), in the order above; the two moved demos left their old
headings and were retitled. Sources for the distinction: `docs/f-reference/f_vecfield_type.md`, `f_tensor_type.md`.
Demo 5 reads as described in Max (Claude, screenshot). Builder: `scratch/demos/intro_batch.py` (local).

A sixth, **Crossed wires** (Matt, 2026-12-27: explain the channels and what happens when a field goes into the wrong
inlet), shows four mix-ups live with the channel layout and the mix-ups written on it; the site's `/f/demos` page carries the channel table only
(Matt, 2026-12-27).

A seventh, **What is UV space?** (Matt, 2026-12-27: the log/polar modules need the idea under them), is first in the
group: the address each pixel reads, straight, polar and log-polar, then `f_droste`.

Seen while building: `f_vf_seeds` draws large white blocks where its vecfield is exactly zero (inferred cause: angle of
a zero vector); demo 5 avoids it with a float32 source. Not investigated.

Open for Matt: comparison first or last; what else a newcomer needs introduced (feedback and growth modules, audio).
After the group: go through the other demos for the same reader (names, one-line descriptions, weak ones, order).

## Four new modules (drafts 2026-12-28, Claude, offline; not opened in Max)

| Name | Heading | Modules (`f_`) | File | Watch for |
|---|---|---|---|---|
| Clocks that find a rhythm | Growth, rules & chaos | firefly, wave_field | firefly | the clocks' texture, one column each, pushes water (Matt, 2026-12-28: use the texture directly; meander, stylus and attractor great) |
| A line that fills the light | Growth, rules & chaos | meander, blend | meander | the line folds as it grows; its inside cuts out a picture |
| Play a picture | Sound | stylus, lfo | stylus | a sweeping circle changes the tone |
| Hear and see chaos | Sound | attractor, lfo | attractor | one loop, then two, then a cloud, with the sound |

Looks proposed; Matt's to change before polishing. Builder: `scratch/demos/new_four.py` (local).

