# Ideas Index

_Created: 2026-09-17; last brought current 2026-11-30 (127 notes plus three scripts: `type_dots.js`,
`f_cgl_spike.py`, `f_nematic_spike.py`). Statuses were reconciled that day against each note's own status
line, `.specify/plan.md` and `.specify/gates.md`; the notes added 2026-11-27 to 11-29 sit under Simulation & physics
research and Standalone research._ A refresher map of `ideas/` so you don't have
to reread everything to remember where a thread stands. Grouped by theme, not
date. Each entry: one-line gist + status. When a file's own status line is
more precise than what's here, trust the file — this index is a pointer, not
a replacement.

**Status shorthand:** 🟢 built/shipped · 🟡 specced or scratch-verified,
mid-build · ⚪ concept only, not started · 🔵 research/analysis note, not a
module proposal · 🧰 process/infrastructure/convention

Maintenance note: this index isn't auto-generated. When you add, retire, or
substantially move a file in `ideas/`, update its entry here too.

---

## Active right now

- **[f_tensorfield.md](f_tensorfield.md)** 🟡 — The tensor family hub (details under
  Vector field family below). Seven `f_tf_` modules built and bench-verified; the open
  items are tier-3 live-feel gates and Q16/Q17.
- **[f_a_spectral_ripple.md](f_a_spectral_ripple.md)** 🟡 — Cross-frequency
  de-correlating tinnitus stimulus generator (Yukhnovich et al. 2025). T1–T7
  verified; shipped as `package/patchers/f_a_ripple.maxpat` and, as the `pfft~`
  processor `f_a_decorrelate` (PM un-scoped for v1, ADR-4). Both were rebuilt
  2026-11-16 on the audio archetypes and have reference docs (`docs/f-reference/`), but
  nothing has been heard in Max since the rebuild, so both are still ⚠ in the README
  (per `.specify/plan.md`, Owed to Matt). Open: Matt's Max checks (`f_a_ripple` T013,
  `f_a_decorrelate` T016 and T024), a helpfile (none yet), `f_a_ripple` T002 (checkhearing comparison).
- **[f_a_build_process.md](f_a_build_process.md)** ⚪ — Can `build_patcher.py` extend
  to `f_a_` (audio) modules, or does audio need its own builder? Analysis done
  (UI-grid half reusable, `gen_subpatcher`/`pix_box` half is not). **The wider
  audio-integration question was TABLED 2026-10-18 and then answered by building:** the
  `G-audio` gate closed 2026-11-16 when the audio archetypes (A to D) were built into
  `build_patcher.py` (per `.specify/gates.md` and `.specify/plan.md`; the note's own status line still says
  "Scoped, not started"). The module bench treats `f_a_*` as XFAIL; two `f_a_` modules fail the contract
  bench (per HANDOFF known failures). Read the note as the analysis that preceded the build.

## Audio modules (`f_a_` prefix)

- **[f_a_purr.md](f_a_purr.md)** 🟡 — Fully parametric cat-purr synthesis
  (glottal click → pulse train → breath cycle → resonance → behavioral
  scheduler, 6 layers). Layers 0–2/4 + resonator verified in scratch. Q2, Q4,
  Q6, Q7 still open. Built as `f_a_purr` 2026-11-16 on the audio archetypes (⚠ in the README: not
  yet heard in Max, T047); it has no reference doc yet. First `f_a_` module; established the prefix.
- **[f_a_purr_realism_research.md](f_a_purr_realism_research.md)** 🔵 — Web research (2026-11-03) on making
  the purr more cat-like (acoustics and voice science); supports `f_a_purr.md`; nothing here is verified by ear.
- **[f_a_breath_phase.md](f_a_breath_phase.md)** ⚪ — Input utility: read
  wearer's breathing (contact mic/piezo, plain `adc~`, no MIDI bridge needed)
  and drive a downstream generator's phase directly. Pure ideation, no signal
  chain built.
- **[f_a_spectral_ripple.md](f_a_spectral_ripple.md)** — see Active above.
- **[f_a_build_process.md](f_a_build_process.md)** — see Active above.

## Vector field family (`f_vf_*`, `f_vecfield`)

- **[vector_field_math_concepts.md](vector_field_math_concepts.md)** 🔵 —
  Concepts pulled from re-reads of the Wikipedia vector-field and tensor-field
  articles, each paired with where it might cash out in `f_`: singularity
  index as an explicit control (ties to Poincaré–Hopf/hairy-ball on the
  circular-screen domain), central fields as their own simple generator mode,
  Helmholtz gradient/curl decomposition, streamline vs. pathline vs.
  streakline as a user-facing toggle (reframes `f_vf_smear`'s LIC candidate),
  the Lie bracket as a zero-build composition experiment, whether UV warpers
  (`f_droste`/`f_mobius`/`f_poincare`) transform a piped-through vecfield
  correctly or just resample it (possible latent bug, cheap to check),
  conservative-field path-independence as a free NumPy correctness test,
  deliberate finite-time blow-up as a design axis, tensor fields
  (glyph/ellipse visualization, unoriented line fields, anisotropic
  structure-aware blur, photoelastic stress-fringe optics) as the next rung
  up from vector fields, Tissot's indicatrix as a distortion diagnostic for
  the UV warpers, the Jacobian determinant as adaptive anti-aliasing
  (possible way around `line_edge_antialiasing.md`'s GenExpr-derivatives
  block), the covariant derivative as a correctness warning for
  `f_sharmonics`/circular-screen gradient work, and authoring UV distortion
  from a metric tensor instead of a closed-form transform. Research notes,
  not specs — cross-reference before building any of them.
- **[f_vecfield.md](f_vecfield.md)** 🟢 — The family's type contract (float32,
  RG=XY, 0.5=zero) and roadmap hub. The roadmap
  sections predate most of the build-out: since then `f_vf_flow`, `f_vf_fluid`,
  `f_vf_repulse`, `f_vf_lk` (sources) and `f_vf_glow`, `f_vf_advect`,
  `f_vf_prism`, `f_vf_potential`, `f_vf_split` (consumers) joined the originals
  (`f_vf_vortex(_multi)`, `f_vf_fieldmap`, `f_caustic`, `f_vf_warp`, `f_vf_streak`).
  The README Patches table is the current module list. `f_vf_vorticity` was paused and is now shipped
  (README row, no ⚠; its record moved from `.specify/paused/` to `.specify/f_vf_vorticity/` 2026-11-30, Matt); `f_vf_chroma` is still paused (gate
  `P-vf-chroma`, ⚠ Paused in the README).
- **[f_tensorfield.md](f_tensorfield.md)** 🟡 — Tensor field family hub (sibling to
  `f_vecfield.md`): status of the seven built `f_tf_` modules, decisions, live open
  questions (Q12-Q17) and the vecfield-consumer audit. The active working doc.
- **[f_tf_backlog.md](f_tf_backlog.md)** 🟡 — The tensor family's unbuilt candidates (mix,
  glint, jacobian, motion, hessian, authored, metric, ...) with entry conditions, v2 ideas
  for built modules, and what chains A-D still miss.
- **[f_tf_research.md](f_tf_research.md)** ⚪ — Stable evidence for the tensor family: the
  tensor-native test, prior art, the jit.fx platform audit, kuwahara, and GPU/decode facts
  from the builds.
- **[shared_tensor_vecfield_operators.md](shared_tensor_vecfield_operators.md)** 🔵 —
  Analysis (2026-10-18), no decision: can one module take a tensor or a vecfield? Yes for
  operators that are arithmetic about a neutral (smooth, mix; the only per-kind difference
  is the neutral value and the unconnected-input guard), no for sharpen and other type
  algebra; geometric warps share the Jacobian but not the transformation law. Packed
  tensor (outlet 1) is not linear, so it is never a candidate. Weighs four ways to pick
  the kind (menu, two inlets, wire tag, shared source with two builds). Matt's answers
  (kind set once; a leaning, not a ranking, toward general tools) leave one module with a
  `kind` menu vs shared source undecided: it turns on how many modules would share, and
  prefix, label and dot questions are open. Vecfield twins tabled, a vecfield
  arrow view wanted. Nothing built or run.
- **[f_vf_seeds.md](f_vf_seeds.md)** 🟢 — Built. Discrete-item generator: marks at
  hash-stable seed points, oriented by an incoming vecfield (wind-barb/ink
  look). Reference implementation for the discrete-item family's inlet
  architecture and "identity coordinate" output. Evolution 3 (color-driving
  texture, which absorbed `f_dither_grain`) shipped; the idea note is the
  original capture.
