# Tasks: f_branch

Spec: `spec.md`. Plan: `plan.md`. Created 2026-12-22 (Claude, offline). 
Commit at each checkpoint. Bench runs: announce first, Max in front, hold if Matt is using the machine. Each record line says who
observed what (offline by Claude, or live by Matt) and when. **[Matt]** marks a task that needs him.

## Phase 0: probes in Max

- [ ] T001 Read a source for growth by space colonization, with its license (`docs/provenance.md` first). Update Sources in `spec.md`. Blocks T005.
- [x] T002 [US1] Probe patch in `scratch/branch/`, made by a script: 1,500 and 4,000 segments of varying width and brightness, packed as plan P-4 and drawn with P-5's depth. It reports values that do not match the exact answer, by pixel. Patch made 2026-12-23 (`.specify/max_probes/`, `draw_probe`), tested offline in a stand-in Max; run. **Passes: every one of 68,369 drawn values bit-exact, line and brightness wrong at 1 pixel at 4,000 segments** (`.specify/max_probes/draw_result_1.txt`, live run by Matt 2026-12-23, read by Claude).
- [x] T003 [US1] Same patch: `ideas/light_branches_speed.js` wrapped for `v8`, growing under a moving light and under a whole-frame flash. It logs script time per 5 s window with segment count. Patch made 2026-12-23 (`.specify/max_probes/`, `draw_probe`), tested offline in a stand-in Max; run. **Moving light, about 1,300 segments: growth .3 to .4 ms and mesh 1.1 once warm, but 3.3 ms and 1.1 in the first 15 s. Flashes, up to 7,140 segments: 2.2 ms together, slowest frame 38 ms in the first 5 s, then 8 to 9; 60 fps on average** (`.specify/max_probes/draw_result_1.txt`, live run by Matt 2026-12-23, read by Claude).
- [x] T004 **[Matt]** Runs it once. Claude reads the results, records them here and settles P-3 to P-5 against NF-001. 2026-12-23: P-3, P-4 and P-5 settled as planned (limited searches stay, for the slowest frame). NF-001 is met once warm (1.5 ms) and missed in the first 15 s (4.4 to 4.6 ms): see `docs/max-reference/v8_script_speed.md`.

## Phase 1: offline core

**Verify**: test: `tests/run.sh -q tests/modules/branch/test_branch.py` -> all pass

- [ ] T005 [US1, US3] `package/javascript/f_branch.js`: growth and pulling back tied to time (P-2), limited searches (P-3), any frame shape, cap with a message, default lights. No script globals inside loops. Small functions, one item per call (`docs/max-reference/v8_script_speed.md`).
- [ ] T006 [US2] Same file: `root`, `cut x y`, `cut`, `replant`, falling pieces (P-7).
- [ ] T007 [US1] `tests/modules/branch/test_branch.py`: at least 70% of bright points reached, at most 15% of tips in the dark, no growth in size over two minutes, on the three clips of `ideas/light_branches_spike.py`; the same at 30 and 60 fps.
- [ ] T008 [US2] Same file: no segment over 1.5 times its length while dragged; each move seen within 0.5 s and 40% within 3 s; 70% of bright points reached again within 2 s of a cut near the root.
- [ ] T009 [US3, US4] Same file: five minutes unconnected, never empty or still; both ends of every control, finite and under the cap; Speed 0 holds.
- [ ] T010 [US1, US5] `tests/modules/branch/branch_mirror.py`: line and tips from the script's own meshes, against the exact nearest segment; every tip has its dot.
- [ ] CHECKPOINT: commit.

## Phase 2: codeboxes

**Verify**: command: `tests/bench.sh -q tests/modules/branch/bench_branch.py` -> all pass

- [ ] T011 [US1, US5] `src/f_branch/codebox_pic.gen`, `codebox_line.gen`, `codebox_tips.gen` (`jit-gen-codebox` skill first).
- [ ] T012 `tests/modules/branch/bench_branch.py`, registered in `tests/lib/benchdeps.py` (`bench-test-authoring` skill first): each stage against T010 at a non-square size; GPU cost at 1080p against 5 ms.
- [ ] CHECKPOINT: commit.

## Phase 3: module

**Verify**: command: `build/py.sh build/drift.py -v f_branch` -> no drift; the contract bench passes

- [ ] T013 [US1 to US5] `src/f_branch/definition.py`: scene, picture inlet with two default lights, two outlets, messages, panel, bypass that stops growth (`vsynth-bpatcher` skill first). The `demo_branch` stub row in `README.md` in the same change.
- [ ] T014 `tests/contracts/bench_modules.py` row and `tests/modules/branch/bench_branch_module.py`: unconnected it draws and changes; bypass is black on both outlets and stops; a new frame shape starts over.
- [ ] CHECKPOINT: commit.
- [ ] T015 **[Matt]** [US1, US3] Unconnected; a light swept by hand; live video; 9:16.
- [ ] T016 **[Matt]** [US2] Drag, cut and replant from a controller, and a cut on a beat.
- [ ] T017 **[Matt]** [US4, US5] Every control, panel layout, the tips in another module. He sets defaults.
- [ ] T018 Two copies in one patch; script time and frame rate from the log against NF-001.
- [ ] T019 Tuning goes back into `src/f_branch/` and the mirror; tests rerun. Commit.

## Phase 4: close-out

**Verify**: command: `build/py.sh build/preflight.py f_branch` -> no RED

- [ ] T020 `docs/f-reference/f_branch.md`, two rows in `docs/f-reference/module-inventory.md`, the `docs/provenance.md` row. Credit the source read in T001.
- [ ] T021 `package/help/f_branch.maxhelp` (`f-helpfile` skill). **[Matt]** opens it once.
- [ ] T022 README Patches row (110 characters) and `src/f_modules/menu.py` (Patterns is the proposal; the family is Matt's), then regenerate menu, launcher and reference pages. Verify: `tests/run.sh -q tests/build/test_launch.py`, `tests/run.sh -q tests/build/test_refpages.py`.
- [ ] T023 `module-preflight` skill; counts recorded here. Reconcile `gates.md` (`P-pattern-gen`), the root `.specify/plan.md` and this file.
- [ ] T024 **[Matt]** Go for `.specify/stable/f_branch/`.

## Order

T002 and T003 go in one patch, so T004 is one session. T004 blocks T005. T006 follows T005. T012 needs T010 and T011. T015 to T017 in any order.
