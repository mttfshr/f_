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

- [x] T013 [US1 to US5] `src/f_branch/definition.py`: scene, picture inlet that tells the script `patched 0` or `1` (the lights are in the script), four outlets, messages, panel, bypass that stops growth (`vsynth-bpatcher` skill first). The `demo_branch` stub row in `README.md` in the same change. **Built 2026-12-23 (Claude); no drift.** Dials: Speed, Linger, Level, Density. Number boxes: Width, Reach, Gain, Fade. Buttons: Cut, Restart. Messages only: `root`, `replant`, `timing`, and `cut` with a place. The script got a seventh outlet (6), which sets the picture stage's size for the frame's shape; offline tests rerun, 21 of 21 (`tests/logs/20261223-212350-offline.log`).
- [x] T014 `tests/contracts/bench_modules.py` row and `tests/modules/branch/bench_branch_module.py`: unconnected it draws and changes; bypass is black on every outlet (no flow on outlet 2) and stops; a new frame shape starts over. **Done 2026-12-23 (Claude, in Max): module bench 10 of 10 (`tests/logs/20261223-213316-bench.log`), contract bench 2 of 2 (`tests/logs/20261223-212902-bench.log`).** Three earlier runs were red, 9 of 10 each, all in the root, cut and replant test and all from how it measured: a trailing trunk shifted the "foot" of a root that was in place, and tip count stood in for the light reached (a dragged tree carries about a third more tips, still, 4 s after it stops). It now measures distance to the root, and the spec's own 70% of the light within 2 s of a cut (99% reached).
  - Script time in Max, 640 x 640, one copy: 1.1 ms at the defaults (slowest 5 s window 1.2 in this run, 1.9 over all four; limit 4). **A white picture at Density 1: 5.1 to 5.3 ms, steady.** NF-001 gives no ms limit there, it asks for 60 fps; frame rate not measured (T018).
  - **Whiskers in the flow, found and fixed 2026-12-23 (Claude; Matt asked for it before his look).** Thin lines fanned out at the joints. Cause: where pieces join, their round ends are equally near, and being 12 flat sides each they took turns pixel by pixel. `f_lines.js` has a new option, `tuck`, that draws a piece's starting end 1% smaller, so the parent has the outside of the joint; off by default, and `f_crack`'s drawing is the same byte for byte. Flow pixels unlike both neighbors: .021 to .029 before, .002 after, offline and in Max. Offline 22 of 22, `f_crack` 21 of 21 (`tests/logs/20261223-215313-offline.log`); module bench 10 of 10 (`tests/logs/20261223-220252-bench.log`); contract bench 2 of 2 for both modules (`tests/logs/20261223-215810-bench.log`). One run before it was 8 of 10: Max lost its `vsynth` context midway (`tests/logs/20261223-215850-bench.log`; cause unknown). `f_crack` draws its joints the same way and does not use the option.
- [x] CHECKPOINT: commit. 2026-12-23.
- [x] T015 **[Matt]** [US1, US3] Unconnected; a light swept by hand; live video; 9:16.
  - 2026-12-23, live (Matt): "looks are done, keep the defaults". No findings given for the separate points.
- [x] T016 **[Matt]** [US2] Drag, cut and replant from a controller, and a cut on a beat.
  - 2026-12-23, live (Matt): "looks are done, keep the defaults". No findings given for the separate points.
- [x] T017 **[Matt]** [US4, US5] Every control, panel layout, the tips, the flow and the flash in another module. He sets defaults.
  - 2026-12-23, live (Matt): "looks are done, keep the defaults". No findings given for the separate points.
- [x] T018 Two copies in one patch; script time and frame rate from the log against NF-001. **Done 2026-12-23 (Claude, in Max at 1920 x 1080, `tests/modules/branch/bench_branch_module_cost.py`, 2 of 2, `tests/logs/20261223-230025-bench.log`). NF-001 is met.**

  | | Segments | Script, ms a copy | One copy | Two copies |
  |---|---|---|---|---|
  | Defaults, own lights | about 840 | 1.0 to 1.5 | 60 fps; adds 2.4 ms a frame | 59 to 60 fps; the second adds 4.0 ms |
  | White picture, Density 1, Level 0 | 4,000, the cap | 5.0 to 5.7 | 60 fps; adds 12.9 ms a frame | **43 fps**; the second adds 9.1 ms |

  - Ms a frame: the bench at 1000 fps asked for, against the same without the module (1.9 to 2.0 ms). One copy at the cap takes 14.8 ms of the 16.7 there are at 60 fps (20.9 in the worst 2 s when uncapped), so little is left for other modules.
  - Segment counts are offline, from the same script at the same settings. 1,500 segments was not measured by itself: about 2 ms (inferred, between the two rows; limit 4).
  - No frame time with other modules in the patch.
