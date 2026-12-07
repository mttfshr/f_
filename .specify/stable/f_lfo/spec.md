# Feature Specification: f_lfo

**Created**: 2026-11-23
**Status**: Built (engine check passes offline); evolved live 2026-11-23/24, see "Current state and how it got here" below. Not yet through preflight Part 2.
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


## Current state and how it got here (read this first; updated 2026-11-24)

The stories, requirements and assumptions below keep their original text where Matt's live looks changed the design. **This section is the current design; where an older line disagrees, this section and the dated assumptions A5 to A13 win.** Who observed what: the design changes are Matt's, asked live in the session; the numbers marked "Claude's choice" in the assumptions are Claude's defaults; the engine check passed offline (Claude, Matt's go, 2026-11-24; `tests/logs/20261124-085013-offline.log`).

**Now (engine messages)**: `enable`, `bypass`, `waveform 0-4` (Sine, Triangle, Pulse, Wobble, Drunk), `freq` (Hz) with `freq_range 0|1` (a compact range menu on the panel, the library's `range_tiers` form, tiers 1.0 and 10.0), `pw` (percent; acts on Sine, Triangle, Pulse), `steps 0-64`, `cycles 1-64`, `phase`, `depth`, `offset`, `curve`, `shape`, `ripple`, `ripple_rate`, `bipolar`, `restart`, `refresh`. **Pipeline**: phase and `cycles` -> shape (0..1) in `steps` plateaus with rounded moves -> `curve` -> `shape` bend -> `ripple` (own Hz clock, drawn on the display) -> window `offset + depth*(v-0.5)` clamped -> `bipolar`. **Outputs**: float (outlet 1) and a 1x1 float32 texture (outlet 0). **Panel**: waveform menu, bypass pill, freq / depth / offset dials (labels above, range menu right of Freq), a waveform display, row 2 Phase, PW/Skew, Steps, Cycles, Output; row 3 Curve, Shape, Ripple, Ripple Hz, Restart. All labels capitalized, 9.5 pt.

**Removed along the way**: Triangle, Sawtooth and Ramp as separate shapes; Sample and hold; Stepped as a shape; rise/fall smoothing; jitter and seed (stories 9 and 11); note values, `rate_mode` and BPM (Hz only, the Vsynth convention).

| Date | Change | Decided by | Where |
|---|---|---|---|
| 2026-11-23 | Spec written; Hz rate with a 0-1 / 0-10 range; output 0..1 with `bipolar`; `pw` a percent; Patterns menu; drift baseline pre-approved | Matt | Clarifications, A1-A4 |
| 2026-11-23 | The range select became a menu on the panel, not a toggle; `cycles` added | Matt | tasks.md |
| 2026-11-23 | Triangle / Sawtooth / Ramp removed (skewed triangle covers them); `pw` also on Sine and Pulse; `phase` shifts the display | Matt | A5, A6 |
| 2026-11-23 | Menu Sine, Triangle, Pulse, Wobble, Drunk; S&H dropped; Wobble and Drunk added | Matt | A7 |
| 2026-11-23 | Smoothing, jitter and seed removed | Matt | A8 |
| 2026-11-23 | Wobble and Drunk time themselves irregularly | Matt | A9 |
| 2026-11-23/24 | `steps` works on every shape; Stepped removed; then a stepped sine keeps its curve; then flat plateaus with rounded moves between them | Matt (live, several rounds) | A10 |
| 2026-11-24 | Freq range menu moved to the library's `range_tiers` form (compact menu, tiers 1.0 / 10.0) beside the Freq label | Matt | tasks.md |
| 2026-11-24 | Note values and BPM removed; Hz only | Matt | A11 |
| 2026-11-24 | All param labels capitalized, 9.5 pt minimum | Matt | tasks.md |
| 2026-11-24 | `shape` (named gravity at first) and `ripple` added; ripple drawn on the display; ripple and freq are additive clocks, a whole-number ratio repeats each cycle (noted in the helpfile) | Matt | A12, A13 |

**Still open** (see `.specify/gates.md` and tasks.md): Matt's live looks (outlets against `vs_lfo`, preset recall, two copies, restart, redraw cost with ripple on); the ms cost (T053); preflight Part 2; whether the engine keeps its own `freq_range` clamp (Matt kept the range select; the clamp stays).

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
3. **Given** the module was saved at some settings in a preset, **When** that preset is recalled, **Then** shape, rate and shaping settings come back (the settings are saved with presets, as `f_util_vary`'s are; an unembedded module does not keep them across a plain save and reopen).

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
1. **Given** the defaults (depth 1, offset 0.5), **When** a shape runs, **Then** the output matches `vs_lfo`'s 0-1 range.
   - **Given** `bipolar` on with the same settings, **Then** the output is the same stream rescaled to -1..1, on both outlets.
2. **Given** depth and offset that would exceed the output range, **When** the shape runs, **Then** the output is clamped (not wrapped) to the range.
3. **Given** the phase is changed while running, **When** the new value is applied, **Then** the output moves to the new phase without a restart.

---

### User Story 4 - More shapes (Priority: P1) -- AMENDED: the shapes are now Sine, Triangle, Pulse, Wobble, Drunk (A5, A7, A10)

The shape menu has Sine, Triangle, Pulse, Stepped, Wobble and Drunk (a Triangle whose `pw` skews it, replacing `vs_lfo`'s Triangle, Sawtooth and Ramp) (`vs_lfo`'s Triangle, Sawtooth and Ramp were removed by Matt, 2026-11-23, since the skewed triangle gives them through `pw`; see A5). The skewed triangle's (the pulse-width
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
4. **Given** the pulse-width control (`pw`, a percent), **When** the shape is pulse, the skewed triangle or the sine, **Then** it acts on that shape (on the sine as a skew: its rise takes `pw` percent of the cycle and its fall the rest, 50 being the plain sine); on the other shapes, including Triangle as in `vs_lfo`, it is inert (or hidden). (Sine added by Matt, 2026-11-23.)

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

### User Story 7 - Rate in Hz, with note values from a tempo you send (Priority: P2) -- note values and BPM WITHDRAWN 2026-11-24 (A11); Hz only

The rate is a frequency in Hz that the user sets. As a convenience the user can instead pick a
note value (with dotted and triplet) and send a BPM; the module turns them into Hz. It never
reads a global or host clock.

**Why this priority**: Rhythmic rates are the main reason to want sync; not needed for the stream.

**Independent Test**: Send 120 BPM and pick 1/4: the period is 0.5 s. Switch back to Hz: the rate is the Hz value.

**Verify**: test: `tests/modules/f_lfo/` -> frequency for a table of BPM, note value, dotted, triplet equals `(BPM / 60) / beats`; manual: Max, a `bpm` message changes the rate

**Acceptance Scenarios**:
1. **Given** note-value mode at 1/4 and a BPM of 120, **When** it runs, **Then** the period is 0.5 s.
2. **Given** a new BPM arrives while running, **When** it is applied, **Then** the period follows without a jump in phase.
3. **Given** Hz mode, **When** a BPM arrives, **Then** the rate does not change.
4. **Given** note-value mode and no BPM has been sent, **When** it runs, **Then** it uses the default BPM (120, a spec default that can change).

---

### User Story 8 - Restart on a trigger (Priority: P2)

A message or bang on an inlet restarts the cycle at the set phase.

**Why this priority**: Makes the LFO usable for rhythmic, repeatable motion.

**Independent Test**: Send a restart mid-cycle; the next sample is at the start phase.

**Verify**: test: `tests/modules/f_lfo/` -> the sample after a restart equals the start-phase value; manual: Max

**Acceptance Scenarios**:
1. **Given** a running LFO, **When** a restart arrives, **Then** the stream returns to its start phase at once.
2. **Given** the global trigger-reset (`trig_res`) used by the Vsynth family, **When** it fires, **Then** the module ignores it; only its own restart message restarts the cycle (assumption A1).

---

### User Story 9 - Jitter (Priority: P3) -- WITHDRAWN 2026-11-23 (A8)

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
1. **Given** a `waveform` index, **When** it is sent, **Then** the menu entry with that index is chosen. (Superseded 2026-11-23, A5: the indices no longer match `vs_lfo`'s; a swapped-in patch renumbers `waveform`.)
2. **Given** `freq_range` x1 or x10, **When** it is sent, **Then** the rate range follows (0-1 and 0-10 Hz as `vs_lfo` does today, per the patcher).

### User Story 11 - Smooth the output with separate rise and fall times (Priority: P2) -- WITHDRAWN 2026-11-23 (A8)

A user sets a rise time and a fall time that smooth the shape after it is made, on any shape.
On the stepped shape this rounds the corners of the steps; on a square it gives a trapezoid;
on the S&H shape it gives drift. Hard edges at 0, glide at longer times.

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
- **FR-004**: It MUST offer Sine, Triangle (skewable by `pw`), Pulse, Stepped, Wobble and Drunk, in that order (index 0-5). (Was: the six `vs_lfo` shapes in `vs_lfo`'s order plus two; changed by Matt 2026-11-23, A5.)
- **FR-015**: The stepped shape MUST have a `steps` control (integer, 1 to 64) that changes the number of levels per cycle.
- **FR-016** (WITHDRAWN 2026-11-23, A8): The module MUST have a smoothing stage after the shape and curve, with one rise time and one fall time for the whole module, in milliseconds, 0 meaning off, each from 0 up to a few seconds (upper limit to be set in the plan), applying to every shape (P2). It has no glide-profile choice in v1.
- **FR-005**: It MUST offer depth, offset and phase; the window is computed in 0..1 and clamped there.
- **FR-017**: It MUST offer a `bipolar` toggle. Off (default): both outlets carry the 0..1 value. On: both outlets carry `2v - 1` (-1..1), where `v` is the 0..1 value after depth, offset and clamping, so depth and offset mean the same thing in both modes. The texture and the float outlet always carry the same value (FR-002).
- **FR-006**: It MUST offer a response `curve` that leaves the window's endpoints unchanged.
- **FR-007**: The rate MUST be set in Hz. It MUST also offer note values (dotted and triplet) converted to Hz from a BPM the user sends in (default 120). It MUST NOT read a global or host clock.
- **FR-008**: It MUST accept a restart message.
- **FR-009** (WITHDRAWN 2026-11-23, A8): It MUST offer jitter with a seed (P3).
- **FR-010**: It MUST accept `vs_lfo`'s messages: `enable`, `waveform`, `freq`, `pw`, `freq_range`, with `vs_lfo`'s argument meanings; in particular `pw` is a percent, 0 to 100, default 50.
- **FR-011**: All settings MUST be saved with presets (the library's pattern for unembedded modules: a plain `pattr` per setting, stored by the host `pattrstorage`).
- **FR-012**: It MUST show a waveform display with a position marker (P2).
- **FR-013**: It MUST be registered the way every new patcher is: the `f_modules` menu, the README Patches row, an `unbuilt` `demo_f_lfo` stub row in the README Demos table, a reference doc in `docs/f-reference/` and a helpfile (per `CLAUDE.md`).
- **FR-018**: The plan MUST start by checking whether `build_patcher.py` can express this module; the build route follows from that result (`definition.py` if yes, hand-built with Matt's OK for a baseline entry if no).
- **FR-014**: Bypass and enable MUST follow the library convention for control modules; a disabled module holds its last output (assumption A2).

### Non-Functional Requirements

- **NF-001**: The scalar path MUST run no per-frame GPU work beyond making the 1x1 texture from the number.
- **NF-002**: Phase MUST NOT drift audibly or visibly over an hour (target: under 0.001 cycle, measured on the math mirror).
- **NF-003**: Output MUST be full float precision (the 8-bit noise path in `vs_lfo`'s S&H shape is not carried over).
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
- **BPM of 0 or negative:** ignored; the last valid BPM stays.
- **Depth 0:** the output is the offset, constant (in bipolar mode, `2*offset - 1`).
- **Bipolar on, consumer reading uni:** a consumer that reads the texture as 0..1 will clip or misread negatives; the helpfile says to turn bipolar on only for consumers or scalars that expect -1..1.
- **Bipolar on, 8-bit consumer path:** negative values need float32; the texture outlet is float32, so it holds.
- **Window beyond range:** clamped, not wrapped.
- **Disabled and re-enabled:** the output holds its last value while disabled and resumes from where it stopped, not from phase 0; a restart message is the way back to phase 0 (assumption A2).
- **Stepped with 1 step:** a constant; with a very high count, close to the underlying shape.
- **Smoothing time longer than a step or half a cycle:** the output never reaches the level and its swing shrinks; this is expected, and the display shows it.
- **Smoothing with the S&H shape:** the smoothed output stays inside the window and moves continuously.
- **Smoothing on and rate changed while running:** the smoother keeps its state; no jump.
- **`steps` changed while running:** the output is taken from the new count at the current phase; it stays inside the window, but one step of it can be different from the one before.
- **Non-integer step count sent:** rounded to the nearest integer within range.
- **Seed changes mid-run with jitter on:** the next cycle uses the new seed; no click.
- **Two copies in one patch:** neither shares state or names with the other.
- **Patch loaded with no draw clock yet:** the first output is the start-phase value, not 0 or NaN.

---

## Clarifications

### Session 2026-11-23

- Q: Output range: 0..1 only, or bipolar? -> A: B. 0..1 by default, plus a `bipolar` toggle that makes both outlets -1..1 (Matt chose it over 0..1-only, which matched the existing consumers' uni/bi switch, e.g. `lmode` in `f_wave_field`). Rescale is applied last, so depth and offset are unchanged in meaning.
- Q: Where does tempo-synced rate get its beat? -> A: Not from a clock. Rate is set in Hz (the global clock does not help here); note values are kept as a convenience converted to Hz from a BPM the user sends in (B, recommended). No dependency on `vs_ntime`, `vs_sync_time` or the host transport.
- Q: `steps` range and smoothing details? -> A: yes (recommended): `steps` 1 to 64; one rise time and one fall time for the whole module (0 to a few seconds); no glide-profile choice in v1.
- Q: Build route? -> A: C. Try `definition.py` through `build_patcher.py` first; if the builder cannot express a CPU-engine module with a display, fall back to a hand-built utility (like `f_util_vary`) and say so in the plan. The first plan task is that check. A fallback adds the module to `tests/build/drift_baseline.json`, which is meant to shrink, so it needs Matt's OK at that point.
- Q: Multi-value (field) output and one-shot generator: in `f_lfo` v1, with reserved hooks? -> A: yes, defer both; no reserved outlets or mode slots. Each is a later decision (a module of its own or a mode, when its design is settled).

---
- Q: After Phase 0 (`.specify/stable/f_lfo/tasks.md`): should `pw` take percent like `vs_lfo`? Should persistence be "with presets"? Should story 4's `pw` line apply to pulse and the skewed triangle only? -> A: yes to all three (Matt, 2026-11-23). `pw` is 0 to 100, default 50 (FR-010); persistence is with presets (story 1 scenario 3, FR-011); `pw` acts on pulse and the skewed triangle only (story 4 scenario 4).

---

- Q (Matt, 2026-11-23, after Phase 6): should the skew work on the sine too? -> A: yes. `pw` skews the sine so that its rise takes `pw` percent of the cycle (first built as a phase warp of the sine's first half, which Matt said did not look right, 2026-11-23; replaced); pulse already takes `pw` as its duty. He also suggested Triangle, Sawtooth and Ramp could go, since the skewed triangle covers them; not decided (it conflicts with the `vs_lfo` index compatibility, story 10).

---

## Assumptions (defaults taken without asking; change freely)

- **A1. `trig_res`:** the module ignores the family's global trigger-reset; only its own restart message restarts it. (The `vs_lfo` patcher shows no reader of `trig_res`; `vs_wfg_3` sends it on load. Inferred from reading, not run.)
- **A2. Enable:** a disabled module holds its last output value and resumes from there.
- **A3. Offset is the window's center (spec correction, 2026-11-23, by Claude).** The window is `offset + depth * (shape - 0.5)`, with `offset` defaulting to 0.5. The first draft said depth 1 and offset 0 matches `vs_lfo`, which contradicted story 3's own test (depth 0.25, offset 0.5 gives 0.375 to 0.625). The test was the intent. A shape runs 0 to 1 before the window.
- **A4. The sixth shape is S&H** (sample and hold of random values), per `vs_lfo`'s menu (Sine, Triangle, Sawtooth, Ramp, Pulse, S&H), not "random" or "empty" as the first draft called it.
- **A5. Triangle, Sawtooth and Ramp are removed (Matt, 2026-11-23).** The skewed triangle at `pw` 100 is the Sawtooth, at 0 the Ramp, at 50 a Triangle that starts a quarter cycle off `vs_lfo`'s (`phase` 0.25 matches it). Consequence: `waveform` indices are 0 Sine, 1 Pulse, 2 S&H, 3 Skewed triangle, 4 Stepped, so they no longer match `vs_lfo`'s, and story 10's index promise is withdrawn for `waveform`; the other four messages keep their meaning.
- **A6. `phase` shifts the display (Matt, 2026-11-23).** The displayed curve is shifted left or right by `phase`; the marker is the position in the period and sits on the curve.
- **A7. Menu reordered, S&H dropped, Wobble and Drunk added (Matt, 2026-11-23).** The menu is 0 Sine, 1 Triangle, 2 Pulse, 3 Stepped, 4 Wobble, 5 Drunk. S&H is removed (Matt: "Drop it"). Wobble: random points in 0..1, one per shape cycle, glided between with a cosine (Matt chose "smooth random"). Drunk: the same glide over a bounded random walk (my reading of "drunk walk": a step of up to 0.35 of the range, reflected at the ends). Both use the module's seeded stream, so `seed` and `restart` repeat them; `pw` does nothing on them.
- **A8. Rise / fall smoothing, jitter and seed are removed (Matt, 2026-11-23).** Story 9 (jitter and seed), story 11 (smoothing), FR-009 and FR-016 are withdrawn; the engine has no `rise`, `fall`, `jitter` or `seed`. The Wobble and Drunk stream is seeded from the clock at load, so each instance differs and `restart` does not repeat it. Story 8's restart still resets the phase.
- **A9. Wobble and Drunk time themselves irregularly (Matt, 2026-11-23: "a little more irregular if the cycles param varied too").** Each segment between points is 0.5 to 1.5 times the nominal length (1 / (`freq` x `cycles`)), drawn per segment; the factor range is my choice (Matt gave none, and there is no control for it). `phase` and `pw` do nothing on them.
- **A10. `steps` works on every shape; Stepped is removed as a shape (Matt, 2026-11-23: "shouldn't I be able to have step for any sine, tri or pulse shape?", then "Remove Stepped" and "Yes, every shape").** The menu is 0 Sine, 1 Triangle, 2 Pulse, 3 Wobble, 4 Drunk. `steps` runs 0-64: 0 is off (the default); n cuts the cycle into n equal slots with a flat plateau at the shape's value at each slot start and a rounded (cosine) move between plateaus, before `curve`. History: it first cut the shape into levels by height (Matt: stepped only seemed to step up), then held it over time slots with vertical jumps (Matt: "a stepped sine wave should preserve curves", then "no what I mean is a stepped sine should be rounded where it's not plateaued"). The rounded share (half a slot) is my choice; there is no control for it. Stepped had first been an up-only staircase, which Matt found stepped only up; it was then made the Triangle in levels; now it is just Triangle plus `steps`. A7's indices for Wobble and Drunk move to 3 and 4.

## Open questions

None. Outstanding items below the question limit are plan-phase work: the upper limit for the rise and fall times (FR-016), the builder check (FR-018), and the display's drawing details.

- **A11 (2026-11-24, Matt)**: note values and BPM are removed; the rate is Hz only (the Vsynth convention). `rate_mode`, `note` and `bpm` are gone from the engine and the panel; earlier mentions of note rates in this file and in tasks.md describe what was built before then.

- **A12 (2026-11-24, built same day after Matt's go; sine ripple, quarter-range amount and free-running Hz clock as proposed (his answer: "sine is fine, go build it"); behavior from Matt: "gravity pulls values toward the extremes, ripple adds a small fast (or slow) wobble", every shape, both outputs; the names are Matt's, the numbers below are Claude's choices, designed from that description and not from any other device)**:
  - Pipeline becomes: phase and `cycles` -> shape (0..1) in `steps` plateaus -> `curve` -> **`gravity`** -> **`ripple`** -> window `offset + depth*(v-0.5)` clamped 0..1 -> `bipolar`. Both outputs and the marker use the full chain.
  - `gravity` -1..1, default 0 (off). On the 0..1 value `x = 2v-1`: `v' = 0.5 + 0.5*sign(x)*|x|^(4^-gravity)`. Positive pushes values toward 0 and 1 (a sine turns squarish, ends fixed, middle crossing unchanged); negative pulls them toward the middle (flattens). Same 4^ scale as `curve`, which bends asymmetrically; gravity bends symmetrically about 0.5.
  - `ripple` 0..1, default 0 (off): amount; adds `0.25*ripple*sin(2*pi*rp)` to the value before the window and clamps to 0..1 (so 1 is a swing of up to a quarter of the range each way). `ripple_rate` 0.05..20 Hz, default 4: a free-running phase `rp` advanced by `dt`, independent of the LFO's period; `restart` also zeroes `rp`. Hz only, as the rest of the panel.
  - Display: shows shape, steps, curve and gravity as one period; **ripple is not drawn** (it runs on its own clock, so it has no fixed place in one period). The marker dot is the real output, so it wiggles when ripple is on.
  - Panel: two more controls (Gravity dial or numbox, Ripple and Ripple Rate numboxes); the panel has room in row 3 beside Curve and Restart. Labels capitalized, 9.5 pt.
  - Open for Matt: ripple shape (sine assumed), amount scale (quarter range assumed), whether ripple rate should instead be locked to the LFO period (then the display could draw it).
- **A13 (2026-11-24, Matt live)**: the control called `gravity` in A12 is renamed `shape` (same behavior: a symmetric bend toward the extremes or the middle; Matt expected Slink's idea of pulling the whole waveform up or down, which is not this, and wanted to keep this under another name; the window's `offset` already moves the whole waveform). Ripple is now drawn in the display: the curve shows the next period from the marker, redrawn every tick while ripple > 0, so the marker sits on it (A12's 'ripple is not drawn' is withdrawn).
- **A14 (2026-11-24, Matt live)**: ripple is added before the window and no longer clamped to 0..1 there (A12 clamped it, which cut the ripple's peaks at the edges and left them cut after depth and offset changed). Depth and offset now scale the whole ripple; the window's final clamp is the only one. `(sin 0.25 * ripple)` can take the pre-window value to -0.25..1.25.
