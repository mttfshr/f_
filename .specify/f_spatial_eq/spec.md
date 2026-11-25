# Spec: f_crossover (spatial-frequency crossover, then spatial EQ)

_Created: 2026-11-24_
_Status: Draft, not yet built. Gates G1, G2, G3 (outlet count), G4, G5 (units), G6, G7, G8 decided by Matt 2026-11-24; the rest still open, plus one conflict in his G3 answer (G3b). Nothing here was tried in Max._
_Origin: `ideas/audio_inspired_visual.md` section C ("a spatial crossover, then a spatial EQ"), raised with Matt 2026-11-24, with the crossover first and the EQ second. Grounded in offline reads of the installed Vsynth package (`~/Documents/Max 9/Packages/Vsynth/patchers/`: `vs_filter_lp2x`, `vs_filter_lp4x`, `vs_filter_hp4x`, `vs_filter_spat`, `vs_3bandsplit`, `vs_band_splitter`, `vs_convolve`, `vs_mixer_3`, `vs_vca`, `abstractions/vs_2xblur`, `abstractions/vs_bline`), `docs/vsynth-reference/module-inventory.md`, `docs/f-reference/f_tf_aniso_blur.md` and `docs/max-reference/intraframe_multipass_architecture.md`._
_Folder note: this file sits in `.specify/f_spatial_eq/` because that was the placeholder name. Matt chose `f_crossover` (G1), so the folder should be renamed (`git mv .specify/f_spatial_eq .specify/f_crossover`) on his go; paths below already use the new name._

A texture-in module that splits an image by **spatial frequency** (the pitch of the image: broad shapes versus fine detail), the way an audio crossover splits a signal into low, mid and high. Vsynth has no such split: `vs_3bandsplit` and `vs_band_splitter` split by luma value (tonal bands). The first deliverable is the crossover: bands out as textures, and the bands plus the sum reconstruct the input. The second is an EQ, a gain per band inside the same module, that recombines the bands.

---

## Clarifications

### Resolved with Matt (2026-11-24)

- **G1 Name.** `f_crossover`. (`f_spatial_eq` was a placeholder.)
- **G2 Decomposition.** A blur ladder, then differences: successive blurs at increasing radius, each band is one level minus the next, and the residual is the coarsest blur. Not a Laplacian pyramid (no resampling) and not independent difference-of-Gaussians pairs.
- **G3 Bands (outlet count).** "3 bands + residual low + sum". See G3b: the count of crossover dials that goes with it is not settled.
- **G4 EQ placement.** The same module, behind a `mode` menu (Split, EQ), so one blur ladder serves both.
- **G5 Crossover units.** Cycles per frame width, set with two dials (low/mid and mid/high), like audio Hz. Stable across render sizes.
- **G6 Band encoding.** float32 with true signed values on the band outlets (no 0.5 offset).
- **G7 Boundary.** Mirror at the frame edge.
- **G8 EQ gain range.** A linear multiplier per band, 0 to 2, 1 = unity. The clamp to 0-1 happens at out0 only; bands and intermediate values are unclamped.

### Proposed by Claude, not yet decided (these are the Phase 0 gates)

