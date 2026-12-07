# Implementation Plan: f_lfo

_Date: 2026-11-23_
_Spec: `.specify/stable/f_lfo/spec.md` (clarified 2026-11-23; read A1-A4 there first)_
_Design record: `ideas/vsynth_lfo_expansion.md`. Companion: `.specify/f_util_scalar/spec.md`._
_Written offline by Claude. Nothing here was run in Max. Items marked (inferred) are worked out from reading, not observed._

---

## Current design (2026-11-24; supersedes the Summary diagram, Interface, Data Model, Parameters, ADR-4 and ADR-6 below where they differ)

The plan below was written 2026-11-23 before Matt's live looks. Its architecture (ADR-1, 2, 3, 5, 7: a `js` engine, a sampled display curve, measured time, a texture from the number, a hand-built patcher) still holds. The content changed; the spec's "Current state and how it got here" has the dated list.

```
tick -> dt (clamped 250 ms) -> phase (acc * cycles + phase)
  -> shape (Sine, Triangle, Pulse; Wobble and Drunk time themselves) in `steps` plateaus with rounded moves
  -> curve (v ^ (4 ^ curve)) -> shape bend (x = 2v-1, |x| ^ (4 ^ -shape)) -> ripple (+ 0.25 * ripple * sin(2 pi rp))
  -> window (offset + depth * (v - 0.5), clamped) -> bipolar -> outlet 1 float, 1x1 float32 texture on outlet 0
display: `curve` (128 floats; ripple drawn from the marker, redrawn each tick while ripple > 0), `marker`, `range`, `active`
```

State is now `acc` (period phase), `rp` (ripple clock), the Wobble/Drunk glide (`wa`, `wb`, `segPos`, `segLen`) and the settings; there is no `y`, `held`, jitter `cycle_len` or `bpm`. The prng is seeded from the clock at load for Wobble and Drunk only. Parameters: `waveform 0-4`, `freq` 0-1 or 0-10 Hz (`freq_range`), `pw`, `steps 0-64`, `cycles 1-64`, `phase`, `depth`, `offset`, `curve`, `shape -1..1`, `ripple 0-1`, `ripple_rate 0.05-20 Hz`, `bipolar`, `restart`. Rate is Hz only. ADR-4 changes: Stepped, S&H, smoothing and jitter are gone; `steps` is the rounded-plateau form (A10); `shape` and `ripple` are new stages (A12, A13). ADR-6 (note values and BPM) is **withdrawn** (A11).
Bench: the module bench (`tests/modules/f_lfo/bench_lfo_module.py`) covers static values on both outlets, a running sine, and bypass; its first waveform setting was stale after the menu reorder and was corrected 2026-11-24.

## Summary

`f_lfo` is a **CPU-side engine** (a Max `js` object) that turns a few settings into one float
per draw tick, plus a thin patcher around it: a float outlet, a 1x1 float32 texture outlet
made from that same number, the dials, and a `jsui` that draws the waveform and a position
marker. There is no pix codebox: the module has no picture to process. The shape math lives in
one place (the engine); the display is drawn from a curve the engine samples, so nothing is
written twice.

```
tick (r draw, gated by enable) -> dt -> phase (+ jitter, restart)
  -> shape (9) -> curve -> smoothing (rise/fall) -> window (depth, offset, clamp) -> bipolar
  -> outlet 1: float
  -> 1x1 float32 matrix -> texture -> outlet 0: texture
display: engine sends `curve <N floats>` on a setting change, `marker <phase>` each tick
```

Outlet order is texture first, data second, matching `vs_lfo` (its outlets are labeled
`Texture Out` then `Data Out`, left to right by position in the patcher; the exact index is
inferred and is task T002).

## Technical Context

**Environment:** Max 9, Vsynth, `js` (engine) and `jsui` (display), `jit.matrix` and
`jit.gl.texture` for the texture outlet.
**Engine language:** JavaScript for Max's `js` object, one file in `package/javascript/`.
**Precedent:** `f_util_vary` (a CPU engine in `package/javascript/f_util_vary.js`, a hand-built
patcher built by a script in `src/f_util_vary/`, an offline Node check in
`tests/modules/f_util_vary/`). Same pattern here.
**Verification route:** tier 1 only for the math (Node, no Max). The texture outlet needs the
module contract bench; the display and the feel need Matt live.
**Platform:** Max 9 on Mac, same as the rest of the library.