- **[f_vf_mix.md](f_vf_mix.md)** ⚪ — Infrastructure: blend two vecfields
  (additive / crossfade) before a consumer. Not built; build when a real
  chain needs it.
- **[f_vf_channelmap.md](f_vf_channelmap.md)** ⚪ — Reinterpret any two
  texture channels directly as vecfield XY (no gradient math) — inverse of
  `f_vf_split`. Supersedes and absorbs the deleted `f_vf_normal.md`.
- **[f_vf_lk.md](f_vf_lk.md)** 🟢 — Derive a vecfield from
  motion between frames. Built as Lucas-Kanade (confidence-gated, aperture-problem
  fill, two outlets). The note is the pre-build idea plus the record of the cheap
  frame-diff approximation being **tested and ruled out** (2026-07-17, structural
  reason: gradient-of-a-trail points the wrong way, not a tuning problem).
- **[f_vf_smear.md](f_vf_smear.md)** ⚪ — True continuous streamline blur
  (fixes the visible discrete-sample banding in `f_vf_streak` at long
  lengths). LIC single-pass or multipass-iterative; LIC flagged as the
  cheaper first prototype.
- **[f_vf_temporal_smooth.md](f_vf_temporal_smooth.md)** ⚪ — Parked:
  frame-to-frame inertia/lag applied to any vecfield (one-pole lowpass, but
  per-vector). Deliberately spun out of `f_vf_advect` rather than becoming its
  3rd outlet. (Its tensor-side sibling `f_tf_smooth` is built.)
- **[f_vf_emulsion.md](f_vf_emulsion.md)** ⚪ — Surfaced 2026-09-29: two materials
  (oil and smoke) in one flow, sharpened to "what happens when they collide and
  begin to mix" as a vecfield problem rather than image compositing. Would be a
  **fork of `f_vf_fluid`**, not a v2: the solver's parameters live in real space
  (`force`, `dt`, `gain`, cheap to vary per pixel) and in the spectral stage
  (structural). Idea only, not specced, not named. **Direction changed
  2026-10-27: now a separate module, see `f_vf_ch.md`; this file is the
  analysis record.**
- **[f_vf_ch.md](f_vf_ch.md)** 🟢 — **Built 2026-10-28, live-checked, name confirmed.** Immiscible
  two-fluid phase field (Cahn–Hilliard) that **requires two upstream velocity
  vecfields**, one per phase, each from its own `f_vf_fluid` with its own
  viscosity, and blends them by φ; stage 2 adds nudge and force outlets.
  Separate module, not a fork. Spec and record in
  `.specify/stable/f_vf_ch/`, reference `docs/f-reference/f_vf_ch.md`. Cost about
  3.7 ms at 1080p for this module alone (two Fluids not measured). Two-way coupling
  (stage 2) is not built and needs an untested cross-module feedback cycle.
- **[f_vf_stamp.md](f_vf_stamp.md)** 🟢 — **2026-10-27 (was `f_splat`); renamed `f_vf_stamp` 2026-11-05.** Now a gated stamping tool (texture + vecfield in). **Built 2026-11-05** (`docs/f-reference/f_vf_stamp.md`). A triggered drop:
  an ink blot texture plus a matching impulse vecfield, as a stateless pulse
  whose persistence is left to `f_vf_advect` and `f_vf_fluid`. The impulse needs
  curl (swirl or dipole), or `project = 1` removes it. Idea only; stateless
  versus held slots is open.
- **[f_vf_wilson_cowan.md](f_vf_wilson_cowan.md)** ⚫ — **Superseded 2026-10-25** by `f_wc` ([f_wc.md](f_wc.md)).
  Was **built 2026-10-23** as the FFT-chain `f_wc_fft`: a noise-sustained Wilson-Cowan generator (the settled Rule/
  Ermentout-Cowan model, G1), one shared DFT chain for both fields, the inverse
  retinotopic map in the render stage, the raw-additive drive inlet making
  hallucination ↔ imprint a single dial (G3). Reference doc
  `docs/f-reference/superseded/f_wc_fft.md` (archive); the four-form-selector original pitch was pruned by the
  region-map finding (there are no separable stable forms).
- **[f_weave_orientation_blend.md](f_weave_orientation_blend.md)** ⚫ — **RESOLVED
  2026-10-13 (ship both), then SUPERSEDED 2026-11-01: the vecfield inlet, `field_amount`
  and `fix_blend` were removed from `f_weave`** (`G-weave-scope` Q1). Kept as the record
  of the A/B (vector-add + renormalize against a true `atan2` angular blend).
- **[dry_wet_gain_and_novel_field_outlet.md](dry_wet_gain_and_novel_field_outlet.md)**
  🧰 — Design discussion (no module chosen yet): reframe additive-layer
  modules (`f_vf_glow/chroma/prism/streak`, `f_caustic`) with separate `gain`
  (can exceed 1.0) + `mix` (0–100% crossfade) controls, vs. the true
  replacement-shape modules (`f_mobius/droste/lens/warp`) which already map
  cleanly to `mix(src, processed, wet)`. "Add a vecfield 3rd outlet" idea
  scoped but unresolved. The gain/mix rollout is per-module and still open in
  places: `f_grain` closed the question 2026-10-09 (T003); `f_vf_warp` T052 asks the
  same thing and was open at the 10-11 gates digest, so that precedent may answer it.

## Conformal / non-Euclidean geometry

- **[vecfield_aware_uv_warps.md](vecfield_aware_uv_warps.md)** ⚪ — Carry a piped-through vecfield correctly through
  `f_mobius` (complex division; conformal) and `f_droste` (2x2 Jacobian solve; never conformal) instead of resampling
  it unmodified. Both characterized, spec drafted (`.specify/f_mobius_vecfield/spec.md`); parked 2026-10-20, gated on a
  concrete use case.
- **[circular_screen.md](circular_screen.md)** 🔵 — Framing doc: the circular
  projection screen as a formal constraint, not just a display target. Three
  directions: stereographic (`f_stereo`, built), spherical harmonics
  (`f_sharmonics`, planned), Poincaré disk (`f_poincare`, planned).
- **[droste_singularity.md](droste_singularity.md)** 🔵 — Explains the shadow
  shape at droste's center: the innermost log-polar tile-boundary seam, which
  is simultaneously a Nyquist/sampling-rate isocontour. Directly informs
  `f_poincare`'s and `f_raster`'s design (supersampling shrinks the zone but
  can't eliminate it).
- **[f_poincare.md](f_poincare.md)** BUILT 2026-11-07 (`.specify/stable/f_poincare/`,
  `docs/f-reference/f_poincare.md`) — Poincaré disk hyperbolic tiling as a texture
  processor: Whole / Sliver folds, live {p,q}, a hyperbolic camera. Shares Möbius-transform
  DNA with `f_mobius`/`f_stereo`. Vecfield-aware version parked (`P-uv-vecfield`); the
  fractal sibling `f_apollonian` stays paused. What the build taught for `f_apollonian` and
  `f_conformal_fill`: `f_poincare_lessons.md`.
- **[f_apollonian.md](f_apollonian.md)** ⏸ PAUSED (`.specify/paused/`, same
  algebra bug as `f_poincare`) — Apollonian gasket via iterated
  circle inversion; shares a Möbius-iteration core with `f_poincare` (maybe
  one module, maybe two — undecided). Three Shadertoy references reviewed in
  detail; fixed-iteration loops confirmed GPU-safe, `break`/early-exit
  **unverified**. Ford-circles construction (fixed generating circles + one
  live-animated final inversion) is the recommended first scratch target.
- **[f_apollonian_reference_glsl.md](f_apollonian_reference_glsl.md)** 🔵 —
  Notes on the two Shadertoy reference shaders (ebanflo-derived, mla) backing the analysis above.
  The third-party GLSL was removed 2026-12-11 (license not stated); URLs and this project's own summary remain.
- **[f_ngon.md](f_ngon.md)** 🟡 — Built but ⚠ unfinished/unconfirmed in the README
  (`.specify/f_ngon/`). Live N-gon generator, discovered as a
  byproduct of `f_poincare`'s kaleidoscope diagnostics (alternating-mirror
  reflection settles into a regular 2·n-gon). A real sign-inversion bug was
  found and fixed along the way (documented, in case it recurs elsewhere).
  Iteration count must scale with `n_mirrors` (32 held to n=18; 10 broke).
- **[f_conformal_fill.md](f_conformal_fill.md)** ⚪ — Genuinely different
  architecture: numerically solve a discrete-harmonic system to conformally
  map a tessellation onto an *arbitrary bitmap shape* (not just disk/
  half-plane). Offline precompute (~5 min/shape) + thin GPU sampler at
  runtime — not a `f_poincare` mode, its own build track.
