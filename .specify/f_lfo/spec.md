# Feature Specification: f_lfo

**Created**: 2026-11-23
**Status**: Draft (not clarified; open questions at the end are Matt's to answer)
**Design record**: `ideas/vsynth_lfo_expansion.md` (what `vs_lfo` is today, the reference-device
survey, the 21 candidate ideas). Companion: `ideas/f_util_envelope.md` (the scalar conditioner;
slew, sample and hold and quantize live there, not here).

**Companion**: `.specify/f_util_scalar/spec.md`, a separate texture-to-scalar reader that turns an existing WFG (at spatial frequency 0) into a scalar source. Matt decided 2026-11-23: the reader is its own module, and `f_lfo` stays CPU-first because its **display** needs the waveform computed over a whole cycle, which a one-point GPU readback cannot give.

**What it is.** A new `f_` module that replaces `vs_lfo` for control work. Its main job
(Matt, 2026-11-23) is to **stream a float to drive other parameters**; the 1x1 texture
output that modulation inlets take is the second output. The value is computed on the CPU, so
there is no GPU read-back, and the module can keep state across frames.

**Out of scope for v1** (each is a later decision, not a rejection):
- Multi-value or phase-spread outputs (the "field", items 14 and 18-19 in the ideas note).
  Whether they belong in `f_lfo` or in a module of their own is not decided.
- One-shot or ADSR-style generator behavior (undecided; may become an `f_lfo` mode).
- Sample and hold, quantize and rate-of-change (these belong to `f_util_envelope`). The module's own smoothing stage (story 11) is in scope; `f_util_envelope` stays the general-purpose conditioner for any scalar.
- A texture inlet that modulates rate or phase (FM and PM as in `vs_wfg_3`).
- Changes to `vs_lfo`, which is in the Vsynth package and stays untouched.

---

## User Stories

### User Story 1 - Drive a parameter with a float stream (Priority: P1)

A user connects the float outlet to any control (a dial, a message to another module) and the
value moves as a free-running LFO.

**Why this priority**: This is the module's reason to exist. Everything else is shaping it.

**Independent Test**: With nothing else connected, set a shape and a rate; watch the float
outlet in a number box. It cycles at the set rate.

**Verify**: test: `tests/modules/f_lfo/` math mirror of the shape and rate functions (to be written) -> shapes, period and range match; manual: number box on the float outlet moves at the set rate

**Acceptance Scenarios**:
1. **Given** a sine at 1 Hz, **When** the module runs for 10 seconds, **Then** the float outlet completes 10 cycles, at 30 and at 60 draw rate alike.
2. **Given** `enable` is off, **When** the user toggles it on, **Then** the float outlet resumes moving without a jump to an unrelated value.
3. **Given** the module was saved at some settings, **When** the patch is reopened, **Then** shape, rate and shaping settings come back.

---

### User Story 2 - Same value as a 1x1 texture (Priority: P1)

The same value leaves a second outlet as a 1x1 float32 texture, usable on any module's
modulation inlet exactly as `vs_lfo`'s texture is today.

**Why this priority**: Existing patches and the mod-texture convention
(`ideas/named_mod_textures.md`) depend on it.

**Independent Test**: Connect the texture outlet to a module's modulation inlet; the module
responds. Compare against a `vs_lfo` at the same settings.

**Verify**: manual: texture outlet into a mod inlet moves the target the way `vs_lfo` does; test: contract bench entry for the module (to be written) -> 1x1 float32 output

**Acceptance Scenarios**:
1. **Given** the texture and float outlets both connected, **When** the module runs, **Then** both carry the same value, with the texture no more than one frame behind.
2. **Given** the module is not connected to anything, **When** the patch runs, **Then** it still computes (no stalled state) and draws nothing.

---

### User Story 3 - Place the output range (Priority: P1)

A user sets the output as a window: how tall (depth), where it sits (offset), and where in the
cycle it starts (phase).

**Why this priority**: Today the output is fixed 0-1; a window is how a modulator is actually
used on a parameter with its own range.

**Independent Test**: Sine, depth 0.25, offset 0.5: the float stays between 0.375 and 0.625.
Phase 0.25 starts the sine a quarter cycle in.

**Verify**: test: `tests/modules/f_lfo/` -> min and max of the stream equal the computed window for a table of depth/offset values; phase shifts the start by the set fraction

**Acceptance Scenarios**:
1. **Given** depth 1 and offset 0, **When** a shape runs, **Then** the output matches `vs_lfo`'s 0-1 range.
2. **Given** depth and offset that would exceed the output range, **When** the shape runs, **Then** the output is clamped (not wrapped) to the range.
3. **Given** the phase is changed while running, **When** the new value is applied, **Then** the output moves to the new phase without a restart.

---

### User Story 4 - More shapes (Priority: P1)

The shape menu keeps `vs_lfo`'s six shapes and adds a skewed triangle (the pulse-width
control sets the skew) and a stepped shape whose number of steps the user sets with a
`steps` control.

