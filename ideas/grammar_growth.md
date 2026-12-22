---
theme: simulation
status: concept
checked: 2026-12-21
summary: Rewrite rules (L-systems) drawn as strokes: branching forms from a short rule string. A line-drawing cousin of f_substitution. Concept.
axes: authored, signal-generate, object
---

# Grammar growth

_History: 2026-12-21, Claude with Matt in chat, one of the 22 candidates in `beyond_pix.md` (Matt: "Capture all 22"). Written offline; nothing was built, run or seen in Max. Overlap grades are inferred from module descriptions._

## Gist

A short string is rewritten by rules over and over, then read as drawing moves: forward, turn, branch. Small rule changes give very different plants, coastlines and space-filling curves.

## How it might work (inferred)

- `jit.linden` interprets a 1D char matrix as an L-system (refpage).
- `jit.turtle` draws such strings, but only through `lcd` or `jit.lcd`, and the refpage list marks `jit.lcd` deprecated. We would read the string in `v8` and draw with `beyond_pix.md` (the shared point and line renderer).
- Animate the angle or the depth, not the string, so the form bends instead of jumping.

## What already overlaps

- `f_substitution`: also a tiny rule expanding at every level, but into grid blocks computed per cell. This makes strokes with branches.
- `field_object_bridge.md` section D lists grammars and rewriting as an unwritten stub.
- jit.fx: nothing found.

## Gates touched

The constitution's codebox-first rule has exceptions for scatter and for reads a pix cannot do. A finished module here may need another; Matt's call. `G-menu` applies to any built module.

## Open questions

- Would typed rules be playable, or is a menu of examples the real interface? `f_bitfield` offers both.
- Does it escape the stock fractal-plant look?

## Sources

- Matt and Claude, chat 2026-12-21; the list and its reasoning are in `beyond_pix.md`.
- Max 9.2.0 refpages (Cycling '74), installed `docs/refpages/` and bundled packages: `jit.linden`, `jit.turtle`, `v8`, read 2026-12-21 (digest and description only). License: not checked. Took: idea.
- `docs/f-reference/module-inventory.md`, `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md`, read 2026-12-21 for overlap. Took: nothing.
- L-systems and turtle drawing: from model memory, not checked.
