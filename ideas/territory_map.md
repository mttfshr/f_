# Territory map (rewritten 2026-12-15)

## 1. Purpose

A chart of what f_ covers and what is nearby, to help Matt plan library development and coverage (Matt, 2026-12-15). It is not a statement of intent, a charter, or a set of rules: f_ is open-ended exploration of video synthesis and image generation (Matt, 2026-12-11), so the map shows what has been visited, what is near, and what is unvisited. It does not say what the library is for, and breadth is not a problem to resolve. Nothing in it admits or rejects a module. The audio modules are admittedly tacked on, and that is fine.

Status: 🔵 framing note. Every figure and placement below is offline (Claude, 2026-12-15); nothing was seen in Max. Anything marked **(inferred)** is Claude's own synthesis.

## 2. What exists

The Solvers, Cells, Patterns, Discrete Items and ∇ Fields rows follow the 2026-12-22 menu split; the other rows and totals are as of 2026-12-15. Counts are menu entries in `src/f_modules/menu.py` (74 entries; `package/patchers/` has 80 files, which include inner patchers and non-menu items). The grid columns are placements inferred from `axes_of_investigation.md` and `module-inventory.md`, not measured; "mostly" means exceptions exist.

| Menu family | n | Examples | Source (axis 1) | State (axis 3) | Field or object (axis 9) |
|---|---|---|---|---|---|
| Solvers | 13 | `f_ks`, `f_cgl`, `f_gs`, `f_nematic`, `f_wc`, `f_fn`, `f_rt`, `f_rivalry`, `f_vf_fluid`, `f_vf_lbm`, `f_vf_ch` | emergent | mostly self-sustaining | field; cgl and nematic hold defects as objects |
| Cells | 5 | `f_ca`, `f_rulerow`, `f_sandpile`, `f_substitution`, `f_bitfield` | emergent; bitfield and substitution authored | automata and sandpile hold state; bitfield stateless | field |
| Patterns | 3 | `f_chladni`, `f_quasi`, `f_wavetable` | authored | quasi stateless; wavetable stateless except Accumulate | field |
| Discrete Items | 7 | `f_grain`, `masonry`, `weave`, `stipple`, `f_vf_seeds`, `f_jam`, `f_particles` | derived; jam and particles emergent | stateless; jam and particles hold state | objects |
| ∇ Fields | 7 | `f_vf_vortex`, `fieldmap`, `flow`, `lk` | derived | stateless | field |
| ∇ Effects | 9 | `f_vf_warp`, `advect`, `streak`, `glow`, `f_caustic` | derived | stateless; caustic accumulates | field |
| Tensor | 7 | `f_tf_tensormap`, `smooth`, `axisflow`, `glyph`, `hatch`, `f_nematic` | derived; nematic emergent | stateless; smooth temporal | field; glyph and hatch draw objects |
| Space & Optics | 10 | `f_droste`, `mobius`, `poincare`, `lens`, `timemap`, `convolve`, `phasemag` | derived | stateless; timemap holds frames | field (warps) |
| Color / Tone | 7 | `f_tone_curve`, `crossover`, `dynamics`, `blend` | derived | mostly stateless; dynamics adapts | field |
| Print | 4 | `f_separate`, `halftone`, `engrave`, `f_vf_erode` | derived | stateless; erode temporal | field turned into objects (dots, lines) |
| Adapters | 3 | `f_singularities`, `f_vf_split`, `f_vf_stamp` | derived | stateless | field to objects |
| Utility | 5 | `f_lfo`, `f_util_*`, `f_texrouter` | authored (control) | n/a | neither |
| Audio | 3 | `f_a_ripple`, `f_a_decorrelate`, `f_a_purr` | n/a | n/a | neither; cannot join the texture chain |

