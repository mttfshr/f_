---
theme: placement
status: concept
checked: 2026-12-22
summary: A picture drawn as one continuous route through its dots, rerouting as the picture changes. Offline 2026-12-22: the route stays short and nearly free of crossings, but a line that follows the picture changes 8 to 11% of its links each frame.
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

## Offline test (2026-12-22)

_Claude, offline NumPy, 2026-12-22: `ideas/moving_dots_spike.py`; limits written before the first run. Method from model memory. Nothing in Max; Matt has not judged the look._ Stills: `scratch/experiments/moving_dots/line_*.png` (local).

- **The route is easy to keep.** It stays within 4% of a freshly repaired one, with a median of no crossings and at most 6 in 1,500 dots.
- **It does not fall behind** at 200 repairs a frame, and 20 were enough when no dots jumped.
- **It flickers (limit 2% of links changed per frame, missed).** With dots that follow the picture, 8 to 11% change every frame while it moves; on a still picture none do. Dots that cannot jump change 0.2 to 3%, but then the line does not show the picture.
- **Reading (Claude):** good for a still or slowly changing picture, or a plotter. For live video, `f_meander` already gives a line that follows light.

## Open questions

- Is the constant rerouting the appeal, or does it read as jitter?
- How many points before the route falls behind the picture?

## Sources

- Matt and Claude, chat 2026-12-21; the list and its reasoning are in `beyond_pix.md`.
- Max 9.2.0 refpages (Cycling '74), installed `docs/refpages/` and bundled packages: `v8`, `jit.gl.mesh`, read 2026-12-21 (digest and description only). License: not checked. Took: idea.
- `docs/f-reference/module-inventory.md`, `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md`, read 2026-12-21 for overlap. Took: nothing.
- route improvement by local swaps, as in traveling-salesman drawings: from model memory, not checked.
