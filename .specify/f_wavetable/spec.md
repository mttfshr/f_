# Spec: f_wavetable

_Created: 2026-11-24_
_Status: Draft, not yet built. Gates G1, G2, G3, G4 (unconnected behavior), G5 (PWM), G6 (levels), G7 (time), G8 (blend) decided by Matt 2026-11-24; the rest are still open (listed below). The directory was renamed from the placeholder `f_wavetable_wfg` to `f_wavetable` on 2026-11-25 (G1). Nothing here was run in Max._
_Origin: `ideas/audio_inspired_visual.md` section B (wavetable and additive WFG), raised with Matt 2026-11-24. Grounded in an offline read of the installed Vsynth package (`~/Documents/Max 9/Packages/Vsynth/patchers/vs_wfg_3.maxpat`, `code/vs_wfg3.genjit`, `abstractions/vs_inState`, `vs_newTime`, `vs_range`, `vs_bline`, `vs_sync`, and the `vs_wfg_bipolar`, `vs_wfg_polarizer`, `vs_wfg_rad`, `vs_wfg_shapes` patchers), `docs/vsynth-reference/` (patterns, module-inventory), `docs/f-reference/f_util_profile.md`, and the `vsynth-bpatcher` and `jit-gen-codebox` skills._

A dual-mode waveform generator whose waveform is a texture. A 2D float32 table is read along x
as one cycle of the wave and along y as a stack of frames; a position control scans the frames,
and an optional second table is crossfaded in. In Additive mode the same row is read as the
amplitude of each harmonic instead. FM, PM and PWM inlets and the normal and inverted outlets
follow `vs_wfg_3`. The image's own luminance profile (`f_util_profile`, 128x1) can be the
timbre of its own stripes: a closed loop.

---

## Clarifications

### Resolved with Matt (2026-11-24)

- **G1 Name: `f_wavetable`.** (`f_wavetable_wfg` was the placeholder.)
- **G2 One module, a mode menu:** Wavetable and Additive share the inlets, time, outputs and table inlet; the mode decides whether a row is a waveform or a set of harmonic amplitudes.
- **G3 Table shape: 2D frames with a scan position.** x is the waveform phase, y is the frame. Position comes from a dial and from an optional modulation texture, so timbre can vary across the picture. A 128x1 `f_util_profile` output is the one-frame case.
- **G4 Unconnected: a built-in procedural table.** A few closed-form frames computed in the shader, no shipped file, so the module draws stripes with nothing patched, as dual-mode generators do. Which frames, and how many: open (G12).
- **G5 PWM inlet: phase warp.** It keeps `vs_wfg_3`'s third modulation inlet and gives it a table-appropriate meaning: a pulse-width-like skew of the cycle's phase. Position modulation gets its own extra inlet.
- **G6 Levels: table values as given, output clamped 0..1** (the range `vs_wfg_3` outputs). A `table` menu, unipolar or bipolar, re-centers a signed table (-1..1 mapped to 0..1); `f_util_profile`'s 0..1 rows work as-is.
- **G7 Time and sync: `vs_newTime` and `vs_sync`, as `vs_wfg_3`.** It locks to other Vsynth WFGs (`sync_lock`, `sync_invert`, `trig_res`). This is frame-counted time like Vsynth, not the elapsed-time convention of `f_lfo`; an elapsed-time speed is a possible later change.
- **G8 Table blend: in v1, an optional second table inlet** with its own `vs_inState`; unconnected means no blend. The dial is named `blend`, not `morph`, because `vs_wfg_3` already has a `morph` Param (its shape morph).

### Proposed by Claude, not yet decided (the remaining Phase 0 gates)

