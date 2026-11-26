# Spec: f_vocoder (spatial vocoder: one texture's band energy shapes the other's bands)

_Created: 2026-11-25_
_Status: Draft, not built. **Resolved with Matt: nothing yet**; every gate below is Claude's proposal. Nothing was tried in Max. Build is gated on the shared offline experiment (overview S1)._
_Origin: `ideas/cross_synthesis.md` section 1, extracted 2026-11-25 (offline, Claude). Overview and shared decisions: `.specify/cross_synthesis/overview.md`._

A channel vocoder splits a modulator and a carrier into the same bands, follows each modulator band's envelope, and uses it as the gain of the same carrier band. On textures: split both images by spatial frequency, follow each band of the modulator by its local amplitude (rectify, then blur), and use that to scale the same band of the carrier. The carrier keeps its own fine structure but redistributes where it is strong according to the modulator, so no modulator pixel is copied. This is local band energy in the spatial domain; it needs no FFT.

Naming: the idea note calls the modulator A and the carrier B. Here **inlet 0 is the carrier** (the texture that is processed, so it follows the library's processor convention) and **inlet 1 is the modulator** (the structure source, optional like `f_dynamics`' sidechain).

---

## Clarifications

### Resolved with Matt

None yet.

### Proposed by Claude, not decided

