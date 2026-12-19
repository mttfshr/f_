# Tasks: f_splitscreen

Spec: `spec.md`. Plan: `plan.md`. Commit at each checkpoint. **Bench runs need Matt's go,
one named test, `-q`.** Records say who observed what and when.

## Phase 0: mirror (blocking)

- [ ] T001 NumPy mirror `tests/modules/splitscreen/splitscreen_mirror.py` and
  `test_splitscreen.py` (float32): region partition (all three modes, line sides, ring),
  feather with renormalization, gap, Fit-Rect UV remap, mask channels, bypass, unconnected
  black; the acceptance scenarios as named tests; degenerate cases (collapsed region, equal
  angles, ring_r 0/1, non-square aspect). Mutation check once (a wrong side sign must fail).
- [ ] T002 Fix constants and defaults in the mirror (feather's 1 px at 1080p in UV units,
  angle ranges, gap range, gap_color default); record here.

## Phase 1: codebox and module

- [ ] T003 `src/f_splitscreen/codebox_split.gen` (one pix, 4 texture inputs, Params per the
  spec, mask outlet packed RGBA); py-syntax sanity per the `jit-gen-codebox` skill; the
      All four inputs are bench-wired (4-input bench, corrected from a stale 3-input
      claim); the connected flags need explicit Params in bench jobs (no `src_*` wiring
      there) — or FR-011 lands in the contract bench.
- [ ] T004 `bench_splitscreen.py` registered in `tests/lib/benchdeps.py`: compile, GPU
  against the mirror (modes, axes, angles, ring, feather, gap, Fit-Rect, bypass), two render
  sizes, cost with upper bounds stated. Needs Matt's go.
- [ ] T005 `src/f_splitscreen/definition.py`: 4 texture inlets, outlets 0/1, panel (Mode,
  Axes, Fit menus; split_x/split_y dials with glyphs; angle1/angle2, ring_r, feather, gap,
  gap_color; reading-order labels on the helpfile, not the panel), menu family Blend;
  rebuild; drift; offline contracts. Not run in Max until T007.
- [ ] T006 Module contract bench for `f_splitscreen` (`BENCH_MODULES=f_splitscreen`):
  loads, bypass, the four-input paths the codebox bench cannot reach. Needs Matt's go.
- [ ] T007 Matt loads it bare (all three modes), then with 2, 3 and 4 pictures moving, and
  a downstream module on the mask outlet.

## Phase 2: close-out

- [ ] T008 Reference doc `docs/f-reference/f_splitscreen.md` (+ `module-inventory.md` row,
  `docs/INDEX.md` "read when" line), helpfile, README Patches and Demos rows, credits,
  `generate_launch.py` and `generate_menu.py` run.
- [ ] T009 Cost check against the 2 ms line (from T004's run); `P-cost-over` row if over.
- [ ] T010 Text review (fresh context), preflight Part 1, reconcile gates and plan; promote
  to `.specify/stable/` on Matt's go. Notebook cell if the mirror ports cleanly (decided at
  close-out; a later decision, not this build's).
