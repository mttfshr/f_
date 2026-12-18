# Tasks: f_excitable

Spec: `spec.md`. Plan: `plan.md`. Commit at each checkpoint. Bench runs need Matt's go and Max open with `tests/bench/bench.maxpat`.

## Phase 0: mirror and codeboxes (blocking)

- [ ] T001 NumPy mirror and `tests/modules/excitable/test_excitable.py`: FHN step, stimulus kick, hash kicks, spiral-pair seed; tests for the three disc behaviors (rings, wedge, V wake), Reactive rests, Seeded persists, Noise sustains.
- [ ] T002 Fix constants and defaults in the mirror (eps, a, b, gain, floor, noise rate); record here and in the plan; stability against the rate cap.
- [ ] T003 `src/f_excitable/codebox_{pass,step,enc,encg}.gen` (and the previous-frame hold).
- [ ] T004 `bench_excitable.py`, registered in `benchdeps.py`: compiles, matches the mirror, two render sizes, cost with upper bounds. Needs Matt's go.

## Phase 1: module

- [ ] T005 `src/f_excitable/definition.py`, build the patcher, drift baseline unchanged.
- [ ] T006 Matt loads it bare (Seeded spiral pair), then a synthetic mover and a real clip.

## Phase 2: close-out

- [ ] T007 Reference doc `docs/f-reference/f_excitable.md`, helpfile, README and demo stub rows, credits, menu (PDE).
- [ ] T008 Preflight, text review, module contract bench; reconcile gates and plan.
