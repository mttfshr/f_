# f_ca

**Type:** Generator with memory (two outlets): a grid of cells with one float32 texel each, one optional texture
**Status:** Built 2026-12-17. Life, Ising and forest fire each seen working by Matt, live, 2026-12-17 (controls not
itemized). Codebox bench 10/10 with the full-size grid and Decay (`tests/logs/20261217-093529-bench.log`): about
1.2 ms at 1080p with 256 cells, 2.2 ms at one cell per pixel (upper bounds, hold copy not included). Module
contract bench not run. Panel name: Cell Grid.

_Written 2026-12-17 from `src/f_ca/` and `.specify/stable/f_ca/`._

## What it does

Cells on a square grid are all updated from their neighbors once per generation. The Rule menu picks the kind:

- **Life family** (Life, HighLife, Day & Night, Seeds, Maze): a cell is on or off; how many of its eight
  neighbors are on decides whether it is born or stays.
- **Ising:** each cell is a spin that tends to agree with the four beside it, against a temperature that shakes it.
  Cold makes large growing domains, the critical temperature makes patches of all sizes, hot is noise.
- **Forest fire:** empty, tree, burning. Trees grow at random, lightning lights them, and a tree catches from a
  burning cell on one of its four sides.

## Outlets

| Outlet | What |
|---|---|
| out0 | The cells: on is white. Forest fire: empty black, tree mid gray, burning white. With Decay, cells that stay put fade out |
| out1 | The trail: full where a cell is on (forest: burning), then fading. A gray image with a tail |

Bypass is black on both; the grid keeps running underneath.

## Controls

| Control | Message | What it does |
|---|---|---|
| Rule | `rule 0-6` | Life, HighLife, Day & Night, Seeds, Maze, Ising, Forest fire |
| Noise / Temp / Grow | `a 0-1` | First shared dial; the label follows the rule (below) |
| (hidden) / Field / Lightning | `b 0-1` | Second shared dial |
| Speed | `speed 0-60` | Generations per second, at most one per frame; 0 holds |
| Cells | `cells 1-3840` | Square cells across the width, up to one per render pixel; a change restarts the grid |
| Trail | `trail 0-1` | Share of the trail kept each generation: 1 never fades, 0 leaves none |
| Decay | `decay 0-1` | Cells that stay as they are fade out on out0, losing `decay^3` of their brightness per generation; 0 off (default) |
| Density | `density 0-1` | Share of cells on (forest: trees) in a random start, at the next reset |
| Seed | `seed 0/1` | Random or Texture; takes effect at the next reset |
| Edge | `edge 0/1` | Wrap, or Off (nothing beyond the edges) |
| Reset | `reset` | Clear the grid and trail and start from the seed |

| Rule | `a` | `b` |
|---|---|---|
| Life family | Noise: chance an off cell turns on by itself, `a^3 x 0.01` | unused, dial hidden |
| Ising | Temp: `5a`; critical at 2.269, near `a` 0.45 | Field: `2b - 1`, 0.5 is none |
| Forest fire | Grow: `0.001 + 0.099 a^2` per empty cell per generation | Lightning: `b^4 x 0.0005` per tree |

The dials are shared, so a value carries over when the rule changes: Noise 0 becomes Temp 0.

Changing between Life-family rules keeps the grid. Changing to or from Ising or Forest fire restarts it.

**Texture inlet.** With Seed on Texture, a reset starts from the image: a cell is on (forest: a tree) where the
image is lighter than 0.5 luma. In Ising a patched image also adds `2 x luma - 1` to the field in each cell,
whatever Seed says, so light areas settle on and dark areas off. With nothing patched, both fall back.

## Things to try

- Life with Trail near 0.95, using out1 as the picture.
- A settled Life grid with a little Noise, or Seeds, which never settles.
- Ising: start cold and watch the domains grow, then raise Temp to 0.45.
- Ising with a slow video in the inlet: the domains follow the image without being it.
- Forest fire with a small Lightning; out1 into a color or warp module gives the fire fronts alone.

## Limits and dead screens

- At most one generation per frame.
- Decay is only what you see: a faded cell is still on, and the rules count it. A cell that blinks on and off
  counts as moving and stays bright. Turning Decay or Trail changes what is already on screen.
- The grid is `cells` across and enough rows to cover the render. Cells is capped at the render width. Cost grows
  with the grid; one cell per pixel at 1080p is a little over the library's 2 ms target.
- A change of the render's aspect changes the row count and stretches the running grid to it.
- Life can die out or freeze: Reset, or raise Noise.
- Forest fire with Lightning 0 fills with trees and stays. Grow never reaches 0, so a burned forest returns.
- Neighbor counts use one cell of distance; no typed birth / survive rules.
- A preset recalled with Seed Texture seeds at load, possibly before the texture arrives (inferred, as for
  `f_rulerow`; not tried).

## References

- Conway's Game of Life and the Life-like rules HighLife, Day & Night, Seeds and Maze; the Ising model with
  checkerboard updating and Onsager's critical temperature; the forest-fire model. Classical constructions, from
  model memory, not checked.
- The webgpgpu lessons by Michael Rule, https://github.com/michaelerule/webgpgpu, for the idea of a rule list and
  a trail beside the cells.

## Provenance

- **Used:**
  - webgpgpu at 5997061 (`games/lesson_11_game_of_life`, `lesson_13`, `lesson_17b`, `lesson_17c`,
    `lesson_23_ising`), https://github.com/michaelerule/webgpgpu, read through the idea note's summary, 11, 17b and
    23 opened in part: the list of rules and the trail beside the cells (idea only). Compared 2026-12-17 with the
    Life, Life-trail and Ising pages: their Ising updates every cell at once at a fixed temperature and counts the
    cell itself, and their trail is a decayed neighbor average; ours does neither. No code or constants taken. The
    forest-fire page was not compared.
  - Life and its family rules, the Ising heat bath, checkerboard updating, the critical temperature and the
    forest-fire model: from model memory, not checked.
  - A modular cubing hash for the random draws: standard technique, from model memory, not checked.
  - The hold and step loop, the clock and the square cells follow `f_rulerow` (our own code).
- **License and notices:** none needed; no code or constants taken. webgpgpu's README states GPLv3 for its code.
- **Ours:** the codeboxes, the trail, the dial curves, the field from a texture, the shared dials.
- **How known:** recorded at the time (2026-12-17).
