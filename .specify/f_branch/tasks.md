# Tasks: f_branch

Spec: `spec.md`. Plan: `plan.md`. Created 2026-12-22 (Claude, offline). 
Commit at each checkpoint. Bench runs: announce first, Max in front, hold if Matt is using the machine. Each record line says who
observed what (offline by Claude, or live by Matt) and when. **[Matt]** marks a task that needs him.

## Phase 0: probes in Max

- [x] T001 Read a source for growth by space colonization, with its license (`docs/provenance.md` first). Update Sources in `spec.md`. Blocks T005. Done 2026-12-23 (Claude, offline): Runions, Lane and Prusinkiewicz 2007. Method only, our own code: green on the barometer, cite it. The rules match ours; differences are in `spec.md`, Sources.
- [x] T002 [US1] Probe patch in `scratch/branch/`, made by a script: 1,500 and 4,000 segments of varying width and brightness, packed as plan P-4 and drawn with P-5's depth. It reports values that do not match the exact answer, by pixel. Patch made 2026-12-23 (`.specify/max_probes/`, `draw_probe`), tested offline in a stand-in Max; run. **Passes: every one of 68,369 drawn values bit-exact, line and brightness wrong at 1 pixel at 4,000 segments** (`.specify/max_probes/draw_result_1.txt`, live run by Matt 2026-12-23, read by Claude).
- [x] T003 [US1] Same patch: `ideas/light_branches_speed.js` wrapped for `v8`, growing under a moving light and under a whole-frame flash. It logs script time per 5 s window with segment count. Patch made 2026-12-23 (`.specify/max_probes/`, `draw_probe`), tested offline in a stand-in Max; run. **Moving light, about 1,300 segments: growth .3 to .4 ms and mesh 1.1 once warm, but 3.3 ms and 1.1 in the first 15 s. Flashes, up to 7,140 segments: 2.2 ms together, slowest frame 38 ms in the first 5 s, then 8 to 9; 60 fps on average** (`.specify/max_probes/draw_result_1.txt`, live run by Matt 2026-12-23, read by Claude).
- [x] T004 **[Matt]** Runs it once. Claude reads the results, records them here and settles P-3 to P-5 against NF-001. 2026-12-23: P-3, P-4 and P-5 settled as planned (limited searches stay, for the slowest frame). NF-001 is met once warm (1.5 ms) and missed in the first 15 s (4.4 to 4.6 ms): see `docs/max-reference/v8_script_speed.md`.

## Phase 1: offline core

**Verify**: test: `tests/run.sh -q tests/modules/branch/test_branch.py` -> all pass

- [x] T005 [US1, US3] `package/javascript/f_branch.js`: growth and pulling back tied to time (P-2), limited searches (P-3), any frame shape, cap with a message, default lights. No script globals inside loops. Small functions, one item per call (`docs/max-reference/v8_script_speed.md`). **Done 2026-12-23 (Claude, offline in Node, `tests/logs/20261223-210205-offline.log`).** Every segment in the same place as `ideas/light_branches_speed.js` on 900 frames each of the four clips (or the whole clip if shorter). It records what outlets 2 and 3 need (spec D7). Growth and drawing together, median: .6 ms under a moving light, 1.7 on the camera clips, about 3 at 4,000 segments. **Node, not Max.**
- [x] T006 [US2] Same file: `root`, `cut x y`, `cut`, `replant`, falling pieces (P-7). **Done 2026-12-23 (Claude, offline, same log).**
- [x] T007 [US1] `tests/modules/branch/test_branch.py`: at least 70% of bright points reached, at most 15% of tips in the dark, no growth in size over two minutes, on the three clips of `ideas/light_branches_spike.py`; the same at 30 and 60 fps. **Done 2026-12-23 (Claude, offline, same log), with one exception.** Moving light: 98 to 99% reached, 4 to 5% of tips dark, second minute no larger than the first. Camera clips: 100%, 1%. Growth over two minutes is judged on the light only; the videos are shorter and do not repeat. **Handheld misses at the default Density: 66%,** because it wants 6,767 segments and the cap is 4,000 (with the cap at 9,000 it reached 100%). D5 accepted this. At Density .35 it reaches 75 to 77%, and that is what the test holds it to.
- [x] T008 [US2] Same file: no segment over 1.5 times its length while dragged; each move seen within 0.5 s and 40% within 3 s; 70% of bright points reached again within 2 s of a cut near the root. **Done 2026-12-23 (Claude, offline, same log).** Drag, two cuts at a place, `cut` alone and replant: seen within .07 s, at least 140% different within 3 s under a moving light. Reached during a drag at worst 74%, 1 s after it 100%. A cut on every beat (0.5 s) keeps the tree small, 72 segments, as the spec accepts.
- [x] T009 [US3, US4] Same file: five minutes unconnected, never empty or still; both ends of every control, finite and under the cap; Speed 0 holds. **Done 2026-12-23 (Claude, offline, same log).** Three frame shapes at 30 and 60 fps. Linger 1.5 s keeps everything while two lights trade places every half second; Linger 0 keeps a third.
- [x] T010 [US1, US5] `tests/modules/branch/branch_mirror.py`: line and tips from the script's own meshes, against the exact nearest segment; every tip has its dot. **Done 2026-12-23 (Claude, offline, same log).** Line, tips, flow and flash at three sizes: at most 1% of drawn pixels off by more than .1. Largest single flow error 1.0, at rare pixels, probably between branches that run opposite ways (inferred).
- [x] CHECKPOINT: commit. 2026-12-23, `test_branch.py` 21 of 21.

