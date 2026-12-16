---
theme: simulation
status: research
checked: 2026-12-15
summary: Claude's inferred placement of 66 texture modules on axes 1 to 5, 7 and 9, with the empty cells and blind spots. Read by build/axis_coverage.py. Not tried in Max.
axes: n/a
---

# Axis placements and blind spots (2026-12-15)

Where the 66 texture modules sit on the original axes, and which coordinates are empty. It answers one question from `territory_map.md`: what parts of the axis space have nothing in them. Sibling of `axes_of_investigation.md` (the axes) and `territory_map.md` (the map).

**Status: Claude's judgments, offline, from `docs/f-reference/module-inventory.md` descriptions; not from the module docs, not seen in Max. Many placements are arguable** (a few arguable ones are listed under "Caveats"). An empty cell is a place nobody has put anything, not a place something should go. The axes are a lens, not a rule (`axes_of_investigation.md`).

Scope: the 66 menu entries in the nine texture families. The 5 Utility and 3 Audio entries are left out (control and audio, not on the texture chain). Axes 5 (dial), 7 (driver) and 9 (field or object) are included beside 1 to 4; axes 6, 8, 10, 11 and 12 are not (6 and 8 are judgment axes; 10 to 12 are placed by family in `axes_of_investigation.md`).

Regenerate the counts with `build/py.sh build/axis_coverage.py`; it reads the table below, so correcting a placement here corrects the counts.

## Codes

