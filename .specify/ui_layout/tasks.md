# Panel layout pass

The list, with item numbers, is `review.md` (2026-12-28). Matt: all panels are in scope, menus go under the title
and above the dials; start with the builder, per-module moves wait.

## Builder (offline by Claude, 2026-12-28; not looked at in Max)

- [x] T001 One toggle and button look: `build/skin.py`, run by the builder and the hand-written build scripts (D1-D4)
- [x] T002 Several title-bar toggles (C3)
- [x] T003 `menu_row` key; no module uses it yet (M)
- [x] T004 `panel_graph` `rect` key, inline graph; no module uses it yet (E)
- [ ] T005 Matt looks in Max: `scratch/ui_layout/look_builder.maxpat`

## Waiting

- [x] T006 Audio modules' Bypass is still a text button, not the round toggle (D5): the change also touches its wiring
- [ ] T007 `f_masonry` and `f_texrouter` did not get the skin: they do not reproduce from their definitions
- [x] T008 Per-module moves (B, C, M, E), when Matt says (done in batches; masonry and texrouter parked)
- [ ] T009 Open for Matt: range selectors stay by their dials (M5), `blend` Mix stays a dial (B7), renames (F)
- [ ] T010 Glyph rows: a row with one glyph has them all (Matt, 2026-12-28; `review.md` R, 15 modules)
- [x] T011 `build/arrange.py`: the `"arrange"` key lays a panel out by rows (offline by Claude, 2026-12-28)
- [x] T012 Batch 1 moved: vf_glow, vf_streak, vf_prism, vf_advect, vf_lk, caustic, vf_vortex, phasemag, particles,
      vf_repulse, convolve. Embeds resized in helpfiles and demos; convolve Normalize is a title-bar toggle
      (offline by Claude: drift unchanged at 92/106, test_build_conventions 40/40; not looked at in Max)