## Constitution Check

- ⚠️ **Codebox-first.** The constitution says image logic lives in pix codeboxes. This module
  has no image logic, and a control utility with a `js` engine already ships (`f_util_vary`).
  Recorded as a decision (ADR-1), not hidden. (judged)
- ✅ **Vsynth compatibility.** Texture outlet is 1x1 float32 like `vs_lfo`'s, so it drops into
  any modulation inlet. Accepts `vs_lfo`'s five messages. (judged; contract bench for the texture)
- ✅ **One bpatcher, one concern.** Slew-like smoothing is inside because the spec asks for it
  on the LFO's own shape; the general scalar conditioner stays `f_util_envelope`. (judged)
- ✅ **Specs before building; tasks.md is the anchor.** Spec is clarified; `tasks.md` comes next. (judged)
- ✅ **Numbers before eyes.** Every shape, the window, curve, smoothing, rate, jitter and
  note-value math is tested offline before Matt looks. (mechanical: `tests/modules/f_lfo/`, to be written)
- ✅ **Drift ratchet.** If hand-built, the module needs a baseline entry, which Matt approves
  first (ADR-7; approved in advance). (mechanical: `tests/build/test_drift.py`)

## Project Structure

```
package/javascript/
├── f_lfo.js                      # engine: settings in, float + curve + marker out (US1-4, 6-11)
└── f_lfo_display.js              # jsui: draws the curve and a marker (US5)
package/patchers/
└── f_lfo.maxpat                  # patcher: engine, outlets, texture stage, dials, display
src/f_lfo/
└── definition.py | build_lfo_patcher.py   # per ADR-7: whichever route the builder check allows
tests/modules/f_lfo/
├── lfo_engine_check.js           # offline check under a Max-js shim, as for f_util_vary
└── test_lfo_engine.py            # runs the check under Node (tests/run.sh -q ...)
tests/contracts/                  # contract bench entry for the texture outlet (T-block 2)
docs/f-reference/f_lfo.md         # reference doc (FR-013)
package/help/f_lfo.maxhelp        # helpfile (FR-013; use the f-helpfile skill)
```

Registration (FR-013), per `CLAUDE.md`: `src/f_modules/menu.py` then
`build/py.sh build/generate_menu.py`; README Patches row (description 110 characters or fewer)
then `build/py.sh build/generate_launch.py`; an `unbuilt` `demo_f_lfo` stub row in the README
Demos table in the same change.

**Structure decision:** the engine is one file so the math is in one place; the display holds
no math. The patcher is wiring, dials and the texture stage only.

## Interface (from the spec; names are the plan's)

Messages in (inlet 0): `enable`, `waveform`, `freq`, `pw`, `freq_range` (the `vs_lfo` five,
FR-010), plus `depth`, `offset`, `phase`, `bipolar`, `curve`, `steps`, `rise`, `fall`, `rate_mode`
(`hz` or `note`), `note`, `bpm`, `restart`, `jitter`, `seed`.
Outlets: 0 texture (1x1 float32), 1 float. A third outlet to the display is internal.

## Data Model (engine state)

| Name | Type | Notes |
|---|---|---|
| `phase` | double, 0 to 1 | accumulates `dt * freq`; wrapped; the one clock |
| `last_t` | ms timestamp | for `dt`; `dt` clamped (ADR-3) |
| `y` | float | smoothing state (0 to 1 shape domain) |
| `held` | float | the S&H value for the current cycle |
| `prng` | 32-bit state | seeded; one stream per module; drives S&H and jitter |
| `cycle_len` | float | current cycle's period scale (1 with no jitter) |
| `bpm` | float, default 120 | last valid value; ignored if 0 or less |
| settings | numbers | the parameter table below |

State is per instance; nothing global, so two copies do not interact.

### Parameters

