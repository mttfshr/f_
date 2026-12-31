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

Maintenance note: a note that opens with a header block gets its entry from that
header (`build/py.sh build/generate_ideas_index.py`; do not edit those entries
here). Other entries are still hand-kept: update them when you add, retire or
substantially move a file.

---

## Active right now

- **[f_tensorfield.md](f_tensorfield.md)** 🟡 — Tensor family hub. The f_tf_ modules are built, benched and in stable; some design questions stay open here.
- **[f_a_spectral_ripple.md](f_a_spectral_ripple.md)** 🟡 — De-correlating spectral-ripple stimulus for tinnitus work, shipped as f_a_ripple and f_a_decorrelate; unheard since the rebuild.
- **[f_a_build_process.md](f_a_build_process.md)** ⚫ — Whether build_patcher.py could build audio modules. Answered by building the audio archetypes into it.

## Audio modules (`f_a_` prefix)

- **[f_a_purr.md](f_a_purr.md)** 🟡 — Parametric cat-purr synthesis in six layers. Built as a module; not yet heard in Max.
- **[f_a_purr_realism_research.md](f_a_purr_realism_research.md)** 🔵 — Web research on making the purr more cat-like; supports f_a_purr.md. Nothing verified by ear.
- **[f_a_breath_phase.md](f_a_breath_phase.md)** ⚪ — Read the wearer's breathing from a contact mic or piezo and drive a generator's phase with it.
- **[f_a_spectral_ripple.md](f_a_spectral_ripple.md)** 🟡 — De-correlating spectral-ripple stimulus for tinnitus work, shipped as f_a_ripple and f_a_decorrelate; unheard since the rebuild.
- **[f_a_build_process.md](f_a_build_process.md)** ⚫ — Whether build_patcher.py could build audio modules. Answered by building the audio archetypes into it.
- **[solver_sound.md](solver_sound.md)** 🔵 — Read a moving line of a running solver as an audio waveform, so f_ks, f_cgl or f_wave_field can be heard as well as seen. Concept. Offline 2026-12-22: a circle through f_ks or f_cgl gives a clear, shifting pitched tone, not noise. Matt: outstanding. Spec drafted: .specify/stable/f_stylus/.

## Vector field family (`f_vf_*`, `f_vecfield`)

- **[vector_field_math_concepts.md](vector_field_math_concepts.md)** 🔵 — Formal vector and tensor field concepts, each paired with where it might apply in f_. Research notes, not specs.
- **[f_vecfield.md](f_vecfield.md)** 🟢 — Vecfield family hub and type contract (float32, RG is XY, 0.5 is zero). Core producers and consumers are built.
- **[f_tensorfield.md](f_tensorfield.md)** 🟡 — Tensor family hub. The f_tf_ modules are built, benched and in stable; some design questions stay open here.
- **[f_tf_backlog.md](f_tf_backlog.md)** ⚪ — Tensor family candidates that are not built. Strain and author are built, mix has a draft spec; the rest keep their entry conditions.
- **[f_tf_research.md](f_tf_research.md)** 🔵 — Evidence base for the tensor family: tensor-native test, prior art, platform audit and GPU decode facts.
- **[shared_tensor_vecfield_operators.md](shared_tensor_vecfield_operators.md)** ⏸ — Analysis of one module taking a tensor or a vecfield. No decision; nothing built.
- **[f_vf_seeds.md](f_vf_seeds.md)** 🟢 — Discrete marks at stable seed points, oriented by a vecfield. Built as f_vf_seeds.
- **[f_vf_mix.md](f_vf_mix.md)** ⏸ — Blend two vecfields before a consumer. Tabled until a real chain needs it.
- **[f_vf_channelmap.md](f_vf_channelmap.md)** ⚪ — Reinterpret any two texture channels directly as vecfield XY, the inverse of f_vf_split.
- **[f_vf_lk.md](f_vf_lk.md)** 🟢 — Vecfield from motion between frames. Built as Lucas-Kanade with confidence gating.
- **[f_vf_smear.md](f_vf_smear.md)** ⚪ — Continuous streamline blur to remove the sample banding of f_vf_streak; LIC is the cheaper first prototype.
- **[f_vf_temporal_smooth.md](f_vf_temporal_smooth.md)** ⏸ — Frame-to-frame inertia for any vecfield. Parked, not started.
- **[f_vf_emulsion.md](f_vf_emulsion.md)** ⚫ — Analysis of two materials in one flow; the build direction moved to f_vf_ch.
- **[f_vf_ch.md](f_vf_ch.md)** 🟢 — Blend two Fluid velocity fields by a Cahn-Hilliard phase field. Built and live-checked; two-way coupling is not built.
- **[f_vf_stamp.md](f_vf_stamp.md)** 🟢 — Gated stamp giving ink and an impulse vecfield from a texture. Built, benched and live-checked.
- **[f_vf_wilson_cowan.md](f_vf_wilson_cowan.md)** ⚫ — Wilson-Cowan generator, first built as f_wc_fft and replaced by f_wc.
- **[f_weave_orientation_blend.md](f_weave_orientation_blend.md)** ⚫ — How f_weave should blend orientation from a vecfield. Resolved, then the vecfield inlet was removed.
- **[dry_wet_gain_and_novel_field_outlet.md](dry_wet_gain_and_novel_field_outlet.md)** 🧰 — Convention discussion: separate gain and mix controls, and when a module earns a vecfield third outlet.
- **[central_field_generator.md](central_field_generator.md)** ⚪ — A radial generator with no curl parameter: vectors point straight at or away from a center, always a gradient field. Convergence sign and falloff only. Concept 2 of the vector-field math list.
- **[finite_time_blowup.md](finite_time_blowup.md)** ⚪ — Tune a field so trajectories genuinely diverge in finite simulated time, as a design axis rather than an edge case. Speculative, research-grade. Concept 8.
- **[helmholtz_decomposition.md](helmholtz_decomposition.md)** ⚪ — Split any vecfield into an irrotational gradient part and a divergence-free curl part, built from a scalar potential and a stream function. Concept 3 of the vector-field math list.
- **[jacobian_adaptive_aa.md](jacobian_adaptive_aa.md)** ⚪ — Use the local area stretch of a UV warp to drive supersampling or blur radius: stretch more, sample more. Possible way around the missing screen-space derivatives. Concept 11.
- **[lie_bracket_composition.md](lie_bracket_composition.md)** 🔵 — Warp through field A then B versus B then A and show the difference, which renders the Lie bracket. Spiked in NumPy 2026-10-10: visibly non-commuting; not tried in Max. Concept 5.
- **[metric_authored_warp.md](metric_authored_warp.md)** ⚪ — Author a metric tensor field (how stretchy is space here) and solve for a locally consistent UV warp, instead of starting from a closed-form transform. The one new producer idea in the list. Concept 13.
- **[singularity_index_control.md](singularity_index_control.md)** ⚪ — Let a user pick singularity type (source, sink, saddle, vortex) per site and derive the field from the choice instead of tuning by hand. Concept 1 of the vector-field math list.
- **[streamline_pathline_streakline.md](streamline_pathline_streakline.md)** ⚪ — A user-facing toggle between the instantaneous streamline view of a time-varying field and the accumulated pathline and streakline views. A reframing of the LIC candidate. Concept 4.
- **[tissot_indicatrix_diagnostic.md](tissot_indicatrix_diagnostic.md)** 🔵 — Overlay small circles before a warp and read the ellipses after it as a local-distortion diagnostic for f_droste, f_mobius and f_poincare. Spiked 2026-10-10 for two modules; not run in Max. Concept 10.
- **[f_tf_stripes.md](f_tf_stripes.md)** 🟡 — Continuous lines along a tensor field, grown by feedback. Built into f_tf_hatch as its Lines style; Matt's looks at the module are open.
- **[tensor_showcases.md](tensor_showcases.md)** ⚪ — Ways to show off tensors besides hatch: polarized light, painterly smear, crossed strain stripes, brushed metal. Kept for later; none chosen.
- **[f_tf_tracer.md](f_tf_tracer.md)** 🟡 — Two modes: Drift (dots along camera outlines; scratch patch reads well on webcam) and Beads (round trips on set fields). Spec rewritten; Motion from field changes passed its probes.

