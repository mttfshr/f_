# Spec: f_convolve (convolution with an impulse-response texture, "visual reverb")

_Created: 2026-11-25_
_Status: Draft, not built. **Resolved with Matt: nothing yet**; every gate below is Claude's proposal. Nothing was tried in Max or run. Shares the DFT pair with `f_phasemag` and `f_freqshift` (overview S3, Q6)._
_Origin: `ideas/cross_synthesis.md` section 3, extracted 2026-11-25 (offline, Claude). Overview and shared decisions: `.specify/cross_synthesis/overview.md`._

In audio, convolution reverb multiplies the input's spectrum by the room's impulse response (IR) and every event is smeared into the IR's shape. On textures: convolve the frame with an IR texture, so every bright dot becomes a copy of the IR. IRs: a Gaussian (blur), a ring (halo, bokeh), a star or polygon (glints), a photograph, or a living field from `f_ks`, `f_wc` or `f_wave_field`. A separable Gaussian is already cheap and `vs_convolve` is 3x3; the gap is an arbitrary, large, non-separable IR, which is N² taps per pixel in space and cheap only through a transform.

---

## Clarifications

### Resolved with Matt

None yet.

### Proposed by Claude, not decided

- **G1 Name.** `f_convolve` (gate N1; not `vs_convolve`, which is the 3x3).
- **G2 Route (the note's table).** The repo's GPU DFT, at 256² (route b/d), per overview S3 option (a): the module carries its own forward, multiply and inverse stages built from `src/f_vf_fluid/gen_dft.py` (`fx fy iy ix`, N = 256 baked in). Not spatial taps (route a: only a tiny IR is feasible, inferred) and not `jit.fft` / `MaxFFT2D` on the CPU (route c: readback and a frame of latency, never measured here). If Matt picks overview Q6 (b), this becomes two modules around a spectrum texture type.
- **G3 Soft by design (note's Q4).** Source and IR are minified to the 256² grid and the result magnified to render size, so the output is soft, like `f_ks`. The module is for large bold kernels, not crisp detail; the helpfile says so. Render-size crisp convolution would be a different method.
- **G4 Inlets.** in0: source texture (+ control). in1: IR texture (optional, `vs_inState`). No IR connected: the IR is a delta (identity), so the output equals the source (softened by the 256² grid).
- **G5 IR normalization.** `ir_normalize` toggle, default on: the IR is divided by its sum so the output keeps the source's brightness. Off: a raw IR brightens or darkens the picture (the note's warning, citing the bloom docs). A zero-sum or negative-sum IR with normalize on is treated as a delta (guard, inferred need).
- **G6 Channels.** R and G ride one complex field (real and imaginary parts) and B another, with one monochrome IR (luma of the IR texture) shared by all channels. This packing is valid because convolution with a real kernel keeps the real and imaginary parts separate (overview S5a, derived by Claude, to be confirmed in NumPy first). A per-channel color IR is a later gate: it needs three IR spectra.
- **G7 Edge (periodic wrap).** The DFT convolves circularly, so a bright feature at the right edge leaks onto the left (the note: Unreal's convolution bloom has a buffer for this). `edge` menu: **Wrap** (toroidal, the repo's solvers already treat the frame as a torus; default, cheapest) or **Pad** (source minified into the central half of the grid, 128² of useful image, so the circular wrap stays outside the picture; costs half the resolution). Matt picks the default after seeing both.
- **G8 Per-frame IR transform.** Every stage of a `jit.gl.pix` chain runs on every draw (inferred; there is no skip-when-unchanged in the chain's design, `docs/max-reference/intraframe_multipass_architecture.md`), so the IR's forward transform costs two more passes each frame unless its spectrum is supplied as a texture (note's route d: computed once, offline or in `jit.fft`, uploaded). v1 does the IR transform in the chain every frame (no new texture type); route d is a later gate tied to overview Q6.
- **G9 Output.** The real part of the inverse, times `gain`, mixed by `mix_pct`, clamped 0 to 1 at the outlet. A non-normalized or ringing IR (negative lobes) can produce negative values; clamp at the outlet only.
- **G10 Controls.** `gain` (linear, default 1), `mix_pct` (0 to 100, default 100), `ir_normalize`, `edge`, `bypass`. An `ir_scale` (stretch the IR texture before the transform) is a later option.
- **G11 Bypass.** Source texture on the outlet; the DFT stages skip their work where the chain allows (as `f_crossover`'s blur stages copy their input when idle).
- **G12 Menu category** (`G-menu` open) and helpfile (`f-helpfile` skill, with a real IR demo).

---

## User Stories

### User Story 1 - A bright dot becomes the IR (Priority: P1)

**Why**: the definition of convolution; every other result follows if this holds.

**Independent Test**: a single bright texel on black, convolved with a star IR, reproduces the IR (centered at the dot, within the 256² grid).

**Verify**: test: `tests/modules/convolve/test_convolve.py` (NumPy mirror using `np.fft.fft2`, and a separate direct circular convolution as the reference; the repo's own check says the DFT stages match `np.fft` to about 1e-7 relative, per the idea note and `numerics-and-limits.md`, not re-run); bench: `tests/modules/convolve/bench_convolve.py`, GPU against the mirror on a dot, a line and a noise frame.

**Acceptance Scenarios**:
1. **Given** a one-texel impulse, **When** convolved with a star IR (normalized), **Then** the output is the IR within the recorded tolerance.
2. **Given** a Gaussian IR, **When** run, **Then** the result equals a Gaussian blur of the same sigma (cross-check against the `f_crossover` mirror's exact Gaussian, at the 256² grid).
3. **Given** no IR connected, **When** run, **Then** the output equals the source passed through the grid (minify, magnify), within the tolerance.

### User Story 2 - Color and normalization (Priority: P1)

**Independent Test**: an RGB frame convolved with a real IR equals the three channels convolved separately; with `ir_normalize` on a uniform frame keeps its level, off it scales by the IR's sum.

**Verify**: test: mirror, the R+iG / B packing against three separate real convolutions; a uniform frame with normalize on and off; bench: GPU against the mirror.

**Acceptance Scenarios**:
1. **Given** a color frame, **When** run, **Then** each channel equals its own convolution with the IR (the packing leaks nothing between R and G).
2. **Given** a uniform frame at level 0.5 and normalize on, **When** run, **Then** the output is 0.5.

### User Story 3 - The edge behaves as chosen (Priority: P2)

**Independent Test**: a bright dot near the right edge, Wrap: a copy appears at the left; Pad: it does not.

**Verify**: test: mirror, an edge impulse in both modes; bench: GPU the same.

**Acceptance Scenarios**:
1. **Given** an impulse near the right edge, **When** run in Wrap, **Then** energy appears at the left edge.
2. **Given** the same, **When** run in Pad, **Then** no energy crosses the frame.

### User Story 4 - Cost is known, and the module is a forward chain (Priority: P2)

**Verify**: bench cost at the 256² grid and at 512 squared and 1080p render sizes (the grid is fixed; render size changes only the minify and magnify stages); a changed source or IR appears in the same frame.

### User Story 5 - Bypass and empty inlets (Priority: P3)

**Verify**: contract bench; manual: nothing in, no error.

---

## Requirements

### Functional Requirements

- **FR-001**: The module MUST convolve the source with the IR by multiplying their spectra on a 256² grid (G2), returning the real part of the inverse.
- **FR-002**: The IR MUST be taken from inlet 1 as luma and shared by all channels (G6); an unconnected inlet is a delta (G4).
- **FR-003**: `ir_normalize` MUST divide the IR by its sum with a guard for a non-positive sum (G5).
- **FR-004**: `edge` MUST offer Wrap and Pad (G7) with the behavior of User Story 3.
- **FR-005**: The DFT stages MUST be float32 end to end with `nearest()` reads at texel centers (the repo's rule, `gen_dft.py` docstring and `jit-gen-codebox`), no `char` hop.
- **FR-006**: The module MUST be a forward chain with no frame delay.
- **FR-007**: The output MUST be at render size, with the grid fixed at 256² and magnified by the library's usual path (as `f_vf_fluid`).
- **FR-008**: `bypass` per G11.
- **FR-009**: The three DFT-based modules MUST draw their stage code from one shared generator, so a transform fix lands once (G2, overview S3 option a).
- **FR-010**: Built from `src/f_convolve/definition.py` by `build/build_patcher.py`.

### Non-Functional Requirements

- **NF-001**: Cost measured on the bench; no target before the first run. The idea note's documented basis is about 0.5 to 0.65 ms per DFT pass at 256² (`f_vf_fluid.md`), so source transform (2 passes) plus the IR's (2) plus the multiply and the inverse (2) is about 6 to 7 passes, roughly 3 to 4.5 ms, inferred.
- **NF-002**: Codebox matches the mirror within the tolerance recorded at the first run; contract bench passes.
- **NF-003**: One 256 literal per generator output, as `gen_dft.py` asserts; no size choice without regenerating (G3).

## Success Criteria

1. An impulse returns the IR; a Gaussian IR matches a Gaussian blur, both within recorded tolerances.
2. Color channels do not leak into each other.
3. The Wrap and Pad edge cases behave as in User Story 3.
4. Matt, live: a bold IR (star, ring) on a sparse bright-on-dark source reads as the IR repeated at each feature (recorded with the date).
5. Cost reported from the bench with the log path.

## Edge Cases

- Dense photo with a wide IR: mush (it is a blur). The helpfile says to use bold IRs on sparse sources.
- IR with a negative lobe: ringing, and values below 0, clamped at the outlet.
- A zero IR or DC drift: guarded in G5; a flat IR makes the output the source's mean.
- Aliasing of a fine source or IR when minified into 256² (the repo's own box-average `taps`, `f_vf_fluid.md`).
- HDR hot spots in the IR: the stages are float32, so they survive unless the IR inlet's upstream is `char`.
- Resizing mid-run: no state beyond the frame, so nothing to reseed.
- NaN input: spreads over the whole frame through the transform (inferred; a global effect, unlike a local blur). A guard is a gate.

## Out of Scope

- Render-size crisp convolution; a larger grid (512² is roughly 8 times per pass, inferred).
- Per-channel color IRs, IR stretch, a library of built-in IRs.
- A shared spectrum texture type or two modules (overview Q6).
- Precomputed IR spectra (G8, route d).
- Anything per-bin and nonlinear (`f_phasemag`, `f_freqshift`).

## Provenance and verification state

- Design: Claude, offline, 2026-11-25, from `ideas/cross_synthesis.md` section 3. Matt has not seen these gates.
- The DFT facts (direct O(N) per axis, N = 256 baked in, 0.5 to 0.65 ms per pass, four channels carrying two complex fields) are the idea note's reads of `gen_dft.py` and the docs, not reopened here.
- The R+iG packing is derived by Claude from linearity and is unverified until the mirror test runs.
- No `f_ks` DFT box was opened, and nothing ran in Max.