- [x] T013 Matt looks in Max: `scratch/ui_layout/look_moves1.maxpat`, and the helpfiles where boxes were pushed
      (f_vf_vortex's users, f_caustic, f_phasemag, f_particles)
- [x] T014 Move the other modules (after T013): batch 2 is T020; more batches follow (done in batches; masonry and texrouter parked)
- [x] T015 Menu labels left of their menus, not above (Matt, 2026-12-28)
- [x] T016 Batch 1 changes from Matt's notes (2026-12-28): advect inject / separate dials, narrower; lk scale and step
      up a row; caustic expo dial beside scale; vortex graph square (falloff under converge, cx / cy number boxes);
      phasemag narrower; convolve Gain / Mix right; wider menus; three dials spread evenly (offline by Claude)
- vf_repulse has no Mix because its output is a vecfield made from brightness: there is no dry signal to blend.
- [x] T017 caustic Gain range selector up beside its name; vortex three dials in one row, smaller square graph beside
      them (offline by Claude, 2026-12-28)
- Live by Matt, 2026-12-28: the batch 1 panels "look great" apart from the two items in T017, not yet seen live.
  Whether the helpfiles or demos were opened was not said.
- [x] T018 Range selectors back to arrow-only; caustic's sits against the Gain name (offline by Claude, 2026-12-28).
      Matt saw #7 vortex in Max: "looks great now" (2026-12-28)
- [x] T019 Range selectors as Vsynth draws them (vs_huemod_2: bare 15 px arrow after the name), in `skin.py`; lens,
      vf_seeds, vf_vorticity, lfo and caustic rebuilt. Two dials over three columns: caustic, repulse; phasemag's one
      dial centered in three (offline by Claude, 2026-12-28)
- Live by Matt, 2026-12-28: #6, #8 and #10 "look right" after T019; with #7 and "rest look great" earlier, batch 1's
  panels are signed off. The helpfiles and demos with pushed boxes have not been reported as looked at.
- [x] T020 Batch 2 moved: vf_warp, vf_resonate, branch, crack, vf_fluid, vf_fieldmap, tf_axisflow, tf_strain, vf_lbm,
      vf_ch, rivalry (offline by Claude, 2026-12-28: drift unchanged at 92/106, test_build_conventions 40/40).
      `arrange` gained `title` (existing on/off buttons into the title bar: crack Heal, Steer), collapsible graphs,
      info lines and hand-built controls. Gain is now a number box in vf_warp, vf_fieldmap, tf_axisflow, tf_strain,
      vf_lbm; resonate Angle is a dial and Kernel / Walk are in the menu row
- [x] T021 Matt looks in Max: `scratch/ui_layout/look_moves2.maxpat`
- grain is not moved: hand-built controls with no labels need their own look.
- [x] T022 vf_resonate, tf_axisflow, vf_lbm: graph inline above the dials (`graph_top`), no longer collapsible; vf_lbm
      three dials over four columns. Dials also center on panels widened for their title (caustic, phasemag move a few
      pixels). Lattice graph's caption clear of its arrows (offline by Claude, 2026-12-28)
- Live by Matt, 2026-12-28: batch 2 panels "look right" after T022. Helpfiles and demos not reported as looked at.
- [x] T023 Batch 3 moved: fn, cgl, wave_field, pendulum_field, chladni, droste, mobius, vf_seeds, vf_vorticity,
      vf_stamp, vf_flow (offline by Claude, 2026-12-28: drift 92/106, test_build_conventions 40/40). Graphs inline
      above the dials in vf_stamp and vf_flow; Gain a number box in cgl and wave_field; chladni labels capitalized;
      `arrange` gained `pitch` (vf_seeds, 46) and lets a button sit in an empty left cell of the last row
- [x] T024 Matt looks in Max: `scratch/ui_layout/look_moves3.maxpat`
- [x] T025 Matt's batch 3 notes: wave_field edge / force / strength and vf_stamp soft / rim are number boxes; glyphs for
      chladni and vf_stamp (10 new ones in f_dial_glyphs.js) (offline by Claude, 2026-12-28)
- vf_stamp has no Gain / Mix: nothing blends its input into an output, and Amount (ink) and Force (impulse) already
  scale the two outputs.
- Live by Matt, 2026-12-28: batch 3 panels "look right" after T025. Helpfiles and demos not reported as looked at.
- [x] T026 Labels over controls are centered; `arrange` sets it (droste, mobius were left-aligned). Modules not yet moved
      with left-aligned dial labels: channel_grader, grain, hue_processor, luma_processor, masonry, stereo, tone_curve;
      number boxes: firefly, lfo, pendulum_lfo (offline by Claude, 2026-12-28)
- [x] T027 Batch 4 moved: stereo (graph above dials), nematic, tf_aniso_blur, tf_tensormap, wavetable, tf_glyph, ngon,
      timemap, tf_blend, vf_chroma, vf_split; labels centered in hue_processor, luma_processor, tone_curve, firefly,
      lfo, pendulum_lfo, grain (offline by Claude, 2026-12-28: drift 92/106, test_build_conventions 40/40).
      tf_blend Level is a title-bar toggle; timemap Freeze stays a menu (as a toggle it lost its cord to the script)
- [x] T028 Matt looks in Max: `scratch/ui_layout/look_moves4.maxpat`
- Left as they are, to discuss: halftone, splitscreen, channel_grader (deliberate grids), tf_hatch (two pages of
  dials), weave (grid of amounts). masonry's labels wait for its definition to reproduce.
- [x] T029 stereo's graph: one cell per point with 2 x 2 samples, was 73 x 73 cells (offline by Claude, 2026-12-28; redraw speed
  while dragging a dial not measured)
- [x] T030 Matt's batch 4 notes. New rule: a button never shares a row with a control (`arrange` gives buttons their own
      row), which also re-laid wave_field, particles, vf_ch, cgl, crack, rivalry, fn, pendulum_field, branch, vf_stamp and
      nematic. wavetable 4 + 4 number boxes (speed moved down); tf_blend 3 over 4; ngon spread; timemap 2 over 3;
      vf_chroma 4 dials + 4 number boxes with glyphs (offline by Claude, 2026-12-28: drift 92/106, conventions 40/40)
- [x] T031 Matt looks in Max: `scratch/ui_layout/look_moves5.maxpat` (covers the rest of T028 too)
- To discuss: `dispersion` is the hue sweep in vf_chroma and wave spreading in wave_field (different glyphs);
  `strength` differs across modules too. vf_chroma Falloff (range 0 to 0.01) reads 0.00.
