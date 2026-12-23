# Tasks: f_lc_panel

**On hold (Matt, 2026-12-23; gate `P-picture-materials`).** Spec: `spec.md`. Plan: `plan.md`. Created 2026-12-22 (Claude, offline). D1 to D6 are assumed, not answered (plan, "Working assumptions").
Commit at each checkpoint. **[Matt]** marks tasks that need him. Announce bench runs first; Max must be in front, so hold if he is using the machine.
Each record says who observed what (offline by Claude, or live by Matt) and the date.

## Phase 0: is it worth building? (Block 0)

**Verify**: manual: Matt watches the clips

- [x] T001 [US1, US2] Extend `spike/plan_checks.py` to write clips to `scratch/experiments/lc_panel/`, picture left and panel right: the test clip, the two lights, and one real video from Matt with grain and camera movement. Run the video at Edge 0.01, 0.02 and 0.04. Report the share of texels over Edge and the four limits where they apply.
  - Done 2026-12-22 (Claude, offline). Footage (Matt, 2026-12-22: "Use any local clip"): Max's bundled `chickens`, `sunflower` (a slow pan added by Claude) and `dust`, 10 s each, hard cuts. Clips and scripts: `scratch/experiments/look/` (local). **Detailed footage turns into a tangle** (Claude's reading of stills): at Edge 0.01 the pull covers 64% of the birds and 74% of the flower; raising Edge to 0.04 (24 and 19%) clears it only partly. The soft, out-of-focus dust shot looks good. It never goes flat (lowest contrast 0.79 to 0.90 of median). Smoothing the picture first (sigma 6 or 12 texels, `lc_real_smooth.mp4`) gives clear crosses and bands, but the picture is not recognizable. **Proposed:** a Smooth control; it costs one or two more small stages and needs a line in the plan if Matt agrees. The spike's four limits were not rerun on this footage.
- [ ] T002 **[Matt]** Supplies the video for T001. Watches the clips: keep going, change something, or stop? Are the flat white patches along strong edges fine?
- [ ] T003 **[Matt]** Answers D1 to D6, plus the default Ghost (plan P-8). Record here; update the plan where an answer differs.

## Phase 1: mirror (Block 1)

**Verify**: test: `tests/run.sh -q tests/modules/lc_panel/test_lc_panel.py` -> all pass

