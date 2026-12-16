# Tasks: f_pendulum_lfo

**Spec**: `.specify/f_pendulum_lfo/spec.md` · **Plan**: `.specify/f_pendulum_lfo/plan.md` · Created 2026-12-15 (Claude, offline). No module code yet; nothing run.

One phase per turn, commit at each checkpoint. A tick needs its source on the same line (date, who observed, log or commit). Tags: **[CLAUDE]** offline; **[GO]** needs Matt's go (a test or bench run); **[MATT]** a decision or a live look. Every run is `-q`.

```
package/javascript/{f_pendulum_lfo.js, f_pendulum_lfo_display.js}
src/f_pendulum_lfo/build_pendulum_lfo_patcher.py
tests/modules/f_pendulum_lfo/{gen_golden.py, golden.json, pendulum_lfo_check.js, test_pendulum_lfo_engine.py, tumble_scan.py, bench_pendulum_lfo_module.py}
```

Stories 1 to 6 are Phases 0 to 4; story 7 (the twin) is Phase 5, deferred until Matt has looked at v1.

## Phase 0: Verification (BLOCKING)

- [x] T001 [MATT] Plan asks A1 (a `drift_baseline.json` entry for a hand-built module, as `f_lfo` had) and A2 (menu entry under Routing / Mod). Silence after a go is read as accepting; record the answers here. DONE 2026-12-15 (Matt: "yes to A1 and A2").
- [ ] T002 [CLAUDE] DECISION GATE, verification tiers: tier 1 (Node check against golden values from `pf_mirror.py`) covers all the math; tier 2 GPU bench is skipped because there is no codebox (reason recorded here); tier 3 is Matt's looks. Record in this file.
- [x] T003 [CLAUDE] Read `tests/modules/pendulum_field/pf_mirror.py` (`accel`, `rk4`, `energy`, `DT`, the speed clamp, `STATE_WREF`) and `tests/modules/f_lfo/lfo_engine_check.js` (the Max-js shim and fake clock). Note any difference from the plan's ADR-1 (a sign, the clamp, the `DT`) here before any code. DONE 2026-12-15 (Claude, offline). Read `pf_mirror.py` (`accel`, `energy`, `rk4`, `DT`) and `lfo_engine_check.js`'s shim. **Plan against oracle:** ADR-1's `r1`, `r2`, `det`, `a1`, `a2` and classical RK4 (k1 to k4, weights 1 2 2 1 over 6) match the mirror line for line; `DT` = 0.02; energy `w1^2 + w2^2/2 + w1 w2 cos d - 2 cos th1 - cos th2` is what T004 used, and at rest equals `3 - ...` shifted as ADR-6 says. **One difference:** the speed clamp at +-60 is in the module but not in the mirror (the field's T009 says "not mirrored"), so the golden values cannot test it; T012 tests the clamp separately with a made-up speed. **Shim:** `load()` captures `outlet(0, ...)` to `out` and every other outlet to `dout`; this module has three outlets (float, list, display), so the check's shim is extended to keep outlets 0, 1 and 2 apart (T010). No change to the plan's text was needed.
- [x] T004 [CLAUDE] [US3] `tumble_scan.py`: in float64, from start energies 0 to 1 (both arms at `acos(1 - 2 energy)`, speeds 0), 4096 starts spread over the range, run one minute at 50 steps/s (3000 steps) and at 200 steps/s (12,000 steps); report the fraction that flip (an arm passes +-pi from its start) by fixed times, the relative energy drift `|E(t) - E(0)| / 6` (median, p99, max), and check `energy = (3 - 2 cos th1 - cos th2) / 6` at the seeds. Record the numbers and the energy value where flipping begins. Needs numpy (`uv run --no-project --with numpy python3 ...`). **Slow-ish: needs Matt's go.** DONE 2026-12-15 (Claude offline, run on Matt's go; `tests/modules/f_pendulum_lfo/tumble_scan.py`, output `tests/logs/20261215-tumble_scan.log`, 4.8 s). Results, float64, flip = |theta2| > pi (the field's definition): **seed check** `(E0 + 3) / 6 = energy` to 1.1e-16, so the `energy` formula holds. **Flip onset (observed):** within 60 s at 50 steps/s the lowest flipping energy is 0.419 (5% of starts flip from the 0.42 bin, 50% from 0.44, 95% from 0.46); at 200 steps/s (12,000 steps, 60 s) it is 0.406; below about 0.4 no start flipped. **By bin, fraction flipped by 5 / 15 / 60 s at 50 steps/s:** 0.4 to 0.5: 0 / 0 / 0.62; 0.5 to 0.6: 0 / 0.16 / 0.97; 0.6 to 0.7: 0 / 0.94 / 1.00; 0.7 to 0.8: 0 / 0.00 / 1.00; 0.8 to 0.9: 0 / 0.64 / 1.00; 0.9 to 1.0: 0.17 / 0.86 / 1.00; median first-flip 10 to 41 s (10.3 s at energy above 0.9). The upper arm flips in only 26% of all starts (lowest energy 0.674). The 0.7 to 0.8 bin showing 0.00 at 15 s while its neighbors do not is a feature of the data (a gap in the flip-time distribution), not explained; cause not investigated. **Energy drift, `DT` 0.02 RK4:** after 3,000 steps median 1.1e-6, p99 2.4e-5, max 6.8e-5; after 12,000 steps median 7.0e-6, p99 8.4e-5, max 1.4e-4 (worst at energy above 0.8: median 5.1e-5). Largest |omega| seen 4.9, so the clamp at 60 never acts for starts at rest. **Inferred, not tested:** below energy 0.4 the motion is regular (quasi-periodic), above it the pendulum wanders chaotically before and after its first flip; this scan observed flips only, not Lyapunov growth. **Consequence for defaults:** at 50 steps/s the first flip is typically 10 to 40 s away, so the module is slow as a control source; a larger default `speed` (100 to 200) or an energy near 0.7 to 0.9 is worth a look (T005, Matt).
- [x] T005 [MATT] Set the defaults from T004: `theta1`, `theta2` and `energy` (the default should tumble within seconds so the module is not a near-periodic swing out of the box; his call), and the `speed` default (50 is the proposal). DONE 2026-12-15 (Matt: "Energy 0.8, speed 100"). Defaults: **`energy` 0.8**, which sets `theta1` = `theta2` = `acos(1 - 2 x 0.8)` = 126.87 degrees (derived, not scanned separately) and **`speed` 100 steps/s**. From T004's table (observed at 50 steps/s: the 0.8 to 0.9 bin has 64% flipped by 15 s and a median first flip of 11.9 s), the first flip at 100 steps/s should typically come in about 6 s (inferred by halving, not run). `theta1` and `theta2` follow `energy`; their panel values at load are 126.87.
- [x] T006 [CLAUDE] `gen_golden.py` writing `golden.json`: float64 `pf_mirror` traces (states and the four sources) for five starts (calm, mid, energetic, near-inverted, both-zero) at 1, 10, 500, 5000 steps, plus one run that crosses the 1000 rad reduction (ADR-3). Record the tolerance chosen from a float64 run against itself at `DT`/2 (a convergence figure, not a machine epsilon). DONE 2026-12-15 (Claude, offline; `gen_golden.py` and `golden.json`, one `uv run` of a few seconds). Seven starts: calm (energy 0.2), near threshold (0.45), the default (0.8), near inverted (0.98), both zero, a moving start (0.7, -0.4, 1.5, -0.8), and a far start (1000.2 rad both, past the 1000 rad reduction, compared by sin and cos). **Deviation from the task text:** the tolerance is not a DT/2 convergence figure (that would measure the scheme, not engine against oracle, which share the scheme); it is 100 x the divergence of the oracle from a copy perturbed by 1e-15, floor 1e-9, per checkpoint. **Observed divergence from a 1e-15 start change, steps 1 / 10 / 500 / 5000:** calm 1e-15 / 1e-15 / 3e-15 / 1.5e-14; near threshold 1.1e-15 / 1.6e-15 / 4.6e-15 / 1.3e-6; default energy 0.8: 1e-15 / 1e-15 / 3.4e-14 / **3.0** (past its chaos horizon); near inverted 4.4e-13 at 500 and 1.1e-2 at 5000 (past); moving 2e-14 at 500 and 1.1e-4 at 5000 (tol 1.1e-2, marked unchecked); both zero and the far start stay at rounding. **Consequence (inferred from these runs):** at the default energy the trace is reproducible to rounding for about 500 steps (5 s at 100 steps/s) and loses all agreement with a rounding-perturbed twin somewhere before 5000 steps (50 s); so the cross-platform claim in the spec's NF-002 holds as a statement about a bounded step count, and the Node check asserts only the checkpoints marked `checked`. The perturbed twin of the far start moves by less than a float64 step at 1000 (its 1e-15 is below the spacing), so that case's tolerance is the 1e-9 floor.

**Checkpoint (reached 2026-12-15; T001 to T006 ticked)**: the plan's equations match the oracle's text; defaults and the tumble threshold are numbers; golden values exist. Committed; next is Phase 1 in a new session.

## Phase 1: Engine (stories 1, 3, 4, 6)

- [ ] T010 [CLAUDE] [US1] The check first: `pendulum_lfo_check.js` with the Max-js shim and a fake clock, plus `test_pendulum_lfo_engine.py` as the Python wrapper (the `test_lfo_engine.py` pattern: skip with a printed note if `node` is missing). Tests are written to fail before the engine exists.
- [ ] T011 [CLAUDE] [US1] `f_pendulum_lfo.js` skeleton: `anything` dispatch with a try/catch and a console line on a bad message, settings, `tick` with the 250 ms `dt` clamp, the accumulator and at most 64 steps per tick (ADR-2). Tests: `dt` clamp, the cap, `speed` 0 holds, the fraction carries across ticks.
- [ ] T012 [CLAUDE] [US1] The integrator (ADR-1) and ADR-3's angle handling. Tests: against `golden.json` at 1, 10, 500 and 5000 steps within T006's tolerance; the energy drift over 3000 steps; the reduction crossing leaves the dynamics unchanged; speeds clamped at +-60; both-zero start stays at rest.
- [ ] T013 [CLAUDE] [US1] [US2] The four sources and `map` (0 sin, 1 wrapped); `source` picks the float. Tests: the sin map at theta 0 is 0.5; the wrapped map at +-pi and across 2 pi; `tanh` speed encoding against the field's `STATE_WREF` formula; `source` out of range ignored with a console line.
- [ ] T014 [CLAUDE] [US4] The window (`depth`, `offset`) and `bipolar` on all four channels. Tests: depth 0 is a constant at `offset`; bipolar spans -1 to 1; the clamp holds.
- [ ] T015 [CLAUDE] [US3] `restart`, `theta1`, `theta2`, `energy` (ADR-6): each restarts, zeroes the step count and the speeds; `energy` sets both angles to `acos(1 - 2 energy)`; the readback of `energy` after a `theta` message equals the formula; two runs from the same start and the same ticks are identical.
- [ ] T016 [CLAUDE] [US1] `enable` and `bypass`: held state and last output, resumes with no jump (the first tick has `dt` 0). Outlet 1 list `a r g b` and outlet 2's `state`, `active`, `range` messages emitted in the documented order. Test the message contents (story 5's Verify, engine side).
- [ ] T017 [CLAUDE] [US6] Twin by two engines: start angles 1e-6 apart stay within 1e-3 for a first stretch and exceed 0.1 later; record the two step counts measured (not asserted beforehand).
- [ ] T018 [GO] `tests/run.sh -q tests/modules/f_pendulum_lfo/test_pendulum_lfo_engine.py`; record the count and the log path.

