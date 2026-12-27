# Tasks: f_tf_stripes

Spec: `spec.md`. Plan: `plan.md`. Created 2026-12-27 (Claude). Each record line says who observed what.

## Phase 0: spike (done)

- [x] T001 Offline mock against hatch (Claude, NumPy, 2026-12-27; `spike/offline_mock.py`).
- [x] T002 Codeboxes compile and grow stripes on the GPU (Claude, codebox bench, 2026-12-27; `spike/bench_stripes.py`, 1/1).
- [x] T003 Scratch patch with a live picture; Matt: "Good when moving" (live, 2026-12-27).

## Phase 1: offline core

**Verify**: test: `tests/run.sh -q tests/modules/tf_stripes/test_tf_stripes.py` -> all pass

- [ ] T004 [US1] `tf_stripes_mirror.py`, one function per stage. Find the cause of the near-vertical zigzag and fix it.
- [ ] T005 [US1, US2] Tests: direction and spacing on synthetic fields, defects without a seam, start from zero, restart, settling frames.
- [ ] T006 [US3] Tests: controls at both ends, non-square and tall grids, zero tensor, unconnected input. Commit.

## Phase 2: codeboxes

- [ ] T007 [US1 to US3] Codeboxes (`jit-gen-codebox` skill first).
- [ ] T008 `bench_tf_stripes.py`, registered in `tests/lib/benchdeps.py`: each stage against the mirror at a non-square size; cost at 1080p against 2 ms. Commit.

## Phase 3: module

- [ ] T009 `definition.py`, panel, build; drift, contract, layout and render-size tests (`vsynth-bpatcher` skill first).
- [ ] T010 Module contract bench. Commit.
- [ ] T011 [US1, US2] Matt looks: camera, a wide frame, defaults.
- [ ] T012 [US3] Matt looks: each control.

## Phase 4: close-out

- [ ] T013 `docs/f-reference/f_tf_stripes.md`, module-inventory and `f_tensor_type.md` rows, provenance and Sources.
- [ ] T014 Helpfile, README row, demo stub row, menu family, launcher and reference pages.
- [ ] T015 Preflight report cited; Matt's helpfile look; move to `stable/` on Matt's go.
