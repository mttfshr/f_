# Tasks: f_tf_strain

_2026-12-24, Claude. Spec: `spec.md`. Plan: `plan.md`._

## Phase 0: does it look new
- [x] T001 Stills next to two controls (`spike/strain_stills.py`). Matt, 2026-12-24: "Build it with Average".

## Phase 1: numbers
- [x] T002 **Tiers decided:** mirror yes (exact answers exist), bench yes (four stages, edges, cost), live yes (look and ranges).
- [x] T003 Codeboxes `src/f_tf_strain/codebox_{a,bh,bv,c}.gen` (skill: jit-gen-codebox).
- [x] T004 Mirror and tests, `tests/modules/tf_strain/`: known flows, validity, frame shape, edges, solver grid, mutations.
  Done offline 2026-12-24 (Claude): 10/10, `tests/logs/20261224-120314-offline.log`. `spike/run_codebox.py` also ran the shipped shader text in NumPy: all four stages match the mirror (worst 1.1e-5). It says nothing about compiling or reserved names.
- [x] T005 Bench file written and registered in `tests/lib/benchdeps.py` (skill: bench-test-authoring).
- [x] T006 Bench run: every stage against the mirror; NF-001 cost at 1080p.
  Run 2026-12-24 (Claude, in Max), after `units` was removed: 5/5, `tests/logs/20261224-122712-bench.log`; every stage matches the mirror and every setting takes effect. **Cost not measured; accepted without timing (Matt, 2026-12-24).** Upper bounds only, at most about 0.8 ms a stage, 3.2 ms summed, so NF-001 (2 ms) is neither met nor failed.
  Why (Claude, 2026-12-24, from the log and `benchclient.measure`): all four stages read 0.79 to 0.82 ms, light and heavy alike, because that is the bench's own
  frame overhead divided by its 8 passes, not the module's cost. The bench can't chain more than 8; its own advice is a higher resolution. If it ever matters:
  time the stages at 3840 x 2160 and divide by 4 (assumes cost follows pixel count).

## Phase 2: module
- [x] T007 `definition.py`, built patcher (skill: vsynth-bpatcher).
- [x] T008 `BYPASS_EXPECT` row; offline contract, drift and render-size tests.
  Contract and drift checked by `build/preflight.py f_tf_strain`, 2026-12-24: 10 ok, 0 RED, 3 owed (two live looks, sources by eye). `test_bench_expect.py` 10/10 and `test_render_dim.py` 15/15, 2026-12-24 (Claude, offline), `tests/logs/20261224-145603-offline.log`.
- [x] T009 Module contract bench in Max. 2/2 with `f_tf_sharpen`, 2026-12-24 (Claude), `tests/logs/20261224-122727-bench.log`.

## Phase 3: records
- [x] T010 Reference doc, inventory, tensor contract, README row, menu, launcher, reference pages, credits, provenance, demo row, axis placement.
  Menu: first in Tensor, before Tensormap (Claude's pick).
- [x] T011 Helpfile (skill: f-helpfile).
  Written, not opened in Max. Chain: sources, Field Map, Strain, Hatch, preview.
  Reviewed offline 2026-12-24 (Claude): ranges, cords, outlets and references match the definition and reference doc. Changed: the digest says what it is for; the
  Axis message names its two values. No default is quoted in it, so new defaults from T012 don't touch it; new ranges would.

## Phase 4: Matt, live
- [x] T012 Fluid and `f_rt` through hatch and glyph: does it hold up moving; are Gain, Size, Average and Floor in useful ranges?
  Patch: `package/examples/f_demo_tf_strain.maxpat` (fluid only, no `f_rt`). Opened in Max 2026-12-24 (Claude): draws in Hatch and Glyph at about 56 fps, 640 x 640. **Fluid part passes (Matt, live, 2026-12-24: "the tf_strain demo look passes");** ranges and defaults kept. The `f_rt` part was skipped, not looked at (Matt, 2026-12-24).
  For `f_rt`: open its helpfile and patch outlet 1 into Strain, then Glyph, then the second preview.
- [x] T013 Camera into `f_vf_lk`, this, `f_tf_smooth`, `f_tf_hatch` (user story 2).
  No patch has this chain: open the `f_vf_lk` helpfile, pick the camera, and add Strain, Tensor Smooth and Hatch between it and the preview. **Skipped, not looked at (Matt, 2026-12-24)**, so user story 2 is unverified.
- [x] T014 Preflight, then move to `stable/`.
  Part 1: 10 ok, 0 RED, 3 owed (`build/preflight.py f_tf_strain`, 2026-12-24, Claude). The owed ones: the module look passed on the fluid demo (T012); opening
  the helpfile in Max was skipped, not looked at (Matt, 2026-12-24); the four sources without a link are our own docs, model memory and two list headings, and
  the credits say so (read by Claude).
  Part 2c, panel checked by Claude from the definition, 2026-12-24: no mismatch. Axis is a menu on top (discrete choice); Gain, Size and Average are dials with
  glyphs (Gain as a dial is Matt's D5, an exception to "gain is a number box"); Floor is a number box.
  Part 2a: reviewed offline by Claude (fresh context), 2026-12-24: R1 pass, R2 concern, R3 fail, R4 pass, R5 pass; advisory, Matt decides. R2: the helpfile's wiring
  notes were generic. R3: README said unverified, the helpfile said nothing. Not covered: Max behavior, patcher contents. The review predates these fixes: the
  helpfile now names a chain, says outlet 1 is not a vecfield, and says it was tried live on a fluid and not on a camera; the README mark is removed.
  **Closed 2026-12-24 (Matt: "Review, then close").** Never looked at live: `f_rt`, a camera (user story 2), the helpfile. Cost not measured (T006).