**Checkpoint**: Node check passes; the engine is the oracle's trace. Commit, then suggest a new session.

## Phase 2: Patcher shell (stories 1, 2)

- [ ] T020 [CLAUDE] [US1] `build_pendulum_lfo_patcher.py` writing `package/patchers/f_pendulum_lfo.maxpat`: `r draw` to `tick` gated by `enable`, `js f_pendulum_lfo.js`, float to outlet 1 (data), the pattr chain per control (`pattr f_pendulum_lfo_<name>` into `prepend <name>`, plus `prepend set` back, as `f_lfo`), loadbang defaults, the `bypass_toggle.js` pill. Follow the `maxpat-json-authoring` skill. Not opened in Max.
- [ ] T021 [CLAUDE] [US2] The texture stage: `setcell 0 0 val <src3> <src0> <src1> <src2>` into `jit.matrix 4 float32 1 1` into `jit.gl.texture vsynth @type float32 @adapt 1 @filter nearest` on outlet 0 (ADR-4).
- [ ] T022 [CLAUDE] [US1] [US3] [US4] The controls: `speed`, `energy`, `theta1`, `theta2`, `source` menu, `map` menu, `depth`, `offset`, `bipolar` switch; widget roles by the `vsynth-bpatcher` skill's `parameters-and-ui.md` "Widget roles and panel layout" (say which rule decides each control in this file).
- [ ] T023 [CLAUDE] Add `f_pendulum_lfo` to `tests/build/drift_baseline.json` (only after T001) and to `NOT_APPLICABLE` in `tests/contracts/test_module_contracts.py` (as `f_lfo`); run `tests/build/test_drift.py` and the contract test file.
- [ ] T024 [CLAUDE] `bench_pendulum_lfo_module.py` (the `bench_lfo_module.py` pattern; the `bench-test-authoring` skill first): the float and the texture agree (including bipolar), `restart` reproduces the start, held when disabled, no Max errors; register in `tests/lib/benchdeps.py`.
- [ ] T025 [GO] Run it (`tests/bench.sh -q tests/modules/f_pendulum_lfo/bench_pendulum_lfo_module.py`; Max must be foreground, Matt steps away, announce first). Record counts and the log path.
- [ ] T026 [MATT] Live look: the float moves at the set rate; the texture into a modulation inlet (R, then B) follows different values; settings survive a preset recall; two copies track and diverge. Record who observed what, and when.

