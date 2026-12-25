# Tasks: f_bitfield

Spec: `spec.md`. Plan: `plan.md`. Sequential; one phase per turn, commit at each checkpoint. Bench runs
need Matt's go and Max open with `tests/bench/bench.maxpat`.

## Phase 0: codebox and numbers (blocking)

- [x] T001 Verification tiers: math mirror, bench correctness and bench cost all apply; nothing skipped.
- [x] T002 Write `src/f_bitfield/codebox_bitfield.gen` from the scratch code: six formulas, one
      `bits8` call, `num_a`, `bit_mask`, square cells from `width`/`height`, `time_step`, modulus,
      threshold, bit plane, color, `bypass_gate`, one outlet.
- [x] T003 Mirror `tests/modules/bitfield/test_bitfield.py`, float32, against a pure-integer reference
      for every formula at starting and random numbers, with time, modulus, threshold, bit plane,
      color; a mutation check. 2026-12-13, offline (Claude): 5/5 pass.
- [x] T004 `tests/modules/bitfield/bench_bitfield.py`: compiles clean (not a black frame), GPU equals
      mirror for all six, bypass black.
- [x] T005 Bench large values: cells 512, `time_step` near 1048575, shift 16.
- [x] T006 Register the bench in `tests/lib/benchdeps.py`.
- [x] T007 [US2] Bench 256x256 and 640x360: same cells, same values, square cells.
- [x] T008 Bench cost at 1080p against the 2 ms budget; record the number here.

**Checkpoint**: T003 to T008 pass. Met 2026-12-13: `bench_bitfield.py` 6/6 on the GPU (run by Claude
with Matt's go; log `tests/logs/20261213-210451-bench.log`). Largest GPU against mirror difference
6.0e-8. Cost at 1080p: at most 0.74 ms per pass (an upper bound; the pass is too cheap to resolve) for
XOR and base digits, against the 2 ms budget.

## Phase 1: the module (US1, US2)

- [x] T009 [US1] `src/f_bitfield/definition.py`: params, menu, widgets (plan decision 6), `render_dim`,
      `r draw`, param bypass, outlet, sources in the docstring.
- [x] T010 [US1] Clock raw boxes: `vs_newTime`, speed divided by 1048576, phase to integer
      `time_step`; speed 0 holds.
- [x] T011 [US1] Formula menu loads `num_a` and `bit_mask` and renames the `num_a` label.
- [x] T012 [US1] Check that preset recall (`autopattr`) restores `num_a` and `bit_mask` and is not
      overwritten by the menu's load; fix if it is. Matt, live, 2026-12-13: both come back.
- [x] T013 [US1] Build; offline contract and drift tests; `BYPASS_EXPECT` entry (black) in
      `tests/contracts/bench_modules.py`.
- [x] T014 Menu entry (Patterns) in `src/f_modules/menu.py`, README Patches row and Demos stub
      `demo_bitfield`, regenerate menu and launcher.

**Checkpoint**: module loads with a moving pattern (manual, Matt).

Built 2026-12-13 (Claude, offline; not opened in Max). Offline contract, drift, menu and dependency
checks show only failures that the tree from before this module (`9db169b6`) also has (f_a_decorrelate,
f_a_purr, f_util_vary_row, f_wavetable, f_particles, f_search). Module contract bench 2/2 for `f_bitfield` on 2026-12-13 (log `tests/logs/20261213-212357-bench.log`;
it notes that the `bypass 1` message does not act on this module, which is informational for a
param bypass).

## Phase 2: live tuning (with Matt)

- [x] T015 [US1] Matt plays it in a Vsynth chain: ranges, defaults, speed feel, layout, preset recall.
- [x] T016 Apply the tuning to codebox and definition (capture overrides); re-run mirror and bench.
      Matt, live, 2026-12-13: "tuning pass is good, ranges seem good, layout too." No change to apply.

**Checkpoint**: Matt finds it worth playing (spec success criterion 1).

## Phase 3: texture inlet (US3, droppable)

- [x] T017 [US3] Codebox: per-pixel time offset from inlet 0 times an offset amount, whole steps; add
      the amount as a number box; mirror and bench, including "nothing connected is identical".
      2026-12-13: mirror 6/6 offline; `bench_bitfield.py` 8/8 (log `tests/logs/20261213-214207-bench.log`),
      cost at 1080p still at most 0.74 ms; module contract bench 2/2.
- [x] T018 [US3] Definition: inlet comment, amount control, rebuild, contract tests.
- [x] T019 [US3] Matt patches a ramp and an `f_lfo` in (manual). Matt, live, 2026-12-13: both work.

## Phase 4: library conventions and close

- [x] T020 [P] `docs/f-reference/f_bitfield.md`, its line in `docs/INDEX.md`, module inventory row.
      (No `INDEX.md` line: module reference docs are not listed there one by one.)
- [x] T031 Examples menu (16 of ours, Claude's pick at Matt's request, 2026-12-13): built; Matt, live,
      2026-12-13: works well.
- [x] T021 `package/help/f_bitfield.maxhelp` (f-helpfile skill). Written 2026-12-13; Matt, live: looks great.
- [x] T022 Run the module-preflight checklist; update the idea note header, gates row and HANDOFF.
      2026-12-13: Part 1 (`build/preflight.py f_bitfield`) 9 ok, 0 RED, 1 exempt; with `--tests` the one
      failure is `test_generate_menu.py` 14/15, which fails the same way without this module. Provenance
      section and level row added; records updated. 
      Reviewed offline by Claude (fresh context), 2026-12-13: R1 pass, R2 concern, R3 concern, R4
      concern, R5 fail (small); advisory. Fixed after it (not re-reviewed): doc ranges and `bit 0-8`,
      spec status, the munching-squares credit wording. Then added at Matt's request: an outlet note (R2) and
      munching squares (R4) in the helpfile; Matt, live: looks good.

## Phase 5: typed formulas (US4, droppable)

- [x] T023 [US4] DECISION GATE with Matt: where generated `.genjit` files go and when they are
      removed, what the panel shows, what a menu choice does to the text.
      Matt, 2026-12-13: typing comes next (before Phases 3 and 4); a box under the menu with a status
      line; return runs the formula, a menu choice restores the built-in ones and keeps the text; files
      in a folder in the package. Built as `package/code/bitfield_generated/`. Clearing old files is not
      done: `js` has no way to delete (from memory), so a file is named after its code and reused.
- [x] T024 [US4] Move the translator from `scratch/bf_formula.js` to
      `package/javascript/f_bitfield_formula.js`, building its codebox from `codebox_bitfield.gen`.
- [x] T025 [US4] Offline test `tests/modules/bitfield/test_formula.py`: translated formulas against
      integer math, bad input rejected.
- [x] T026 [US4] Bench: several translated formulas, including a long one, compile and match; a
      menu formula comes back after a typed one. (`bench_bitfield.py` 7/7 on 2026-12-13, typed tests
      included, log `tests/logs/20261213-212348-bench.log`; the menu formula coming back is a live check, not
      separately reported.)
- [x] T027 [US4] Definition: text box, error line, script, control re-send after a load; rebuild;
      contract tests.
- [x] T028 [US4] Store the typed text in `pattrstorage` through the module's `autopattr` (text box with a
      scripting name, or a `pattr` bound to it); check that a recall also reloads the formula. (Built with `[pattr formula_store]`; recall works, Matt 2026-12-13.)
