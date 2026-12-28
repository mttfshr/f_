# Tasks: f_meander

Spec: `spec.md`. Plan: `plan.md`. Created 2026-12-22 (Claude, offline). Commit at each checkpoint. Bench runs: announce first, Max in front, hold if Matt is using the machine. Each record line says who observed what: offline by Claude, or live by Matt, with the date.

## Phase 0: probes in Max (Block 0)

- [x] T001 [US5] Probe patch in `scratch/lines/`: the triangle fan with additive blending into a float32 capture, checked against the script's own exact inside test at 500 and 3,000 points. It reports wrong pixels, gray edge pixels (multisampling) and which way is up. Patch made 2026-12-23 (`.specify/max_probes/`, `draw_probe`), tested offline in a stand-in Max; run. **Passes: no wrong pixel away from the line at 500 and 3,000 points, no gray pixels, upright; the antialias setting changes nothing** (`.specify/max_probes/draw_result_1.txt`, live run by Matt 2026-12-23, read by Claude).
- [x] T002 [US1] Same patch: log step time per 5 s window with point count, control changes and slowest step, over five minutes. Find what the 6 ms windows have in common. Patch made 2026-12-23 (`.specify/max_probes/`, `draw_probe`), tested offline in a stand-in Max; run. **Seen again: steps of .3 to .65 ms, then 5 to 8 ms from about 200 to 290 s at the same number of points, then .4.** What the slow windows share is not a control, the mesh, the sampler or a slow computer; the script engine probably runs the step uncompiled (inferred, `docs/max-reference/v8_script_speed.md`) (`.specify/max_probes/draw_result_1.txt`, live run by Matt 2026-12-23, read by Claude).
- [x] T003 Matt runs it once; Claude reads the saved results. Record the answers here and settle plan D-3 and D-4. D-3 settled 2026-12-23: the fan with additive blending. **D-4 still open: the cause is likely, a fix is not tested.** **D-4 settled: the step is written as small functions (`line_split.js`, same numbers as `grow.js`), which stayed fast while the original ran 12 times slower** (`.specify/max_probes/fix_result_1.txt`, live run by Matt 2026-12-23, read by Claude). To confirm at full length in the module's own first run (`G-v8-slow`).

## Phase 1: offline core (Block 1)

**Verify**: test: `tests/run.sh -q tests/modules/meander/test_meander.py` -> all pass

- [x] T004 [US1, US3, US4] `package/javascript/f_meander.js` from `spike/`: growth, drift tied to time, any frame shape, controls, restart, point cap with a message. Math in plain functions; no script globals inside loops. Small functions, one item per call (`docs/max-reference/v8_script_speed.md`). **Done** (offline by Claude, 2026-12-27): with no drift it matches `spike/grow.js` to the bit over 3,000 steps, two seeds. Draws with the shared `f_lines.js` (plan D-6 note). Ranges and choices: plan, "Built".
- [x] T005 [US1, US3] Tests: density at least 3 on the moving pictures; the ring regrows after each cut; full dark sits still; no crossing and nothing outside, at 16:9, 1:1 and 9:16. **Pass** (offline by Claude, 2026-12-27, `tests/logs/20261227-222140-offline.log`): least density ratio 3.3 (still, 9:16), every cut reached (slowest 840 steps), every bars lap, dark still, no crossing and nothing outside at 16:9, 1:1, 9:16. In narrow frames "regrown" asks for fewer than 200 points, in proportion to the lights (set before the first run).
- [x] T006 [US4] Tests: every control at both ends of its range for several thousand steps; no crossing, no buzzing. Settles the Stiffness limit and the Speed cap. **Open: one limit misses** (offline by Claude, 2026-12-27, `tests/logs/20261227-222140-offline.log`). Both ends of every control, 54 runs of 4,000 frames: no crossing, nothing outside. **A full line with growth off buzzes at Stiffness 0.5: 99.9% of point-steps reverse at every spacing (limit 2%), 1.9 to 6.7 px a step. It starts between 0.3 (passes: at most 1.65%) and 0.32 (up to 79%).** `spike/grow.js` does the same (same arithmetic). With growth on the breathe.js orbit picture, `grow.js` reverses 21% at 0.3, 23% at 0.35, 41% at 0.4, 82% at 0.5 (a one-off probe, not in the tests). **Matt capped Stiffness at 0.3 (2026-12-27, in chat). Pass with that range, 11 of 11 (offline by Claude, 2026-12-27, `tests/logs/20261227-224401-offline.log`).** 0.3 is also the default, so the control only goes down; in his Max runs he had used 0.5. Speed cap set to 4, provisional: node median 2.5 ms a frame at speed 1 and 4.6 at speed 4 with a full line; not measured in Max.
- [x] T007 [US1, US5] `meander_mirror.py`: line and mask from the script's own meshes, against the exact nearest segment and an exact inside test, including a shrinking line and 1080p. **Pass** (offline by Claude, 2026-12-27, `tests/logs/20261227-222140-offline.log`): line picture worst 0.015 against the exact nearest piece, up to 1920 x 1080; mask no wrong pixel farther than 1 px from the line, including a shrinking line, 1080p and 9:16. The mesh rasterizer is a model, not a GPU.
- [x] T008 Commit. Committed with these records.

