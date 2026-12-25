# Tasks: f_soap

Spec: `spec.md`. Plan: `plan.md`. Created 2026-12-23 (Claude, offline).
Commit at each checkpoint. Bench runs: announce first, Max in front, hold if Matt is using the machine. Each record line says who
observed what (offline by Claude, or live by Matt) and when. **[Matt]** marks a task that needs him.

- [x] T000 **[Matt]** D1 to D6 in `spec.md`. Decided 2026-12-23: "Agree with all six".

## Phase 0: offline tests

**Verify**: command: `ideas/soap_film_spike.py numbers` still passes its limits, and the new ones below print ok

- [x] T001 Repeat the script's numbers. Record in `spec.md` and `ideas/thin_film.md`. Done 2026-12-23 (Claude, offline): L1 to L8 pass, numbers as in the idea note; Heal closes within 9% of its dial on three seeds. Repeated after T003 and T004's fixes: all pass.
- [x] T002 [US1] `ideas/soap_film_spike.py`: draining by itself (Feed 0, Weight 0, no flow) against the law's exact solution. Limit first: mean thickness within 2% after 60 s, at three starting thicknesses. **Done 2026-12-23: within 0.03%.**
- [x] T003 [US1, US2, US3] Same file: 30 against 60 fps from the same start. Limits first: hole closing time within 10%; mean thickness and mean speed over a minute within 15%. **Done 2026-12-23. First run missed: holes opened 1.5 times larger in area at 30 fps and closed 26% off. Cause: opening speed was read inside the hole's own rim. Fixed (plan P-5a); closing time now within 6.2%, thickness 0.9%, speed 1.7%.**
- [x] T004 [US2, US4] Same file: 9:16 and 1:1 with P-4's grid. Limits first: a hole's width and height within 5%; L1 to L3 hold. **Done 2026-12-23. First run missed one limit: thickness spread .12 to .14 against .15, since the edge that feeds the film is short for its height. Fixed (plan P-5b); spread now .19 to .23, holes 92 x 92 cells, L1 to L3 pass in both shapes.**
- [x] T005 [US2] Same file: Heal over ten seeds at 1, 3 and 8 s, against limit L4. If any miss, fix the closing rule before it is ported. **Done 2026-12-23: all 30 pass, within 7% of the dial.**
- [x] T006 [US1] Same file: the color table at 1024 steps with P-8's formula for the broad light, against the script's 4096 steps and nine angles. Limit first: largest error 0.02 per channel. **Done 2026-12-23. Lamp .0008. White missed against the nine angles (.033), because nine is too few: against 129 angles it is .0097. The formula is the better reference. The module uses 2048 steps (.004).**
- [ ] CHECKPOINT: commit.

## Phase 1: cost probe

**Verify**: manual: a cost per stage at 1080p is recorded here

- [x] T007 `src/f_soap/gen_dst.py`, from `src/f_vf_fluid/gen_dft.py`: the four sine and cosine passes, with the length as a Param (P-1, P-4). (`jit-gen-codebox` skill first.) **Done 2026-12-23 (Claude).** A texel's index is its wavenumber for sine and cosine alike, so the spectral stage reads one texel; the sine's top wavenumber has no texel and is dropped, as in the script. A loop bound from a Param works at 256 and 144.
- [x] T008 `tests/modules/soap/bench_soap.py`, registered in `tests/lib/benchdeps.py` (`bench-test-authoring` skill first): forward then inverse returns the input within 1e-4 at 256 x 144 and 144 x 256; one pass against SciPy; cost of the four passes, and of a stand-in for `hole` and `film` with the same reads. **Done 2026-12-23 (Claude, in Max, M3 Max).** Every pass is within 2.3e-6 of the exact answer at 16:9, 9:16 and 1:1; there and back within 2.2e-6 (`tests/logs/20261223-154349-bench.log`). The exact answers are NumPy (`dst_mirror.py`), matching SciPy to 1e-12. The other stages have stand-ins too, `look` included, since P-2 needs the whole frame.
  - **Firm: the eight heavy stages in one frame, each once, at their own sizes, take 4.15 ms at 1920 x 1080 and 3.77 at 1080 x 1080,** the bench's own work included (1.8 ms with nothing drawn). The five light stages (spectral step, three holds, table) add up to about .3. So **at most about 4.5 ms** (inferred: the two added up). `.specify/max_probes/soap_frame_result_1.txt`.
  - Rough, per stage at 1080p (fits that miss by up to 45%, `tests/logs/20261223-154925-bench.log`): four transforms 1.15 ms, `look` 1.1, `film` .13, `hole` .11, `carry` .06, the rest under .1 each; sum 2.7 (square frame 3.1).
  - The first way of measuring gave 5.71 and 5.12 ms, over the limit. It counted the bench's own frame time in every stage; the one-frame test replaced it.
