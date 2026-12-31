# Spec and plan: f_tf_tracer center map outlet

2026-12-31 (Claude). Matt chose this after looking at `scratch/dots/look2.maxpat` live the same day: "B, the marks".
Tasks: `tasks_map.md`. **Script part built (T026); no outlet yet. D2 settled by T025 (off by default); D1, D3 and D4 accepted by Matt as proposed, 2026-12-31.**

## What it is for

A third outlet that says, for every pixel, which dot it belongs to: that dot's center and radius. `f_vf_seeds` reads
it on inlet 4 and puts one mark on each dot, riding it, turned by a vecfield and colored from a picture.

## Seen so far

`scratch/dots/build2.py` writes a copy of the module (`dots_map`, Drift only) whose outlet 0 is this map. In Max
(Claude, 2026-12-31) a mark sat on each dot in the picture's color and empty space stayed black. Where dots crowd, marks
cut each other. Not tried: ring and dash shapes, Beads, 1080p, cost.

## Behavior

- **Outlet 2**, appended, so saved patches keep their cords. Float32, render size.
- **Inside a dot's square:** R, G = the dot's center (0 to 1, y down), B = the square's half width in frame heights,
  A = 1. This is the format of `f_jam` outlet 1.
- **Everywhere else:** (-1, -1, 0.0001, 1). The radius must not be 0: `f_vf_seeds` shows its own grid of seeds where it
  is. The same value goes out with no tensor patched, with the map off and on bypass.
- **Both modes.** The radius shrinks and grows with the dot's fade (Drift: births, deaths, Motion; Beads: Fade near a
  singularity).
- One dot per pixel: where squares overlap, the later dot in the script's list wins. The order is stable, so the cut
  does not flicker from frame to frame (inferred).
- With `f_vf_seeds` Size at 0.2 a mark is as wide as the square.

## Design

- **Script:** `paint` also writes one square (6 corners) per dot into a second pair of matrices: color = (center x,
  center y, radius, 1). The math stays in the plain functions at the top, so node can test it (P-9).
- **Mesh and capture:** a second `jit.gl.mesh` and `jit.gl.node` (float32, render size, `@blend_enable 0`, erase color
  the empty value).
- **Stage:** a small pix `map` (`codebox_map.gen`) after the capture: passes it with `nearest`, and gives the empty
  value on bypass. Needed because the script stops on bypass and the mesh would hold its last frame.
- **`f_vf_seeds`:** no change. Its merge stage already reads the map with `nearest`.

## Decisions (Claude's proposals; D1, D3, D4 accepted by Matt 2026-12-31)

| | Question | Proposal |
|---|---|---|
| D1 | The mark's size: the dot's Size, or its own control? | Its own number box, **Mark**: width as a share of the frame height, 0 to 0.2. Size stops at 0.06, too small for a readable mark, and ties the mark to the dot's look. One value for both modes |
| D2 | On or off by default? | **Settled: Mark 0 is off, and is the default.** T025 found 0.65 to 2.2 ms added at 1080p and 3000 dots |
| D3 | Do marks shrink as dots fade, or appear and vanish? | Shrink and grow, as in the scratch copy |
| D4 | Where squares overlap, later dot or nearest center? | Later dot. Nearest center needs depth drawing; only if the cuts bother |

## Out of scope

Marks turned by the dot's own direction of travel (dots go both ways on a line, and `f_vf_seeds` takes a vecfield);
marks that overlap; a list of positions; any change to outlets 0 and 1.

## Sources

- `f_jam` outlet 1's format, as `docs/f-reference/f_vf_seeds.md` and `src/f_vf_seeds/codebox_seeds_merge.gen` record it. Ours. Took: format.
- `scratch/dots/build2.py` (ours, gitignored). Took: the square and the empty value.
