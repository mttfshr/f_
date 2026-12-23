# Spec: f_lc_panel (a picture seen through a layer of liquid crystal; working name)

_Created: 2026-12-22 (Claude, on Matt's "write the spec for all three"). **Status: draft, with a plan and tasks written the same day (`plan.md`, `tasks.md`). Nothing built or run in Max; Matt has not judged the look. D1 to D6 are Claude's proposals.**_
_Idea note: `ideas/f_lc_panel.md`. Offline tests: `ideas/picture_materials_spike.py`, `ideas/picture_materials_followup.py`._

The picture's edges turn a layer of rodlike molecules, and polarizers make the turn visible. The picture arrives as bright and
dark brushes, moving things leave tails, and an old scene stays as knots that slowly untangle.

## Seen so far (Claude, offline NumPy, 320 x 180, one made-up clip)

- **Not a filter:** the best mix of simple filters explains 8% of it (limit 80%). It never goes flat, and it still remembers a different past 2 s after a cut.
- **One dial sets the ghost.** The pull back to rest moves the time for a ghost to fade to half from about 0.6 s to 38 s, measured on the visible panel with the edge force of the clip (corrected 2026-12-22, `spike/plan_checks.log`; the first figures, 0.3 to 24 s, used brightness before clipping and a stronger edge force that fails the memory limit).
- **Step limit.** Stable at a step of 0.1 with elasticity up to 2, and at 0.05 with 4. It blew up at step 0.2, and at 0.1 with 2.4. Two steps per frame are enough.
- **Size:** at twice the grid with elasticity and steps scaled to match, contrast and mean agree within 1%.
- **Picking the strength from brightness instead of edges is a filter** (97% explained), so it is out.

## Overlap check

- `f_nematic`: same state and polarizer look, but it takes no picture and runs on a 128 x 128 grid.
- `f_dynamics`: slow attack and release per pixel. No neighbors, no direction, no knots.
- `f_vf_advect`: a trail made by moving the frame, not by a material that relaxes.
- jit.fx: nothing found for liquid crystal, polarizer or director (searched for the idea note).

## User stories

### 1. A picture turns the layer (P1)
**Why**: this is the effect.
**Verify**: test: mirror, the filter and "follows" limits of the spike; manual: Matt, with a live picture
- **Given** a moving shape, **then** brushes follow its edge and a tail stays behind it.
- **Given** a cut to a flat picture, **then** the old scene stays and fades in the time set by Ghost.
- **Given** any picture, **then** the output never goes flat for longer than Ghost allows, and never blows up.

### 2. It does something with nothing patched (P1)
**Verify**: manual: Matt loads it unconnected
- **Given** no input, **then** the default picture (D3) drives it and it keeps moving.
- **Given** a picture is patched in, **then** it takes over with no switch to set.

### 3. Play it (P2)
**Verify**: test: both ends of every control for 3,000 frames on a moving picture, all finite; manual: Matt plays it
- **Given** Ghost moves from low to high, **then** the fade time rises steadily, from under half a second to about 40 s.
- **Given** Polarizer turns, **then** the brushes sweep through the layer and the layer itself does not change.
- **Given** `reset`, **then** the layer starts again from noise.

### 4. Use the layer downstream (P3)
**Verify**: test: outlet 1 against the tensor type doc; manual: into `f_tf_glyph`
- **Given** outlet 1 into a tensor module, **then** it draws the direction of the layer.

## Requirements

- **FR-001** Inlet 0: control messages. Inlet 1: picture (optional), read as brightness.
- **FR-002** Outlet 0: the panel, gray. Outlet 1: the layer as a tensor (`f_tensor_type.md`).
- **FR-003** State is the axis and degree of order at each texel, float32, kept between frames.
- **FR-004** Each step: neighbors pull each other into line; order settles to a fixed degree; the picture's gradient pulls the axis along itself where the edge is strong enough; a weak pull brings it back to a rest axis.
- **FR-005** Brightness is the square of the sine of twice the angle between axis and polarizer, times order squared.
- **FR-006** Controls (first proposal): Ghost (the rest pull, log scale, longer to the right), Field (how hard edges pull), Scale (elasticity: size of the brushes), Edge (the threshold), Polarizer (degrees), Reset.
- **FR-007** Scale is capped, or adds steps, so elasticity times step never passes 0.2.
- **FR-008** Sizes are shares of the frame height, so the look does not change with render size.
- **FR-009** Bypass passes the picture through on outlet 0 and a neutral tensor on outlet 1.
- **NF-001** At most 5 ms at 1080p (constitution, Constraint 7, heavy). Not measured. If the layer costs too much at render size, run it on a fixed grid of about 230,000 texels, as `f_gs` does.

## Success criteria

1. Mirror passes the spike's four limits at the shipped defaults.
2. Codebox bench matches the mirror from the same start.
3. Ghost time rises steadily across the dial, measured on the bench.
4. Matt watches it with a real clip and wants to keep it.

## Edge cases

- A flat picture leaves knots with nothing to hold them: they untangle, then the panel rests dark or bright depending on Polarizer.
- Fine grain in a picture makes edges everywhere. Edge should reject it; not tested with real video.
- A change of render size restarts the layer.

## Out of scope for v1

Color from layer thickness, flow and activity (`f_nematic` has them), twisted cells, strength from brightness.

## Proposed, for Matt

- **D1** Name: `f_lc_panel`, panel name LC Panel. Or something plainer, such as `f_brushes`.
- **D2** A new module, not an inlet on `f_nematic`: it needs no flow solver and a finer grid.
- **D3** With nothing patched, use two slowly orbiting lights, the same default as `f_meander`.
- **D4** Gray in v1.
- **D5** Default Ghost: rest pull 0.02, the setting in the clip, half gone in about 19 s. A pull of 0.03 gives about 12 s.
- **D6** Two outlets, panel and tensor.

## Gates touched

`P-pattern-gen` (reopens when Matt wants another generator). It also needs a menu family (Matt's); Solvers is proposed.

## Sources

- Idea note: `ideas/f_lc_panel.md`, with its Sources list. Took: mechanism, measurements.
- Web search, 2026-12-22, result summaries only, no paper opened: 2D Landau-de Gennes models of nematics, among them https://people.maths.ox.ac.uk/~erban/papers/liquidcrystals.pdf (gradient flow with a field) and https://arxiv.org/pdf/1911.04347 (field-driven turning). License: not checked. Took: nothing beyond confirming that this kind of model is standard.
- The brightness formula between crossed polarizers: from model memory; the search did not confirm it.
