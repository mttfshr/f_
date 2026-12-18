# Tasks: f_excitable

Spec: `spec.md`. Plan: `plan.md`. Commit at each checkpoint. Bench runs need Matt's go and Max open with `tests/bench/bench.maxpat`.

## Phase 0: mirror and codeboxes (blocking)

- [x] T001 NumPy mirror and `tests/modules/excitable/test_excitable.py`: FHN step, stimulus kick, hash kicks, spiral-pair seed; tests for the three disc behaviors (rings, wedge, V wake), Reactive rests, Seeded persists, Noise sustains.
      _Claude, offline, 2026-12-17: `tests/modules/excitable/excitable_mirror.py` (reuses `f_ca`'s hash), `test_excitable.py` 8/8 (`tests/logs/20261217-234420-offline.log`). Disc at 0.5, 2 and 6 texels per frame on a periodic 96 x 512 grid: lead 69 (rings outrun it), 9 (hugs it), 9 with a 36-texel tail and a 26-row wake (V), as the spike found with walls. Seeded alive and moving at frame 1200 (34% excited, 128 x 128). Reactive: back at rest after 660 still frames. Noise 0.002: mean 28% excited, but dips to 4% (flickers). Mirror only; nothing run in Max._
- [x] T002 Fix constants and defaults in the mirror (eps, a, b, gain, floor, noise rate); record here and in the plan; stability against the rate cap.
      _Claude, offline, 2026-12-17: defaults eps 0.08, a 0.5, b 0.8, h 1, dtmax 0.2 (rate 1 = 0.8 of the diffusion limit; the spike blew up at 0.24, so the rate dial tops out at 1), gain 3, floor 0.02, Noise 0.002 per 4 x 4 block per frame, u clamped to [-2.5, 1.8], v to [-1.5, 1.5]. Heavy random stimulus plus noise stays finite (test). Not seen live; the dial ranges for `excitability` and `recovery` are the spike's (0.45 to 0.7, 0.01 to 0.1), not re-swept in the mirror._
- [x] T003 `src/f_excitable/codebox_{pass,step,enc,encg}.gen` (and the previous-frame hold).
      _Claude, offline, 2026-12-17: written, **not compiled** (that is T004): `codebox_stim.gen` (luma now vs last frame, its own output fed back: R luma, G kick, B valid), `codebox_pass.gen` (reseed or dead texel takes the seed, kick added, Noise blocks, `f_ca` hash), `codebox_step.gen`, `codebox_enc.gen` (u, gray (u + 1.2) / 3), `codebox_encv.gen` (v, gray (v + 1) / 2; replaces the planned `encg`, no gradient outlet). Mirror stages `stim_stage`, `pass_stage`, `look_encode`, `recovery_encode` added; `test_excitable.py` 11/11 (`tests/logs/20261217-234639-offline.log`). The stimulus is read with one bilinear `sample()` at the grid, so a much larger picture is read nearly nearest and thin features can alias (T004 / T006 to check). The seed's lower half is the mirror's first rows (`iy < grid_h / 2`); whether that is the top or bottom of the picture is not checked, and does not matter._
- [x] T004 `bench_excitable.py`, registered in `benchdeps.py`: compiles, matches the mirror, two render sizes, cost with upper bounds. Needs Matt's go.
      _Claude, live bench (Matt's go, 2026-12-17), 7/7 on the first run, `tests/logs/20261217-234854-bench.log`: all five codeboxes compiled. Step matches the mirror to 5e-7 over every dial at 64 x 36, 640 x 360 and 50 x 30 (rate above 1 clamps); stim 5e-7 (first frame no kick, Level, a larger flat picture); pass exact (0) for seed, reseed, kicks, Noise with large frame and reset counts, at three sizes; enc and encv 7e-6 at four sizes and bypass; steps fed back 1.4e-6 after 40; 12 whole frames of stim + pass + 8 steps 1.7e-6, no cell with a different excited state. So the spiral seed lands in the same rows as the mirror (no flip). Cost, all upper bounds (never GPU bound at 640 x 360): step 0.28 ms, pass 0.26, stim 0.21, enc to 1080p 0.74, encv 0.73; whole chain at the 640 x 360 grid, 8 steps + pass + stim + enc, sum of the measured stages 3.4 ms (4.1 with encv; hold copies not included). Simulated at 1080p: step 0.75 ms, chain 8.2 ms, over 5 ms, so the grid stays at the `f_gs` size. The upper bounds include the bench floor, so the real cost is lower; not a whole-chain measurement._

## Phase 1: module

- [ ] T005 `src/f_excitable/definition.py`, build the patcher, drift baseline unchanged.
- [ ] T006 Matt loads it bare (Seeded spiral pair), then a synthetic mover and a real clip.

## Phase 2: close-out

- [ ] T007 Reference doc `docs/f-reference/f_excitable.md`, helpfile, README and demo stub rows, credits, menu (PDE).
- [ ] T008 Preflight, text review, module contract bench; reconcile gates and plan.