- Live by Matt, 2026-12-28: look_moves5 "everything but #1 seems fine" (#1 = wavetable). The other look_moves4 panels
  got no notes. Stereo graph redraw speed not reported.
- [x] T032 wavetable in 6 columns, Blend a number box (Matt's note); built, not yet seen in Max (offline by Claude,
      2026-12-28: drift 92/106, conventions 40/40)
- Live by Matt, 2026-12-28: wavetable "looks right".
- [x] T033 Batch 5 moved: ca, crossover (graph above dials, Norm a title-bar toggle), gs, ks, rulerow, singularities,
      dynamics, blend, wc, vf_erode. `arrange` keeps a long title inside its panel (fixes cgl's too) (offline by Claude,
      2026-12-28: drift 92/106, test_build_conventions 40/40). gs, dynamics and blend graphs stay collapsible
- [x] T034 Matt looks in Max: `scratch/ui_layout/look_moves6.maxpat`
- Still to move after batch 5: (a) definition-built: tf_author, bitfield, engrave, faraday, jam, lens, meander,
  poincare, quasi, rain, rt, sandpile, separate, sirds, slip, soap, stipple, substitution, tf_sharpen, tf_smooth,
  vf_potential, vf_vortex_multi; (b) grids: halftone, splitscreen, channel_grader, tf_hatch, weave; (c) hand-built:
  grain, lfo, brush, firefly, pendulum_lfo, attractor, stylus, hue/luma_processor, tone_curve; (d) audio: a_decorrelate,
  a_purr, a_ripple; (e) masonry, texrouter (drift).
- f_cmap is paused: left alone. f_vf_chroma is also under `.specify/paused/` and was moved in batch 4 (my miss).
- Live by Matt, 2026-12-28: look_moves6 "rest are great" (ca, ks, rulerow, singularities, vf_erode, cgl).
- [x] T035 Matt's batch 5 notes: crossover 3 over 4; gs, dynamics, blend graphs above the dials; wc Period a dial, 3 over
      4, P.Gain at right (offline by Claude, 2026-12-28: drift 92/106, test_build_conventions 40/40)
- [x] T036 Matt looks in Max at those five (look_moves6.maxpat #2, #3, #7, #8, #9)
- [x] T037 Gain / Mix glyphs on gs, Gain on cgl (Twist got one too: a row with one glyph has them all) (offline by Claude,
  2026-12-28: conventions 40/40). gs Mix uses the Mix slider shape but steers from the Regime dial to the map (review F2)
- Live by Matt, 2026-12-28: batch 5 after T035 and T037 "they look right".
- [x] T038 Batch 6 moved: tf_sharpen, tf_smooth, vf_potential (Strength a dial), poincare, substitution, slip (Feedback
      to the title bar), soap, sandpile, quasi, rain (offline by Claude, 2026-12-28: drift 92/106,
      test_build_conventions 40/40). sirds is not moved: it has its own build script (src/f_sirds/build_sirds.py)
- [x] T039 Matt looks in Max: `scratch/ui_layout/look_moves7.maxpat`
- Live by Matt, 2026-12-28: batch 6 panels "look right".
- [x] T040 Batch 7 moved: rt (Invert a title-bar toggle), faraday (Speed a dial), jam, meander, stipple,
      vf_vortex_multi (one row per site), tf_author, bitfield. `arrange` gained `after_menus` and `below` for a pad or a
      text field (offline by Claude, 2026-12-28: drift 92/106, test_build_conventions 40/40)
- [x] T041 Matt looks in Max: `scratch/ui_layout/look_moves8.maxpat`
- Not moved: separate and engrave (deliberate grids, review.md E); lens (two pages of dials, needs its own design).
- Live by Matt, 2026-12-28: batch 7 "rest are great" apart from stipple's dial glyphs.
- [x] T042 stipple dial glyphs (new: dither_bias, for Thresh, which is a dither bias and not a luma gate, review.md F9);
      built, not yet seen in Max (offline by Claude, 2026-12-28: drift 92/106, conventions 40/40)
- Wanted later (Matt, 2026-12-28): refactor vf_vortex_multi's UI to be like tf_author's (a pad with draggable points).
  Its layout from T040 is a stopgap, not to be refined. Gate row P-vortex-multi-ui.
- [x] T043 Audio modules moved: a_decorrelate, a_ripple, a_purr. `build_audio` runs `arrange`; Bypass is the round
      jsui toggle (T006, review D5), so it is no longer a Max parameter; a float control with `widget: numbox` is now a
      number box (offline by Claude, 2026-12-28: drift 92/106, test_build_conventions 40/40, test_module_contracts 9/9)
- [x] T044 Matt looks in Max: `scratch/ui_layout/look_moves9.maxpat`; Bypass mutes each, and `bypass 1` still works
- Live by Matt, 2026-12-28: audio panels "look fine for now"; titles changed to Decorrelate, Ripple, Purr. Whether
  Bypass mutes was not reported.
- [x] T045 Script-built modules moved (their own build scripts): lfo, pendulum_lfo, firefly now 200 wide, menus on top,
      display above the dials, restart / scatter / nudge in a button row; firefly Spread is a fourth dial; brush Invert
      in the title bar (offline by Claude, 2026-12-28: test_build_conventions and test_module_contracts pass)
- [x] T046 Matt looks in Max: `scratch/ui_layout/look_moves10.maxpat` (the three displays are not drawn offline) (live, 2026-12-28: fine apart from the button style, fixed in T047)
- [x] T047 restart, scatter and nudge are the library's round button with the label above (live by Matt, 2026-12-28:
      the four panels of T046 look fine apart from the button style; Matt likes the blue default dials those scripts have)
- [x] T048 31 dials that showed Max's default color are light grey like the rest (Matt, 2026-12-28: no blue dials beside
      amber glyphs): firefly, lfo, pendulum_lfo, hue_processor, luma_processor, tone_curve, util_vary (offline by
      Claude, 2026-12-28: no presented live.dial is left without a color; drift 92/106, both test files pass)
