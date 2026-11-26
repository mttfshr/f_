# Spec: f_dynamics

_Created: 2026-11-24_
_Status: Draft, not yet built. Gates G1, G2, G4 (bypass), G5 (units) decided by Matt and G6 closed 2026-11-24; the rest still open. Nothing here was tried in Max._
_Origin: `ideas/audio_inspired_visual.md` section A (per-pixel dynamics) and `ideas/dspless_control_modules.md` item 5 (the conditioner's texture-domain route), raised with Matt 2026-11-24. Grounded in offline reads of the installed Vsynth package (`docs/vsynth-reference/module-inventory.md`, "Control signals in Vsynth") and the `f_tf_smooth`, `f_wave_field`, `f_vf_stamp` and `f_lfo` docs._

A texture-in, texture-out module that applies audio-style dynamics to each pixel independently:
asymmetric attack and release, a gate with hysteresis and hold, a compressor or limiter, and
peak hold with timed decay, with an optional sidechain texture. It is the per-pixel twin of the
scalar conditioner in `ideas/f_util_envelope.md`, and on a 1x1 or 1xN texture it is that
conditioner for scalars and lists.

---

## Clarifications

### Resolved with Matt (2026-11-24)

- **Full dynamics menu from the start.** One module with a mode menu: Slew, Gate / Expander, Compressor / Limiter, Peak hold.
- **Times in milliseconds from elapsed time**, so the feel survives a render-rate change (as `f_lfo`). Not frames.
- **Separate module**, not a mode of the `f_adapt` concept (`ideas/f_adapt.md`). `f_adapt` may reuse its slew later.
- **Self plus optional sidechain.** It follows its own texture's per-pixel level by default; an optional second inlet supplies a different detector texture. Outlets: processed texture, level texture, gate texture.

### Proposed by Claude, not yet decided (these are the Phase 0 gates)

- **G1 Name.** DECIDED 2026-11-24 (Matt): `f_dynamics`. No `f_vf_` prefix: no vecfield.
- **G2 Detector.** DECIDED 2026-11-24 (Matt): level is the Rec.709 luma of the detector texture, linked across channels, with a menu option for per-channel followers. (The library is split between 601 and 709; `f_vf_stamp` chose 709, G7 there.)
- **G3 State and elapsed time.** State is float32 RGBA per pixel (value, gate, hold counter, spare), updated once per draw with `k = 1 - exp(-dt / tau)`. Proposed by Claude, not decided: `dt` reaches the pix as a `Param` set from the patcher each draw, with a stall clamp of 250 ms as in `f_lfo`; state follows the render size and re-seeds on a resize.
- **G4 Outlets and bypass.** Bypass DECIDED 2026-11-24 (Matt): source on all three outlets; the state is ignored while bypassed and re-seeds from the input when bypass ends (as `f_tf_smooth`). Outlet encodings, proposed by Claude and not decided: the level texture is the smoothed per-pixel level as unclamped float32 (luma replicated to RGB, A = 1); the gate texture is 0 or 1 (replicated to RGB, A = 1), and 0 in Slew and Peak hold modes.
- **G5 Dial set, ranges, formulas.** Units DECIDED 2026-11-24 (Matt): linear 0-1 for threshold, hysteresis, floor and knee; ratio a plain number; makeup a multiplier; no dB in the shader. Dial set proposed: `mode`, `detector`, `threshold`, `hysteresis`, `ratio`, `knee`, `makeup`, `floor`, `attack`, `hold`, `release`. Exact gate / expander and compressor formulas, ranges and defaults are open (Phase 0, the mirror numbers).
- **G6 Overlap check.** CLOSED 2026-11-24 (Claude, offline read of `jit.fx.tp.filter.jxs` and its refpage): it is a linear biquad (`a0 a1 a2 b1 b2`; cutoff, Q, a frame-rate setting, default 30), so it cannot do separate attack and release, gating, hold or compression and does not cover this module. It could cover a symmetric resonator, which is out of scope here. What `f_adapt`'s modes would cost to share is left to `f_adapt`.
- **G7 Sidechain connection flag.** `vs_inState`'s flag lags about 180 ms at load and disconnect (`vsynth-bpatcher`). A real black sidechain and `vs_black` are indistinguishable by value, so a content gate is not possible here (unlike the vecfield modules, whose B channel differs). Proposed by Claude, not decided: use the flag, accept the lag, re-seed the state on connect and disconnect, and document it.
- **G8 Cost target.** None measured. Set after a first bench (1080p and 512 squared). MEASURED 2026-11-25 (`tests/logs/20261125-173504-bench.log`): about 2 ms or less per pass at 1080p and 512 squared, all modes. Proposed target (Claude): at most 5 ms at 1080p; Matt to confirm.
- **G9 Menu category** (`G-menu` stays open) and helpfile (`f-helpfile` skill).
- **G10 Shared vocabulary.** `vs_filter_temp` has one `attack` coefficient, `f_tf_smooth` has `release` only, `f_vf_stamp` has attack and release in frames, `f_lfo` uses Hz. This module's names and ranges are the new reference, so settle them before other modules copy them. RECORDED 2026-11-25 (Claude, offline): the names and ranges are in `docs/f-reference/f_dynamics.md` "Parameters" (confirmed by Matt, tasks.md Decisions).

---

## User Stories

### User Story 1 - Asymmetric slew per pixel (Priority: P1)

A performer wires a texture in and sets separate attack (rise) and release (fall) times in
milliseconds. Each pixel follows its input quickly or slowly depending on whether it is rising
or falling: a flash that hangs, or a slow fade-in that snaps off.

**Why this priority**: the missing primitive. `vs_filter_temp` is symmetric, so nothing in
Vsynth gives separate rise and fall per pixel, and every other mode builds on it.

**Independent Test**: a step input (black to white, white to black) gives the closed-form
exponential `B + (A - B) * exp(-t / tau)` with `tau` from attack on the rise and release on the fall.

**Verify**: test: `tests/modules/dynamics/test_dynamics.py` (NumPy mirror, float32) -> step responses within tolerance at attack and release, both directions; `tests/modules/dynamics/bench_dynamics.py` GPU against mirror.

**Acceptance Scenarios**:
1. **Given** attack 50 ms and release 500 ms and a white-to-black-to-white input, **When** run for 2 s at 60 fps, **Then** the rise reaches 63% in about 50 ms and the fall leaves 37% after about 500 ms.
2. **Given** attack 0 and release 0, **When** run, **Then** out0 equals the input every frame.
3. **Given** the same settings at 30 and 120 fps, **When** the same step is applied, **Then** the curves agree in time within tolerance.

### User Story 2 - Gate with hysteresis and hold (Priority: P1)

A pixel opens when its level crosses an open threshold, stays open while it is above a lower
close threshold, and stays open for the hold time after it drops. Closed pixels are attenuated
to a floor (a gate) or by a ratio (an expander). The gate texture is an output.

**Why this priority**: nothing in Vsynth has hysteresis or hold (`vs_comparator` is a bare
threshold), and it is the cleanest way to stop a noisy source from flickering.

**Independent Test**: a level that wobbles inside the hysteresis band around the threshold
produces no gate toggles; one excursion past the open threshold holds the gate for the hold time.

**Verify**: test: mirror closed forms for open, hold, release and band chatter; bench: GPU against mirror.

**Acceptance Scenarios**:
1. **Given** threshold 0.5 and hysteresis 0.1 and a level wobbling between 0.46 and 0.54, **When** run from closed, **Then** the gate never opens.
2. **Given** hold 300 ms and a one-frame spike above the threshold, **When** run, **Then** the gate stays open about 300 ms after the spike, then releases over the release time.
3. **Given** floor 0, **When** the gate is closed, **Then** out0 is black at that pixel (alpha 1).

### User Story 3 - Compressor / limiter and ducking (Priority: P2)

Above a threshold, a pixel's gain falls by the ratio, with attack and release on the gain,
a knee and makeup gain. With a sidechain texture on in1, the detector is that texture, so a
bright region in the sidechain ducks the same region of in0.

**Why this priority**: the audio-style dynamics control most visual work lacks, and ducking
falls out of it. It is P2 because it needs the P1 slew and detector.

**Independent Test**: a static level above threshold gives the closed-form output gain
`(1 - 1/ratio)` reduction in the linear or dB form chosen at G5; a sidechain step reduces
the gain of a constant in0 with the programmed attack and release.

**Verify**: test: mirror against closed forms (static gain curve, attack and release of the gain); bench: GPU against mirror; manual: duck a camera feed with a flashing shape and look.

**Acceptance Scenarios**:
1. **Given** ratio 4 and a constant level above the threshold, **When** settled, **Then** the output level matches the static curve within tolerance.
2. **Given** a sidechain on in1 and none on in0's own level, **When** in1 brightens, **Then** in0 darkens where in1 is bright and recovers over the release time.
3. **Given** no texture on in1, **When** run, **Then** the module follows its own in0.

### User Story 4 - Peak hold with timed decay (Priority: P2)

Each pixel holds its highest recent value for the hold time, then falls at the release rate:
a per-pixel meter ballistic that leaves trails on bright moving content.

**Why this priority**: `vs_feedback` has `max` hold but no timed decay or hold.

**Independent Test**: a one-frame bright pixel is held for the hold time, then decays with the closed-form release.

**Verify**: test: mirror closed form for hold then exponential fall; bench: GPU against mirror.

**Acceptance Scenarios**:
1. **Given** hold 200 ms and release 400 ms, **When** a pixel flashes for one frame, **Then** the output stays at the peak about 200 ms, then decays with the release time constant.
2. **Given** a rising input higher than the held peak, **When** run, **Then** the peak follows the input immediately (attack 0) or at the attack time.

### User Story 5 - Scalars and lists as 1x1 and 1xN textures (Priority: P2)

Fed a 1x1 texture (an LFO, `f_lfo`) it conditions a scalar; fed `f_util_profile`'s 128x1
output it is 128 independent followers, with the level and gate textures as control outputs.

**Why this priority**: it is the texture-domain route for `f_util_envelope`'s list mode with
no extra readback, and why this module and the scalar conditioner belong together.

**Independent Test**: a 1x1 input and a 1xN input both match the per-element mirror; each element's state is independent.

**Verify**: test: mirror on 1x1 and 128x1 inputs; bench: contract bench with a small input; manual: patch `f_lfo` into it and a `vs_vca` and look.

**Acceptance Scenarios**:
1. **Given** a 128x1 input with different step times per element, **When** run, **Then** each element follows its own step independently.
2. **Given** a 1x1 float32 input, **When** run, **Then** the output is a render-size float32 texture, every texel holding a value that follows the slew mode's closed form. *(Changed 2026-11-25, Matt's choice at T060: `render_dim` sets the output to the render size, so the output is not 1x1; downstream modules read it as a flat scalar. Was: a 1x1 output.)*

