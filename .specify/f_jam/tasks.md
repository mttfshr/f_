# Tasks: f_jam

Spec: `spec.md`. Plan: `plan.md`. Created 2026-12-21 (Claude, offline). Commit at each checkpoint. Bench runs: announce first, Max in front, hold if Matt is using the machine; one after the codeboxes, one after the module. Each record line says who observed what: offline by Claude, or live by Matt, with the date.

## Phase 0: spike answers still owed (Matt, live)

- [ ] T001 [US1] In `scratch/jammed/jammed_grains_field.maxpat`: frame rate at 1,500 and 3,000 discs with Push 30, and whether Flip Y was needed. If the rate is well below the gravity patch, revisit the default Count.

## Phase 1: offline core (Block 1)

**Verify**: test: `tests/run.sh -q tests/modules/jam/test_jam.py` -> all pass

- [ ] T002 [US1, US3] `package/javascript/f_jam.js`: layout for any aspect, gravity turn, force lookup, and the position, scale and color matrices, with the math in plain functions.
- [ ] T003 [US1, US3] `test_jam.py`, script part: layouts have no overlaps and stay in frame across Count, Fill, Size mix and aspect; forces point the right way on a known field; a black field gives zero force.
- [ ] T004 [US4] `jam_mirror.py`: capture, flood, center map and disc picture. Test the map against a brute-force nearest-edge answer for 1, 200 and 1,000 mixed discs, clumped and spread. Set the allowed error first, since jump flooding is approximate.
- [ ] T005 [US5] Same files: density stages; a full pack reads near its covered share, an empty frame reads 0, Spread keeps the average.
- [ ] T006 Commit.

## Phase 2: codeboxes (Block 2)

- [ ] T007 [US4] `codebox_flood.gen` and `codebox_comp.gen`, from the mirror (`jit-gen-codebox` skill first).
- [ ] T008 [US5] `codebox_cov.gen`, `codebox_blur.gen`, `codebox_dens.gen`.
- [ ] T009 `bench_jam.py`, registered in `tests/lib/benchdeps.py`: each stage against the mirror at a non-square size, and GPU cost at 1080p with the full pass count (`bench-test-authoring` skill first). Commit.

## Phase 3: module (Block 3)

- [ ] T010 [US4] Probe patch in `scratch/jammed/`: centers through `jit.gl.multiple` color into a float32 capture, compared with the script's own numbers (plan D-1). Matt opens it.
- [ ] T011 [US1 to US5] `definition.py` and `jam_scene.py`: scene, walls that follow `r dim`, three outlets, panel, bypass. Build; drift and contract tests offline.
- [ ] T012 Module contract bench. Commit.
- [ ] T013 [US1, US2, US3, US5] Matt looks: unconnected pile with Turn; vortex and fluid fields; the material controls; density; bypass; a 9:16 frame.
- [ ] T014 Matt looks: two instances in one patch; frame rate at the default Count in a normal patch; the Push limit.

## Phase 4: first reader (Block 4)

- [ ] T015 [US4] Matt decides the reader (plan, Block 4: `f_vf_seeds` input recommended). Open its code and confirm the change fits before starting.
- [ ] T016 [US4] Build it, with its existing behavior unchanged when no map is connected (its current tests and bench pass).
- [ ] T017 [US4] Matt looks: marks ride the discs through a jam and a slip.

## Phase 5: close-out (Block 5)

- [ ] T018 `docs/f-reference/f_jam.md`, module-inventory rows, provenance and Sources.
- [ ] T019 Helpfile (`f-helpfile` skill), README row and demo stub row, menu entry, launcher and reference pages regenerated.
- [ ] T020 Preflight report cited; Matt's helpfile look; move to `stable/` on Matt's go.