- **Source:** authored, derived (read from an input), emergent (the system's own dynamics).
- **Stage:** matter (matter and dynamics), light, camera, medium, display, percept, or signal (beside the chain: a signal operation, not a model of something upstream).
- **State:** 0 stateless, 1 frame memory or accumulation over frames, 2 self-sustaining.
- **Coupling:** pt (per pixel, including a UV remap), loc (a neighborhood, stencil or path along the field), glob (spectral or whole-frame).
- **Dial:** attribute (size, color, amount) or regime (a bifurcation-style dial that changes the kind of behavior).
- **Driver:** none (params only), texture, field (needs a vecfield or tensor), motion (frame-to-frame change).
- **Rep:** field or object.

## Placements

| Module | Family | Source | Stage | State | Coupling | Dial | Driver | Rep |
|---|---|---|---|---|---|---|---|---|
| `f_bitfield` | Patterns | authored | signal | 0 | pt | attribute | none | field |
| `f_chladni` | Patterns | authored | matter | 0 | pt | attribute | none | field |
| `f_cgl` | Patterns | emergent | matter | 2 | glob | regime | none | field |
| `f_gs` | Patterns | emergent | matter | 2 | loc | regime | none | field |
| `f_ks` | Patterns | emergent | matter | 2 | glob | regime | none | field |
| `f_nematic` | Patterns | emergent | matter | 2 | loc | regime | none | field |
| `f_particles` | Patterns | derived | matter | 2 | loc | attribute | field | object |
| `f_quasi` | Patterns | authored | signal | 0 | pt | attribute | none | field |
| `f_wave_field` | Patterns | emergent | matter | 2 | glob | attribute | texture | field |
| `f_wavetable` | Patterns | authored | signal | 1 | pt | attribute | texture | field |
| `f_wc` | Patterns | emergent | percept | 2 | loc | regime | none | field |
| `f_vf_ch` | ∇ Fields | emergent | matter | 2 | glob | regime | field | field |
| `f_vf_fieldmap` | ∇ Fields | derived | signal | 0 | loc | attribute | texture | field |
| `f_vf_flow` | ∇ Fields | derived | signal | 0 | pt | attribute | texture | field |
| `f_vf_fluid` | ∇ Fields | emergent | matter | 2 | glob | attribute | field | field |
| `f_vf_lbm` | ∇ Fields | emergent | matter | 2 | loc | attribute | texture | field |
| `f_vf_lk` | ∇ Fields | derived | signal | 1 | loc | attribute | motion | field |
| `f_vf_repulse` | ∇ Fields | derived | signal | 0 | loc | attribute | texture | field |
| `f_vf_vortex` | ∇ Fields | authored | signal | 0 | pt | regime | none | field |
| `f_vf_vortex_multi` | ∇ Fields | authored | signal | 0 | pt | attribute | none | field |
| `f_vf_vorticity` | ∇ Fields | derived | signal | 0 | loc | attribute | field | field |
| `f_vf_advect` | ∇ Effects | derived | matter | 1 | loc | attribute | field | field |
| `f_caustic` | ∇ Effects | derived | light | 0 | loc | attribute | field | field |
| `f_vf_chroma` | ∇ Effects | derived | camera | 0 | pt | attribute | field | field |
| `f_vf_glow` | ∇ Effects | derived | camera | 0 | loc | attribute | field | field |
| `f_vf_potential` | ∇ Effects | derived | signal | 1 | loc | attribute | field | field |
| `f_vf_prism` | ∇ Effects | derived | light | 0 | pt | attribute | field | field |
| `f_vf_resonate` | ∇ Effects | derived | signal | 0 | loc | attribute | field | field |
| `f_vf_streak` | ∇ Effects | derived | camera | 0 | loc | attribute | field | field |
| `f_vf_warp` | ∇ Effects | derived | signal | 0 | pt | attribute | field | field |
| `f_tf_tensormap` | Tensor | derived | signal | 0 | loc | attribute | texture | field |
| `f_tf_smooth` | Tensor | derived | signal | 1 | pt | attribute | texture | field |
| `f_tf_sharpen` | Tensor | derived | signal | 0 | pt | attribute | texture | field |
| `f_tf_axisflow` | Tensor | derived | signal | 0 | pt | attribute | texture | field |
| `f_tf_aniso_blur` | Tensor | derived | camera | 0 | loc | attribute | texture | field |
| `f_tf_glyph` | Tensor | derived | display | 0 | pt | attribute | texture | object |
| `f_tf_hatch` | Tensor | derived | medium | 0 | loc | attribute | texture | object |
| `f_grain` | Discrete Items | derived | medium | 1 | pt | attribute | texture | object |
| `f_masonry` | Discrete Items | authored | signal | 0 | pt | attribute | none | object |
| `f_vf_seeds` | Discrete Items | derived | signal | 0 | pt | attribute | field | object |
| `f_stipple` | Discrete Items | derived | medium | 0 | pt | attribute | texture | object |
| `f_weave` | Discrete Items | authored | signal | 0 | pt | attribute | texture | object |
| `f_convolve` | Space & Optics | derived | camera | 0 | glob | attribute | texture | field |
| `f_droste` | Space & Optics | derived | signal | 0 | pt | attribute | texture | field |
| `f_lens` | Space & Optics | derived | camera | 0 | loc | attribute | texture | field |
| `f_mobius` | Space & Optics | derived | signal | 0 | pt | attribute | texture | field |
| `f_ngon` | Space & Optics | derived | signal | 0 | pt | attribute | texture | field |
| `f_phasemag` | Space & Optics | derived | signal | 0 | glob | attribute | texture | field |
| `f_poincare` | Space & Optics | derived | signal | 0 | pt | attribute | texture | field |
| `f_sirds` | Space & Optics | derived | display | 0 | pt | attribute | texture | field |
| `f_stereo` | Space & Optics | derived | display | 0 | pt | attribute | texture | field |
| `f_timemap` | Space & Optics | derived | signal | 1 | pt | attribute | texture | field |
| `f_blend` | Color / Tone | derived | signal | 0 | pt | attribute | texture | field |
| `f_channel_grader` | Color / Tone | derived | signal | 0 | pt | attribute | texture | field |
| `f_crossover` | Color / Tone | derived | signal | 0 | loc | attribute | texture | field |
| `f_dynamics` | Color / Tone | derived | signal | 1 | pt | attribute | texture | field |
| `f_hue_processor` | Color / Tone | derived | signal | 0 | pt | attribute | texture | field |
| `f_luma_processor` | Color / Tone | derived | signal | 0 | pt | attribute | texture | field |
| `f_tone_curve` | Color / Tone | derived | signal | 0 | pt | attribute | texture | field |
| `f_engrave` | Print | derived | medium | 0 | loc | attribute | texture | object |
| `f_vf_erode` | Print | derived | medium | 1 | loc | attribute | texture | field |
| `f_halftone` | Print | derived | medium | 0 | pt | attribute | texture | object |
| `f_separate` | Print | derived | medium | 0 | pt | attribute | texture | field |
| `f_singularities` | Adapters | derived | signal | 0 | loc | attribute | field | object |
| `f_vf_split` | Adapters | derived | signal | 0 | pt | attribute | field | field |
| `f_vf_stamp` | Adapters | derived | signal | 0 | pt | attribute | texture | field |

## What the counts show

Counts come from `axis_coverage.py` on the table above (66 modules).

**One axis at a time**
- Source: 49 derived, 9 emergent, 8 authored. Analog-style authored synthesis lives in Vsynth.
- Stage: signal 36, medium 7, camera 6, matter 11, display 3, light 2, percept 1.
- State: 47 stateless, 9 frame memory, 10 self-sustaining.
- Driver: motion appears once (`f_vf_lk`), audio and control never in the texture modules.
- Dial: regime dials on 7 modules: six emergent solvers and `f_vf_vortex`.
- Rep: 11 objects, 55 fields.

## Unpopulated coordinates

Each line is an empty (or nearly empty) cell, with any idea note or gate that already points at it (per the note headers and `gates.md`; not re-read in full).

**Source by stage**
- **Emergent at light, camera, medium or display: 0.** All 9 emergent modules sit at matter (8) or percept (1: `f_wc`). Notes aimed here: `f_lumia` (emergent light, concept), `f_vf_glass` (emergent light, parked: Vsynth already covers it), `f_lc_panel` (display, concept), thin-film and Liesegang in `phenomena_survey.md` (medium, no note of its own).
- **Authored at any stage but signal: only `f_chladni` at matter.**
- **Derived at percept: 0.** `f_adapt` (concept) would sit here; `f_dynamics` covers plain habituation (per that note) and is placed at signal.

**Stage by state**
- **Light, camera and display are entirely stateless** (2, 6 and 3 modules). No lens, sensor, phosphor or display model keeps history: no afterimage, bloom decay, persistence or sensor lag.
- **Medium has no self-sustaining module** (5 stateless, 2 frame memory: `f_vf_erode` and `f_grain`). The two ink and paper dynamics notes (thin-film, Liesegang) would go here.
- **Matter has 1 stateless and 1 frame-memory module among 11**; the self-sustaining cell is full.

**Source by state**
- **Derived and self-sustaining: 1** (`f_particles`). An input-driven system that keeps running after the input stops, other than particles and the force-stirred solvers, is thin: `f_lc_panel` is the nearest note.
- **Emergent and stateless: 0** (consistent: emergent means it runs).

**Driver**
- **Motion-driven: 1** (`f_vf_lk`). Nothing else reads frame-to-frame change as its input signal (`f_dynamics` and `f_timemap` hold history but are driven by texture).
- **Audio-driven textures: 0.** `f_cymascope` (the audio front end for the wave solver) is a concept note; `f_a_breath_phase` drives a generator's phase from a mic.
- **Control-signal-driven: 0** in these 66 (control lives in Utility).
- **Emergent sources that respond to an input image: 4** (`f_wave_field`, `f_vf_lbm` by texture; `f_vf_ch`, `f_vf_fluid` by field); the other 5 take no image by default (`f_gs` and `f_wc` have an optional map or pulse).

**Coupling**
- **Spectral or global: 7**, five of them solvers. Image processors that work in the frequency domain are 2 (`f_convolve`, `f_phasemag`). The cross-synthesis drafts (`f_vocoder`, `f_freqshift`; `G-cross-synth`) would add to that.
- **Frame memory with global coupling: 0.** No temporal spectral processor.
- **Self-sustaining with per-pixel (pointwise) coupling: 0.** All 10 self-sustaining modules couple to neighbors or the whole frame; none is a field of independent oscillators. Idea: the pendulum field (a double pendulum in each pixel, with an optional coupling dial) in `ideas/gap_area_module_ideas.md`.
- **Light stage coupling:** 2 modules, both need a vecfield (`f_caustic`, `f_vf_prism`); a light module that works from a plain texture is 0 (`f_sparkle`, `f_lumia` are concepts).

**Dial**
- **A regime dial in a processor (derived source): 0.** All 6 modules with a regime dial are emergent solvers; `f_vf_vortex` (authored) is the seventh. The axes note asks which processors would be more interesting with a regime dial; none has one.

**Representation**
- **Emergent objects: 0.** The 11 object modules are derived (9) or authored (2). Particles (`f_particles`) is the only object system with its own state, and it is driven by a field. `field_object_bridge.md` and `f_peaks_spike.md` (parked) cover reading objects out of a field.
- **Objects at light, camera, percept: 0.** Objects sit at medium (5), signal (4), matter (1) and display (1).

## Thin spots by count (not empty, but one module deep)

Percept stage: `f_wc`. Motion driver: `f_vf_lk`. Light stage: 2 modules, both field-driven. Display stage: 3, all geometric or glyph (`f_sirds`, `f_stereo`, `f_tf_glyph`); none models a display's own behavior (the notes `media_artifacts_map.md` and `f_raster` cover that territory, the latter shelved).

## Blind spots outside the axes (inferred)

The axes only describe what they were written to describe. Things the placements cannot show:
- **Dimensionality:** every module is a 2D texture. Volumes, meshes and 3D objects have no axis here (`f_stereo` and `f_sharmonics` touch the sphere only as a screen).
- **Determinism:** nothing records whether a module is deterministic or random. `f_util_vary` and noise inputs are the nearest.
- **Output target:** the circular-screen note (`circular_screen.md`) treats the display as a constraint; no axis does.
- **Live performance versus offline:** axis 12 (legibility) is the only nod, and it is not placed here.

## Caveats

- Several placements are arguable: `f_vf_advect` (matter, frame memory) could be medium; `f_grain` and `f_stipple` are at medium because of the film-grain and halftone vocabulary; `f_convolve` is at camera (a point-spread function); `f_vf_erode` is frame memory, not self-sustaining, because it needs a feed or a wetting action; `f_nematic` coupling is local (inferred; its flow solver may be spectral). `f_vf_fluid` is derived or emergent depending on whether the force input counts (`axes_of_investigation.md`).
- The coupling column was assigned from descriptions, not from reading the codeboxes.
- `signal` holds 36 of 66 modules, so "stage" is least informative there; it hides differences among warps, color ops, field ops and renderers.

## Sources

`docs/f-reference/module-inventory.md` (per-module descriptions, read 2026-12-15), `ideas/axes_of_investigation.md` (axis definitions), `src/f_modules/menu.py` (the 66 entries), the `ideas/*.md` headers (notes named above, read 2026-12-15 as theme, axes and summary lines only), `.specify/gates.md` (rows named). Nothing was seen in Max.