### User Story 6 - Reset, bypass and safe state (Priority: P3)

A performer can reset the state, bypass the module, and trust that a bad frame cannot lock the output.

**Why this priority**: stateful modules need a way out (`f_tf_smooth` documents NaN persistence in its feedback).

**Independent Test**: a NaN or huge frame is contained; reset returns every state to the initial condition.

**Verify**: test: mirror containment and reset cases; bench: bypass is an exact passthrough on out0.

**Acceptance Scenarios**:
1. **Given** a non-finite input texel, **When** run, **Then** the state at that pixel is zeroed or re-seeded and the output stays finite.
2. **Given** reset, **When** the next frame arrives, **Then** state starts from that frame (no ramp from black).
3. **Given** bypass, **When** run, **Then** out0, out1 and out2 each carry the source texture exactly.

---

## Requirements

### Functional Requirements

- **FR-001**: The module MUST take a source texture on in0 (with control messages) and an optional sidechain texture on in1 behind its own `vs_inState`; with nothing on in1 the detector MUST be the source.
- **FR-002**: The module MUST offer a mode menu with Slew, Gate / Expander, Compressor / Limiter and Peak hold, and a `detector` menu: linked Rec.709 luma (default) or per-channel (G2). Threshold, hysteresis, floor and knee are linear 0-1 and ratio and makeup are plain numbers (G5).
- **FR-003**: Attack, hold and release MUST be given in milliseconds, with 0 meaning at once, and MUST be evaluated from elapsed time per draw.
- **FR-004**: In Slew mode each pixel MUST rise with the attack time constant and fall with the release time constant.
- **FR-005**: In Gate / Expander mode the gate MUST open above an open threshold, stay open above a lower close threshold (hysteresis) and for the hold time after dropping below it, and release over the release time; closed pixels MUST be attenuated to a floor or by a ratio.
- **FR-006**: In Compressor / Limiter mode the gain MUST fall above the threshold by the ratio with a knee and makeup gain, smoothed by attack and release. The sidechain MUST set the detector level.
- **FR-007**: In Peak hold mode each pixel MUST hold its recent maximum for the hold time and then decay with the release time.
- **FR-008**: The module MUST output the processed texture (out0), the level texture (out1) and the gate texture (out2); encodings are fixed at G4.
- **FR-009**: State MUST be float32 and MUST NOT be clamped in the state path (unbounded values are legal; the clamp belongs at the output).
- **FR-010**: Non-finite state or input MUST be contained (zeroed or re-seeded) so one bad texel cannot persist.
- **FR-011**: A `reset` MUST re-seed the state from the next frame; first frame and load MUST also seed from the input, not from black.
- **FR-012**: The module MUST work on 1x1 and 1xN float32 textures, each element independent. A 1xN input is stretched to the render size (bilinear read, independent state per output pixel); the output is render size, not 1xN (Matt, T060, 2026-11-25).
- **FR-013**: The module MUST have a `bypass` that passes the source on all three outlets, ignores the state while on, and re-seeds from the input when it ends (G4).
- **FR-014**: The module MUST be built from `src/f_dynamics/definition.py` by `build/build_patcher.py`, placed in the menu through `src/f_modules/menu.py`, with a `parameters` block, `autopattr` and the library's panel conventions (`vsynth-bpatcher` skill).