## Conformal / non-Euclidean geometry

- **[vecfield_aware_uv_warps.md](vecfield_aware_uv_warps.md)** ⏸ — Carry a piped-through vecfield correctly through f_mobius and f_droste; specced as a draft, waiting for a concrete use case.
- **[circular_screen.md](circular_screen.md)** 🔵 — Framing doc: the circular projection screen as a formal constraint, with stereographic, spherical-harmonic and Poincaré disk directions.
- **[droste_singularity.md](droste_singularity.md)** 🔵 — Why f_droste shows a shadow shape at its center: the innermost log-polar tile seam, also a sampling-rate boundary.
- **[f_poincare.md](f_poincare.md)** 🟢 — Poincaré disk hyperbolic tiling as a texture processor. Built; the vecfield-aware version is parked.
- **[f_apollonian.md](f_apollonian.md)** ⏸ — Apollonian gasket by iterated circle inversion. Paused on a Möbius composition bug.
- **[f_apollonian_reference_glsl.md](f_apollonian_reference_glsl.md)** 🔵 — Own-words notes on the Shadertoy references behind f_apollonian; the third-party source was removed.
- **[f_ngon.md](f_ngon.md)** 🟢 — Regular N-gon by kaleidoscope fold. Built and stable (Matt, 2026-12-13); it has no bench test.
- **[f_conformal_fill.md](f_conformal_fill.md)** ⚪ — Conformally map a tessellation onto an arbitrary bitmap shape by an offline solve with a thin GPU sampler.
- **[f_sharmonics.md](f_sharmonics.md)** ⚪ — Spherical-harmonics visualizer with a picture outlet and a vecfield outlet for the circular screen.
- **[f_cymascope.md](f_cymascope.md)** ⚪ — Audio front end for the wave solver. The solver core was built as f_wave_field; the front end is not started.
- **[f_cmap_feedback.md](f_cmap_feedback.md)** ⚪ — Iterated complex-map feedback pull
  (square and log maps, out-of-domain checker); new module or `f_droste` feedback mode.

## Discrete-item / textural placement family

- **[discrete_item_family.md](discrete_item_family.md)** 🧰 — Design framework for f_grain, f_masonry, f_weave and f_vf_seeds: fields of discrete marks, four control layers. Per-module table is dated.
- **[f_weave.md](f_weave.md)** 🟢 — Parametric distance-field line texture, shipped as f_weave; live checks passed 2026-11-01. Name and a quality concern are still open.
- **[f_weave_orientation_blend.md](f_weave_orientation_blend.md)** — see
  Vector field family above (cross-listed; resolved 2026-10-13).
- **[f_dither_grain.md](f_dither_grain.md)** ⚫ — Dithering as per-cell hue choice over a grain field. Folded into f_vf_seeds as Evolution 3; never scratch-tested on its own.
- **[f_grain_size_mod.md](f_grain_size_mod.md)** ⚪ — A mod-texture inlet blending into f_grain cell_size. Designed and small; not built.
- **[seed_distribution_beyond_grid.md](seed_distribution_beyond_grid.md)** ⚪ — Breaking grid-plus-jitter seed placement: candidate methods. Offline 2026-12-22: relaxed points follow a moving picture if 40 of 1,500 may jump each frame; relaxing alone fails. Multiple seeds per cell shipped in f_vf_seeds.
- **[voronoi_vs_texture_bombing.md](voronoi_vs_texture_bombing.md)** 🔵 — Hard Voronoi clipping versus overlapping marks. Tabled as a design question; f_vf_seeds has since gained two-owner overlap.
- **[one_line_picture.md](one_line_picture.md)** ⚪ — A picture drawn as one continuous route through its dots, rerouting as the picture changes. Offline 2026-12-22: the route stays short and nearly free of crossings, but a line that follows the picture changes 8 to 11% of its links each frame.

