# f_ Library: What Each Family Is For

What each family of modules does, a characteristic observed for it (an observation, not a rule; Matt, 2026-12-11), and one or two data flows that show the characteristic at work.

- **This is not a module list.** Every module, its ports and its bypass behavior are in [`module-inventory.md`](module-inventory.md). Type contracts are in `f_vecfield_type.md`, `f_tensor_type.md` and `discrete_item_conventions.md`.
- **The flows are type-correct chains worked out from those docs, not looks anyone has confirmed.** Check each module's own doc before wiring beyond them.
- Ports are numbered from 0.
- Trimmed 2026-12-24 (Claude, offline; Matt's call): two example flows per module and a module table were removed. They are in git, and most were untested.

## Solvers — self-sustaining dynamics

Characteristic: the module is a **solver, not a filter**. It runs a dynamical system and keeps its state from frame to frame: Kuramoto-Sivashinsky chaos, Wilson-Cowan neural fields, a spectral wave field, complex Ginzburg-Landau spirals, an active-nematic Q-tensor, Gray-Scott reaction-diffusion (`f_gs`), an excitable medium (`f_fn`), fingering fluids (`f_rt`), a double pendulum in every texel (`f_pendulum_field`), two pictures in rivalry (`f_rivalry`), and two whose state is a list in a script, a growing tree (`f_branch`) and a cracking film (`f_crack`). Most keep going without input, and several hand over a coherent field as well as the pattern.

Two solvers hand over other types. `f_cgl` outlet 1 is the complex amplitude as a vecfield, and `f_nematic` is the first *emergent tensor source*: its outlet 0 is a raw tensor for `f_tf_hatch`, `f_tf_glyph` and `f_tf_aniso_blur`. Both are temporal and keep running under bypass.

Data flow (solver, defect reader, count):

- `f_cgl` (or `f_nematic`) runs with no input; `f_cgl` outlet 1 (or `f_nematic`'s packed outlet, outlet 1) carries the field.
- `f_singularities` reads the defects of that signed 2-vector field and draws them as soft discs (plus in R, minus in G), and sends an exact count, two bangs (went up, went down) and a rate as control values.

The pattern is both an image and a source of events, with no texture input anywhere in the chain.

Data flow (self-sustaining solver chain):

- `f_ks` outputs a continuously chaotic luma field; feed it as scalar to `f_vf_fieldmap`.
- `f_vf_fieldmap` converts the chaotic texture into a vecfield via central-difference gradient.
- `f_caustic` consumes source + vecfield to accumulate bright sheets in convergence zones (negative divergence).

The solver's internal chaos becomes a coherent direction field via the adapter; `f_caustic`'s accumulation along the field turns it into brightness structure.

## Cells and patterns — drawn from rules and parameters

Characteristic: the picture comes from a **small rule or formula**, not from an input image. The Cells modules (`f_bitfield`, `f_ca`, `f_rulerow`, `f_sandpile`, `f_substitution`) work on grids of cells with integer rules. The Patterns modules draw a continuous figure: Chladni plate modes, a quasicrystal, a wavetable. `f_chladni` and `f_quasi` also put out the gradient of what they draw as a vecfield.

Data flow (Chladni → field effect chain):

- `f_chladni` takes `note` and `amp` messages and puts out luma (the nodal lines, outlet 0), a vecfield (the gradient, outlet 1) and a scalar (outlet 2).
- `f_vf_glow` takes the luma and the vecfield and blooms the pattern along its own field.

The generator needs no texture input, yet hands downstream modules a full vecfield, not just pixels. (`f_chladni_audio` was meant to drive it from sound, but sends messages `f_chladni` no longer takes.)

Data flow (sand):

- `f_chladni` outlet 2 (the scalar) into the field inlet of `f_particles` in Descend mode: 262,144 particles slide off the moving parts and pile up on the still lines, like sand on a plate. In Field mode a vecfield (`f_vf_fluid`, for one) pushes them instead.

## ∇ Fields (vecfield producers) — coherent geometry

Characteristic: outputs are not "textures that look like arrows" but **jointly computed two-channel RG float32** per `f_vecfield_type.md`, so divergence, curl, streamlines are meaningful; zero = (0.5, 0.5). Different producers exist for different *sources* of geometry: parametric (vortex, vortex_multi), texture-derived (fieldmap, flow, repulse), image-structure-derived (tensormap→axisflow), motion-derived (`f_vf_lk`), and simulated (fluid, vorticity, lbm, ch).

Data flow (source-of-geometry spread, four producers one consumer):

- Branch A: `vs_wfg_3` (or any scalar texture) → `f_vf_fieldmap` (geometry from texture gradient).
- Branch B: video input → `f_vf_lk` (geometry from actual motion, confidence output).
- Branch C: `f_vf_vortex` (geometry from a single parametric singularity, mod-textures on cx/cy/convergence/curl).
- Branch D: scalar texture → `f_tf_tensormap` (structure tensor) → `f_tf_axisflow` (seam-free vecfield along image edges).

All four vecfields feed `f_vf_warp`, which displaces source UVs along local field vectors. This is the library's composability thesis: shape the field at the producer layer, keep the consumer fixed.

Data flow (feedback field that keeps moving):

- `f_vf_fluid` stirred by `f_vf_vortex`; its evolving velocity out → `f_vf_vorticity` (adds back fine curl) → `f_vf_advect` (accumulates content over frames) → gradient-of-flow vecfield from `f_vf_advect` outlet 2 → `f_vf_potential` (integrates field magnitude over time into isolines) → scalar to `f_weave` across inlet, turning flow isolines into woven curved lines.

`f_vf_fluid` makes a field that moves on its own, `f_vf_advect` builds content over time, `f_vf_potential` converts that into a static-looking scalar that `f_weave` converts into line geometry.

## ∇ Effects (vecfield consumers) — shared field geometry, different character

Characteristic: all consume `source + f_vecfield` and differ in the accumulation operator (warp: single-sample displacement; streak: integrate along streamlines; glow: 48-step bidirectional accumulation; chroma: counter-offset R/B; prism: per-channel gated RGB separation; advect: frame-to-frame fluid advection; caustic: forward-scatter sheet accumulation; resonate: fading ripples or echoes along the field; potential: field magnitude integrated over time into a scalar). The field is the *shape*, the consumer is the *character*.

Data flow (one field, five characters):

- `f_vf_vortex_multi` (three additive vortex sites) → vecfield.
- Split the output 5 ways to: `f_vf_warp`, `f_vf_streak`, `f_vf_glow`, `f_vf_chroma`, `f_caustic` — each with a common source texture.
- All five outputs are different reads (displace, smear, bloom, color-split, focus-brightening) of identical field geometry.

This shows the abstraction cleanly: the vecfield format is a shared language; the consumer family is a toolbox over that language; `mix_pct` on the composites lets all branches be crossfaded back over the source.

## Tensor — structure over direction

Characteristic: the whole `f_tf_` family treats image **structure as a first-class signal**. `f_tf_tensormap` produces a raw structure tensor (Sobel outer products, box-smoothed, closed-form eigensystem) and a packed orientation form; consumers read *axis and anisotropy* rather than sign-sensitive direction. Outlet 1 is angle-doubled (cos2θ/sin2θ) so the stored field has no branch-cut seam; it is NOT a vecfield, and sign-sensitive consumers must be reached through `f_tf_axisflow` per `f_tensor_type.md`.

Data flow (structure-tensor chain):

- Scalar texture (e.g. `vs_wfg_3` or bfg noise) → `f_tf_tensormap` (raw tensor + packed).
- any vecfield → `f_tf_strain` (raw tensor + packed, from where the flow stretches).
- nothing patched in → `f_tf_author` (raw tensor + packed, set by hand with an angle and up to four points).
- two raw tensors → `f_tf_blend` (raw tensor + packed: fill gaps, add, borrow direction, or turn one's lines by the other's).
- raw tensor → `f_tf_smooth` (temporal one-pole smoothing for stability, opposite axes reinforce).
- smoothed raw tensor → `f_tf_sharpen` (eigengap exaggeration; axis untouched, trace fixed).
- result → `f_tf_glyph`: one oriented ellipse per grid cell, sized by eigenvalue ratio, gated on trace; doubles as the family's debug view.
- Alternatively `f_tf_aniso_blur` to blur only along the tensor's major axis (Weickert-style coherence-enhancing), or `f_tf_hatch` for streamline hatch marks along the axis.
- To reach standard vecfield consumers, `f_tf_axisflow` bridges packed → vecfield (along or across edges), which can then feed the ∇ Effects chain above.

## Discrete Items — structured marks from a shared vocabulary

Characteristic: generators that build **arrangements** (bricks, weaves, stipples, seeds, particles, colliding discs) rather than smooth fields. The grid and mark modules share a param vocabulary (`density`, `phase`, `size`+`stretch`, `softness`) per `discrete_item_conventions.md`, though the same name can mean different quantities in different modules (documented drift, currently known-but-unreconciled).

Data flow (potential → isolines → weave):

- `f_vf_vortex` (or `f_vf_fluid`) vecfield out → `f_vf_potential` inlets 0 and 1 (temporal integration of field magnitude into a 0–1 scalar whose isolines trace the flow; the field is read from inlet 1, and inlet 0 only triggers the frame).
- `f_vf_potential` scalar out → `f_weave`'s across inlet: weave lines become curved isolines of the flow, not straight grids.
- `f_weave` tex out → `f_droste`: weave is distance-field based, so it stays clean under a geometric warp, where `f_masonry` is grid-quantized.

Data flow (seed bombing):

- `f_vf_seeds` consumes a shape texture (inlet 0) + a vecfield (required) + optional mod/color.
- Mark placement and orientation come from the vecfield; the shape texture gives each seed its mark; field-magnitude-driven growth enables true overlap ("texture bombing").
- Output tex = mark color, scalar = mark mask; composite with `vs_alpha_blend_2` or add with `vs_mixer_3`.

## Space & Optics — where a pixel samples from

Characteristic: they change **where a pixel samples from**. Most are stateless single-pass transforms with a fixed analytic map (log-polar Droste recursion, Möbius inversion, hyperbolic tiling, stereographic disk, kaleidoscope fold, stereogram displacement). Others sample other frames (`f_timemap`), shift rows with a lock loop (`f_slip`), bend through water drops (`f_rain`), or work on a 256² DFT (`f_convolve`, `f_phasemag`).

Data flow (generator → geometric warp → color):

- `f_masonry` bricks out → `f_droste` (log-polar spiral, infinite-zoom recursion of the brick wall) → `f_lens` (aberration/distortion/halation, spatially modulated) → `f_tone_curve` (shadow/mid/high) → final.

Structured content from a generator is made recursive, then treated optically.

## Color / Tone and Print — per-pixel color, no displacement

Characteristic: the effect is about *what color a pixel is*, by channel, hue band, luma range, frequency band (`f_crossover`) or blend (`f_blend`). Usually near the end of a chain, and easily interleaved with core modules such as `vs_colorizer`. Most are stateless; `f_dynamics` is not. `f_splitscreen` is filed here too, and lays up to four pictures out in regions. The Print modules turn tone into marks and ink: `f_separate` splits a picture into spot plates, `f_halftone` screens them, `f_engrave` draws tone as lines, and `f_vf_erode` lets ink pool and run.

Data flow (spot-color print):

- `f_separate` outlets 1-3 (plates) → `f_halftone` inlets 1-3 in Plates mode: one screen per plate, each at its own angle.

Data flow (luma-gated color on field output):

- `f_vf_prism` composite out → `f_luma_processor` (adjust sat/lum/hue only within shadow/mid/high) → `f_channel_grader` (per-channel grade) → `vs_cos_palettes` (cosine palette colorize) → output.

## Adapters and Utility — plumbing the type system

Characteristic: adapters let otherwise incompatible modules talk, and each keeps types correct downstream. Utilities route textures, measure them, or send control values (`f_lfo`, `f_pendulum_lfo`, `f_util_vary`).

Data flow (profile-driven masonry modulation):

- any source texture → `f_util_profile` (CPU-side row-column luminance profiler, 128×1 + 1×128 outputs).
- `f_masonry` course/column modulation inlets driven by those profiles.
- Same source → `f_texrouter` (4×4 patch-matrix routing with named presets) to distribute frames across the chain.
- `f_vf_split` → scalar-only consumers (e.g. feed Y channel of `f_vf_lk`'s motion vecfield into `f_masonry`'s drift modulation).

## Audio — parallel subsystem, no texture path

Characteristic: `gen~` and `pfft~` modules with **no GL context**, driven by MSP cables, outside the texture type system. `f_a_ripple` generates a stimulus, `f_a_decorrelate` applies the same modulation to any input, and `f_a_purr` generates a purr and puts out its breath phase as a signal. All three were rebuilt 2026-11-16 and are marked ⚠ in the README: not yet heard in Max.

## Cross-cutting conventions worth knowing

- **Bypass is not uniform.** Most modules pass source; `f_texrouter`, `f_util_profile` hold last frame (freeze); most GPU solvers keep running underneath and emit a neutral texture (`f_vf_fluid` passes its force through), while the script-driven ones stop; `f_tf_smooth` and `f_tf_sharpen` pass their input through exactly. The inventory's second half lists each one.
- **Type boundaries are real boundaries.** `f_vecfield` ≠ tensor ≠ scalar; `f_tf_tensormap` outlet 1 is not a vecfield and sign-sensitive consumers must go via `f_tf_axisflow`. Unconnected inlets decode as neutral/black/grey per the inventory's driving-texture table, with documented traps (e.g. all-zeros decoding to a "phantom" non-SPD tensor in `f_tensor_type.md` rule 5).
- **Temporal modules are consumers of their own history.** Modules marked **temporal** in the inventory have frame-to-frame state; wiring them into the non-temporal part of a chain changes the chain's time behavior.
