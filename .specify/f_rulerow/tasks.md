# Tasks: f_rulerow

Spec: `spec.md`. Plan: `plan.md`. Commit at each checkpoint. Bench runs need Matt's go and Max open
with `tests/bench/bench.maxpat`.

## Phase 0: codebox and numbers (blocking)

- [ ] T001 `src/f_rulerow/codebox_step.gen` and `codebox_view.gen` per the plan.
- [ ] T002 NumPy mirror and `tests/modules/rulerow/test_rulerow.py`: all 256 rules, wrap and off,
      event counts (no double step), rule change keeps old rows, seed hash, a 36000-row run.
- [ ] T003 `bench_rulerow.py`: compiles, one step for all rules, a few hundred steps, reset and spark,
      state channels survive the loop; register in `benchdeps.py`.
- [ ] T004 Cost at 1080p against 2 ms; record it here.

**Checkpoint**: T001 to T004.

## Phase 1: module (stories 1, 2)

- [ ] T005 `definition.py`: three-stage chain, clock, `r draw`, bypass on `view`; build.
- [ ] T006 Menu entry (Patterns), README Patches row, Demos stub `demo_rulerow`, launcher,
      `BYPASS_EXPECT`; offline contract and drift tests.

**Checkpoint**: rows scroll in Max and a rule change leaves a section (Matt).

## Phase 2: start and size (stories 3, 4)

- [ ] T007 Reset, spark, seed and edge controls; `cells` change restarts.
- [ ] T008 Bench at two sizes, one not square.
- [ ] T009 Matt plays it; tune speed, defaults, layout, preset recall.

## Phase 3: texture seed (story 5)

- [ ] T010 Second input on `step` with its `vs_inState` flag; middle row, threshold 0.5 luma; unpatched
      falls back to the single cell. Mirror and bench.
- [ ] T011 Matt patches an image and a ramp.

## Phase 4: close

- [ ] T012 Reference doc, inventory rows, provenance row.
- [ ] T013 Helpfile.
- [ ] T014 `module-preflight`; idea note, gates and handoff.
