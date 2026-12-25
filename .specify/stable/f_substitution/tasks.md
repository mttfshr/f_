# Tasks: f_substitution

Spec: `spec.md`. Plan: `plan.md`. Commit at each checkpoint. Bench runs need Matt's go and Max open
with `tests/bench/bench.maxpat`.

## Phase 0: sheet, codebox, numbers (blocking)

- [x] T001 Offline sheet of all 256 rules (start A, 8 levels) as one image in `scratch/`. Matt looks:
      is it worth building, and which default rule?
      Sheets made 2026-12-16 (Claude): `scratch/substitution/rules_start_a.png` (256 cells) and
      `rules_start_a_32cells.png`, by `sheet.py` beside them. Matt, 2026-12-16: "Build it at 64" (default cells 64; levels 6 is Claude's, to go with it).
- [x] T002 `src/f_substitution/codebox_substitution.gen` per the plan.
- [x] T003 NumPy mirror and `tests/modules/substitution/test_substitution.py` against a reference that
      expands the table literally; rules 150 and 112 against their bit formulas; a mutation check.
- [x] T004 Drift checks offline: one bit per count, no flat rule after `c = 0`, no jump at the clock wrap.
- [x] T005 `bench_substitution.py`: compiles (not black), all 256 rules and both starts, fixed time
      values with level step, two sizes (one not square), bypass black; register in `benchdeps.py`.
- [x] T006 Cost at 1080p against 2 ms; record it here.

**Checkpoint**: T001 to T006.

Built 2026-12-16 (Claude, offline; not opened in Max). `test_substitution.py` 5/5
(`tests/logs/20261216-223218-offline.log`). Where a flat rule is skipped the drift changes two bits and then
none, not one per count. Bench 6/6 on the GPU,
2026-12-16 (Claude, with Matt's go; `tests/logs/20261216-223355-bench.log`): GPU against mirror 0 in every
case, all 512 rule and start pairs; cost at 1080p 1.37 ms per pass (9 levels, moving clock) against 2 ms. Preflight: drift ok; doc, helpfile,
provenance and carryover RED (Phase 3).

## Phase 1: module (stories 1, 3)

- [x] T007 `definition.py`: params, widgets, `vs_newTime` clock, `r draw`, bypass; build.
- [x] T008 Menu entry (Patterns), README Patches row, Demos stub `demo_substitution`, launcher,
      `BYPASS_EXPECT`; offline contract and drift tests.
- [x] T009 Preset recall (manual, Matt). Fine, on Matt's word 2026-12-17 (not itemized).

**Checkpoint**: loads and plays in Max (Matt). Met 2026-12-16, live by Matt: "look passes. i love it"
(settings and preset recall not itemized; T009 stays open).

## Phase 2: over time (story 2)

_2026-12-17, Matt's go: glyphs under the three dials (`two_blocks`, `speed_arrow`, `cell_count`), second row
moved down 4 px. Looks right (Matt, live, 2026-12-17)._

- [x] T010 (closed 2026-12-25, Matt: defaults are fine; ranges and layout stay) Matt watches level step and speed for a few minutes; tune ranges, defaults, layout.
- [x] T011 (closed 2026-12-25, Matt: nothing to apply) Apply tuning; re-run mirror and bench.

## Phase 3: close

- [x] T012 `docs/f-reference/f_substitution.md`, inventory rows, provenance row.
- [x] T013 Helpfile (f-helpfile skill).
- [x] T014 `module-preflight`; idea note, gates and handoff.
      2026-12-16: preflight 9 ok, 0 RED, 1 exempt, 3 owed (source carryover by eye; live look of the
      helpfile; the module's live-look line, which Matt has passed). Helpfile not opened in Max.

## 2026-12-25: moved to stable/ (Matt's go)

Matt, chat, 2026-12-25: "move all the quick look modules to stable, the defaults are fine". He did not itemize a look per module. No open task. No helpfile look is recorded.
