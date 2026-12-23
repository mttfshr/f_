# Tasks: f_epaper

**On hold (Matt, 2026-12-23; gate `P-picture-materials`).** Spec: `spec.md`. Plan: `plan.md`. Created 2026-12-22 (Claude, offline). D1 to D5 are Claude's proposals and unanswered; the tasks
assume them. **[MATT]** needs Matt. Commit at each checkpoint. Bench runs: announce first, Max in front, hold if Matt is using the machine.
Each record line says who observed what: offline by Claude, or live by Matt, with the date. Tasks run in order unless marked [P].

## Phase 0: is it worth building? (Block 0)

**Verify**: manual: Matt watches the clips from T003.

- [ ] T001 Verification tiers. Proposed: all three apply (the push curve has an exact answer, the codebox can be compared with the mirror, the look needs Matt). Record the decision here.
- [ ] T002 `tests/modules/epaper/epaper_mirror.py`: one float32 function per draw, as plan P-2 to P-12: push, answer, refresh, 3 x 3 mean, grain, lights, bypass. Any frame shape. Verified by reproducing the plan's "Timed" rows within 0.005.
- [x] T003 **[MATT]** names a clip, or lets Claude use any local one. [US1] Then run the mirror on it at 1080p, 20 s with at least one cut, written to `scratch/experiments/f_epaper/`: raw against 3 x 3 mean, Drive 3, 5 and 8, grain 0. Report the share of texels answering per update in still parts. Verified by the files and that number, recorded here.
  - Done 2026-12-22 (Claude, offline, 1080p, 30 s). Footage (Matt, 2026-12-22: "Use any local clip"): Max's bundled `chickens`, `sunflower` (a slow pan added by Claude) and `dust`, 10 s each, hard cuts. Clips and scripts: `scratch/experiments/look/` (local). Texels answering per update at Drive 5 with the mean: birds 5.7%, flower with pan 31%, dust 0.12% (nearly still, so noise is not a problem in this footage). Raw and mean answer alike here, so the noise case for the mean is not shown by it. After the cut to dust, the flower stays as flat gray layers for the full 10 s. Claude's reading of stills: closer to a layered screen print than a retro display; under a pan it breaks into fine speckle. Files: `epaper_real_drive5_full.mp4`, `epaper_real_compare.mp4` (picture, Drive 3, 5, 8). No raw against mean clip was made. **Noisy footage added the same day:** the 3 x 3 mean fails on coarse noise, and nine taps 6 px apart hold up (`plan.md`, "Coarse and compressed noise"). Clip: `epaper_noisy.mp4` (picture, 3 x 3, 6 px apart, 4 px apart with a wait).
- [ ] T004 **[MATT]** [US1] Watch the results. Is it more than a retro display filter? Raw or mean? Also D1 to D5 and which way Sensitivity turns (plan P-7). A "no" on the look stops here.
- [ ] T005 Write Matt's answers into `spec.md`: D1 to D5, the way Sensitivity turns, raw or mean, the default lights. (The ghost figures were corrected 2026-12-22.) Verified by reading `spec.md` against `plan.md` with no contradiction left.

## Phase 1: offline core (Block 1)

**Verify**: test: `tests/run.sh -q tests/modules/epaper/test_epaper.py` and `tests/run.sh -q tests/modules/epaper/test_epaper_clock.py` -> all pass

- [ ] T006 [US1 to US4] `tests/modules/epaper/test_epaper.py`:
  - ghost figures at 24, 30, 60, 120 and uneven frames, within 0.005 of each other
  - one long push equals many short ones; a full crossing takes 10.65 pushes
  - a still picture stops changing once pushes run out
  - refresh onto black leaves contrast 0
  - Drive 6 and 12 at Rate 5 keep a steady answer rhythm with uneven frames
  - noise of 0.06 with the mean: under 0.5% of texels answer, and the ghost keeps at least 90%
  - the default lights leave at least 15% of the panel gray
  - NaN and Inf in the picture or the state do not spread
  - both ends of every control: output 0 to 1. Change one constant once to prove a test fails.
- [ ] T007 [P] [US2, US4] `package/javascript/f_epaper.js`, math in plain functions, and `tests/modules/epaper/test_epaper_clock.py` (Node, as `tests/modules/f_lfo/test_lfo_engine.py`):
  - updates per second right at 24, 30, 60 and uneven draws; several due gives one; Rate 0 gives none; a stall is clamped at 250 ms
  - Auto Refresh every N updates, never at 0, and not counted during bypass
  - refresh held three draws; a repeated `dim` with the same size does nothing, a new size refreshes
  - every Param is sent on every draw
