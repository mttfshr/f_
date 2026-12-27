# Tasks: f_tf_hatch, Lines style

Spec: `spec_lines.md`. Plan: `plan_lines.md`. Created 2026-12-27 (Claude). Each record line says who observed what.

## Phase 0: spike

- [x] T097 Offline mock against hatch (Claude, NumPy, 2026-12-27; `spike/lines/offline_mock.py`).
- [x] T098 Codeboxes compile and grow lines on the GPU (Claude, codebox bench, 2026-12-27; `spike/lines/bench_stripes.py`, 1/1).
- [x] T099 Scratch patch with a live picture; Matt: "Good when moving" (live, 2026-12-27).
- [ ] T101 [US1] Cost probe: five idle passes at 1080p beside hatch's three. Go on, or fall back to a separate module.

## Phase 1: offline core

**Verify**: test: `tests/run.sh -q tests/modules/tf_hatch/test_tf_hatch_lines.py` -> all pass

- [ ] T102 [US2] `tf_hatch_lines_mirror.py`, one function per stage. Find the cause of the near-vertical zigzag and fix it.
- [ ] T103 [US2] Tests: direction and spacing on synthetic fields, defects without a seam, start from zero, restart, settling frames.
- [ ] T104 [US3] Tests: controls at both ends, non-square and tall grids, zero tensor, unconnected input. Commit.

## Phase 2: codeboxes

- [ ] T105 [US1 to US3] New codeboxes and the Style branch in E2 and E3 (`jit-gen-codebox` skill first).
- [ ] T106 Bench: each stage against the mirror at a non-square size; Strokes parity unchanged; cost at 1080p both styles. Commit.

## Phase 3: module

- [ ] T107 `definition.py`: stages, Style menu, panel swap, build; drift, contract, layout and render-size tests (`vsynth-bpatcher` skill first).
- [ ] T108 Module contract bench. Commit.
- [ ] T109 [US1, US2] Matt looks: old patches, camera, a wide frame.
- [ ] T110 [US3] Matt looks: each control in both styles.

## Phase 4: close-out

- [ ] T111 `docs/f-reference/f_tf_hatch.md`, module-inventory and `f_tensor_type.md` rows, provenance and Sources.
- [ ] T112 Helpfile, README row, demo note, reference pages and launcher regenerated; preflight report cited.
