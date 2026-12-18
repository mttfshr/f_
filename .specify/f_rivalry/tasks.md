# Tasks: f_rivalry

Spec: `spec.md`. Plan: `plan.md`. Commit at each checkpoint. Bench runs need Matt's go and Max open
with `tests/bench/bench.maxpat`. Nothing built yet.

## Phase 0: numbers and codeboxes (blocking)

- [ ] T001 NumPy mirror and `tests/modules/rivalry/test_rivalry.py`: the hash (reuse `f_ca`'s checks),
      the update of the plan, and the three behaviors of story 2 by flip rate at Rivalry 0, middle and
      top; coupling 0 gives speckle, high coupling gives patches with travelling edges; stronger input
      wins more often (Q8); symmetric start with noise floor does not freeze.
- [ ] T002 Choose constants and the default Rivalry, Adapt, Coupling, Rate in the mirror; record the
      numbers here and in the plan. Stability: step size against the Rate cap (checkerboard
      oscillation).
- [ ] T003 `src/f_rivalry/codebox_step.gen`, `codebox_view.gen`; decide where the clock and reset
      counters live (plan, State).
- [ ] T004 `bench_rivalry.py`, registered in `benchdeps.py`: compiles, matches the mirror from the same
      seed, state survives the loop, two render sizes (one not square). Needs Matt's go.
- [ ] T005 Cost at 1080p against 2 ms at 1 and 4 steps per frame; record upper bounds here.

**Checkpoint**: T001 to T005.

## Phase 1: module, nothing patched (stories 1, 2, 4)

- [ ] T006 `definition.py`: chain, clock, reset, controls of the plan, built-in gratings, smooth mix,
      bypass on `view`; build. Panel by the `vsynth-bpatcher` widget rules.
- [ ] T007 Menu entry (Patterns), README Patches row, Demos stub `demo_rivalry`, launcher,
      `BYPASS_EXPECT`; contract and drift tests.

**Checkpoint**: loads bare, flips and spreads; Matt sweeps the Rivalry dial.

## Phase 2: inlets (story 3)

- [ ] T008 Inlet 0 (picture A and control) and inlet 1 (picture B); unpatched falls back to its
      built-in; luma scales drive (Q8). Matt patches two sources.

## Phase 3: dominance outlet (story 5)

- [ ] T009 Outlet 1 dominance map; confirm it steers a mask or warp in a scratch chain.

## Phase 4: close-out

- [ ] T010 `docs/f-reference/f_rivalry.md`, `docs/INDEX.md` row, provenance record if needed.
- [ ] T011 Helpfile (`f-helpfile` skill); Matt's look.
- [ ] T012 Module contract bench; `build/py.sh build/preflight.py f_rivalry`; text review.