- [ ] T008 Commit. Report to Matt.

## Phase 2: codebox (Block 2)

**Verify**: test: `tests/bench.sh -q tests/modules/epaper/bench_epaper.py` -> all pass

- [ ] T009 [US1 to US4] `src/f_epaper/codebox_panel.gen` (`jit-gen-codebox` skill first). Checklist from plan P-14; hash header line kept. Verified by T012.
- [ ] T010 `tests/modules/epaper/bench_epaper.py` (`bench-test-authoring` skill first). One draw per job, each job fed the last job's state, as `bench_dynamics.py` does, because the harness cannot change the picture between steps. Every Param pinned in every job. Verified by T012.
- [ ] T011 Register `bench_epaper` and `bench_epaper_cost` in `tests/lib/benchdeps.py` with `src/f_epaper/codebox_*.gen` and the mirror. Verified by `benchdeps.py list` showing both.
- [ ] T012 [US1 to US4] Run `bench_epaper.py`: compiles; state and panel match the mirror at a non-square size over a cut, an update, a refresh and a partial push; NaN state repairs itself; bypass is exact and leaves the state alone; grain compared by its average and spread; default lights match. Record errors and the log path here.
- [ ] T013 `tests/modules/epaper/bench_epaper_cost.py` at 1080p: a plain reading first; if it only gives an upper bound over 2 ms, repeat the work inside the pass and take the slope. `hold` is measured or its bound stated. Verified against NF-001 (2 ms). Commit.

## Phase 3: module (Block 3)

**Verify**: test: the module contract bench passes for `f_epaper`; manual: Matt, T016 and T017

- [ ] T014 [US1 to US4] `src/f_epaper/definition.py` (`vsynth-bpatcher` skill first): stages, script wiring in raw boxes, picture inlet, panel, bypass. Dials first, then number boxes, glyphs under the dials. Build `package/patchers/f_epaper.maxpat`. Add the `BYPASS_EXPECT` entry (`{1: ("in", 2)}`, expected) and `INPUT_SIZE` in `tests/contracts/bench_modules.py`, and the README stub row `demo_epaper`. Verified by the drift, contract and layout tests offline.
- [ ] T015 Relaunch Max, then run `tests/contracts/bench_modules.py` for `f_epaper`: Params arrive, the outlet renders, bypass passes the picture. Also check that a Param sent by the script lands in the same draw (plan P-4): count draws between `refresh` and a cleared panel. Record the log. Commit.
- [ ] T016 **[MATT]** [US1, US3] Look: load it with nothing patched, rings visible? Then a live picture and a camera: ghosts after a cut, speckle in still areas?
- [ ] T017 **[MATT]** [US2, US4] Look: Refresh and Auto Refresh; sweep every control; the jump in rhythm when Drive passes 30 / Rate; bypass on and off; change the render size. He sets the defaults.
- [ ] T018 Write tuning back into `definition.py` and the codebox. Re-run T006, and T012 if the codebox changed. Commit.

## Phase 4: close-out (Block 4)

**Verify**: command: `build/py.sh build/preflight.py f_epaper` -> no RED

- [ ] T019 `docs/f-reference/f_epaper.md` with Provenance and Sources; rows in `docs/f-reference/module-inventory.md` and `docs/INDEX.md` if it needs one. Verified by preflight's `doc` and `provenance` lines.
- [ ] T020 **[MATT]** Menu family. Suggested: Color / Tone, beside Dynamics. Then `src/f_modules/menu.py`, the README Patches row (110 characters at most), and regenerate the menu, launcher and reference pages. Verified by `tests/build/test_generate_menu.py`, `test_launch.py` and `test_refpages.py`.
- [ ] T021 `package/help/f_epaper.maxhelp` (`f-helpfile` skill first). It says what the module is for, that Drive past 30 / Rate skips updates, and that noisy video fades ghosts. **[MATT]** looks at it.
- [ ] T022 `module-preflight` skill; cite the report here with what is still `owed`. Reconcile `gates.md`, `.specify/plan.md` and this file. Move to `stable/` on Matt's go. Commit.

## Order

Phase 0 decides whether the rest happens. T006 and T007 can run side by side. T009 needs T006; T014 needs T007 and T012; everything in Phase 4 needs T018.
