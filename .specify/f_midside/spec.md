# Spec: f_midside (mid / side encode and decode for two textures)

_Created: 2026-11-25_
_Status: Draft, not built. **Resolved with Matt: nothing yet**; every gate below is Claude's proposal. Nothing was tried in Max._
_Origin: `ideas/cross_synthesis.md` section 2, extracted 2026-11-25 (offline, Claude). Overview and shared decisions: `.specify/cross_synthesis/overview.md`._

Audio's mid/side splits a stereo pair into what the channels share (M = (L+R)/2) and how they differ (S = (L-R)/2), lets you process each alone, and decodes back. For textures the pair is two textures A and B: two cameras, two generators, or the current frame and a delayed one. Processing S alone gives motion-only or difference-only effects without a mask; killing S freezes the picture to its static layer. It is the cheapest of the five cross-synthesis modules (one pix each way).

---

## Clarifications

### Resolved with Matt

None yet.

### Proposed by Claude, not decided

- **G1 Name.** `f_midside` (gate N1).
- **G2 One module, two modes.** A `mode` menu: Encode (in0 A, in1 B, out0 M, out1 S) and Decode (in0 M, in1 S, out0 A', out1 B'). One pix per mode behind a selector, or two pix. Alternative: two modules, `f_ms_encode` and `f_ms_decode`. One module keeps one panel and one helpfile; the cost is that inlets and outlets mean different things per mode (the helpfile must say so).
- **G3 Pair only, no internal memory (overview Q3).** The previous-frame case is covered by feeding a `vs_frame_delay` tap (per the idea note's offline read) into inlet 1, so the module has no state and no one-frame lag of its own. This also leaves `f_adapt`'s Novelty (`0.5 + current - memory`, `ideas/f_adapt.md`) as the same math with an internal memory; if `f_adapt` is built, this module still serves stereo pairs and decode.
- **G4 S encoding.** `s_encoding` menu: Mid-gray (default) `S' = 0.5 + (A - B)/2`, so zero difference is 0.5 and the result survives Vsynth `@type char` modules and shows on a display; or Signed `S = (A - B)/2`, true float32, negative values (the `f_crossover` G6 convention, which a `char` module will clip). Default is Mid-gray because S's usual next stop is a `char` chain (inferred); Matt decides. Decode reads the same menu.
- **G5 Formulas (corrected).** Encode: `M = (A + B)/2`, `S' = 0.5 + (A - B)/2`. Decode: `A' = M + (S' - 0.5)`, `B' = M - (S' - 0.5)`. (The idea note's decode had a factor of 2 too many; see the overview's corrections.) Signed form: drop the 0.5.
- **G6 Output range.** M is in 0 to 1 when A and B are. Decode outputs can leave 0 to 1 if S was edited: clamp 0 to 1 on the decode outputs by default; M and S' on encode are not clamped (mid-gray S' is within 0 to 1 by construction when A and B are).
- **G7 Channels.** R, G, B each encoded on their own; alpha 1. (Luma-only S is a possible later option.)
- **G8 Bypass.** Encode: A on out0 and B on out1 (the sources pass); Decode: M on out0 and S on out1 pass unchanged. The library rule is source to every outlet; here "source" is inlet 0 on out0 and inlet 1 on out1. Matt's call if he wants inlet 0 on both.
- **G9 Inlet 1 unconnected.** Encode with no B: B = A, so M = A and S' = 0.5 (the identity pair). Decode with no S': S' = 0.5, so A' = B' = M.
- **G10 Zero-preserving rule.** The module cannot enforce it, but the helpfile and doc must state it: whatever sits between encode and decode on S must keep mid-gray as zero (a blur or a gain about mid-gray does; a brightness shift does not and corrupts the difference silently).
- **G11 Menu category** (`G-menu` open) and helpfile (`f-helpfile` skill).

---

## User Stories

### User Story 1 - Encode a pair and decode it back unchanged (Priority: P1)

**Why**: the round trip is the correctness anchor; everything else is an edit between the two halves.

**Independent Test**: encode then decode with no edit returns A and B.

**Verify**: test: `tests/modules/midside/test_midside.py` (NumPy mirror, float32): decode(encode(A, B)) equals (A, B) to the float tolerance recorded at the first run, on noise, gradient and equal-image pairs, both encodings; bench: `tests/modules/midside/bench_midside.py` runs the shipped codebox on the GPU against the mirror, and through a second instance as the decode.

**Acceptance Scenarios**:
1. **Given** any A and B, **When** encoded and decoded in float32, **Then** A' = A and B' = B within the recorded tolerance.
2. **Given** A = B, **When** encoded, **Then** S' is exactly 0.5 (signed: 0) and M = A.
3. **Given** A = 1 and B = 0 everywhere, **When** encoded, **Then** M = 0.5 and S' = 1.0 (signed: 0.5); decoded, A' = 1 and B' = 0 (the case the idea note's formula got wrong).

