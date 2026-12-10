# Spec: f_phasemag (phase and magnitude swap between two textures)

_Created: 2026-11-25_
_Status: Draft, not built. **Resolved with Matt: nothing yet**; every gate below is Claude's proposal. Nothing was tried in Max or run. Shares the DFT pair with `f_convolve` and `f_freqshift` (overview S3, Q6). Build is gated on the shared offline experiment (overview S1), which has now run (2026-12-09): see "S1 evidence" below. Spec revised 2026-12-09 (Claude, offline); still no decision by Matt._
_Origin: `ideas/cross_synthesis.md` section 4a, extracted 2026-11-25 (offline, Claude). Overview and shared decisions: `.specify/cross_synthesis/overview.md`._

In audio, the magnitude of A with the phase of B is spectral cross-synthesis: A's spectral content, B's timing structure. On images the known result (Oppenheim and Lim, 1981, external, per the idea note, not re-read) is that a swap reads as the **phase donor**, because phase carries edges and positions. So `|A| * phase(B)` looks like B's layout with A's grain. Magnitude with random phase gives a texture of the same frequency content with no layout; unit magnitude with B's phase is an edge-only drawing of B.

---

## Clarifications

### Resolved with Matt

None yet.

### S1 evidence (2026-12-09, Claude, offline NumPy; `overview.md` "S1 results" and addendum; script `tests/modules/cross_synthesis/spike/s1_cross_synthesis.py`)

