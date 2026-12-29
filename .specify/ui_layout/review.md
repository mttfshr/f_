# Panel layout review: suggested improvements (2026-12-28)

Nothing has been changed. Items are numbered so you can answer "yes to A1-A4, no to B3".

**How this was checked (Claude, offline):** control positions read from the built patchers; panels drawn in a browser with
`scratch/mockups/render.py` (saved as `scratch/mockups/render.html`); names, ranges and hover text read from the
definitions. **Nothing was looked at in Max.** The drawing approximates fonts and does not draw the round buttons, so
anything about text colliding or clipping needs a live check.

## A. Rules to settle first

- **A1. DECIDED (Matt): all panels are in scope,** hand-laid ones included. This replaces widget roles rule 4 for this
  pass. 84 definitions have an `overrides` block (not all of them move rects).
- **A2. Order:** title bar (bypass, on/off toggles) → **menu row** → dial rows → number box rows → buttons bottom left,
  Gain / Mix bottom right.
- **A3. Gain / Mix:** last row, **Mix in the rightmost column, Gain directly left of it**, both number boxes (which the
  companion-amount rule already says). A module with only one puts it rightmost.
- **A4. Reset / hit buttons:** bottom left, mirroring Gain / Mix. Today they are in the title bar on some modules and at
  various places in the body on others.
- **A5. Compaction:** when there are one or two dials and four or more number boxes, promote the next most-played controls
  to dials until the first row is full or nearly full.

## B. Gain / Mix moves

Already right: `f_rain`, `f_quasi` (Gain).

| # | Modules | Change |
|---|---|---|
| B1 | `caustic`, `convolve`, `phasemag`, `particles`, `vf_advect`, `vf_glow`, `vf_prism`, `vf_resonate`, `vf_streak`, `vf_warp` | move the pair to bottom right |
| B2 | `vf_lk` | Gain and Mix are on different rows; bring together, bottom right |
| B3 | `grain` | Mix is in the title bar and Gain is a dial at bottom left; pair them bottom right |
| B4 | `branch`, `chladni`, `crack`, `fn`, `pendulum_field`, `vf_fluid`, `vf_repulse` | move Gain to bottom right |
| B5 | `cgl`, `tf_axisflow`, `tf_strain`, `vf_fieldmap`, `vf_lbm`, `wave_field` | Gain is a **dial**; make it a number box, bottom right |
| B6 | `rivalry`, `vf_ch` | move Mix to the rightmost column |
| B7 | `blend` | **Discuss:** Mix is the module's main control. I would leave it a dial next to In 1 / In 2 |
| B8 | `a_decorrelate`, `a_ripple`, `a_purr` | audio modules are in scope (read from "include them all"): Gain (and Mix) become number boxes bottom right |

## C. Toggles to the title bar

A control that is on or off goes in the title bar. A choice between two named things (Uni / Bi) counts as a menu (M).

Already there: `bitfield` Color On, `cmap` and `wc` Freeze, `substitution` Start B.

- **C1. Move up:** `brush` Invert, `crack` Heal and Steer, `rt` Invert, `slip` Feedback.
- **C2. On/off menus that are really toggles, move up:** `timemap` Freeze, `convolve` Normalize, `crossover` Norm,
  `tf_blend` Level.
- **C3. Width problem:** the builder places one `header_toggle`, and `crack` has two. It needs to place several.

## M. Menus: below the title, above the dials

Positions from the built patchers. A panel with no menu row today gets about 20 to 35 px taller, unless compaction
frees a row.

