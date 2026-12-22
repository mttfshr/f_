# TouchDesigner operator survey: what it suggests f_ is missing

_Written 2026-12-06. Offline reading by Claude; nothing was run in Max or in TouchDesigner.
**Status:** 🔵 survey, no decisions beyond the two Matt made on 2026-12-06 (below)._

**Provenance.** Operator names are from Derivative's own category pages (docs.derivative.ca
`Category:TOPs`, `CHOPs`, `SOPs`, `POPs`, `DATs`, `COMPs`, `MATs`), fetched 2026-12-06 and
parsed for names only, so the lists are complete but carry **no parameter detail**: what an
operator does below is from its name and general knowledge *(inferred)* unless marked.
f_ and Vsynth coverage is from `docs/f-reference/module-inventory.md`,
`docs/vsynth-reference/module-inventory.md` (names), `docs/max-reference/jit_fx.md` and
`jit_fx_vs_ideas.md`, `.specify/gates.md` and a keyword search of `ideas/`. Vsynth
equivalents are matched **by module name only**. Not opened: the Vsynth patchers, any
TouchDesigner help.

**Decisions (Matt, 2026-12-06).**
1. 3D and point data (SOP, POP, MAT, instancing) is **out of scope for now**, maybe later.
   **Reopened in part (Matt, 2026-12-21, chat):** point data and instancing are back in scope for flat 2D work
   (first case: a 2D physics spike). Full 3D (SOP, MAT, lit scenes) stays out.
2. Frame-history access (below, item 1) is **wanted**.

## How TouchDesigner is organized, and where f_ sits

Seven families that only connect within themselves, with converters between them: **TOP**
(2D images), **CHOP** (numeric channels: motion, audio, control), **SOP** (3D geometry),
**POP** (point data with attributes, the newest family), **DAT** (text and tables), **MAT**
(materials), **COMP** (containers, 3D objects, UI panels).

f_ is a TOP library with a typed second layer (vecfield, tensor) and a thin control layer
(`f_lfo`, `f_util_vary`, `f_util_matrix_2`, `f_util_profile`). Most of TouchDesigner's TOP
list is I/O, sensors and plumbing (about 40 of roughly 170 names are cameras, NDI, Syphon,
Kinect-style devices and file or stream in/out); the image operators that remain mostly
have a Vsynth or f_ counterpart. The richness is in the CHOP and POP families.

## Gaps, ranked

### 1. Per-pixel access to stored frames (Cache TOP, Cache Select TOP, Time Machine TOP)

TouchDesigner keeps N frames and lets a texture choose which frame each pixel reads: slit
scan, time displacement, echo.

**Built 2026-12-06: `f_timemap`** (`docs/f-reference/f_timemap.md`), a 3D-texture ring read per pixel by a
shader. The gate named below is closed; the rest of this item is the survey as written before the build.