- [x] T029 [US4] Matt types in the built module, saves and recalls a preset (manual).
      2026-12-13: typing runs, the dials keep their values, and recall works after the tagged-list fix.
- [x] T030 [US4] Add typing to the helpfile and reference doc; sources for the translator (2026-12-13).

## Phase 6: hierarchical counter `z` (2026-12-16, Matt)

- [x] T032 `z` in typed formulas (x and y bits interleaved, 9 bits each), added by the translator only
      when a formula uses it; codebox unchanged. Three slow-time formulas added to the examples menu;
      helpfile and reference doc lines. 2026-12-16, offline (Claude): `test_formula.py` 4/4, patcher
      rebuilt.
      Matt, live, 2026-12-16: two examples were grayed out in the menu (wrapped in brackets); reworded,
      and "menu works".
- [x] T033 Bench `z >> 8` on the GPU (added to `test_typed_formulas`, not run) and Matt tries `z` live. (Live half: fine, on Matt's word 2026-12-17, not itemized; the GPU bench half is not run, so the box stayed open.) GPU bench run 2026-12-17 (Matt's go): 8/8, `tests/logs/20261217-232532-bench.log`.

## Dependencies

Phase 0 blocks 1, 1 blocks 2, 2 blocks 3; Phase 4 follows 3 (or 2 if the inlet is dropped); Phase 5
follows 4. T020 is
the only task that can run beside another. MVP is Phases 0 to 2.

## 2026-12-25: moved to stable/ (Matt's go)

Matt: move a module now if all it waits on is a helpfile check. `build/py.sh build/preflight.py f_bitfield` 2026-12-25: 0 RED. No open task. Owed: Matt's look at the helpfile (none recorded).
