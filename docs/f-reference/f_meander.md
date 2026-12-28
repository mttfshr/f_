# f_meander

**Type:** Generator with memory (two outlets); a picture is optional
**Status:** Built 2026-12-27. Benches pass and NF-001 is met (`.specify/stable/f_meander/tasks.md` T010, T012, T016). Matt looked at it and
at its helpfile the same day and passed both (T013 to T016, T019). Closed 2026-12-27. Panel name: Meander.

_Written 2026-12-27 from `src/f_meander/`, `package/javascript/f_meander.js` and the bench runs._

## What it does

One closed line that grows where a picture is bright and shortens where it is dark, and never crosses itself. In the light it has more and more
length to fit into the same space, so it folds into a meander that fills the bright shape. It is a line to look at, and its inside is a mask
with a hard edge for other modules.

With nothing patched it follows two slow lights of its own. Patch a picture and it follows that instead; there is no switch to set. Large bright
shapes on a dark ground work best.

## Inlets

| Inlet | What |
|---|---|
| 0 | Control messages. A texture patched here is ignored |
| 1 | The picture (optional), read as brightness |

## Outlets

| Outlet | What |
|---|---|
| out0 | The line, white over black |
| out1 | Mask, gray: white inside the line, black outside |

Bypass makes both outlets black and stops the line where it is.

## Controls

| Control | Message | What it does |
|---|---|---|
| Grow | `grow 0-0.2` | How quickly the line lengthens where the picture is bright |
| Shrink | `shrink 0.001-0.3` | How quickly it shortens where the picture is dark |
| Level | `level 0-1` | The brightness where the picture changes from shrinking the line to growing it |
| Speed | `speed 0-4` | Growth steps a frame, in whole numbers. 0 holds the line still |
| Stiff | `stiffness 0-0.3` | How much the line resists bending. Low is crinkled |
| Width | `width 1-60` | How wide the line is drawn, in pixels of a frame 720 high |
| Spacing | `spacing 24-90` | How far the line keeps from itself, in the same pixels. A change starts over |
| Restart | `restart` | Starts a small ring in the brightest part of the picture |

Defaults: Grow .03, Shrink .05, Level .5, Speed 1, Stiff .3, Width 10, Spacing 36.

`timing 1` prints the script's time per frame and the number of points to the Max console every 5 seconds; `timing 0` stops it.

## How it works

The line is a ring of points. Each step, every point is pushed away from the others nearby, held to its two neighbors, and pulled a little toward
the middle of them. Where the picture is bright, new points are put into links; where it is dark, points are taken out. The push keeps strands
apart, so the line has to bend to make room, and it cannot pass through itself.

A ring that has almost no light and few points left drifts toward the nearest lit area with room for it.

A script does this. It writes the line as triangles carrying each link's ends, from which a shader draws soft edges, and writes a fan of
triangles from the middle of the frame. A pixel covered an odd number of times by the fan is inside the line, which gives the mask.

For the picture, the average brightness of each cell in a grid 64 cells on the long side is measured on the graphics card and read back.

## Notes and limits

- **One line per copy.** For two, use two copies; they do not see each other and will cross.
- **At most 3,000 points.** Past that growth waits and the panel says so. Raise Spacing.
- **Stiffness stops at 0.3.** Above it a tightly packed line buzzes.
- **A change of Spacing or of frame shape starts over;** a change of size does not.
- **The mask has a hard edge** and follows the line's middle, so half the line's width is outside it.
- **It answers a picture a frame or more late,** because the brightness is read back.
- **Speed multiplies the script's work.**
- **Cost** in Max: at 2,000 points and Speed 1 the script takes 3.5 to 3.8 ms per frame, and at 3,000 points it holds 60 frames a second. The
  three shaders take at most about 2.7 ms at 1080p, not counting the drawing of the two meshes.

## References

- Differential growth of a curve: a widely used generative technique, written from memory. No paper or code was consulted.

## Provenance

- **Used:** differential growth (neighbors held, others pushed away, points added and removed), from model memory (2026-12-21), not checked
  against a source. The lines are drawn with the package's `f_lines.js`, shared with `f_crack` and `f_branch`.
- **License and notices:** none needed; no code or constants taken.
- **Ours:** growth and shrinking steered by a picture, the drift of a starved ring, the inside mask, every constant, the script and the
  codeboxes.
- **How known:** recorded at the time, in `.specify/stable/f_meander/spec.md` and `ideas/growing_line.md`.

## Sources

- `.specify/stable/f_meander/spec.md`, "Sources", and `ideas/growing_line.md`. Took: mechanism, limits.