## Optics, lens, color

- **[f_print_styles.md](f_print_styles.md)** 🟡 — Print looks as composable stage modules. Separate, halftone, erode and engrave are built; misregister is a randomizer preset; paper is not built.
- **[f_deflicker.md](f_deflicker.md)** ⚪ — Downstream utility holding an input's overall brightness near its usual level. Not built; design and GPU findings carried over from f_wc.
- **[f_lens.md](f_lens.md)** 🟢 — Future directions for f_lens, which ships. Ghosts and halation have since been added; anamorphic character is its own note.
- **[f_caustic.md](f_caustic.md)** 🟢 — Future directions for f_caustic, which ships as a GPU scatter. The note predates the rewrite, so some extensions listed are out of date.
- **[f_lens_tiltshift_split.md](f_lens_tiltshift_split.md)** ⚫ — Whether to split tilt-shift out of f_lens. Answered: it was removed; blur-engine choice now belongs to f_focus.
- **[f_anamorph_unnamed.md](f_anamorph_unnamed.md)** ⚪ — Static and field-driven anamorphic squeeze module, moved out of f_lens scope. Unnamed, not specced or built.
- **[f_lumia.md](f_lumia.md)** ⚪ — Lumia-style animated caustics from a moving glass height field. A look to patch from modules; not tried in Max.
- **[f_vf_glass.md](f_vf_glass.md)** ⏸ — Animated analytic glass height field as a vecfield producer. On hold since 2026-10-06 because Vsynth already ships morphing sources.
- **[optics_map.md](optics_map.md)** 🔵 — Light-transport map across modules, with caustic and scatter findings. Its account of f_caustic predates the scatter rewrite.
- **[f_sparkle.md](f_sparkle.md)** ⚪ — Threshold-gated sparkles (star filter or discrete glitter) as one module. Nothing built or tested.
- **[f_raster.md](f_raster.md)** ⏸ — Resolution as a parameter. Shelved because vs_pixelator already does the core of it; supersampling is the remaining reason.
- **[lut_curve_and_color_controls.md](lut_curve_and_color_controls.md)** 🔵 — Color-control coverage check: f_ has no LUT curve, and f_tone_curve is a three-band lift. Matt wants it pursued; no design.
- **[spectral_rainbow_colormap.md](spectral_rainbow_colormap.md)** 🔵 — Closed-form scalar-to-spectrum color map that f_vf_prism lacks. Not tried; new mode or shared helper undecided.
- **[media_artifacts_map.md](media_artifacts_map.md)** 🔵 — Map of screen and media artifacts as a signal path
  (capture, encode, compress, store, transmit, display, re-capture), with an inherent / wear / fault split.
  Parallel to `optics_map.md`; places datamosh (`f_mosh`), VHS, CRT and corruption looks. Framing note, all
  from memory, 2026-11-27.
- **[f_perona.md](f_perona.md)** ⚪ — Perona-Malik edge-preserving diffusion filter, the one PDE candidate that
  processes an image; overlap with Kuwahara and `f_tf_aniso_blur` unchecked. 2026-11-28.
- **[f_adapt.md](f_adapt.md)** ⚪ — Temporal adaptation, novelty and band-pass for plain textures. f_dynamics now covers plain habituation; the other modes are unbuilt.
- **[f_gabor.md](f_gabor.md)** ⚪ — Gabor band-pass and phase-invariant quadrature
  energy, with tile-bank and octave-pyramid display modes.
- **[blend_modes.md](blend_modes.md)** ⚪ — Captured 2026-12-10. Photoshop / Affinity blend modes against `vs_blendmode_mixer` (12 modes, 8-bit) and the jit.fx `co.*` composites (overlay, soft/hard light, dodge, burn exist): the gap is the linear family, Divide, Darker/Lighter Color, Hue/Saturation/Color/Luminosity and Dissolve, in float32. Also frequency-band blending (the S1b vocoder as a lowpass mask). Idea only; formulas from memory, unchecked.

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

- **[ceyron_simulation_scripts_notes.md](ceyron_simulation_scripts_notes.md)** 🔵 — Read of Ceyron's simulation scripts and the spikes it prompted; the fluid, Lattice Boltzmann and Kuramoto-Sivashinsky threads became f_vf_fluid, f_vf_lbm and f_ks.
- **[slab_chain_architecture.md](slab_chain_architecture.md)** ⚫ — Retired stub for a multi-pass GLSL slab track; chained jit.gl.pix objects covered every candidate. Kept as the decision record; do not build on it.
- **[f_vf_wilson_cowan.md](f_vf_wilson_cowan.md)** — see Vector field family
  above (cross-listed).
- **[f_cymascope.md](f_cymascope.md)** — see Conformal geometry above
  (cross-listed).