**Already on the books.** This was gate **P-wavetable-clip** (Parked 2026-11-26; Matt listed
it among the readings most like what to build and chose the accumulator first, which became
`f_wavetable`'s Accumulate mode). Related notes: `ideas/xray_package_candidates.md` §1
(`3dbuffer` + `timecube`, whose map mode is a per-pixel frame index on the CPU, and whose
modes 0 and 1 are slit scan), `ideas/f_texture_sampler.md` option A (indexed reads of
stored frames), `ideas/f_loop_to_cycle.md` (per-pixel phase offset into a loop). The Vsynth
side: `vs_frame_delay` is a 60-texture `jit.gl.textureset` ring buffer with delay / counter
/ random playback, but **one tap only** (`docs/vsynth-reference/module-inventory.md` line 252); multi-tap
reads are listed as missing.

**What TouchDesigner adds:** nothing new technically; it confirms the thing is a standard
primitive (three operators for it) and names the shape: a cache (write side), a select
(read one slot), and a per-pixel read driven by a texture (Time Machine).

**Open question (from the gate and the xray note, not answered here):** can a
`jit.gl.pix` read an arbitrary `textureset` slot, or does it need an atlas texture? The
cheapest first answer is the CPU probe in `xray_package_candidates.md` (`3dbuffer` +
`timecube`, map mode). Overlap with jit.fx: `tp.delay` exists (not read for taps).

**Tripwire:** the gate's "Clears when: Matt wants it" is met by decision 2 above. The gate
row is annotated; moving it to a spec is Matt's call.

### 2. Control-signal vocabulary (CHOP family)

TouchDesigner CHOPs relevant to f_: Lag, Filter, Spring, Slope, Speed, Hold, Limit,
Trigger, Timer, Count, Logic, Math, Envelope, Trail, Keyframe, Sequencer, Event, Beat,
Clock, Analyze, Resample, Cycle, Delay, Noise, LFO, Pattern.

Coverage:
- **Covered in `ideas/dspless_control_modules.md`** (concept only): trigger generators,
  asymmetric slew, hysteresis, hold, quantize, median, a clock; `f_util_envelope` first
  slice; trigger outlets on `f_lfo`. This is a known direction.
- **Covered at texture level by jit.fx:** `slide` (per-pixel one-pole, `slide_up` /
  `slide_down`) and `tp.filter` are Lag / Filter for images (`jit_fx.md:130`).
- **Not found in `ideas/`:** **Spring** (a second-order, overshooting follower; one keyword
  hit elsewhere), **Count / Logic** as control operators, **Timeline / Keyframe /
  Sequencer** (time-structured control). Max has `line`, `slide`, `timer`, `counter`, so
  whether any of these deserves a module rather than a patch cord is the question *(open)*.

### 3. Texture to numbers (Analyze TOP, Spectrum TOP, Threshold, Blob Track, Optical Flow)

Optical flow is `f_vf_lk`. Blob tracking is a `cv.jit` route (`docs/max-reference/cv_jit.md`;
see also gate P-cores-sibling-reader). Per-frame min / max / mean readback is planned in
`ideas/f_util_analysis.md`, with `f_util_profile` and `f_singularities` as proof that the
GPU-to-CPU readback works. jit.fx has `an.*` (`jit_fx.md`, `jit_fx_vs_ideas.md` rows for
`f_deflicker` use `an.mean`). A backlog item TouchDesigner confirms, not a new gap.

### 4. Single-purpose image operators

| TouchDesigner | f_ / Vsynth status (by name) |
|---|---|
| Corner Pin (a homography) | **No module found.** `vsynth_gaps.md` rated projective transforms low priority, "no clear aesthetic motivation"; a projection setup is the motivation TouchDesigner users have |
| Tone Map, Normal Map, SSAO, Denoise | None found. Normal map from a height is near `f_vf_fieldmap` (gradient). Tone map relates to gate G-linear-light |
| Lookup, Ramp, Function, Math, Level | `vs_transfer_curves`, `vs_cos_palettes`, `vs_op1`, `vs_op2`; LUT note `ideas/lut_curve_and_color_controls.md` |
| Edge, Emboss, Convolve, Blur, Luma Blur, Bloom | `vs_edges`, `vs_convolve`, `f_lens` halation, `f_vf_glow`; `ideas/glow_profile_and_afterimage.md` |
| Chroma Key, Matte, Over / Under / Screen / Add | `vs_chroma_key`, `vs_luma_key`, `vs_blendmode_mixer`, `vs_alpha_blend` |
| Mirror, Tile, Flip, Lens Distort | `f_ngon`, `vs_flip`, `f_lens`, `vs_fish_eye` |
| Displace, Remap | `vs_displacement`, `f_vf_warp` |
| Feedback | the temporal pattern (`temporal_synthesis_architecture.md`) |
| Crop, Fit, Resolution, Layout, Transform | **Not checked**; probably Jitter-side |
| GLSL TOP, GLSL Multi TOP | the pix codebox (`jit-gen-codebox`), multi-outlet modules |

### 5. 3D and point data (SOP, POP, MAT, instancing, particles)

**Out of scope for now** (decision 1; flat 2D point data and instancing reopened 2026-12-21). Recorded so it is not rediscovered: POP treats
points with attributes as a data type, with Field, Force Radial, Proximity, Neighbor,
Trail, Accumulate, Lookup Texture and GLSL operators. The nearest f_ pieces are
`f_particles` (262,144 points, a field pushes them), `f_vf_seeds` (seed coordinates) and
`f_singularities` (defect points read from a field); the ideas `point_readers_downstream.md`
and `seed_distribution_beyond_grid.md` touch the same ground. **Reopen when** a point-data
type is wanted between modules (a texture of positions or attributes, as vecfield is for
vectors).

### 6. Concepts rather than operators

- **A generic converter pair** (CHOP to TOP, TOP to CHOP). f_ does this ad hoc: `f_lfo`
  writes a 1x1 texture, `f_util_profile` writes profile textures, `f_vf_split` splits
  fields. A shared convention may already be implied by `ideas/field_object_bridge.md` *(not
  read)*.
- **Parameter binding and export** (Bind CHOP, parameter exports) is what
  `f_util_matrix_2` and `f_util_vary` partly do by message.

## Where f_ is ahead

Nothing in TouchDesigner's operator lists resembles the spectral solvers (`f_ks`, `f_cgl`,
`f_wc`, `f_nematic`, `f_wave_field`), the tensor family (`f_tf_*`), the typed field
contracts, or `f_singularities`. TouchDesigner's fluid tools are NVIDIA Flow and Flex
(vendor-specific). This is a statement about names in the lists, not about what a
TouchDesigner network can build from GLSL.

## Overlap statement (for the ideas-note rule)

Overlaps `xray_package_candidates.md`, `f_texture_sampler.md`, `f_loop_to_cycle.md`,
`dspless_control_modules.md`, `f_util_analysis.md`, `vsynth_gaps.md` and the jit.fx
`slide` / `tp.*` / `an.*` objects as set out above. Genuinely new: Spring, Corner Pin, the
POP point-data type (parked), and the converter-pair concept.

## Gates touched

**P-wavetable-clip** (closed: built as `f_timemap`, row removed 2026-12-06). **P-cores-sibling-reader**
(blob route, unchanged). **G-linear-light** (tone map, unchanged). Not scanned beyond a
read of the gates table; no other row names these topics.
