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
- [x] T007 Bench run: GPU against the mirror; NF-001 cost at 1080p.
  2026-12-24 (Claude, in Max): 5/5, `tests/logs/20261224-150929-bench.log`. Worst difference 5.0e-6 (tolerance 2e-5). Cost at 1080p with four
  points and a mask: at most 0.76 ms (an upper bound, not a resolved cost), so NF-001 (2 ms) is met by the shader.

## Phase 2: module
- [x] T008 Position pad: `nodes` rejected, own script written, `package/javascript/f_points_pad.js` (plan ADR-6).
  2026-12-24 (Claude, offline): its logic run in Node with stubbed Max objects (drag, clamp, Off, fine drag). Not loaded in Max.
- [x] T009 `definition.py`, built patcher (skill: vsynth-bpatcher). Panel per spec D5: Type menus, dials with glyphs, pad. Not opened in Max.
  The builder makes a source's `r draw` but leaves it unwired when `inlet_fanout` is set; `draw_triggers` wires it. No offline test caught it.
- [x] T010 `BYPASS_EXPECT` row (neutral on both outlets); offline contract, drift and render-size tests.
  2026-12-24 (Claude): contracts 9/9, bench expectations 10/10, render size 15/15, layout 12/12, drift 16/16, `tests/logs/20261224-151209-offline.log`;
  after the `r draw` fix and a taller panel, contracts 9/9 again (`20261224-151232-offline.log`) and drift ok.
- [x] T011 Module contract bench in Max. 2/2, 2026-12-24 (Claude, in a freshly started Max), `tests/logs/20261224-151651-bench.log`: loads with no
  unexpected errors, both outlets draw, every message reads back, bypass is neutral on both. Dragging on the pad is not covered (T014).

## Phase 3: records
- [x] T012 Reference doc, inventory, tensor contract, README row, menu, launcher, reference pages, credits, provenance, demo row.
  2026-12-24 (Claude, offline): menu 15/15, launcher 10/10, reference pages 3/3, layout 12/12, drift 16/16, contracts 9/9, `tests/logs/20261224-153328-offline.log`.
  Core's label box trimmed by 7 px: it reached 3.5 px past the panel, which the menu test refuses. The module bench was not rerun for that.
- [x] T013 Helpfile (skill: f-helpfile): Author into Hatch; says how a Whorl changes with Angle. Opened in Max 2026-12-24 (Claude): draws, nothing clipped;
  the only new console lines are the known `getattr` ones (gate `P-console`). Not looked at by Matt.

## Phase 4: Matt, live
- [x] T014 Drag points and swap types through hatch and glyph; Angle on an LFO; a gradient on the mask (user stories 1 to 3).
  Patch: `package/examples/f_demo_tf_author.maxpat` (Author into Hatch and Glyph, a gradient on a switch, Angle turning on a switch). Tried in Max
  2026-12-24 (Claude): draws at about 59 fps, 640 x 640; dragging point 1 moves the field; the mask goes on and off; Angle turns. Point types, points 3
  and 4, fine drag, and the restart of the Angle turn were not tried. Hatch and Glyph cut off at Floor and Gate instead of fading with the mask.
  **Passes (Matt, live, 2026-12-24: "It passes"); ranges and defaults kept.**
- [x] T015 Preflight, then move to `stable/`.
  Part 1: 10 ok, 0 RED, 3 owed (`build/preflight.py f_tf_author`, 2026-12-24, Claude). The owed ones: the module look passed (T014); the helpfile was opened by
  Claude, not Matt (T013); the sources without a link are our own docs and model memory (read by Claude).
  Part 2c, panel checked by Claude from the definition, 2026-12-24: no mismatch. Types are menus on top (discrete choice); Angle (circular), Stretch and Core
  are dials with glyphs, positions sit on the pad (spec D5); that Stretch and Core are ridden live is assumed.
  Part 2a: reviewed offline by Claude (fresh context), 2026-12-24: R1 pass, R2 pass, R3 pass, R4 concern, R5 concern; advisory, Matt decides. R4: the
  helpfile leaves out the paper the formula was seen through (Qi 2014); kept, it says "as later papers quote it". R5: the doc said each point lowers
  directionality "by" a factor that is 0 on the point; it multiplies by it. Fixed, with a line on Core 0 (the shader stops at half a pixel). Not covered: Max
  behavior, patcher contents. The review predates these fixes.
  **Closed 2026-12-24 (Matt: "Review, then close").** Never tried: Author into `f_tf_aniso_blur` (spec success criterion 2). Not rerun: the module bench after
  Core's label box was trimmed (T012). Helpfile not looked at by Matt.