**Why this priority**: The two missing shapes with the most use as control sources; the rest of
the shape list can follow.

**Independent Test**: Cycle through the menu; each shape draws a distinct stream.

**Verify**: test: `tests/modules/f_lfo/` -> each shape's samples over one cycle match its definition; manual: menu order and names are stable with `vs_lfo`'s for the first six

**Acceptance Scenarios**:
1. **Given** the skewed triangle with skew at its middle value, **When** it runs, **Then** it is symmetric.
2. **Given** the stepped shape with N steps, **When** it runs, **Then** the output holds N distinct levels per cycle.
3. **Given** the `steps` control is changed while running, **When** the new count is applied, **Then** the output follows the new count without a jump outside the output window.
4. **Given** the pulse-width control, **When** the shape is pulse, trig or skewed triangle, **Then** it acts on that shape and is inert (or hidden) on the others.

---

### User Story 5 - See what it is doing (Priority: P2)

The module shows the waveform with a moving marker at the current position, so the user can
read the setting without watching a number.

**Why this priority**: `vs_lfo` is blind. It is the module's "one hero element"
(`ideas/m4l_ui_design.md`) but not needed for the stream to work.

**Independent Test**: Change shape, depth, offset and phase; the drawing follows.

**Verify**: manual: Matt looks at it live in Max (the display cannot be checked offline)

**Acceptance Scenarios**:
1. **Given** any shape and window, **When** the display updates, **Then** its curve matches the output window and the marker tracks the stream.
2. **Given** the module is disabled, **When** the display updates, **Then** the marker stops and the display reads as inactive.

---

### User Story 6 - Response curve (Priority: P2)

A single control bends the output toward its low or high end on any shape.

**Why this priority**: A cheap way to get shapes (soft peaks, sharp peaks) without more
menu entries. Named `curve` in this repo; it does not borrow other devices' control names.

**Independent Test**: Triangle with curve at its middle value is linear; moving it either way
bends the output while keeping the endpoints at the window's ends.

**Verify**: test: `tests/modules/f_lfo/` -> endpoints fixed at any curve value; the middle value is the identity

**Acceptance Scenarios**:
1. **Given** curve at its middle, **When** a shape runs, **Then** it is unchanged.
2. **Given** curve away from the middle, **When** a shape runs, **Then** min and max of the output are unchanged.

---

### User Story 7 - Tempo-synced rate (Priority: P2)

The rate can be set in free Hz or in a note value of the host tempo (with dotted and triplet).

**Why this priority**: Needed for any use against music; not needed for the stream itself.

**Independent Test**: At a known tempo, a quarter-note setting completes one cycle per beat.

**Verify**: test: `tests/modules/f_lfo/` -> cycles per beat for a table of note values, dotted, triplet; manual: against the host transport in Max

**Acceptance Scenarios**:
1. **Given** sync at 1/4 and 120 BPM, **When** it runs, **Then** the period is 0.5 s.
2. **Given** the tempo changes while running, **When** the new tempo arrives, **Then** the period follows without a jump in phase.
3. **Given** free-Hz mode, **When** the tempo changes, **Then** the rate does not.

---

### User Story 8 - Restart on a trigger (Priority: P2)

A message or bang on an inlet restarts the cycle at the set phase.

**Why this priority**: Makes the LFO usable for rhythmic, repeatable motion.

**Independent Test**: Send a restart mid-cycle; the next sample is at the start phase.

**Verify**: test: `tests/modules/f_lfo/` -> the sample after a restart equals the start-phase value; manual: Max

**Acceptance Scenarios**:
1. **Given** a running LFO, **When** a restart arrives, **Then** the stream returns to its start phase at once.
2. **Given** the global trigger-reset (`trig_res`) used by the Vsynth family, **When** it fires, **Then** the module either follows it or ignores it, per the answer to question 4.

---

### User Story 9 - Jitter (Priority: P3)

A control adds a random per-cycle deviation of phase or rate, with a seed so a saved patch
can repeat.

