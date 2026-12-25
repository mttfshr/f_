# Tasks: f_tf_blend

_2026-12-24, Claude. Spec: `spec.md`. Plan: `plan.md`. **Closed 2026-12-24 (T015).** T001 to T005c were done under the first name, `f_tf_mix`; paths in them are from then._

## Phase 1: numbers and the stop test
- [x] T001 **Tiers decided:** mirror yes (exact answers exist), bench yes (four inlets, cost), live yes (look, moving picture).
- [x] T002 Codebox (skill: jit-gen-codebox), now `src/f_tf_blend/codebox_blend.gen`.
- [x] T003 Mirror and tests, now `tests/modules/tf_blend/`: ends, halfway angles, Level, one side patched, Fill, picture, bypass, and the codebox text
  against the mirror. Offline 2026-12-24 (Claude): 8/8, `tests/logs/20261224-154127-offline.log`.
- [x] T004 Stills on a real portrait (`spike/mix_stills.py`, output `scratch/experiments/tf_mix/`, gitignored). Fill's switch is 0.1 to 0.5; 0.2 to 0.4
  and 0.02 to 0.2 look much the same, 0 to 1 loses some of the face. No hard line seen between A and B. Seen by Claude, offline.
- [x] T005 Stock crossfade against Fill, measured on the same portrait, Author on B. Offline 2026-12-24 (Claude). Mean degrees the marks sit off the side
  they should follow (picture edges, 27% of the frame, should follow A; flat areas, 19%, should follow B):

  | Tensormap Strength | Crossfade halfway: edges / flat | Fill: edges / flat |
  |---|---|---|
  | 10 | 12.4 / 0.0 | 2.6 / 0.0 |
  | 100 (default) | 1.1 / 0.3 | 0.0 / 0.0 |
  | 1000 | 0.1 / 2.8 | 0.0 / 1.2 |

  At the default the two look nearly alike, because strong edges outweigh B by themselves. Fill is clearly better at Strength 10, a little cleaner
  at 1000. The crossfade here is the arithmetic; the real objects are in T005b.