| Param | Range | Default | Notes |
|---|---|---|---|
| `waveform` | 0-4 | 0 | Sine, Triangle, Pulse, Wobble, Drunk (changed 2026-11-23, spec A5, A7, A10: `vs_lfo`'s Triangle, Sawtooth, Ramp and S&H were removed, Stepped became `steps`; the indices no longer match `vs_lfo`'s) |
| `freq` | 0-1 or 0-10 Hz | 1 | `freq_range` x1 / x10 as `vs_lfo` (inferred from its `scale 0. 1. 0. 10.`) |
| `pw` | 0-100 (percent) | 50 | pulse width as in `vs_lfo` (the message takes a percent); skew for the skewed triangle; unused on the other shapes, including Triangle |
| `depth` | 0-1 | 1 | window height |
| `offset` | 0-1 | 0.5 | window center (spec A3) |
| `phase` | 0-1 | 0 | start offset in cycles |
| `curve` | -1 to 1 | 0 | ADR-4 |
| `steps` | 0-64 int | 0 | cuts any shape into levels; 0 off (spec A10) |
| `bipolar` | off/on | off | FR-017 |
| `rate_mode` | hz / note | hz | |
| `note` | list | 1/4 | ADR-6 |
| `bpm` | > 0 | 120 | sent in; never read from a clock |

## Architecture Decisions

### ADR-1: a `js` engine, not a codebox, `gen~`, or Max objects

**Context:** the spec wants the value on the CPU, state across frames (smoothing, S&H, jitter,
restart), and a display of the same math.
**Decision:** one `js` object holds all of it.
**Rationale:** `f_util_vary` already ships this way; shapes, a seeded random stream and
one-pole smoothing are easy to write and to test in Node; the spec's math-mirror requirement
(NF-005) is met without Max.
**Alternatives:** a pix codebox (rejected: GPU, no state, needs a read-back, which the spec
forbids, FR-001); `gen~` (rejected: audio-rate world, no audio need, needs `snapshot~` to get
numbers out); a chain of native Max objects (rejected: nine shapes, jitter and smoothing in
objects is unreadable and untestable offline).
**Consequences:** a hand-built or partly built patcher (ADR-7), and a `⚠` against the
constitution's codebox-first line (accepted, as for `f_util_vary`).

### ADR-2: the engine owns the math; the display draws a sampled curve

