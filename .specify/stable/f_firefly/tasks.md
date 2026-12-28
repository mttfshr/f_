# Tasks: f_firefly

Spec: `spec.md`. Plan: `plan.md`. Created 2026-12-22 (Claude, offline). 
Commit at each checkpoint. Bench runs: announce first, Max in front, hold if Matt is using the machine. Each record line says who
observed what (offline by Claude, or live by Matt) and when. **[Matt]** marks a task that needs him.

## Phase 0: offline gaps

**Verify**: command: the spike's limits print ok

- [x] T001 Read and credit a source for clocks that push each other when they fire (`docs/provenance.md` first). Update Sources in `spec.md`. Blocks T004. 2026-12-23 (Claude, offline): Mirollo and Strogatz 1990 has our pull rule exactly; credit it.
- [x] T002 [US1, US2] `.specify/stable/f_firefly/spike/nudge_guard.py`: Rate 4 at 60 fps; 30 fps with split steps (P-3); Spread 0 with pull and push. Limits first: the same grouped measure as story 1. If Rate 4 fails, find the highest Rate that passes. 2026-12-23 (Claude, offline): Rate .25 to 4 passes (neighbors together 54 to 59%, against 10 to 20% with Coupling 0); 24, 30, 50, 120 and uneven 60 fps pass, within 2 points of 60. Spread 0 passes. Spread .02 and .1 miss one limit: groups form but trade members less than once in 10 s (0.4 and 0.7). Rate under .25 not run.
- [x] T003 [US2] Same file: Balance from 0 to 1 breaks the lock within two seconds on 12 seeds, which the spec says is not measured. 2026-12-23 (Claude, offline): passes, 1.4 s at worst at Spread 0, .2 and .5. First run missed on 3 of 36 starts (up to 19.8 s): eight clocks firing on one step never push each other. New rule: then each starts its next cycle ahead by a fixed small share, at most .1 of a period.
- [x] CHECKPOINT: commit.

## Phase 1: engine

**Verify**: test: `tests/run.sh -q tests/modules/f_firefly/test_firefly_engine.py` -> all pass

- [x] T004 [US1, US2, US3] `package/javascript/f_firefly.js`: `rung()` ported, split steps, guard, `scatter`, `nudge`, bypass that holds, output order (P-4). Done (Claude, offline, 2026-12-27): also a `phases` message (eight start places), for the tests; `scatter` and `nudge` sent during bypass are ignored; script outlet 10 feeds the display.
- [x] T005 [US1, US2] `tests/modules/f_firefly/firefly_check.js`, `firefly_mirror.py` and `test_firefly_engine.py`: same firings as the mirror from the same start at six settings; the grouped measure at the defaults; ten minutes with no lock and no silence over 4 periods. Done (Claude, offline, 2026-12-27): 22/22 (`tests/logs/20261227-221046-offline.log`); grouped, neighbors 53 to 56% on three starts, longest silence 1.66 periods.
- [x] T006 **[Matt]** 2026-12-23: yes to listing `f_firefly` as out of scope in `tests/build/drift_baseline.json`, as `f_lfo` is.
- [x] T007 [US3, US4] Same tests: `scatter` spreads evenly; `nudge` pulls; a 2 s stall gives no burst; count, bangs, texture in that order; texture values equal the clocks'. Done (Claude, offline, 2026-12-27): in the same run; nudge 4.7 times chance on the beat. Not run in Max.
- [x] CHECKPOINT: commit.

## Phase 2: module

**Verify**: command: `tests/bench.sh -q tests/modules/f_firefly/bench_firefly_module.py` -> all pass

