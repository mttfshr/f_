# Tasks: f_frost

**On hold (Matt, 2026-12-23; gate `P-picture-materials`).** Spec: `spec.md`. Plan: `plan.md` (P-1 to P-14). Created 2026-12-22 (Claude, offline). Matt has not answered D1 to D6; the tasks follow the plan's assumptions.
Commit at each checkpoint. Bench runs: announce first, Max in front, hold if Matt is using the machine. Each record line says who observed what (offline by Claude, or live by Matt) and when. **[Matt]** marks a task that needs him.

**Verification tiers:** 1 (mirror), 2 (bench, correctness and cost) and 3 (live look) all apply: the rule has exact numbers, a cost limit, and a look only Matt can judge.

## Phase 0: is the look right? (Block 0, blocking)

The riskiest unknown is the look over a full frame, so it comes before any code.

- [x] T001 Make a 40 s offline clip at 1280 x 720 from `spike/frost_core.py`: nothing patched, 270 cells high, age shading. Also one driven by real footage, if Matt names a file. Into `scratch/experiments/picture_materials/` (local). Verify: both files play.
  - Done 2026-12-22 (Claude, offline; each view 960 x 540, not 1280 x 720). Footage (Matt, 2026-12-22: "Use any local clip"): Max's bundled `chickens`, `sunflower` (a slow pan added by Claude) and `dust`, 10 s each, hard cuts. Clips and scripts: `scratch/experiments/look/` (local). Real footage: ice 41 to 45% from 10 s on, lowest contrast 0.62 of median (limit 0.25); the birds do not break it up, and ice grows back around new shapes after each cut. Claude's reading of stills: bright shapes read clearly as holes, and the ferns laid over the picture look like frost on a window; busy areas still look like engraved stars. Files: `frost_real.mp4` (picture, age, edge, ice over picture), `frost_unpatched.mp4` (age, edge). **Bent growth added the same day** (`plan.md`, Risks): `frost_bent_unpatched.mp4` (straight, turn 0.7, turn 1.1, turn 1.1 with uneven vapor), `frost_bent_real.mp4` (picture, turn 1.1, the same with uneven vapor, that ice over the picture). **Played clips, same day** (`spec.md`, Playing it): `frost_played.mp4` (54 s, one move after another, labeled), `frost_played_light.mp4` (one light at Slowness 1.1, 0.4 and 0.1 s). `frost_busy.mp4`: handheld video, then Slowness 1.1 s, 0.2 s, and 0.2 s with Melt 0.12 (Matt, 2026-12-22, on that last one: "Feels connected").
- [ ] T002 **[Matt]** Look at the clip and at the stills in `scratch/experiments/picture_materials/frost_plan/`: `shade_age.png`, `shade_edge.png`, `shade_even.png`, `enlarge.png`, `bent.png`. Answer: worth building? age, edge or even (D6)? how fine (Size)? straight or bent? And D1 to D5. Record here; Claude updates `spec.md` and `plan.md`. A "bent" answer sends P-2, P-6 and P-9 back to planning.

## Phase 1: mirror (Block 1)

**Verify**: test: `tests/run.sh -q tests/modules/frost/test_frost.py` -> all pass

- [ ] T003 Read the paper in full, figures included, with the license or terms on its page (`docs/provenance.md` first). Update Sources in `spec.md` and `plan.md`, and write the credit line for `package/credits.md`. Describe the math; copy nobody's code. Blocks T009. Verify: Sources says what was read and by whom. (Text of pages 1 to 10 read 2026-12-22; figures and license not.)
- [ ] T004 [US1, US2] `tests/modules/frost/frost_mirror.py`, float32, one function per stage as the plan's table: `small` (spots, taps), `blur`, `lag`, `pass` (block seeds on `f_ca`'s hash, clear, marker), `step` (19 reads, each clamped as the codebox will), `view`; and the step clock. `spike/frost_core.py` is the guide, not the source: it clamps in two stages and uses NumPy random numbers.
- [ ] T005 [US1] `tests/modules/frost/test_frost.py`, checks against facts outside the mirror: one seed grows equal arms at 0, 60 and 120 degrees in pixels at 16:9, 1:1 and 9:16; the step equals a plain neighbor-list version of the paper's rule with our additions off; a patch of vapor in dry air keeps its total water until it reaches the frame's edge, with topping up, Fill and Melt off (below the 1.6 ceiling). Break one neighbor on purpose once and see it fail.
- [ ] T006 [US3] Seeds: the measured rate is within 15% of the dial over a minute at three grid sizes and at 30 and 60 fps; none at 0; none in warm or beside ice; `clear` gives a different start each time, with Seeds at 0 too.
- [ ] T007 [US1, US2] Stories 1 and 2 at the defaults: contrast on the clip over 25% of its median; half a melted hole back within 6 s; unconnected for five minutes, ice 30 to 95% and gaps over 15% of the cold part. Speed on screen within 10% at 180, 270 and 360 cells high, and at 30 and 60 fps.
- [ ] T008 [US3] Both ends of every control for five minutes, finite, and each end visibly different from the default. Settles the ranges in P-13 and whether Vapor should be corrected for speed. Record the table here.
- [ ] CHECKPOINT: commit.

