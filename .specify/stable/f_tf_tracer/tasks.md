# Tasks: f_tf_tracer

Spec: `spec.md` (two modes). Plan: `plan.md`. Rewritten 2026-12-30 (Claude, offline). Commit at each checkpoint, on Matt's
go. Bench runs: announce first, Max in front, hold if Matt is using the machine. Each record line says who observed what:
offline by Claude, or live by Matt, with the date. Story tags follow the rewritten spec: US1 outlines, US2 moving edges
only, US3 beads, US4 over anything.

## Phase 0: probes (Block 0)

No module work until T009.

### Done: Beads probes

Run for the first version of the spec (Beads only). Their text says "story 3" for moving fields, which the spec no longer
supports in any form; Beads is now story 3, on set fields.

- [x] T001 [US3] `tests/modules/tf_tracer/tracer_mirror.py`: author fields (from `tf_author_mirror.py`) averaged to grids of 48, 64, 96 and 128 on the long side; find singularities (plan P-2), trace from them (P-3, P-4). Record for each grid the position error and the worst angle between path and formula. **Pass at 64 and up** (offline by Claude, 2026-12-30, `probe_offline_20261230.txt`): on 96 x 54 every set singularity is found, within 0.65% of the height, and paths stay within 0.52 degrees of the formula; 64 x 36 within 1.4% and 1.3 degrees. Loops give one exit, Deltas three. A Whorl or Cross first read as two half turns, each with no exit or a doubled set; merging two of one sign closer than 3 cells fixed it (plan P-3). A Whorl has no exit angle to check.
- [x] T002 [US3] Same mirror on saved `f_nematic` and `f_tf_tensormap` fields (their mirrors): how many singularities, how many survive from one read to the next, how far paths move between reads. **Story 3 fails as planned** (offline by Claude, 2026-12-30, `probe_offline_20261230.txt`). `f_nematic` mirror, rate 0.2, read every frame: about 57 singularities at scale 64 (221 at 128), 92% carried to the next read; the median dot moves 0.8% of the frame height, 1 in 20 moves 20% or more, the worst 70%. Reading less often is worse. Stills through `f_tf_tensormap` with a 1 px pan and 1/255 noise: 66 to 182 singularities, the same pattern. Cutting lines at 0.3 heights halves the jumps (1 in 20 over 9%): not enough. Not tried: a slower nematic rate, smoothing the grid over time.
- [x] T003 [US3] Probe patch in `scratch/tracer/`: `codebox_field` at the chosen grid, `jit.gl.asyncread`, a `v8` that reads it, traces and logs ms per retrace and per frame in 5 s windows over five minutes. Also: values arrive unchanged and the right way up. **Pass** (run in Max by Claude, not Matt, 2026-12-30, `probe_max_20261230.txt`; patch `scratch/tracer/`): 96 x 54 grid, render 1920 x 1080, the set field, five minutes, Max in the background. A retrace (find and trace, 12 paths, 3,389 points) 2.0 to 3.0 ms mean, 7 ms worst; matrix copy under 0.04 ms; 60 fps held (one 5 s window 59.8). Grid against the formula 0.003 degrees, right way up. Not measured: drawing the dots, a field with many singularities, the `field` pix's GPU cost.
- [x] T003a [US3] Added on Matt's ask: slower `f_nematic` and smoothing the grid over time (`tests/modules/tf_tracer/probe_smooth.py`). Limit set before the run: at most 1% of dots move over 2% of the height between frames. **One of 24 cases passes** (offline by Claude, 2026-12-30, `probe_smooth_20261230.txt`): the still panned 0.25 px a frame with 60-frame smoothing (0.5%). `f_nematic` passes at no rate or smoothing: rate 0.2 18 to 32% over; 0.05 10 to 12%; 0.02 5 to 6%; 0.005 1.4% unsmoothed, worse smoothed. The same still without the pan is 8 to 12% over (why it is worse than panned: not known).

- T004 (no box: superseded). It asked to settle the Beads-only plan. The rewritten spec settled what it held: Beads is for set fields only, Drift is built first. Grid 96 and the retrace interval carry into plan P-1 and P-6.

