# Tasks: f_lfo

**Spec**: `.specify/f_lfo/spec.md` (clarified 2026-11-23; read assumptions A1-A4)
**Plan**: `.specify/f_lfo/plan.md` (ADR-1 to ADR-7; blocks 0-6)
**Build order**: sequential by phase; within a phase, `[P]` tasks touch different files.
**Records**: say who observed what, and when (offline by Claude, or live by Matt). Nothing is
ticked on a claim that was not observed; a skipped step is written as skipped.
**Session rules** (from `CLAUDE.md`): one phase per turn; no test or bench run without Matt's go
(then one named test, always `-q`); a commit at each checkpoint; suggest a new session after a
checkpoint commit or around 25-30 tool calls.
**Matt's decisions in force** (2026-11-23): menu category Patterns; drift-baseline entry
pre-approved if the builder check fails (plan, ADR-7).

---

## Expected Source Layout

```
package/javascript/
├── f_lfo.js                      # engine (plan ADR-1)
└── f_lfo_display.js              # jsui display (US5)
package/patchers/
└── f_lfo.maxpat
src/f_lfo/
└── definition.py | build_lfo_patcher.py    # whichever T003 allows
tests/modules/f_lfo/
├── lfo_engine_check.js           # Node check under a Max-js shim (as f_util_vary)
└── test_lfo_engine.py            # runs it: tests/run.sh -q tests/modules/f_lfo/test_lfo_engine.py
tests/contracts/                  # contract bench entry for the texture outlet (T024)
docs/f-reference/f_lfo.md
package/help/f_lfo.maxhelp
README.md                         # Patches row and `demo_f_lfo` stub row in the Demos table
src/f_modules/menu.py             # Patterns category entry
```

---

## Phase 0: Gates and reading (Block 0; no code)

**Purpose**: settle the facts the plan only inferred.

- [ ] T000 Record the verification decision in this file under Phase 0 notes: tier 1 (Node check) for all math; tier 2 GPU bench skipped (no codebox), with that reason; contract bench for the texture outlet only; tier 3 live by Matt for the display and feel.
- [ ] T001 [P] Read `vs_lfo_sin`, `_trig`, `_saw`, `_ramp`, `_pulse` genjit files and the S&H branch in `vs_lfo.maxpat` (installed Vsynth package, `code/` and `patchers/`); write each shape's exact formula (phase to value, incl. how `pw` acts) into a "Reference formulas" block below. These become the oracle in `tests/modules/f_lfo/lfo_engine_check.js`.
- [ ] T002 [P] Read `vs_lfo.maxpat`'s output wiring: which outlet index is `Texture Out` and which `Data Out` (the patcher gives labels and x positions only); the object chain that makes the 1x1 texture; whether it needs a render context. Record under "Findings".
- [ ] T003 Builder check (spec FR-018, plan ADR-7): read `build/build_patcher.py` and `build/spec.md` archetype handling, then try a scratch `definition.py` for this module (build to a scratch path, never `package/`). Record whether the builder can express: no texture inlet, a `js` engine, a `jsui`, two outlets. If it cannot: route is a hand-built script `src/f_lfo/build_lfo_patcher.py`, and the baseline entry (approved by Matt) is added in T026.
- [ ] T004 [P] Read how `f_util_vary` keeps a `js` engine, a `jsui` and saved settings together (`src/f_util_vary/build_vary_patcher.py`, `package/patchers/f_util_vary.maxpat`, the persistence notes in `.specify/stable/f_util_vary/tasks.md` T004: an unembedded bpatcher loses plain values, a plain `pattr` is listed by the host `pattrstorage`). Record the pattern `f_lfo` will use for FR-011.
- [ ] T005 [P] Read Max's `js` reference for the timing call to use (`Date.now()` or equivalent in Max 9) and the `jsui` `mgraphics` usage in an existing package jsui (`package/javascript/bypass_toggle.js`, `f_util_matrix_grid.js`). Record the choices.

**Checkpoint**: findings are written down; the route (definition.py or hand-built) is decided.
**Verify**: manual: Matt reads the Findings block and agrees the route and the reference formulas.

### Phase 0 notes (fill in as done)

- Verification decision (T000): _pending_
- Reference formulas (T001): _pending_
- Findings (T002-T005): _pending_

---

## Phase 1: Engine (Block 1) 🎯 MVP part 1  (BLOCKS all later work)