- [x] T009 Settle P-2 and P-3 from T008. **If the sum is over 5 ms, stop: Matt decides** between a smaller grid and a `gates.md` row. **Done 2026-12-23 (Claude): under 5 ms, so the grids stay (256 and 512 on the long side) and P-3 is not needed.** The room left is about .5 ms at worst, and stand-ins are not the module: T015 measures the real chain.
- [x] CHECKPOINT: commit.

## Phase 2: mirror and script

**Verify**: test: `tests/run.sh -q tests/modules/soap/test_soap.py` -> all pass

- [x] T010 [US1 to US6] `tests/modules/soap/soap_mirror.py`: the module's stages in plan order, one function per codebox, with T002 to T006's results in. **Done 2026-12-24 (Claude, offline).** One step from the script's own state, two holes opening or closing: flow within 7e-6, holes 5e-7, thickness 2e-5 inside the frame, 2e-4 in the outermost cells (the script stops .001 cell short of the edge). `make_soap_reference.py` writes the script's side.
- [x] T011 [US1, US3, US4, US5] `tests/modules/soap/test_soap.py`: limits L1, L2, L3 and L7 on the mirror; no flow through a wall; film pushed against one side does not show up at the other. **Done 2026-12-24 (Claude, offline).** 16 of 16 (`tests/logs/20261224-201052-offline.log`, about a minute). **The mirror's limit runs are half size and short** (L1: 4 corners for 25 s; L2 and L3: 2 seeds after 40 s). At full size and length the script passes L1 to L8, and Heal on ten seeds, with the mirror's fixed feed streams (`make_soap_reference.py limits`, 7 minutes; no log kept). **Thin margin:** thickness spread .152 to .175 against .15.
- [x] T012 [US2, US3] `package/javascript/f_soap.js`: hole clocks, oldest channel reused, pushes added up between frames, time step capped at 1/30 s. `tests/modules/soap/run_script.js` runs it outside Max; the test compares its numbers with the mirror's, and closing times with L4. **Done 2026-12-24 (Claude, in Node; not run in Max).** Within 4e-15 of the mirror over 600 uneven frames in three shapes; Heal 1, 3 and 8 close within 16% at half size. Choices are P-12 to P-14. One flaw found and fixed: a rounding crumb could hold one of the four push spots.
- [ ] CHECKPOINT: commit.

## Phase 3: codeboxes

**Verify**: command: `tests/bench.sh -q tests/modules/soap/bench_soap.py` -> all pass