| # | Where they are now | Menus to move into the menu row |
|---|---|---|
| M1 | In the title bar | `halftone` (screen, plate), `firefly` Clocks, `lfo` Waveform, `particles` Push mode, `pendulum_lfo` Source, `separate` Mode, `tf_hatch` Strokes/Lines, `weave` Variant |
| M2 | Among or beside the dials | `a_decorrelate` Mod, `a_ripple` Mod and Hearing, `blend` Range, `cgl` Seed and View, `cmap` Bounds, `dynamics` Mode, `grain` Edge, `pendulum_field` View, `tf_axisflow` Mode, `vf_lbm` Speed, `vf_vorticity` Step, `wavetable` Mode and Table |
| M3 | Below the dials | `blend` Mode, `caustic` Edge and the unlabeled menu beside it, `crossover` Mode, `pendulum_lfo` Angle map, `rulerow` Seed and Edge, `singularities` Charge, `tf_blend` Mode, `timemap` Interp, `vf_advect` Mode, `vf_repulse` Mode, `wc` Output, Input and Space |
| M4 | Named two-state buttons, wherever they are | `halftone` Gray and Pixel, `lfo` and `pendulum_lfo` Uni/Bi, `mobius`, `nematic` Active, `poincare` Whole, `stereo`, `vf_chroma` Fwd, `vf_erode` Darker, `vf_resonate` Reson and Straight, `vf_split`, `vf_stamp` Norm and Radial, `wave_field` LFO uni, `wavetable` Stateless, `weave` Tex uni |

- **M5. Exception to discuss:** the tiny range selectors that belong to one dial (`lens`, `lfo` Freq, `caustic` Scale,
  `vf_seeds`, `vf_vorticity`). I would leave them beside their dial.

Already right (the other menus): `attractor`, `bitfield`, `brush`, `ca`, `convolve`, `engrave`, `fn`, `phasemag`,
`rivalry`, `rt`, `sandpile`, `soap`, `splitscreen`, `tf_author`, `tf_strain`, `util_profile`.

## D. One skin for toggles and buttons

Today there are two toggle looks plus on/off menus, and four button looks.

| Kind | Now | Count |
|---|---|---|
| Toggle | `live.toggle` 20×20 with a separate label | 21 (16 are the `texrouter` grid) |
| Toggle | two-state `live.text`, 14 to 17 tall, label changes with state | about 25 |
| Button | plain Max `button`, 20 / 24 / 28 px | 30 |
| Button | `ubutton` over a panel face, 22 / 28 / 30 / 32 px | 6 |
| Button | `textbutton` (`lfo`, `pendulum_lfo`, `firefly`, `util_vary`) | 7 |

- **D1. Toggle:** `live.text`, 16 px tall, **fixed name** ("Freeze"), lit in the glyph amber when on. Name-plus-light reads
  better than a label that flips between "Heal off" and "Heal on".
- **D2. Two named states** (Uni/Bi, Norm/Inv) are a choice, not on/off: same box and size, never lit, label shows the state.
- **D3. Button:** one 24 px round face with the label underneath, for every reset, restart, hit, drop and clear.
- **D5.** The three audio modules draw Bypass as a text button; everything else uses the round bypass toggle. Match them.
- **D4.** Do D1-D3 once in the builder; the hand-built modules (`lfo`, `pendulum_lfo`, `firefly`, `brush`, `attractor`,
  `stylus`, `sirds`, `util_vary`) need the same change in their own build scripts.

## E. Graphs into the main area

Sizes are estimated from control rects.

| # | Module | Verdict |
|---|---|---|
| E1 | `vf_vortex` | **Fits**: right of Convergence / Curl, about 110×70. If E6 turns more controls into dials, widen by about one column |
| E2 | `vf_stamp` | **Fits**: under Attack / Release, about 180×80, with Stamp moved to bottom left |
| E3 | `vf_flow` | **Fits**: right of Angle / Spread, about 65×65 |
| E4 | `timemap` | **Fits**: right of Depth / Offset, about 70×55, with Reset moved down |
| E5 | `crossover` | Marginal: only 70×55 free and the curve wants width. Widening by two columns would do it |

Stay collapsible: `a_purr`, `a_ripple`, `blend`, `channel_grader`, `dynamics`, `gs`, `stereo`, `tf_axisflow`,
`tone_curve`, `vf_lbm`, `vf_resonate` (no room without a much bigger panel).

Needs one change to `f_panel_graph.js`: an inline mode with no open/close bar, scaled to its box.

## E (continued). Dial promotion and compaction

