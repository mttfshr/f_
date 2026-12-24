# Tasks: f_tf_author

_2026-12-24, Claude. Spec: `spec.md`. Plan: `plan.md`._

## Phase 1: numbers
- [x] T001 **Tiers decided:** mirror yes (exact answers exist), bench yes (functions, 18 Params, cost), live yes (look, moving points).
- [x] T002 Look up the fingerprint model the spec names. Done 2026-12-24 (Claude): same model, see the spec's Sources.
- [x] T003 Codebox `src/f_tf_author/codebox_author.gen` (skill: jit-gen-codebox).
- [x] T004 Mirror and tests, `tests/modules/tf_author/`: published formula at three frame shapes, turn per type, seams, pairs, Core, mask,
  mutations, and the codebox text against the mirror. Offline 2026-12-24 (Claude): 10/10, `tests/logs/20261224-150734-offline.log`.
- [x] T005 Stills through the hatch and glyph mirrors (`spike/author_stills.py`, output `scratch/experiments/tf_author/sheet.png`, gitignored).
  Seen by Claude, offline; not yet by Matt.
- [x] T006 Bench file written and registered in `tests/lib/benchdeps.py`.
- [ ] T007 Bench run: GPU against the mirror; NF-001 cost at 1080p. Needs Max in front.

## Phase 2: module
- [ ] T008 Position pad: check `nodes` for four points, y down, in step with messages (plan ADR-6); else number boxes.
- [ ] T009 `definition.py`, built patcher (skill: vsynth-bpatcher). Panel per spec D5.
- [ ] T010 `BYPASS_EXPECT` row (neutral on both outlets); offline contract, drift and render-size tests.
- [ ] T011 Module contract bench in Max.

## Phase 3: records
- [ ] T012 Reference doc, inventory, tensor contract, README row, menu, launcher, reference pages, credits, provenance, demo row.
- [ ] T013 Helpfile (skill: f-helpfile). Say that a Whorl goes from star to rings over 90 degrees of Angle.

## Phase 4: Matt, live
- [ ] T014 Drag points and swap types through hatch and glyph; Angle on an LFO; a gradient on the mask (user stories 1 to 3).
- [ ] T015 Preflight, then move to `stable/`.
