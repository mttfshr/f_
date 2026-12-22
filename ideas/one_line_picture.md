---
theme: placement
status: concept
checked: 2026-12-21
summary: A picture drawn as one continuous route through its dots, rerouting as the picture changes. Could also feed a plotter. Concept.
axes: derived, signal-marks, object
---

# One-line picture

_History: 2026-12-21, Claude with Matt in chat, one of the 22 candidates in `beyond_pix.md` (Matt: "Capture all 22"). Written offline; nothing was built, run or seen in Max. Overlap grades are inferred from module descriptions._

## Gist

Scatter dots by darkness, then join them all with one line that tries to avoid crossing itself. With a moving picture the route keeps repairing itself, so the drawing is never quite settled.

## How it might work (inferred)

- Points come from `seed_distribution_beyond_grid.md` (relaxed points).
- `v8` keeps a route and spends a fixed time each frame on small improvements, such as uncrossing two segments.
- Drawing: `beyond_pix.md` (the shared point and line renderer). The same ordered list could be written out as a vector file.

## What already overlaps

- `f_stipple` and `f_halftone` place marks with no order between them. `f_engrave` and `f_tf_hatch` make many strokes, not one.
- jit.fx: `ge.randlines` and `ge.lineinterp` draw lines from an image; by their attributes neither keeps a single route. Not run.

## Gates touched

The constitution's codebox-first rule has exceptions for scatter and for reads a pix cannot do. A finished module here may need another; Matt's call. `G-menu` applies to any built module.

## Open questions

- Is the constant rerouting the appeal, or does it read as jitter?
- How many points before the route falls behind the picture?

## Sources

- Matt and Claude, chat 2026-12-21; the list and its reasoning are in `beyond_pix.md`.
- Max 9.2.0 refpages (Cycling '74), installed `docs/refpages/` and bundled packages: `v8`, `jit.gl.mesh`, read 2026-12-21 (digest and description only). License: not checked. Took: idea.
- `docs/f-reference/module-inventory.md`, `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md`, read 2026-12-21 for overlap. Took: nothing.
- route improvement by local swaps, as in traveling-salesman drawings: from model memory, not checked.