- [x] T049 attractor moved: Circuit and Color menus on labeled rows above the dials, panel 182 tall. stylus already
      follows the rules and is unchanged (offline by Claude, 2026-12-28: drift 92/106, both test files pass)
- [x] T050 Matt looked in Max: `scratch/ui_layout/look_moves11.maxpat`, as T052
- [x] T051 grain moved (arrange: Edge in the menu row, Gain a number box beside Mix, Seed and Field under S.var and
      Jitter with a new `reseed` glyph); sirds shrunk to 100x86 and its label fixed, "Depth" (review E15, B3, M2)
      (offline by Claude, 2026-12-28: drift 92/106, both test files pass)
- [x] T052 Matt looked in Max: `scratch/ui_layout/look_moves11.maxpat` (attractor, grain, sirds) looks right (live, 2026-12-28)
- [x] T053 hue_processor, luma_processor, tone_curve: no change. Range handles on top, then the dials, labels
      centered; drawn offline by Claude, 2026-12-28
- [x] T054 Grids: halftone, splitscreen, tf_hatch and weave have their menus in a row under the title (the builder's
      `menu_row`, which now gives back an old row's height); halftone Pixel moved to the title bar. channel_grader and
      lens unchanged (a deliberate grid; lens keeps its range selectors and pages)
      (offline by Claude, 2026-12-28: drift 92/106, both test files pass)
- [x] T055 Matt looks in Max: `scratch/ui_layout/look_moves12.maxpat` (live, 2026-12-28: followed by T056-T059)
- [x] T056 From Matt's look (live, 2026-12-28): weave has three even columns with Soft / Angle / Phase on a third row;
      splitscreen is a three-column grid with the XY pad at left under the menus, X / Y beside it, menu left edges
      aligned and a glyph on every control of a row (arrange gained `pad` and `align_menus`)
      (offline by Claude, 2026-12-28: drift 92/106, both test files pass)
- [x] T057 From Matt's look (live, 2026-12-28): weave narrowed to 190 wide, as tf_hatch. splitscreen reverted to its
      layout before the layout pass (T054's and T056's changes to it are undone, with the `pad`, `align_menus` and
      old-row code only it used) (offline by Claude, 2026-12-28: drift 92/106, both test files pass)
- [x] T058 Matt (live, 2026-12-28): weave and the grids "great". splitscreen has a glyph on every control: X / Y
      (those boxes 12 px lower), Rings, Arms, Speed, each moving with its control per Mode
      (offline by Claude, 2026-12-28: drift 92/106, both test files pass)
- [x] T059 Matt looks at splitscreen's glyphs in each Mode: they sit right (live, 2026-12-28)
- Live by Matt, 2026-12-28: stipple's glyphs (`look_moves8.maxpat` #5, T042) look right.