| # | Module | Now | Suggestion |
|---|---|---|---|
| E6 | `vf_vortex` | 2 dials, 7 boxes | dials for Cx, Cy, Falloff; depth amounts stay boxes |
| E7 | `vf_streak` | 1 dial, 4 boxes | dials: Length, Falloff, Color |
| E8 | `vf_glow` | 1 dial, 5 boxes | dials: Radius, Falloff, Color |
| E9 | `tf_glyph` | 1 dial, 5 boxes | dials: Grid, Scale, Thickness, Softness |
| E10 | `vf_lk` | 1 dial, 8 boxes | dials: Decay, Inject, Reach |
| E11 | `vf_erode` | 0 dials, 9 boxes | dials: Flow, Push, Speed. You chose all boxes earlier, so your call |
| E12 | `vf_resonate` | boxes on the first row | Angle becomes a dial (circular); Phase and Taps leave row 1 |
| E13 | `ngon` | 2 dials, 1 box on its own row | Scale as a third dial; panel gets shorter |
| E14 | `phasemag`, `convolve` | no dials | `phasemag`: Hybrid dial. `convolve`: menus on top, Gain / Mix bottom right |
| E15 | `sirds`, `tf_sharpen`, `tf_smooth` | one dial in a large panel | shrink `sirds`; the other two are fine |

Leave as they are: `separate`, `halftone`, `engrave` (deliberate grids).

## F. Same name, different concept (discuss before sharing a glyph)

| # | Name | What it means | Suggestion |
|---|---|---|---|
| F1 | `gain` | brightness (`gs`, `cgl`, `particles`); signed field strength, negative reverses (`branch`, `crack`, `rain`, `vf_repulse`, `vf_lk`, `fieldmap`, `axisflow`); effect amount (`glow`, `streak`, `prism`); audio trim | keep the name; two glyphs: level (ramp) and signed strength (arrows both ways) |
| F2 | `mix` in `gs` | how far a map steers feed and kill, not dry/wet | **rename** ("Map") |
| F3 | `strength` | `vf_chroma` intensity and `vf_potential` output scale are gain; `tensormap` and `aniso_blur` are tensor gain; `vf_seeds` is field influence | rename the first two to Gain; seeds to "Follow" |
| F4 | `decay` | `cmap`, `advect`, `lk`, `potential`: higher keeps **longer**. `vf_resonate`, `ca`, `sandpile`: higher fades **faster** | rename the second group ("Damp", "Fade") |
| F5 | `size` | grain, dot, drop, mark size; in `tf_strain` it is a read distance | rename `tf_strain` ("Span") |
| F6 | `scale` | grain fineness (`cgl`, `gs`, `ks`, `nematic`); zoom (`ngon`); scatter distance (`caustic`); derivative step (`fieldmap`, `vf_lk`) | keep fineness; `ngon` → Zoom, the step ones → Step or Span |
| F7 | `spread` | five meanings (chladni falloff width, jam smoothing, pendulum starting angles, flow perturbation, prism channel angle) | rename `jam` ("Smooth") and `vf_flow`; rest acceptable |
| F8 | `reach` | distance in most; `tf_hatch`'s `reach` is labeled "Length" | acceptable; match the name to the label in `tf_hatch` |
| F9 | `threshold` | a luma gate everywhere except `stipple`, where it is dither bias / displacement | rename `stipple` ("Bias") |
| F10 | `level` | picture threshold (`branch`, `crack`, `meander`, `halftone`); in `tf_blend` an on/off normalize | rename `tf_blend` ("Normalize") and make it a toggle |
| F11 | `speed` vs `rate` vs `dt` | one concept under three names | pick "Speed" for the label; leave the param names |
| F12 | `fill`, `tilt`, `hold`, `push`, `flow`, `drift` | each has unrelated meanings in two or more modules | different glyphs; renaming not worth it |

## G. Same concept, different or missing glyph

