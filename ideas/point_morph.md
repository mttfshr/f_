---
theme: simulation
status: concept
checked: 2026-12-22
summary: Every dot of picture A is assigned a dot of picture B and travels there, so a transition moves matter instead of fading. Offline 2026-12-22: a cheap pairing gets within 2 to 15% of the best one. Concept.
axes: derived, signal-mix, object
---

# Point morph

_History: 2026-12-21, Claude with Matt in chat, one of the 22 candidates in `beyond_pix.md` (Matt: "Capture all 22"). Written offline; nothing was built, run or seen in Max. Overlap grades are inferred from module descriptions._

## Gist

Turn two pictures into the same number of dots, pair them so the total travel is small, then slide between them. Halfway through, neither picture is there but all of the material is.

## How it might work (inferred)

- An exact pairing is likely too slow live, so start with an approximate one computed when the pictures change.
- `v8` holds the pairs. The slide itself is one number, so any LFO can drive it.
- Drawing: `beyond_pix.md` (the shared point and line renderer).

## What already overlaps

- `vs_crssfade`, `f_blend` and jit.fx `tr.*` mix two pictures in place; none moves material.
- `f_particles` moves a crowd by a field, with no destination.
- `field_object_bridge.md` section D lists "transport between distributions" as an unwritten stub.

## Gates touched

The constitution's codebox-first rule has exceptions for scatter and for reads a pix cannot do. A finished module here may need another; Matt's call. `G-menu` applies to any built module.

## Offline test (2026-12-22)

_Claude, offline NumPy, 2026-12-22: `ideas/moving_dots_spike.py`; limits written before the first run. Method from model memory. Nothing in Max; Matt has not judged the look._ 1,500 dots, three pairs of pictures. Still: `scratch/experiments/moving_dots/morph.png` (local).

- **Cheap pairing works with enough swaps.** Three million random swaps come within 2, 3 and 15% of the best pairing (limit 15%; the worst pair sits right on it). 300,000 give 7, 11 and 45%. Sorting along a curve alone is about 2.5 to 3 times the best.
- **So pair when the pictures change, not every frame.** Three million swaps would have to be spread over many frames; not timed in `v8`.
- **Halfway is plain:** the even spacing breaks up and the middle looks like random dots. A relaxing pass during the slide might keep it tidy; not tried.

## Open questions

- Two stills only, or can B be live?
- Do the dots carry A's color, B's, or a mix?
- Straight paths, or paths bent by a vecfield?

## Sources

- Matt and Claude, chat 2026-12-21; the list and its reasoning are in `beyond_pix.md`.
- Max 9.2.0 refpages (Cycling '74), installed `docs/refpages/` and bundled packages: `v8`, `jit.gl.mesh`, read 2026-12-21 (digest and description only). License: not checked. Took: idea.
- `docs/f-reference/module-inventory.md`, `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md`, read 2026-12-21 for overlap. Took: nothing.
- optimal transport and approximate assignment: from model memory, not checked.
