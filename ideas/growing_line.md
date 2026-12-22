---
theme: simulation
status: concept
checked: 2026-12-21
summary: One closed curve that keeps lengthening while avoiding itself, so it folds into coral or brain-like shapes. Differential growth; needs a line renderer. Concept.
axes: emergent, matter, object
---

# Growing line

_History: 2026-12-21, Claude with Matt in chat, one of the 22 candidates in `beyond_pix.md` (Matt: "Capture all 22"). Written offline; nothing was built, run or seen in Max. Overlap grades are inferred from module descriptions._

## Gist

A curve is a chain of points. Points stay near their neighbors, push away from every other part of the line, and new points appear where the chain stretches. The line runs out of room and buckles into folds. A picture could set where it grows fast.

## How it might work (inferred)

- The chain lives in `v8`, with a spatial grid so each point checks only nearby ones.
- Drawing: `beyond_pix.md` (the shared point and line renderer).
- Growth rate, stiffness and spacing are the likely dials; a texture for growth rate needs a readback.

## What already overlaps

- `f_ks`, `f_gs` and `f_wc` make labyrinths as fields. Here the line has an identity: it never breaks or merges, and it could carry a dash or a color along its length.
- `morphogenesis_growth.md` covers Turing patterns, phyllotaxis and venation, not this.
- jit.fx: nothing found.

## Gates touched

The constitution's codebox-first rule has exceptions for scatter and for reads a pix cannot do. A finished module here may need another; Matt's call. `G-menu` applies to any built module.

## Open questions

- Does it look different enough from the labyrinths f_ already makes?
- How many points can `v8` update per frame?
- What happens when the frame is full: stop, shrink, or restart?

## Sources

- Matt and Claude, chat 2026-12-21; the list and its reasoning are in `beyond_pix.md`.
- Max 9.2.0 refpages (Cycling '74), installed `docs/refpages/` and bundled packages: `v8`, `jit.gl.mesh`, read 2026-12-21 (digest and description only). License: not checked. Took: idea.
- `docs/f-reference/module-inventory.md`, `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md`, read 2026-12-21 for overlap. Took: nothing.
- differential growth of a curve: from model memory, not checked.
