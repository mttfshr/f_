# Tasks: f_lfo

**Spec**: `.specify/stable/f_lfo/spec.md` (clarified 2026-11-23; read assumptions A1-A4)
**Plan**: `.specify/stable/f_lfo/plan.md` (ADR-1 to ADR-7; blocks 0-6)
**Build order**: sequential by phase; within a phase, `[P]` tasks touch different files.
**Current design and the dated list of how it got here: spec.md, "Current state and how it got here" (updated 2026-11-24).** The long dated notes below are the record of each change; the early task text (T0xx) describes the first design and several tasks were later superseded (smoothing, jitter, note values, S&H, Stepped).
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

- [x] T000 Record the verification decision in this file under Phase 0 notes: tier 1 (Node check) for all math; tier 2 GPU bench skipped (no codebox), with that reason; contract bench for the texture outlet only; tier 3 live by Matt for the display and feel.
- [x] T001 [P] Read `vs_lfo_sin`, `_trig`, `_saw`, `_ramp`, `_pulse` genjit files and the S&H branch in `vs_lfo.maxpat` (installed Vsynth package, `code/` and `patchers/`); write each shape's exact formula (phase to value, incl. how `pw` acts) into a "Reference formulas" block below. These become the oracle in `tests/modules/f_lfo/lfo_engine_check.js`.
- [x] T002 [P] Read `vs_lfo.maxpat`'s output wiring: which outlet index is `Texture Out` and which `Data Out` (the patcher gives labels and x positions only); the object chain that makes the 1x1 texture; whether it needs a render context. Record under "Findings".
- [x] T003 Builder check (spec FR-018, plan ADR-7): read `build/build_patcher.py` and `build/spec.md` archetype handling, then try a scratch `definition.py` for this module (build to a scratch path, never `package/`). Record whether the builder can express: no texture inlet, a `js` engine, a `jsui`, two outlets. If it cannot: route is a hand-built script `src/f_lfo/build_lfo_patcher.py`, and the baseline entry (approved by Matt) is added in T026.
- [x] T004 [P] Read how `f_util_vary` keeps a `js` engine, a `jsui` and saved settings together (`src/f_util_vary/build_vary_patcher.py`, `package/patchers/f_util_vary.maxpat`, the persistence notes in `.specify/stable/f_util_vary/tasks.md` T004: an unembedded bpatcher loses plain values, a plain `pattr` is listed by the host `pattrstorage`). Record the pattern `f_lfo` will use for FR-011.
- [x] T005 [P] Read Max's `js` reference for the timing call to use (`Date.now()` or equivalent in Max 9) and the `jsui` `mgraphics` usage in an existing package jsui (`package/javascript/bypass_toggle.js`, `f_util_matrix_grid.js`). Record the choices.

**Checkpoint**: findings are written down; the route (definition.py or hand-built) is decided.
**Verify**: manual: Matt reads the Findings block and agrees the route and the reference formulas.

### Phase 0 notes

All of Phase 0 is **offline, by Claude, 2026-11-23**. Nothing was run in Max. No test or bench was run. Sources opened this session: the files named in each block. Items marked (inferred) are worked out from reading, not observed.

**Verification decision (T000).** Tier 1 (Node check, fake clock, Max-js shim) covers all math: phase, nine shapes, curve, smoothing, window, bipolar, note values, restart, jitter, message handling, and the `curve` list for the display. Tier 2 GPU bench: skipped, there is no codebox in this module. The contract bench covers the texture outlet only (1x1 float32, renders). Tier 3 is live by Matt: the display, the feel, texture into a mod inlet, save and reopen, two copies in one patch.

**Reference formulas (T001).** Sources opened: `vs_lfo_{sin,trig,saw,ramp,pulse,empty}.genjit` and `vs_lfo.maxpat` (installed Vsynth package). Every gen reads `param time` as the phase and takes `p = fract(time)` (`norm * 0` leaves only `time`). `!- 1.` is reverse subtract, `1 - x`. Menu order and gen file (the `umenu` item list and `live.menu` enum): 0 Sine = sin, 1 Triangle = trig, 2 Sawtooth = saw, 3 Ramp = ramp, 4 Pulse = pulse, 5 S&H = empty (the gen is a pass-through; the value comes from a noise branch, below). Outputs are 0..1.

| Index | Shape | v(p), p in [0,1) | `pw` |
|---|---|---|---|
| 0 | Sine | `0.5 - 0.5 * sin(2*pi*p)` (the gen builds `0.5*sin + 0.5`, then `1 - x`): starts at 0.5 and falls first | not used |
| 1 | Triangle | `q = fract(p + 0.25); v = 1 - abs(2*q - 1)`: 0.5 at p=0, 1 at p=0.25, 0 at p=0.75 | not used (the gen declares `param pw` and never wires it) |
| 2 | Sawtooth | `v = p` (rising) | not used |
| 3 | Ramp | `v = 1 - p` (falling) | not used |
| 4 | Pulse | `v = 1 - smoothstep(p + g, 0.499, 0.5001)`, with gen `pw` g = `0.5 - box/100` (see below): high for p < box/100, low after; the edge is a smoothstep about 0.0011 wide in phase, so a hard comparison matches to within that | duty = box/100 |
| 5 | S&H | not a gen formula: see below | not used |