- [x] T005b Real crossfades in Max, 2026-12-24 (Claude, from screenshots on one movie, 54 to 59 fps, 640 render). `vs_crssfade` (Vsynth; a plain
  `mix`, no `@type` set), `jit.fx.tr.xfade` as it comes and `jit.fx.tr.xfade @type float32` give the same Hatch picture: stock as it comes against
  float32 at slider 0 and 0.5, `vs_crssfade` against float32 at 0.5 and 0.92, mean difference 3.2 to 3.8 of 255 in the screenshots, against 51 to 64
  for a 6 px shift. So neither visibly clips a tensor; values were not read back. **`vs_crssfade` is the one to use** (Matt asked why not a Vsynth mixer).
  Not usable for tensors: `vs_alpha_blend`, `_2`, `vs_mixer_3`, `_3_avg`, `vs_quad_crossfader`, `vs_blendmode_mixer` are `@type char` (read in their
  patchers), which would clip strong edges (inferred). `vs_mixer_6`, `_fdbk`, `_spat` were not read. With Strength at 4.67 and the slider at 0.5,
  Author nearly wipes out the picture's edges: the balance follows Strength as well as the slider, the T005 result seen live.
  Patch for Matt: `spike/crossfade_test.maxpat` (`vs_crssfade` on the left, the picture's edges alone on the right).
- [x] T005c Blend-mode stills (Matt, 2026-12-24: the value would be "blending more than crossfade"; then "make the stills"). Offline, Claude,
  `spike/blend_stills.py`, NumPy mirrors; output `scratch/experiments/tf_mix/blend_*.png` (gitignored). Portrait and gravel, Author loop and delta, and a
  whorl. Turn, Direction, Agree and Differ are sketches in that script, not in the codebox. Seen by Claude, not yet by Matt:
  - **Fill:** the picture stays readable, B in the gaps. At Strength 100 close to the plain crossfade, as in T005.
  - **Add:** B bends the whole picture. It has exactly the directions of a leveled fade at halfway (0.000 degrees apart), so the look is Level, not
    adding. A plain crossfade at Strength 10 to 30 comes near it (7 to 10 degrees off on average).
  - **Direction:** at Hatch's default Floor (0.1) almost Author alone, because Floor only hides the weakest areas. At Floor 0.5 and up the figure is cut out of
    Author's strokes, the most graphic result here. Probably near what Author's mask inlet gives with an edge picture (inferred, not tried).
  - **Turn:** the picture's strokes swirl around Author's points; the face is lost, and gravel turns to mush. No patch of existing modules is known to do it.
  - **Agree, Differ:** broken into specks on both pictures. Weakest.
  - **Strokes layered after Hatch (lighten):** busy, and neither side reads well.
- [x] T006 **Decided (Matt, 2026-12-24): "Build f_tf_blend"**, with Fill, Add, Direction and Turn. Spec and plan rewritten; the shader and mirror redone for the
  four modes. Mirror tests 12/12, offline (Claude), `tests/logs/20261224-165655-offline.log`.

## Phase 2: module
- [x] T007 Shader bench, `tests/modules/tf_blend/bench_tf_blend.py`, in Max (Claude, 2026-12-24): 4/4, about 1.0 ms at 1080p in Fill and in Turn
  (`tests/logs/20261224-165658-bench.log`). The first run failed 3 of 4 because the mirror's own texture read was off by up to 2e-4, not the shader; fixed in the mirror.
- [x] T008 `definition.py` and patcher. Menu (Tensor), README row, launcher, axis placement, demo row.
- [x] T009 `BYPASS_EXPECT` row, with a new "packed" kind. Contracts 9/9 and drift 16/16 offline. Module bench in Max 2/2 (`tests/logs/20261224-165707-bench.log`).
  It caught bypass rebuilding A with a 6e-8 error; outlet 0 now passes A's own numbers (ADR-9).

## Phase 3: live
- [x] T010 Demo `package/examples/f_demo_tf_blend.maxpat`. Tried in Max on one movie (Claude, 2026-12-24, from screenshots, 640 render, 55 to 80 fps): Fill keeps the
  edges and fills the gaps, the fade on inlet 2 works, and Add, Direction (Hatch Floor 0.5) and Turn each look different, as in the stills. Turn loses the picture here too.
  Not tried: riding Mix, Level off, the Bypass switch by hand, live camera.
- [x] T011 **Matt, 2026-12-24: "Keep all four".** Defaults unchanged. The demo's other questions (flicker in Fill on live video, riding Mix) were not answered one by one.

## Phase 4: records
- [x] T012 Reference doc, helpfile, reference page, family and provenance rows (Claude, 2026-12-24). The helpfile was opened in Max with the demo's render on: it draws, nothing
  is clipped (Claude, from a screenshot). The Max console was not checked.
- [x] T013 `test_generate_menu.py` 15/15 now that the helpfile exists. Preflight 10 ok, 0 RED, 3 owed (`build/preflight.py f_tf_blend`, 2026-12-24): two sources without a
  link, confirmed in the doc by eye; Matt's look at the module; Matt's look at the helpfile.
- [x] T013b **The mixer's three dials** (Matt, 2026-12-24: "We should be using the same idiom as Vsynth's blend mode mixer -- in 1, in 2 amts and a master"). In 1 and In 2
  (-1 to 1) and Master (0 to 1) replace Mix; messages `in1`, `in2`, `master`. Meaning of a negative amount: spec D7, Claude's pick. Mirror tests 14/14 offline
  (`tests/logs/20261224-191845-offline.log`); in Max (Claude), module bench 2/2 (`tests/logs/20261224-192904-bench.log`), shader bench 4/4 (`tests/logs/20261224-192935-bench.log`).
  **Cost of this version not measured:** the machine was busy (load 10) and the bench gave only upper bounds, 2.8 to 4.8 ms. Timed side by side, the first version and this one
  give the same bounds (3.0 to 3.3 ms for both), so no added cost showed. The first version measured about 1.0 ms (T007).
  Seen in Max at the defaults in Fill (Claude, from a screenshot). Not seen: the reworked helpfile, dials away from 1.
- [x] T013c Cost on a quieter machine, in Max (Claude, 2026-12-24): 1.05 ms in Fill and 1.03 ms in Turn at 1080p, against 2; shader bench 4/4
  (`tests/logs/20261224-193816-bench.log`).
- [x] T014 Text reviewed by Claude, 2026-12-24, in the session that wrote it, so **not** the fresh-context review of preflight Part 2a. Doc, helpfile, hints, README and list
  rows against the shader, with the claims run on the mirror. Fixed: a garbled Provenance line; what one tensor alone does; In 1's sign in Direction; soft spots in B; the mixer
  missing from the doc's references. Found: Master hardly shows in Hatch or Glyph at their defaults (from their code), now in the doc, helpfile and hint.
  Helpfile seen in Max after the fixes, nothing clipped, without a render (Claude, from a screenshot). Matt: "Keep the 90° turn" (spec D7).
- [x] T015 Preflight, then move to `stable/`.
  Part 1: 10 ok, 0 RED, 3 owed (`build/preflight.py f_tf_blend`, 2026-12-24, Claude). The owed ones: sources without a link are our own docs, the installed Vsynth
  package and model memory (read by Claude); Matt's looks at the module and at the helpfile are not recorded.
  Part 2a: reviewed offline by Claude (fresh context, one Sonnet run), 2026-12-24: R1 pass, R2 concern, R3 concern, R4 concern, R5 concern; advisory, Matt decides.
  R2: the helpfile used "In 1" and "In 2" for both inlets and dials, didn't say what feeds the inlets or what Level does, and "flat" could mean featureless. Fixed.
  R3: README and helpfile read as finished while the module was open; closing settles it. R4: the doc's References left Add out of our own modes. Fixed.
  R5: the spec said Level holds the output under 1 (2 in Add) and was surer than the doc about aniso blur; fixed, with six unclear sentences in the doc.
  Not covered: Max behavior, patcher contents. The review predates these fixes. Helpfile layout seen in Max after them (Claude, from a screenshot, no render).
  Part 2c, panel checked by Claude from the definition, 2026-12-24: no mismatch. The mixer's three dials on the first row (spec D5, Matt), two menus below.
  **Closed 2026-12-24 (Matt: "Merge, then close Blend").** Never tried in Max: Level off, a live camera, Master in Hatch and Glyph, Blend into `f_tf_smooth` or
  `f_tf_aniso_blur`. Not rerun: the benches after the last text edits (comments and hints only).