**Goal**: the math, testable without Max: phase, nine shapes, window, bipolar, Hz rate, the `vs_lfo` messages.
**Independent Test** (spec stories 1, 3, 4, 10): with a fake clock, the stream has the set period, the window is exact, each shape matches its reference, the five `vs_lfo` messages set the matching state.
**Verify** (from spec): test: `tests/modules/f_lfo/` -> period, window, shape and message cases pass.

- [ ] T010 [US1] Create the check first: `tests/modules/f_lfo/lfo_engine_check.js` with a Max-js shim and a fake clock (pattern of `tests/modules/f_util_vary/vary_engine_check.js`), and the runner `tests/modules/f_lfo/test_lfo_engine.py` (pattern of `test_vary_engine.py`). Cases are written for T011-T016 and fail until the engine exists.
- [ ] T011 [US1] Engine skeleton `package/javascript/f_lfo.js`: message dispatch (`anything`), settings, the tick with the `dt` clamp to 250 ms, phase accumulation as a wrapped double (plan ADR-3), Hz rate with `freq_range` x1 / x10, `enable` holding the last value (spec A2).
- [ ] T012 [US4] Add the six `vs_lfo` shapes in `vs_lfo`'s menu order (Sine, Triangle, Sawtooth, Ramp, Pulse, S&H) using the T001 formulas; S&H draws from a seeded 32-bit PRNG held for each cycle. Tests compare one cycle of each against the T001 references.
- [ ] T013 [US4] Add the skewed triangle (`pw` is the skew; 0.5 symmetric) and the stepped shape (`steps` 1 to 64 integer, levels `k / (steps - 1)`, 1 step gives 0.5; plan ADR-4). Tests: N distinct levels per cycle, symmetric at 0.5, `steps` change without leaving the window.
- [ ] T014 [US3] Add the window `offset + depth * (v - 0.5)` clamped to 0..1, the `phase` start offset, and `bipolar` (`2v - 1` applied last; FR-017). Tests: a table of depth/offset gives the computed min and max; defaults match `vs_lfo`'s 0..1; phase moves the start; bipolar is the same stream rescaled.
- [ ] T015 [US10] Accept the five `vs_lfo` messages (`enable`, `waveform`, `freq`, `pw`, `freq_range`) with `vs_lfo`'s argument meanings and the first-six index map. Test: each sets the matching state.
- [ ] T016 [US1] Output one float per tick; test period within 1% at simulated 30 and 60 fps, enable off holds and re-enable resumes without a jump (spec story 1), and simulated one hour of ticks keeps phase error under 0.001 cycle (NF-002).

**Checkpoint**: with Matt's go, run `tests/run.sh -q tests/modules/f_lfo/test_lfo_engine.py`; all cases pass. Commit.
**Verify**: the test above (stories 1, 3, 4, 10).

---

## Phase 2: Patcher shell (Block 2) 🎯 MVP part 2

**Goal**: the engine in a real Max patcher with both outlets; a user can drive a parameter and a modulation inlet.
**Independent Test** (spec story 2): float outlet moves; texture outlet drives a module's modulation inlet the way `vs_lfo` does.
**Verify** (from spec): manual: texture into a mod inlet moves the target like `vs_lfo`; test: contract bench entry -> 1x1 float32 output.

- [ ] T020 [US1] Build `package/patchers/f_lfo.maxpat` through the T003 route: `js f_lfo.js`, `r draw` tick gated by `enable`, a float outlet (outlet 1), `enable`. Script: `src/f_lfo/definition.py` or `src/f_lfo/build_lfo_patcher.py`. Offline structure only; not opened in Max.
- [ ] T021 [US2] Add the texture stage: the float to a 1x1 float32 `jit.matrix` to `jit.gl.texture`, on outlet 0, following the chain read in T002 (plan ADR-5).
- [ ] T022 [US1] Add the controls and routing: `waveform` menu (nine entries), `freq` dial with the x1 / x10 range toggle, `pw`, `depth`, `offset`, `phase`, `bipolar`, and the `route enable waveform freq pw freq_range ...` routing as in `vs_lfo`, per the dial roles in `ideas/ui_design_concepts.md` (primary dials, secondary number boxes).
- [ ] T023 [US1] Saved settings (FR-011): persistence by the T004 pattern (plain `pattr`, listed by the host `pattrstorage`), not by embedding.
- [ ] T024 [US2] Contract bench entry for the texture outlet in `tests/contracts/bench_modules.py` (1x1 float32, renders), after reading the `bench-test-authoring` skill; record how a module with no texture inlet and a non-texture outlet is handled by the harness (a `BYPASS_EXPECT` or exclusion row, if needed).
- [ ] T025 [US1] [US2] Matt live: float moves at the set rate; texture into a modulation inlet moves the target like `vs_lfo`; settings survive save and reopen; two copies in one patch do not interact; a `vs_lfo` patch switches over by renaming the object. Record who observed what, and when.
- [ ] T026 If T003 chose hand-built: add `f_lfo` to `tests/build/drift_baseline.json` (approved by Matt 2026-11-23, fallback only) and run `tests/build/test_drift.py` with Matt's go.