- [x] T019 Tuning goes back into `src/f_branch/` and the mirror; tests rerun. Commit.
  - 2026-12-23: nothing to put back; Matt kept the defaults. The whiskers were fixed before his look (T014).

## Phase 4: close-out

**Verify**: command: `build/py.sh build/preflight.py f_branch` -> no RED

- [x] T020 `docs/f-reference/f_branch.md`, two rows in `docs/f-reference/module-inventory.md`, the `docs/provenance.md` row. Credit the source read in T001.
  - 2026-12-23 (Claude, offline): doc, inventory rows, a line in `f_vecfield_type.md`, provenance row, credits line. The paper is credited as read after the growth was written.
- [x] T021 `package/help/f_branch.maxhelp` (`f-helpfile` skill). **[Matt]** opens it once.
  - 2026-12-23: written by Claude, offline, **not opened in Max yet**. Shows the branches, and a picture carried along them by `f_vf_advect` (outlet 2); that pairing has not been run from the helpfile.
  - 2026-12-23, live (Matt), after the outlet 3 line was added: "Looks right".
- [x] T022 README Patches row (110 characters) and `src/f_modules/menu.py` (Patterns is the proposal; the family is Matt's), then regenerate menu, launcher and reference pages. Verify: `tests/run.sh -q tests/build/test_launch.py`, `tests/run.sh -q tests/build/test_refpages.py`.
  - 2026-12-23 (Claude): in the menu under **Solvers**, beside `f_crack`, not Patterns, which since 2026-12-22 holds closed formulas and tables. The family is still Matt's to change. Launcher, menu, reference page and drift tests pass (`tests/logs/20261223-230749-offline.log`).
- [x] T023 `module-preflight` skill; counts recorded here. Reconcile `gates.md` (`P-pattern-gen`), the root `.specify/plan.md` and this file.
  - 2026-12-23: `build/py.sh build/preflight.py f_branch`: 9 ok, 0 RED, 1 exempt (controls that drive the script, listed in `KNOWN_ISSUES`), 3 owed. Owed: the module look (Matt has done it, T015 to T017), the helpfile look (T021), and sources without a link, checked by eye: our own notes and model memory, nothing missing from the doc.
  - Panel checked by Claude from the definition, 2026-12-23: Speed, Linger, Level, Density are dials (they set the character; rule 1); Width, Reach, Fade are number boxes (they scale or are set once; rule 1); Gain is one (companion amount; rule 2b); Cut and Restart are actions. The dials come first (rule 3), and every dial and number box has a glyph. No mismatch found. Which controls are played live is assumed.
  - Reviewed offline by Claude (fresh context, Sonnet), 2026-12-23, on Matt's go: R1 pass, R2 concern, R3 pass, R4 concern, R5 pass; no fail; advisory, Matt decides. Checked against the files:
    - R4 holds: `package/credits.md` calls pulling back "this project's own work" with no qualifier, while the doc and the spec say it is not claimed as new (the paper names earlier work on shedding branches).
    - R4, the depth-test line drawing is named only in the doc: true, and the same for `f_crack`; model memory, no source to credit. No change proposed.
    - R2 holds in part: outlet 3 has no example destination in the helpfile, though the doc gives one for outlets 1 and 3 together.
    - R5 gap holds: the doc gives no GPU cost, and the spec's NF-002 still says "Not measured", though T012 measured at most 2.4 ms at 1080p for the four stages, without the mesh draws.
    - **All three fixed 2026-12-23 on Matt's go (credits, helpfile, GPU cost in the doc and spec); the review predates the fixes.**
    - Not covered: Max behavior, patcher contents.
- [x] T024 **[Matt]** Go for `.specify/stable/f_branch/`.
  - 2026-12-23: "Looks right, move it" (Matt). Moved the same day.

## Order

T002 and T003 go in one patch, so T004 is one session. T004 blocks T005. T006 follows T005. T012 needs T010 and T011. T015 to T017 in any order.
