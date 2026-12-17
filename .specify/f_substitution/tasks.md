# Tasks: f_substitution

Spec: `spec.md`. Plan: `plan.md`. Commit at each checkpoint. Bench runs need Matt's go and Max open
with `tests/bench/bench.maxpat`.

## Phase 0: sheet, codebox, numbers (blocking)

- [ ] T001 Offline sheet of all 256 rules (start A, 8 levels) as one image in `scratch/`. Matt looks:
      is it worth building, and which default rule?
- [ ] T002 `src/f_substitution/codebox_substitution.gen` per the plan.
- [ ] T003 NumPy mirror and `tests/modules/substitution/test_substitution.py` against a reference that
      expands the table literally; rules 150 and 112 against their bit formulas; a mutation check.
- [ ] T004 Drift checks offline: one bit per count, no flat rule after `c = 0`, no jump at the clock wrap.
- [ ] T005 `bench_substitution.py`: compiles (not black), all 256 rules and both starts, fixed time
      values with level step, two sizes (one not square), bypass black; register in `benchdeps.py`.
- [ ] T006 Cost at 1080p against 2 ms; record it here.

**Checkpoint**: T001 to T006.

## Phase 1: module (stories 1, 3)

- [ ] T007 `definition.py`: params, widgets, `vs_newTime` clock, `r draw`, bypass; build.
- [ ] T008 Menu entry (Patterns), README Patches row, Demos stub `demo_substitution`, launcher,
      `BYPASS_EXPECT`; offline contract and drift tests.
- [ ] T009 Preset recall (manual, Matt).

**Checkpoint**: loads and plays in Max (Matt).

## Phase 2: over time (story 2)

- [ ] T010 Matt watches level step and speed for a few minutes; tune ranges, defaults, layout.
- [ ] T011 Apply tuning; re-run mirror and bench.

## Phase 3: close

- [ ] T012 `docs/f-reference/f_substitution.md`, inventory rows, provenance row.
- [ ] T013 Helpfile (f-helpfile skill).
- [ ] T014 `module-preflight`; idea note, gates and handoff.
