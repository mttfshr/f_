# Tasks: f_tf_tracer

Spec: `spec.md`. Plan: `plan.md`. Created 2026-12-30 (Claude, offline). Commit at each checkpoint. Bench runs: announce first, Max in front, hold if Matt is using the machine. Each record line says who observed what: offline by Claude, or live by Matt, with the date.

## Phase 0: probes (Block 0)

No module work until T004.

- [ ] T001 [US1] `tests/modules/tf_tracer/tracer_mirror.py`: author fields (from `tf_author_mirror.py`) averaged to grids of 48, 64, 96 and 128 on the long side; find singularities (plan P-2), trace from them (P-3, P-4). Record for each grid the position error and the worst angle between path and formula.
- [ ] T002 [US3] Same mirror on saved `f_nematic` and `f_tf_tensormap` fields (their mirrors): how many singularities, how many survive from one read to the next, how far paths move between reads.
- [ ] T003 [US1] Probe patch in `scratch/tracer/`: `codebox_field` at the chosen grid, `jit.gl.asyncread`, a `v8` that reads it, traces and logs ms per retrace and per frame in 5 s windows over five minutes. Also: values arrive unchanged and the right way up.
- [ ] T004 Record the answers here; settle grid size, the retrace interval (P-6) and whether story 3 stays in this version. Matt's go. Commit.

**Verify**: test: success criteria 1 and 2 of the spec on the chosen grid; manual: Matt runs the T003 patch once.

## Phase 1: offline core (Block 1)

**Verify**: test: `tests/run.sh -q tests/modules/tf_tracer/test_tracer.py` -> all pass

- [ ] T005 [US1] `package/javascript/f_tf_tracer.js`, math part: grid to `m`, finding, exits, tracing, duplicates, extra lines, dot motion and fade, vertices (plan P-1 to P-5, P-7, P-9).
- [ ] T006 [US1] `tests/modules/tf_tracer/run_script.js` and `test_tracer.py`: on author fields, paths within 2 degrees of the formula away from singularities; Loop and Delta within 1% of the frame height; one exit and three; 16:9, 1:1, 9:16.
- [ ] T007 [US1] Tests of the edges: an even grain (extra lines only), an all-zero grid (no dots), isotropic areas (no lines), more singularities than the cap, `extra` 0, every control at both ends.
- [ ] T008 Commit.

**Checkpoint**: the script draws the right paths from a grid, without Max.

## Phase 2: codeboxes (Block 2)

- [ ] T009 [US1, US2] `src/f_tf_tracer/codebox_field.gen`, `codebox_dots.gen`, `codebox_over.gen` (`jit-gen-codebox` skill first).
- [ ] T010 [US1, US2] `tests/modules/tf_tracer/bench_tracer.py`, registered in `tests/lib/benchdeps.py`: each stage against the mirror at a non-square size; GPU cost at 1080p (`bench-test-authoring` skill first). Commit.

**Verify**: test: `tests/bench.sh --changed -q`

## Phase 3: module (Block 3): stories 1 (P1) and 2 (P1)

**Independent test**: `f_tf_author` into inlet 0; then `f_tf_hatch` into inlet 1.

- [ ] T011 [US1, US2] `src/f_tf_tracer/definition.py`: two inlets, two outlets, the script, mesh and capture, panel (plan, Controls), bypass that stops the script (`vsynth-bpatcher` skill first). Build; drift, contract and layout tests offline.
- [ ] T012 [US2] `bench_tracer_module.py` and the module contract bench: outlet 0 the same with and without inlet 1; outlet 1 is the picture plus dots; bypass black on outlet 0 and inlet 1 on outlet 1; unconnected gives no dots. Commit.
- [ ] T013 [US1, US2] Matt looks: the author field beside the scratch patch; Hatch and Glyph into inlet 1; dragging points; dot size.

**Verify**: manual: Matt compares with `scratch/tensor_dots/` and patches a picture into inlet 1.

## Phase 4: moving and measured fields (Block 4): story 3 (P2)

- [ ] T014 [US3] Hold-still and the retrace interval in `package/javascript/f_tf_tracer.js` (plan P-5, P-6); test under node: on a saved moving field, the largest dot jump between frames, against a limit set before the run.
- [ ] T015 [US3] Matt looks: `f_nematic` and `f_tf_tensormap` into inlet 0; 60 fps with `f_tf_hatch`. Claude reads script time from the log against NF-001. Commit.

**Verify**: test: the jump limit; manual: Matt patches both sources.

## Phase 5: close-out (Block 5)

- [ ] T016 `docs/f-reference/f_tf_tracer.md`, module-inventory rows, `f_tensor_type.md` family table, provenance and Sources.
- [ ] T017 `package/help/f_tf_tracer.maxhelp` (`f-helpfile` skill), README row and demo stub row, Tensor family in `src/f_modules/menu.py` and `src/f_menubar/bar.py`; regenerate menu, launcher and reference pages.
- [ ] T018 Preflight report cited; Matt's helpfile look; move to `stable/` on Matt's go. Commit.

**Verify**: command: `build/py.sh build/preflight.py f_tf_tracer` -> 0 RED

## Order

Phase 0 blocks everything. Phases 1 to 3 give stories 1 and 2, usable with a set field. Phase 4 can be dropped or deferred at T004 without changing them.