### User Story 2 - Process only the difference (Priority: P1)

A performer puts a glow or blur on S between encode and decode and gets "motion-only" or "difference-only" effects.

**Independent Test**: scaling S by 0 gives A' = B' = M; scaling by 1 gives the input; scaling by 2 doubles the difference.

**Verify**: test: mirror, S scaled about mid-gray by 0, 1, 2 on a pair with a known difference; manual: a still background with a moving subject (camera, or an `f_lfo`-driven shape against a still) through encode, `f_vf_glow` on S, decode; Matt looks and the record says what he saw, with the date.

**Acceptance Scenarios**:
1. **Given** S scaled by 0, **When** decoded, **Then** both outputs equal M.
2. **Given** an effect that preserves mid-gray as zero, **When** placed on S, **Then** the static part of the picture is unchanged.

### User Story 3 - Previous frame as the second input (Priority: P2)

**Independent Test**: A = current, B = a one-frame-delayed copy, so S is the frame-to-frame change; a static scene gives S' = 0.5 everywhere.

**Verify**: test: mirror on two identical frames; manual: `vs_frame_delay` tap into inlet 1 on a camera feed, S' viewed at the second outlet.

**Acceptance Scenarios**:
1. **Given** a still input, **When** run, **Then** S' is 0.5 everywhere (up to float rounding).
2. **Given** a moving subject, **When** run, **Then** S' departs from 0.5 only where the picture changed.

### User Story 4 - Bypass, empty inlets, no frame delay (Priority: P3)

**Verify**: contract bench `tests/contracts/bench_modules.py` (bypass per G8); bench: a changed frame appears in the same frame's outputs.

**Acceptance Scenarios**:
1. **Given** bypass, **When** run, **Then** the outlets carry the sources per G8.
2. **Given** inlet 1 empty, **When** run, **Then** no error and the G9 behavior.

---

## Requirements

### Functional Requirements

- **FR-001**: Encode MUST output `M = (A + B)/2` and the S per G4 and G5, per color channel.
- **FR-002**: Decode MUST invert encode (G5) within the recorded float32 tolerance, for both encodings.
- **FR-003**: The module MUST be stateless within a frame: no internal memory, no frame delay (G3).
- **FR-004**: `mode` and `s_encoding` menus (G2, G4); decode MUST read the same encoding the encode wrote, set by the same menu (the user keeps the two instances in step; the doc says so).
- **FR-005**: Decode outputs clamp to 0 to 1; encode outputs do not (G6).
- **FR-006**: Bypass per G8; unconnected inlet 1 per G9.
- **FR-007**: Built from `src/f_midside/definition.py` by `build/build_patcher.py`, with the library's panel and menu conventions.

### Non-Functional Requirements

- **NF-001**: The encode and decode pix MUST be float32 (no `@type char` on the path), or the 8-bit loss defeats the round trip (the Vsynth blend path is `char` per the idea note's read).
- **NF-002**: Cost at 512 squared and 1080p measured on the bench; no target before the first measurement (expected the cheapest of the five, inferred: one pix each way).
- **NF-003**: Codebox matches the mirror (tiers 1 and 2) and the contract bench passes.

## Success Criteria

1. decode(encode(A, B)) = (A, B) in float32 within a tolerance recorded at the first mirror run, both encodings.
2. The A = 1, B = 0 case decodes exactly (User Story 1, scenario 3).
3. A still input gives S' = 0.5 everywhere.
4. Matt, live: S-only glow on a moving subject over a still background reads as motion-only (recorded with the date).
5. Cost at 512 squared and 1080p reported from the bench with the log path.

## Edge Cases

- A or B outside 0 to 1 (HDR or an unclamped upstream): M and S follow the math; mid-gray S' may leave 0 to 1; decode clamps.
- Different render sizes of the two inlets: the `render_dim` output size wins and the other texture is sampled bilinearly (inferred, to be checked at the first bench).
- Exposure drift between A and B: both M and S move; nothing the module can do.
- Camera noise: S at rest is mostly noise, so an S-only glow sparkles (the note's own warning).
- NaN input: it spreads to both outputs for that pixel; no state, so it does not persist.

## Out of Scope

- An internal frame memory or temporal modes (that is `f_adapt`, `ideas/f_adapt.md`).
- Processing of M or S inside the module.
- A luma-only difference, per-region widening, a stereo-width dial. Each is a later option.

## Provenance and verification state

- Design: Claude, offline, 2026-11-25, from `ideas/cross_synthesis.md` section 2; Matt has not seen these gates.
- The Vsynth facts (`vs_blendmode_mixer` `avg`, `vs_filter_hp4x`, `vs_frame_delay`, `@type char`) are the idea note's offline reads, not reopened for this spec.
- The corrected decode is algebra checked by hand on one case; the NumPy test is the check.