- **[f_lc_panel.md](f_lc_panel.md)** ⚪ — A picture drives a simulated liquid crystal layer seen through polarizers, so it smears, grows defects and relaxes. The Fringe reading passes offline and is not a filter. Spec drafted 2026-12-22. Not built.
- **[f_wave_field.md](f_wave_field.md)** 🟢 — Spectral wave, resonator and plate field, built as f_wave_field and looked at live; the f_cymascope audio front end is not started.
- **[f_ca.md](f_ca.md)** 🟢 — Discrete cellular automata generator with a rule menu (Life, Ising, forest fire, river network), plus one-row automata as a second thread. The one-row thread is built as f_rulerow; the grid module is built as f_ca (no river rule).
- **[f_cgl.md](f_cgl.md)** 🟢 — Complex Ginzburg-Landau generator, built as f_cgl, benched and looked at live; phase to hue, amplitude to luma, with a vecfield outlet.
- **[phenomena_survey.md](phenomena_survey.md)** 🔵 — Survey from memory of phenomena f_ could emulate beyond f_ks: waves, fluids, growth, defects, criticality, morphogenesis, chaotic circuits. Nothing looked up.
- **[f_nematic.md](f_nematic.md)** 🟢 — Active-nematic tensor source, built as f_nematic with the flow solver and looked at live; extreme-dial bench, dial-feel and some consumer looks still unticked.
- **[f_nematic_sphere.md](f_nematic_sphere.md)** ⚪ — A nematic on a sphere and the four-defect hairy-ball constraint, with four routes from f_nematic and f_stereo. Nothing built or simulated.
- **[f_solver_outlets.md](f_solver_outlets.md)** 🔵 — Design sketch: one solver handing downstream modules several faces of its state, and when an extra outlet earns its place. Not a rule.
- **[visualpde_survey.md](visualpde_survey.md)** 🔵 — Read of the VisualPDE repo: overlap with f_, the PDE menu section (since added) and candidate reaction-diffusion modules.
- **[f_gs.md](f_gs.md)** 🟢 — Gray-Scott generator with a regime menu and texture-driven feed and kill map. Built as f_gs, benched and seen live by Matt (2026-12-14); record `.specify/stable/f_gs/tasks.md`.
- **[f_swift.md](f_swift.md)** ⚪ — Swift-Hohenberg generator for stripes, hexagons and localized patches, maybe a mode of f_ks. Offline 2026-12-22: a picture does carve where the pattern exists, but dark pictures empty it. Not built.
- **[f_excitable.md](f_excitable.md)** 🟢 — Excitable-media generator (FitzHugh-Nagumo) with a stimulus inlet. Built as f_fn, renamed from f_excitable 2026-12-18.
- **[f_turing.md](f_turing.md)** ⚪ — Turing kinetics menu (Brusselator, Gierer-Meinhardt, Schnakenberg), probably on the f_gs stepper. Not built.
- **[f_rd_stepper_spike.md](f_rd_stepper_spike.md)** 🔵 — Spike: a real-space explicit PDE stepper in a pix chain at 256 squared. NumPy and Max cost tiers passed for Gray-Scott; no live look yet.
- **[field_object_bridge.md](field_object_bridge.md)** ⚪ — Field view versus object view, organized by the bridge between them. Reading emergent objects is now f_singularities; objects-to-field and later sections are stubs.
- **[f_defects_spike.md](f_defects_spike.md)** ⚫ — Spike: a winding-number readout beats thresholding amplitude in busy fields. Answered; became f_singularities, which is built and stable.
- **[f_peaks_spike.md](f_peaks_spike.md)** ⏸ — Spike on reading local maxima and minima as objects: cheap detectors failed on f_vf_ch droplets. Parked by Matt (P-cores-sibling-reader).
- **[f_particles_spike.md](f_particles_spike.md)** ⚫ — Spike: can a persistent particle layer run in a Vsynth chain? Yes on the GPU path; promoted to the module f_particles, which is built.
- **[f_cgl_spike.py](f_cgl_spike.py), [f_nematic_spike.py](f_nematic_spike.py)** 🧰 — The NumPy scripts behind the 2026-11-27 spike results in `f_cgl.md` and `f_nematic.md` (parked scripts, not notes; the tested mirrors are in `tests/modules/`).
- **[cores_next_steps.md](cores_next_steps.md)** 🧰 — Five follow-ups to f_singularities: close-out, demo and count outlet done, particle layer built as f_particles, scalar-field sibling reader parked.
- **[point_readers_downstream.md](point_readers_downstream.md)** ⚪ — What a point reader like f_singularities can emit and ten downstream uses. Offline 2026-12-22: cores to a smooth force field works and a closed loop stays bounded; flocking through blurred fields does not flock.
- **[f_wc_from_webgpgpu.md](f_wc_from_webgpgpu.md)** ⚫ — Four webgpgpu pieces for f_wc_fft: habituation and two tests landed before f_wc replaced that module; reference fixture and shared pieces never built.
- **[f_wc.md](f_wc.md)** 🟢 — Render-resolution Wilson-Cowan labyrinth, built as f_wc and live-checked; replaced f_wc_fft. GPLv3 port, long-term license route undecided.
- **[f_quasi.md](f_quasi.md)** 🟢 — Shepard-zoom quasicrystal generator with a gradient outlet, built as f_quasi and live-checked; the Relief and Slope-hue looks were not built.

