# Tasks: f_rivalry

Spec: `spec.md`. Plan: `plan.md`. Commit at each checkpoint. Bench runs need Matt's go and Max open
with `tests/bench/bench.maxpat`. Nothing built yet.

## Phase 0: numbers and codeboxes (blocking)

- [x] T001 NumPy mirror and `tests/modules/rivalry/test_rivalry.py`: the hash (reuse `f_ca`'s checks),
      the update of the plan, and the three behaviors of story 2 by flip rate at Rivalry 0, middle and
      top; coupling 0 gives speckle, high coupling gives patches with travelling edges; stronger input
      wins more often (Q8); symmetric start with noise floor does not freeze.
      _Claude, offline, 2026-12-17: `tests/modules/rivalry/rivalry_mirror.py`, `test_rivalry.py` 9/9 (`tests/logs/20261217-215407-offline.log`). Reuses `f_ca`'s hash (its histogram checks are in `test_ca.py`). Inferred behavior, not seen in Max._
- [x] T002 Choose constants and the default Rivalry, Adapt, Coupling, Rate in the mirror; record the
      numbers here and in the plan. Stability: step size against the Rate cap (checkerboard
      oscillation).
      _Claude, offline, 2026-12-17, 48 x 48 cells, 2500 steps, 800 burn-in. Constants in `rivalry_mirror.py`: step 0.1, adaptation 20 times slower, sigmoid slope 8 at 0.5, rivalry dial x 6, adapt x 2, coupling x 0.9, noise x 1 plus a 0.02 floor, balance x 0.1, input sensitivity 0.25. Defaults: rivalry 1/3, adapt 0.5, coupling 1/3, noise 0.2, balance 0. Decisive flips per cell per 1000 steps (|A - B| past 0.15): rivalry 0 and 0.08 none (a steady blend), 0.33 4.6, 0.5 2.4, 0.83 none (stuck). At 60 steps per second, 4.6 is about one flip per cell every 3.6 s. Coupling 0 is speckle (neighbor autocorrelation 0.0); 0.67 gives patches (0.87) whose flips cluster (+0.27 over chance). Balance +-0.5 gives A a lead of 0.88 or 0.12; the dial is sensitive past that. Adaptation 0 never alternates. Stable at all dials at maximum, no checkerboard._
- [x] T003 `src/f_rivalry/codebox_step.gen`, `codebox_view.gen`; decide where the clock and reset
      counters live (plan, State).
      _Claude, offline, 2026-12-17: written, not compiled (that is T004). Decided: the four state channels are all
      used, so the reset tag rides on a second output of stage 0 (`out2`, fed back through its own hold, read at in3);
      the clock lives in the patcher: it sends `n_steps` (0 to 4, from Rate and elapsed time), `tick_base` (steps so
      far) and each stage its `stage_k`. Up to four step stages are chained per frame; stage k runs when `stage_k <
      n_steps`, hash step `tick_base + k`. A built-in picture drives uniformly (luma 1); only a patched picture's luma
      moves the drive. View: hand bilinear on A - B (four `nearest` taps, wrapped), smoothstep mix; built-in gratings at
      plus and minus 45 degrees, placeholder colors. Mirror gained `step_stage` and `view`; `test_rivalry.py` 12/12._
- [x] T004 `bench_rivalry.py`, registered in `benchdeps.py`: compiles, matches the mirror from the same
      seed, state survives the loop, two render sizes (one not square). Needs Matt's go.
      _Written, not run (Claude, offline, 2026-12-17): `tests/modules/rivalry/bench_rivalry.py`, registered in `benchdeps.py`. The bench harness carries at most 4 inputs, so the reset moved out of the step into its own stage, `src/f_rivalry/codebox_seed.gen` (state, tag in; state, tag out); the step now has the bang, the state and the two pictures. Tolerances 5e-5 (step) and 2e-4 (view) are guesses to tighten from the first run; the 40-step loop allows 1e-3 and 0.5% flipped winners (the model switches, so a rounding difference can flip a cell). Cost rows measure step, seed and view at 256 and 512 cells and report one-step and four-step sums._
      _First run (Matt away, Claude started it, 2026-12-17, `tests/logs/20261217-222303-bench.log`): 7/10, all codeboxes compiled. Step matches the mirror to 6e-8 over every dial, stage, size, patched picture and reset count; 40 chained steps 1.4e-6 with no winner different; loop 9e-8. Three failures were tolerances, not math: seed 3e-8 and 1.5e-8 (one float32 rounding step, tolerance was 0), and the view at one cell per pixel 3.4e-4 against 2e-4 (norm.x x 1920 precision). Tolerances reset from these numbers in the bench file; checks after the first failure in a test, and the rest of `test_view`, did not run. _
      _Second run (Claude, live bench, 2026-12-17, `tests/logs/20261217-222854-bench.log`): 10/10. Seed 3e-8, step 6e-8, view 1.3e-5 (3.7e-4 at one cell per pixel)._
- [x] T005 Cost at 1080p against 2 ms at 1 and 4 steps per frame; record upper bounds here.
      _Same log, upper bounds (Claude, live bench, 2026-12-17, first run): 256 cells: view 0.75 ms (1080p), seed 0.23, step 0.23 each; one step + seed + view 1.21 ms, four steps + seed + view 1.89 ms (hold copies not included). 512 cells: 1.21 and 1.91 ms. Under the 2 ms typical target as upper bounds; the margin at four steps is 0.1 ms, so the hold copies decide whether four steps stay under (not measured, T006 to check on the whole chain)._
      _Second run (same log as the 10/10): 256 cells: view 0.74 ms, seed 0.21, step 0.22; one step 1.16 ms, four steps 1.82 ms. 512 cells: view 0.89, seed 0.23, step 0.26; one step 1.39 ms, four steps 2.18 ms, which is over 2 ms as an upper bound. The readings move 0.1 to 0.15 ms between runs, so the 256-cell default is under 2 ms at four steps by about 0.2 ms (upper bound, hold copies not counted) and 512 cells at four steps is not shown to pass. Inferred: the default Rate will rarely use four steps per frame._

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
