# Tasks: f_tf_mix

_2026-12-24, Claude. Spec: `spec.md`. Plan: `plan.md`. **Waiting on T006, Matt's call: is Fill worth a module?**_

## Phase 1: numbers and the stop test
- [x] T001 **Tiers decided:** mirror yes (exact answers exist), bench yes (four inlets, cost), live yes (look, moving picture).
- [x] T002 Codebox `src/f_tf_mix/codebox_mix.gen` (skill: jit-gen-codebox). Not compiled in Max.
- [x] T003 Mirror and tests, `tests/modules/tf_mix/`: ends, halfway angles, Level, one side patched, Fill, picture, bypass, and the codebox text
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
- [ ] T006 **Matt decides (spec, success criterion 3):** build it, or use `vs_crssfade` and don't. Look at `spike/crossfade_test.maxpat` and the T005c stills first. If built as a blend module: name `f_tf_blend` and `f_blend`'s layout (A the base, B the layer, Mix as opacity) are proposed by Claude, not decided, and the spec's modes need rewriting.

## Phase 2: module, only if T006 says build
- [ ] T007 Bench file, registered in `tests/lib/benchdeps.py`; run it: GPU against the mirror, NF-001 cost at 1080p.
- [ ] T008 `definition.py` and built patcher (skill: vsynth-bpatcher). Panel per spec D5. `draw_triggers` for `r draw`, as in `f_tf_author`.
- [ ] T009 `BYPASS_EXPECT` row (A on both outlets); offline contract, drift and render-size tests; module contract bench.

## Phase 3: Matt, live
- [ ] T010 Demo patch: a picture and Author into Mix into Hatch, beside a stock crossfade. Matt rides Mix, tries live video.

## Phase 4: records
- [ ] T011 Reference doc, lists, helpfile. Say that equal fields at 90 degrees cancel to round glyphs.
- [ ] T012 Preflight, then move to `stable/` on Matt's go.