- [x] T013 [US1, US3, US4] `src/f_soap/codebox_carry.gen` and `codebox_spec.gen`. **Written 2026-12-24 (Claude, offline); never compiled in Max, that is T015.** Their own text, run in NumPy, is within 5e-7 of the mirror at 16:9, 1:1 and 9:16; every number the script sends them has a Param (three new tests in `test_soap.py`). `tests/lib/gen_numpy.py` gained clamped reads and loops up to a Param for this; `test_rain.py`, its other user, still 19 of 19 (`tests/logs/20261224-201432-offline.log`).
- [x] T014 [US1, US2, US5, US6] `src/f_soap/codebox_hole.gen`, `codebox_film.gen`, `codebox_table.gen`, `codebox_look.gen`. **Written 2026-12-24 (Claude, offline); never compiled in Max, that is T015.** Their own text, run in NumPy, matches the mirror: `hole` within 1e-7, `film` 5e-6 on all but one texel in 10,000 (worst 8e-5: liquid from right on a cell's border), `table` 6e-6, `look` 5e-5. All six stages together for 40 frames with two pops and a push, on the script's own numbers (transforms from `dst_mirror.py`): within 2e-5. `test_soap.py` 24 of 24, two minutes (`tests/logs/20261224-202413-offline.log`).
  - **For T015 to look at first:** (1) an opening hole's ring changes size from texel to texel, where `sample()` can fall back to the nearest texel; if holes come out jagged, read those by hand (four times the reads). (2) `film` is the longest codebox (176 lines, several functions): the compiler's statement limit. (3) `carry`'s averaging of a large, noisy vecfield is coarser on a GPU.
- [x] T015 `tests/modules/soap/bench_soap.py`: each stage and one whole step against T010; 600 frames with a pop every 5 s, bounded; cost of the whole chain at 1080p against 5 ms. **Done 2026-12-24 (Claude, in Max, M3 Max).**
  - **Right:** every codebox compiles; 10 of 10 with the long run (`tests/logs/20261224-203722-bench.log`). Every stage within 3e-5 of the mirror on 99.9% of texels, the vecfield, flow outlet and color within 2e-4. Twenty whole frames on the GPU, two pops and a push: within 8e-6.
  - **Found and fixed:** while a hole opens, `sample()` stopped blending on its ring (5.5e-4 off, first run, `20261224-202926-bench.log`). `hole` now blends by hand: 5e-8.
  - **600 frames (10 s, two pops, half size):** thickest 1.0 micron, fastest 1.7 long sides a second, averages equal to the mirror's. Five minutes on the GPU at full size has not been run; T018 is that.
  - **Cost: about 4.8 ms at 1080p (inferred), close to the limit of 5.** The eight heavy stages in one frame, four holes opening: 4.45 ms at 1920 x 1080 (4.14 to 5.87 over five readings), 4.49 at 1080 x 1080 (4.17 to 7.46), the bench's own work included; plus about .3 for the light stages (T008). A noisier run than T008's, so a few readings were over 5 (`.specify/max_probes/soap_frame_result_2.txt`). T017 measures the module itself.
  - The stand-ins are deleted; they are in git before this commit.
- [x] CHECKPOINT: commit.
- [x] T015a Cut the cost before the module (Matt, 2026-12-24). **Done 2026-12-24 (Claude, offline and in Max, M3 Max).** T015's cost is for the codeboxes before the cuts (`f36fb1dd`). What was cut: plan P-16, P-17.
  - **Offline:** 26 of 26 (`tests/logs/20261224-214455-offline.log`), the transforms' own text included. The spike without the finer waves still passes L1 to L8 and Heal on ten seeds (`make_soap_reference.py limits`, thickness spread .165 to .167 against .15).
  - **Texture reads a frame at 1080p, counted, not timed:** `look` 73 to 39 million; the transforms 29 to 12; `hole` 41 to 3 with no hole in the film, unchanged with four.
  - **Bench:** 9 of 9 (`tests/logs/20261224-215832-bench.log`); 20 whole frames within 9e-6 of the mirror. The 600-frame run was not repeated on the new codeboxes.
  - **Cost, eight heavy stages in one frame, old and new in turn, the bench's own work included** (`soap_frame_result_3.txt`): 1920 x 1080, four holes opening, 4.59 to 3.20 ms; 1080 x 1080, 4.56 to 3.80. With no holes and no picture: 2.38 and 2.56. With about .3 for the light stages (T008): **about 3.5 ms at 1080p, 4.1 square, at worst (inferred).** T017 measures the module.
- [x] CHECKPOINT: commit.

## Phase 4: module

**Verify**: command: `build/py.sh build/drift.py -v f_soap` -> no drift; the contract bench passes

- [x] T016 [US1 to US6] `src/f_soap/definition.py`: chain, three inlets, three outlets, messages, panel, bypass (`vsynth-bpatcher` skill first; panel order: menus, dials, number boxes). The `demo_soap` stub row in `README.md` in the same change.
  - **Built 2026-12-24 (Claude, offline); never opened in Max, that is T017.** No drift (`build/drift.py`). The stub row is in `.specify/demos/status.md`, where the table moved.
  - **Checked cord by cord on the built patcher** (three new tests in `test_soap.py`): each stage draws once a frame, in order, whichever way Max sorts two cords from one outlet; each reads the right frame of the right stage; sizes and Params are right at 16:9, 1:1 and 9:16; every Param is driven. Contract, vecfield port, bench table, drift, render size, convention and layout tests pass.
  - **Panel:** Light menu; dials Weight, Tilt, Drain, Feed, Heal; number boxes Hold, Force, Flow; Restart. **Force and Flow relabeled Push in and Flow out 2026-12-24 (Matt):** alone, neither changes the film, and he could not tell what they did; the messages stay `force` and `flow`, ranges unchanged. Test patch: `scratch/soap_force_flow.maxpat`, both seen working in it (Claude, in Max). Ranges are first guesses for T020. `pop`, `push`, `pushsize` are messages only, as in FR-004 and FR-005.
  - **Red until T024, as for `f_faraday` at this stage:** `test_launch.py` and `test_generate_menu.py`, which want the README and menu rows.
- [x] T017 `tests/contracts/bench_modules.py` row and `tests/modules/soap/bench_soap_module.py`: moving within two seconds unconnected; `pop 0.5 0.5` leaves black at the center half a second later; bypass is right on all three outlets.
  - **Done 2026-12-24 (Claude, in Max, M3 Max): 10 of 10** (`tests/logs/20261224-222955-bench.log`); contract bench 2 of 2, bypass right on all three outlets (`20261224-223623-bench.log`). The patcher needed no change.
  - **Right in Max:** moving after load and after Restart; a pop is black half a second later, where it was asked for, round at 1:1, 16:9 and 9:16, closed after Heal; `push`; both inlets; two copies apart. Drain and Feed give the mirror's thickness within .001 micron.
  - **Tilt:** thick film travels down, right, up and left at 0, 90, 180 and -90. It does not collect there: film is fed in at the edge on top, so on average it is thicker there (mirror, 40 s).
  - **Cost of the whole module (NF-001 holds):** 1.9 ms at 1920 x 1080 and 2.1 at 1080 x 1080, with four holes 2.2 and 2.8. Measured as 16 copies over 8, since one copy hides behind the display's 8.3 ms. This replaces the 3.5 and 4.1 of T015a, which carried the bench's own work.
  - **Not run on the GPU:** anything longer than about 13 s a job at full size. T018 is five minutes.
- [x] CHECKPOINT: commit.
- [x] T017a Mask as a wall (P-18), tried on the mirror. **Done 2026-12-24 (Claude, offline), square frame, 15 s, defaults:** circle, letter S, ring, moving circle, circle at Tilt 135.
  - **Holds:** speed across the edge is 6 to 13% of the speed inside before the second multiply. With Drain and Feed 0 the mean thickness changes by 1% (circle) and 2% (S) in 15 s, 0 with no mask.
  - **Looks right:** film feeds from the shape's own edges and follows Tilt; pops are cut by the edge and close.
  - **Weak spot:** a moving mask leaves streaks where it uncovers film, and does not push the film along.
  - Slower inside a shape: about half the full frame's speed (.019 to .024 against .037).
- [x] T017b Build it: mirror and tests, codeboxes (`wall` new; `carry`, `film`, `look`), inlet 3, bench, cost against 5 ms. **Done 2026-12-24 (Claude, offline and in Max).**
  - Offline 31 of 31 (`tests/logs/20261224-232806-offline.log`); codeboxes 10 of 10 (`20261224-233239-bench.log`); module 11 of 11 (`20261224-233339-bench.log`); contract 2 of 2 (`20261224-234833-bench.log`).
  - **In Max, a sharp disc, square frame:** nothing outside it on any outlet; mean thickness inside changes 1% in 7 s with Drain and Feed 0; thick film comes in at its top edge, and at its bottom edge at Tilt 180; pops open inside.
  - **Cost:** old and new timed in turn at 1080p, no mask, no holes: 1.83 and 2.19 ms a copy, so about .4 more, mask or not. The full table ran slower than T017's (the old patcher did too): at most 3.9 ms, square, four holes.
  - At a hard mask edge a cell of the wall can be .25 off the mirror: shrinking reads the nearest texel.
  - **Not looked at:** gray masks and thin shapes as pictures (their numbers match the mirror); a mask unplugged live. **Left for later (Matt):** the streaks behind a moving mask.
- [x] T017c Gray masks (Matt, 2026-12-25). Gray was multiplied in every frame, so .4 froze the film, and light gray fed new film all over. **Done 2026-12-25 (Claude, offline and in Max):** drag by time; only near black feeds and holds.
  - Speed as a share of white's, in Max: .8 gives .69, .4 gives .21, .1 gives .05. Offline .4 at 30 frames a second is within 8% of 60. The black wall holds as before: flow in it 19% of the speed inside, 18% before (mirror, disc).
  - Offline 32 of 32 (`tests/logs/20261225-003055-offline.log`); codeboxes 10 of 10 (`20261225-004211-bench.log`); module: load, mask, gray, Drain and Feed, 4 of 4 (`20261225-003618-soap-gray-bench.log`). The other module tests and the cost were not rerun: no reads were added.
  - Test patch for T018 to T020: `scratch/soap_looks.maxpat` (not in git); its camera parts and layout are not checked.
- [x] T018 **[Matt]** [US1] Unconnected for five minutes, both lights. Is it too busy (D6)?
- [x] T019 **[Matt]** [US2, US3, US4] Pops on a beat; `f_vf_vortex` and `f_vf_lk` into inlet 1; `push` from a controller; Tilt by hand and from an LFO.
- [x] T020 **[Matt]** [US5, US6] A mask on inlet 3 (still, then slow); live video on inlet 2; outlet 1 into a color map; outlet 2 into `f_vf_advect`. Every control and the panel layout. He sets defaults.
  - **T018 to T020 done 2026-12-25 (Matt, live, in `scratch/soap_looks.maxpat`):** "all looks are good". He asked for no changes, so ranges, defaults and panel stay as built.
- [x] T021 Two copies in one patch; 9:16. Tuning goes back into `src/f_soap/` and the mirror; tests rerun. Commit. 2026-12-25: nothing to tune; two copies and 720 x 1280 pass in the module bench (Claude, in Max, `tests/logs/20261224-233339-bench.log`).

## Phase 5: close-out

**Verify**: command: `build/py.sh build/preflight.py f_soap` -> no RED

- [x] T022 `docs/f-reference/f_soap.md`, two rows in `docs/f-reference/module-inventory.md`, the `docs/provenance.md` row. Credit from the script's header: Monier et al. (both papers), Petit et al., Wyman et al., and Stam through `f_vf_fluid`. Check the Wyman paper's no-derivatives license against using its constants before release.
  - **License checked 2026-12-25 (Claude, from the paper and the legal texts; a reading, not legal advice): the constants stay, with credit.** The paper is CC BY-ND 3.0 (page 11), which covers "this document". We use one published formula (equation 2 and its fitted numbers) written in our own GenExpr. US copyright does not extend to a procedure or method (17 USC 102(b)), and the license limits no use that is free from copyright (section 2). The paper offers the fits as a replacement for tables in people's code.
  - Not used: its C listing (equation 4, other numbers) and its C++ supplement (not opened, its license not checked). Do not copy its text, figures or listing into the docs.
  - For the docs: level Yellow; credit "color matching fit: Wyman, Sloan and Shirley 2013, equation 2", with the link https://jcgt.org/published/0002/02/01/. No file in `package/licenses/`.
  - Written 2026-12-25 (Claude, offline), with a `package/credits.md` line and a row in `pattern_formation_orientation.md`.
- [x] T023 `package/help/f_soap.maxhelp` (`f-helpfile` skill). **[Matt]** opens it once.
  - Written 2026-12-25 (Claude, offline): previews of outlets 0 and 1, messages to click, a source to wire into inlet 2 or 3. Its text fits its boxes by measured line lengths. Matt opened it 2026-12-25: "Helpfile's good".
- [x] T023a The looks patch saved as `package/examples/f_demo_soap.maxpat`, its pad script as `package/javascript/f_soap_pad.js` (Matt, 2026-12-25). Run in Max from there the same day (Claude): masks, pops, Tilt LFO, vortex and push all act; the camera and the window layout were not run.
- [x] T024 README Patches row (110 characters) and `src/f_modules/menu.py` (Solvers is the proposal; the family is Matt's), then regenerate menu, launcher and reference pages. Verify: `tests/run.sh -q tests/build/test_launch.py`, `tests/run.sh -q tests/build/test_refpages.py`.
  - 2026-12-25 (Claude, offline): in the menu under Solvers (the proposal; Matt said go on without naming another). `test_launch.py` 10 of 10, `test_generate_menu.py` 15 of 15, `test_refpages.py` 3 of 3.
- [x] T025 `module-preflight` skill; counts recorded here. Reconcile `gates.md` (`P-pattern-gen`), the root `.specify/plan.md` and this file.
  - 2026-12-25 (Claude, `build/py.sh build/preflight.py f_soap`): **8 ok, 0 RED, 1 exempt, 4 owed.** Exempt: the script-driven Params, in `KNOWN_ISSUES`. Owed: content 4 px past the frame (the Restart label's empty margin, inferred from its box); sources without a link (checked: ours, or named in the reference doc); the module's live look (passed, T018 to T020); the helpfile opened in Max (T023).
  - Panel checked by Claude from the definition, 2026-12-25: Light a menu; Weight, Tilt, Drain, Feed, Heal dials; Hold, Push in, Flow out number boxes, being amounts for an inlet or outlet; Restart a button. Every dial and box has a glyph. No mismatch.
  - **Not done:** the fresh-context text review (2a). It is one subagent run; offered to Matt 2026-12-25, not taken up.
- [x] T026 **[Matt]** Go for `.specify/stable/f_soap/`. 2026-12-25: "move it"; moved.

## Order

Phases 0 and 1 are independent of each other; both come before T010. T007 before T008. T010 before T012 to T015. T018 to T020 in one session.
