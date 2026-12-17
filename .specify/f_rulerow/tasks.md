# Tasks: f_rulerow

Spec: `spec.md`. Plan: `plan.md`. Commit at each checkpoint. Bench runs need Matt's go and Max open
with `tests/bench/bench.maxpat`.

## Phase 0: codebox and numbers (blocking)

- [x] T001 `src/f_rulerow/codebox_step.gen` and `codebox_view.gen` per the plan.
- [x] T002 NumPy mirror and `tests/modules/rulerow/test_rulerow.py`: all 256 rules, wrap and off,
      event counts (no double step), rule change keeps old rows, seed hash, a 36000-row run.
- [x] T003 `bench_rulerow.py`: compiles, one step for all rules, a few hundred steps, reset and spark,
      state channels survive the loop; register in `benchdeps.py`.
      _Claude, live bench, 2026-12-16: 8/8, `tests/logs/20261216-232245-bench.log`._
- [x] T004 Cost at 1080p against 2 ms; record it here.
      _At most 1.00 ms: step (512x512) 0.25 + view (1080p) 0.75, both upper bounds (the passes fit inside the
      frame overhead); the hold copy is not included. Same log._

**Checkpoint**: T001 to T004.

T002, offline (Claude, 2026-12-16): 8/8. State note: A holds the reset count plus 2, not the bare count,
so a fresh texture reading 0 or 1 cannot look already seeded.

## Phase 1: module (stories 1, 2)

- [x] T005 `definition.py`: three-stage chain, clock, `r draw`, bypass on `view`; build.
- [x] T006 Menu entry (Patterns), README Patches row, Demos stub `demo_rulerow`, launcher,
      `BYPASS_EXPECT`; offline contract and drift tests.
      _Claude, offline, 2026-12-16: contracts 9/9, drift 16/16. Four step Params are known issues until T007._

**Checkpoint**: rows scroll in Max and a rule change leaves a section (Matt).

## Phase 2: start and size (stories 3, 4)

- [ ] T007 Reset, spark, seed and edge controls; `cells` change restarts.
      _2026-12-16: reset and spark built early, spark flipping the cell (spec D3); both work
      (Matt, live, 2026-12-16). Open: seed, edge, `cells` restart._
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