The twelve axes (source, world-to-percept chain stage, state, coupling, dial type, fidelity, driver, overlay or system, field or object, scale, rhythm, legibility to a performer) are defined and placed in `ideas/axes_of_investigation.md`; axis 12 is the least supported (inferred from dial descriptions, needs Matt's hands).

## 3. Coverage

**Against Vsynth's gaps** (`vsynth_gaps.md`, dated 2026-06-09 and stale in parts; updated 2026-12-15):
- Texture analysis to control: partly filled (`f_util_profile`, `f_singularities`, `f_vf_lk`); the analysis family named in `f_util_analysis.md` is not complete.
- Temporal synthesis: the main fill. Solvers `f_ks`, `f_cgl`, `f_nematic`, `f_gs`, `f_wc`, `f_vf_fluid`, `f_vf_lbm`.
- Non-rectilinear geometry and coordinate transforms: Space & Optics (inferred as well covered; one parked gap, `f_apollonian`).
- Structured displacement field generators: the `f_vf_` family, the note's "interesting contribution".
- Color and tone: `vsynth_gaps.md` says f_ stays out of compositing and color, but that is the June 2026 view. Matt (2026-12-15): the Color / Tone modules (`f_blend`, `f_crossover`, `f_dynamics`, `f_tone_curve`) were made on purpose to address frustrations with Vsynth's color tooling, so they are not duplicates of anything in Vsynth and the family is a deliberate part of the coverage.

**Clusters (observations, from the axes placements):**
- Emergent sources sit at the matter-and-dynamics and percept stages, self-sustaining, spectral or local.
- Medium-stage modules (`f_halftone`, `f_vf_erode`, `f_engrave`) are derived and mostly stateless.
- One compress-and-transmit entry exists, `f_mosh`, as an idea only.

**Empty cells named by the axes note** (prompts, none implies yes): an emergent source at the medium or display stage; a derived `f_ks` driven by an image; a self-sustaining `f_halftone`; chain stages stacked on an emergent source.

**First look at the chained-stages cell (Matt, live, 2026-12-15):** `f_nematic` into `f_halftone` reads as a filter. A second pairing, `f_nematic` into `f_vf_erode` (the nematic schlieren as picture and terrain, the packed tensor through `f_tf_axisflow` as the vecfield; scratch patch `scratch/nematic_erode.maxpat`, gitignored), was run live by Claude in Max on 2026-12-15 by screenshots of Matt's open patch, not judged by Matt. Observed: with Feed 0.3 and Fade 0.02 the ink saturates (black under Darker, white under Lighter) within seconds; with Fade 0.3 the ink follows the schlieren as a lagging, slightly smeared copy, and no rivulets along the director were seen. The thickness outlet showed crescent streaks near the two cores under Lighter, Push 3, Flow 0 (one frame, not followed up). Follow-up the same day (Claude, screenshots, not judged by Matt): Feed 0 (one wash, the nematic left running) keeps the ink almost exactly the picture as it was at the wetting; the thickness outlet shows thin bright filaments and arcs at the two cores that stay with the cores. With Push 4, Lift 1, Flood 4, Dry 0.5 the ink is still the wetting picture and the thickness shows two crescents at the cores; with Push 0 the thickness outlet shows broad pigment instead, so the vecfield changes where the pigment sits but not the ink composite. Not tried: a frozen nematic, Then two scratch patches (`scratch/cgl_erode.maxpat`, `scratch/caustic_lens_pairings.maxpat`, gitignored) were run by Claude via screenshots, 2026-12-15, not judged by Matt. **cgl into erode** (cgl defaults, erode defaults, Feed 0, Wet): the thickness outlet starts as a fine web of pigment along the cgl's dark seams, then drains to near black in a few seconds; the ink stays the wetted cgl picture. Push 4, Lift 1, Flow 1.5 gave only sparse filaments and arcs in thickness and the same ink. Same result as the nematic: the vecfield moves the pigment but the visible ink is the picture. **caustic** (Mix 100, Gain 0.5, Scale 0.3, Edge Off): the isolated caustic layer is a real light-transport look the source does not have, overlapping translucent folded sheets, on both chains (cgl vecfield refracting the cgl picture; nematic director vecfield refracting the schlieren). The composite adds the sheets over the picture. This is the first pairing in this run that reads as more than a filter. Sweep (Claude, screenshots, same day): on the nematic chain Scale 0.13 gives small tight cells, 0.51 gives large folded sheets that, with Edge Off, leave bare black bands at the frame edge; Edge Wrap fills the frame evenly with overlapping sheets (the better setting for a full-frame look). On the cgl chain at Scale 0.61 the caustic layer is a faint fine haze that follows the cgl's hue, and the composite is the picture with slight speckle: the cgl field is too gentle at this gain to make strong folds, while the nematic director field does. Caveat: the patch's message boxes could not be clicked (my clicks carry the Command key), so the nematic ran at its panel defaults (a labyrinth pattern, not the two-defect preset). **lens** (aberration 0.66, distortion 0.66, modulation depths 0): a strong chromatic fringe and warp of the cgl picture; the modulation inlets take textures (the patch feeds the nematic schlieren to aberration and the cgl pattern to distortion), and their depths were 0, so only the plain lens acted. Rerun with the depths at 1 (Claude, screenshots, via a loadbang copy `scratch/caustic_lens_loaded.maxpat`, which also sets the two-defect nematic preset): the lens output changes from a smooth radial fringe and warp to a rippled, sheared warp with uneven color fringes that follows the textures. That reads as a texture-driven warp rather than a uniform filter, but I did not compare it against the textures frame by frame; whether it tracks the moving cores is not established. Matt decided 2026-12-15: the caustic pairing is worth pursuing, but new module development has higher priority than patching work (so chain tests wait behind module work). Matt, live, 2026-12-15: "the scratch patches looked fine" (no detail given on which patches or what was judged, so it does not settle the lens-tracking or caustic questions). With the two-defect nematic and Edge Wrap, the nematic caustic layer shows only a few sharp fold lines near the cores and large smooth regions, so the strong sheet look earlier came from the default labyrinth pattern, not the defect field. So far no sign that the solver adds structure to the ink beyond a lag or a frozen copy of the wetted picture. The Erode panel was left at its defaults (Feed 0, Fade 0.02).

**Axis-space coverage:** see `ideas/axis_placements.md` (66 modules placed on axes 1 to 5, 7 and 9; empty cells listed, with the notes that already point at them). Main findings, all inferred from Claude's placements: no emergent module outside matter and percept; light, camera and display modules are all stateless; medium has no self-sustaining module; motion is a driver once; no processor has a regime dial; no emergent object system.

**Thin spots (inferred from counts):** Adapters (3) and Audio (3) are the smallest families; Print has 4. Producer-dependent modules (vecfield and tensor) render nothing alone and no doc names a default source for them.

## 4. Idea stock

`ideas/` has 86 notes with a `status:` header (grep 2026-12-15): 25 concept, 17 built, 16 research, 10 superseded, 8 parked, 7 building, 3 process. The unbuilt concept, research and parked notes group as follows (themes from the headers; grouping is Claude's, inferred):

| Cluster | Notes | Held by |
|---|---|---|
| More generators on the stepper | `f_excitable`, `f_turing`, `f_swift`, `f_ca`, `f_lc_panel`, `f_nematic_sphere`, `phenomena_survey`, `visualpde_survey` | `P-pattern-gen`: reopens when Matt wants another generator |
| Optics and light | `f_lumia`, `f_sparkle`, `f_adapt`, `f_deflicker`, `f_anamorph_unnamed`, `spectral_rainbow_colormap`, `lut_curve_and_color_controls`; parked `f_raster`, `f_vf_glass` | per note (several overlap Vsynth) |
| Geometry | `f_conformal_fill`, `f_sharmonics`, `f_cymascope`, `circular_screen`; parked `f_apollonian`, `vecfield_aware_uv_warps` | `P-moebius-tiling`, `P-uv-vecfield` |
| Vecfield and tensor operators | `f_vf_channelmap`, `f_vf_smear`, `f_tf_backlog`; parked `f_vf_mix`, `f_vf_temporal_smooth`, `shared_tensor_vecfield_operators` | `P-tensor-vecfield-ops`: a chain needs one |
| Marks and placement | `f_grain_size_mod`, `seed_distribution_beyond_grid`, `voronoi_vs_texture_bombing`, `point_readers_downstream`; parked `f_peaks_spike` | `P-cores-sibling-reader` |
| Utilities and UI | `f_util_compound_dial`, `mod_depth_ui_density`, `m4l_ui_design` | `G-ui-density`, `G-m4l` |
| Audio | `f_a_breath_phase`, `f_a_purr_realism_research` | `G-audio` closed; nothing heard |
| Time | `f_loop_to_cycle` | `P-feasibility` |

## 5. Open questions (for Matt; answer, skip or reword)

**Coverage**
1. Is any family thinner than you want it (section 3: Adapters, Audio, Print)?
2. Should a producer-dependent module (vecfield, tensor) get a built-in test source, or is rendering nothing alone fine?
3. Color / Tone answers frustrations with Vsynth's color tooling. Which of those frustrations are still open (`lut_curve_and_color_controls.md` notes there is no LUT curve and that `f_tone_curve` is a three-band lift)?

**Territory**
4. Which empty cell is worth visiting next: emergent at the medium stage (Liesegang and thin-film ideas in `phenomena_survey.md`), a derived `f_ks`, or an emergent source through a camera or medium?
5. The stepper serves `f_gs`, and `f_excitable` and `f_turing` are not built. Stay with that cluster, or move to another?
6. Of the clusters in section 4, do you want to look at one together before choosing, or pick one thread at a time?

**Axes**
7. Do all twelve axes earn their place, or do some collapse (for example 3 state and 11 rhythm)? Axis 8 (overlay or system) is descriptive only: keep it as a column or drop it?
8. Axis 12 needs your hands: which two or three modules would you play to fill that column?

**Forks that shape other work**
9. `G-weave-scope`: what is `f_weave`, and is the name right? (Its clear condition is not met: the row still lists a decision of Matt's.)
10. `P-mod-textures`: is the convention settled, or does it need more work (tags, dedicated inlets)?
11. Mode versus sibling forks: Voronoi vs bombing, `f_halftone` vs `f_dither_grain`, glow afterimage, caustic sheets. Any to decide now?

**Audio**
12. The audio modules are built and unheard. Leave them as they are, or schedule a listening session?

## 6. Context (short)

- The lines "the field is the shape, the consumer is the character" and "solvers, not filters" are observations made after the fact (`library-characteristics.md`), not design rules (Matt, 2026-12-11).
- `media_artifacts_map.md` records a sensibility about looks Matt has seen a lot of and finds a little cliche (tape hiss, scanlines, VHS bars). It is not a filter on what gets built.
- Menu: rewritten to the eleven families 2026-12-11, "much better this way" (Matt). Axes 9 to 12 placements "feel good" (Matt, 2026-12-11).

## Sources

Read directly (Claude, offline, 2026-12-15): `ideas/axes_of_investigation.md`, the `ideas/*.md` front matter (theme, status, axes, summary of 86 notes), `src/f_modules/menu.py`, `.specify/gates.md` rows named above, `HANDOFF.md`, `.specify/plan.md`. The family grid and the gap list draw on `docs/f-reference/module-inventory.md` and `ideas/vsynth_gaps.md`, both read earlier and refreshed in the 2026-12-15 doc refresh. The 2026-12-11 draft also used 13 unverified agent digests (`scratch/ideas_digest/`); this version does not rely on them. The earlier draft is in git history (`git show 77bc15de:ideas/territory_map.md`).
