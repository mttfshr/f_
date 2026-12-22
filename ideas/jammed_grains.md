---
theme: simulation
status: concept
checked: 2026-12-21
summary: Colliding discs that jam, pile and avalanche in flat 2D, pushed by a vecfield and drawn to a texture. First spike of the non-pix set; not started.
axes: emergent, matter, object
---

# Jammed grains

_History: 2026-12-21, Claude with Matt in chat, one of the 22 candidates in `beyond_pix.md` (Matt: "Capture all 22"). Written offline; nothing was built, run or seen in Max. Overlap grades are inferred from module descriptions._

## Gist

A few hundred discs with real contact: they collide, wedge, stack and let go. A vecfield pushes them, and a picture could act as terrain or walls. The interest is the jam: flow that stops, holds, then slips.

## How it might work (inferred)

- `jit.phys.multiple` simulates many bodies from matrices, and its outlets connect to the position and rotate inputs of `jit.gl.multiple` (refpage).
- Hold the bodies to a plane, draw them into a `jit.gl.node @capture 1`, and pass the texture on.
- The field reaches the bodies by GPU readback and a per-body lookup, so it arrives late by about a frame. `jit.phys.ghost` offers a force field with no readback, but only a simple shaped one.
- **Spike, in order:** (1) how many discs hold 60 fps, with and without the readback; (2) whether discs can be held flat; (3) Matt's look at whether the piling is interesting; (4) build the drawing part so the other notes can reuse it.
- **Stop if** the usable count is too small to read as a material.

## What already overlaps

- `f_particles`: 262,144 particles pushed by a field; its docs describe no contact between them.
- `f_sandpile`: avalanches on a grid with no bodies.
- jit.fx: nothing found.

## Gates touched

The constitution's codebox-first rule has exceptions for scatter and for reads a pix cannot do. A finished module here may need another; Matt's call. `G-menu` applies to any built module. Point data and instancing were reopened for flat 2D work by Matt on 2026-12-21 (`touchdesigner_gap_survey.md`).

## To settle first (for the planning talk with Matt)

Added 2026-12-21, after Matt chose this for the next session.

1. What should it look like: visible discs, or a density texture that other modules process?
2. What pushes the grains first: gravity, a vecfield, or a picture acting as walls?
3. How few discs is too few? (Sets the stop rule above.)

A further use (inferred, Claude): packed discs are a moving, evenly spaced set of points, so a nearest-seed map
drawn from them could place marks for modules like `f_vf_seeds`, which would need a new input. See
`seed_distribution_beyond_grid.md`, "relaxed points", also the fallback if the disc count is too low.

## Open questions

- How many bodies at 60 fps?
- Does the density go back into the field that pushes them? `field_object_bridge.md` section C is a stub for that case.
- Discs only, or other shapes?

## Sources

- Matt and Claude, chat 2026-12-21; the list and its reasoning are in `beyond_pix.md`.
- Max 9.2.0 refpages (Cycling '74), installed `docs/refpages/` and bundled packages: `jit.phys.multiple`, `jit.phys.ghost`, `jit.phys.world`, `jit.gl.multiple`, read 2026-12-21 (digest and description only). License: not checked. Took: idea.
- `docs/f-reference/module-inventory.md`, `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md`, read 2026-12-21 for overlap. Took: nothing.
- jamming and avalanche behavior of granular matter: from model memory, not checked.