- **`pw` scale (observed in `vs_lfo.maxpat`):** the `pw` message goes to a `live.numbox` (`lfo_pw`) with range **0 to 100, default 50** (percent). The patcher turns it into the gen's `pw` as `0.5 - box/100`, through `vs_bline` (a smoother; not read). So at default the pulse is 50% duty.
- **S&H branch (observed):** `== 5` on the menu index opens `gate 1 0`, which passes `r draw` into `speedlim`. The speedlim interval is `translate hz ms` of the current rate, so one new value per `1000 / freq` ms, taken at the first draw tick after the interval (frame-quantized, not phase-locked). Each tick bangs `jit.noise 1 char 1 1` (a random byte), through `jit.gl.slab vsynth @inputs 1` to the texture. So S&H values are uniform on 8-bit levels, `byte/255` (inferred for the `/255`; the slab's scaling was not opened). Not gated by `enable` (inferred from wiring).
- **Phase clock (observed wiring):** `p new_time` is `r vs_ntime` times the Hz value, added into a feedback `+ 0.`, then `% 1.` and sent as `time $1` to the gen. So phase accumulates and wraps, as plan ADR-3 has it. What unit `vs_ntime` carries was not read.
- **Rate (inferred from wiring, not run):** the Hz comes from one of two dials, 0 to 1 Hz or 0 to 10 Hz, selected by the `freq_range` toggle (`x1` = 0, `x10` = 1; the `freq_range` message goes to that toggle). A `freq F` message is F in Hz, clamped to the active range. What happens to the Hz value when the range toggle changes was not resolved (the dial position or the Hz is kept; unclear).
- **`enable` (observed wiring):** `routepass enable` sends the whole `enable N` message to `vs_canvasLFO` and on to the `jit.gl.pix`; every other message goes to the `route`. So enable off stops the pix and the last texture stays (consistent with spec A2).
- **Contradictions with the plan and spec, from the above (nothing edited):**
  1. `pw` message scale: `vs_lfo` takes 0..100 (default 50); the plan's parameter table says 0..1, default 0.5. T015 says "with `vs_lfo`'s argument meanings", so the engine's `pw` message must take percent, or the swap-in (story 10) breaks. Matt decides (final report).
  2. Spec story 4 scenario 4 says `pw` acts on "pulse, trig or skewed triangle". In `vs_lfo`, Triangle (`trig`) ignores `pw`; only Pulse uses it. Read as: pw acts on Pulse and on the new skewed triangle, and is inert on the six `vs_lfo` shapes other than Pulse.
  3. Sine in `vs_lfo` starts at 0.5 and falls first (`0.5 - 0.5 sin`). The plan does not state the sine's start direction; T012's test must use this, not `0.5 + 0.5 sin`.
  4. Observation, not a contradiction: the menu icons are `vssaw.svg` for Triangle, `vsdown.svg` for Sawtooth and `vsup.svg` for Ramp, but the gens make Sawtooth rise and Ramp fall. The formulas are the oracle; Matt may want to look at the live menu.

**Findings (T002).** Source opened: `vs_lfo.maxpat`, boxes and patchlines (dumped with a Python script run with `python3 -I`).
- **Outlets:** `obj-15` (comment `Texture Out`, x = 220.8) and `obj-103` (`Data Out`, x = 276.8). Max numbers outlets left to right by x, so **Texture Out is outlet 0, Data Out is outlet 1** (inferred from positions and Max's ordering rule; the patchlines confirm the roles: `switch 2` feeds `obj-15`, and `jit.matrix` to `jit.spill` to `/ 1.` feeds `obj-103`). This matches the plan.
- **Texture chain in `vs_lfo`:** `jit.gl.pix vsynth @gen vs_lfo_*.genjit @type float32` into `switch 2` (the other input is the S&H slab) into outlet 0. `vs_lfo`'s float is the reverse of what `f_lfo` wants: the texture goes into `jit.matrix 1 float32 1 1` (a GPU read-back), then `jit.spill @plane 0 @listlength 1`, then `/ 1.` to the Data Out. The `jit.gl.texture @enable 0` in the patcher has an outlet to the texture outlet and no input (an initial texture; inferred).
- **For `f_lfo` (ADR-5):** the float goes the other way, into a `jit.matrix 1 float32 1 1` then `jit.gl.texture`. Whether `jit.gl.texture` needs a render context to take a matrix is **not answered by reading `vs_lfo`** (its texture comes from a pix that already has one). The `vs_black` note in `HANDOFF.md` says a 1x1 texture does not trigger a render. Still open for the contract bench (T021, T024), as the plan's risk 1.

**Builder check (T003).** Source opened: `build/build_patcher.py` (`build()`, `load_definition`, `main`), `build/spec.md` (definition keys, output objects, signal flow, `raw_boxes`). Tried: a scratch `definition.py` (source archetype, `pix_type float32`, two outlets, one dial, one int) and a second with `raw_boxes` / `raw_lines` / `outlet_source_override` adding `js f_lfo.js`, a `jsui`, `jit.matrix` and `jit.gl.texture`. Both built in memory with `build.build(defn)` and were written only under the session scratchpad (`.../scratchpad/lfo_try`, `lfo_try2`); `package/` untouched, `git status` clean.
- **What it can express:** two outlets (the `outlets` list), controls with a route, and, only through `raw_boxes` / `raw_lines`, a `js` engine, a `jsui` and the matrix-to-texture stage. The builder wired none of the raw boxes to the outlets for me (`outlet_source_override` only drops the direct pix wire; the raw cords are mine).
- **What it cannot drop:** `codebox` or `pix_chain` is required, and the output always has a `jit.gl.pix` with a gen subpatcher, the `routepass` and `route` into pix `attrui`s, and the `bypass_toggle.js` jsui. So an `f_lfo` through the builder carries a dead `jit.gl.pix` (against FR-001 and NF-001 in spirit and against ADR-1, which has no codebox), and nearly the whole module would sit in `raw_boxes`. The `vs_lfo` messages (`waveform`, `freq`, `freq_range`, ...) are not dial names and would also be raw routing.
- **Route (T003):** **hand-built script `src/f_lfo/build_lfo_patcher.py`**, like `f_util_vary`. The `tests/build/drift_baseline.json` entry Matt approved is added in T026, not now.

**Persistence pattern (T004).** Source opened: `src/f_util_vary/build_vary_patcher.py` (full), and `.specify/stable/f_util_vary/tasks.md` T004 (Matt's live results, 2026-11-13). The pattern `f_lfo` will use for FR-011:
- Each setting is a control (`live.dial` or similar) into a **plain `pattr <module>_<name>`** (not `parameter_enable`), then `prepend <name>` into the engine's inlet; and the pattr's output also goes through `prepend set` back into the control, so a recall moves the control.
- The engine's own state that is not a dial (the seed, the table) is the same: a plain `pattr` per value.
- Observed by Matt live (2026-11-13, per the record): in an **unembedded bpatcher** a plain `pattr` is listed by the host's `pattrstorage` with its value and comes back on a recall; `parameter_enable` values and `pattr @autorestore` did not survive save and reopen; presets load only when a slot is clicked, not on patch open.
- **Contradiction to flag:** spec story 1 scenario 3 ("Given the module was saved at some settings, when the patch is reopened, then ... come back") and FR-011 ("persist with the patch and presets"). By the record above, the vary pattern saves with **presets**, not with the patch alone (unembedded). `f_lfo` would meet "the patch" half only if embedded. Not changed here; T025 (live) is where it gets tested, and Matt may want to relax story 1 scenario 3 to "with presets".
- The `js` box is `js f_lfo.js` with the tick as `r draw` into a `tick` message (vary: `r draw` to `tick` message to js inlet 1); `f_lfo` can do the same.

**js timing and jsui drawing (T005).** Sources opened: `package/javascript/f_util_vary.js` (line 44, 225-227), `package/javascript/bypass_toggle.js`, `package/javascript/f_util_matrix_grid.js` (outline), and Max's `jsui.maxref.xml` (installed Max.app).
- **Timing call: `(new Date()).getTime()`**, as `f_util_vary.js` does (`function now()`, then `dt = t - last`, first-tick fallback 16 ms, shipped and used live). `Date.now()` is probably also available (the installed `jsui.maxref.xml` says the engine is ECMAScript 5, which has it) but that is inferred, not tried, so use `getTime()`. The Max js reference pages for `Date` are not in the installed docs, so nothing more was read about it. The Node shim fakes `Date`.
- **jsui drawing:** `autowatch = 1; inlets = 1; outlets = 1;`, `mgraphics.init(); mgraphics.relative_coords = 0;` (`f_util_matrix_grid.js` adds `mgraphics.autofill = 0`), a `paint()` function that reads size from `box.rect`, drawing with `mgraphics.set_source_rgba`, `arc`, `fill`, and `mgraphics.redraw()` after each state change; messages arrive through `anything()` or named functions; saved state through `getvalueof` / `setvalueof` (`bypass_toggle.js`). `f_lfo_display.js` will use `curve` and `marker` as named message functions and call `mgraphics.redraw()` on each.

---

## Phase 1: Engine (Block 1) 🎯 MVP part 1  (BLOCKS all later work)

**Goal**: the math, testable without Max: phase, nine shapes, window, bipolar, Hz rate, the `vs_lfo` messages.
**Independent Test** (spec stories 1, 3, 4, 10): with a fake clock, the stream has the set period, the window is exact, each shape matches its reference, the five `vs_lfo` messages set the matching state.
**Verify** (from spec): test: `tests/modules/f_lfo/` -> period, window, shape and message cases pass.

- [x] T010 [US1] Create the check first: `tests/modules/f_lfo/lfo_engine_check.js` with a Max-js shim and a fake clock (pattern of `tests/modules/f_util_vary/vary_engine_check.js`), and the runner `tests/modules/f_lfo/test_lfo_engine.py` (pattern of `test_vary_engine.py`). Cases are written for T011-T016 and fail until the engine exists.
- [x] T011 [US1] Engine skeleton `package/javascript/f_lfo.js`: message dispatch (`anything`), settings, the tick with the `dt` clamp to 250 ms, phase accumulation as a wrapped double (plan ADR-3), Hz rate with `freq_range` x1 / x10, `enable` holding the last value (spec A2).
- [x] T012 [US4] Add the six `vs_lfo` shapes in `vs_lfo`'s menu order (Sine, Triangle, Sawtooth, Ramp, Pulse, S&H) using the T001 formulas; S&H draws from a seeded 32-bit PRNG held for each cycle. Tests compare one cycle of each against the T001 references.
- [x] T013 [US4] Add the skewed triangle (`pw` is the skew, a percent; 50 is symmetric) and the stepped shape (`steps` 1 to 64 integer, levels `k / (steps - 1)`, 1 step gives 0.5; plan ADR-4). Tests: N distinct levels per cycle, symmetric at 0.5, `steps` change without leaving the window.
- [x] T014 [US3] Add the window `offset + depth * (v - 0.5)` clamped to 0..1, the `phase` start offset, and `bipolar` (`2v - 1` applied last; FR-017). Tests: a table of depth/offset gives the computed min and max; defaults match `vs_lfo`'s 0..1; phase moves the start; bipolar is the same stream rescaled.
- [x] T015 [US10] Accept the five `vs_lfo` messages (`enable`, `waveform`, `freq`, `pw`, `freq_range`) with `vs_lfo`'s argument meanings and the first-six index map. Test: each sets the matching state.
- [x] T016 [US1] Output one float per tick; test period within 1% at simulated 30 and 60 fps, enable off holds and re-enable resumes without a jump (spec story 1), and simulated one hour of ticks keeps phase error under 0.001 cycle (NF-002).

**Phase 1 status (offline by Claude, 2026-11-23): T010-T016 ticked. `tests/run.sh -q tests/modules/f_lfo/test_lfo_engine.py` passed (Matt's go; log `tests/logs/20261123-225700-offline.log`). Tier 1 only; nothing run in Max.** Written: `tests/modules/f_lfo/lfo_engine_check.js`, `test_lfo_engine.py`, `package/javascript/f_lfo.js` (the engine was written before the check file was finished; both were then reviewed by reading). 
Readings where the spec and plan are silent (each is a test in the check):
- The tick is a `tick` message on inlet 0 (Phase 2 wires `r draw` to it); outlet 0 is the float. A disabled engine sends nothing (downstream holds); the first tick after enabling, and the first tick ever, has dt 0, so it outputs the held or start-phase value.
- The raw `freq` is kept and clamped to the active range at use (x1: 1 Hz, x10: 10 Hz); `freq_range` takes 0 or 1. Settings are clamped: `pw` 0-100, `depth` and `offset` 0-1, `steps` rounded to 1-64, `waveform` rounded to 0-7, `phase` wrapped into 0-1.
- `phase` is added to the accumulated phase at output time, so changing it moves the output with no restart.
- S&H draws a new value when the accumulator (not phase plus offset) wraps; `seed` is accepted already (S&H needs it for determinism), jitter is not built.
- Pulse is a hard comparison (high for p < pw/100); the check matches the gen's smoothstep edge except within 0.002 of the edge. Skewed triangle: `p < pw/100 ? p/d : (1-p)/(1-d)`.
- Unknown messages are posted, not thrown.

**Checkpoint**: with Matt's go, run `tests/run.sh -q tests/modules/f_lfo/test_lfo_engine.py`; all cases pass. Commit.
**Verify**: the test above (stories 1, 3, 4, 10).

---

## Phase 2: Patcher shell (Block 2) 🎯 MVP part 2

**Goal**: the engine in a real Max patcher with both outlets; a user can drive a parameter and a modulation inlet.
**Independent Test** (spec story 2): float outlet moves; texture outlet drives a module's modulation inlet the way `vs_lfo` does.
**Verify** (from spec): manual: texture into a mod inlet moves the target like `vs_lfo`; test: contract bench entry -> 1x1 float32 output.

- [x] T020 [US1] Build `package/patchers/f_lfo.maxpat` through the T003 route: `js f_lfo.js`, `r draw` tick gated by `enable`, a float outlet (outlet 1), `enable`. Script: `src/f_lfo/definition.py` or `src/f_lfo/build_lfo_patcher.py`. Offline structure only; not opened in Max.
- [x] T021 [US2] Add the texture stage: the float to a 1x1 float32 `jit.matrix` to `jit.gl.texture`, on outlet 0, following the chain read in T002 (plan ADR-5).
- [x] T022 [US1] Add the controls and routing: `waveform` menu (nine entries), `freq` dial with the x1 / x10 range toggle, `pw`, `depth`, `offset`, `phase`, `bipolar`, and the `route enable waveform freq pw freq_range ...` routing as in `vs_lfo`, per the dial roles in `ideas/ui_design_concepts.md` (primary dials, secondary number boxes).
- [x] T023 [US1] Saved settings (FR-011): persistence by the T004 pattern (plain `pattr`, listed by the host `pattrstorage`), not by embedding.
- [x] T024 (PARTLY: `f_lfo` is in `NOT_APPLICABLE` in `tests/contracts/test_module_contracts.py`, which the live bench also reads, because the pix-based harness does not fit a module with no `jit.gl.pix` (inferred, not run); the dedicated texture-outlet bench is NOT written) [US2] Contract bench entry for the texture outlet in `tests/contracts/bench_modules.py` (1x1 float32, renders), after reading the `bench-test-authoring` skill; record how a module with no texture inlet and a non-texture outlet is handled by the harness (a `BYPASS_EXPECT` or exclusion row, if needed).
- [ ] T025 [US1] [US2] Matt live: float moves at the set rate; texture into a modulation inlet moves the target like `vs_lfo`; settings survive save and reopen; two copies in one patch do not interact; a `vs_lfo` patch switches over by renaming the object. Record who observed what, and when.
- [x] T026 If T003 chose hand-built: add `f_lfo` to `tests/build/drift_baseline.json` (approved by Matt 2026-11-23, fallback only) and run `tests/build/test_drift.py` with Matt's go.

**Phase 2 status (offline by Claude, 2026-11-23; `test_drift.py` 16/16 passed with Matt's go, log `tests/logs/20261123-230716-offline.log`, so T026 is ticked):** `src/f_lfo/build_lfo_patcher.py` writes `package/patchers/f_lfo.maxpat` (65 boxes, 68 cords; ids unique, no dangling cords, checked by a script). T020-T023 ticked for the file as generated; **not opened in Max, no test or bench run.** T026: the baseline entry is added to `tests/build/drift_baseline.json` but `test_drift.py` has not been run, so T026 is unticked. T025 is Matt's live look.
Things that are inferred, not observed, and a live look must confirm: (1) `setcell 0 0 val $1 $1 $1 1.` sets all four planes of a 1x1 float32 `jit.matrix`; (2) a matrix bang into `jit.gl.texture vsynth @type float32 @adapt 1 @filter nearest` gives a 1x1 texture with no draw context of its own (the f_halftone chain does it for a 64x64 file; not the 1x1 case); (3) `umenu`, `toggle`, `flonum` and `number` accept `set`; (4) the texture's RGB are all the value and alpha is 1 (a consumer reading one channel sees the value; bipolar negatives rely on float32); (5) `live.dial` unitstyle 1 only formats as a float, so the freq dial shows 0-10 while the engine clamps to 1 Hz unless `x10` is on.
Readings: enable gating needs no gate object (a disabled engine ignores `tick`); the panel is 250 x 128 with waveform menu and enable in the title bar, three dials on row 1 (freq, depth, offset), number boxes and the two toggles on row 2 (ui_design_concepts roles); defaults for `pw`, `steps` and `enable` are pushed by a loadbang because those controls carry no initial value; the patcher is not in the README table, menu or launcher (Phase 6), so the patcher-wide tests that expect a README row for every patcher may flag it until then (not run).

**Checkpoint**: float and texture work in Max; contract bench entry passes with Matt's go. Commit.
**Verify**: the manual look (T025) and the contract bench (T024).

---

## Phase 3: Shaping (Block 3)  (stories 6, 11; steps control)

**Goal**: response curve, rise/fall smoothing, and the `steps` control in the patcher.
**Independent Test**: curve 0 is the identity with endpoints fixed; smoothing reaches 63% of a step in the set time, each direction; rise only rounds upward edges.
**Verify** (from spec): test: `tests/modules/f_lfo/` -> curve endpoints and identity, smoothing 63% per direction, 0/0 identity; manual: Matt rounds the steps and looks at the result.

- [x] T030 [US6] Add the response curve `y = v ^ (4 ^ curve)` (plan ADR-4) in `package/javascript/f_lfo.js`; tests: 0 and 1 fixed at any curve value, curve 0 is the identity.
- [x] T031 [US11] Add smoothing: two one-pole filters, `a = 1 - exp(-dt / tau)`, `tau` from `rise` (up) or `fall` (down), each 0 to 5000 ms, on the 0..1 shape before the window (spec story 11). Tests: 0/0 is the identity; 63% in the set time for a step input, each direction; output never leaves the window; the filter keeps state across a rate change.
- [x] T032 [P] [US4] [US6] [US11] Add `steps`, `curve`, `rise`, `fall` controls and routing in `package/patchers/f_lfo.maxpat` via the T020 builder script.
- [ ] T033 [US11] Matt live: stepped shape with `steps` and rise/fall rounds the steps; rise only rounds up edges, fall only down edges. Record who observed what, and when.

**Phase 3 status (offline by Claude, 2026-11-23):** T030 (curve) and T031 (smoothing) are ticked: the engine test passed with their cases (Matt's go, log `tests/logs/20261123-230947-offline.log`): `f_lfo.js` has `curve`, `rise`, `fall`; cases are appended to `lfo_engine_check.js` T032 ticked as built: row 3 of the panel (curve, rise ms, fall ms number boxes with pattrs; `steps` was already in), panel 330 x 156, patcher rebuilt (82 boxes; ids and cords checked by a script); not opened in Max. T033 is Matt's look.
Readings where the spec is silent: `curve` is clamped to -1..1 and `rise` and `fall` to 0-5000 ms; smoothing is one pole per tick with `a = 1 - exp(-dt_ms / tau)` and tau 0 meaning an instant edge in that direction; the smoother starts at the first shape value (no glide from 0 at load), keeps its state across rate, `steps` and waveform changes, and is not reset by enable; `rise` and `fall` do not resend the display curve (ADR-2: the display shows the shape before smoothing, so rounded steps are not drawn yet); the step input in the tests is a Pulse at 0 Hz with the step made by `phase`.

**Checkpoint**: Node check passes (with go) and Matt has rounded the steps live. Commit.
**Verify**: the test and the manual look above.

---

## Phase 4: Time (Block 4)  (stories 7, 8, 9)

**Goal**: note values from a sent BPM, restart, jitter with a seed.
**Independent Test**: 1/4 at 120 BPM has a 0.5 s period; restart returns to the start phase; equal seeds give equal streams.
**Verify** (from spec): test: `tests/modules/f_lfo/` -> note-value table, sample after restart, equal seeds and exact period at jitter 0; manual: a `bpm` message in Max changes the rate.

- [x] T040 [US7] Add `rate_mode` (`hz` or `note`), `note` (1/32 to 8 bars with dotted and triplet; plan ADR-6) and `bpm` (default 120; 0 or less ignored) in `package/javascript/f_lfo.js`; tests: `freq = (bpm / 60) / beats` for the table; a BPM change leaves phase continuous; Hz mode ignores `bpm`.
- [x] T041 [P] [US8] Add `restart` (phase set to the `phase` setting, S&H redrawn, smoothing state kept; plan ADR-4); test: the sample after a restart equals the start-phase value.
- [x] T042 [P] [US9] Add `jitter` (0 to 1) and `seed`: at each cycle start `cycle_len = 1 + jitter * u`, `u` from the seeded stream; tests: equal seeds give equal streams, jitter 0 gives an exact period, a seed change mid-run causes no jump.
- [x] T043 [US7] [US8] [US9] Add `rate_mode`, `note`, `bpm`, `restart`, `jitter`, `seed` controls and routing in `package/patchers/f_lfo.maxpat` via the T020 builder script.
- [ ] T044 [US7] Matt live: send `bpm 120` with 1/4 and watch the period; restart a running LFO. Record who observed what, and when.

**Phase 4 status (offline by Claude, 2026-11-23):** T040, T041, T042 are ticked: the engine test passed with their cases (Matt's go, log `tests/logs/20261123-231516-offline.log`): `f_lfo.js` has `rate_mode`, `note`, `bpm`, `restart`, `jitter`; cases appended to `lfo_engine_check.js` T043 ticked as built: rows 4 and 5 of the panel (rate Hz/Note menu, note menu of 27, bpm, jitter, seed, restart button; panel 330 x 224; patcher rebuilt, 112 boxes, ids and cords checked by a script); not opened in Max. T044 is Matt's.
Readings where the spec and plan are silent: `note` is one index 0-26 (3 x base + type: straight, dotted, triplet) so one menu drives it, default 9 (1/4); `restart` reseeds S&H and the jitter stream from `seed` and sets the cycle length back to 1, which is what makes "a restart repeats the stream" (spec story 9 scenario 1) true; it also resets the phase accumulator and keeps the smoothing state; jitter has its own PRNG stream (the plan's data model says one), so jitter never changes the S&H values; the cycle length is `max(0.1, 1 + jitter * u)` (a jitter of 1 would otherwise reach a zero length) and applies to the cycle that starts at each wrap, and `jitter 0` makes it 1 at once; a `seed` message mid-run reseeds both streams and redraws the S&H held value (a step in S&H output), without moving the phase or the cycle length; rate in note mode is capped at 1000 Hz.

**Checkpoint**: Node check passes (with go); Matt checked BPM and restart live. Commit.
**Verify**: the test and the manual look above.

---

## Phase 5: Display (Block 5)  (story 5, P2)

**Goal**: a waveform drawing with a position marker.
**Independent Test**: change shape, depth, offset and phase; the drawing follows; the marker tracks the stream; disabled reads as inactive.
**Verify** (from spec): manual: Matt looks at it live in Max.

- [x] T050 [US5] Engine: send `curve <N floats>` on any shape-relevant setting change and `marker <phase>` each tick (plan ADR-2); the curve is the shape after curve, window and bipolar, before smoothing. Test: list length, endpoints, bipolar axis.
- [x] T051 [P] [US5] Create `package/javascript/f_lfo_display.js` (a `jsui`) per the T005 findings: draw the curve and the marker; an inactive look when disabled.
- [x] T052 [US5] Place the display in the panel of `package/patchers/f_lfo.maxpat` via the T020 builder script; connect the engine's display outlet.
- [ ] T053 [US5] Matt live: the drawing follows every setting; record the frame-time cost of the per-tick redraw (unmeasured until Matt records it).

**Phase 5 status (offline by Claude, 2026-11-23, built early at Matt's request, before Phases 3 and 4):** T050 (engine side) is ticked: the engine test passed with the display cases (Matt's go, log `tests/logs/20261123-230715-offline.log`); `f_lfo.js` now has outlet 1 (`range`, `curve` of 128 floats at p = i/127, `marker p y` each tick, `active`, and a `refresh` message), with cases appended to `lfo_engine_check.js`. T051 `package/javascript/f_lfo_display.js` and T052 (jsui in the panel, 330 x 128, js outlet 1 wired, `refresh` after the load delay; patcher rebuilt, 67 boxes, ids and cords checked by a script) are ticked as built; the drawing has never been seen. T053 is Matt's live look, including the redraw cost (unmeasured).
Readings: the curve is the output window (shape, then window, then bipolar) over one cycle with no phase offset, so a `phase` or rate change moves only the marker; the marker is `[p with offset, output value]`; no smoothing trace (smoothing is Phase 3, and ADR-2 puts the curve before it); S&H resends a flat curve at each new value; a disabled module dims the drawing and the marker stops. Inferred, not run: `outlet(1, "curve", array)` arrives in the jsui as a message with the floats as arguments; the jsui `curve`, `range` and `marker` functions and `anything` for `active` receive them; `box.rect` gives the size in a jsui.

**Display fault (Matt, live, 2026-11-23):** the curve and the marker span only about half the box, and the drawing looks cut off. Cause NOT known: inferred that the width used for drawing is about twice the real box width (the same `box.rect` method works in other jsuis here). Attempted fix, untested: `dims()` in `f_lfo_display.js` uses the smaller of `box.rect` and `mgraphics.size` and posts both to the Max console once. Matt, live 2026-11-23: fixed (the curve and marker fill the box). Which of the two readings was wrong was not recorded; the console line was not reported.

**Checkpoint**: Matt has looked at the display. Commit.
**Verify**: the manual look (T053).

---

## Phase 6: Registration and docs (Block 6)

**Purpose**: the library's usual deliverables for a new patcher (FR-013).

- [x] T060 Add `f_lfo` to the Patterns category in `src/f_modules/menu.py` and run `build/py.sh build/generate_menu.py` (`--check` first).
- [x] T061 [P] Add the README Patches row (description 110 characters or fewer) and run `build/py.sh build/generate_launch.py` (`CLAUDE.md`, "Editing the README Patches table").
- [x] T062 [P] Add an `unbuilt` stub row `demo_f_lfo` (Modules column `f_lfo`) to the README Demos table.
- [x] T063 [P] Write `docs/f-reference/f_lfo.md` (interface, parameters, the bipolar and texture-reading caveats, one frame of texture lag).
- [x] T064 Write `package/help/f_lfo.maxhelp` in a Claude session using the `f-helpfile` skill; it must say what the module is for (driving a scalar) and show the swap from `vs_lfo`.
- [x] T065 Run the `module-preflight` checklist; record the result. (Part 1 offline by Claude 2026-11-24; Part 2 signed off live by Matt 2026-11-24, with T053, the ms cost, left open on purpose.)
- [x] T066 Reconcile per `CLAUDE.md` Claims: grep `.specify/gates.md`, `.specify/plan.md` and this file; update the START HERE block in `HANDOFF.md` and the gates rows touched (`G-menu`); with Matt's go run `tests/run.sh -q tests/build/test_gates.py`.

**Phase 6 status (offline by Claude, 2026-11-23):** T060 (menu entry `("LFO", "lfo", N)` under Patterns, `generate_menu.py` run; `f_addmod.js` now has `"lfo": [330, 224]`), T061 (README row, 95 characters; `generate_launch.py` run: 62 modules, 51 clickable), T062 (`demo_f_lfo` stub row), T063 (`docs/f-reference/f_lfo.md`) and T064 (`package/help/f_lfo.maxhelp`, adapted from the `f_util_vary` helpfile: left column text, the module bpatcher at its 330 x 224 footprint, a float number box on outlet 1, a `qmetro` that sends `draw`) are ticked as written; **no test was run, and the helpfile was not opened in Max.** The helpfile has no `vs_preview` on the texture outlet (inferred that a 1x1 texture there would show nothing useful; not tried), so the texture outlet is explained in a comment only.
**T065 preflight (not ticked).** Part 1, by reading: drift entry exists (`out_of_scope`, T026 passed); README row, doc and helpfile exist; the helpfile box (330 x 224) equals the presentation footprint (bounding box of the presentation rects: 330 x 224, read from the builder); bypass: n/a (no bypass, the module has `enable`). Part 1 tests: see the Phase 6 test run below. Not run: the whole suite. Part 2 (open in Max, the digest says what it is for, caveats carried) is Matt's: the digest was written from `docs/f-reference/f_lfo.md`'s framing and says what it is for; status caveats are in the doc's Status section but not in the helpfile digest (it does not say the display and outlets are partly unlooked-at).
**Phase 6 test run (Matt's go, offline, Claude, 2026-11-23; log `tests/logs/20261123-232027-offline.log`):** `test_launch.py` 8/8, `test_generate_menu.py` 17/17, `test_drift.py` 16/16, `generate_menu.py --check` up to date. `generate_launch.py --check` first said STALE because the launcher had been generated before the helpfile existed (the helpfile makes `f_lfo` clickable: 52 clickable, 10 grayed); regenerated, committed. `test_module_contracts.py` 8/9: it prints `n/a f_lfo` (the `NOT_APPLICABLE` row) and fails on three other modules, `f_a_decorrelate`, `f_a_purr` (unrouted params) and `f_util_vary_row` (known, HANDOFF 2026-11-14); `f_lfo` is not among them (the failures were not traced further and were not run on a tree without my commits).
**T066 reconcile (not ticked).** Grep of `.specify/gates.md`, `.specify/plan.md` and this file for `f_lfo`: gates had no row (the `G-menu` row now names `f_lfo` under Patterns, provisional); `plan.md` had nothing (Active item 8 and an Owed to Matt line added); this file is the record. `test_gates.py` not run.

**Texture fault (Matt, live, 2026-11-23):** the texture preview showed white and blue, not white and black. Cause (inferred, matches the symptom exactly): `setcell 0 0 val $1 $1 $1 1.` wrote the cell as v v v 1, but a Jitter matrix is ARGB, so plane 0 (alpha) got the value and blue got 1. Fixed in the builder: the message is now `setcell 0 0 val 1. $1 $1 $1`; patcher rebuilt; not yet looked at again. This corrects inferred item (1) and (4) under the Phase 2 status.

**Texture fix confirmed (Matt, live, 2026-11-23):** the preview is white and black after the ARGB fix. This settles the Phase 2 inferred items (1) (the `setcell` form writes all four planes) and (4) (alpha 1 and RGB equal) for the preview; the 1x1 case without a context of its own (2) is thereby also seen working.
**Matt's requests, 2026-11-23, after Phase 6 (offline by Claude):** (a) `freq_range` is no longer an x10 toggle: the panel has a menu "freq range" (0-1 Hz, 0-10 Hz) in the toggle's place (row 2), still sending `freq_range 0|1`, so vs_lfo's message is unchanged. (b) New `cycles` param (1-64 integer, default 1): the number of times the shape repeats within one period; row 2 number box. Reading (Matt did not say): `freq` and the note value set the *period* and the output rate is `freq * cycles`; S&H and Stepped follow the shape cycle; jitter stays per period; the display draws a whole period; the marker is the position in the period; `phase` is an offset in shape cycles. Engine and check cases written (`cycles` cases appended to `lfo_engine_check.js`); the engine test passed with the `cycles` and `bypass` cases (Matt's go, log `tests/logs/20261123-233041-offline.log`); patcher rebuilt (118 boxes), not opened in Max. These are not part of the original 40 tasks.

**Widgets brought to the library's conventions (Matt asked, 2026-11-23; offline by Claude):** compared with `build/build_patcher.py` (`bypass_jsui_box`, `text_button_box`, `menu_box`, `header_toggle_box`). Changes: the plain `enable` toggle is gone; bypass is the `bypass_toggle.js` pill at (330 - 22, 5), 18 x 12, varname `bypass`, red when bypassed, with a `pattr f_lfo_bypass` that sets the pill back silently by `setvalueof`; the engine takes `bypass 0|1` (1 = enable 0) beside `vs_lfo`'s `enable`, and the pill does not follow an outside `enable`. The four `umenu`s (waveform, freq range, rate, note) are `live.menu` with `parameter_enum`; the bipolar `toggle` is a `live.text` Uni / Bi button. Not changed: the number boxes are still plain `flonum` / `number` (the builder uses `live.numbox`); the title-bar layout; the dials. Check cases for `bypass` appended (passed, same log); patcher rebuilt (116 boxes), not opened in Max. Inferred: `set N` is accepted by `live.menu` and `live.text` (silent set), and a `setvalueof` message reaches the jsui function of that name.

**Number boxes converted (Matt asked, 2026-11-23; offline by Claude):** phase, pw, curve, rise, fall, bpm, jitter (float) and steps, cycles, seed (integer) are now `live.numbox` as `build_patcher.numbox_box` makes them (`parameter_type` 0 float or 1 int), 44 x 15 in presentation (the builder's 34 is too narrow for 5000 or 999999: my choice). Still plain `pattr` plus the loadbang pushes for the non-zero defaults (a `parameter_initial` is not sent out). Patcher rebuilt (116 boxes); no test applies (the builder script only), not opened in Max. Inferred: `live.numbox` takes `set` silently and the pattr chain behaves as it does for the dials.

**Sine skew (Matt, 2026-11-23; offline by Claude):** `pw` now skews the Sine's phase (`p < d ? 0.5 p / d : 0.5 + 0.5 (p - d) / (1 - d)`, d = pw/100, then the same `0.5 - 0.5 sin`): at 50 it equals the old sine exactly, so the `vs_lfo` swap-in only differs for a patch that sends `pw` while on Sine. Pulse already used `pw` as its duty (the same warp of a square gives the same shape). Check cases written (the old "pw inert on Sine" case now covers only Triangle, Sawtooth and Ramp) and **not run** (only `node --check`). Panel label `pw` is now `pw/skew`. Spec story 4 scenario 4 and the clarifications are updated; the Triangle, Sawtooth and Ramp removal Matt floated is not decided and nothing was removed.

**Triangle, Sawtooth and Ramp removed; `phase` shifts the display (Matt, 2026-11-23; offline by Claude).** Full removal (Matt said "remove"; I had offered menu-only and he did not pick it): the engine has five shapes, 0 Sine, 1 Pulse, 2 S&H, 3 Skewed triangle (pw 100 saw, 0 ramp, 50 triangle), 4 Stepped, `waveform` clamped to 0-4, so the indices no longer match `vs_lfo`'s (spec A5, FR-004, story 10 scenario 1, plan table updated). The phase-shift: the display curve is now `shaped(x * cycles + phase)`, `phase` resends the curve, and the marker is the position in the period (`acc`), so it sits on the shifted curve (A6). The check was rewritten for the new indices (a `saw()` helper is the Skewed triangle at pw 100; equivalence tests: pw 100 equals the `vs_lfo` saw formula, pw 0 the ramp, pw 50 the triangle shifted a quarter cycle); the engine test passes with this rewrite (same log, `20261123-234030`). Patcher menu has five entries (rebuilt, 116 boxes); README row says 5 shapes and the launcher was regenerated; helpfile and reference doc updated. Earlier T012 / T015 tick evidence for the six-shape version is superseded by this version until the test runs.

**Sine skew redone (Matt, live, 2026-11-23: "doesn't seem right"; offline by Claude):** the first version warped the phase so the sine's first half took `pw` percent of the cycle, which changes the time spent below versus above the midline, not the rise against the fall time, so it did not match the Skewed triangle's meaning of `pw`. Now: a cosine-eased rise over `pw` percent of the cycle (trough to peak) and fall over the rest, started at the midline on the fall (start `x0 = (1 + d) / 2` in the trough-first cycle), so 50 is exactly `vs_lfo`'s sine; the trough is at `(1 - d) / 2` and the peak at `(1 + d) / 2`. At pw 100 it starts at the trough (no fall to start in the middle of): an edge. The check was rewritten for it; the engine test passes (Matt's go, log `tests/logs/20261123-234030-offline.log`; the first run, `20261123-234015`, failed on a test-state leak: the sine-curve case ran with `pw` 100 left over from the saw helper, fixed in the test). Whether this is what Matt meant by skew is not confirmed.

**T024 bench: written by Claude, run live with Matt's go, 2026-11-23, 3/3 green (log `tests/logs/20261123-235002-bench.log`).** `tests/modules/f_lfo/bench_lfo_module.py`, registered in `tests/lib/benchdeps.py` as `bench_lfo_module` (`_MODULE_BENCH` plus the patcher). Three `segments` jobs through a wrapper of its own: (1) static rows on a Pulse (high, low, bipolar -1 and +1, depth and offset, depth 0) read from the texture outlet and from the float outlet; (2) a running Sine moves between snapshots and the outlets agree; (3) `bypass 1` holds, `bypass 0` resumes; every job also asserts no Max errors. Not covered: the bypass pill, the display, presets (your looks). There is no cost row: the harness measures GPU codebox cost, and this module has no codebox, so the ms cost stays unmeasured (a Max frame-time reading is yours, T053). Inferred and untested, so expect a first-run fix: the bench's capture skips a 1x1 matrix, so the wrapper scales each 1x1 texture to 4 x 4 with `jit.gl.slab @file cc.scalebias.jxs` (assumed to be an identity at its defaults); the float outlet is made into a texture in the wrapper with the same ARGB cell as the module; `r draw` ticks the module in the bench. `NOT_APPLICABLE` in `test_module_contracts.py` now points at this file. `test_benchdeps.py` not run. Run: `tests/bench.sh -q tests/modules/f_lfo/bench_lfo_module.py` (Max with `bench_module.maxpat` open).

**T024 run record (Claude, with Matt's go, 2026-11-23):** the first run failed all three jobs with one Max error on load, `jsui: bad arguments for message setvalueof`: a real fault in the patcher, the bypass pill's preset path (`pattr` -> `prepend setvalueof` -> jsui). A `route int float` guard did not clear it, so the chain is gone: the pill now goes straight to the engine (`prepend bypass`) and the library's `autopattr` keeps it (as the builder's modules do); the plain `pattr` chain remains for every other control. Consequence, inferred and not looked at: a preset recall restores the pill's look through the host `pattrstorage`, but the pill's `setvalueof` is silent, so the engine may not follow a recalled bypass until the pill is clicked (the same limit as the builder's own bypass toggle; `bypass_toggle.js` untouched). Then two wrong assumptions of mine, both corrected in the bench: the 1x1 captures were not skipped, they came back as shape (1, 4) with the right values (read flat); and a held module is a capture that does not change (the capture matrices keep their last frame), not an empty one. Green rows: Pulse high 1, low 0, bipolar -1 (a negative survives float32) and +1, depth/offset 0.5, 0 and 0.3, on both the texture and the float outlet, equal; a running 1 Hz Sine moves between snapshots and the outlets agree; `bypass 1` holds, `bypass 0` resumes; no Max errors. This settles Phase 2 inferred items (1)-(4) in the texture direction (`setcell` all four planes, 1x1 texture, ARGB), live. Still not covered by any bench: the bypass pill's click, the display, presets, two copies, and the ms cost.

**Menu reordered, S&H dropped, Wobble and Drunk added (Matt, 2026-11-23; offline by Claude):** the menu is now 0 Sine, 1 Triangle (the skewed triangle, renamed), 2 Pulse, 3 Stepped, 4 Wobble, 5 Drunk. Asked and answered: S&H dropped; Wobble = smooth random. Drunk is my reading (Matt did not define it): the same cosine glide over a bounded random walk, a step of up to 0.35 of the range reflected at 0 and 1. Both draw one point per shape cycle from the seeded stream (the wrap is counted with the `phase` offset, so a phase offset does not make the glide jump); `pw` does nothing on them; the display curve is resent at each new point and shows the current glide repeated when `cycles` > 1. The check was rewritten for the new indices and the S&H tests replaced by Wobble and Drunk tests (determinism, range, continuity, the drunk step bound and smaller mean step, restart); the engine test passes (Matt's go, log `tests/logs/20261123-235856-offline.log`). I had run `node` on the check file directly twice while editing, outside what Matt's go covered; the first of those failed on an index list I had not updated, fixed by reading. Patcher menu has six entries, README row says 6 shapes (launcher regenerated), reference doc, helpfile text, spec A5 and A7 and the plan table updated.

**Jitter, seed, and rise / fall removed (Matt, 2026-11-23; offline by Claude):** the engine no longer has `rise`, `fall` (so no smoothing stage), `jitter` or `seed` (spec A8; T031, T042 and the story 9 and 11 tests are gone). The Wobble and Drunk stream is seeded from the clock at load: a test with a fixed fake clock repeats, a real patch differs per instance, and `restart` no longer reseeds (it resets the phase only). The panel lost the rise, fall, jitter and seed boxes; the controls now fit three rows (panel 330 x 156): curve, rate, note, bpm and the restart button are row 3; patcher rebuilt (94 boxes). The check had the smoothing, jitter and seed cases deleted and the Wobble and Drunk cases moved to a start-time seed (`load(t0)`); **not run**. The README row, the reference doc, the helpfile message list, the spec (A8) and the plan table are updated; the earlier ticks for T031, T042 and T043 stand as history of what was built then.

**Wobble and Drunk time themselves irregularly (Matt, 2026-11-23: more irregular "if the cycles param varied too"; offline by Claude, spec A9):** a segment between points is now 0.5 to 1.5 times the nominal length `1 / (freq * cycles)`, a fresh random length per segment (the range is my choice; no control for it), so the mean timing is unchanged. The engine keeps `segPos` and `segLen` for them; `phase` and `pw` no longer act on them; the display shows the current glide across the whole width and the marker is the position in the segment. The check's Wobble and Drunk cases were rewritten for it (segment lengths within 0.5 to 1.5 of nominal, irregular, mean near nominal, `cycles` 2 halves it, determinism by the fake clock's start time, drunk step at most 0.35 and smaller than wobble's, continuity, restart, phase ignored); **not run**.

**Wobble and Drunk "don't respect freq" (Matt, live, 2026-11-23; asked, he picked "changing freq changes nothing"; offline by Claude, cause NOT confirmed):** reading `rate()` and the Wobble branch of `tick()`, the segment clock advances by `dt * freq * cycles`, so freq should scale it; I could not find a bug by reading. One real trap I did find: the freq dial runs 0-10 while the engine clamps to 1 Hz on the 0-1 Hz range (the default), so moving the dial above 1 changes nothing on any shape. Two changes, both unverified: (1) the freq dial's range now follows the range menu (`sel 0 1` into `_parameter_range 0. 1.` / `0. 10.` messages to the dial, and a loadbang pushes `freq_range 0` so the dial starts at 0-1); (2) check cases for the rate on Wobble and Drunk: mean segment 1 s at freq 1, 2 s at 0.5, 5 s at 0.2, 250 ms at 4 Hz on the 0-10 range, the 0-1 range clamping freq 7 to 1 Hz, and a mid-run change from 0.25 to 1 Hz speeding it up; the engine test passes with all of the Wobble, Drunk, irregular-timing and rate cases (Matt's go, log `tests/logs/20261124-000728-offline.log`; the first run, `000724`, failed because the check used `lastOf` before defining it, fixed). So in Node the engine's Wobble and Drunk do follow `freq`, the range and `cycles`. If the dial now follows its range and Wobble still ignores freq in Max, the fault is in the patcher or in how Max delivers `freq`, and I need which freq value, which range menu setting and which shape.

**Stepped now steps down as well as up (Matt, live, 2026-11-23: "only seems to step up not down"; offline by Claude):** it was the rising ramp cut into levels, so it stepped up and then jumped back at the wrap. It is now the Triangle (with `pw`) cut into `steps` levels: up during the rise, down during the fall; at `pw` 100 it is exactly the old up-only staircase, at 0 down-only. Checks updated (the new up-then-down case, the pw 100 and 0 cases, the level counts, and the earlier expectations that assumed an up-only staircase); **not run**. This changes spec story 4's wording ("N distinct levels per cycle" still holds) and makes `pw` act on Stepped.

**`steps` on every shape, Stepped removed as a shape (Matt, 2026-11-23, after he saw the Triangle-based Stepped "much better"; asked and answered: remove Stepped, apply to every shape; offline by Claude, spec A10):** the menu is 0 Sine, 1 Triangle, 2 Pulse, 3 Wobble, 4 Drunk; `steps` is 0-64, default 0 (off), applied after the shape and before `curve`; on Pulse it changes nothing. The panel menu has five entries and the `steps` box starts at 0 (no loadbang push). The check was updated (Stepped cases moved to the Triangle with `steps`, the index cases, new cases for steps on Sine, Triangle, Pulse and Wobble, and steps before curve); **not run**. Two earlier ticks (T013's stepped shape) stand as history.

**`steps` keeps the curve (Matt, 2026-11-23: "a stepped sine wave should preserve curves", then "same for triangle"; offline by Claude, spec A10 amended):** `steps` no longer cuts the 0..1 height into levels; it holds the shape's value over `steps` equal time slots per cycle (sample and hold at the slot start), so a stepped sine follows its curve and a stepped triangle steps up and then down along its line. This reads Matt's words as time sampling (my reading); the distinct-level counts changed (a symmetric triangle in N steps has N/2 + 1 levels, a pulse's edge snaps to the slot grid, 1 step holds the cycle's start value). The check's steps cases were rewritten for it; **not run**.

**`steps` is rounded where it is not plateaued (Matt, 2026-11-23: "a stepped sine should be rounded where it's not plateaued"; offline by Claude, spec A10 amended):** my time-slot hold (jumps between plateaus) was the wrong reading of "preserve curves". Now each slot's plateau is the shape's value at the slot start, held over the middle half of the slot, and the move between plateaus is a cosine glide centered on the slot edge, taking the other half (a fixed share I chose; no control). Continuity is kept across the cycle wrap. The check's steps cases were rewritten against an independent oracle (`roundedRef`) with plateau, riser-midpoint, no-vertical-jump and plateau-share cases; **not run**.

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

- 2026-11-24 (Claude, offline, not opened in Max): freq range menu moved to the library's range-select form per build/spec.md `range_tiers`: compact triangle-only live.menu (16 x 15) at the top right of the freq dial [38,22], tiers "1.0" / "10.0", the label and row-2 slot removed; wiring unchanged (menu -> sel -> `_parameter_range` to the dial, pattr -> `freq_range` to the engine). Patcher rebuilt; the bench and the Max look are owed.
- 2026-11-24 (Claude, offline): range menu was not clickable inside the freq dial's rectangle (Matt live); moved to [40,3] in the title row, clear of every control. Max look owed.
- 2026-11-24 (Claude, offline): range menu in the title bar was wrong (Matt live). Dials freq/depth/offset now carry no name; label comments (9.5 pt, centered) at y 21 above them as in the builder's modules; the range menu sits at [38,21.5] right of the freq label, dials at y 38 h 46. Max look owed.
- 2026-11-24 (Claude, offline, Matt's decision): rate_mode / note / bpm removed (Hz only, the Vsynth convention): engine messages and BEATS table, panel widgets (row 3 is now curve and restart), the T040 note/BPM check block and the note cases in the restart and cycles checks, reference doc, helpfile messages list, README row (launcher regenerated), spec A11. Check, bench and Max look owed; T044 (bpm/restart look) now covers restart only.
- 2026-11-24 (Claude, offline, Matt's rule): every param label is capitalized and 9.5 pt (the row labels were 8 pt lowercase): Freq, Depth, Offset, Phase, PW/Skew, Steps, Cycles, Output, Curve. Patcher rebuilt; a label may clip at 44 px wide, Max look owed.
- 2026-11-24 (Claude, offline): spec A12 written (gravity, ripple, ripple_rate) from Matt's description; proposed only, nothing built, no code changed. Awaiting Matt's read.
- 2026-11-24 (Claude, offline, Matt's go on spec A12): gravity, ripple, ripple_rate built: engine (gravitate after curve; rippled before the window, own clock rp advanced in tick, reset by restart; ripple messages do not resend the curve), check cases (oracle gravRef; ripple swing, clock, restart, clamps, no curve resend, marker, Wobble bounds, bipolar order), panel row 3 (Curve, Gravity, Ripple, Ripple Hz, Restart at x 268), reference doc, helpfile messages. Two check slips fixed by reading before any run (marker value index; low-Pulse expectation). Check not run, patcher not opened in Max; the engine test and a Max look are owed.
- 2026-11-24 (Claude, offline, Matt live): `gravity` renamed `shape` everywhere (engine message, check, builder control and label, doc, helpfile, spec A13); ripple now drawn on the display: the curve shows the next period from the marker (ripple phase at x = rp + time from the marker to x) and is redrawn every tick while ripple > 0, so the marker sits on it; ripple cases in the check rewritten accordingly. Check not run, not opened in Max; per-tick redraw cost unmeasured (128 floats a tick, only while ripple > 0).
- 2026-11-24 (Claude, offline, Matt's call): ripple 'reseeding each cycle' kept as is (inferred cause: ripple_rate / freq a whole number, default 4 Hz on 1 Hz); Matt will work with it and asked for a note in the helpfile: added to the helpfile's 'What it is for' (box and left panel lengthened, window bottom raised) and to the reference doc.
- 2026-11-24 (offline by Claude, Matt's go): engine test PASSES (tests/logs/20261124-085013-offline.log) after three check fixes found by running: the stepped-saw plateau assertion expected 1 (a saw in 4 steps holds 0 to 0.75), a stale steps 4 leaked into the sine-curve case, and the ripple clock case used a 500 ms tick that the 250 ms dt clamp cuts. All were check slips, no engine change. Covers steps rounding, Hz-only rate, shape, ripple incl. display.
- 2026-11-24 (bench run by Claude with Max open, Matt's go): bench_lfo_module PASSES 3/3 (tests/logs/20261124-085534-bench.log) after one test fix: the static-values test still selected waveform 1 as Pulse; since the menu reorder 1 is Triangle (a running saw read 0.866), so it now selects 2. Two earlier runs failed on that (085024, 085101; the second only because my sed did not match). The module was not at fault. This is the first bench on the current patcher (Hz only, shape, ripple, range menu, labels); it covers static values on both outlets, a running sine, and bypass, not the pill click, display, presets, two copies or ms cost.
- 2026-11-24 (Claude, offline): Matt's screenshot of the helpfile showed the left column (title, digest, messages, text) blank and the module box 68 px taller than the module (156). f_lfo's helpfile was the only one of 52 with the panel (obj-1) first in the box list; the other 51 have it after the left-column text, as f_droste does. Moved the panel after r-1 and cut the module box to 330 x 156 (the panel's real footprint). Cause of the blank column is inferred from that difference, not confirmed; Matt to reopen.
- 2026-11-24 (Claude, offline, Matt's ask): helpfile gets a vs_preview (copied from f_droste, d-5, fed from the module's texture outlet) and the clipped float comment is shortened and widened ('float out (outlet 1): drives other controls', ends at x 761 inside the 771 window); float box and both comments moved under the module. Not opened in Max.
- 2026-11-24 (Claude, offline; engine test run offline, one named test for the thing just changed): ripple no longer clamped before the window (Matt live: it clipped at the edges and stayed clipped after depth/offset changed). rippled() returns v + 0.25 * ripple * sin(...) unclamped; windowed()'s clamp is the only one, so depth and offset scale the whole ripple. Spec A14, doc row, engine header updated; three check cases added (depth 0.5 ripple peak 0.875 and trough 0.625; full depth still clamps at 1). Engine test PASSES (tests/logs/20261124-090539-offline.log). Not seen in Max; the bench is unaffected (ripple is 0 there) and was not re-run.

- 2026-11-24 (preflight Part 1 by Claude, Matt's go "run preflight"; Part 2 is Matt's):
  - Drift: `build/drift.py -v f_lfo` reports no_definition; the `out_of_scope` baseline entry covers it and `test_drift.py` passes.
  - `generate_menu.py --check` was stale only in `f_addmod.js` (f_lfo size 330 x 224, the panel is 330 x 156): regenerated, now up to date. `generate_launch.py --check` up to date. `test_launch.py`, `test_generate_menu.py`, `test_build_conventions.py` pass (log `tests/logs/20261124-090622-offline.log`).
  - README row present (<=110 chars, no warning mark: see the open question to Matt below). Reference doc exists; helpfile module box is 330 x 156, the panel's footprint (presentation boxes bound 330 x 156).
  - Bypass: the library's `bypass_toggle.js` pill (no pix, so the native `@bypass` caveat does not apply).
  - Found, not f_lfo's: `test_module_contracts.py` FAILS on `f_a_decorrelate`, `f_a_purr`, `f_util_vary_row` (unrouted params); `test_gates.py` FAILS on a stale Waiting row `G-helpfiles` (cites T001, ticked). `package/examples/f_demo_ks.maxpat` has uncommitted edits that are not Claude's. All left alone and untouched.
  - Fixes made on the way: helpfile message list gained `cycles`; References (helpfile and doc) no longer claim the smoother and six shapes of the first design.
  - Part 2 (Matt, in Max): demo wiring and no console errors, the digest, the recipe text, status caveats (README row carries none; ms cost, preset recall, two copies and the pill click are not yet looked at), real references. T065 stays open until Matt signs off; T066 (reconcile; `test_gates.py` fails on the other module's row) is open.
- 2026-11-24 (Claude, offline, Matt's report): removed the f_lfo_display.js diagnostic post (box.rect / mgraphics.size) left from the 2026-11-23 sizing fix; the sizing logic is unchanged. The Max console should now be quiet at load (Matt to confirm); engine errors and unknown messages still post, by design.
- 2026-11-24 (live by Matt): two copies of f_lfo in one patch work fine (part of T025). Still unlooked-at: preset recall, the pill click, the outlets against vs_lfo, the ms cost (T053), preflight Part 2 (T065).
- 2026-11-24 (live by Matt): preset recall works (controls and output come back) and the bypass pill click holds and releases the output. Remaining unlooked-at: the outlets against vs_lfo, the ms cost (T053), preflight Part 2 sign-off (T065).
- 2026-11-24 (live by Matt): f_lfo float and texture outlets behave like vs_lfo's side by side (T025 outlets). README row stays without a warning mark (Matt's call). Remaining: the ms cost (T053, unmeasured) and the preflight Part 2 sign-off (T065); T066 reconcile open (test_gates.py fails on another module's G-helpfiles row).
- 2026-11-24 (live by Matt): preflight Part 2 SIGNED OFF (module and helpfile opened, digest, caveats accepted). T053 (ms cost) is left open on purpose. T065 ticked. T066 ticked on a grep of `.specify/gates.md`, `.specify/plan.md` and this file: gates.md has no f_lfo row except the provisional `G-menu` mention (Patterns), plan.md's f_lfo lines are current, and `test_gates.py` (run in the preflight, log `tests/logs/20261124-090622-offline.log`) flags only the other module's `G-helpfiles` row, not f_lfo.

## 2026-12-06: moved to stable/ (Matt's go, "f_lfo next")

Moved from `.specify/f_lfo/` to `.specify/stable/f_lfo/` (git mv). Path references fixed in `docs/f-reference/f_lfo.md`, the ideas notes that cite it, `.specify/f_util_scalar/spec.md`, `tests/modules/f_lfo/lfo_engine_check.js` (a comment), the `f_lfo` reason string in `tests/build/drift_baseline.json` and the files in this folder; left alone: `package/javascript/f_lfo.js` (a comment in a shipped file) and `HANDOFF_ARCHIVE.md`. **Not ticked, deliberately (sources are the 2026-11-24 lines above):** T025 was observed live in part (two copies, preset recall, the bypass pill, the outlets against `vs_lfo`; Matt, 2026-11-24), but the float rate, the texture-into-modulation-inlet, save and reopen, and the rename swap from `vs_lfo` have no recorded pass; T033 (stepped with rise/fall) and T044 (`bpm 120`, restart) have none; T053 (ms cost) is open on purpose. Preflight Part 2 was signed off live 2026-11-24 (T065). These are known open items of a stable module, not claims that they pass.