**Decision:** on any shape-relevant setting change the engine computes the 0..1 shape (after
curve, window and bipolar, but before smoothing) at N points over one cycle and sends
`curve <N floats>` to the `jsui`; each tick it sends `marker <phase>`.
**Rationale:** one implementation, so the drawing cannot disagree with the output.
**Alternatives:** the `jsui` includes the same shape code (rejected: needs a shared-file
mechanism that is not verified in Max's `js`, and two readers to keep in step).
**Consequences:** the display shows the shape, not the smoothed trace, unless a later pass
adds a trace; the marker moves on the unsmoothed phase. Smoothing is shown by a second faint
trace if cheap (a plan-phase optional, not a requirement).

### ADR-3: time is measured; phase accumulates

**Decision:** each `r draw` tick computes `dt` from the wall clock, clamps it (to 250 ms) so a
stall does not make a jump, and adds `dt * freq * (1 / cycle_len)` to the phase. Phase is a
double wrapped into 0..1. No frame counting.
**Rationale:** FR-003 (frame-rate independence) and NF-002 (no drift over an hour). Spec story 7
scenario 2 (BPM change without a phase jump) follows because only the added increment changes.
**Alternatives:** read `vs_ntime` (rejected by Matt, 2026-11-23: the global clock does not help).
**Consequences:** the engine cannot be bit-exact across runs (the clock is real); the Node
check drives it with a fake clock.

### ADR-4: pipeline order and definitions

**Decision:** phase, then shape (0 to 1), then `curve`, then smoothing, then the window
(`offset + depth * (v - 0.5)`, clamped to 0..1), then `bipolar` (`2v - 1`).
- **curve:** `y = v ^ (4 ^ curve)`, so 0 is the identity and 0 and 1 stay fixed (spec story 6).
- **Skewed triangle:** rises over `pw / 100` of the cycle and falls over the rest; `pw` 50 is symmetric.
- **Sine** starts at 0.5 and falls first (`0.5 - 0.5 * sin(2*pi*p)`, as `vs_lfo`; tasks.md Phase 0 notes).
- **Stepped:** the ramp quantized to `steps` levels `k / (steps - 1)`; `steps` 1 gives 0.5.
- **S&H:** a seeded random value held for each cycle (`held` redrawn when the phase wraps).
- **Smoothing:** two one-pole filters, `a = 1 - exp(-dt / tau)`, `tau` = rise or fall by direction;
  0 means instant. On the 0..1 shape, before the window (spec story 11 scenario 5).
- **Jitter:** at each cycle start, `cycle_len = 1 + jitter * u`, `u` in -1..1 from the seeded
  stream; 0 gives an exact period (spec story 9).
- **Restart:** sets phase to the `phase` setting and redraws `held`; does not reset `y`
  (smoothing keeps its state) unless a later look says otherwise.
These are the plan's choices where the spec is silent; each has a Node test that states it.
**Consequences:** the exact formulas for the first six shapes come from `vs_lfo`'s gen files,
read in T001; the table above is not final until then.

### ADR-5: the texture comes from the number

**Decision:** the float is written into a 1x1 float32 `jit.matrix`, which becomes a
`jit.gl.texture` on outlet 0, once per tick. The exact object chain follows `vs_lfo`'s own
output wiring, read in T002.
**Rationale:** the texture is a derived copy, never the source (the reverse of `vs_lfo`).
**Consequences:** the texture is at most one frame behind the float (spec FR-002). If a
`jit.gl.texture` needs a render context to hold a matrix, that is the one thing the contract
bench must prove (T021).

### ADR-6: note values and BPM -- WITHDRAWN 2026-11-24 (spec A11; Hz only)

**Decision:** the note list is 1/32, 1/16, 1/8, 1/4, 1/2, 1 bar, 2 bars, 4 bars, 8 bars, each
with a dotted (x1.5 length) and triplet (x2/3 length) variant. `freq = (bpm / 60) / beats`,
where a quarter note is one beat and a bar is four. A new BPM changes only the increment (ADR-3).
**Rationale:** spec story 7; the list is the plan's own, not copied from another device.
**Consequences:** the table in the Node check is the oracle for the conversion.

### ADR-7: build route (spec FR-018)

**Decision:** the first task is to find out whether `build_patcher.py` can express this module.
**Preliminary finding (inferred from reading `build/spec.md`, not tried):** the builder's three
archetypes (source, processor, dual) all produce a texture-in `routepass`, a `jit.gl.pix`
with a gen subpatcher, and a bypass `jsui`. `f_lfo` has no texture inlet and no pix codebox, and
needs a `js` engine and a `jsui` display, so it probably does not fit. The check still has to
write a `definition.py` and see.
**Fallback:** a hand-built patcher built by `src/f_lfo/build_lfo_patcher.py`, like `f_util_vary`.
That means a `tests/build/drift_baseline.json` entry. The file says it only shrinks; **Matt
approved that entry in advance** (2026-11-23), for this fallback only.
**Consequences:** blocks 2, 5 and 6 differ in file names, not in work.

## Verification Strategy

| Story / Block | Verify (from spec) | Mechanism | Runs |
|---|---|---|---|
| US1 stream | test: math mirror; manual: number box | `lfo_engine_check.js` (Node, fake clock): period at 30 and 60 fps, enable resume | every task |
| US2 texture | manual: mod inlet; test: contract bench | contract bench entry (1x1 float32); Matt compares with `vs_lfo` | block 2 |
| US3 window | test: depth/offset table, phase | Node check: min/max for a table, clamp, bipolar rescale | block 1 |
| US4 shapes | test: each shape over one cycle | Node check against independent formulas (references read from `vs_lfo` gens) | block 1 |
| US5 display | manual: Matt looks | live in Max; the `curve` list is also checked in Node (endpoints, length) | block 5 |
| US6 curve | test: endpoints fixed, 0 identity | Node check | block 3 |
| US7 note values | test: Hz for a BPM/note table; manual | Node check; Matt sends `bpm` in Max | block 4 |
| US8 restart | test: sample after restart | Node check | block 4 |
| US9 jitter | test: equal for equal seeds; exact at 0 | Node check | block 4 |
| US10 swap-in | test: five messages | Node check (message handler) | block 1 |
| US11 smoothing | test: 63% in set time, each direction; 0/0 identity | Node check with a fake clock | block 3 |

No tier-2 GPU bench applies (no codebox); the tier-1 skip for a mirror of the *patcher* is
recorded in T000. Cost (NF-001) is read from the patcher and, if wanted, measured by Matt;
no number is guessed.

## Dependency Blocks

### Block 0: Gates and reading (no code)
**Dependencies:** none. **Builds:** nothing; answers what the rest relies on.
**Why this block:** ADR-4 and ADR-7 rest on facts only read, not run.
**Verification checkpoint:** manual: tasks list the findings (exact first-six shape formulas;
outlet order; the texture chain; whether the builder can express the module; where a
`bpatcher` with a `js` and `jsui` has been built before).

### Block 1: Engine core
**Dependencies:** Block 0. **Builds:** `f_lfo.js` with phase, nine shapes, window, bipolar,
Hz rate, message handling (incl. the `vs_lfo` five); the Node check and its runner.
**Why this block:** every other story sits on it, and it is all testable without Max.
**Verification checkpoint:** `tests/run.sh -q tests/modules/f_lfo/test_lfo_engine.py` passes
(stories 1, 3, 4, 10).

### Block 2: Patcher shell
**Dependencies:** Block 1. **Builds:** `f_lfo.maxpat` with engine, outlets, texture stage, dials,
enable; contract bench entry.
**Why this block:** proves the float and the texture in a real Max before more is added.
**Verification checkpoint:** manual (Matt, live): the float moves, the texture drives a
modulation inlet like `vs_lfo`; the contract bench is green.

### Block 3: Shaping
**Dependencies:** Block 1 (engine); Block 2 for the dials. **Builds:** curve, smoothing,
steps controls in the engine and patcher.
**Verification checkpoint:** Node check passes (stories 6, 11); manual: Matt rounds the steps.

### Block 4: Time features
**Dependencies:** Block 1. **Builds:** note values and BPM, restart, jitter and seed.
**Verification checkpoint:** Node check passes (stories 7, 8, 9); manual: `bpm` message in Max.

### Block 5: Display
**Dependencies:** Blocks 1 and 3 (the curve it draws). **Builds:** `f_lfo_display.js` and its place in the panel.
**Verification checkpoint:** manual: Matt looks (story 5); Node check on the `curve` list.

### Block 6: Registration and docs
**Dependencies:** Blocks 2-5. **Builds:** menu, README rows, `demo_f_lfo` stub, reference doc,
helpfile, preflight (`module-preflight`), drift baseline entry if hand-built.
**Verification checkpoint:** `tests/build/test_drift.py`, `tests/build/test_launch.py`,
and the preflight checklist pass; helpfile says what the module is for.

## Implementation Phases

### Phase 0: Gates (Block 0)
- T000: record which tiers apply and why; the tier-2 GPU bench is skipped (no codebox).
- T001: read `vs_lfo_saw`, `_ramp`, `_pulse`, `_sin`, `_trig` gens and the S&H branch; write the exact reference formulas into the Node check.
- T002: read `vs_lfo`'s output wiring (outlet order, the texture chain).
- T003: the builder check (ADR-7); if it fails, hand-build and add the baseline entry (approved).

### Phase 1: Engine (Block 1)  *BLOCKS all later work*
- Files: `package/javascript/f_lfo.js`, `tests/modules/f_lfo/`.
- **Checkpoint:** Block 1.

### Phase 2: Patcher shell (Block 2)
- Files: `package/patchers/f_lfo.maxpat`, `src/f_lfo/...`, contract bench entry.
- **Checkpoint:** Block 2.

### Phase 3: Shaping (Block 3), Phase 4: Time (Block 4)
- Independent of each other once Phase 2 exists.
- **Checkpoints:** Blocks 3 and 4.

### Phase 5: Display (Block 5)
- **Checkpoint:** Block 5.

### Phase 6: Registration and docs (Block 6)
- **Checkpoint:** Block 6.

## Complexity Notes

- **Two clocks for the display and the engine?** No: the marker is sent by the engine each tick.
- **Optional, not required:** comparing the CPU shapes numerically against the `vs_lfo` gen
  output on the bench, to catch drift between the two implementations (from the ideas note).
  Not in the spec; add as a task only if Matt wants it.
- **Risks:** (1) a `jit.gl.texture` made from a matrix may need the right render context (ADR-5,
  inferred); (2) a `jsui` redrawn each tick may cost more than it looks (measure in Phase 5);
  (3) first-six shape formulas are unread until T001.

## Decided by Matt (2026-11-23)

1. **Menu category:** Patterns ("not the perfect place but good for now"; the categories stay provisional under `G-menu`).
2. **Drift baseline:** yes. If T003 shows the builder cannot express the module, a `tests/build/drift_baseline.json` entry is approved.
