---
theme: simulation
status: built
checked: 2026-12-22
summary: Colliding discs that jam, pile and avalanche in flat 2D, pushed by a vecfield and drawn to a texture. First spike of the non-pix set; about 3,000 discs hold 60 fps under gravity (Matt, live).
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

## Settled for the spike (Matt, 2026-12-21, on Claude's recommendations)

1. **Look:** visible discs. A density texture can come later by blurring them.
2. **Push:** gravity first (no readback, so it shows the physics cost alone), then a vecfield. Picture walls wait.
3. **Too few:** stop below about 500; aim for 1,500 or more. For discs half-filling a 1080p frame the average
   diameter is about 46 px at 500 and 27 px at 1,500 (computed).

From the refpages (read, not run): `jit.phys.world @remove_plane 3` keeps the simulation in x and y;
`jit.phys.multiple` takes a per-body `force` matrix, the route for a vecfield after readback. No route was found for
bodies to collide with a texture: a picture wall would need a mesh or an outward force. Discs are mixed in size
because equal ones tend to settle into a hexagonal grid (model memory, not checked).

**Spike patch:** `scratch/jammed/jammed_grains.maxpat` (local, gitignored), gravity stage only.

**First live run (Matt, 2026-12-21):** about 60 fps up to about 3,000 discs, then it slows sharply; at 3,000 some
gravity angles are slower. Turning Draw off does not change that, so the physics is the limit, not the drawing
(inferred). The count passes the stop rule and the 1,500 target. Not yet answered: whether the piling is
interesting, whether more collision threads (`numthreads`) help, and the cost with readback.

**Field patch (written 2026-12-21, opened by Matt the same day):** `scratch/jammed/jammed_grains_field.maxpat`, inside Vsynth so
any vecfield module can drive it (`f_vf_vortex` to start). Route: field, 128 x 72 float32 copy, `jit.gl.asyncread`,
a `v8` lookup per disc, `force` matrix. The lookup costs about 0.06 ms for 3,000 discs in Node (Claude, offline;
not Max). The field is a force, not a target speed, so Drag sets how fast discs end up moving. An unconnected
(black) field gives no push. Open: frame rate, and whether the readback is upside down (Flip Y).

**Verdict (Matt, 2026-12-21):** asked whether the clump jams and slips in a way he would use: "Yes, keep going". Frame
rates with the field were not reported. Module spec, settled the same day, with plan and tasks: `.specify/stable/f_jam/spec.md`.
Correction, same day: that patch read the field planes in the wrong order (a Jitter matrix is A, R, G, B) and pushed
every disc right. Fixed, and looked at again the same day: "Yes, it steers well" (Matt, live).

A further use (inferred, Claude): packed discs are a moving, evenly spaced set of points, so a nearest-seed map
drawn from them could place marks for modules like `f_vf_seeds`, which would need a new input. See
`seed_distribution_beyond_grid.md`, "relaxed points", also the fallback if the disc count is too low.

## Open questions

- How many bodies at 60 fps once the vecfield readback is added? (Gravity alone: about 3,000.)
- Does the density go back into the field that pushes them? `field_object_bridge.md` section C is a stub for that case.
- Discs only, or other shapes?

## Sources

- Max 9 refpages (Cycling '74), installed: `jit.phys.multiple`, `jit.phys.world`, `jit.phys.ghost`, attributes and messages, and the `jit.phys.multiple` help patch, read 2026-12-21. License: not checked. Took: attribute names and the matrix wiring pattern.
- Matt and Claude, chat 2026-12-21; the list and its reasoning are in `beyond_pix.md`.
- Max 9.2.0 refpages (Cycling '74), installed `docs/refpages/` and bundled packages: `jit.phys.multiple`, `jit.phys.ghost`, `jit.phys.world`, `jit.gl.multiple`, read 2026-12-21 (digest and description only). License: not checked. Took: idea.
- `docs/f-reference/module-inventory.md`, `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md`, read 2026-12-21 for overlap. Took: nothing.
- jamming and avalanche behavior of granular matter: from model memory, not checked.