## Phase 2: codeboxes

**Verify**: command: `tests/bench.sh -q tests/modules/branch/bench_branch.py` -> all pass

- [x] T011 [US1, US5] `src/f_branch/codebox_pic.gen`, `codebox_line.gen`, `codebox_tips.gen`, `codebox_flow.gen` (mirrors: `branch_mirror.stage()`; the flow starts from `f_crack`'s) (`jit-gen-codebox` skill first). **Written 2026-12-23 (Claude).** Four files, not five: the flow and the flash are two outputs of `codebox_flow.gen`, as in `f_crack`. The picture grid is 90 high and as wide as the frame's shape asks (`gw`).
- [x] T012 `tests/modules/branch/bench_branch.py`, registered in `tests/lib/benchdeps.py` (`bench-test-authoring` skill first): each stage against T010 at a non-square size; GPU cost at 1080p against 5 ms. **Done 2026-12-23 (Claude, in Max, `tests/logs/20261223-211358-bench.log`): 5 of 5.** Every stage matches the mirror at 320 x 180 and 180 x 320, bypass included. Cost at 1080p at most 2.4 ms for all four together (upper bounds: pic .2, line .7, flow .7, tips .7), without the two mesh draws, which this bench cannot see. A first run failed on the test's own mistake (it expected two outputs, the bench returns four).
- [x] CHECKPOINT: commit. 2026-12-23.

## Phase 3: module

**Verify**: command: `build/py.sh build/drift.py -v f_branch` -> no drift; the contract bench passes

- [ ] T013 [US1 to US5] `src/f_branch/definition.py`: scene, picture inlet that tells the script `patched 0` or `1` (the lights are in the script), four outlets, messages, panel, bypass that stops growth (`vsynth-bpatcher` skill first). The `demo_branch` stub row in `README.md` in the same change.
- [ ] T014 `tests/contracts/bench_modules.py` row and `tests/modules/branch/bench_branch_module.py`: unconnected it draws and changes; bypass is black on every outlet (no flow on outlet 2) and stops; a new frame shape starts over.
- [ ] CHECKPOINT: commit.
- [ ] T015 **[Matt]** [US1, US3] Unconnected; a light swept by hand; live video; 9:16.
- [ ] T016 **[Matt]** [US2] Drag, cut and replant from a controller, and a cut on a beat.
- [ ] T017 **[Matt]** [US4, US5] Every control, panel layout, the tips, the flow and the flash in another module. He sets defaults.
- [ ] T018 Two copies in one patch; script time and frame rate from the log against NF-001.
- [ ] T019 Tuning goes back into `src/f_branch/` and the mirror; tests rerun. Commit.

## Phase 4: close-out

**Verify**: command: `build/py.sh build/preflight.py f_branch` -> no RED

- [ ] T020 `docs/f-reference/f_branch.md`, two rows in `docs/f-reference/module-inventory.md`, the `docs/provenance.md` row. Credit the source read in T001.
- [ ] T021 `package/help/f_branch.maxhelp` (`f-helpfile` skill). **[Matt]** opens it once.
- [ ] T022 README Patches row (110 characters) and `src/f_modules/menu.py` (Patterns is the proposal; the family is Matt's), then regenerate menu, launcher and reference pages. Verify: `tests/run.sh -q tests/build/test_launch.py`, `tests/run.sh -q tests/build/test_refpages.py`.
- [ ] T023 `module-preflight` skill; counts recorded here. Reconcile `gates.md` (`P-pattern-gen`), the root `.specify/plan.md` and this file.
- [ ] T024 **[Matt]** Go for `.specify/stable/f_branch/`.

## Order

T002 and T003 go in one patch, so T004 is one session. T004 blocks T005. T006 follows T005. T012 needs T010 and T011. T015 to T017 in any order.
