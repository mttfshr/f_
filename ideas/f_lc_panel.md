---
theme: simulation
status: concept
checked: 2026-12-22
summary: A picture drives a simulated liquid crystal layer seen through polarizers, so it smears, grows defects and relaxes. The Fringe reading passes offline and is not a filter. Spec drafted 2026-12-22. Not built.
axes: derived, emergent, display, field
---

# f_lc_panel: a picture driving a liquid crystal layer (working name)

_History: 2026-12-13, Claude with Matt. Grouping the idea map by stage showed almost nothing at
the display stage; Claude proposed this and Matt asked for the note. Offline: repo docs read in
part and searched. Nothing built, simulated or tried in Max._

## Gist

A real panel is a layer of rodlike molecules that a voltage turns, and polarizers make the turn
visible. Simulate the layer, use the input picture as the voltage, and the display itself becomes
the effect: the image arrives late, keeps a ghost, breaks into domains along its edges and heals
at its own pace. It is a system with memory, not an overlay.

## How it could work (from model memory, not checked)

- **State:** the 2D Q-tensor that `f_nematic` already uses: an axis and a degree of order.
- **Drive:** a field adds a term pulling the axis toward its own, scaled by the field strength
  squared, so the sign of the field does not matter. Two candidate readings of the picture:
  - *Electrode:* one fixed field axis (a dial), strength from luma. Predictable.
  - *Fringe:* the picture is a voltage map and the field is its gradient, so edges do the turning.
    Likely the more interesting one (inferred).
- **Memory:** the elastic term heals the layer; a relaxation-rate dial sets how long ghosts last.
  A preferred rest axis (the rubbed alignment layer) gives it somewhere to return to.
- **Look:** light through crossed polarizers depends on the angle between axis and polarizer, so
  turning the polarizers is a performable dial. Color from layer thickness is a later option.
- **Activity:** with no activity the layer settles toward rest (derived). With `f_nematic`'s
  activity on, it keeps moving and the picture only steers it (emergent).

A 2D director stands in best for an in-plane switching panel. The common twisted nematic cell tilts
the molecules out of the plane, which this state cannot represent; a phenomenological version
would not try.

## What already overlaps

- `f_nematic` (`docs/f-reference/f_nematic.md`) has the state, the solver and a crossed-polarizer
  look. **It has one control inlet and no texture inlet**, so it cannot be driven by a picture
  today. That is the missing piece.
- `f_dynamics` (per-pixel attack and release) already gives slow, uneven pixel response, the cheap
  version of LCD ghosting, without coupling between neighbors, defects or orientation.
- `f_vf_advect` gives persistence by moving the frame, not by a material that relaxes.
- jit.fx: a search of `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md` for liquid crystal,
  polarizer and director terms found nothing (searched, not reread in full).
- Gate: `P-pattern-gen` (further generators) is the tripwire this would touch.

## Offline test (2026-12-22)

_Claude, offline NumPy, 2026-12-22: `ideas/picture_materials_spike.py`, 320 x 180, one made-up clip (no real video); limits written before the first run. Clip, picture left and result right: `scratch/experiments/picture_materials/lc_fringe2.mp4` (local, gitignored). Equations from model memory. Nothing in Max; Matt has not judged the look._

| Limit | Fringe, first settings | Fringe, retry | Electrode, retry |
|---|---|---|---|
| Simple filters explain under 80% of it | 42% | **8%** | 97%, fail |
| Contrast never collapses (over 0.25) | 0.61 | 0.60 | 0.28 |
| Still remembers a different past 2 s after a cut (over 0.10) | 0.01, fail | **0.15** | 0.24 |
| Follows the picture (over 0.5) | 1.14 | 0.84 | 1.28 |

- **Question 4, answered for Fringe:** yes, it is more than blur plus contour lines. A moving light leaves a comet tail split by dark brushes, and the last scene stays behind as knots that slowly untangle.
- **Question 4, Electrode:** no. A lag, a blur and a square reproduce it, so a chain does it.
- **Question 2:** two explicit steps per frame of 0.1 were stable at this size with the field on. Larger steps not tried.
- **The dial that matters is the rest pull.** At 0.12 the past is gone in 2 s; at 0.02 it lingers. Field strength and step count also changed between the two, so this is inferred.
- **Not tested:** cost on the GPU, render size, activity on, color.

## Second offline test (2026-12-22)

_Claude, offline NumPy, 2026-12-22: `ideas/picture_materials_followup.py`; limits written before the first run. Method from model memory. Nothing in Max; Matt has not judged the look._ Spec: `.specify/f_lc_panel/spec.md`.

- **Ghost dial confirmed:** the rest pull alone moves the time to half contrast from 0.3 s (0.3) to 24 s (0.01), steadily; at 0.003 it never got there in 60 s.
- **Steps:** stable at step times elasticity up to 0.20 with a step of 0.1 or less; it blew up at step 0.2, and at 0.24 for the product.
- **Size:** twice the grid with elasticity scaled gives the same contrast and mean within 1%.

## Open questions

1. A new module, or a texture inlet on `f_nematic`? The inlet is less code; a separate module is
   free to drop the flow solver, which a passive layer does not need.
2. Without flow, is one explicit step per frame enough? `ideas/f_nematic.md` records NumPy step
   limits for this relaxation (level B), none with a driving field.
3. Cost: `f_nematic` runs on a 128 x 128 grid, too coarse for a panel that should show a picture.
   A passive layer is local and might run at render size (inferred).
4. Does it read as more than blur plus contour lines? A NumPy spike on one still and one moving
   clip would answer this before any Max work.

## Sources

- `docs/f-reference/f_nematic.md` (inlets, state, look), read 2026-12-13. Took: idea.
- `ideas/f_nematic.md` (spike results, step limits), read in part 2026-12-13. Took: nothing.
- Liquid crystal panel behavior (field alignment, crossed polarizers, alignment layer, in-plane
  and twisted nematic cells): from model memory, not checked.