- **G9 Additive mode: harmonic count and amplitude source.** Proposed: harmonic `k` (1-based) takes its amplitude from texel `k - 1` of the selected row, sine phases only, summed in a `for` loop whose bound is a `Param` (`harmonics`, default 16, maximum 64; defaults and cap are placeholders until cost is measured). The jit-gen-codebox skill says long fixed-count loops compile (128, 256 and 512 iterations with four `nearest()` reads each, bench 2026-09-22) and a `Param`-bounded loop compiles and runs, so a fixed unrolled count is not needed; that corrects the idea file's inference. Open sub-questions: normalize the sum (divide by total amplitude, or by a peak guess) so the output stays in 0..1; whether a harmonic's amplitude may be signed (phase flip); a per-harmonic phase offset (not proposed).
- **G10 Interpolation and wrap at the table ends.** Proposed: the phase is `fract`-wrapped, so reads wrap at the table's x ends (a periodic wave); between texels, linear interpolation by hand from two `nearest()` taps at normalized texel centres, because `sample()` reads nearest at jumpy, data-dependent coordinates (jit-gen-codebox rule 9, `references/sampling.md`), and the wave phase is exactly that; the wrap needs the second tap's index taken modulo the width. Position along y is clamped (frames are not cyclic), with a `position wrap` option left to the gate. A non-periodic table has a seam at phase 0/1; whether to offer a seam crossfade is open.
- **G11 Orientation, aspect, radial.** Proposed v1: stripes with a `rotation` dial and aspect-correct UV, as `vs_wfg_3` (which applies `gen @file vs_fixAspect`, rotation through `cartopol`/`poltocar`, and uses only the rotated x). A radial phase source (`vs_wfg_rad` has a `center`) is a P3 story, a `coord` menu of Linear and Radial feeding the same table read; whether it ships in v1 is open.
- **G12 The built-in default table.** Which procedural frames, how many (proposed: sine, triangle, saw, pulse as four frames scanned by `position`, so a bare module is a shape morph). Closed offline: that overlaps `vs_wfg_3`'s `morph` (see G14); the default is a starting timbre, not a feature.
- **G13 Inlet set and modulation polarity.** Proposed pix inlets: table A (primary, with control messages), table B (blend), position modulation, FM, PM, PWM, each of the optional ones behind its own `vs_inState`. Offline fact: `vs_wfg_3` uses `vs_inState` with its default black fallback (a texture of zeros: modulation 0 for a unipolar source) on FM, PM and PWM, and `vs_wfg_bipolar` and `vs_wfg_polarizer` use `vs_inState 2` (the abstraction's other message is `jit_gl_texture vs_gray`, so the fallback is mid-gray, 0.5). Proposed: unipolar like `vs_wfg_3` (black fallback), no bipolar variant in v1. Whether table A needs the 180 ms flag-lag treatment is G15. Six inlets plus enable is more than any WFG has; whether position modulation and blend are tagged textures (`P-mod-textures`, `mod_inlets` `tag`) rather than dedicated inlets is left to the plan.
- **G14 Overlap check.** Closed 2026-11-24 (Claude, offline reads): `vs_wfg_3` has one shape axis (a `morph` among ramp, trig, sine and pulse by `smoothstep` and `mix`, plus `bias` and `bm`); `vs_wfg_shapes` is a waveform times a polygon shape mask; `vs_wfg_rad` is radial. None reads a table, scans frames or sums harmonics. What a table can reproduce of the six waveforms is bounded by its width: an ideal pulse edge becomes one texel wide, so at table width 128 and a stripe period under about 128 px the edge is no sharper than the texel step (inferred, not measured).
- **G15 Unconnected detection.** `vs_inState`'s flag lags about 180 ms at load and disconnect (`vsynth-bpatcher`), and its fallback is a 1x1 `vs_black`, not distinguishable from a real constant 0 table by value. Proposed: use the flag (`src_mode` pattern), accept the lag, document it. Whether a pix can read an input's dimensions to detect the 1x1 case is not verified (open; do not rely on it).
- **G16 Table type and size.** A `char` upstream table quantizes to 256 levels (visible stepping in the wave); `float32` is recommended (inferred from `vs_envelope`'s use of `float32` for exact values, `patterns.md`). Table width is free (the read is normalized), height is free; `f_util_profile`'s rows are 128x1 and columns 1x128 (`docs/f-reference/f_util_profile.md`). Proposed: x is always the wave axis; to use a column profile as a table, rotate it upstream. Whether to add a `table axis` menu is open.
- **G17 Anti-aliasing in Additive mode.** With FM, the local spatial frequency varies per pixel, so a harmonic `k` can exceed what the pixel grid shows. Proposed: fade out harmonics whose local frequency passes a cutoff in cycles per pixel (a Param), with the local-frequency estimate left to the plan; or none in v1 and document it. Wavetable mode has the same effect from the table itself and is left alone in v1.
- **G18 Dial set, ranges.** Proposed (not decided): `mode`, `freq`, `rotation`, `position`, `blend`, `harmonics`, `fm`, `pm`, `pwm`, `phase`, `speed`, `table` (unipolar / bipolar), plus the `vs_sync` controls. `freq` and the modulation depths take `vs_wfg_3`'s ranges through `vs_range` (freq 0-1020 or 0-10000, fm and pm -1..1 or -5..5, read from the patcher). Exact defaults and the dial subset are open.
- **G19 Cost target.** Measured 2026-11-26 (tasks.md Cost record); the target itself is still Matt's to set. Set after a first bench (1080p and 512 squared). For reference only, from the skill: a 35-`cos`, 35-`sin` shader cost under 0.21 ms per pass at 1080p on an M3 Max, an upper bound (jit-gen-codebox `numerics-and-limits.md`); this module's loop is not that shader and the number does not transfer.
- **G20 Menu category (`G-menu` stays open) and helpfile (`f-helpfile` skill).** Proposed: Patterns, beside `f_lfo` and the other generators; Claude's guess.
- **G21 Verification tiers.** Proposed: tier 1 a NumPy float32 mirror of the closed forms (table read with linear interpolation, frame scan, additive sum, phase warp), tier 2 a codebox bench diffing the shipped `.gen` on the GPU against the mirror and the contract bench for both outlets, tier 3 live looks by Matt. See Verify lines below; none of these files exists yet.

---

## User Stories

### User Story 1 - A table read as the waveform (Priority: P1)

A performer wires a texture into the table inlet (a 128x1 `f_util_profile` output, or any
image) and gets stripes whose cross-section is that table's row. `freq`, `rotation` and `phase`
place the stripes; the table's values are the wave.

**Why this priority**: the primitive. Everything else (scan, blend, additive) is a variation on how the table is read.

**Independent Test**: a table of known texel values gives, along the phase axis, the closed-form linear interpolation between texel centres with wrap at the ends, at an exact number of cycles across the frame.

**Verify**: test: `tests/modules/wavetable/test_wavetable.py` (NumPy mirror, float32) -> interpolated read and wrap match the closed form; bench: `tests/modules/wavetable/bench_wavetable.py` GPU against the mirror. Neither file exists yet.

**Acceptance Scenarios**:
1. **Given** a 4x1 table of 0, 1, 0, 1 and `freq` 1, **When** rendered, **Then** the row at normalized x is the linear interpolation of the table with the wrap between the last and first texel.
2. **Given** a 128x1 sine table and the same `freq`, **When** rendered, **Then** the output matches the analytic sine stripes within the tolerance set at the first mirror run.
3. **Given** the table texture on the inlet and `rotation` 90, **When** rendered, **Then** the stripes run along the other axis (aspect-correct).

### User Story 2 - Scan frames with a position (Priority: P1)

A performer sets `position` on a 2D table and the output scans from the first frame (row)
to the last, interpolating between adjacent rows. A modulation texture on the position
inlet makes the frame depend on the pixel, so the timbre varies across the picture.

**Why this priority**: it is what makes a 2D table a wavetable and the source of spatially varying timbre, the module's reason to exist next to `vs_wfg_3`.

**Independent Test**: at `position` 0 and 1 the output equals frame 0 and the last frame; at 0.5 it is their linear mix (two rows); a ramp texture on the position inlet makes each pixel read its own frame.

**Verify**: test: mirror closed forms for frame interpolation and clamped ends; bench: GPU against mirror with a ramp on the position inlet; manual: scan a table and look.

**Acceptance Scenarios**:
1. **Given** a 128x8 table and `position` 0.5, **When** rendered, **Then** the output is the mix of frames at the position's fractional row, clamped at the ends.
2. **Given** a left-to-right ramp on the position inlet, **When** rendered, **Then** the stripe shape changes smoothly across the picture from the first frame to the last.
3. **Given** no texture on the position inlet, **When** rendered, **Then** `position` alone sets the frame.

### User Story 3 - Additive mode (Priority: P2)

In Additive mode the selected row is the amplitude of each harmonic: texel 0 is the
fundamental, texel 1 the second harmonic, and so on up to `harmonics`. The sum is the wave.

**Why this priority**: the second reading of the same table (G2); less basic than the table read and bounded by cost.

**Independent Test**: a row with a single 1 at texel k gives a pure sine at k times the fundamental; two nonzero texels give the sum of the two sines, normalized as G9 decides.

**Verify**: test: mirror closed form (sum of sines, normalization); bench: GPU against mirror at the maximum harmonic count; manual: patch `f_util_profile` of a striped image into it and look.

**Acceptance Scenarios**:
1. **Given** a row with 1 at texel 2 and 0 elsewhere, **When** rendered, **Then** the output is a sine with three times the fundamental frequency.
2. **Given** `harmonics` 4 and a row with nonzero texels past index 3, **When** rendered, **Then** only the first four contribute.
3. **Given** `harmonics` at its maximum, **When** rendered at 1080p, **Then** it compiles and renders every frame (cost reported by the bench, not assumed).

### User Story 4 - FM, PM and PWM keep working (Priority: P1)

The three modulation inlets behave as on `vs_wfg_3`: FM scales the frequency by `1 + fm *
input`, PM adds `pm * input` to the phase, PWM (here a phase warp) skews the cycle. Each
inlet has its own `vs_inState`; unconnected, each contributes nothing.

**Why this priority**: the contract that makes the module a Vsynth WFG and a drop-in for an existing chain.

**Independent Test**: with a constant texture of value v on FM, the stripe frequency is `freq * (1 + fm * v)`; PM shifts the phase by `pm * v` cycles; PWM at its neutral value gives the unwarped read.

**Verify**: test: mirror closed forms for FM, PM and the phase warp; bench: GPU against mirror with constant and ramp modulators; manual: patch an existing `vs_wfg_3` into FM and look.

**Acceptance Scenarios**:
1. **Given** a constant 0.5 on FM, `fm` 1 and `freq` 4, **When** rendered, **Then** the stripe count is 6 across the frame.
2. **Given** PM from a ramp, **When** rendered, **Then** the phase shifts across the picture by `pm` times the ramp.
3. **Given** nothing on any modulation inlet, **When** rendered, **Then** the result is the plain table read (the black fallback contributes zero).

### User Story 5 - Blend two tables (Priority: P2)

An optional second table inlet is crossfaded with the first by `blend` (0 is table A, 1 is
table B), each table scanned by `position`.

**Why this priority**: the idea file's morph, and a decision of G8; it extends US1 and US2 and is optional hardware.

**Independent Test**: `blend` 0 equals the table-A render, 1 the table-B render, 0.5 the average of the two reads.

**Verify**: test: mirror closed form for the mix; bench: GPU against mirror; manual: blend two profiles from two sources.

**Acceptance Scenarios**:
1. **Given** two tables on the inlets and `blend` 0.5, **When** rendered, **Then** the output is the mean of the two reads.
2. **Given** nothing on the second table inlet, **When** rendered, **Then** `blend` has no effect.
3. **Given** tables of different widths, **When** rendered, **Then** each is read at its own normalized coordinates.

### User Story 6 - Works with nothing patched (Priority: P1)

With nothing on any inlet the module draws stripes from its built-in procedural table, at a
fixed output size, like a dual-mode generator, and `position` scans its frames.

**Why this priority**: it is the library's generator convention (`vsynth-bpatcher`, "Dual-Mode Generator") and a module that draws nothing unconnected reads as broken.

**Independent Test**: an instance with no cords renders non-black stripes at the render size; patching a table changes the wave without a restart.

**Verify**: test: `tests/contracts/` module contract bench (outlets, size, bypass) -> passes unconnected; manual: open an empty patch, add the module, scan `position`.

**Acceptance Scenarios**:
1. **Given** no cords, **When** the module loads, **Then** stripes appear at the render size (not 1x1, not black).
2. **Given** a table is then patched and unpatched, **When** it disconnects, **Then** the module returns to the built-in table within the flag lag (about 180 ms, G15).
3. **Given** `position` 0 and 1 unconnected, **When** rendered, **Then** the built-in frames at the ends differ as the default table defines (G12).

### User Story 7 - Time, sync and outputs (Priority: P2)

The module animates and syncs like a `vs_wfg_3` (`speed`, `sync_lock`, `sync_invert`, reset by
`trig_res`) and provides a normal outlet and an inverted outlet (`1 - out0`), both float32.

**Why this priority**: the Vsynth integration; stripes that cannot lock to the other WFGs are a second-class generator.

**Independent Test**: outlet 1 equals `1 - outlet 0` pixelwise; a sync reset returns the time to its start; both outlets are float32.

**Verify**: test: mirror (outlet 1 = 1 - outlet 0, time wrap); bench: contract bench, both outlets, float32 readback; manual: lock it to a `vs_wfg_3` with the same `freq` and look.

**Acceptance Scenarios**:
1. **Given** any input, **When** rendered, **Then** outlet 1 is `1 - outlet 0` at every pixel.
2. **Given** `speed` nonzero, **When** time advances, **Then** the stripes move by `speed` cycles per the vs_newTime mapping (units recorded at the first bench).
3. **Given** `sync_lock` to the same setting as a `vs_wfg_3`, **When** both run, **Then** their stripes keep a fixed relationship (manual look, Matt).

### User Story 8 - Bypass and safe values (Priority: P3)

A performer can bypass the module and trust that an unusual table cannot break the output.

**Why this priority**: library conventions (bypass via `bypass_gate`, `G-bypass-native`), and a table is arbitrary user data.

**Independent Test**: bypass gives a defined passthrough on out0 and the inverse on out1 per the module convention; a NaN or huge table texel leaves the output finite and in 0..1.

**Verify**: test: mirror containment; bench: contract bench bypass row; the bypass convention is checked by `tests/contracts/`.

**Acceptance Scenarios**:
1. **Given** bypass on, **When** rendered, **Then** the outlets carry the library's bypass result (to be fixed in the plan, because a generator has no source texture; `f_lfo` and the dual-mode generators are the references).
2. **Given** a table texel that is NaN or beyond the range, **When** rendered, **Then** the output is finite and within 0..1.
3. **Given** `position` outside 0..1, **When** rendered, **Then** it clamps (or wraps, per G10).

---

### User Story 9 - Accumulate: a phase that remembers (Priority: P2, PROPOSED 2026-11-26)

A performer feeds a moving texture to the FM inlet and each pixel's phase integrates it, so the frame keeps a memory of the motion and shows it through the table.

**Why this priority**: the stateless module draws stripes (its phase is a spatial ramp into a 1D cycle; FM, PM and PWM only bend them) and `vs_wfg_3` already does that with PM, FM and PWM. State is the axis it lacks: in audio FM integrates frequency, while the stateless `fm` only scales the phase. Decided with Matt in chat, 2026-11-26.

**Independent Test**: with `phase_mode` Accumulate and nothing on the FM inlet, every pixel advances by `rate` cycles per frame and the frame cycles through the table in unison; a texture on FM makes the advance per pixel and the phase gradient grows while it is held; `leak` pulls the phase back to the flat seed; `reset` restores the seed.

**Verify**: test: mirror step and readout over many frames (state carried), leak across the wrap seam, reset, first frame; bench: the step stage against the mirror with state carried across frames (new codebox step: one bench); manual (Matt, live): a moving blob on FM, leak, reset, high-rate aliasing.

**Acceptance Scenarios**:
1. **Given** Accumulate, nothing on FM, `rate` r, **When** N frames render after a reset, **Then** every pixel's phase is `fract(seed + N r)` and the output is the table read there.
2. **Given** a texture on FM, **When** it is held for many frames, **Then** each pixel's phase has advanced by the sum of its own rate, so the spatial phase gradient grows (wind-up) until `leak` balances it.
3. **Given** `leak` above 0, **When** the rate input goes to 0, **Then** the phase returns to the seed along the shortest way around the cycle (a pixel at 0.95 with seed 0.05 moves forward across the seam, not back through 0.5).
4. **Given** the reset button, **When** pressed, **Then** every pixel's phase is the seed on that frame; a held press resets once.
5. **Given** a state that was never written (a texture nothing has written reads 0, 0, 0, 1), **When** the first frame renders, **Then** the phase is the seed, not garbage.
6. **Given** `phase_mode` Stateless, **When** rendered, **Then** the output is identical to the module before this story.

---

## Requirements

### Functional Requirements

- **FR-001**: The module MUST read a texture on its table inlet as a waveform along x and a stack of frames along y, interpolate linearly between texels, and wrap at the x ends (G10).
- **FR-002**: The module MUST offer a `mode` menu with Wavetable and Additive. In Additive mode a row's texel `k - 1` MUST be the amplitude of harmonic `k`, summed up to `harmonics` (G9).
- **FR-003**: A `position` control MUST select the frame, interpolating between adjacent rows and clamping at the ends; an optional modulation texture MUST make the position per pixel.
- **FR-004**: An optional second table inlet MUST be blended in by `blend`; with nothing on it, `blend` MUST have no effect.
- **FR-005**: The module MUST draw from a built-in procedural table when nothing is patched into the table inlet, at a fixed output size, with `r draw` driving the render (`vsynth-bpatcher`, Dual-Mode Generator).
- **FR-006**: FM, PM and PWM modulation inlets MUST each sit behind their own `vs_inState`; unconnected they MUST contribute nothing. FM MUST scale the frequency by `1 + fm * input`, PM MUST add `pm * input` to the phase, PWM MUST warp the cycle's phase (G5).
- **FR-007**: The module MUST output the waveform on outlet 0 and `1 - waveform` on outlet 1, both as `@type float32` textures clamped to 0..1 (G6).
- **FR-008**: A `table` menu MUST select unipolar or bipolar table values, mapping a bipolar table (-1..1) to 0..1 before the clamp (G6).
- **FR-009**: Time MUST come from `vs_newTime` and the `vs_sync` controls (`sync_lock`, `sync_invert`, `trig_res`) as in `vs_wfg_3` (G7).
- **FR-010**: Non-finite table values MUST NOT reach the output; the output MUST stay finite and in 0..1.
- **FR-011**: The module MUST apply the library's `render_dim` convention (output follows the render size) and bypass convention (`bypass_gate`, not native `@bypass`).
- **FR-012**: The module MUST be built from `src/f_wavetable/definition.py` by `build/build_patcher.py`, placed in the menu through `src/f_modules/menu.py`, with a `parameters` block, `autopattr` and the panel conventions (`vsynth-bpatcher`), and a demo stub row `demo_wavetable` in the README Demos table in the same change (CLAUDE.md, Demos).
- **FR-013** (US9, proposed): The module MUST offer a `phase_mode` menu, Stateless and Accumulate, separate from `mode` (Wavetable and Additive); Stateless MUST be unchanged.
- **FR-014** (US9): In Accumulate the module MUST hold one float32 phase per pixel at the render size, wrapped to [0, 1), stepped once per rendered frame: `phi1 = phi + rate + rate_gain * in_fm`, then `phi2 = phi1 + leak * wrapdiff(seed - phi1)` with `wrapdiff(d) = d - round(d)`, then `phi = fract(phi2)`; the FM inlet is the rate input (cycles per frame) and the PM inlet stays a stateless offset at the readout. The order of the two steps is fixed by the mirror (T081).
- **FR-015** (US9): The seed MUST be flat, the `phase` value for every pixel. A `reset` control MUST set the phase to the seed on its press edge; a state never written MUST read as the seed.
- **FR-016** (US9): Non-finite rate or state MUST NOT reach the output; the state MUST stay finite and wrapped.

### Non-Functional Requirements

- **NF-001**: Cost per frame at 1080p and 512 squared, for Wavetable mode and for Additive mode at the maximum harmonic count, MUST be measured on the bench; the target is set at G19.
- **NF-002**: The bench MUST show the shipped codebox matches the NumPy mirror (tiers 1 and 2, `.specify/constitution.md` Verification Tiers), and the contract bench MUST pass for both outlets and unconnected behavior.
- **NF-003**: The codebox MUST respect the compiler's statement budget (about 250 per function or top level, 450 per program, `jit-gen-codebox`); the harmonic sum is a loop, and its iteration count does not count against the budget (skill, bench 2026-10-06).
- **NF-004**: The module's time and parameter names MUST follow `vs_wfg_3` where the meaning is the same (`freq`, `fm`, `pm`, `phase`, `rotation`, `time`, `speed`, `sync_lock`, `sync_invert`) so patches and presets map across (G18).

---

## Success Criteria

1. A table of known texel values reads out as its closed-form interpolation in the mirror and on the GPU within a tolerance set at the first mirror run and recorded.
2. The built-in unconnected module draws non-black stripes at the render size with no cords (contract bench, then Matt's look).
3. FM, PM and PWM on an existing `vs_wfg_3` output change the stripes as the closed forms say (bench), and a `vs_wfg_3` can be patched into each.
4. `f_util_profile`'s 128x1 output of a striped image, patched into this module, gives stripes whose profile is that row (Matt, live; recorded with the date).
5. Cost at 1080p for Wavetable and Additive (maximum harmonics) is reported from the bench with the log path.

---

## Edge Cases

- Table width 1 (a 1x1 constant, such as `vs_black`) gives a constant output; height 1 means `position` has no effect.
- Table of a quantized (`char`) type: stepped wave (G16).
- Table end seam: a non-periodic table has a visible jump at phase 0/1 (G10).
- Wrap of the second tap at the last texel: the interpolation index is taken modulo the width, not clamped.
- Position outside 0..1: clamped (proposed); fractional row between two frames interpolates.
- FM large enough to give a pixel a negative or very high local frequency: the phase still wraps; aliasing is possible (G17).
- Additive: `harmonics` above the table width reads past the row (wraps or reads zero; decide in the plan); sum of many harmonics may exceed 1 (normalization, G9).
- NaN or huge table texels: contained (FR-010).
- `vs_inState` flag lag (about 180 ms) at connect and disconnect: a brief wrong table (G15).
- Different table sizes on the two table inlets: each read at its own normalized coordinates.
- Time: `speed` and `sync_lock` behave per `vs_newTime`; the `trig_res` reset is global (`patterns.md`, "Triggers Are Bangs and One Global Reset").
- Render size changes mid-run: the output follows the render size (`render_dim`).
- A frame-counted clock: the stripe motion changes with render rate, as every Vsynth WFG (`patterns.md`, "Frame-Counted Time").

---

## Out of Scope

- A radial phase source in v1, unless G11 pulls it in; `vs_wfg_rad` covers radial stripes.
- Shape-masked (polygon) wavetables (`vs_wfg_shapes` territory).
- Spectral or FFT-domain processing of the table (the `pfft~` audio modules).
- Writing or editing tables in the module (a table editor); tables come from other modules and images.
- Bipolar modulation inlets with a mid-gray fallback in v1 (`vs_wfg_bipolar`'s convention; G13).
- Per-harmonic phase offsets and noise or inharmonic partials in Additive mode.
- Elapsed-time (Hz) clocking (G7 chose Vsynth's time; revisit later).
- Accumulate extras (parked 2026-11-26, `.specify/gates.md`): a seed texture inlet, a Stripes seed (`P-wavetable-seed`), neighbor coupling of the phase (`P-wavetable-couple`).
- Anything in `.specify/stable/f_dynamics/`; the per-pixel dynamics idea is a separate spec.

## Provenance and verification state

- Design: Claude and Matt, chat 2026-11-24. No code, formula or module copied from outside; the closed forms (linear interpolation of a wrapped table, harmonic sum, `1 + fm * input`) are standard.
- **Read offline by Claude, 2026-11-24 (JSON dumps of the installed package, not run in Max):** `vs_wfg_3.maxpat` (a `jit.gl.pix vsynth @type float32 @gen vs_wfg3.genjit`, four pix inlets; `vs_inState` on the three modulation inlets; `vs_canvas`; `vs_range 0. 1020. 0. 10000.` on freq and `-1. 1. -5. 5.` on fm and pm; `vs_bline` on freq, fm, pm, speed, bias and others; `vs_newTime`, `vs_oldTime`, an `s trig_res` from a `loadbang`; the `sync_lock` and `time` routes); `vs_wfg3.genjit` (`param freq 6, fm 0, pm 0, phase 0, time 1, rotation 0, morph 0.75, bias 0.5, bm 0`; `gen @file vs_fixAspect`; phase = `fract(x * freq * (1 + fm * in2) + pm * in3 - phase + time)`; `in 4` times `bm` enters the shape bias; `out 1` is a `vec 1` of the clamped result, `out 2` is `1 - out 1`); the abstractions `vs_inState` (black or, with the argument 2, gray fallback; a 180 ms timer), `vs_range`, `vs_bline` (6-frame `bline`), `vs_newTime` (reads `vs_ntime` and `trig_res`); and box lists of `vs_wfg_bipolar`, `vs_wfg_polarizer`, `vs_wfg_rad`, `vs_wfg_shapes` (the last three swap `.genjit` files per waveform). Box lists were read; the full wiring of `vs_newTime` and `vs_sync` was only partly traced.
- **Read from the docs, not re-verified:** `f_util_profile`'s 128x1 and 1x128 outputs and their 0..1 luminance values (`docs/f-reference/f_util_profile.md`); loop and sampling limits (jit-gen-codebox skill: benches 2026-09-22 and 2026-10-06, not rerun); the `vs_inState` lag and the dual-mode pattern (`vsynth-bpatcher`).
- **Inferred, not observed:** which pix inlet maps to which gen `in N` in `vs_wfg_3` (worked out from the line list; pix inlet 0 appears to carry the `vs_canvas` enable, FM, PM and the fourth input follow); that the fourth input is a pulse-width mod in the module's UI (the docs call it PWM, the gen multiplies it into `bm`); the texel-width limit on a table's sharpness (G14); the quantization of a `char` table (G16).
- Nothing was run in Max. No bench, no mirror, no cost was measured; every behavior above is a requirement, not an observation.