**Checkpoint**: patcher builds, drift and contract tests pass, the bench is run. Commit, then suggest a new session.

## Phase 3: Display (story 5)

- [ ] T030 [CLAUDE] [US5] Engine side: `state`, `active`, `range`, `refresh` (done in T016; here the refresh after load and on a setting change).
- [ ] T031 [CLAUDE] [US5] `f_pendulum_lfo_display.js` (the `f_lfo_display.js` jsui as the model): P1, the four traces over history with a marker and an inactive look when disabled.
- [ ] T032 [CLAUDE] [US5] P2, the pendulum drawing (two arms, a short path behind the lower bob). May slip if the jsui costs more than expected (D5 reading).
- [ ] T033 [CLAUDE] Place the display in the panel through the builder script and connect outlet 2.
- [ ] T034 [MATT] Live look: the trace follows the float; the drawing's arms match the motion; record the redraw cost if visible.

**Checkpoint**: Commit, then suggest a new session.

## Phase 4: Registration and docs

- [ ] T040 [CLAUDE] Add `f_pendulum_lfo` to Routing / Mod in `src/f_modules/menu.py`, run `build/py.sh build/generate_menu.py --check` then without `--check`; add the provisional note to the `G-menu` row.
- [ ] T041 [CLAUDE] README Patches row (110 characters or fewer) and `build/py.sh build/generate_launch.py`; the `unbuilt` stub row `demo_f_pendulum_lfo` (Modules column `f_pendulum_lfo`) in the Demos table. If the module has any non-obvious third-party source, mark the Patches row per the notebook-reader note (`⚠ Status.` form) only if a status applies.
- [ ] T042 [CLAUDE] `docs/f-reference/f_pendulum_lfo.md` (interface, the four sources, the alpha-carries-data warning, the energy mapping, the step-count determinism limits, the twin recipe), an `docs/f-reference/module-inventory.md` row, a `docs/INDEX.md` line, and the provenance row (`docs/provenance.md`; the equations are our own, derived or recollected, level per its barometer).
- [ ] T043 [CLAUDE] `package/help/f_pendulum_lfo.maxhelp` with the `f-helpfile` skill (it must say what the module is for: a repeatable, never-settling control source; show the twin recipe). Not opened in Max; Matt's look is T045.
- [ ] T044 [CLAUDE] `build/py.sh build/preflight.py f_pendulum_lfo` (and `--tests`); record counts of ok, RED, exempt, owed and which `owed` lines remain.
- [ ] T045 [MATT] Helpfile look and the module's livelook; his word for what the notebook and README row say.
- [ ] T046 [GO] Reconcile per `CLAUDE.md` Claims (grep `gates.md`, `plan.md` and this file), update the START HERE block, then `tests/run.sh -q tests/build/test_gates.py`.

**Checkpoint**: Commit. Promotion to `.specify/stable/` is Matt's go.

## Phase 5: Twin inside the module (story 7, deferred)

- [ ] T050 [MATT] After the v1 look: decide the outlets (added or a mode) and the display (spec question 4). Write the story's Verify lines, then break this phase into tasks.