- **G3b Band count versus crossover count (conflict, needs Matt).** Two crossover dials (G5) make three bands: high, mid, low, where "low" is the coarsest blur itself. "3 bands + residual low" would be four textures and needs three crossovers. Proposed: three bands (high, mid, low = the residual) and two dials, as `vs_3bandsplit` has three outlets. Outlets proposed: out0 = the processed texture (EQ result; in Split mode the sum, which equals the input), out1 = high, out2 = mid, out3 = low. If Matt wants four bands, it becomes three dials and out4.
- **G9 Blur kernel and tap budget.** Read offline: `vs_2xblur` is two `jit.gl.pix` (a horizontal pass then a vertical pass), each a fixed 7-tap symmetric kernel with weights 0.1752 (center), 0.1658, 0.1403, 0.1063 (they sum to 1.0000; computed here). The ratios match a Gaussian with sigma = 3 tap-steps (inferred from the weights). The tap step is a `width` Param set from a `vs_bline`-smoothed dial, and `vs_filter_lp4x` runs two such blurs with the second at 2x the step. So the kernel width is set by spreading the same 7 taps further apart, which at large radii skips image content (inferred; not looked at). Proposed: a purpose-built blur in this module whose cascade uses small tap steps (G10), rather than reusing `vs_2xblur` as a black box. The exact tap count and step rule are for the plan, not this spec; what the spec fixes is the accuracy requirement in FR-004.
- **G10 Cascade rule.** Gaussian blurs compose in quadrature (sigma_total² = sigma_a² + sigma_b²; standard result). So each ladder level can blur the previous level by only the extra sigma, `sqrt(sigma_k² - sigma_(k-1)²)`, which keeps every pass's tap step small. Proposed, not decided; it also means the bands are differences of a chain, not independent blurs of the input.
- **G11 Crossover definition and mapping to blur size.** Proposed: the crossover is the frequency where the low-pass level drops to half power, and a Gaussian low-pass of sigma `s` px has response `exp(-2 * pi² * s² * f²)` for `f` in cycles per pixel, so `s = sqrt(ln 2 / 2) / (pi * f)`, about `0.187 / f` px, with `f = cycles / frame width in px` (derived by Claude from the standard Gaussian transform; not checked in Max). The mid/high crossover must be the higher cycle count; the module orders them if the dials cross (proposed). Dial range, default, and a floor and ceiling (the highest meaningful value is limited by Nyquist; the lowest by the frame itself) are open. Aspect: sigma is in pixels in both axes, so the blur is round on a non-square render.
- **G12 Channels.** Proposed: each of R, G, B is filtered on its own (a color EQ), alpha is 1 on all outlets. The alternative is luma-only bands. Not decided.
- **G13 Band viewing aid.** Signed float32 bands show only their positive half on a display (negatives render black, inferred). Proposed: v1 ships the true signed outlets only; an `encoding` view option (offset 0.5, scaled) is left as a later gate if Matt wants to look at bands. Downstream `@type char` modules (`vs_vca`, `vs_mixer_3`, `vs_3bandsplit` use `@type char`, read offline) will clip the negative values, so the band outlets suit f_ modules and a float32 chain, and out0 is the safe outlet for the rest of Vsynth.
- **G14 Bypass.** Proposed: source texture on every outlet (the library's rule). Bands in bypass are not meaningful, so out1-out3 carry the source too, as `f_dynamics` G4 decided for its outlets.
- **G15 Modulation.** Proposed: dials only in v1 (`crossover_low`, `crossover_high`, `gain_low`, `gain_mid`, `gain_high`, `mode`, `bypass`). Texture or 1x1 modulation inlets behind `vs_inState` are a later door; they would let `f_lfo` sweep a crossover.
- **G16 First bench (no numbers exist).** Proposed: measure at 512 squared and 1080p, with the cascade at its default radii and at its largest, and compare against a chain of `vs_filter_lp4x` plus a subtraction for reference. The target is set after the first run (as `f_dynamics` G8). Record cost for Split and EQ mode separately.
- **G17 Overlap check.** Proposed record: `f_tf_aniso_blur` blurs along a structure axis (49 fixed taps, `docs/f-reference/f_tf_aniso_blur.md`) and `f_vf_glow` blurs along a field; neither splits an image into bands. `f_tf_sharpen` is a tensor eigengap operator, not image sharpening (`docs/f-reference/module-inventory.md`, per the task brief). `vs_filter_spat` has a band-pass and a notch (tab: Lowpass, Highpass, Bandpass, notch; its band-pass pix is a `max` of two blurs, which I did not trace to a formula), but gives one filtered texture, `@type char`, with no reconstruction guarantee.
- **G18 Menu category** (`G-menu` stays open) and helpfile (`f-helpfile` skill).
- **G19 Dominant-frequency auto-tracking.** Out of v1. `ideas/f_util_analysis.md` names it as a concept (which spatial scale is most prominent); it is not a built module (per the idea doc), and it needs a spectrum estimate and a readback scalar. If it is built, it would drive the two crossover dials from outside, so the module's interface must not change for it (dials stay scalar).

---

## User Stories

### User Story 1 - Split an image into three spatial bands (Priority: P1)

A performer wires a texture in, sets two crossover frequencies, and gets out the high band (fine detail), the mid band, and the low band (broad shapes), plus the sum.

**Why this priority**: the missing primitive. Nothing in Vsynth splits by spatial frequency, and the EQ and every other use build on it.

**Independent Test**: for any input, high + mid + low equals the input.

**Verify**: test: `tests/modules/crossover/test_crossover.py` (NumPy mirror, float32) -> high + mid + low equals the input within the float32 tolerance recorded at the first run, on a noise frame, a gradient, and an impulse; bench: `tests/modules/crossover/bench_crossover.py` runs the shipped codebox on the GPU against the mirror.

**Acceptance Scenarios**:
1. **Given** any input and any two crossovers, **When** run in Split mode, **Then** out1 + out2 + out3 equals the input and out0 equals the input.
2. **Given** a flat gray frame, **When** run, **Then** the high and mid bands are zero (not an offset) and the low band equals the frame.
3. **Given** a single bright pixel on black, **When** run, **Then** the high band holds most of the pixel's energy at default crossovers and the low band is a wide soft blob (the sum is the pixel again).

### User Story 2 - Crossover frequencies in cycles per frame width (Priority: P1)

Each crossover dial reads in cycles across the frame width, and the same value gives the same look at any render size and aspect.

**Why this priority**: without it the dials are blur sizes in pixels and a patch tuned at 512 changes at 1080p, which defeats a crossover.

**Independent Test**: a sinusoidal grating whose frequency equals a crossover splits between the two neighboring bands by the closed-form responses of the chosen blurs, and gives the same split at two render sizes.

**Verify**: test: mirror, gratings at, below and above each crossover, band amplitude versus the closed form from G11 within a tolerance set at the first run (the blur is a finite tap approximation, so equality is not expected); bench: the same gratings at 512 squared and 1080p, amplitudes agree between sizes within that tolerance.

**Acceptance Scenarios**:
1. **Given** a grating well below the low crossover, **When** run, **Then** nearly all its amplitude is in the low band.
2. **Given** a grating well above the high crossover, **When** run, **Then** nearly all of it is in the high band.
3. **Given** the same dial values at 512 squared and 1920x1080, **When** the same normalized grating is fed, **Then** the band amplitudes agree.

### User Story 3 - Spatial EQ: a gain per band (Priority: P2)

In EQ mode a performer sets a gain for each band (cut to zero, unity, or boost to 2) and gets the recombined image on out0: sharpen by boosting high, soften by cutting high, flatten by cutting low, and so on.

**Why this priority**: the second deliverable; it needs the P1 bands, and costs one extra combine step.

**Independent Test**: all three gains at 1 reproduces the input; one gain at 0 removes that band exactly.

**Verify**: test: mirror, `out = g_low*low + g_mid*mid + g_high*high` clamped to 0-1, cases: gains all 1 equal the input; gain_mid 0 equals high + low; boost on a grating equals gain times the band amplitude; bench: GPU against mirror.

**Acceptance Scenarios**:
1. **Given** all gains at 1, **When** run in EQ mode, **Then** out0 equals the input.
2. **Given** gain_high 0, **When** run, **Then** out0 equals mid + low (fine detail removed).
3. **Given** gain_high 2 on a frame with values near 1, **When** run, **Then** out0 is clamped to 1 and the band outlets are not clamped.

### User Story 4 - Edges and non-square frames behave (Priority: P2)

Bands near the frame edge show no dark or smeared border, and a non-square render gives round, not oval, blurs.

**Why this priority**: a blur that reads past the edge is the usual cause of a visible frame border, and a wrong aspect ratio is a silent defect that a square test would not catch (the bench skill's non-square mismatch symptom).

**Independent Test**: a uniform frame stays uniform in the low band to the very edge; a point near the edge is mirrored at the edge; a grid of impulses gives a round response at 1920x1080.

**Verify**: test: mirror on a uniform frame, an edge impulse and a wide-aspect impulse; bench: GPU at a non-square size against the mirror.

**Acceptance Scenarios**:
1. **Given** a uniform frame, **When** run at the largest low crossover radius, **Then** the low band equals the frame at every pixel including the border.
2. **Given** an impulse one pixel in from an edge, **When** run, **Then** the low band shows the mirrored reflection at that edge (energy is not lost).
3. **Given** a 1920x1080 render, **When** an impulse is fed, **Then** the blur's extent is equal in x and y in pixels.

### User Story 5 - Bypass, no input and a clean chain (Priority: P3)

The module can be bypassed, behaves when nothing is wired in, and sits in a chain with no frame delay.

**Why this priority**: the library's conventions, and a check that the multi-pass blur does not add latency.

**Independent Test**: bypass gives the source on every outlet; the output frame equals the same frame's input bands (no one-frame lag).

**Verify**: test: contract bench `tests/contracts/bench_modules.py` (bypass on all four outlets); bench: a changing input frame appears in the same frame's band output; manual: patch camera or `f_lfo`-driven pattern in, look at out0 in EQ mode and at each band outlet.

**Acceptance Scenarios**:
1. **Given** bypass, **When** run, **Then** out0 to out3 each carry the source texture exactly.
2. **Given** nothing on in0, **When** run, **Then** no error and out0 follows the library's empty-input behavior (the `vs_black` fallback).
3. **Given** a step change in the input on frame N, **When** run, **Then** the bands change on frame N, not N+1.

---

## Requirements

### Functional Requirements

- **FR-001**: The module MUST take a texture on in0 (with control messages) and split it into a high band, a mid band and a low band by spatial frequency (G2, G3b).
- **FR-002**: In Split mode the sum high + mid + low MUST equal the input within the recorded float32 tolerance (the bands are differences of a chain of blurs and the low band is the last blur, so this is a telescoping sum, true whatever the blur's exact shape).
- **FR-003**: Crossover frequencies MUST be dials in cycles per frame width (G5), converted to blur sizes in render pixels from the render size (G11); the module MUST be render-size independent in the sense of User Story 2.
- **FR-004**: Each blur level MUST approximate a Gaussian low-pass closely enough that User Story 2's gratings meet the tolerance set at the first mirror run; a tap step so wide that image content is skipped is not allowed (G9, G10).
- **FR-005**: The band outlets (out1 high, out2 mid, out3 low) MUST carry true signed float32 values, unclamped (G6, G8, G13). Outlet order is proposed (G3b).
- **FR-006**: A `mode` menu MUST offer Split and EQ (G4). In EQ mode, out0 = `gain_low * low + gain_mid * mid + gain_high * high` per color channel, clamped to 0-1; in Split mode out0 is the sum (= the input).
- **FR-007**: Each gain MUST be a linear multiplier from 0 to 2 with 1 as the default (G8).
- **FR-008**: Edges MUST use mirror boundary handling in every blur (G7), and the blur MUST be round in pixels at any aspect ratio.
- **FR-009**: The module MUST filter R, G and B separately (G12) and set alpha to 1 on all outlets; proposed, not decided.
- **FR-010**: The module MUST be computed within the same frame (a forward chain, not a loop), so the bands have no frame delay (`docs/max-reference/intraframe_multipass_architecture.md`).
- **FR-011**: The module MUST have a `bypass` that passes the source on every outlet (G14), and the Vsynth processor conventions for the `gain` and `mix` names, optional inlets (`vs_inState`) and the `parameters` block apply (`vsynth-bpatcher` skill).
- **FR-012**: The module MUST be built from `src/f_crossover/definition.py` by `build/build_patcher.py`, placed in the menu through `src/f_modules/menu.py`, with the `render_dim` size driving (the pixes are `@adapt 0`, as `f_tf_aniso_blur`) and the library's panel conventions.
- **FR-013**: The crossover dials MUST accept scalar values only in v1 (G15, G19), so a later analysis module can drive them.

### Non-Functional Requirements

- **NF-001**: Cost per frame at 512 squared and 1080p MUST be measured on the bench (G16); no target before the first measurement.
- **NF-002**: The shipped codebox MUST match the NumPy mirror (tiers 1 and 2 in `.specify/constitution.md`) and the contract bench MUST pass.
- **NF-003**: Float32 band outlets MUST NOT be quantized inside the module (no `@type char` pix on the path to out1-out3).
- **NF-004**: The helpfile and doc MUST say that out1-out3 are signed and that downstream `@type char` modules clip them (G13).

---

## Success Criteria

1. High + mid + low equals the input within a float32 tolerance, on noise, gradient and impulse frames (the tolerance is set at the first mirror run and recorded).
2. A grating at each crossover splits between its two bands as the chosen blur predicts, at 512 squared and 1920x1080 alike.
3. In EQ mode, gains all 1 reproduce the input, and a gain of 0 removes a band exactly.
4. The low band of a uniform frame is uniform to the border at the largest radius.
5. Matt, live: cutting the high gain softens, boosting it sharpens, cutting the low gain flattens, on a camera feed (recorded with the date).
6. Cost at 512 squared and 1080p is reported from the bench with the log path.

---

## Edge Cases

- Crossover dials equal or crossed: the module orders them (G11); equal gives an empty mid band.
- Crossover above the useful ceiling (above Nyquist for the render) or below one cycle per frame: clamped; the exact limits are set at G11.
- Very small blur sizes (a sigma below about one pixel, inferred): the sampler's own linear interpolation adds blur; the mirror's tolerance must cover it or the dial range must start above it.
- Very large sigma: the cascade (G10) keeps the tap step small; a plain single-pass wide blur would skip pixels (inferred from `vs_2xblur`'s fixed 7 taps).
- Mirror boundary: a tap past the edge reflects; the `boundmode` behavior for mirror in a live `jit.gl.pix` is not verified (the gates row `G-edge-wrap` records clamp as verified, `tests/records/bench_boundmode_probes.py` B1; mirror has no record). If it does not work natively the codebox reflects the coordinates itself.
- Render size changes mid-run: the blur sizes are recomputed from the new size on the next draw (no state to re-seed).
- Gains above 1 push values past 1 or below 0: out0 is clamped; the band outlets are not.
- Downstream `char` modules clip negative band values (G13).
- Float32 on the band outlets costs memory bandwidth against a `char` chain (no number measured).
- NaN or non-finite input: no state, so it cannot persist, but a NaN texel spreads to its blur neighborhood (inferred); the bypass passes it through. Containment is left to a gate if it matters.
- First frame and load: no state, so nothing to seed.

---

## Out of Scope

- Dominant-frequency auto-tracking of the crossovers (G19): needs an analysis module and a readback scalar (`ideas/f_util_analysis.md`), a separate decision.
- A Laplacian pyramid or any resampled levels (G2).
- Per-pixel or regional crossover frequencies (a texture-valued crossover).
- Temporal EQ or any frame-memory effect (`.specify/f_dynamics/spec.md` is the per-pixel time twin of this).
- Oriented or anisotropic bands (`f_tf_aniso_blur` territory).
- Frequency-domain methods (FFT): the split is made by blurs, not a transform.
- A band-viewing encoding (G13), more than three bands, per-band dials beyond gain.

## Provenance and verification state

- Design: Claude and Matt, chat 2026-11-24, the gates under "Resolved" above are Matt's answers of that date. The blur composition rule and the half-power mapping are standard math, derived here, not copied from any source and not checked in Max.
- Offline reads of the installed Vsynth package (box text and patchlines of the `.maxpat` JSON, not run): `vs_2xblur`'s two `jit.gl.pix`, 7 taps and weights, tap step from a `width` Param (a `vs_bline`-smoothed dial); `vs_filter_lp2x` (one `vs_2xblur`), `vs_filter_lp4x` (two in series, the second at 2x step), `vs_filter_hp4x` (a pix with `@type char` computing `0.5 + 0.5 * (original - blur)`, read from the wiring, so a high-pass there is half amplitude and 8-bit); `vs_filter_spat` (four `vs_2xblur`, a selector and a `max` pix, tab Lowpass/Highpass/Bandpass/notch; its band-pass formula not traced); `vs_3bandsplit` (Rec.601 luma, three triangular windows, `@type char`); `vs_mixer_3` (`@type char`; sums its inputs 2 to 4 weighted by `lvlin1`-`lvlin3`, times `master`); `vs_vca` (`@type char`; `in1 * (bias + am * in2)`); `vs_convolve` (3x3, preset kernels including a Gaussian 3x3).
- The first-pass `docs/vsynth-reference/module-inventory.md` agrees on the band-split and filter rows; I did not find a claim there that this read contradicts.
- Nothing was run in Max. Every behavior above is a requirement, not an observation, and every number (weights aside) is derived or open.