**Checkpoint**: float and texture work in Max; contract bench entry passes with Matt's go. Commit.
**Verify**: the manual look (T025) and the contract bench (T024).

---

## Phase 3: Shaping (Block 3)  (stories 6, 11; steps control)

**Goal**: response curve, rise/fall smoothing, and the `steps` control in the patcher.
**Independent Test**: curve 0 is the identity with endpoints fixed; smoothing reaches 63% of a step in the set time, each direction; rise only rounds upward edges.
**Verify** (from spec): test: `tests/modules/f_lfo/` -> curve endpoints and identity, smoothing 63% per direction, 0/0 identity; manual: Matt rounds the steps and looks at the result.

- [ ] T030 [US6] Add the response curve `y = v ^ (4 ^ curve)` (plan ADR-4) in `package/javascript/f_lfo.js`; tests: 0 and 1 fixed at any curve value, curve 0 is the identity.
- [ ] T031 [US11] Add smoothing: two one-pole filters, `a = 1 - exp(-dt / tau)`, `tau` from `rise` (up) or `fall` (down), each 0 to 5000 ms, on the 0..1 shape before the window (spec story 11). Tests: 0/0 is the identity; 63% in the set time for a step input, each direction; output never leaves the window; the filter keeps state across a rate change.
- [ ] T032 [P] [US4] [US6] [US11] Add `steps`, `curve`, `rise`, `fall` controls and routing in `package/patchers/f_lfo.maxpat` via the T020 builder script.
- [ ] T033 [US11] Matt live: stepped shape with `steps` and rise/fall rounds the steps; rise only rounds up edges, fall only down edges. Record who observed what, and when.

**Checkpoint**: Node check passes (with go) and Matt has rounded the steps live. Commit.
**Verify**: the test and the manual look above.

---

## Phase 4: Time (Block 4)  (stories 7, 8, 9)

**Goal**: note values from a sent BPM, restart, jitter with a seed.
**Independent Test**: 1/4 at 120 BPM has a 0.5 s period; restart returns to the start phase; equal seeds give equal streams.
**Verify** (from spec): test: `tests/modules/f_lfo/` -> note-value table, sample after restart, equal seeds and exact period at jitter 0; manual: a `bpm` message in Max changes the rate.

- [ ] T040 [US7] Add `rate_mode` (`hz` or `note`), `note` (1/32 to 8 bars with dotted and triplet; plan ADR-6) and `bpm` (default 120; 0 or less ignored) in `package/javascript/f_lfo.js`; tests: `freq = (bpm / 60) / beats` for the table; a BPM change leaves phase continuous; Hz mode ignores `bpm`.
- [ ] T041 [P] [US8] Add `restart` (phase set to the `phase` setting, S&H redrawn, smoothing state kept; plan ADR-4); test: the sample after a restart equals the start-phase value.
- [ ] T042 [P] [US9] Add `jitter` (0 to 1) and `seed`: at each cycle start `cycle_len = 1 + jitter * u`, `u` from the seeded stream; tests: equal seeds give equal streams, jitter 0 gives an exact period, a seed change mid-run causes no jump.
- [ ] T043 [US7] [US8] [US9] Add `rate_mode`, `note`, `bpm`, `restart`, `jitter`, `seed` controls and routing in `package/patchers/f_lfo.maxpat` via the T020 builder script.
- [ ] T044 [US7] Matt live: send `bpm 120` with 1/4 and watch the period; restart a running LFO. Record who observed what, and when.

**Checkpoint**: Node check passes (with go); Matt checked BPM and restart live. Commit.
**Verify**: the test and the manual look above.

---

## Phase 5: Display (Block 5)  (story 5, P2)

**Goal**: a waveform drawing with a position marker.
**Independent Test**: change shape, depth, offset and phase; the drawing follows; the marker tracks the stream; disabled reads as inactive.
**Verify** (from spec): manual: Matt looks at it live in Max.

