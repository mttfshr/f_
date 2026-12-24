# Tasks: f_crack

Spec: `spec.md`. Plan: `plan.md`. Created 2026-12-22 (Claude, offline). D1 to D7 decided by Matt the same day.
Commit at each checkpoint. Bench runs: announce first, Max in front, hold if Matt is using the machine. Each record line says who
observed what (offline by Claude, or live by Matt) and when. **[Matt]** marks a task that needs him.

## Phase 0: answers and probes

- [x] T001 **[Matt]** D1 to D7 in `spec.md`: "Agree with all seven" (Matt, chat, 2026-12-22).
- [x] T002 [US3] `.specify/cracks/spike/hit.js`: `hit x y` and `wet` offline in Node on the spike's own film, limits written first (seen within 0.5 s, 40% within 3 s; cracks at least twice as long as the hit's radius). A clip for Matt. **Run 2026-12-22 (Claude, offline): results in `spec.md`, "Hits". Two limits missed on a cracked film; passes half a second after `wet`. Matt, 2026-12-23, on the clip: "Keep it as a dent".**
- [x] T003 Read the two papers named in `ideas/cracks_craquelure.md` and check `docs/max-reference/jit_fx.md` and `docs/vsynth-reference/module-inventory.md` for crack looks. Update Sources and Overlap in `spec.md`. **Done 2026-12-23 (Claude, offline; papers read by a subagent):** same family of model as Leung and Neda, nothing taken; no crack look in jit.fx or Vsynth. No change to the plan.
- [x] T004 Probe patch in `scratch/lines/`: a `v8` script that loads a second file with `require` from the package's `javascript` folder. **[Matt]** opens it once; Claude reads the result. Settles P-4. Patch made 2026-12-23 (`.specify/max_probes/`, `draw_probe`), tested offline in a stand-in Max; run. **Passes: `require` loads the file from the package's folder and from beside the patch; P-4 settled, a shared `f_lines.js` works** (`.specify/max_probes/draw_result_1.txt`, live run by Matt 2026-12-23, read by Claude).

## Phase 1: offline core

**Verify**: test: `tests/run.sh -q tests/modules/crack/test_crack.py` -> all pass