**Why this priority**: Removes the mechanical feel of a free LFO; lowest priority.

**Independent Test**: With a fixed seed, two runs give the same stream; with jitter at 0, the stream is exactly periodic.

**Verify**: test: `tests/modules/f_lfo/` -> equal streams for equal seeds; period exact at 0 jitter

**Acceptance Scenarios**:
1. **Given** jitter above 0 and a fixed seed, **When** the module restarts, **Then** the stream repeats.
2. **Given** jitter at 0, **When** it runs, **Then** the period is exact.

---

### User Story 10 - Swap in for `vs_lfo` (Priority: P2)

An existing patch using `vs_lfo` can be switched to `f_lfo` with its settings kept.

**Why this priority**: People have patches. Cheap if the message names match.

**Independent Test**: Send `vs_lfo`'s messages (`enable`, `waveform`, `freq`, `pw`, `freq_range`); `f_lfo` responds the same way.

**Verify**: test: `tests/modules/f_lfo/` -> the five messages are accepted and set the matching state

**Acceptance Scenarios**:
1. **Given** a `waveform` index from `vs_lfo`'s first six shapes, **When** it is sent, **Then** the same shape is chosen.
2. **Given** `freq_range` x1 or x10, **When** it is sent, **Then** the rate range follows (0-1 and 0-10 Hz as `vs_lfo` does today, per the patcher).

### User Story 11 - Smooth the output with separate rise and fall times (Priority: P2)

A user sets a rise time and a fall time that smooth the shape after it is made, on any shape.
On the stepped shape this rounds the corners of the steps; on a square it gives a trapezoid;
on the random shape it gives drift. Hard edges at 0, glide at longer times.

**Why this priority**: Matt asked for it (2026-11-23): "round and shape the steps", meaning
the slew/smoothing stage (item 10 in `ideas/vsynth_lfo_expansion.md`), with separate rise and
fall. It needs the stepped shape and `steps` control from story 4 to show its main use.

**Independent Test**: Stepped, 8 steps, rise and fall at 0: hard stairs. Raise rise only: the
upward edges round, the downward edges stay hard. Raise fall only: the reverse.

**Verify**: test: `tests/modules/f_lfo/` -> at 0/0 the output equals the unsmoothed shape; with a step input the output reaches 63% of the step in the set time for each direction, rising and falling separately; output never leaves the window; manual: the display (story 5) shows the smoothed trace

**Acceptance Scenarios**:
1. **Given** rise and fall at 0, **When** any shape runs, **Then** the output is identical to the unsmoothed shape.
2. **Given** rise above 0 and fall at 0, **When** the stepped shape runs, **Then** upward edges are rounded and downward edges are hard.
3. **Given** fall above 0 and rise at 0, **When** the stepped shape runs, **Then** downward edges are rounded and upward edges are hard.
4. **Given** times in milliseconds, **When** the draw rate changes between 30 and 60 fps, **Then** the smoothed shape looks the same (the times are in time, not frames).
5. **Given** the response curve (story 6) is also set, **When** the shape runs, **Then** the order is shape, then curve, then smoothing, then window (depth, offset); smoothing is defined on the 0-1 shape, so the times do not change when depth changes.

---

## Requirements

### Functional Requirements

- **FR-001**: The module MUST compute its value on the CPU, with no GPU read-back anywhere in the scalar path.
- **FR-002**: It MUST have a float outlet and a 1x1 float32 texture outlet carrying the same value, the texture no more than one frame behind.
- **FR-003**: The rate MUST be frame-rate independent: the number of cycles per second set by the user is what the module produces, at any draw rate.
- **FR-004**: It MUST offer the six `vs_lfo` shapes, in the same order, plus a skewed triangle and a stepped shape.
- **FR-015**: The stepped shape MUST have a `steps` control (integer count, range per question 8) that changes the number of levels per cycle.
- **FR-016**: The module MUST have a smoothing stage after the shape and curve, with separate rise and fall times in milliseconds, 0 meaning off, that applies to every shape (P2).
- **FR-005**: It MUST offer depth, offset and phase; output is clamped to its range.
- **FR-006**: It MUST offer a response `curve` that leaves the window's endpoints unchanged.
- **FR-007**: It MUST offer a free-Hz rate and a tempo-synced rate with dotted and triplet values.
- **FR-008**: It MUST accept a restart message.
- **FR-009**: It MUST offer jitter with a seed (P3).
- **FR-010**: It MUST accept `vs_lfo`'s messages: `enable`, `waveform`, `freq`, `pw`, `freq_range`.
- **FR-011**: All settings MUST persist with the patch and presets.
- **FR-012**: It MUST show a waveform display with a position marker (P2).
- **FR-013**: It MUST be registered the way every new patcher is: the `f_modules` menu, the README Patches row, an `unbuilt` `demo_f_lfo` stub row in the README Demos table, a reference doc in `docs/f-reference/` and a helpfile (per `CLAUDE.md`).
- **FR-014**: Bypass and enable MUST follow the library convention for control modules (question 5).