| # | Concept | Glyph to use | Fix |
|---|---|---|---|
| G1 | Mix | crossfade slider | has it: particles, rain, advect, ch, lk. Add to the other 11 |
| G2 | Gain, level kind | ramp bars | add to caustic, chladni, cgl, fn, gs, glow, prism, resonate, streak, convolve, grain, phasemag, warp, lbm |
| G3 | Speed | speed arrow | `vf_erode` uses a pulse glyph; missing on bitfield, ca, sandpile, splitscreen, wavetable, cgl, gs, ks, cmap |
| G4 | Angle | one "angle" glyph | four today (aim, hatch, half turn, none). Hatch for line angle, aim for a direction vector |
| G5 | Threshold | threshold | missing on chroma, dynamics, stamp |
| G6 | Softness | soft edge | weave uses feather; missing on grain, masonry, stipple, stamp |
| G7 | Cells | cell count | missing on bitfield, ca, sandpile, rivalry |
| G8 | Falloff | falloff | `vf_glow` uses feather; missing on chroma, streak, vortex_multi |
| G9 | Decay as persistence | persist | missing on cmap |
| G10 | Dry (drying) | fade tail | `crack` uses the speed arrow |
| G11 | Force / push from a field | push arrows | `jam` uses speed arrow; fluid and wave_field use deposit |
| G12 | Jitter | scatter | missing on grain, resonate |

## H. Defects spotted on the way (check in Max)

- **H1.** Controls past the panel edge (from rects): `cgl` Seed menu (right) and Gain dial (bottom), `convolve` Normalize
  (right), `firefly` Spread (bottom, 1 px).
- **H2.** Possible label or title collisions (from the drawing): `tf_glyph`, `tf_aniso_blur`, `vf_chroma`, `vf_seeds`,
  `vf_vorticity`, `caustic`, `lens`; titles on `ks`, `cgl`, `vf_resonate`, `tf_hatch`, `vf_split`.
- **H3.** `pendulum_field`: Reset sits under the Spread dial, on its glyph.
- **H4.** Casing: `chladni` labels are lower case (note, sharp, gain); `masonry` too.
- **H5.** `f_masonry` and `f_texrouter` do not reproduce from their definitions (`tests/build/drift_baseline.json`), so
  `masonry` needs reconciling before any layout change. `chladni_audio`, `util_matrix_2`, `util_profile` have no
  definition; I would leave them out of this pass.

## R. Rows: all glyphs or none (Matt, 2026-12-28)

If one dial or number box in a row has a glyph, every one in that row gets one. Menus, toggles and buttons are not
counted (Claude's reading). Rows that break it today, from the built patchers:

| Module | Controls in a mixed row that have no glyph |
|---|---|
| `caustic` | row 2: mix_pct, gain |
| `droste` | row 1: zoom, rotation |
| `halftone` | row 1: seed |
| `mobius` | row 1: rotate, zoom |
| `nematic` | row 2: defects, orbit |
| `splitscreen` | row 5: rings |
| `tf_aniso_blur` | row 2: strength |
| `tf_tensormap` | row 1: strength |
| `vf_glow` | row 2: gain, mix_pct, direction |
| `vf_prism` | row 2: gain, mix_pct |
| `vf_seeds` | row 2: field_priority, field_gain; row 3: size_mod, stretch_mod |
| `vf_streak` | row 2: gain, mix_pct, falloff |
| `vf_vortex` | row 2: cx, cy, cx_amt, cy_amt |
| `vf_vorticity` | row 1: step_n |
| `wavetable` | row 2: fm, pm, pwm |

Modules with no glyphs at all pass as they are. Check again after any move: putting Gain / Mix or a promoted control
into a row can mix it (G1 and G2 give Gain and Mix their glyphs).

**Menu labels** (Matt, 2026-12-28): a menu's label sits to its left, not above it.

**Widths** (Matt, 2026-12-28): three dials over four columns of number boxes are spread evenly,
and so are two over three (caustic, phasemag and repulse are three wide). Menus are widened when
there is room. Range selectors are not: they show only their arrow when closed (Vsynth convention).

## Suggested order

1. Builder: toggle and button skin (D), several title-bar toggles (C3), a menu row (M), inline graph (E).
2. Glyph and naming decisions (F, G).
3. Module by module: B, C, M, E, compaction; you look at a batch of panels at a time.