Many of these came from michaelerule/webgpgpu. Eight themes mined from michaelerule/webgpgpu by the omp run `webgpgpu-ideas-1` (drafts and report in `f_omp_runs/webgpgpu-ideas-1/`), each checked by a verifier against the shader files and the f_ inventory, none tried in Max. Working names are placeholders.
- **[gap_area_module_ideas.md](gap_area_module_ideas.md)** ⚪ — Spitballed module ideas aimed at empty cells of the axis space, each graded by whether a chain of existing modules could do it. The hub for the per-idea notes split from it.
- **[afterimage_opponent.md](afterimage_opponent.md)** ⚪ — Opponent-channel adaptation: Troxler fading of static content and complementary afterimages after a cut. Habituation is covered elsewhere; the opponent-color part is the missing piece.
- **[beat_heterodyne.md](beat_heterodyne.md)** ⚪ — Two spatial frequencies multiplied give a visible difference pattern. Probably a recipe: two stripe generators through a multiply blend. Worth a quick test before building anything.
- **[defect_events.md](defect_events.md)** ⚪ — Compare frames of an f_cgl or f_nematic field and send a message on each defect birth and death, to drive audio or control. Offline 2026-12-22: tracking works, but events come 37 to 162 a second. Needs a list of positions from f_singularities.
- **[developer_latent_image.md](developer_latent_image.md)** ⚪ — A picture sets an initial concentration that develops with its own kinetics: solarization, the Eberhard effect, and with a precipitation term Liesegang banding. Offline 2026-12-22: development alone is a filter; precipitation is not, but made outlines, not bands.
- **[e_paper.md](e_paper.md)** ⚪ — A bistable-pigment display stage with partial updates, so ghosts of earlier frames remain; a drive-time dial is the regime control. Passes offline, and no chain of ours matches it. Spec drafted 2026-12-22. Not built.
- **[excitable_motion.md](excitable_motion.md)** 🟢 — Moving things in a picture trigger waves that annihilate and leave refractory tails. Built as f_fn (Stimulus: Difference) and looked at live by Matt.
- **[frost.md](frost.md)** ⚪ — Dendritic frost growth on glass, with a luminance-derived temperature map steering nucleation. Offline 2026-12-22: slowing the picture first lets the ferns survive busy motion. Spec drafted. Not built.
- **[heightfield_view.md](heightfield_view.md)** ⚪ — Render a solver's scalar field as a lit 3D landscape. Max can do this natively; the f_ value would be a wrapper that follows the texture type. Feasibility in the pix chain is unknown.
- **[ising_halftone.md](ising_halftone.md)** ⚪ — The image is the external field of a spin model, with temperature as the regime dial. Mostly covered: f_ca has an Ising rule whose texture inlet sets the field. Open: whether a picture-first version adds anything.
- **[pendulum_field.md](pendulum_field.md)** ⚪ — A double pendulum in every pixel (angles and velocities in one RGBA ping-pong); neighbors start together and drift apart. With a coupling dial it is a lattice of chaotic oscillators. Fills the self-sustaining by pointwise cell.
- **[pendulum_lfo.md](pendulum_lfo.md)** ⚪ — An f_lfo-style 1x1 control source whose 0 to 1 value comes from a double pendulum, so the modulation is deterministic but never repeats. Two copies started a hair apart diverge. Concept.
- **[physarum.md](physarum.md)** 🔵 — Agents deposit and follow their own trail, forming networks. Tried as a recipe in Max (Matt, live, 2026-12-15): f_particles Ascend, a feedback trail and a blur in a loop works roughly. Tuning and a closer look owed.
- **[propagate.md](propagate.md)** ⚪ — Treat the image as an aperture and propagate it by an angular-spectrum phase: Talbot self-images near, diffraction spikes far. Includes a speckle mode. Works at 256 offline 2026-12-22; on simple pictures it is mostly soft ringing.
- **[rain_on_glass.md](rain_on_glass.md)** 🟢 — Drops nucleate, grow, coalesce and run down a pane, each refracting the scene as a small lens. Offline 2026-12-22: with trails and joined outlines it reads as water and plays well (rain, gusts, picture). Matt: "really great". Built 2026-12-23 as f_rain.
- **[relight.md](relight.md)** ⚪ — Treat luma as a height map and add a movable authored light. A gradient plus a shading blend does most of it; the risk is that it reads as an emboss filter unless the light motion carries it.
- **[rivalry.md](rivalry.md)** 🟢 — Two pictures compete per point with mutual inhibition and slow adaptation: flipping patches and dominance waves, a regime dial from blend to stuck. Built as f_rivalry.
- **[sandpile.md](sandpile.md)** 🟢 — Abelian sandpile with rain, lump, mask and wind inputs, built as f_sandpile and tuned live with Matt.
- **[sensor_blooming.md](sensor_blooming.md)** ⚪ — A stateful camera stage: full-well capacity with overflow bleed along the sensor (blooming) and lag. Offline 2026-12-22: a filter reproduces about 90% of it, so a chain is enough.
- **[spectral_freeze.md](spectral_freeze.md)** ⚪ — Hold a moment's magnitude spectrum while the phase moves. Offline 2026-12-22: random phases look like noise, which f_phasemag should already give from a held picture and noise; a wave-like phase makes shapes spread as rings.
- **[thin_film.md](thin_film.md)** 🟢 — A draining soap film you can stir, tilt, blow on and pop: thick film sinks, thin film rises, and color comes from thickness. Offline 2026-12-22: passes every limit and does what a flow plus a color map cannot; Matt likes the clip. Built as `f_soap`, closed 2026-12-25 on Matt's go (`.specify/stable/f_soap/`).
- **[twin_run.md](twin_run.md)** ⚪ — Run two copies of a chaotic solver (f_ks) from a tiny perturbation and show where they diverge. Two instances and a difference blend get most of it; a perturb message is missing.
- **[axis_placements.md](axis_placements.md)** 🔵 — Claude's inferred placement of 66 texture modules on axes 1 to 5, 7 and 9, with the empty cells and blind spots. Read by build/axis_coverage.py. Not tried in Max.
- **[agent_systems.md](agent_systems.md)** ⚪ — Agent systems beyond Physarum: boids, ant trails. Offline 2026-12-22: boids through blurred shared fields do not flock; they form one ball or an even fog. A pairwise list would be needed.
- **[chaotic_circuits.md](chaotic_circuits.md)** ⚪ — Chua's double scroll, Lorenz and Duffing as modulation sources, a bridge between analog video synthesis and dynamical systems. Not a field; the ceyron notes called Lorenz a stretch. Sibling of the pendulum LFO. Offline 2026-12-22: stable at audio rate with a wide dial from tone to chaos; the figure and the sound both stay (Matt). Spec drafted: .specify/stable/f_attractor/.
- **[convection_instabilities.md](convection_instabilities.md)** 🟡 — Rayleigh-Benard cells, Rayleigh-Taylor and Kelvin-Helmholtz instabilities, marbling and ink in water. Buoyancy is the missing loop; a Rayleigh-Taylor test patch grows curling caps in Max with a smooth dye step. f_rt built 2026-12-20 (with a picture mode), live look passed.
- **[coupled_map_lattices.md](coupled_map_lattices.md)** ⚪ — Chaotic maps (such as the logistic map) coupled across a grid: defect chaos and spatiotemporal intermittency, one cheap pass per frame. The pendulum field idea is a related lattice of oscillators.
- **[cracks_craquelure.md](cracks_craquelure.md)** 🟢 — Crack networks, craquelure and mineral dendrites: network shapes that f_ca's river rule only partly covers. Offline 2026-12-22: a shrinking film bonded to a surface reads as dried mud at 3,000 points, with one invented rule. A scratch patch in Max holds 60 fps and Matt likes it (live). Built 2026-12-23 as f_crack.
- **[dendrites_fractal_growth.md](dendrites_fractal_growth.md)** 🟢 — Snowflakes, diffusion-limited aggregation, viscous fingering, lightning. Offline 2026-12-22: branches that grow toward light follow moving pictures and respond fast if unlit tips pull back; without that they fill the frame; Matt likes how they play (clips). Built 2026-12-23 as f_branch. Frost has its own note.
- **[escape_time_animated.md](escape_time_animated.md)** ⚪ — Animated Julia and Newton escape-time fractals; f_apollonian is the nearby existing idea. Concept.
- **[faraday_waves.md](faraday_waves.md)** 🟢 — Standing-wave patterns (squares, hexagons, quasi-crystals) from a surface driven at audio rate; a bridge between f_chladni and the audio side. One of Matt's three first picks in the survey. Offline 2026-12-22: pitch and loudness can play stripes, squares and hexagons quickly; close to f_swift. Matt: outstanding. Built as f_faraday, looks pass (Matt, 2026-12-24).
- **[ferrofluid_spikes.md](ferrofluid_spikes.md)** ⚪ — Rosensweig instability: a magnetic field raises a regular lattice of spikes in a ferrofluid. Concept; the survey gives it a single line.
- **[foam_coarsening.md](foam_coarsening.md)** ⏸ — Foam and grain-boundary coarsening (a Potts model) and spinodal decomposition; f_vf_ch covers part of the latter. Offline 2026-12-22: foam as a graph is sound and keeps going, but stills look much like Voronoi, so motion decides it. On hold (Matt, 2026-12-22).
- **[lenia.md](lenia.md)** ⚪ — Continuous cellular automaton with creature-like patterns. The survey's read is probably not, because creatures tend to die out or stay isolated (unverified). Kept as a record, not a lead.
- **[moire_gratings.md](moire_gratings.md)** 🟡 — Two threads. Layer moiré only earns a module as an encoder plus matching revealer (hidden image, barrier animation, magnifier); the Talbot carpet (f_talbot) is checked offline and has a draft spec, `.specify/paused/f_talbot/spec.md`. Nothing built.
- **[morphogenesis_growth.md](morphogenesis_growth.md)** ⚪ — Turing patterns on growing domains, phyllotaxis, venation networks and animal coat patterns. Phyllotaxis is deterministic and nonrepeating. f_turing is the static-domain note.
- **[quantum_wavepackets.md](quantum_wavepackets.md)** ⚪ — Wavepacket spreading and quantum-billiard scars, reusing the spectral solver machinery of the existing PDE modules. Concept, from memory.
- **[strange_attractor_density.md](strange_attractor_density.md)** ⚪ — Clifford and de Jong attractor density plots: nonrepeating shapes built by accumulation, not a field. The survey notes that f_caustic accumulates splats; whether that generalizes is unchecked.
- **[chroma_bleed.md](chroma_bleed.md)** ⚪ — Blur only the chroma planes so color smears wider than luma; the one encode step other looks lean on. Worth building only if another artifact needs it. Concept.
- **[composite_ringing.md](composite_ringing.md)** ⚪ — Encode to a carrier and decode again, so ringing, dot crawl and cross-color rainbowing depend on the edges in the picture. Research-grade in the media map.
- **[generation_loss_feedback.md](generation_loss_feedback.md)** ⚪ — Iterate a degrade step (quantize, blur chroma, re-encode) inside a feedback loop so the image evolves and builds up damage, instead of carrying a fixed filter. Concept, priority 2 of the media map.
- **[held_block_faults.md](held_block_faults.md)** ⚪ — Hash-selected blocks hold the previous frame, so a stale patch persists after a bad decode; the held-reference half of f_mosh with a patchy refresh mask. Concept.
- **[interlace_tearing_rolling_shutter.md](interlace_tearing_rolling_shutter.md)** ⚪ — Artifacts that depend on real motion between frames: interlace combing, display tearing, rolling-shutter skew. Needs two-frame memory or a moving source. Priority 3 of the media map.
- **[reader_anchor.md](reader_anchor.md)** ⚪ — Attach a lens, displacement, droste center or vortex site to the objects a reader finds. Needs positions as numbers unless the effect can read a mark texture. Use 7 of the parent's ten.
- **[reader_closed_loop.md](reader_closed_loop.md)** ⚪ — The consumer writes into the very field the reader reads, so objects shape the field that makes them. Offline 2026-12-22: on f_nematic it stays bounded and adds curls and cores, but it cannot keep a passive field alive.
- **[reader_force_field.md](reader_force_field.md)** ⚪ — Every core f_singularities finds becomes a vortex or source with dials for curl and convergence, following its core with no tracking. Offline 2026-12-22: Route 1 works from existing modules.
- **[reader_measure.md](reader_measure.md)** ⚪ — A scope-style module measuring a reader's object set: nearest-neighbor distance, charge balance, clustering. None built. Use 9 of the parent's ten.
- **[recapture_moire.md](recapture_moire.md)** ⚪ — Apply a display stage and then a capture stage so two grids interfere: moiré between pixel grid and sensor, found-footage look. Shared with optics_map's moire row. Priority 4 of the media map.
- **[sync_loss_state.md](sync_loss_state.md)** 🟢 — Vertical roll and horizontal tearing driven by a lock that is lost and regained, with state, not a fixed overlay. Needs a frame clock. Concept from the media map. Offline 2026-12-22: a real lock works and plays, but its strong settings look like a stock TV fault. Matt: outstanding. Built 2026-12-23 as f_slip.
- **[bismuth.md](bismuth.md)** ⚪ — Bismuth hopper-crystal generator: square stepped terraces from seeds, with a height outlet colored like oxide film. Concept only; nothing built.
- **[f_excitable_spike.md](f_excitable_spike.md)** 🟢 — Spike: excitable media (FitzHugh-Nagumo, Barkley) in the f_gs explicit stepper. Answered; led to the stimulus-driven module f_fn, which is built.
- **[rivalry_beyond_the_mask.md](rivalry_beyond_the_mask.md)** 🔵 — What f_rivalry could do beyond a self-switching mask. 2a is f_blend's Color mode. Non-mask options run in NumPy: gradient-domain looks best, per-frequency tamed to a workable recipe, bistable palette needs retuning. Nothing built or seen in Max.
- **[grammar_growth.md](grammar_growth.md)** ⚪ — Rewrite rules (L-systems) drawn as strokes: branching forms from a short rule string. A line-drawing cousin of f_substitution. Concept.
- **[growing_line.md](growing_line.md)** 🔵 — One closed curve that keeps lengthening while avoiding itself, so it folds into coral or brain-like shapes. Differential growth. Offline 2026-12-22: fast and stable, and with shrinking in the dark it keeps moving. A scratch patch in Max follows his image well and Matt likes it (live). Spec drafted: .specify/stable/f_meander/.
- **[jammed_grains.md](jammed_grains.md)** 🟢 — Colliding discs that jam, pile and avalanche in flat 2D, pushed by a vecfield and drawn to a texture. First spike of the non-pix set; about 3,000 discs hold 60 fps under gravity (Matt, live).
- **[point_morph.md](point_morph.md)** ⚪ — Every dot of picture A is assigned a dot of picture B and travels there, so a transition moves matter instead of fading. Offline 2026-12-22: a cheap pairing gets within 2 to 15% of the best one. Concept.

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
- **[m4l_ui_design.md](m4l_ui_design.md)** 🔵 — What a Live-style panel would change, with scratch strip experiments on two modules; unchecked against Live, real modules untouched.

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
- **[audio_inspired_visual.md](audio_inspired_visual.md)** 🟡 — Audio ideas that act on images: doorways A to D are built as f_dynamics, f_wavetable, f_crossover and f_vf_resonate; the rest is open.
- **[cross_synthesis.md](cross_synthesis.md)** 🟡 — Audio cross-synthesis for two textures: f_convolve and f_phasemag built and parked, f_midside at phase 0; vocoder and frequency shifter unbuilt.
- **[f_util_audio_spectra.md](f_util_audio_spectra.md)** ⚪ — Audio spectral
  *character* extractor (energy/tilt/flatness/flux/bang), fixed 4-band split
  at musically meaningful crossovers, for post-mix/complex-soundscape input.
  Parallel to `f_util_profile` but audio→control instead of GPU→CPU.