- [ ] T050 [US5] Engine: send `curve <N floats>` on any shape-relevant setting change and `marker <phase>` each tick (plan ADR-2); the curve is the shape after curve, window and bipolar, before smoothing. Test: list length, endpoints, bipolar axis.
- [ ] T051 [P] [US5] Create `package/javascript/f_lfo_display.js` (a `jsui`) per the T005 findings: draw the curve and the marker; an inactive look when disabled.
- [ ] T052 [US5] Place the display in the panel of `package/patchers/f_lfo.maxpat` via the T020 builder script; connect the engine's display outlet.
- [ ] T053 [US5] Matt live: the drawing follows every setting; record the frame-time cost of the per-tick redraw (unmeasured until Matt records it).

**Checkpoint**: Matt has looked at the display. Commit.
**Verify**: the manual look (T053).

---

## Phase 6: Registration and docs (Block 6)

**Purpose**: the library's usual deliverables for a new patcher (FR-013).

- [ ] T060 Add `f_lfo` to the Patterns category in `src/f_modules/menu.py` and run `build/py.sh build/generate_menu.py` (`--check` first).
- [ ] T061 [P] Add the README Patches row (description 110 characters or fewer) and run `build/py.sh build/generate_launch.py` (`CLAUDE.md`, "Editing the README Patches table").
- [ ] T062 [P] Add an `unbuilt` stub row `demo_f_lfo` (Modules column `f_lfo`) to the README Demos table.
- [ ] T063 [P] Write `docs/f-reference/f_lfo.md` (interface, parameters, the bipolar and texture-reading caveats, one frame of texture lag).
- [ ] T064 Write `package/help/f_lfo.maxhelp` in a Claude session using the `f-helpfile` skill; it must say what the module is for (driving a scalar) and show the swap from `vs_lfo`.
- [ ] T065 Run the `module-preflight` checklist; record the result.
- [ ] T066 Reconcile per `CLAUDE.md` Claims: grep `.specify/gates.md`, `.specify/plan.md` and this file; update the START HERE block in `HANDOFF.md` and the gates rows touched (`G-menu`); with Matt's go run `tests/run.sh -q tests/build/test_gates.py`.

**Checkpoint**: preflight passes; drift and launch tests green (with go). Commit.
**Verify**: command: `tests/run.sh -q tests/build/test_drift.py tests/build/test_launch.py` -> pass (with Matt's go); manual: the helpfile says what the module is for.

---

## Dependencies & Execution Order

### Phase Dependencies
- Phase 0 (reading) → Phase 1 (engine; BLOCKS everything) → Phase 2 (patcher shell) → Phases 3, 4, 5 → Phase 6.
- Phases 3 and 4 touch the same two files (`f_lfo.js`, the builder script), so run them one after the other even though their stories are independent. Phase 5 needs Phase 3 (the curve it draws).

### User Story Dependencies
- US1, US3, US4, US10: engine (Phase 1), then visible in Phase 2.
- US2: Phase 2 (needs the engine and T002's chain).
- US6, US11: Phase 3 (need the engine). US11's main use needs the stepped shape (T013).
- US7, US8, US9: Phase 4 (need the engine).
- US5: Phase 5 (needs the engine's curve output and the dials).

### Within Each Phase
- The check cases come before the code they test (T010 first in Phase 1); a patcher task follows the engine task it exposes.

### Parallel Opportunities
- Phase 0: T001, T002, T004, T005 (reads; T003 is its own).
- Phase 3: T032 (patcher) is separate from the engine tasks only after they land, so `[P]` marks it as a different file from T030-T031.
- Phase 4: T041, T042 (same file as T040, so run after it; marked `[P]` only against each other).
- Phase 5: T051 (new file) in parallel with T050.
- Phase 6: T061, T062, T063.

---

## Implementation Strategy

### MVP first
1. Phase 0, then Phase 1, then Phase 2.
2. STOP: this covers all four P1 stories (1, 2, 3, 4) and the `vs_lfo` swap (story 10). Matt looks at it live (T025).
3. Then Phases 3 to 5 as separate checkpoints; Phase 6 last.

### Incremental delivery
Each phase leaves a working module: after Phase 2 it replaces `vs_lfo`'s float and texture; each later phase only adds controls to the same engine and builder script.

### Parallel work
One writer at a time on `f_lfo.js` and the builder script. Reading tasks (T001, T002, T004, T005) and the registration docs (T061-T063) can be done by a second session.

---

## Notes

- `[P]` = different files, no dependencies; `[US#]` = the spec story the task serves.
- Total: 40 tasks (T000-T066 with gaps in the numbering by phase). More than the 15-25 typical for a small feature because the spec has 11 stories; each phase stays small.
- Out of scope per the spec: field output, one-shot generator, S&H of other signals, FM/PM texture inputs, changes to `vs_lfo`.
- Commit at each checkpoint with a message that says what was observed, by whom.