- [ ] T004 Verification tiers, decided: mirror yes (a solver with known limits), bench yes, cost yes, live look yes. Write `tests/modules/lc_panel/lc_panel_mirror.py`: one float32 function per stage of the plan's table. NumPy only; `tests/run.sh` has no SciPy.
- [ ] T005 [US3] `tests/modules/lc_panel/test_lc_panel.py`, the numbers: blur and slopes against a direct 2D sum; one step against a hand-worked texel; a small grid with no pull relaxes at the rate the equation gives; ghost time rises along the dial, is under 0.5 s at 0, and agrees at 30 and 60 fps within 5%.
- [ ] T006 [US1 to US4] Same file, behavior on made-up pictures: contrast never collapses; a different past still shows 2 s after a cut; the lights keep the panel moving for 60 s; both ends of every control for 3,000 frames at 16, 33 and 100 ms stay finite and do not flip step to step; 16:9, 1:1 and 9:16; clamped edges do not leak; the tensor decodes to the axis within 1e-6. Break the mirror once on purpose to see a test fail.
- [ ] T007 Amend `spec.md` with anything Phase 1 changed, FR-008 (shares of the frame's area) and the resize edge case. (Ghost times, edge force and the menu line were corrected 2026-12-22.) Commit.

## Phase 2: codeboxes and bench (Block 2)

**Verify**: command: `tests/bench.sh -q tests/modules/lc_panel/bench_lc_panel.py` -> all pass

- [ ] T008 [US1, US2] `src/f_lc_panel/codebox_{pic,gx,fld}.gen` (`jit-gen-codebox` skill first).
- [ ] T009 [US1, US3] `src/f_lc_panel/codebox_{pass,step}.gen` (`jit-gen-codebox` skill first).
- [ ] T010 [US1, US4] `src/f_lc_panel/codebox_enc.gen`: panel, tensor, bypass on both outlets (`jit-gen-codebox` skill first).
- [ ] T011 `tests/modules/lc_panel/bench_lc_panel.py`, registered in `tests/lib/benchdeps.py` (`bench-test-authoring` skill first). Each stage against the mirror at 640 x 360 and one odd size. A row per Param that sets a non-default value and reads the effect. B and A survive a step unchanged. The hash is compared exactly, or by its statistics if it does not match. Every job pins every Param.
- [ ] T012 [US1] Same file: 60 whole frames chained from one start, GPU against mirror, with the picture changing. The harness cannot swap inputs mid-run, so chain single jobs.
- [ ] T013 [US3] Same file: ghost time at five dial positions on the GPU, at a small grid if the run is long. It must rise steadily.
- [ ] T014 Same file: cost per stage at the grid and `enc` to 1080p, chain 8 at most. Write the sum here, bounds labeled. Over 5 ms: go to four steps (plan P-4) before Phase 3. Commit.

## Phase 3: module (Block 3)

**Verify**: command: `BENCH_MODULES=f_lc_panel tests/bench.sh -q tests/contracts/bench_modules.py` -> all pass; manual: Matt, T017 to T020

- [ ] T015 [US1 to US4] `src/f_lc_panel/definition.py` (`vsynth-bpatcher` skill first): stages and wires, ordered draw, clock, reset, panel, bypass. Build `package/patchers/f_lc_panel.maxpat`. Offline: drift, `tests/contracts/test_module_contracts.py`, `tests/build/test_render_dim.py`, `tests/build/test_layout.py`.
- [ ] T016 `BYPASS_EXPECT` row and an `INPUT_SIZE` row in `tests/contracts/bench_modules.py`; `bench_lc_panel_module.py`, registered in `benchdeps.py`: runs unpatched, takes a picture over, bypass is right on both outlets, two instances do not collide. Run both benches (`bench-test-authoring` skill first). Commit.
- [ ] T017 [US2] **[Matt]** Loads it with nothing patched for a few minutes, then patches and unpatches a picture.
- [ ] T018 [US1] **[Matt]** Live picture: brushes follow edges, tails, a cut to a flat picture. Change the render size at the same shape, then the shape: does the layer restart cleanly?
- [ ] T019 [US3] **[Matt]** Plays every control. Settles defaults and ranges. Claude writes them back to `definition.py` and re-runs the benches if a codebox changed.
- [ ] T020 [US4] **[Matt]** Outlet 1 into `f_tf_glyph` at strength 1: marks follow the layer. Then two instances at once: is the frame rate fine? Commit.

## Phase 4: close-out (Block 4)

**Verify**: command: `build/py.sh build/preflight.py f_lc_panel` -> no RED

- [ ] T021 `docs/f-reference/f_lc_panel.md`; rows in `module-inventory.md` and in the family table of `f_tensor_type.md`; `docs/provenance.md` level and `package/credits.md` (Hoskins hash).
- [ ] T022 Registration: README Patches row (110 characters at most) and a `demo_lc_panel` stub row; `src/f_modules/menu.py`, Solvers, tensor kind (proposed); run `build/generate_menu.py`, `build/generate_launch.py`, `build/generate_refpages.py`.
- [ ] T023 `package/help/f_lc_panel.maxhelp` (`f-helpfile` skill first).
- [ ] T024 **[Matt]** Looks at the helpfile and reviews the text.
- [ ] T025 Preflight (`module-preflight` skill first); cite its counts here. Reconcile `gates.md` (`P-pattern-gen`), `.specify/plan.md` and this file. Move to `.specify/stable/` on Matt's go. Commit.

## Order

T001 to T003 block everything. Phases run in order. T008, T009 and T010 are separate files and can go in any order; T011 needs all three. T021 to T023 can go in any order after T019.
Smallest useful version: through T018.