- **[f_util_vary.md](f_util_vary.md)** 🧰 — A general randomizer as a percentage over a chosen parameter list: per-target amount and chance, groups with correlation (plates are groups), wobble, trim, seed, bake to a preset (Matt, 2026-11-10/11). `f_misregister` folds in as one preset of it. Sits on top of `f_util_scoped_presets`. Placeholder name; concept only.
- **[f_util_row_engine.md](f_util_row_engine.md)** ⚪ — A shared row-table engine extracted from `f_util_vary` (engine owns the table, scripted row bpatchers, saved via the host's presets): Matrix 2, the tagged-texture router, macros, modulator bank, strike table and cue list are the same table with different columns. Parked 2026-11-13; inferred beyond Vary.
- **[f_util_scoped_presets.md](f_util_scoped_presets.md)** 🧰 — A custom scoped `pattrstorage` plus a linked parameter list over any chain of modules: store everything, expose a few dials, one control driving several parameters, presets that morph (Matt, 2026-11-10; a sidecar first). Prompted by `f_misregister` (paused, not parked) and Ableton racks and macros. Concept only; experiment 1 (a scratch patch) is owed to Matt in Max.
- **[f_util_compound_dial.md](f_util_compound_dial.md)** ⚪ — Two-ring jsui dial holding two parameters in one footprint. Not specced or built; waits on the UI density question.
- **[mod_depth_ui_density.md](mod_depth_ui_density.md)** ⚪ — Brainstorm, paused 2026-09-20: showing per-parameter mod depth densely and legibly. Five concepts sketched, none chosen or built.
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
- **[vsynth_lfo_expansion.md](vsynth_lfo_expansion.md)** 🟡 — Ways to grow vs_lfo. f_lfo is built and covers part of the list; the rest has not been checked off.
- **[firefly_clocks.md](firefly_clocks.md)** 🔵 — A handful of clocks that nudge each other when they fire, drifting in and out of sync. A trigger source with a regime dial. Offline 2026-12-22: when neighbors pull and farther clocks push, groups form over most of the dial and never lock. Matt: useful, hears shifting groups. Spec drafted: .specify/stable/f_firefly/. Nothing in Max.
- **[gesture_loops.md](gesture_loops.md)** ⚪ — Record a dial move by hand, then loop, stretch or scatter it across other dials. Time that is performed, not generated. Concept.
- **[homeostat.md](homeostat.md)** ⚫ — Closed 2026-12-21 (Matt), not built. Steering a solver dial toward a set level of activity, whole frame or per area, showed no look that needs it on f_cgl, f_gs, f_fn or f_wc. Kept: recipes for f_gs and f_wc with modules that exist.
- **[slow_scan.md](slow_scan.md)** ⚪ — A picture read out as an audio signal, run through a gen~ resonator or filter, and written back, so each pixel depends on the ones before it. Concept.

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
- **[f_loop_to_cycle.md](f_loop_to_cycle.md)** ⚪ — Treat a video loop's frame position as a phase signal so phase modulation applies to playback. Not specced; f_timemap now reads live-recorded frames per pixel, clip loading and wrap are missing.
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
- **[territory_map.md](territory_map.md)** 🔵 — Draft map of what the library is for (thesis, gap, axes, families, taste filter), written as questions for Matt; 2026-12-11, built from digests, unverified. Precedes the class learning path.
- **[reference_provenance_pilot.md](reference_provenance_pilot.md)** 🔵 — Pilot (2026-12-11, Claude, offline): `f_ks`, `f_halftone`, `f_vf_fieldmap` reference docs and helpfiles read as a skeptical user: where each technique came from, what backs it, what is still unanswered, and doc/helpfile drift (four stability figures in `f_ks`, 57 of 64 helpfiles point to docs/ that does not ship). Format for Matt to react to before scaling.
- **[axes_of_investigation.md](axes_of_investigation.md)** 🔵 — A lens, explicitly not a rule, for finding new
  things to explore: eight phenomenological axes (source of structure, world-to-percept chain stage, state,
  coupling, dial type, fidelity, driver, overlay vs system) with rough module placement and open prompts.
  Interpretive, 2026-11-27.
- **[jit_vision.md](jit_vision.md)** 🔵 — Research and spike plan (2026-12-06, offline): what the Vision package's `jit.vis.*` objects (landmarks, person mask, depth) could feed in f_; spikes V0 to V5, decisions D1 to D4 (Matt's). Nothing run in Max. Facts in `docs/max-reference/jit_vision.md`.
- **[touchdesigner_gap_survey.md](touchdesigner_gap_survey.md)** 🔵 — 2026-12-06: TouchDesigner's operator
  families (TOP, CHOP, SOP, POP, DAT, MAT, COMP, names from Derivative's category pages) read against f_ and
  Vsynth. Top finding: per-pixel stored-frame access (Cache / Time Machine), built the same day as
  `f_timemap`. Also Spring and Corner Pin (no module found), the
  CHOP vocabulary against `dspless_control_modules`, and 3D / point data (POP) recorded as out of scope for
  now (Matt).
- **[bytebeat_video.md](bytebeat_video.md)** 🟢 — Whether bytebeat's counter-formula-truncate idea carries over to video. It does, best as f(x, y, t) per pixel; a scratch patch with adjustable formulas was fun to play (Matt); module f_bitfield built, with typed formulas, examples and a texture inlet (Matt, live). Picture variables proposed 2026-12-16.
- **[substitution_tiles.md](substitution_tiles.md)** 🟢 — Pattern generator from a tiny substitution table, each symbol expanding into a block at every scale; computable per cell without state. Module f_substitution built 2026-12-16, look passed (Matt, live).
- **[beyond_pix.md](beyond_pix.md)** 🔵 — Hub for 22 ideas that do not center on jit.gl.pix: what a pix cannot do, which Max objects can, and the drawing part 11 of them share. Points are proven in f_jam; lines work in a scratch patch.
- **[browser_solver.md](browser_solver.md)** ⚪ — Test whether jit.web can run a WebGPU simulation and hand it to Vsynth as a texture. A route question, not a module proposal yet.

## Scratchpad & catch-all

- **[f_splitscreen.md](f_splitscreen.md)** 🟢 — Built 2026-12-18 to 20 (`docs/f-reference/f_splitscreen.md`). Captured 2026-11-27. Split the frame with one
  or two lines (Rect: X, Y or both; Angle: lines at degrees) and show up to four textures,
  one per region; split positions are live params. Composite plus packed RGBA region mask.
  Nothing overlaps in the inventory; `tr.gridwipe` is the closest jit.fx (two inputs). Decided
  2026-11-27: radial = wedges and ring, Reveal and Fit both, name accepted. Angle is aspect-corrected
  on screen. Fit ended up Rect only.
- **[f_weave_scope_questions.md](f_weave_scope_questions.md)** ⚪ — OPEN (captured 2026-11-01): much of what `f_weave` does could be had from straight marks warped by a vecfield; what should the module be, and what should it be called? Tracked as gate `G-weave-scope`; Matt kept the name for now.
- **[scratchpad.md](scratchpad.md)** 🔵 — Loose threads not yet graduated to
  their own file: `f_chladni_audio` spectral normalization, `f_mobius`
  performance-gap complaint, a `f_moire` concept (discovered as an
  unwanted moiré artifact in `f_masonry`), texture-as-structural-modulation
  targets, a generative-face concept (downstream of multi-fixed-point
  vecfields), and a Max native-styles color-theming idea.
- **[webgpgpu_small_maybes.md](webgpgpu_small_maybes.md)** ⚪ — Five small items: mean and
  variance outlet, marching-squares contour glyphs, sigmoid curve for `f_tone_curve`,
  colormap sampler, scale-selective gradient for `f_vf_fieldmap`.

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


