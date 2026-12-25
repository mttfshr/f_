# f_sandpile

**Type:** Generator with memory (two outlets): a grid of cells with one float32 texel each, four optional textures
**Status:** Built 2026-12-17 and tuned live with Matt the same day. Codebox bench 9/9
(`tests/logs/20261217-113208-bench.log`): at most 2.2 ms at 1080p with 256 cells, 5.3 ms at one cell per pixel
(upper bounds, hold copy not included). Module contract bench 2/2
(`tests/logs/20261217-114324-bench.log`). Panel name: Sandpile.

_Written 2026-12-17 from `src/f_sandpile/` and `.specify/stable/f_sandpile/`._

## What it does

Grains are dropped on a square grid. A cell that holds four or more topples: it gives one grain to each of its
four neighbors for every four it holds, which may tip them over in turn. Grains that cross the edge are lost. Most
drops do nothing; some set off avalanches that cross the whole frame. Where the sand is nearly level an avalanche
draws straight ridges and hatching; rain roughens that into speckle.

## Inlets

All four textures are optional.

| Inlet | What |
|---|---|
| 0 | Rain map, and the control messages: brighter areas get more grains, black none |
| 1 | Threshold image: brighter cells topple in larger lumps (up to 3 times as much), so the picture shows in the sand |
| 2 | Mask: below half brightness is outside the pile. No drops, grains that go in are lost, black on both outlets |
| 3 | Vecfield: topplings send more grains the way it points (the wind). Without one there is no wind |

A dark area of a rain map drops its grains nowhere, so the total falls; raise Rain to make up.

## Outlets

| Outlet | What |
|---|---|
| out0 | Grain heights as gray, white at the fullest stable cell. With Decay, quiet cells fade |
| out1 | Topplings: full where a cell has just toppled, then a fading trail |

Bypass is black on both; the grid keeps running underneath.

The two pair well downstream: out0 as the picture, and out1, the events, driving a color, warp or blend module.

## Controls

| Control | Message | What it does |
|---|---|---|
| Start | `start 0-3` | Random, Empty, Level 2, Level 3; takes effect at the next reset, and in cells that start over |
| Rain | `rain 0-1` | Grains per generation over the whole grid, `64 x rain^3` (0.4 is about 4); 0 drops none |
| Speed | `speed 0-240` | Generations per second, at most four per frame; 0 holds |
| Depth | `depth 0-1` | How far the threshold image raises the lumps; nothing without one |
| Spread | `spread 0-1` | Where grains land: 0 the middle cell, 1 anywhere (default), between inside a circle |
| Wind | `wind 0-1` | Strength of the vecfield on inlet 3 (default 1) |
| Leak | `leak 0-1` | Moving grains vanish with chance `0.1 x leak^2`, which shortens avalanches |
| Cells | `cells 1-3840` | Square cells across the width, up to one per render pixel; a change restarts the grid |
| Trail | `trail 0-1` | Share of the out1 trail kept each generation: 1 never fades |
| Decay | `decay 0-1` | Cells that stop toppling fade out of out0, then start over; 0 off (default) |
| Reset | `reset` | Clear the grid and trail and begin from Start |

**Decay.** A quiet cell loses `0.1 x decay^2` of what is left each generation. Once it has faded below one gray
step it starts over, once, with the sand Start names. Below about 0.12 no cell stays quiet long enough for that
(the count stops at 4095). A cell that has never toppled counts as quiet longest, so with Decay up a reset begins
dark and avalanches paint it in.

## Things to try

- A vortex or other vecfield into inlet 3: avalanches streak along it, in its direction on screen.
- Start on Level 3, then `reset` from a slow `metro`: straight branching, renewed before rain roughens it.
- Spread 0 with Start on Empty: the symmetric fractal grows from the middle.
- A video in inlet 1 with Depth up; a shape in inlet 2 to fence the pile in.
- Start on Level 2 with Decay near 0.8. In an offline sim it thinned over minutes to large geometric shapes
  (not tried in Max).

## Limits and dead screens

- At most four generations per frame.
- With Rain at 0 the running avalanches finish and then nothing moves.
- Rain roughens a level start: in an offline sim the straight lines were gone by about 6,000 generations.
- With a mostly black rain map, mask or a small Spread, expect little or nothing where grains do not reach.
- Cost grows with the grid. At 1080p the upper bound is 2.2 ms with 256 cells, at the library's 2 ms target or a
  little over, and 5.3 ms at one cell per pixel. These are bounds, not exact timings.
- Trail near 1 is cut short where a faded cell starts over.

## References

- The Abelian sandpile (Bak, Tang and Wiesenfeld; Dhar) and self-organized criticality. Classical, from model
  memory, not checked.

## Provenance

- **Used:**
  - The Abelian sandpile and its toppling rule: from model memory, not checked.
  - A modular cubing hash for the random draws: standard technique, from model memory, not checked.
  - The hold and step loop, the clock and the square cells follow `f_ca` and `f_rulerow` (our own code).
- **License and notices:** none needed; no code or constants taken.
- **Ours:** the codeboxes; lump sizes from an image, the mask, the wind from a vecfield, leak, Spread, level
  starts, Decay and start over. The extensions were designed with Matt, 2026-12-17; we have not checked whether
  others have published the same ones.
- **How known:** recorded at the time (2026-12-17).
