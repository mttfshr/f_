# Tasks: f_slip

Spec: `spec.md`. Plan: `plan.md`. Created 2026-12-22 (Claude, offline). 
Commit at each checkpoint. Bench runs: announce first, Max in front, hold if Matt is using the machine. Each record line says who
observed what (offline by Claude, or live by Matt) and when. **[Matt]** marks a task that needs him.

## Phase 0: answers

- [x] T001 Read and credit a source on lock loops and on how a TV finds its rows (`docs/provenance.md` first). Update Sources in `spec.md`. Blocks T003. **Done 2026-12-23 (Claude, offline):** five sources credited; the loop and the slip-rate formula hold up, Pull's form and the vertical loop are ours (`spec.md`, "Checked against sources").
- [x] T002 **[Matt]** Yes, 2026-12-23. The rule question in plan P-2: a script that fills a small texture counts as control data and needs no new exception.

## Phase 1: offline core

**Verify**: test: `tests/run.sh -q tests/modules/slip/test_slip.py` -> all pass

- [ ] T003 [US1, US2, US3] `package/javascript/f_slip.js`: `Slip` ported (P-1), Detune table (P-5), `hit`, Roll, unwrapped rows (P-7), measured time. No script globals inside loops.
- [ ] T004 [US1, US3] `tests/modules/slip/test_slip.py` with `run_script.js`: same shifts as the Python; exactly still when locked; recovery range at least 10 to 1; 30 and 60 fps agree; the now-and-then zone at least 15% of Detune at Grip .5; D6 and D7 at Damping .5.
- [ ] T005 [US2] Same file: two pictures bend less than 30% alike; a black picture gives no pull; five minutes at every corner, finite.
- [ ] T006 [US1, US4] `tests/modules/slip/slip_mirror.py`: edge, move and map, including rows that pass a whole width.
- [ ] CHECKPOINT: commit.

## Phase 2: codeboxes

**Verify**: command: `tests/bench.sh -q tests/modules/slip/bench_slip.py` -> all pass

- [ ] T007 [US1, US2, US4] `src/f_slip/codebox_edge.gen`, `codebox_move.gen`, `codebox_map.gen` (`jit-gen-codebox` skill first).
- [ ] T008 `tests/modules/slip/bench_slip.py`, registered in `tests/lib/benchdeps.py` (`bench-test-authoring` skill first): each stage against T006 at a non-square size; GPU cost at 1080p against 2 ms.
- [ ] CHECKPOINT: commit.

## Phase 3: module

**Verify**: command: `build/py.sh build/drift.py -v f_slip` -> no drift; the contract bench passes

- [ ] T009 [US1 to US4] `src/f_slip/definition.py`: script and readback as raw boxes, two outlets, feedback pair, panel, bypass that passes the picture and stops the script (`vsynth-bpatcher` skill first). The `demo_slip` stub row in `README.md` in the same change.
- [ ] T010 `tests/contracts/bench_modules.py` row and `tests/modules/slip/bench_slip_module.py`: the strip read back equals the edge stage (P-3); locked at Pull 0 the output equals the input; bypass is exact, with outlet 1 at 0.5.
- [ ] T011 Two copies in one patch; script time from the log against 1 ms.
- [ ] CHECKPOINT: commit.
- [ ] T012 **[Matt]** [US1, US2] Hit it on a beat at low and high Grip; Pull and Feedback on live video.
- [ ] T013 **[Matt]** [US3, US4] Ride Detune and Roll; low Damping (P-6); the softness of slants at 60 fps; outlet 1 in another module; the panel. He sets defaults.
- [ ] T014 Tuning goes back into `src/f_slip/` and the mirror; tests rerun. Commit.

## Phase 4: close-out

**Verify**: command: `build/py.sh build/preflight.py f_slip` -> no RED

- [ ] T015 `docs/f-reference/f_slip.md`, two rows in `docs/f-reference/module-inventory.md`, the `docs/provenance.md` row. Credit the source read in T001.
- [ ] T016 `package/help/f_slip.maxhelp` (`f-helpfile` skill). **[Matt]** opens it once.
- [ ] T017 README Patches row (110 characters) and `src/f_modules/menu.py` (Warp is the proposal; the family is Matt's), then regenerate menu, launcher and reference pages. Verify: `tests/run.sh -q tests/build/test_launch.py`, `tests/run.sh -q tests/build/test_refpages.py`.
- [ ] T018 `module-preflight` skill; counts recorded here. Reconcile the root `.specify/plan.md` and this file.
- [ ] T019 **[Matt]** Go for `.specify/stable/f_slip/`.

## Order

T001 blocks T003. T002 blocks T009. T008 needs T006 and T007. T012 and T013 in one session.