### Non-Functional Requirements

- **NF-001**: The scalar path MUST run no per-frame GPU work beyond making the 1x1 texture from the number.
- **NF-002**: Phase MUST NOT drift audibly or visibly over an hour (target: under 0.001 cycle, measured on the math mirror).
- **NF-003**: Output MUST be full float precision (the 8-bit noise path in `vs_lfo`'s random shape is not carried over).
- **NF-004**: The module MUST follow the library's UI conventions (dial and number box roles, type dots, US spelling).
- **NF-005**: The shape, rate and window math MUST be in a form a math mirror can test without Max (tier 1 verification).

---

## Success Criteria

1. The float stream's period matches the set rate to within 1% at 30 and 60 fps.
2. The window test (depth and offset table) passes with every output inside the computed range.
3. A patch using `vs_lfo` switches to `f_lfo` with its settings by renaming the object.
4. The texture outlet drives a modulation inlet the way `vs_lfo` does, checked live by Matt.
5. The scalar path contains no read-back object (checked by reading the patcher).
6. Preflight (`module-preflight`) passes and the helpfile says what the module is for.

---

## Edge Cases

- **Rate 0:** the output holds at the phase value; no divide by zero when synced rate is Off.
- **Tempo of 0 or missing:** sync falls back to the free rate and says so (question 3).
- **Depth 0:** the output is the offset, constant.
- **Window beyond range:** clamped, not wrapped.
- **Disabled and re-enabled:** the output resumes from where it stopped (recommended), not from phase 0; a restart message is the way back to phase 0.
- **Stepped with 1 step:** a constant; with a very high count, close to the underlying shape.
- **Smoothing time longer than a step or half a cycle:** the output never reaches the level and its swing shrinks; this is expected, and the display shows it.
- **Smoothing with the random shape:** the smoothed output stays inside the window and moves continuously.
- **Smoothing on and rate changed while running:** the smoother keeps its state; no jump.
- **`steps` changed while running:** the output is taken from the new count at the current phase; it stays inside the window, but one step of it can be different from the one before.
- **Non-integer step count sent:** rounded to the nearest integer within range.
- **Seed changes mid-run with jitter on:** the next cycle uses the new seed; no click.
- **Two copies in one patch:** neither shares state or names with the other.
- **Patch loaded with no draw clock yet:** the first output is the start-phase value, not 0 or NaN.

---

## Open questions (Matt's to answer; none block P1 stories 1-4)

1. **Field output in or out?** Should the multi-value ("field") output be part of `f_lfo` (a mode or extra outlets) or a module of its own? Out of v1 either way.
2. **Output range.** Do modulation consumers in this library expect 0-1 or -1..1? Decides whether v1 needs a bipolar option, or whether depth and offset cover it.
3. **Beat source.** What is the tempo/clock source for sync in this library (the global `vs_ntime`, the host transport, or a value sent in)? Not checked this session.
4. **`trig_res`.** Should a restart also follow the family's global trigger-reset, or only the module's own restart message?
5. **Enable.** When disabled, should the output hold, go to the offset, or go to 0? Spec recommends hold (see Edge Cases).
6. **One-shot generator.** An `f_lfo` mode, a separate small module, or later? (Carried from the ideas note.)
7. **Build route.** Built from a `definition.py` through `build_patcher.py`, or a hand-built utility like `f_util_vary` (`out_of_scope` in `tests/build/drift_baseline.json`)? A plan-phase decision, but it affects how the display is specified.
8. **Smoothing and steps (from Matt, 2026-11-23).** Story 11 now reads "round and shape the steps" as the slew stage (separate rise and fall times, in milliseconds, on any shape). Three details to confirm: (a) the `steps` range (spec proposes 1 to 64); (b) should the times be one pair for the whole module, as written, or also a curve for the glide's profile? (c) is "shape" met by separate rise and fall, or did you want a profile choice (linear, ease-in-out) as well?