- **[f_sharmonics.md](f_sharmonics.md)** ⚪ — Spherical-harmonics visualizer,
  the topologically-honest sibling of `f_chladni`/`f_vf_chladni` for the
  circular screen. Dual outlet (visual + ∇Y_l^m vecfield in stereographic
  coords). Build `f_vf_chladni` first to prove the dual-outlet pattern.
- **[f_cymascope.md](f_cymascope.md)** ⚪ — Audio-to-vecfield transducer via
  FDTD wave propagation (ping-pong texture, `f_chladni`'s fluid-medium
  sibling). Reframed from "direct visualizer" to "vecfield producer feeding
  `f_caustic`." Flagged high-priority in `vsynth_gaps.md`.

## Discrete-item / textural placement family

- **[discrete_item_family.md](discrete_item_family.md)** 🧰 — The framework
  doc: `f_grain`, `f_masonry`, `f_weave`, `f_vf_seeds` share one identity
  (fields of discrete marks) differing only in arrangement topology. Defines
  the four control layers (global arrangement / local arrangement / item
  character / item orientation) every family member should expose.
- **[f_weave.md](f_weave.md)** 🟢 — Built (the note's own "Status: Idea" header is
  stale). Linear/banded woven texture, orientation
  field generalizes denim→canvas→fingerprint→rope by curl/continuity.
  **Hard requirement:** must be a distance field, not a smoothstep boundary
  — the reference implementation proving that fix (masonry has the same bug
  but is already built and harder to refactor).
- **[f_weave_orientation_blend.md](f_weave_orientation_blend.md)** — see
  Vector field family above (cross-listed; resolved 2026-10-13).
- **[f_dither_grain.md](f_dither_grain.md)** ⏸ SUPERSEDED 2026-07-21 — folded into
  `f_vf_seeds` as Evolution 3 (shipped); `.specify/paused/f_dither_grain/` is history only.
  (The 10-11 gates digest still listed its T001/T002 as blocking; its tasks file says
  superseded.) Ordered dithering reframed
  as an `f_grain`-family processor: per-cell hue selection via a `t` vs.
  jittered threshold `d` test, reusing grain's density/size/shape vocabulary.
  Vecfield driver deliberately decoupled from the hue-boundary test for v1.
- **[f_grain_size_mod.md](f_grain_size_mod.md)** ⚪ — Small, scoped, designed
  (still not built: no `size_mod` in `src/f_grain/definition.py`, checked 2026-10-18;
  `f_grain` itself moved to `.specify/stable/` 2026-10-13): a plain mod-texture inlet blending into `f_grain`'s
  `cell_size` calc. Shape-tex and vecfield-steering alternatives were
  considered and explicitly ruled out first.
- **[seed_distribution_beyond_grid.md](seed_distribution_beyond_grid.md)**
  ⚪ — "Break the grid entirely": current grid+jitter placement (f_grain/
  f_vf_seeds) always has implicit grid-scale structure. Candidates: Poisson
  disk, density-field-driven scatter, precomputed point-set textures. None
  vetted — the fast 3×3 neighbor search is load-bearing and doesn't
  generalize for free.
- **[voronoi_vs_texture_bombing.md](voronoi_vs_texture_bombing.md)** 🔵 —
  Open design question from GPU Gems Ch. 20: `f_grain`/`f_vf_seeds` are
  strict Voronoi (hard clip at cell boundary, mark can never show past its
  own cell) vs. texture-bombing's multi-candidate overlap+priority. Not a
  toggle — different identities, not a spectrum. Discussion only, unresolved.

## Optics, lens, color

- **[f_print_styles.md](f_print_styles.md)** ⚪ — **`f_separate` (stage 1) built and moved to stable 2026-11-08** (`docs/f-reference/f_separate.md`); **`f_vf_erode` (stage 3) built as an erosion solver and moved to stable 2026-11-10** (`docs/f-reference/f_vf_erode.md`); **`f_halftone` (stage 2) built, benched and looked at 2026-11-14** (`docs/f-reference/f_halftone.md`; plate outlets for per-plate effects); the rest specified or unspecified. Emulating print processes (riso, offset, xerox,
  intaglio, screen print): a family of small stage modules (separation, screen, ink body,
  misregistration, paper) passing RGBA plates. Riso first; form-following intaglio lines
  (tensor family) in Phase 2. Decisions of 2026-11-07 recorded; concept only, nothing built.
- **[f_deflicker.md](f_deflicker.md)** ⚪ — Downstream utility that holds an input's overall
  brightness near its usual level (whole-frame pumping flattens, structure untouched; one De-flicker dial).
  Born in `f_wc` (then `f_formconstants`) T075 (2026-10-25), moved out as a general tool. Carries the measured GPU
  findings: `sample()` does not interpolate here, ~256-tap codeboxes break the shader translator.
- **[f_lens.md](f_lens.md)** 🟢 — Built and working; moved to `.specify/stable/`
  2026-10-13 with v2 (ghost images + halation) closed. Tilt-shift left for `f_focus`
  (paused, never built). The note's future-directions list predates that; anamorphic
  character is split out (see below).
- **[f_caustic.md](f_caustic.md)** 🟢 — Future-directions note for `f_caustic`
  (last updated 2026-06-09, before most of its history): `in3` surface texture, inline
  radial fallback, flare/diffraction as separate bpatchers, color shift. Since then
  `color_shift` and three other params were removed (2026-10-10) and an `edge` menu
  (Off/Wrap/Mirror/Clamp) added (2026-10-17); the module is in `.specify/stable/` and
  `docs/f-reference/f_caustic.md` now exists (the note still says "to be written").
- **[f_lens_tiltshift_split.md](f_lens_tiltshift_split.md)** 🔵 — **Resolved
  retroactively 2026-10-13:** the split happened (tilt-shift moved to `f_focus` on
  2026-09-23; tracking docs had gone stale). Diagnoses
  *why* `f_lens` doesn't get reached for in practice: it bundles a coupled
  radial codebox (aberration/distortion/transmission) with an uncoupled
  `jit.fx.cf.tiltshift` object that shares no mental model. GPU Gems Ch. 23
  suggests a content-driven focus map as tilt-shift's natural growth
  direction, additive to (not replacing) the current gradient-band blur.
- **[f_anamorph_unnamed.md](f_anamorph_unnamed.md)** ⚪ — Static + field-driven
  anamorphic squeeze module, graduated out of `f_lens` v2 scope (judged
  "already very full"). Name TBD. Field-driven half needs hemisphere-aligning
  the vecfield to the static axis before blending (axis is a line, not a
  direction) — mechanism worked out, not yet built.
- **[f_lumia.md](f_lumia.md)** ⚪ — Lumia-style animated caustics: light through
  irregular glass modeled as a height field -> `f_vf_fieldmap` -> `f_caustic`
  (+ optional `f_vf_warp` of the source, same field), animation via evolving
  height, rotation, throw distance. Warp vs. caustic distinction written up;
  `f_vf_fluid` flagged as a trap (`project` removes the convergence caustic
  needs). Untested. Decided 2026-10-06: two modules, `f_vf_glass` (producer)
  and `f_caustic_scatter` (consumer, sheet regime); draft specs in `.specify/`.
  Since then: `f_vf_glass` went on hold the same day, and the scatter work was folded
  into `f_caustic` as an addendum (`edge` mode, 2026-10-17) instead of shipping as its
  own module. `.specify/f_caustic_scatter/` still reads as standalone.
- **[f_vf_glass.md](f_vf_glass.md)** ⏸ ON HOLD (2026-10-06) — Animated analytic glass height field ->
  f_vecfield producer (mode-sum families: modes, fluted, hobnail, hex; evolve /
  drift / rotate; outlets vecfield, height, focus). Chosen 2026-10-06 as a
  separate producer so one glass feeds warp, prism, caustic and the scatter
  module together. Draft spec: `.specify/f_vf_glass/spec.md`. Untested; open
  questions include the time source and regime normalization.
- **[optics_map.md](optics_map.md)** 🔵 — Map of the light-transport concept
  across modules (medium -> dispersion -> scatter -> camera -> persistence),
  the "share one field" compounding principle, a by-phenomenon chart of
  have / compose / build / research / skip, constraints, a proposed
  research order, and the result of research item 1 (NumPy check of
  `f_caustic` vs photon-counting truth: it is the first-order term only, does
  not focus with distance, no fold lines; physical caustics at larger
  distance become overlapping translucent sheets, which needs scatter), and
  the scatter feasibility spike run in Max (GPU point scatter inside Vsynth's
  render context matches the truth, r 0.994 at 3.5 d*; one frame of lag vs
  pix chains; cost and untested items listed). Map plus findings, not a spec;
  built from the inventory, not per-module docs.
