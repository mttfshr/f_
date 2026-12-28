---
theme: simulation
status: research
checked: 2026-12-22
summary: One closed curve that keeps lengthening while avoiding itself, so it folds into coral or brain-like shapes. Differential growth. Offline 2026-12-22: fast and stable, and with shrinking in the dark it keeps moving. A scratch patch in Max follows his image well and Matt likes it (live). Spec drafted: .specify/stable/f_meander/.
axes: emergent, matter, object
---

# Growing line

_History: 2026-12-21, Claude with Matt in chat, one of the 22 candidates in `beyond_pix.md` (Matt: "Capture all 22"). Written offline; nothing was built, run or seen in Max. Offline test added 2026-12-22. Overlap grades are inferred from module descriptions._

## Gist

A curve is a chain of points. Points stay near their neighbors, push away from every other part of the line, and new points appear where the chain stretches. The line runs out of room and buckles into folds. A picture could set where it grows fast.

## How it might work (inferred)

- The chain lives in `v8`, with a spatial grid so each point checks only nearby ones.
- Drawing: `beyond_pix.md` (the shared point and line renderer).
- Growth rate, stiffness and spacing are the likely dials; a texture for growth rate needs a readback.

## Offline test (Claude, Node, 2026-12-22; nothing in Max)

`scratch/lines/grow.js`, stills in `scratch/lines/grow_sheet.png` (local, gitignored). Limits set before the first run: a growth step of at most 4 ms at 2,000 points; no self-crossing and no flying apart over a few thousand steps; then Matt judges the shapes.

- **Speed, pass:** 0.37 ms per step at 2,000 points, 0.94 ms at 4,000 (median), neighbor checks included. Max's `v8` is not measured.
- **Self-crossing, pass:** none in seven settings, three seeds each, 4,000 steps, checked every 50 (the counter finds a test figure eight).
- **Stability, pass on the second version:** the first overshot, buzzed at its speed limit and pushed points out of the frame. Fixed by softening the push where the line is crowded, stopping stretched links from splitting there, and a hard frame edge. Stiffness 1.0 still buzzes; 0.3 and 0.1 settle. The limit in between is not found.
- **Point count:** lanes about 30 px apart filled a 1280 x 720 frame, and most runs reached the test's cap of 6,000 points. The line renderer was timed in Max only to 3,000 segments, so a full frame needs wider lanes or longer links.
- **Shape (Claude's reading, Matt's call):** while growing it is an island with lobes, unlike the library's fields. Once the frame is full it is a still maze, close to `f_gs` Maze. A picture (two bright blobs) steers the outline.

## Grow and shrink (Claude, Node, 2026-12-22; nothing in Max)

Matt: "Try grow-and-shrink". Points split where a picture is bright and drop out where it is dark. `scratch/lines/breathe.js`, clip `grow_shrink.mp4` (local, gitignored). Limits set before the first run, over 12,000 steps and three seeds: layout changes at least 20% every 300 steps, at least 3 times denser in bright than dark, no crossings, nothing outside, at most 3,000 points and 4 ms per step. No tuning after the first run.

| Picture | Least change | Least density ratio | Points | |
|---|---|---|---|---|
| Two discs orbiting | 78% | 5.5 | 797 to 1,169 | pass |
| One disc swelling and shrinking | 46% | 6.0 | 82 to 2,181 | pass |
| One still disc | 47% | 9.1 | 1,011 to 1,205 | pass: it keeps circulating |
| Bars drifting across | 16% | 0.0 | 40 to 1,525 | fail |
| A disc that jumps | 0% | 0.0 | 31 to 723 | fail |

- No crossings and nothing outside in any run; at most 0.27 ms per step (median). Lanes were 36 px, links 12 px.
- **Why the two fail:** the line grows only into light it already touches. When the light leaves, it shrinks to a small ring and waits; it does not find new light.
- **Possible fixes, not tried:** start a new ring in the brightest place (gives up "one line"); let a starved ring drift toward light; or keep a small growth rate in the dark.

## In Max (2026-12-22)

`scratch/lines/growing_line.maxpat`, made by `build_growing.py` (local, gitignored): the growth script in `v8`, drawn with the tents and cones of `beyond_pix.md`, following a 64 x 36 readback of two orbiting discs or any texture.

- **Matt, live:** "it's really great! yes it follow my image well". Asked whether it is good to play or only to watch, he did not separate the two.
- **Speed in his run** (read by Claude from the patch's own log, `growing_result_1.txt`, 30 s averages): the growth step took 0.8 ms at up to 1,028 points, 5 to 10 ms while the count was mostly 800 to 1,900, and 14 ms at 3,000, where a frame took 25.6 ms (39 fps). That is over the 4 ms limit. Drawing script at most 2.2 ms. No crossings.
- **Cause and fix (Claude, offline):** the per-point loops read script globals, including `Math`. Run as a top-level script in Node, the step took 9.1 ms at 2,500 points, and 0.7 ms with those held in locals; same math, and the same 60 s simulated run gives an identical summary. The earlier Node timings missed it because a Node module does not have this cost. **Fixed version, his second run (`growing_result_2.txt`):** 0.9 and 1.8 ms in the last two windows, which reached 3,000 points, but 5.7 to 6.5 ms in four earlier ones at 750 to 1,800, cause not known. Frames averaged 16.7 to 17.8 ms.

Spec: `.specify/stable/f_meander/spec.md` (2026-12-22). The scripts named above under `scratch/lines/` are copied to `.specify/stable/f_meander/spike/`.

## What already overlaps

- `f_ks`, `f_gs` and `f_wc` make labyrinths as fields. Here the line has an identity: it never breaks or merges, and it could carry a dash or a color along its length.
- `morphogenesis_growth.md` covers Turing patterns, phyllotaxis and venation, not this.
- jit.fx: nothing found.

## Gates touched

The constitution's codebox-first rule has exceptions for scatter and for reads a pix cannot do. A finished module here may need another; Matt's call. `G-menu` applies to any built module.

## Open questions

- Does it look different enough from the labyrinths f_ already makes?
- How fast a ring left in the dark drifts toward the light (Matt, 2026-12-22: it drifts slowly, it does not restart).
- Why some stretches of the fixed script's run were slow in Max.

## Sources

- Matt and Claude, chat 2026-12-21; the list and its reasoning are in `beyond_pix.md`.
- Max 9.2.0 refpages (Cycling '74), installed `docs/refpages/` and bundled packages: `v8`, `jit.gl.mesh`, read 2026-12-21 (digest and description only). License: not checked. Took: idea.
- `docs/f-reference/module-inventory.md`, `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md`, read 2026-12-21 for overlap. Took: nothing.
- differential growth of a curve: from model memory, not checked.
