---
theme: simulation
status: concept
checked: 2026-12-17
summary: Bismuth hopper-crystal generator: square stepped terraces from seeds, with a height outlet colored like oxide film. Concept only; nothing built.
axes: matter, field
needs: P-pattern-gen
---

# Bismuth crystals

_History: 2026-12-17, Claude with Matt in chat, while looking at `f_sandpile`, whose straight ridges and nested
diamonds prompted the question of whether a bismuth look is its own generator. Written offline; nothing looked
up, built, run or seen in Max._

## Gist

Probably its own generator. The look is two separable things:

- **Shape: hopper growth.** A crystal's edges grow faster than its faces, leaving square pits that step inward
  like staircases, with several crystals cut into one another at different sizes and heights.
- **Color: thin oxide film.** The rainbow follows the film's thickness. In pictures of bismuth it tends to change
  from step to step (from memory, not checked against a source).

So the generator would put out **height** (and perhaps a crystal id), and color would be a separate stage or a
second outlet.

## Two ways to make the shape

| Route | What it is | For | Against |
|---|---|---|---|
| Procedural (leaning) | seed points; square distance from each, cut into steps; the nearest or tallest crystal wins | stateless, cheap, every control immediate, can be driven by textures | growth is animated, not emergent |
| Growth simulation | a crystal grows cell by cell from seeds, faster at corners and edges | organic collisions and defects | stateful, slow to fill a frame, needs tuning before it looks right |

The leaning toward procedural is Claude's, not a decision of Matt's.

## Controls that might matter (a first guess)

Seed count or a seed texture; step width; pit depth; rotation per crystal (or from a vecfield); growth phase, so
the terraces can crawl; square versus spiral steps; color offset and cycles per step.

## What already overlaps

No f_ module or Vsynth module was found that does this (searches of `docs/max-reference/jit_fx.md`,
`jit_fx_vs_ideas.md`, `docs/f-reference/module-inventory.md` and `docs/vsynth-reference/module-inventory.md`
for crystal, thin-film, iridescence, terrace and Voronoi terms; not a full read).

- `ge.pattern` (jit.fx) makes Voronoi and Delaunay cells: seeded cells, but no square metric or steps (from the
  one inventory line; the shader was not read).
- `dendrites_fractal_growth.md`: crystal growth too, but branching (Reiter, DLA). A growth-simulation route would
  share its machinery.
- `thin_film.md` and `spectral_rainbow_colormap.md`: the color half. A thickness-to-color map built for either
  would serve this.
- `f_sandpile`: straight ridges and nested diamonds, but its lines come from toppling, not from steps of height,
  so clean terraces are not expected (inferred). Its heights into a color map is a cheap look to try first.

No grade in `jit_fx_vs_ideas.md` changes.

## Gates touched

`P-pattern-gen` (further generators). `f_sandpile` is the one in progress.

## Open questions

- Procedural or growth simulation?
- Color inside the module, or only height out and color downstream?
- Should a picture choose where crystals sit, how big they are, or their color?
- What do real hopper crystals do that square distance alone misses? Look at photographs and read on hopper
  growth before specifying.

## Sources

- Chat of 2026-12-17 (Matt and Claude) and `f_sandpile` seen live by Matt the same day.
- Model memory, not checked: hopper growth, oxide-film interference color, square (Chebyshev) distance cut into
  steps as a way to draw terraces. Took: idea.
- The f_ and jit.fx reference docs and `ideas/` notes named above. Took: nothing beyond the overlap check.