- **[f_sparkle.md](f_sparkle.md)** ⚪ — Parametric sparkles (2026-11-14): pixels over
  a luma threshold grow sparkles (cross, star, glint, burst, disc, dust); headroom over the
  threshold sets size and, in tier mode, the kind. Two engines: Gather (star filter, tap
  loop like `f_vf_glow`, ~256-tap cap) vs Cells (discrete glitter, texture bombing).
  Lean: Cells first; test threshold → `f_vf_glow` composition before building Gather.
- **[f_raster.md](f_raster.md)** ⚪ — Resolution-as-parameter: downsample/
  upsample with independent interpolation mode, for deliberate pixelation and
  as a pre-filter/anti-aliasing utility feeding UV-transformers (droste,
  mobius) that alias badly on hard-edge sources.
- **[lut_curve_and_color_controls.md](lut_curve_and_color_controls.md)** 🔵 —
  Verified against actual codeboxes: `f_channel_grader` already covers GPU
  Gems Ch. 22's Levels model properly. `f_tone_curve` is misleadingly named —
  it's a 3-band smoothstep lift, not an arbitrary curve. Real gap: no
  dependent-texture LUT (1×256 sampled per-channel) exists anywhere in `f_`.
  Matt wants this pursued for real; revisit note added at
  `docs/f-reference/f_tone_curve.md`.
- **[spectral_rainbow_colormap.md](spectral_rainbow_colormap.md)** 🔵 — A
  portable primitive from GPU Gems Ch. 8: closed-form scalar→rainbow-RGB via
  a 7-term triangular-bump sum, no LUT. Real gap in `f_vf_prism`, which only
  does 3-tap RGB channel-offset (chromatic aberration), never true spectral
  synthesis. Undecided: new `f_vf_prism` mode vs. standalone `.genexpr`
  helper.

## GPU Gems research sweep

`gpu_gems_research.md` is the index/backlog for this whole cluster — start
there, then the chapter-specific files for depth.

- **[gpu_gems_research.md](gpu_gems_research.md)** 🔵 — Standing backlog
  across all three GPU Gems volumes, checked chapter-by-chapter against real
  `f_` codeboxes (not assumed from titles). Confirmed no-fits are logged
  explicitly so they aren't re-investigated.
- **[godray_radial_accumulation.md](godray_radial_accumulation.md)** 🔵 —
  Not a new module: `f_vf_vortex` (curl=0, divergence outward) → `f_vf_streak`
  /`f_vf_glow` should already produce a god-ray look from the existing chain.
  Untested composition, not a code gap.
- **[glow_profile_and_afterimage.md](glow_profile_and_afterimage.md)** 🔵 —
  Three portable ideas for `f_vf_glow`: dual-Gaussian glow profile (likely
  highest value), periodic/sawtooth step-weight for ghosting character,
  cross-frame afterimage feedback. The chapter's headline separable-blur
  algorithm does **not** apply (glow is already 1D directional, nothing to
  separate).
- **[incremental_gaussian_taps.md](incremental_gaussian_taps.md)** 🔵 — Small
  optimization: replace per-tap `exp()` in `f_vf_glow`'s 48-tap loop
  with a forward-differencing recurrence. Not
  urgent; whether it even matters on this GPU pipeline is **unverified**.
- **[line_edge_antialiasing.md](line_edge_antialiasing.md)** 🔵 — Root-caused
  a real `f_weave` bug: smoothstep edge width is fixed in UV space and
  doesn't scale with `density_scale` (aliasing worsens as density increases).
  GPU Gems 3 Ch. 25 supplies the general fix: `sd = f(x,y)/length(ddx,ddy)`
  works for any implicit function, not just Bezier curves. `f_masonry`'s
  mortar lines likely share the bug, not yet checked.
- **[sketchy_uncertainty_perturbation.md](sketchy_uncertainty_perturbation.md)**
  🔵 — General NPR trick, independent of the chapter's 3D edge-extraction
  machinery: perturb line width/position/opacity *non-uniformly* (not one
  global jitter) for hand-drawn character. Relevant to `f_weave`, `f_vf_seeds`,
  `f_grain`. A separate axis from the orientation-blend question above, not a
  fix for it.
