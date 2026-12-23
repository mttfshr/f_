# Tasks: f_faraday

Spec: `spec.md`. Plan: `plan.md`. Created 2026-12-22 (Claude, offline). 
Commit at each checkpoint. Bench runs: announce first, Max in front, hold if Matt is using the machine. Each record line says who
observed what (offline by Claude, or live by Matt) and when. **[Matt]** marks a task that needs him.

## Phase 0: offline tests

**Verify**: command: the spike's limits print ok

- [ ] T001 Read and credit a source for the pattern equation, its square and hexagon terms, and the pitch-to-size law (`docs/provenance.md` first). Correct the mirror if they differ. Update Sources in `spec.md`. Blocks T006.
- [ ] T002 [US1, US3] `ideas/faraday_spike.py`: one step per frame (P-3) at 60 and 30 fps, against the limits already in the file (L1 to L6 and PLAYABLE).
- [ ] T003 [US1] Same file: 16:9 and 9:16 with P-5's scaling: wave size within 5% across and down. The highest pitch that still passes L5 sets the top of Pitch.
- [ ] T004 [US4] Same file: a picture as local loudness. Limit first: pattern strength inside bright areas at least 5 times that outside.
- [ ] T005 Record all of it here and in `ideas/faraday_waves.md`; settle P-3.
- [ ] CHECKPOINT: commit.

## Phase 1: mirror

**Verify**: test: `tests/run.sh -q tests/modules/faraday/test_faraday.py` -> all pass

- [ ] T006 [US1 to US5] `tests/modules/faraday/faraday_mirror.py`: the module's own stages in plan order, with the state kept in the spectrum.
- [ ] T007 [US1, US3] `tests/modules/faraday/test_faraday.py`: pattern within 1.5 s, new pitch within 2 s, flat within 2 s; squares and hexagons on four starts at 20 s; five minutes at every corner, bounded.
- [ ] T008 [US4, US5] Same file: T004's limit; slope against the height's own differences; Sway leaves the solver alone; 30 and 60 fps agree in growth time within 10%.
- [ ] CHECKPOINT: commit.

## Phase 2: codeboxes

**Verify**: command: `tests/bench.sh -q tests/modules/faraday/bench_faraday.py` -> all pass

- [ ] T009 `src/f_faraday/gen_dft.py`, from `src/f_ks/gen_dft.py`: the shared transform, unchanged.
- [ ] T010 [US1, US3, US4, US5] `src/f_faraday/codebox_pass.gen`, `codebox_spec.gen`, `codebox_real.gen`, `codebox_enc.gen` (`jit-gen-codebox` skill first).
- [ ] T011 `tests/modules/faraday/bench_faraday.py`, registered in `tests/lib/benchdeps.py` (`bench-test-authoring` skill first): each stage and one whole step against T006; the jolt gives a real picture (P-7); 600 frames bounded; cost of the whole chain at 1080p against 5 ms.
- [ ] CHECKPOINT: commit.

## Phase 3: module

**Verify**: command: `build/py.sh build/drift.py -v f_faraday` -> no drift; the contract bench passes

- [ ] T012 [US1 to US5] `src/f_faraday/definition.py`: chain, picture inlet, two outlets, `note`, `amp`, `hz`, Restart, panel, bypass black and neutral (`vsynth-bpatcher` skill first; message names from `f_chladni`). The `demo_faraday` stub row in `README.md` in the same change.
- [ ] T013 `tests/contracts/bench_modules.py` row and `tests/modules/faraday/bench_faraday_module.py`: a pattern stands within two seconds unconnected; `amp 0` goes flat; bypass is right on both outlets.
- [ ] CHECKPOINT: commit.
- [ ] T014 **[Matt]** [US1, US2] Unconnected; then notes from a keyboard, slow and fast.
- [ ] T015 **[Matt]** [US3, US4, US5] Square and Skew; a picture; the slope into `f_caustic`; Sway to the full flip; the panel. He sets defaults.
- [ ] T016 Two copies in one patch. Tuning goes back into `src/f_faraday/` and the mirror; tests rerun. Commit.

## Phase 4: close-out

**Verify**: command: `build/py.sh build/preflight.py f_faraday` -> no RED

- [ ] T017 `docs/f-reference/f_faraday.md`, two rows in `docs/f-reference/module-inventory.md`, the `docs/provenance.md` row. Credit the source read in T001.
- [ ] T018 `package/help/f_faraday.maxhelp` (`f-helpfile` skill). **[Matt]** opens it once.
- [ ] T019 README Patches row (110 characters) and `src/f_modules/menu.py` (Solvers is the proposal; the family is Matt's), then regenerate menu, launcher and reference pages. Verify: `tests/run.sh -q tests/build/test_launch.py`, `tests/run.sh -q tests/build/test_refpages.py`.
- [ ] T020 `module-preflight` skill; counts recorded here. Reconcile `gates.md` (`P-pattern-gen`), the root `.specify/plan.md` and this file.
- [ ] T021 **[Matt]** Go for `.specify/stable/f_faraday/`.

## Order

Phase 0 decides one step or two, so it blocks T006. T009 and T010 before T011. If T011 is over 5 ms, stop: Matt decides between a `gates.md` row and a 128 grid. T014 and T015 in one session.
