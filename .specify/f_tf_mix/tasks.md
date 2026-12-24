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
  at 1000. The crossfade here is the arithmetic; `jit.fx.tr.xfade` itself has not been run on a tensor.
- [ ] T006 **Matt decides (spec, success criterion 3):** build it, or use the stock crossfade and don't.

## Phase 2: module, only if T006 says build
- [ ] T007 Bench file, registered in `tests/lib/benchdeps.py`; run it: GPU against the mirror, NF-001 cost at 1080p.
- [ ] T008 `definition.py` and built patcher (skill: vsynth-bpatcher). Panel per spec D5. `draw_triggers` for `r draw`, as in `f_tf_author`.
- [ ] T009 `BYPASS_EXPECT` row (A on both outlets); offline contract, drift and render-size tests; module contract bench.

## Phase 3: Matt, live
- [ ] T010 Demo patch: a picture and Author into Mix into Hatch, beside a stock crossfade. Matt rides Mix, tries live video.

## Phase 4: records
- [ ] T011 Reference doc, lists, helpfile. Say that equal fields at 90 degrees cancel to round glyphs.
- [ ] T012 Preflight, then move to `stable/` on Matt's go.
