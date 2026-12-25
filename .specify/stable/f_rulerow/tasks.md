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

- [x] T007 Reset, spark, seed and edge controls; `cells` change restarts.
      _2026-12-16: reset and spark built early, spark flipping the cell (spec D3); both work
      (Matt, live, 2026-12-16). Seed, edge and the restart
      on a `cells` change added the same day (patcher wiring only); all work (Matt, live, 2026-12-16)._
- [x] T008 Bench at two sizes, one not square.
      _In the T003 run: `test_view`, 256 x 256 and 640 x 360._
- [x] T009 Matt plays it; tune speed, defaults, layout, preset recall.
      _"Passes as is" (Matt, live, 2026-12-16): nothing changed._

## Phase 3: texture seed (story 5)

- [x] T010 Second input on `step` with its `vs_inState` flag; middle row, threshold 0.5 luma; unpatched
      falls back to the single cell. Mirror and bench.
      _Built 2026-12-16; mirror 10/10 (Claude, offline); bench 9/9, `tests/logs/20261216-234008-bench.log` (textures
      at least as wide as the row, 64 cells up; a magnified one is blended by the GPU and not modeled). Spark flips the sampled cells (spec D4)._
- [x] T011 Matt patches an image and a ramp.
      _Both work (Matt, live, 2026-12-16; also covers opening the helpfile)._

## Phase 4: close

- [x] T012 Reference doc, inventory rows, provenance row.
- [x] T013 Helpfile.
      _Written 2026-12-16; works (Matt, live)._
- [x] T014 `module-preflight`; idea note, gates and handoff.
      _2026-12-16: `build/py.sh build/preflight.py f_rulerow`: 10 ok, 0 RED, 0 exempt, 3 owed (two live looks;
      unlinked sources to confirm by eye). Idea note, gates and handoff updated. Live looks done (Matt). Open: the
      fresh-context text review (preflight 2a), not run. Module contract bench passed 2026-12-17
      (`BENCH_MODULES=f_rulerow`, `tests/logs/20261217-083112-bench.log`)._
      _2026-12-17 `preflight.py f_rulerow --tests`: 11 ok, 0 RED, 0 exempt, 5 owed (two live looks, both done by
      Matt 2026-12-16; both benches, run; 3 unlinked sources, covered by the doc on reading). First run was RED:
      the menu size table still had the 90 px panel; regenerated._
      _Reviewed offline by Claude (fresh context, Sonnet), 2026-12-17: R1 pass, R2 concern, R3 fail, R4 pass, R5
      concern. R3: the spec header still says not built. R5: the helpfile Spark line promises more than the doc
      (a restart under every rule; says nothing of the texture-seed flip). R2: the output comment is generic.
      Also: spec D4 still says Matt to confirm. Advisory, Matt decides. Report not saved._
      _2026-12-17, Matt's go: spec header (R3) and helpfile Spark line (R5) fixed; glyphs added under the three
      dials (`rule_bits`, `speed_arrow`, `cell_count`), panel 144 px. Looks right (Matt, live, 2026-12-17)._

## 2026-12-25: moved to stable/ (Matt's go)

Matt: move a module now if all it waits on is a helpfile check. `build/py.sh build/preflight.py f_rulerow` 2026-12-25: 0 RED. T014 ticked: everything under it was already recorded as done. Helpfile look passed 2026-12-16.