- [x] T008 [US1] `package/javascript/f_firefly_display.js`: the ring of eight (P-7). Done (Claude, offline, 2026-12-27): syntax check only; not seen drawn in Max.
- [x] T009 [US1 to US4] `src/f_firefly/build_firefly_patcher.py`, from `src/f_lfo/build_lfo_patcher.py`. Done (Claude, offline, 2026-12-27): patcher built; drift entry, menu, menu bar, README row, launcher and reference page registered (the tests need every shipped patcher filed, so that part of T016 came early; beside `f_lfo`, the family is still Matt's); `demo_firefly` stub in `.specify/demos/status.md` (not README). Panel: Rate, Coupling, Balance dials, Spread number box, Scatter and Nudge buttons, ring, bypass (Claude's choice). Offline tests green except the `f_mobius` one. Preflight 4 RED, all close-out work (doc, helpfile, provenance, carryover). Not opened in Max.
- [x] T010 `tests/modules/f_firefly/bench_firefly_module.py`: texture channels in the right order (P-5), bypass holds and sends nothing, two copies differ, script time against 0.2 ms. Done (Claude, live in Max, 2026-12-27): 1/1; channels right, bangs match the count, bypass holds, copies differ, .025 ms a tick with texture, bangs and display (an upper bound on the script). Listed as a module bench in `tests/bench.sh` and `tests/lib/benchdeps.py`. Module contract bench not run.

Added after T010 (Matt, 2026-12-27): a Clocks menu (8, 12, 16) and outlet 10, the number of every clock that fires (spec D2, D3). Engine check passes with 12 and 16 (same firings as the mirror); module bench 1/1 live in Max (Claude), 0.021 ms a tick at most with 16 clocks among the jobs. The panel was seen once with 16 dots; how 12 or 16 sound or feel is not judged.

Live (Matt, 2026-12-27), on the play patch: "works great -- keep 12 and 16". Which looks he played is not recorded; T011 and T012 are not ticked.
- [x] CHECKPOINT: commit.
- [x] T011 **[Matt]** [US1, US2] Eight sounds, or eight pictures, for ten minutes; sweep Coupling and Balance. Ticked on Matt's word (2026-12-27, "close it out"); the sweep and its length are not recorded.
- [x] T012 **[Matt]** [US3, US4] `scatter` and `nudge` on a beat; the texture into a module; the panel. He sets defaults. Ticked on Matt's word (2026-12-27); defaults unchanged. Which parts he tried is not recorded.
- [x] T013 Tuning goes back into the script and the mirror; tests rerun. Commit. Nothing to change: defaults kept.

## Phase 3: close-out

**Verify**: command: `build/py.sh build/preflight.py f_firefly` -> no RED

- [x] T014 `docs/f-reference/f_firefly.md`, two rows in `docs/f-reference/module-inventory.md`, the `docs/provenance.md` row. Credit the source read in T001. Done (Claude, 2026-12-27); `docs/provenance.md` row Green.
- [x] T015 `package/help/f_firefly.maxhelp` (`f-helpfile` skill). **[Matt]** opens it once. Built (Claude, 2026-12-27) and seen open in Max by Claude, nothing clipped; Matt, 2026-12-27, asked whether the helpfile is good: "Good, move it".
- [x] T016 README Patches row (110 characters) and `src/f_modules/menu.py` (beside `f_lfo` is the proposal; the family is Matt's), then regenerate menu, launcher and reference pages. Verify: `tests/run.sh -q tests/build/test_launch.py`, `tests/run.sh -q tests/build/test_refpages.py`. Done (registration at T009; README row reworded with the Clocks menu); family beside `f_lfo` unchanged.
- [x] T017 `module-preflight` skill; counts recorded here. Reconcile the root `.specify/plan.md` and this file. Done (Claude, offline, 2026-12-27): `build/py.sh build/preflight.py f_firefly --tests`: 10 ok, 0 RED, 1 exempt (drift), 5 owed (bench, two live looks, sources without a link); log `tests/logs/20261227-225411-offline.log`. Fresh-context text review (preflight 2a) not run.
- [x] T018 **[Matt]** Go for `.specify/stable/f_firefly/`. Given (Matt, 2026-12-27) and moved.

## Order

T001 and T002 block T004. T006 blocks T009, not the engine. T008 before T009. T011 and T012 in one session.