## Phase 2: codeboxes (Block 2)

- [x] T009 [US1, US2, US5] `codebox_pic.gen`, `codebox_line.gen`, `codebox_mask.gen` (`jit-gen-codebox` skill first). **Written** (offline by Claude, 2026-12-27): `src/f_meander/`. Their own text run in NumPy matches the mirrors (13 of 13, `tests/logs/20261227-225211-offline.log`; the picture test run again after a rename). **Not compiled in Max: that is T010.** For T011: the script's outlet 6 goes to `pic` (`param gw`, `gh`, `lap`, and `dim`), `src_pic` comes from `vs_inState`, and `fw`, `fh` are the render size.
- [x] T010 `bench_meander.py`, registered in `tests/lib/benchdeps.py`: each stage against the mirror at a non-square size, and GPU cost at 1080p (`bench-test-authoring` skill first). Commit. **Pass, 4 of 4** (codebox bench in Max, Claude, 2026-12-27, `tests/logs/20261227-225959-bench.log`): picture within 2e-7 and lights within 2e-6 of the mirror, line within 2e-4 (to 1280 x 720), mask exact, bypass black. Cost at 1080p: `pic` 1.08 ms, `line` and `mask` under .79 ms each (not resolved), 2.6 ms together against 5; the two mesh draws are not in it. Registered in `benchdeps.py`.

## Phase 3: module (Block 3)

- [ ] T011 [US1 to US5] `definition.py`: scene, picture inlet with the default lights, two outlets, panel, bypass that stops the script (`vsynth-bpatcher` skill first). Build; drift, contract and layout tests offline.
- [ ] T012 Module contract bench, and `bench_meander_module.py` on the built module: line and mask agree, bypass is black and stops growth, a frame-shape change starts over. Commit.
- [ ] T013 [US1, US2] Matt looks: unconnected for five minutes; a live picture; a 9:16 frame.
- [ ] T014 [US3] Matt looks: cuts between two pictures. He sets the drift speed.
- [ ] T015 [US4, US5] Matt looks: the controls; the mask mixing two pictures. Is the hard edge fine?
- [ ] T016 Matt looks: two instances in one patch. Claude reads step time and frame rate from the log against NF-001.

## Phase 4: close-out (Block 4)

- [ ] T017 `docs/f-reference/f_meander.md`, module-inventory row, provenance and Sources.
- [ ] T018 Helpfile (`f-helpfile` skill), README row and demo stub row, menu family (`G-menu`), launcher and reference pages regenerated.
- [ ] T019 Preflight report cited; Matt's helpfile look; move to `stable/` on Matt's go.
