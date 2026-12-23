# Tasks: f_firefly

Spec: `spec.md`. Plan: `plan.md`. Created 2026-12-22 (Claude, offline). 
Commit at each checkpoint. Bench runs: announce first, Max in front, hold if Matt is using the machine. Each record line says who
observed what (offline by Claude, or live by Matt) and when. **[Matt]** marks a task that needs him.

## Phase 0: offline gaps

**Verify**: command: the spike's limits print ok

- [ ] T001 Read and credit a source for clocks that push each other when they fire (`docs/provenance.md` first). Update Sources in `spec.md`. Blocks T004.
- [ ] T002 [US1, US2] `.specify/f_firefly/spike/nudge_guard.py`: Rate 4 at 60 fps; 30 fps with split steps (P-3); Spread 0 with pull and push. Limits first: the same grouped measure as story 1. If Rate 4 fails, find the highest Rate that passes.
- [ ] T003 [US2] Same file: Balance from 0 to 1 breaks the lock within two seconds on 12 seeds, which the spec says is not measured.
- [ ] CHECKPOINT: commit.

## Phase 1: engine

**Verify**: test: `tests/run.sh -q tests/modules/f_firefly/test_firefly_engine.py` -> all pass

- [ ] T004 [US1, US2, US3] `package/javascript/f_firefly.js`: `rung()` ported, split steps, guard, `scatter`, `nudge`, bypass that holds, output order (P-4).
- [ ] T005 [US1, US2] `tests/modules/f_firefly/firefly_check.js`, `firefly_mirror.py` and `test_firefly_engine.py`: same firings as the mirror from the same start at six settings; the grouped measure at the defaults; ten minutes with no lock and no silence over 4 periods.
- [x] T006 **[Matt]** 2026-12-23: yes to listing `f_firefly` as out of scope in `tests/build/drift_baseline.json`, as `f_lfo` is.
- [ ] T007 [US3, US4] Same tests: `scatter` spreads evenly; `nudge` pulls; a 2 s stall gives no burst; count, bangs, texture in that order; texture values equal the clocks'.
- [ ] CHECKPOINT: commit.

## Phase 2: module

**Verify**: command: `tests/bench.sh -q tests/modules/f_firefly/bench_firefly_module.py` -> all pass

- [ ] T008 [US1] `package/javascript/f_firefly_display.js`: the ring of eight (P-7).
- [ ] T009 [US1 to US4] `src/f_firefly/build_firefly_patcher.py`, from `src/f_lfo/build_lfo_patcher.py` (`vsynth-bpatcher` and `maxpat-json-authoring` skills first; read the first one's `references/signal-model.md`). The `demo_firefly` stub row in `README.md` in the same change.
- [ ] T010 `tests/modules/f_firefly/bench_firefly_module.py` (`bench-test-authoring` skill first): texture channels in the right order (P-5), bypass holds and sends nothing, two copies differ, script time against 0.2 ms.
- [ ] CHECKPOINT: commit.
- [ ] T011 **[Matt]** [US1, US2] Eight sounds, or eight pictures, for ten minutes; sweep Coupling and Balance.
- [ ] T012 **[Matt]** [US3, US4] `scatter` and `nudge` on a beat; the texture into a module; the panel. He sets defaults.
- [ ] T013 Tuning goes back into the script and the mirror; tests rerun. Commit.

## Phase 3: close-out

**Verify**: command: `build/py.sh build/preflight.py f_firefly` -> no RED

- [ ] T014 `docs/f-reference/f_firefly.md`, two rows in `docs/f-reference/module-inventory.md`, the `docs/provenance.md` row. Credit the source read in T001.
- [ ] T015 `package/help/f_firefly.maxhelp` (`f-helpfile` skill). **[Matt]** opens it once.
- [ ] T016 README Patches row (110 characters) and `src/f_modules/menu.py` (beside `f_lfo` is the proposal; the family is Matt's), then regenerate menu, launcher and reference pages. Verify: `tests/run.sh -q tests/build/test_launch.py`, `tests/run.sh -q tests/build/test_refpages.py`.
- [ ] T017 `module-preflight` skill; counts recorded here. Reconcile the root `.specify/plan.md` and this file.
- [ ] T018 **[Matt]** Go for `.specify/stable/f_firefly/`.

## Order

T001 and T002 block T004. T006 blocks T009, not the engine. T008 before T009. T011 and T012 in one session.