### Non-Functional Requirements

- **NF-001**: Elapsed-time behavior MUST be independent of render rate: the same input gives the same curves at 30, 60 and 120 fps within the G-set tolerance, with a stall clamp so a long frame does not jump.
- **NF-002**: Cost per frame at 1080p and 512 squared MUST be measured on the bench; the target is set at G8.
- **NF-003**: The bench MUST show the shipped codebox matches the NumPy mirror (tiers 1 and 2 in `.specify/constitution.md`), and the contract bench MUST pass for all outlets.
- **NF-004**: Attack, release and hold names, units and ranges MUST be recorded as the library reference (G10).

---

## Success Criteria

1. Step responses match the closed form within tolerance in both directions, at 30, 60 and 120 fps (the tolerance is set at the first mirror run and recorded).
2. A level wobbling inside the hysteresis band produces zero gate toggles over 1,000 frames.
3. A sidechain duck on a camera feed is visible and recovers over the set release time (Matt, live; recorded with the date).
4. The same module conditions an `f_lfo` scalar and a `f_util_profile` list with no readback beyond the existing one.
5. Cost at 1080p is reported from the bench with the log path.

---

## Edge Cases

- First frame, load, or after reset: state seeds from the input.
- `dt` zero, negative or very large (a paused draw): coefficient clamped; no jump.
- Attack, hold or release 0: instant; a hold longer than the input lasts: the gate closes on schedule.
- Render size changes mid-run: state is re-allocated or resampled (decided at G3).
- Sidechain disconnected mid-run: the flag lags about 180 ms (G7); the detector must not read `vs_black` as a real level.
- Detector value exactly on a threshold: resolved by the hysteresis rule (the closed side wins).
- NaN or huge texels: contained (FR-010); the bypass clears a locked state.
- Alpha: outputs alpha 1 unless G4 decides otherwise.
- A temporal module: wiring it into the non-temporal part of a chain changes the chain's time behavior (`library-characteristics.md`).
- Quantized (`char`) upstream input limits the useful range of slow release (visible banding); state itself is float32.

---

## Out of Scope

- Spatial filtering (spatial EQ, crossover): `ideas/audio_inspired_visual.md` C.
- Vecfield and tensor versions (`f_tf_smooth` covers tensors).
- Regional or global level detection: a later mode if wanted (Matt chose self plus sidechain, 2026-11-24).
- Frame-memory effects (echo, reverb of motion).
- The scalar message-rate conditioner (`f_util_envelope`, `js`), which stays a separate decision.

## Provenance and verification state

- Design: Claude and Matt, chat 2026-11-24. No code, formula or module copied from outside. The one-pole `k = 1 - exp(-dt / tau)` is standard.
- Offline only. Nothing here was run in Max; every behavior above is a requirement, not an observation.