- **[vorticity_confinement.md](vorticity_confinement.md)** 🔵 — Confirms
  `f_vf_advect`'s core *is* the chapter's real Advection step (not an
  approximation of it). Diffusion/pressure-projection are honestly missing
  (~20–80 Jacobi iterations each, judged impractical at live multi-module
  resolutions — logged so it isn't re-litigated). Portable addition: vorticity
  confinement (S:38.5.1) — see `ceyron_simulation_scripts_notes.md` for the
  finding that reopens the cost assumption via FFT. Built as `f_vf_vorticity`
  (now paused; the README says do not treat it as working), while `f_vf_fluid` took
  the FFT route and shipped.
- **[voronoi_vs_texture_bombing.md](voronoi_vs_texture_bombing.md)** — see
  Discrete-item family above (cross-listed).
- **[spectral_rainbow_colormap.md](spectral_rainbow_colormap.md)** — see
  Optics/color above (cross-listed).

## Simulation & physics research

- **[ceyron_simulation_scripts_notes.md](ceyron_simulation_scripts_notes.md)**
  🔵 — First-pass read of Felix Köhler's CFD/spectral-method reference scripts.
  **FFT-based Stable Fluids thread resolved and shipped (2026-10-11 update):**
  no GL-space FFT in Jitter, but a separable-DFT alternative was verified in
  NumPy then on the GPU test bench (round trip ~5e-6 abs error, ~3ms/pass at
  512², real-time at the 128–256² target) and specced/built as `f_vf_fluid`
  — no longer open. **Both remaining threads evaluated 2026-10-12 (spike
  scripts in tests/): 2D Lattice Boltzmann (D2Q9) fits the chained-pix
  pattern — no slab track; two correctness traps and two real constraints
  (periodic+obstacle unstable at omega ~ 1.97; slow shedding at perf
  resolutions) recorded; remaining question is value vs `f_vf_repulse`, not
  architecture. Kuramoto-Sivashinsky: real-space FD dead (~2000 substeps/
  frame), but the spectral `f_vf_fluid`-shape is stable one-step-per-frame
  (dt ~ 0.076) with a mandatory k=0 mean-zeroing — cleared to spec whenever
  wanted.** **Both then fully specced 2026-10-13** (`.specify/f_ks/spec.md`,
  `.specify/stable/f_vf_lbm/spec.md`); Phase 0 GPU bench not started for either.
- **[slab_chain_architecture.md](slab_chain_architecture.md)** 🧰 —
  **RETIRED 2026-10-12.** Was the stub for a second architectural track
  (true multi-pass GLSL slab chains). FFT fluids shipped without it
  (`f_vf_fluid`, chained pix objects), and the 2026-10-12 spikes proved
  its two remaining candidates (LBM, Kuramoto-Sivashinsky) also fit the
  ordinary pix pattern — no justification left. Kept as the decision
  record; do not build on it.
- **[f_vf_wilson_cowan.md](f_vf_wilson_cowan.md)** — see Vector field family
  above (cross-listed).
- **[f_cymascope.md](f_cymascope.md)** — see Conformal geometry above
  (cross-listed).

## Build process, architecture & conventions

- **[genexpr_interpreter.md](genexpr_interpreter.md)** 🔵 — Analysis (2026-10-18),
  no decision: would a GenExpr interpreter / NumPy transpiler replace the hand-written
  mirrors, and what would it cost? Not worth building yet (the benefit that is specific
  to it, ending mirror translation errors, is unevidenced; the costly findings were GPU
  quirks it could not have found). Suggests a tally of failure kinds plus a one-session
  spike on `f_tf_axisflow`.

- **[build_patcher_schema_gaps.md](build_patcher_schema_gaps.md)** 🧰 —
  Mostly resolved same-day (2026-07-15). Two schema gaps found regenerating
  `f_lens` from `definition.py`: downstream-target params (UI/route dispatch
  targeting a non-primary object) and `panel_toggle` front/back panel
  switching. One piece still open — check the file for which.
- **[module_taxonomy_standardization.md](module_taxonomy_standardization.md)**
  🧰 — Not scheduled. `build_patcher.py`'s `mod_inlets` conflated two shapes
  (optional secondary modulation vs. primary required content) — patched
  narrowly via a `driving_inlet` flag. Broader question open: does the whole
  library need an audited taxonomy of module "shapes," not just labels.
- **[f_util_mod_texture.md](f_util_mod_texture.md)** 🧰 — Convention: modules
  expose a small fixed number of shared mod-texture inlets, with per-param
  weighted accumulation and *assignment* done inside the module (verified
  against `f_masonry`), not via an external routing util. **Superseded as
  the leading plan, 2026-09-17** — `named_mod_textures.md`'s T1-T3 passed
  live, which per this file's own trigger condition obsoletes the matrix
  mechanism and its grid UI (though not the scalar/depth/texture triple or
  the still-open unipolar/bipolar question, both orthogonal to routing).
- **[named_mod_textures.md](named_mod_textures.md)** 🧰 — **CORE MECHANISM
  VERIFIED, 2026-09-17.** Tag texture streams with `prepend <name>` and
  demux with `route` inside the module, the same way Vsynth already does
  for scalar control messages — lets one shared inlet carry arbitrarily
  many named mod textures. T1 (round-trip), T2 (two tagged streams sharing
  one inlet), T3 (no staleness) all passed live in Max. Still open: T4's
  live half (does an untagged target correctly fall back to neutral?), T5
  (inlet ceiling), T6 (`routepass` interaction), and an unexplained failure
  mode (a bare pass-through `jit.gl.pix` didn't render; going straight
  through did). Mostly obsoletes `f_util_mod_texture.md` as the leading
  plan. UI follow-on: `ideas/mod_depth_ui_density.md`.
- **[f_helpfile_content_audit_2026-10-13.md](f_helpfile_content_audit_2026-10-13.md)** 🔵 —
  Audit-only pass of 17 helpfiles' *content* (the same day's sizing fix was layout
  only) against `skills/module-preflight`'s judgment gate: 4 clean, 13 need work.
  Worst three: `f_sirds` (bad citation, doesn't match its own doc), `f_vf_vorticity`
  (recipe omits the one fact that makes it usable), `f_vf_glow` (its doc's recipes
  never reached the helpfile). No rewrites done; deliberately not started.
- **[type_dots.js](type_dots.js)** 🧰 — Parked script, not a note: one `jsui` drawing
  the two module type dots as triangle / disc / square. Dropped 2026-10-17 for the
  plain circles that shipped ("reads as noisy"); copy to `package/javascript/` and set
  `TYPE_DOTS = "jsui"` in `build_patcher.py` to use it.
- **[genjit_abstraction_library.md](genjit_abstraction_library.md)** 🧰 —
  Idea: shared `.genjit` function library for math duplicated across codeboxes
  (Bessel modes, polar setup, sin-hash). Explicitly deferred until 2–3 modules'
  copies have actually diverged — packaging/distribution cost not worth it yet.
- **[web_shim_candidates.md](web_shim_candidates.md)** 🔵 — Getting `f_`
  running in-browser for mattfisher.io demos. **Key finding:** Max already
  exports `jit.gl.pix`/`jit.gen` codeboxes to ISF, JXS, or **WebGL**
  (standalone `.html` + TWGL) directly — no hand-translation needed. WebGL
  export was tried once (2026-10-12, below); known Max-forum history of `exportcode` producing
  broken output (`full_source_code` is the undocumented workaround). **Trial run
  2026-10-12 on `f_vf_split`** (`scratch/experiments/web_shim_trial/REPORT.md`,
  uncommitted): both the WebGL and ISF exports compile and run. Gaps: multi-outlet
  modules collapse to the last outlet, inputs are hardwired to the webcam, params are
  one-shot uniforms, 8-bit instead of float32, free-running clock. No go/no-go made;
  whether feedback modules (`f_vf_advect`, `f_vf_fluid`, `f_caustic`) export at all is
  untested.
- **[dry_wet_gain_and_novel_field_outlet.md](dry_wet_gain_and_novel_field_outlet.md)**
  — see Vector field family above (cross-listed).
- **[CV_TRIGGER_INVENTORY.md](CV_TRIGGER_INVENTORY.md)** 🔵 — Catalog of
  on-system CV→trigger modules (`upshot_attackdetection`, `bonk~`,
  FluCoMa's `onsetslice~`/`onsetfeature~`/`ampslice~`/`ampgate~`) with output
  types tabulated, for designing a routing-matrix message protocol around
  what these modules actually emit.
- **[notebook_chains.md](notebook_chains.md)** 🟡 — Running several NumPy mirrors as one chain in the open notebook:
  what is missing beyond single cells; `f_vf_fluid` into `f_particles` spike run offline 2026-12-03
  ([notebook_chains_spike.py](notebook_chains_spike.py)), about 19 fps native at 256². Also routes to a browser JavaScript library from codebox and definition,
  importing into Hydra or Gibber, a small JavaScript runtime,
  RNBO (audio only) and other targets (ISF first).
  Nothing decided (`P-web-shim`).
- **[walkthrough_and_capture.md](walkthrough_and_capture.md)** ⚪ — Public
  walkthrough of `f_` on mattfisher.io (authored "stops" rather than the
  current slideshow workbook) plus a proposed capture pipeline for recording
  module clips, extending the OSC-driven test benches. Decided: recording is
  in scope, and clip inputs are a per-clip mix of test inputs and own footage.
  Everything else is proposed. Open: video capture path (benches only grab
  single float32 frames today).

- **[vsynth_as_m4l_research.md](vsynth_as_m4l_research.md)** — Vsynth / `f_` as Max for Live devices: scope, three architectures, licensing, LOE (inferred, desk research). Gate `G-m4l`.
- **[m4l_ui_design.md](m4l_ui_design.md)** — what a Live-style panel changes (wide strip, macro dials plus unfold, Live parameter model) and the `f_separate` strip experiment. Gates `G-m4l`, `G-ui-density`.

## Analysis utilities (`f_util_`)

- **[f_util_analysis.md](f_util_analysis.md)** ⚪ — Family of GPU→CPU texture
  self-awareness utilities (proprioception: a patch reacting to its own
  rendered content, not external control). `f_util_profile` (spatial-band
  luminance) is furthest along and the shared-architecture template; others
  named but undeveloped. Known gaps: temporal structure, cross-signal
  relationships, conditioning (→ `f_util_envelope`'s job).
- **[f_util_envelope.md](f_util_envelope.md)** ⚪ — Scalar conditioner (attack/release,
  slew, hysteresis, sample and hold, scale, list mode) for LFO, analysis and audio-follower
  values; the step `f_util_analysis.md` leaves to it. Texture/field versions out of scope
  here. One-shot generator question open (maybe an `f_lfo` mode); `vs_envelope` already
  does a simple one. Direction (Matt, 2026-11-24): message-rate `js`, no DSP; a
  texture-domain route is raised in `dspless_control_modules.md`, not decided.
- **[dspless_control_modules.md](dspless_control_modules.md)** ⚪ — Audio-tool ideas
  re-done without DSP (Matt's message-rate `js` decision 2026-11-24): trigger outlets on
  `f_lfo` as a clock, trigger generators, one-shot envelope with sustain, the conditioner
  as `js` or as a state pix on 1x1 / 1xN / full-frame textures, self-triggering visual
  chains, control delay, texture descriptors. Grounded in the installed Vsynth source.
- **[audio_inspired_visual.md](audio_inspired_visual.md)** ⚪ — Audio ideas that act on
  images: per-pixel dynamics (asymmetric slew, gate, compressor, ducking), wavetable /
  additive WFG from a profile texture, a spatial crossover, resonant and comb taps along a
  field, time-axis effects, cross-synthesis, tuning macro, hard-sync bus, and the vector
  (oscilloscope) domain where audio tools are native. Matt wants to explore this further
  (2026-11-24).
- **[cross_synthesis.md](cross_synthesis.md)** ⚪ (specs extracted 2026-11-25: `.specify/cross_synthesis/overview.md`) — Section H of the above, fleshed out
  (2026-11-24, offline, nothing run): spatial vocoder, mid/side for textures, convolution
  as visual reverb, phase/magnitude swap and frequency shifter, with signal flows from
  existing Vsynth parts, costs (inferred), the shared GPU-DFT / `jit.fft` infrastructure,
  a ranking and a NumPy-first experiment.
- **[f_util_audio_spectra.md](f_util_audio_spectra.md)** ⚪ — Audio spectral
  *character* extractor (energy/tilt/flatness/flux/bang), fixed 4-band split
  at musically meaningful crossovers, for post-mix/complex-soundscape input.
  Parallel to `f_util_profile` but audio→control instead of GPU→CPU.
- **[f_util_vary.md](f_util_vary.md)** 🧰 — A general randomizer as a percentage over a chosen parameter list: per-target amount and chance, groups with correlation (plates are groups), wobble, trim, seed, bake to a preset (Matt, 2026-11-10/11). `f_misregister` folds in as one preset of it. Sits on top of `f_util_scoped_presets`. Placeholder name; concept only.
- **[f_util_row_engine.md](f_util_row_engine.md)** ⚪ — A shared row-table engine extracted from `f_util_vary` (engine owns the table, scripted row bpatchers, saved via the host's presets): Matrix 2, the tagged-texture router, macros, modulator bank, strike table and cue list are the same table with different columns. Parked 2026-11-13; inferred beyond Vary.
- **[f_util_scoped_presets.md](f_util_scoped_presets.md)** 🧰 — A custom scoped `pattrstorage` plus a linked parameter list over any chain of modules: store everything, expose a few dials, one control driving several parameters, presets that morph (Matt, 2026-11-10; a sidecar first). Prompted by `f_misregister` (paused, not parked) and Ableton racks and macros. Concept only; experiment 1 (a scratch patch) is owed to Matt in Max.
- **[f_util_compound_dial.md](f_util_compound_dial.md)** 🧰 — Custom `jsui`
  widget: two concentric rings controlling two independent params in one
  UI footprint. Blocked on a broader "UI density" design question, not
  implementation difficulty.
- **[mod_depth_ui_density.md](mod_depth_ui_density.md)** 🧰 — 2026-09-20
  brainstorm, paused mid-thread: how to show a per-param mod-depth control
  only when connected, dense enough for 12+ params with no scrolling, legible
  and clickable *performing in the dark*. Five UI concepts sketched (two-zone
  fused control, single-strip dual-marker, reveal-on-engage, panel-wide
  mode-flip, XY-pad); real Max facts pinned down along the way (`live.numbox`
  has a native bipolar `appearance` mode; its height is locked in every mode
  except LCD, undocumented, found by hands-on testing). An instance of the
  same open "UI density / control surface design" question this file is
  blocked on — see `.specify/plan.md`. Next step: reviewing Max4Live devices
  for prior art before picking a direction.
- **[ui_design_concepts.md](ui_design_concepts.md)** 🧰 — 2026-11-01, open for discussion: the
  same UI-density thread from the other end. Started from the `f_weave` panel rework (a 6 x 2 grid, numbox depth
  under each dial, tinted depth boxes) and a designer-style critique of it; lists 15 design concepts to talk
  through (grouping, colour meaning, hierarchy in the dark, labels, hit targets, mod-depth pattern, mode
  controls, header, panel size, where explanation lives) and a suggested path to a skill. Aim: arrive at a
  skill that describes our best design concepts. Touches `G-ui-density`. Nothing decided.

- **[xray_package_candidates.md](xray_package_candidates.md)** 🔵 — **PARKED 2026-10-18** (Matt
  found `water` underwhelming earlier). Analysis (2026-10-18), no decision: which objects in the installed XRAY package (v1.0.2, 27 pieces, all CPU
  `jit.matrix`) bear on current `f_` work. Worth a scratch probe: `3dbuffer` + `timecube`
  (per-pixel time offset, for `f_loop_to_cycle` / `f_texture_sampler`), `water` (animated
  height field for the `f_lumia` chain, wave look for `f_cymascope`), `cumsum` + `colormap`
  (ingredients for the missing LUT consumer). Plausible, needs a probe: `distance`,
  `kmeans`, `svd`, the contour family, and four objects with no helpfile. The rest is
  plumbing or duplicates core objects. Lean: scratch and precompute only, no dependency
  for shipped modules (Matt to decide). Nothing run in Max.

## Standalone research

- **[wind_as_interface.md](wind_as_interface.md)** 🔵 — Brainstorm for a
  sewn, inflatable, translucent rear-projection dome deliberately designed
  to deform gently in wind: the reframe from correcting geometry to
  picking content that degrades gracefully under uncontrolled movement
  (`f_vf_vortex`/`f_vf_fluid`/`f_caustic`/`f_grain` fit by nature), the
  escalation to actually sensing live deformation (fabric wrinkles as a
  structure-tensor phenomenon, same math as `vector_field_math_concepts.md`
  §9's line fields), why that needs distributed processing (camera CV and
  GPU-heavy Vsynth contend for the same resources on one machine), and a
  comparison of sensing routes — camera+CV streaming a small field texture
  over NDI vs. distributed IMU nodes (candidate part: Adafruit
  LSM6DS3TR-C, 6-DoF, STEMMA QT) sending OSC over WiFi vs. a plain
  anemometer. Mulling-over notes, nothing decided or built.
- **[entrainment.md](entrainment.md)** 🔵 — Research brief on light/frequency
  altered-state induction (ganzfeld/ganzflicker, SSVEP/photic driving,
  Dreamachine lineage) with an EEG (Muse Athena) angle for measuring real
  vs. claimed effects. Design-brief territory, not a module spec.
- **[f_loop_to_cycle.md](f_loop_to_cycle.md)** ⚪ — Treat a looped video's
  frame-index/N as a WFG-style phase signal, so phase-mod/frequency-scaling
  operations apply to loop playback the same way they apply to a waveform
  cycle. Named target: feed a loop's phase into `f_masonry`'s brick
  modulation. Untested — GPU texture-array phase reads vs. CPU seek-based
  playback is the open technical fork.
- **[f_texture_sampler.md](f_texture_sampler.md)** ⚪ — Working name. An MPC-style
  sampler for video, textures and fields (captured 2026-10-18 from "is there a video
  equivalent of a sampler?"). Splits into A, live capture / freeze / loop on a texture
  ring buffer (Vsynth's `vs_frame_delay` / `jit.gl.textureset` is the precedent), and
  B, a pad-triggered clip bank (mostly control logic over movie playback). Includes a
  memory-budget table, the library-specific angle of recording and replaying float32
  vecfields, and the pad / choke / envelope control layer. Option A doubles as the
  feasibility test for `f_loop_to_cycle` (indexable GPU-resident frames). Nothing
  tried in Max; lean is a small probe on A first.
- **[f_mosh.md](f_mosh.md)** ⚪ — Datamosh without a codec (2009 Tintori/Nabil look): a held
  image pushed by per-block motion from the live input, a `key` trigger as the I-frame
  (skip it at a cut to mosh), `hold` to repeat the motion (bloom), residual and intra-block
  chance. Optional second inlet lets one shot's motion drag another's pixels. Try a chain
  first (`f_vf_lk` → block quantize → `f_vf_advect`). Captured 2026-11-14.
- **[variable_framerate.md](variable_framerate.md)** ⚪ — Captured 2026-10-18 from "can
  breath or an oscillator drive the frame rate?". Separates render rate (`jit.world`
  `fps` / `interval`, capped at the display refresh with vsync, slower is allowed;
  stutter look) from content time (per-module `dt` / rate / phase step; smooth at a
  steady frame rate). Notes that `f_` state advances per `r draw`, not per second, so a
  slower render clock slows every module and stretches frame-counted smoothers
  (`vs_bline`). Three breath mappings: to render interval, to read-head position
  (a held breath freezes the picture), to a shared `time_scale`. Nothing tried in Max.
- **[vsynth_gaps.md](vsynth_gaps.md)** 🔵 — Strategic gap analysis across Vsynth:
  texture-analysis→control (partially filled), temporal synthesis (high
  priority — `f_cymascope` is the natural next move), non-rectilinear
  geometry (substantially filled), coordinate-space transforms
  (substantially filled). Explicitly calls out what's *not* worth pursuing
  (compositing/color/WFG variants — already comprehensive).

- **[gallery_playback_hardware.md](gallery_playback_hardware.md)** 🔵 — Running a piece in a gallery
  without the personal laptop. Not on an Arduino (no OS or GPU; Max is macOS/Windows only, and
  `f_` is GPU Jitter). Routes: a cheap Mac running a Max standalone (lean), a rendered video on
  a player, RNBO to a Pi (audio only), porting shaders to a Pi/Jetson/browser; the Arduino as
  the input side. Captured 2026-11-14; nothing tried, third-party claims not verified.

## webgpgpu-derived ideas (2026-10-23)

Eight themes mined from michaelerule/webgpgpu by the omp run `webgpgpu-ideas-1`
(drafts and report in `f_omp_runs/webgpgpu-ideas-1/`), each checked by a verifier
against the shader files and the f_ inventory, none tried in Max. Working names are
placeholders.

- **[f_wave_field.md](f_wave_field.md)** 🟡 — **Built 2026-10-25, redesigned 2026-11-04 (specced 2026-10-23)** (`.specify/f_wave_field/`): spectral wave,
  resonator and plate field with general dispersion, force inlet, point exciter and gradient vecfield. The
  solver core `f_cymascope.md` calls for.
- **[f_ca.md](f_ca.md)** ⚪ — Discrete cellular automata generator with a rule menu (Life,
  Ising, forest fire, river growth network). No automaton exists in f_ today; needs a
  per-frame random source (the river rule does not).
- **[f_cgl.md](f_cgl.md)** 🟡 — **Built as `f_cgl` (2026-11-27), benched, not closed** (`.specify/f_cgl/`; ⚠ Unverified in the README; open: Matt's looks, preflight Part 2, the cost target `W-cgl-cost`). Complex Ginzburg–Landau generator, the parent equation of `f_ks`:
  spiral waves and defect turbulence that never settle, phase to hue, amplitude to luma.
  Also parks the rest of the pattern-forming shortlist (excitable media, Gray–Scott,
  Swift–Hohenberg). Captured 2026-11-27.
- **[phenomena_survey.md](phenomena_survey.md)** ⚪ — Survey of other phenomena f_ could emulate or
  model beyond `f_ks` (waves and interference, fluids, growth, defects and coarsening, criticality,
  morphogenesis, chaotic circuits), with the analog-video-to-dynamical-systems framing. All from
  memory, 2026-11-27.
- **[media_artifacts_map.md](media_artifacts_map.md)** 🔵 — Map of screen and media artifacts as a signal path
  (capture, encode, compress, store, transmit, display, re-capture), with an inherent / wear / fault split.
  Parallel to `optics_map.md`; places datamosh (`f_mosh`), VHS, CRT and corruption looks. Framing note, all
  from memory, 2026-11-27.
- **[f_nematic.md](f_nematic.md)** 🟡 — **Level A built as `f_nematic` (2026-11-27), benched, not closed** (`.specify/f_nematic/`; ⚠ Unverified; open: Matt's live look at outlet 1 in the tensor consumers; level C not built). Oriented-texture generator that outputs a tensor: a nematic
  liquid-crystal field with ±1/2 defects, three levels (kinematic defect field, relaxational Q-tensor,
  active nematic with flow), schlieren look. The first emergent tensor source (the `f_tf_backlog`
  producers are all derived or authored). Captured 2026-11-27.
- **[f_nematic_sphere.md](f_nematic_sphere.md)** ⚪ — A nematic on a sphere and the hairy-ball constraint
  (four +1/2 defects, tetrahedral to coplanar orbits), from a read of the Doostmohammadi et al. 2018
  review. Four routes from `f_nematic` into `f_stereo` (fake) to a spherical active solver (heavy); overlap
  checked against `f_stereo`. Concept only, `f_nematic` left alone, 2026-11-27.
- **[f_solver_outlets.md](f_solver_outlets.md)** 🔵 — Design sketch: one solver handing downstream modules
  several faces of its state (look, exact vecfield, tensor, hue, mask), when an extra outlet earns its
  place, and a per-candidate outlet list. Not a rule. 2026-11-27.
- **[visualpde_survey.md](visualpde_survey.md)** 🔵 — Read of the VisualPDE repo (generic reaction-diffusion
  solver, 234 presets as data): what it covers, overlap with f_, and a `PDE` menu section that would move
  `f_ks`, `f_wc`, `f_vf_ch` and `f_wave_field`, with curated candidates (Gray-Scott, excitable, Turing
  kinetics, Swift-Hohenberg, CGL). Offline read, 2026-11-27.
- **[f_gs.md](f_gs.md)** ⚪ — Gray-Scott generator: spots, worms, mazes, gliders; regime menu from the Pearson
  map, a texture-driven feed/kill map. Equations observed in VisualPDE, rest inferred. 2026-11-28.
- **[f_swift.md](f_swift.md)** ⚪ — Swift-Hohenberg generator: stripes, hexagons, localized patches; spectral,
  likely reuses the `f_ks` and `f_cgl` stepper; maybe a mode of `f_ks`. 2026-11-28.
- **[f_excitable.md](f_excitable.md)** ⚪ — Excitable-media generator (FitzHugh-Nagumo and Barkley forms):
  waves, spirals, stimulus inlet; overlaps `f_cgl` and `f_wc`. 2026-11-28.
- **[f_turing.md](f_turing.md)** ⚪ — Turing kinetics menu (Brusselator, Gierer-Meinhardt, Schnakenberg) on the
  `f_gs` stepper; a `Dv / Du` ratio dial. 2026-11-28.
- **[f_perona.md](f_perona.md)** ⚪ — Perona-Malik edge-preserving diffusion filter, the one PDE candidate that
  processes an image; overlap with Kuwahara and `f_tf_aniso_blur` unchecked. 2026-11-28.
- **[f_rd_stepper_spike.md](f_rd_stepper_spike.md)** 🔵 — Spike plan: can a real-space explicit PDE stepper run
  in a pix chain at 256²? Gates the Gray-Scott, excitable and Turing notes; stop rule 4 ms. Not run. 2026-11-28.
- **[territory_map.md](territory_map.md)** 🔵 — Draft map of what the library is for (thesis, gap, axes, families, taste filter), written as questions for Matt; 2026-12-11, built from digests, unverified. Precedes the class learning path.
- **[reference_provenance_pilot.md](reference_provenance_pilot.md)** 🔵 — Pilot (2026-12-11, Claude, offline): `f_ks`, `f_halftone`, `f_vf_fieldmap` reference docs and helpfiles read as a skeptical user: where each technique came from, what backs it, what is still unanswered, and doc/helpfile drift (four stability figures in `f_ks`, 57 of 64 helpfiles point to docs/ that does not ship). Format for Matt to react to before scaling.
- **[axes_of_investigation.md](axes_of_investigation.md)** 🔵 — A lens, explicitly not a rule, for finding new
  things to explore: eight phenomenological axes (source of structure, world-to-percept chain stage, state,
  coupling, dial type, fidelity, driver, overlay vs system) with rough module placement and open prompts.
  Interpretive, 2026-11-27.
- **[field_object_bridge.md](field_object_bridge.md)** ⚪ — Field view vs object view, organized by the
  bridge (field → objects, objects → field, both, neither). Section A is written: reading emergent objects
  (phase and director defects, droplets, vortices) out of `f_cgl`, `f_nematic` and kin; nothing in the
  library does that yet. B to D are stubs. Concept only, 2026-11-28.
- **[f_defects_spike.md](f_defects_spike.md)** 🔵 — (Became `f_cores` (renamed from `f_defects` 2026-11-29), then `f_singularities` (2026-12-05); built, stable, `.specify/stable/f_singularities/`.) Spike plan: does a winding-number defect readout beat
  thresholding `|A|` (`f_cgl` spec D11) on `f_cgl` outlet 2? NumPy first, one pix stage second; three stop
  rules. All run 2026-11-28: detector exact on `f_cgl` and `f_nematic` (NumPy) and on a GPU pix stage; `|A|`
  threshold matches only in calm regimes (worse on nematic); cost an upper bound 0.42 ms. Live look not done (later done: `f_singularities` was looked at live 2026-11-29, per plan.md).
- **[f_peaks_spike.md](f_peaks_spike.md)** 🟡 — Spike (2026-11-29; tier 1 NumPy run, stop rule 2 triggered on `f_vf_ch`; **PARKED** by Matt as `P-cores-sibling-reader`, `cv.jit` has a CPU blob route, `docs/max-reference/cv_jit.md`): can local maxima and minima of a scalar field (`f_vf_ch` droplets, `f_cgl` amplitude) be read out as clean objects with a stable count? Sibling of `f_singularities`; asks what a bare 3×3 test needs added (ties, prominence, blur) and whether the shared `f_singularities` stages apply.
- **[f_particles_spike.md](f_particles_spike.md)** 🔵 — Spike (2026-11-29; NumPy tier and GPU path run, about 1.8 ms at 262k particles; **promoted to the module `f_particles`**, built, spec in `.specify/f_particles/`, gate `P-cores-particles`): can a persistent particle layer (position state in a float32 texture, pushed by a vecfield, drawn back as a density) run in a Vsynth chain? The Chladni-sand case; asks whether `f_chladni`'s outlets can give a node-seeking velocity, whether a texture advection already does the job, what the scatter costs (`f_caustic` is 21 to 23 ms), and how Jitter's own `jit.p.*` particle objects (CPU matrices, one constant force, no field lookup) compare.
- **[jit_vision.md](jit_vision.md)** 🔵 — Research and spike plan (2026-12-06, offline): what the Vision package's `jit.vis.*` objects (landmarks, person mask, depth) could feed in f_; spikes V0 to V5, decisions D1 to D4 (Matt's). Nothing run in Max. Facts in `docs/max-reference/jit_vision.md`.
- **[f_cgl_spike.py](f_cgl_spike.py), [f_nematic_spike.py](f_nematic_spike.py)** 🧰 — The NumPy scripts behind the 2026-11-27 spike results in `f_cgl.md` and `f_nematic.md` (parked scripts, not notes; the tested mirrors are in `tests/modules/`).
- **[cores_next_steps.md](cores_next_steps.md)** 🧰 — What follows `f_singularities` (built, committed `919a59a`): five steps captured 2026-11-29: close out, a demo, a count and event outlet, a sibling reader for scalar fields, a particle layer. Items 1 to 3 done and the particle layer built as `f_particles`; the sibling reader is parked (`P-cores-sibling-reader`). Gate `G-cores-next` tracks it.
- **[point_readers_downstream.md](point_readers_downstream.md)** ⚪ — Concept (2026-12-05, Claude offline, nothing run): what a point-reader like `f_singularities` can emit (marks, field, scalar, event, list, tracks) and ten ways to use it downstream; the first concrete case is cores to a force field with controllable curl and convergence (`f_singularities` out1 to a blur to `f_vf_fieldmap` `rotate`, a chain of existing modules to check), with a NumPy spike plan T1.1 to T1.5; shared traits across readers; boids as the objects-first case via the same density-to-force chain. Touches `G-cores-next`.
- **[f_adapt.md](f_adapt.md)** ⚪ — Temporal adaptation, novelty, change-gating and
  band-pass for plain textures (`f_tf_smooth` is tensor-only). Check core Vsynth overlap
  first.
- **[f_wc_from_webgpgpu.md](f_wc_from_webgpgpu.md)** ⚪ — Four pieces for the (now archived) `f_wc_fft` from
  Rule's Wilson-Cowan pages: known-answer reference, Gaussian noise drive, habituation
  dials, retinotopic stage as a shared piece.
- **[f_wc.md](f_wc.md)** 🟢 — **Built 2026-10-24/25** (formerly `f_formconstants`; renamed 2026-10-25;
  `.specify/stable/f_wc/`): render-resolution Wilson-Cowan labyrinth, a faithful port of the WC_Example_10 pipeline
  (fixed 1024² solver, separable-Gaussian coupling, bare log-polar map). **Replaces** the FFT-chain `f_wc_fft`;
  born from that module's pixelation post-mortem (their smoothness is structural, not AA). Soak and final
  control-set approval pending.
- **[f_quasi.md](f_quasi.md)** 🟢 — **Shipped 2026-10-26** (`docs/f-reference/f_quasi.md`; specced 2026-10-23 in `.specify/stable/f_quasi/`): Shepard-zoom quasicrystal
  generator with an analytic gradient outlet and a patcher clock. The relief, slope-hue and contour-banding looks were not built.
- **[f_gabor.md](f_gabor.md)** ⚪ — Gabor band-pass and phase-invariant quadrature
  energy, with tile-bank and octave-pyramid display modes.
- **[f_cmap_feedback.md](f_cmap_feedback.md)** ⚪ — Iterated complex-map feedback pull
  (square and log maps, out-of-domain checker); new module or `f_droste` feedback mode.
- **[webgpgpu_small_maybes.md](webgpgpu_small_maybes.md)** ⚪ — Five small items: mean and
  variance outlet, marching-squares contour glyphs, sigmoid curve for `f_tone_curve`,
  colormap sampler, scale-selective gradient for `f_vf_fieldmap`.

- **[vsynth_lfo_expansion.md](vsynth_lfo_expansion.md)** 🟡 — Ways to grow `vs_lfo`
  (depth/offset, phase, sync, jitter, slew, multi-output, display) using Live's M4L LFO
  and Slink as references. Slink was read from its .amxd; the Live LFO part is still from memory.
  `f_lfo` specced 2026-11-23 (`.specify/stable/f_lfo/spec.md`), plus a texture-to-scalar reader (`.specify/f_util_scalar/spec.md`). Touches gate P-mod-textures (routing options).

## Scratchpad & catch-all

- **[f_splitscreen.md](f_splitscreen.md)** ⚪ — Captured 2026-11-27. Split the frame with one
  or two lines (Rect: X, Y or both; Angle: lines at degrees) and show up to four textures,
  one per region; split positions are live params. Composite plus packed RGBA region mask.
  Nothing overlaps in the inventory; `tr.gridwipe` is the closest jit.fx (two inputs). Decided
  2026-11-27: radial = wedges and ring, Reveal and Fit both, name accepted. Angle is aspect-corrected
  on screen. Open: Fit for wedge/ring. Not built or specced.
- **[f_weave_scope_questions.md](f_weave_scope_questions.md)** ⚪ — OPEN (captured 2026-11-01): much of what `f_weave` does could be had from straight marks warped by a vecfield; what should the module be, and what should it be called? Tracked as gate `G-weave-scope`; Matt kept the name for now.
- **[scratchpad.md](scratchpad.md)** 🔵 — Loose threads not yet graduated to
  their own file: `f_chladni_audio` spectral normalization, `f_mobius`
  performance-gap complaint, a `f_moire` concept (discovered as an
  unwanted moiré artifact in `f_masonry`), texture-as-structural-modulation
  targets, a generative-face concept (downstream of multi-fixed-point
  vecfields), and a Max native-styles color-theming idea.

---

## Notable cross-file relationships worth remembering

- **`f_wave_field.md` / `f_cymascope.md` / `f_adapt.md`** — the wave solver is
  `f_cymascope`'s core minus the audio front end; `f_adapt`'s temporal band-pass is the
  forcing signal for the resonator mode. Plain-texture `f_adapt` also sits next to the
  parked `f_vf_temporal_smooth.md` and `shared_tensor_vecfield_operators.md`.
- **`f_ca.md` / `f_wc_from_webgpgpu.md`** — both need a persistent per-frame random
  source (sin-hash seeded per frame, histogram-checked); build one shared helper.
- **`f_util_mod_texture.md` vs `named_mod_textures.md`** — the newer
  mechanism's T1–T3 passed live (2026-09-17), so it has displaced most of the older,
  shipped-code-backed convention. T4–T6 (and the unexplained "pix hop" failure) are
  still owed before any `build_patcher.py` change; don't design new mod-inlet UI
  against either until then.
- **`droste_singularity.md`** underlies both `f_poincare.md` (same boundary
  math) and `f_raster.md` (supersampling shrinks but never eliminates it).
- **`f_apollonian.md` / `f_poincare.md` / `f_ngon.md` / `f_conformal_fill.md`**
  all share a "point repeatedly transformed by a generating set until it
  settles" core loop — real shared DNA, unresolved whether any of them merge.
- **GPU Gems sweep** — treat `gpu_gems_research.md` as the table of contents;
  the standalone files exist only where a chapter produced a real, portable
  finding (confirmed no-fits stay logged in the backlog file itself, not
  spun out).
- **`f_texture_sampler.md` / `f_loop_to_cycle.md` / `temporal_synthesis_architecture.md`**
  (`docs/max-reference/`) — one open question seen from three sides: can a pix read
  arbitrary frames from a GPU-resident texture store (Pattern 2, `jit.gl.textureset`)?
  The sampler's option A would answer it for the other two; none has been tried yet.
- **`variable_framerate.md` / `f_a_breath_phase.md` / `f_texture_sampler.md`** — breath
  phase as a read position into a stored loop is the cleanest mapping in the
  variable-frame-rate note, and it answers the breath note's open "does a hold freeze
  phase?" question (the picture holds). Depends on the same frame-store question as the
  sampler and `f_loop_to_cycle.md`.

- **[touchdesigner_gap_survey.md](touchdesigner_gap_survey.md)** 🔵 — 2026-12-06: TouchDesigner's operator
  families (TOP, CHOP, SOP, POP, DAT, MAT, COMP, names from Derivative's category pages) read against f_ and
  Vsynth. Top finding: per-pixel stored-frame access (Cache / Time Machine), built the same day as
  `f_timemap`. Also Spring and Corner Pin (no module found), the
  CHOP vocabulary against `dspless_control_modules`, and 3D / point data (POP) recorded as out of scope for
  now (Matt).

- **[blend_modes.md](blend_modes.md)** ⚪ — Captured 2026-12-10. Photoshop / Affinity blend modes against `vs_blendmode_mixer` (12 modes, 8-bit) and the jit.fx `co.*` composites (overlay, soft/hard light, dodge, burn exist): the gap is the linear family, Divide, Darker/Lighter Color, Hue/Saturation/Color/Luminosity and Dissolve, in float32. Also frequency-band blending (the S1b vocoder as a lowpass mask). Idea only; formulas from memory, unchecked.