- **The swap reads as the phase donor on real material.** Magnitude of a gravel photo with the phase of a NASA portrait (public domain, Matt's OK, 256² gray): the portrait is clearly recognizable with gravel-like grain. Correlation with the phase donor 0.62 (global), 0.32 (Hann), 0.09 (32x32 tiles); with the magnitude donor about 0. This is User Story 1 scenario 1, shown in NumPy on one real pair; not yet as a test file.
- **On noise and stripes as the phase donor it did not transfer** (0.01 to 0.14): noise has no structured phase, so this is the idea note's "Bad" case, not a failure of the idea.
- **Global versus Hann by eye:** global is sharper; Hann is smoother, darker toward the edges and has less seam ringing. Tiles (32x32, 50% overlap, per-tile mean removal) came out washed out with a visible grid; G7's "whole frame only" is supported.
- **Not covered by S1:** the mixes (`mag_mix`, `phase_mix`), the `eps` values, opposite phases, the DC and Nyquist bins, and any color. S1 removed each image's mean before the transform, so the brightness of its outputs is arbitrary; see G12.

### Proposed by Claude, not decided

- **G1 Name.** `f_phasemag` (gate N1).
- **G2 Inlets.** in0: A, the **magnitude donor** (+ control). in1: B, the **phase donor** (optional). Which is which is a naming choice; this puts the picture that keeps its layout on inlet 1.
- **G3 The per-bin operation, no `atan2`.** `out_hat = M * P` with `M` the magnitude and `P` the unit phasor. Defaults: `M = |A_hat|` and `P = B_hat / (|B_hat| + eps)`, which needs no `atan2` and so avoids its NaN and branch-cut hazard (`numerics-and-limits.md`, "NaN and `atan2`", per the idea note). Two morph dials, `mag_mix` and `phase_mix` (0 = A, 1 = B): `M = mix(|A_hat|, |B_hat|, mag_mix)`, `P = normalize(mix(unit(A_hat), unit(B_hat), phase_mix))`. Defaults 0 and 1.
- **G4 Phasor cancellation.** Mixing two unit phasors can cancel at opposite phases (zero vector); the renormalization needs its own `eps`. Where it cancels, the bin falls to zero (inferred acceptable).
- **G5 Luma only in v1.** Per-bin swap is nonlinear, so the R+iG packing of `f_convolve` is not available without a conjugate-symmetry separation (overview S5b). v1 puts A in the real part of one complex field and B in the real part of the other, one forward pair for both, and returns one real image. Color is a gate: `color` menu, proposed Luma (gray out) and later Chroma-from-B (the swapped luma re-colored with B's chroma). Matt decides after seeing gray results.
- **G6 Window.** `window` toggle: a Hann window on both inputs before the transform, to tame the seam the periodic transform sees at the frame edge (default on, since the seam is a known artifact; confirm in NumPy).
- **G7 Tile size (short-time version).** The note's NumPy run also tries the swap per 32x32 tile, because the verdict (which donor dominates) may flip for small patches (the 1991 caveat, external, not read). v1 is whole-frame only; a tiled version would be a different module (the 256² grid cannot tile cheaply), listed as out of scope unless the experiment says whole-frame is not enough.
- **G8 Output range.** The result is signed and can leave 0 to 1. `range` menu: Clamp, Mid-gray (`0.5 + k * x`), Abs. Default to be set from the experiment; the helpfile says which.
- **G9 Grid and cost.** 256² grid, minify in, magnify out (overview S4). Passes: A and B forward (2, both fields in one pair), swap (1), inverse (2): 5 passes, roughly 2.5 to 3.3 ms at the documented 0.5 to 0.65 ms per pass (inferred; unmeasured).
- **G10 Bypass.** Inlet 0 on the outlet.
- **G12 DC bin (added 2026-12-09 from S1).** S1 removed the mean, so it does not say what overall brightness the output should have. Proposal: leave the mean in. The DC bin of a non-negative image is real and positive, so `|A_hat| * unit(B_hat)` at DC is A's mean brightness with B's (positive) sign, and the output's brightness follows the magnitude donor with no special case. Inferred; the first mirror test checks it, and the Hann window changes the mean (a gate for the same test).
- **G11 Menu category** (`G-menu` open) and helpfile (`f-helpfile` skill).

---

## User Stories

### User Story 1 - Phase wins: B's layout with A's grain (Priority: P1)

A performer wires a texture with grain as A and a portrait or structured scene as B and sees B's layout carrying A's statistics.

**Independent Test**: in NumPy, swapping the phases of two test images gives an output whose edges align with the phase donor's (the correlation with the phase donor is higher than with the magnitude donor).

**Verify**: test: `tests/modules/phasemag/test_phasemag.py` (NumPy mirror, `np.fft.fft2`): correlation of the swapped result with each donor, on two natural test images, windowed and not; bench: `tests/modules/phasemag/bench_phasemag.py` GPU against the mirror; manual: Matt, live, on his own pair.

**Acceptance Scenarios**:
1. **Given** two different structured images, **When** `mag_mix` 0 and `phase_mix` 1, **Then** the output correlates more with B (the phase donor) than with A.
2. **Given** A = B, **When** run at any mixes, **Then** the output equals the input (windowed: within the window's effect).
3. **Given** `phase_mix` 0, **When** run, **Then** the output equals A (magnitude and phase from A).

### User Story 2 - Morph between the two (Priority: P2)

**Independent Test**: `mag_mix` and `phase_mix` at (0, 0) give A, at (1, 1) give B, and the intermediate values are continuous with no NaN at opposite phases.

**Verify**: test: mirror at (0,0), (1,1), (0.5,0.5), (0,0.5) and an opposite-phase construction (B = A with a half-frame shift); bench: GPU against the mirror.

**Acceptance Scenarios**:
1. **Given** (0, 0), **When** run, **Then** the output is A within the tolerance; **Given** (1, 1), **Then** B.
2. **Given** opposite phases at phase_mix 0.5, **When** run, **Then** no NaN or inf (G4).

### User Story 3 - The seam is tamed (Priority: P2)

**Independent Test**: a smooth gradient with different left and right edge values shows a cross-shaped ringing without the window and much less with it.

**Verify**: test: mirror on a gradient, energy along the axes in both cases; bench: GPU, the same.

### User Story 4 - Range, bypass, empty inlet, no frame delay (Priority: P3)

**Verify**: the three `range` modes on a signed result; contract bench; inlet 1 empty: B = A (identity); a changed frame appears in the same frame.

---

## Requirements

### Functional Requirements

- **FR-001**: The module MUST combine A's magnitude and B's phase per DFT bin as in G3, with no `atan2`.
- **FR-002**: `mag_mix` and `phase_mix` MUST be dials 0 to 1 with the endpoint behaviors of User Story 2; the unit-phasor and magnitude `eps` values MUST be recorded when tuned.
- **FR-003**: The window (G6) MUST be a toggle applied before the transform; the inverse MUST not need to undo it (the result keeps the window's fade, proposed, unverified).
- **FR-004**: The module MUST return one real image (luma, G5) at render size and MUST offer the `range` menu (G8).
- **FR-005**: The DFT stages MUST be float32 with `nearest()` at texel centers, no `char` hop, from the generator shared with `f_convolve` and `f_freqshift` (overview S3).
- **FR-006**: The module MUST be a forward chain with no frame delay.
- **FR-007**: Unconnected inlet 1: B = A (G2 and User Story 4).
- **FR-008**: `bypass` per G10; built from `src/f_phasemag/definition.py` by `build/build_patcher.py`.

### Non-Functional Requirements

- **NF-001**: Cost measured on the bench; no target before the first run (G9's figure is inferred).
- **NF-002**: Codebox matches the mirror (tiers 1 and 2); contract bench passes.

## Success Criteria

1. The mirror shows the swap reading as the phase donor on two test images (User Story 1, scenario 1). S1 showed it on one real pair (2026-12-09); the test file needs two, with the numbers recorded.
2. The endpoint cases (0, 0) and (1, 1) return A and B.
3. No NaN or inf at opposite phases, at DC, or at Nyquist.
4. Matt, live, on his own pair: the output reads as B's layout with A's grain, or he records that it does not (the experiment's question), with the date.
5. Cost reported from the bench with the log path.

## Edge Cases

- Similar images: no visible swap (the note's "Bad").
- Same structure across frames: only grain changes.
- A hard-edged solid shape as B: ringing everywhere.
- `eps` too low: speckle where `|B_hat|` is tiny; too high: washed out (the note's risk).
- DC and Nyquist bins: handled by the `eps`; their behavior is checked in NumPy before the codebox.
- Minify aliasing of fine inputs into 256²; the result is soft (overview S4).
- NaN input: spreads over the whole frame through the transform (inferred).

## Out of Scope

- Color swap (G5), a tiled short-time version (G7), a spectrum texture type or separate transform modules (overview Q6).
- Random-phase and whitening presets as separate modes (they are `phase_mix` and `mag_mix` corners: unit magnitude is a gate for a later `mag` option).
- Anything that edits bins in place (`f_freqshift`).

## Provenance and verification state

- Design: Claude, offline, 2026-11-25, from `ideas/cross_synthesis.md` section 4a. Matt has not seen these gates.
- The Oppenheim and Lim result and the small-patch caveat are the idea note's external citations (search excerpts only there, not read here).
- The DFT cost basis is the idea note's read of the docs; the five-pass count is Claude's, inferred.
- That the swap reads as the phase donor on Matt's material is the open question, answered by the shared Phase 0, not by this spec.