- [x] T005 [US1, US2, US3] `package/javascript/f_crack.js` from `.specify/cracks/spike/gl_cracks.js`: rates per second (P-2), any frame shape (P-3), cap by width (P-5), messages, restart. No script globals inside loops. Small functions, one item per call (`docs/max-reference/v8_script_speed.md`). **Done 2026-12-23 (Claude, offline, not run in Max):** with `package/javascript/f_lines.js` (the shared drawing, P-4). Same points, breaks and lines as the spike over 1,500 frames, three settings. Three changes to the plan: Steer is stronger (1.45 for 1.05: it missed the 3 times limit at Matt's defaults, 2.6 to 3.9; now 3.4 or more at four settings); the dent is 1.25 times the clip's; a new film is built over several frames while the old one stays up (P-7: it took 6 to 39 ms in one go). Node: .45 ms a frame at the defaults, 7 to 8 ms at Spacing 16 with Shrink and Bond at the top. With Node's compilers off, 18 ms at the defaults: the slow state of `G-v8-slow` would hurt here, so its log matters.
- [x] T006 [US1] `tests/modules/crack/test_crack.py` with `run_script.js`: connected share, directions against the net, still changing after five minutes, at 16:9, 1:1 and 9:16, and at 30 and 60 fps. **Done 2026-12-23 (Claude, offline), 14 of 14, `tests/logs/20261223-180003-offline.log` (T006 to T009).** Busiest direction 1.1 to 1.4 times the mean over six fine films (limit 2); up to 1.8 in a 9:16 frame at the defaults, which holds few cracks.
- [x] T007 [US2] Same file: dark against bright with Steer; cracks close under a moving light with Heal; a still picture settles.
- [x] T008 [US3] Same file: both ends of every control for five minutes, finite and under the cap; Dry gets its range here. **Dry is 0 to 1, default .5:** from `wet` to 80% cracked in 22 s at 0, 3.5 s at .5, 3 s at 1. Hits half a second after `wet`: at least 3 directions in 11 of 12, but twice the radius in only 7 of 12 (the old limit was 10); more strength did not lengthen them. One every half second for 30 s: 1.7 times the untouched film's cracks (limit 2).
- [x] T009 `tests/modules/crack/crack_mirror.py`: the line and wet pictures from the script's own mesh, against the exact nearest segment. No line pixel off by more than .1 but .2%, at 16:9 and 9:16, thin and wide.
- [x] CHECKPOINT: commit.

## Phase 2: codeboxes

**Verify**: command: `tests/bench.sh -q tests/modules/crack/bench_crack.py` -> all pass

- [x] T010 [US1, US2, US4] `src/f_crack/codebox_pic.gen`, `codebox_line.gen`, `codebox_wet.gen` (`jit-gen-codebox` skill first).
- [x] T011 `tests/modules/crack/bench_crack.py`, registered in `tests/lib/benchdeps.py` (`bench-test-authoring` skill first): each stage against T009 at a non-square size; GPU cost at 1080p against 5 ms. **T010 and T011 done 2026-12-23 (Claude, in Max, codebox bench 4 of 4, `tests/logs/20261223-180618-bench.log`):** at 320 x 180 and 180 x 320 the picture, line and wetness stages match the mirrors within 7e-7, 5e-5 and 2e-5. Cost at 1080p at most 1.8 ms together, an upper bound; drawing the mesh is not in it, so NF-002 waits for the module. The picture grid is 64 x 64 for any frame shape, and the lights shrink in a narrow frame.
- [x] CHECKPOINT: commit.

## Phase 3: module

**Verify**: command: `build/py.sh build/drift.py -v f_crack` -> no drift; the contract bench passes

- [x] T012 [US1 to US4] `src/f_crack/definition.py`: scene, picture inlet with two default lights, two outlets, panel, bypass that stops the script (`vsynth-bpatcher` skill first). The `demo_crack` stub row in `README.md` in the same change. **Built 2026-12-23 (Claude).** Dials Shrink, Bond, Dry, Run, Level (they set the character); number boxes Spacing, Width, Band (set once or scale); switches Heal, Steer; buttons Hit, Wet, Restart. Beyond the spec: `hit` with no place picks one, which is what the Hit button sends. Two new dial glyphs (`crack_run`, `wet_band`). The builder now accepts a control-only first inlet (`inlet_fanout: {"texture": []}`): a texture sent there drew over the cracks. `f_jam` has the same cord, not checked. In `NOT_IN_MENU` until T020.
- [x] T013 `tests/contracts/bench_modules.py` row and `tests/modules/crack/bench_crack_module.py`: unconnected it draws and changes; bypass is black and stops; a new frame shape starts over, a new size does not. **Done 2026-12-23 (Claude, in Max): module bench 8 of 8 (`tests/logs/20261223-182506-bench.log`), contract bench 2 of 2 (`tests/logs/20261223-182502-bench.log`).** The frame shape and size part is offline only (`test_crack.py`, 15 of 15). A picture bright in one corner closes that corner and no other, so nothing is flipped.
- [x] CHECKPOINT: commit.
- [x] T027 What is missing (Matt, 2026-12-23): "it's 2 and 3", a field along the lines and the moment of breaking (spec, "Flow and flash").
- [x] T028 Outlets 2 and 3: `codebox_flow.gen`, break time and direction in the script, variable `pad` in `f_lines.js`, Reach and Fade; panel rows redone (menus excepted: dials, five number boxes, then buttons and switches). Offline 21 of 21 (Claude, `tests/logs/20261223-200307-offline.log`). Script in Node, median .71 ms at the defaults (.55 before) and 10.8 at the worst settings.
- [x] T029 Benches in Max for T028. **Done 2026-12-23 (Claude, in Max): codebox bench 5 of 5 (`tests/logs/20261223-200716-bench.log`), module bench 12 of 12 (`tests/logs/20261223-200738-bench.log`), contract bench 2 of 2 (`tests/logs/20261223-201129-bench.log`).** A step along the flow stays on the crack 97% of the time (offline 95 to 96), so nothing is flipped; the flash is dark when settled and .99 at 1.5 s after Wet. Four codeboxes at 1080p at most 2.4 ms, the two mesh draws not in it. **Five-minute script log (`script_time_2.txt`, 640 x 640, four restarts, a `wet`, Spacing 30 at the end):** .8 to 2.0 ms a frame against 4, no steady climb; it differs from film to film. Slowest call 7 ms.
- [ ] T014 **[Matt]** [US1, US2] Unconnected for five minutes; a slow picture; live video; 9:16.
- [ ] T015 **[Matt]** [US3, US4] Every control, `hit`, `wet`, panel layout; outlet 1 driving another module. He sets defaults.
- [ ] T016 Two copies in one patch. Claude reads script time and frame rate from the log against NF-001, and the restart time (P-7). **Script time done 2026-12-23 (Claude, in Max at 640 x 640, `script_time_1.txt`):** 61 windows of 5 s with four restarts, a `wet` and a change of Spacing: film and drawing .4 to .9 ms at Spacing 40, up to 1.4 at 30, limit 4; slowest call 6 ms, at a restart. Two copies do not affect each other (module bench). Left: frame rate, and two copies in Matt's own patch.
- [x] T023 Band removed (Matt, 2026-12-23: "we don't need the band"): control, script, wetness stage, glyph, tests. Hit, Wet and Restart now sit in one row beside Spacing and Width. Offline 15 of 15 (Claude, `tests/logs/20261223-183212-offline.log`).
- [x] T025 The two built-in lights removed (Matt, 2026-12-23), spec D3 reversed. Unpatched it cracks once and holds. Offline 15 of 15 (Claude, `tests/logs/20261223-183900-offline.log`). `test_dry` now times recovery on a still film: about 15 s, 1.5 s and 1 s at Dry 0, .5 and 1, so the top half of the dial does little (for T017).
- [x] T026 Field output: the pull as a vecfield on outlet 1, in place of wetness (Matt, 2026-12-23: "Build it"). New `codebox_field.gen`, `makeTearer` in the script, Gain; `codebox_wet.gen` gone. Offline 18 of 18 (Claude, `tests/logs/20261223-185301-offline.log`): no gaps, .03 px median error at the film's points at the defaults; 5 of 91 open cracks not pointed away from at the most extreme setting tried. Script in Node, median .55 ms at the defaults and 8.6 at the worst settings (Spacing 16, Shrink and Bond .2).
- [x] T024 Rerun in Max after T023, T025 and T026. **Done 2026-12-23 (Claude, in Max): codebox bench 4 of 4 (`tests/logs/20261223-185619-bench.log`), module bench 10 of 10 (`tests/logs/20261223-185637-bench.log`), contract bench 2 of 2 (`tests/logs/20261223-185557-bench.log`).** The field points away from the lines across and down within 8% of the offline figure, so nothing is flipped. Script .9 to 1.8 ms a frame at the defaults with a restart (limit 4); the last windows were the slowest, and there is no five-minute log since the field was added (`G-v8-slow`). Three codeboxes at 1080p at most 1.7 ms; the two mesh draws are not in it.
- [ ] T017 Tuning goes back into `src/f_crack/` and the mirror; tests rerun. Commit.

## Phase 4: close-out

**Verify**: command: `build/py.sh build/preflight.py f_crack` -> no RED

- [x] T018 `docs/f-reference/f_crack.md`, two rows in `docs/f-reference/module-inventory.md`, the `docs/provenance.md` row. Credit whatever T003 found.
  - 2026-12-23 (Claude, offline): doc, inventory rows, provenance row, credits line. The two papers are credited as read afterward.
- [ ] T019 `package/help/f_crack.maxhelp` (`f-helpfile` skill). **[Matt]** opens it once.
  - 2026-12-23: written by Claude, offline, **not opened in Max yet**. Shows the lines, and a picture carried along the cracks by `f_vf_advect` (outlet 2); that pairing has not been run.
- [x] T020 README Patches row (110 characters) and `src/f_modules/menu.py` (Patterns is the proposal; the family is Matt's), then regenerate menu, launcher and reference pages. Verify: `tests/run.sh -q tests/build/test_launch.py`, `tests/run.sh -q tests/build/test_refpages.py`.
  - 2026-12-23 (Claude): in the menu under **Solvers**, not Patterns: since the 2026-12-22 split Patterns holds closed formulas and tables, and Solvers states stepped from an equation. The family is still Matt's to change. Launcher, menu and reference page tests pass (`tests/logs/20261223-202224-offline.log`).
- [x] T021 `module-preflight` skill; counts recorded here. Reconcile `gates.md` (`P-pattern-gen`), the root `.specify/plan.md` and this file.
  - 2026-12-23: `build/py.sh build/preflight.py f_crack`: 9 ok, 0 RED, 1 exempt (controls that drive the script, listed in `KNOWN_ISSUES`), 3 owed. Two owed lines are looks in Max: the module (T014, T015) and the helpfile (T019). The third, sources without a link, was checked by eye: our own notes and model memory, nothing missing from the doc.
  - Panel checked by Claude from the definition, 2026-12-23: Shrink, Bond, Dry, Run, Level are dials (they set the character; rule 1, five is within the limit); Spacing, Width, Reach, Fade are number boxes (they scale or are set once; rule 1); Gain is one (companion amount; rule 2b); Heal and Steer are two-way buttons; Hit, Wet and Restart are actions. The dials come first (rule 3), and every dial and number box has a glyph. No mismatch found. Which controls are played live is assumed.
  - Reviewed offline by Claude (fresh context), 2026-12-23, on Matt's go: R1 pass, R2 pass, R3 fail, R4 fail, R5 concern; advisory, Matt decides. Checked against the files:
    - R4 holds: the doc's Provenance says the irregular net came from a summary of Tarasevich and others, while the helpfile, credits and spec say the papers were only compared afterward. The history shows the doc is wrong: "An irregular net would help" was in the idea note on 2026-12-21 (`6ac0cac7`), and the papers first appear on 2026-12-22 (`cb2d4015`). The spec's "which is why ours is irregular" (Leung and Neda) has the same fault. **Both fixed 2026-12-23 on Matt's go; the review predates the fixes.**
    - R3 is the looks still owed (T014, T015, T019), which the README row and helpfile do not mention. Matt's call.
    - R5 does not hold: the helpfile's button sends `hit 0.5 0.5`, the middle. The note now names it.
    - Not covered: Max behavior, patcher contents.
- [x] T022 **[Matt]** Go for `.specify/stable/f_crack/`.
  - 2026-12-23: "close out f_crack" (Matt). After the review: "Fix and move" (Matt). Moved the same day, with T014 to T017 and T019 still open: Matt's looks, the frame rate, and any tuning from them.

## Order

T002 blocks the `hit` part of T005. T004 decides which file the drawing goes in, so before T005. T011 needs T009 and T010. T014 and T015 in any order.