### To do: Drift probes, in this order

- [x] T005 [US2] **Motion from field changes, offline** (spec D9, plan P-12). `tests/modules/tf_tracer/probe_motion.py`: frames through `tf_tensormap_mirror.py` to the grid; four measures (from the last read, or from a running average; absolute, or relative to local strength), and the camera-brightness difference of `drift.js` as the control on the same frames. Frames: (a) made ones, a textured still background and a moving shape with a known mask, with added noise; (b) a webcam recording by Matt, about 30 s: empty room, walk in, walk about, stand still, leave. Record it in Max from `jit.grab` (ProRes or better) into `scratch/tracer/`; it stays local. **Limits, fixed before the run** (Claude's proposal), counted over cells above Threshold: empty room, mean "has changed" at most 0.02; a person walking, at least 0.7 of the birth weight at Motion 1 lands on them and at least half of their outline cells are marked; standing still, back to the empty-room level within 2 s. **Pass**: one field measure at one setting meets all three on both kinds of frames. Also record, without a limit: an exposure or light change.
  - Made frames (offline by Claude, 2026-12-30, `probe_motion_20261230.txt`): all four field measures have a setting that meets the limits at noise 2/255. At noise 6/255 (record only) both absolute measures and last-read relative fail; running-average relative stays empty in an empty room but marks 0.49 of the outline. The camera-brightness control misses the outline limit (0.48). Recording (partial: empty room and a 4 s walk by a small figure; standing still not run): difference from the last read, relative to strength, meets the three scored limits, and 10 of its 18 settings pass both made and recorded frames (for example lo 0.2, width 0.2). Both absolute measures fail on the empty room (0.05 to 0.07). Exposure change (no limit) not recorded. Closed with standing still on real footage left to T006 (Matt chose the live check over a re-record, 2026-12-30).
- [x] T006 [US2] **Motion, live.** A copy of the Drift scratch patch that measures change from the field (T005's best measure), with a switch back to the camera difference. Matt on the webcam at Motion 0, 0.5 and 1: walking, standing still, nobody in view. Passes on Matt's word that a moving person stands out from a still room and an empty room is nearly empty (spec success criterion 3). **If T005 or T006 fails, stop:** D9 reopens (camera frames on inlet 1, two cords), Matt decides, and the spec is revised first.
  - Patch built (2026-12-30, Claude): `scratch/tracer/drift_motion.maxpat`, from `build_motion.py`; toggle between the field measure (last read, relative, lo 0.2, width 0.2) and the camera difference. The script's values match the probe's on 40 recorded frames (offline, within 2e-6). Opened in Max, no unknown console lines; A view of the cells counted as moving was added, since the dots alone did not show a difference. **Pass** (live by Matt, 2026-12-30, webcam): asked whether, at Motion 1, the white in that view follows him and not the room, "Yes, they follow me". Not reported separately: standing still, and the dots with nobody in view (success criterion 3); T018 looks at both through the module.
- [x] T007 [US1] **Drift cost at 1080p** (NF-001, 2 ms). Scratch patch, default settings (3,000 dots), render 1920 x 1080. Script: its own log, 5 s windows over five minutes with restarts. GPU: `field`, readback, mesh, capture and composite, with the dots on and off, by the cost bench's method. **Pass**: script plus GPU at most 2 ms. If it misses, the spec says the dots move to the GPU: stop, rewrite P-10 and P-11, Matt's go.
  - Test patch built (2026-12-30, Claude): `scratch/tracer/cost.maxpat` (`build_cost.py`, `cost.js`), writes `drift_cost.txt`. Five minutes of script times at 60 fps with restarts (frame and grid read), then frame time at uncapped rate: without the tracer, mesh off, 1 mesh, 8 meshes. Sequence dry-run under node; not yet run in Max.
  - **Not met, by a small margin** (run by Matt, read by Claude, 2026-12-30, `probe_cost_20261230.txt`): 3,000 dots at 1080p, script 1.74 ms mean (frame and grid read), worst 5 s window 2.54; one mesh draw 0.3 to 0.4; together about 2.0 to 2.1 ms, field and composite pix not counted. **Accepted** (Matt, 2026-12-30): default stays 3,000 dots and the figure stands; no GPU dots.
- [x] T008 [US1] **Grid size for outlines.** 96, 128, 192 and 256 on the long side on T005's frames: distance from a dot's cell to the true edge on the made frames, and script and readback time. Matt picks from the two best by eye on the webcam. If it is not 192, check T005's limits and T007's cost again at the chosen size.
  - Offline (Claude, 2026-12-30, `probe_grid_20261230.txt`): median dot 3 to 4 px from a true edge at every size; 90% within 28 px at 96 and 18 to 19 at 128, 192 and 256; 256 costs more and gains nothing. Two best: 128 and 192. `scratch/tracer/drift_motion.maxpat` now has `gridsize 128` and `gridsize 192` buttons; **Matt picked 128** (live, webcam, 2026-12-30). Recheck at 128: T005's limits pass on the made frames and on the recording's three (offline). T007's cost was not rerun at 128: inferred cheaper than the accepted 192 figure (smaller grid to read); T018 measures it on the module.
- [x] T009 Record the answers here and in `plan.md` (P-1, P-10 to P-12). Matt's go for Phase 1. Commit. (Matt: "Commit and start", 2026-12-30.)

**Verify**: test: the limits in T005 and T007; manual: Matt on the webcam (T006, T008).

## Phase 1: offline core, Drift (Block 1)

**Verify**: test: `tests/run.sh -q tests/modules/tf_tracer/test_tracer.py` -> all pass

- [x] T010 [US1, US2] `package/javascript/f_tf_tracer.js`, math part: grid to `m`, the change measure, births, movement, deaths, tails, vertices (plan P-1, P-7 to P-12). Small functions, seeded random source.
- [x] T011 [US1, US2] `tests/modules/tf_tracer/run_script.js` and `test_tracer.py`: on a saved moving field, dots stay on edges and no dot moves farther than Speed allows in a frame; no births in flat areas; dots on a weakened edge fade out; a higher Threshold leaves dots only on stronger edges; half set off each way; at Motion 1 a still edge gets no new dots once settled and a moving one does, and at Motion 0 both do. 16:9, 1:1, 9:16.
- [x] T012 [US1] Tests of the edges: an all-zero grid (no dots), isotropic areas, a single edge cell (no pile), Count and every control at both ends, a change of frame shape.
  - T010 to T012 done offline (Claude, 2026-12-30): `package/javascript/f_tf_tracer.js` (math only), `run_script.js`, `test_tracer.py` 11/11 (`tests/logs/20261230-163814-offline.log`). Two differences from the scratch script: each dot's head reaches half a width ahead, so it has a length at Speed 0, and "has changed" decays by time, not by read. Restarting on a new frame shape is the Max side's job (T016). Not run in Max; its speed there is not measured.
- [x] T013 Commit. (Matt: "Commit and continue", 2026-12-30.)

**Checkpoint**: Drift's rules hold on saved grids, without Max.

## Phase 2: codeboxes (Block 2)

- [x] T014 [US1, US4] `src/f_tf_tracer/codebox_field.gen`, `codebox_dots.gen`, `codebox_over.gen` (`jit-gen-codebox` skill first).
- [x] T015 [US1, US4] `tests/modules/tf_tracer/bench_tracer.py`, registered in `tests/lib/benchdeps.py`: each stage against the mirror at a non-square size; GPU cost at 1080p (`bench-test-authoring` skill first). Commit.
  - Benched (Claude, in Max, 2026-12-30, `tests/logs/20261230-164004-bench.log`): 4/4; field and dots match the mirror exactly, over within 6e-8, at 16:9, 9:16 and 1:1. Cost at 1080p, upper bounds, not resolved: field 0.38, dots 0.72, over 0.73 ms, 1.8 in all. These were not in T007's accepted 2.1 ms. Not yet committed.

**Verify**: test: `tests/bench.sh --changed -q`

## Phase 3: module, Drift (Block 3): stories 1, 2 (P1) and 4 (P1)

**Independent test**: camera into `f_tf_tensormap`, its outlet 0 into inlet 0, nothing else.

- [x] T016 [US1, US2, US4] `src/f_tf_tracer/definition.py`: two inlets, two outlets, the script, mesh and capture, panel (plan, Controls, without Mode, Extra and Fade), bypass that stops the script (`vsynth-bpatcher` skill first). Build; drift, contract and layout tests offline.
  - Built (Claude, 2026-12-30): `package/patchers/f_tf_tracer.maxpat`, the script's Max side, `timing 1` for the T018 log. Offline: script, contract, drift, layout, cord, menu, launcher and reference page tests pass. The script's Max side run in node against stand-ins. Opened alone in Max: 0 console lines. **Not yet seen drawing in a render context** (T017, T018). Listed early so the list tests pass: README row marked unverified, `NOT_IN_MENU`, launcher, demo stub row (T023 keeps the helpfile and the menu entry).
- [x] T017 [US4] `bench_tracer_module.py` and the module contract bench: outlet 0 the same with and without inlet 1; outlet 1 is inlet 1 plus the dots, or the dots on black; bypass black on outlet 0 and inlet 1 on outlet 1; unconnected inlet 0 gives no dots. See `P-bench-crash`. Commit.
  - Done (Claude, in Max, 2026-12-30). Contract bench 2/2 (`tests/logs/20261230-164745-bench.log`); module bench 7/7 (`…-165005-bench.log`). Found and fixed: at Motion 1 a still edge kept getting new dots, because births are drawn by share and the leftover of one change never reaches zero; a weight of .05 or less now gives none (`test_motion_1_empties_after_one_change`, script tests 12/12). At 640 x 640, about 2,700 dots: script 1.2 to 1.5 ms a frame, grid read 0.2 to 0.3, 59 to 60 fps. On a made field 3,000 dots fill the edges solid: T018 judges the default.
- [x] T018 [US1, US2, US4] Matt looks: the webcam (success criterion 1); Motion; the camera into inlet 1; dot size and tails; 60 fps with `f_tf_tensormap` (success criterion 5). Claude reads script time from a five-minute log (`G-v8-slow`).
  - **Passed** (Matt, live, 2026-12-30, look patch): people read as moving outlines and the dots over the picture are usable ("Both are good"); Motion and the defaults as below. The five-minute timing reading was skipped.
  - 2026-12-30, Matt (look patch): no difference between Motion 0 and 0.5. Cause (offline): Count filled every edge, so weighting births changed nothing below 1. Changed, on Matt's "Thin them": Motion now thins what is drawn; a still edge shows 879 / 499 / 243 / 101 / 0 dots at Motion 0 / .5 / .75 / .9 / 1, the changing edge keeps about 500. Motion 0 is as before. A moving edge no longer gets extra dots at high Motion. Script tests 12/12; module bench 7/7 (`tests/logs/20261230-165750-bench.log`). **Matt, live, 2026-12-30: Motion 0.5 now differs from 0** ("It does"). The other T018 looks are still open.
  - Matt, live, 2026-12-30: "current defaults seem fine" (look 4: Size, Tail and Count stay). Timing run: reported done, but Max's log holds no timing lines from the look patch (the only ones are the module bench's), so there are no figures. **Skipped** (Matt, 2026-12-30): no five-minute reading, so `G-v8-slow` is not checked for this module; the bench's short windows are the only timing (640 x 640).

**Verify**: manual: Matt reads people as moving outlines through the module, as through `scratch/tracer/`.

## Phase 4: Beads (Block 4): story 3 (P2)

**Independent test**: `f_tf_author` outlet 0 into inlet 0, one Loop and one Delta.

Plan P-14 decided (Matt, 2026-12-30): each mode keeps its own Count, Speed and Size.

- [x] T019 [US3] Beads in the script's math part: finding, exits, tracing, duplicates, extra lines, out-and-back motion, fade, tails (plan P-2 to P-5, P-7). Tests under node: paths within 2 degrees of the formula away from singularities; Loop and Delta within 1% of the frame height; one exit and three; an even grain (extra lines only); more singularities than the cap; `extra` 0.
  - Offline by Claude, 2026-12-30: `makeBeads` in `f_tf_tracer.js`, `test_tracer.py` 19/19. Author fields at 1920 x 1080 through the grid mirror: found and placed within 1% of the height, exits 1 / 3 / 4, paths within 0.62 degrees of the formula (worst of four cases; the Whorl has no line to compare). At 768 x 432 the field pix's 4 x 4 reads sit half a pixel off and the worst was 2.4 degrees. Count is spread by line length. Not wired to Max and not run there; the retrace is untimed with this code (T003's 2 to 3 ms was the scratch probe's).
- [x] T020 [US3] Mode menu, Extra and Fade in `definition.py`; retrace only on a changed grid, at most every other frame (P-6); a mode change clears the dots (P-13). Build; offline tests; module bench. Commit.
  - Claude, 2026-12-30: built. The script holds Count, Speed and Size per mode, sends the current set to the dials on a mode change, and names itself `tracer_memory` so pattr can store both sets; **saving and restoring a preset is not tested**. Script tests 20/20 (mode switching with Max stubbed); module bench 8/8, Beads dots all on the lines the script traces offline from the same field (`tests/logs/20261230-171020-bench.log`); contract bench 2/2. The retrace is not timed in the module.
- [x] T021 [US3] Matt looks: the author field beside `scratch/tensor_dots/`; dragging points; dot size.
  - 2026-12-30, on Matt's ask (Motion does nothing in Beads): each mode now shows only its own controls; Extra takes Thresh's place (`arrange` cells can be shared). Offline tests pass. **Matt, live, 2026-12-30: the panel looks right** in both modes. Then, on Matt's ask, Motion and Life became number boxes, three dials over four number boxes; **Matt, live, 2026-12-30: spacing is right.** Module bench not rerun after these layout changes: two tries on 2026-12-30 failed. Max crashed in the render as the bench patches were opened beside the look patch, then a fresh Max crashed on its first `v8` (gate `P-bench-crash`); after that the bench answered "busy". Rerun the same evening with the look patch closed (Claude, in Max): module bench 8/8, contract bench 2/2.
  - **Matt, live, 2026-12-30: the five looks in `scratch/tensor_dots/beads_look.maxpat` pass.**

**Verify**: test: the node tests in T019; manual: Matt compares with the scratch patch.

## Phase 5: close-out (Block 5)

- [x] T022 `docs/f-reference/f_tf_tracer.md`, module-inventory rows, `f_tensor_type.md` family table, provenance and Sources.
  - Done (Claude, offline, 2026-12-30): `docs/f-reference/f_tf_tracer.md`, inventory and type rows, provenance level row (Green).
- [x] T023 `package/help/f_tf_tracer.maxhelp` (`f-helpfile` skill), README row and demo stub row, Tensor family in `src/f_modules/menu.py` and `src/f_menubar/bar.py`; regenerate menu, launcher and reference pages.
  - Done (Claude, offline, 2026-12-30): helpfile (Drift chain; Beads in text), README row, demo stub note, menu and menubar entries, generated files. `check_cords` 0 / 0 / 0.
- [x] T024 Preflight report cited; Matt's helpfile look; move to `stable/` on Matt's go. Commit.
  - `build/py.sh build/preflight.py f_tf_tracer --tests`, 2026-12-30 (Claude): 11 ok, 0 RED, 1 exempt, 7 owed (carryover by eye, demo stub, two live looks, three benches it does not run; those passed earlier the same day, T020 and T021). The fresh-context text review (preflight 2a) has not been run.
  - **Matt, live, 2026-12-30: the helpfile passes.** Moved to `stable/` on Matt's go ("Move and test", 2026-12-30).

**Verify**: command: `build/py.sh build/preflight.py f_tf_tracer` -> 0 RED

## Order

Phase 0 blocks everything, and T005 comes first in it. Phases 1 to 3 give Drift (stories 1, 2, 4). Phase 4 can be
deferred without changing them.