- **G1 Name.** `f_vocoder` (gate N1).
- **G2 Bands.** Three bands (high, mid, low) with two crossovers in cycles per frame width, the same units, definition and clamp as `f_crossover` (its G5 and G11). The note says three is "the natural start" and `f_crossover` ships three; more bands is out of v1.
- **G3 Where the band split comes from (overview Q2).** `f_crossover` exists now (signed float32 bands, mirror edge, doc `docs/f-reference/f_crossover.md`). Phase 0's Max look is two shipped `f_crossover` instances plus a scratch envelope and gain pix, no new module. Whether `f_vocoder` then embeds a split of its own or sits behind `f_crossover` instances is decided after the first cost figure (G13); the module, if built, must not need two `f_crossover` bpatchers wired by hand to work.
- **G4 Envelope.** `env_k(M) = blur(|band_k(M)|)`, with the blur's sigma = `env_width` times the band's own sigma (default 2, per the note's "2x the band sigma", inferred and unproven), `env_width` a dial. Edge handling mirrored (G7 of `f_crossover`).
- **G5 Two forms (`form` menu).** **Gain:** `out_k = band_k(C) * env_k(M) * depth_k`. **Normalized:** `out_k = band_k(C) * env_k(M) / (env_k(C) + eps) * depth_k`, which makes the carrier band take the modulator's energy exactly (the whitened vocoder; the closer analog of the channel vocoder and the more fragile, per the note). Default Normalized is **not** proposed: the default waits for the offline experiment, because the gain form's output level depends on the modulator's band amplitude (small, so the picture goes dim) and may need a makeup gain the experiment sizes (open, G12).
- **G6 Controls.** `form`; `depth_low`, `depth_mid`, `depth_high` (0 to 2, default 1: per-band amount, linear); `env_width`; `eps` (normalized floor, default 0.02 from the note, tuned at the first run); `gain_max` (clamp on the normalized gain, default to be set so noise bands do not blow up); `residual` toggle (add the carrier's own low residual unchanged, default on: the note's "B's residual lowpass, optional"; with three bands the low band is the residual, so this is the low band passing with gain 1 or taking the modulator's envelope); `mix_pct` (dry/wet against the carrier); `bypass`. Whether `residual` is distinct from `depth_low` is a plan question: with the split as in G2 the low band is both.
- **G7 Outlets.** v1: one outlet, the result, float32, clamped 0 to 1 (the result is a sum of signed bands and can leave the range). The three modulator envelopes as outlets are a later gate: useful for other modules, but each is another float32 texture.
- **G8 Modulator unconnected.** The modulator is the carrier. In Normalized form that gives `out_k = band_k(C) * env_k(C) / (env_k(C) + eps)`, which equals the carrier within `eps` (and is a free identity test); in Gain form it is a self-gain (a contrast boost of strong detail).
- **G9 Channels.** Bands and envelopes per R, G and B; alpha 1. Alternative: envelopes from the modulator's luma applied to all three carrier channels (cheaper by two thirds on the envelope stage, and closer to "structure transfer"). Matt decides; the offline experiment can compare.
- **G10 Bypass.** Carrier texture on the outlet.
- **G11 Modulation.** Dials only in v1 (as `f_crossover` G15).
- **G12 Makeup gain for the Gain form.** Open: an `env_norm` that divides the modulator envelope by its own frame mean (a one-number readback or a coarse blur), or leaves level to the `depth` dials. Decide from the offline experiment's pictures.
- **G13 Cost, the main risk.** `f_crossover` alone is about 16.5 ms at 1080p (13 pix, its doc, bench 2026-11-25). Two splits plus three envelope blurs plus a combine is at least twice that, about 33 ms before the envelopes (inferred from the doc's figure; nothing measured). A cheaper structure is likely needed: half-resolution bands for the modulator (its envelope is smooth by construction), or one shared blur ladder for both inputs. The target is set after the first measurement, as `f_dynamics` G8 and `f_crossover` G16 did. This risk is why Phase 0 is offline NumPy first.
- **G14 Menu category** (`G-menu` open) and helpfile (`f-helpfile` skill).

---

## User Stories

### User Story 1 - Structure transfer from a modulator to a carrier (Priority: P1)

A performer wires a carrier with real texture (noise, a camera, fine pattern) and a modulator with clear structure at several scales (a face, text, a blobby field). The carrier's grain lights up where the modulator has detail at the same scale.

**Independent Test**: carrier = uniform fine noise, modulator = a half-black, half-textured frame: in Gain form the noise is visible only on the textured half, in the high band; the black half is flat.

**Verify**: test: `tests/modules/vocoder/test_vocoder.py` (NumPy mirror, float32, using the `f_crossover` mirror's split); bench: `tests/modules/vocoder/bench_vocoder.py` GPU against the mirror; manual: Matt, live, on his own pair (overview S1 supplies it).

**Acceptance Scenarios**:
1. **Given** a noise carrier and a half-textured modulator, **When** run in Gain form, **Then** the carrier's high band survives only where the modulator's high band has energy.
2. **Given** a flat modulator (no band energy), **When** run in Gain form, **Then** the output is the carrier's low residual only (or black with `residual` off).
3. **Given** the modulator equals the carrier in Normalized form, **When** run, **Then** the output equals the carrier within the `eps` tolerance recorded at the first run (G8).

### User Story 2 - Per-band control (Priority: P1)

**Independent Test**: each `depth_k` at 0 removes that band's contribution exactly; at 1 with the modulator = carrier in Normalized form leaves it untouched.

**Verify**: test: mirror, one depth at a time at 0, 1, 2; bench: GPU against the mirror.

**Acceptance Scenarios**:
1. **Given** `depth_high` 0, **When** run, **Then** the output has no band above the high crossover.
2. **Given** all depths 1 and the identity case of G8, **When** run, **Then** the output equals the carrier within eps.

### User Story 3 - Stable under hard inputs (Priority: P2)

**Independent Test**: a carrier band that is empty or near zero does not make the Normalized form blow up; a bright impulse in the modulator does not produce a negative envelope.

**Verify**: test: mirror, a flat carrier (empty bands) and an impulse carrier in Normalized form, outputs finite and bounded by `gain_max` times the band; bench: GPU, no NaN.

**Acceptance Scenarios**:
1. **Given** a flat carrier, **When** run in Normalized form, **Then** the result is the flat carrier (empty bands stay empty) and no NaN.
2. **Given** a noisy carrier whose envelope is tiny in places, **When** run, **Then** the gain is clamped by `gain_max`.

### User Story 4 - Bypass, empty modulator, no frame delay, round blurs (Priority: P3)

**Verify**: contract bench (bypass); bench: a changed frame appears in the same frame (the module is a forward chain with no state, as `f_crossover` FR-010); a non-square mirror test for round envelope blurs.

---

## Requirements

### Functional Requirements

- **FR-001**: The module MUST split the carrier and the modulator into the same three bands by the same crossovers (G2) and output the sum of the carrier's bands scaled per G5 and G6.
- **FR-002**: The envelope MUST be a blur of the absolute value of the modulator's band (G4); the absolute value MUST be taken on a signed float32 band, not on a mid-gray encoding through a `char` pix.
- **FR-003**: The module MUST offer both forms (G5) with `eps` and `gain_max` guarding the division; no form MAY produce NaN on a flat or empty band.
- **FR-004**: Every intermediate between the band split and the final sum MUST be float32 (NF-001).
- **FR-005**: Crossovers MUST be in cycles per frame width, mirror edges, round blurs at any aspect, as `f_crossover` FR-003 and FR-008.
- **FR-006**: The module MUST be a forward chain with no frame delay.
- **FR-007**: Unconnected modulator MUST behave per G8; `bypass` per G10.
- **FR-008**: The result MUST be clamped to 0 to 1 at the outlet only.
- **FR-009**: Built from `src/f_vocoder/definition.py` by `build/build_patcher.py`, with `render_dim` size driving and the library's panel conventions.

### Non-Functional Requirements

- **NF-001**: No `@type char` pix on the path from split to output (the Vsynth blend, mixer and convolve pix are `char` per the idea note, so none of them may be reused for signed bands).
- **NF-002**: Cost at 512 squared and 1080p measured on the bench, Gain and Normalized forms separately; no target until the first measurement (G13).
- **NF-003**: Codebox matches the mirror (tiers 1 and 2); contract bench passes.

## Success Criteria

1. The mirror reproduces User Story 1's test on a noise carrier and a half-textured modulator.
2. Normalized form with modulator = carrier returns the carrier within the recorded eps tolerance.
3. No NaN or inf on flat, impulse and noise carriers in either form.
4. Matt, live, on his own pair: the carrier's grain visibly follows the modulator's layout (the question the offline experiment asks first), recorded with the date.
5. Cost reported from the bench with the log path.

## Edge Cases

- Carrier smooth in a band: nothing to modulate; that band stays empty (the note's "Bad").
- Modulator very flat: output is the residual only (User Story 1, scenario 2).
- Band count too high: blotchy output because envelopes are noisy (out of v1; three bands).
- Normalized form on a noisy carrier: amplifies noise where `env_k(C)` is small; `eps` and `gain_max` bound it.
- Edge wrap of the blurs: `G-edge-wrap` (the hand reflection read with `boundmode="clamp"` is the verified method, bench 2026-11-25).
- 8-bit banding if any signed intermediate passes a `char` pix (NF-001).
- Modulator and carrier of different sizes: `render_dim` output; the other is sampled bilinearly (inferred).
- NaN input: spreads to the blur neighborhood (inferred); no state.

## Out of Scope

- More than three bands, or per-band crossovers beyond the two dials.
- A pyramid (resampled) band structure; a spectral (FFT) vocoder (that is `f_phasemag`'s territory).
- Temporal envelope followers (`f_dynamics`).
- Modulator envelopes as outlets (G7), texture-valued modulation of the dials.

## Provenance and verification state

- Design: Claude, offline, 2026-11-25, from `ideas/cross_synthesis.md` section 1 and `docs/f-reference/f_crossover.md`. Matt has not seen these gates.
- The `f_crossover` figures (13 pix, about 16.5 ms at 1080p, signed float32 bands, mirror) are that doc's statements, per the docs; the cost of this module is inferred from them, not measured. The Vsynth facts are the idea note's offline reads, not reopened.
- The "2x the band sigma" envelope width and the `eps` default are the idea note's guesses.