## Phase 2: codeboxes (Block 2)

Load `jit-gen-codebox` before writing, `bench-test-authoring` before the bench.
**Verify**: command: `tests/bench.sh -q tests/modules/frost/bench_frost.py` -> all pass

- [ ] T009 [US1] `src/f_frost/codebox_step.gen` and `codebox_pass.gen` (needs T003). Statement counts recorded here.
- [ ] T010 [US1, US2, US4] `src/f_frost/codebox_small.gen`, `codebox_blur.gen` (the definition writes the vertical copy, as `f_jam`), `codebox_lag.gen`, `codebox_view.gen`.
- [ ] T011 `tests/modules/frost/bench_frost.py`, registered in `tests/lib/benchdeps.py`: all compile; every stage against the mirror at 16:9, 1:1 and 9:16; seeds land in the same cells; one step within 1e-5; 100 chained steps by amount of ice and arm length, not cell by cell; bypass exact. Every Param pinned; the first input has the right size.
- [ ] T012 [US1] Cost in the same file: step at 480 x 312 and 640 x 416, `pass`, one blur, `view` at 1080p. Sum against 5 ms, bounds named as bounds. Over: apply the plan's fallbacks and rerun. Record.
- [ ] CHECKPOINT: commit.

## Phase 3: module (Block 3)

Load `vsynth-bpatcher` first.

- [ ] T013 [US1 to US4] `src/f_frost/definition.py`: stages, draw order, grid sizing with sqrt(3)/2 rows, step clock, elapsed time for the lag, clear, bypass, panel, a temporary Look menu (age, edge, even). Control names checked against `jit.gl.pix` attributes. Build with `build/build_patcher.py`. Verify: `build/py.sh build/drift.py -v f_frost`, `tests/run.sh -q tests/contracts/test_module_contracts.py`.
- [ ] T014 `tests/contracts/bench_modules.py`: `BYPASS_EXPECT` (first outlet the picture on inlet 1, second black, A = 1) and an `INPUT_SIZE` row for the render size. Run the module contract bench for `f_frost`.
- [ ] T015 [US2] `tests/modules/frost/bench_frost_module.py` on the built module: unconnected it draws and changes; `clear` restarts; the mask is 0 or 1 away from edges.
- [ ] T016 `README.md`: the `demo_frost` stub row, which has to arrive with the patcher. Commit.
- [ ] T017 [US2] Same bench file: a new render size with the same shape keeps the ice, a new shape starts over (plan P-6), 30 against 60 fps grows at the same speed. Record.

## Phase 4: live looks

- [ ] T018 **[Matt]** [US2] Load it unconnected for five minutes, at 16:9 and 9:16. Still ferns? Frame rate?
- [ ] T019 **[Matt]** [US1] A slow live picture, a camera, and a clip with fast cuts. Age, edge or even; then Claude removes the menu and the two others.
- [ ] T020 **[Matt]** [US3] Every control, panel layout, Clear. He sets defaults and ranges.
- [ ] T021 **[Matt]** [US4] The mask in a mixer; outlet 0 through `f_vf_fieldmap` and `f_vf_warp`.
- [ ] T022 Tuning goes back into `src/f_frost/` and the mirror; T007, T011 and T014 rerun. Commit.

## Phase 5: close-out (Block 4)

- [ ] T023 `docs/f-reference/f_frost.md`, two rows in `docs/f-reference/module-inventory.md`, `package/credits.md`, the `docs/provenance.md` row.
- [ ] T024 `package/help/f_frost.maxhelp` (`f-helpfile` skill). **[Matt]** opens it once.
- [ ] T025 README Patches row (110 characters), `src/f_modules/menu.py` (family is Matt's; Cells is the proposal), then regenerate menu, launcher and reference pages. Verify: `tests/run.sh -q tests/build/test_launch.py`, `test_refpages.py`.
- [ ] T026 `module-preflight` skill: `build/py.sh build/preflight.py f_frost`, counts recorded. Reconcile `gates.md` (`P-pattern-gen`), the root `plan.md` and this file.
- [ ] T027 **[Matt]** Go for `.specify/stable/f_frost/`.

## Order

T001 to T002 block everything. T003 blocks T009. T004 to T008 in order; T010 can go beside T009. T011 needs both. T013 needs T011 and T012. T018 to T021 in any order. T023 to T025 in any order.
