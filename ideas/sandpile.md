---
theme: simulation
status: built
checked: 2026-12-17
summary: Abelian sandpile with rain, lump, mask and wind inputs, built as f_sandpile and tuned live with Matt.
axes: emergent, matter, field
---

# Sandpile

_History: 2026-12-15, Claude with Matt in chat. Split out of `gap_area_module_ideas.md` the same day so each idea shows on the idea map (Matt). Written offline from model memory; nothing was built, run or seen in Max. The grade below is inferred from module descriptions, not tried._

_Addendum 2026-12-17: built as `f_sandpile` (`docs/f-reference/f_sandpile.md`, `.specify/stable/f_sandpile/`). The text
below predates the build._

## Gist

Abelian sandpile: grains drop, cells over a threshold topple to neighbors, avalanche sizes follow a power law. An image or map sets where grains fall.

**Gap cell (axis space):** emergent, bursts (axis 11). See `axis_placements.md`.

**Chain test: new (inferred).** Why a chain does not do it: Conservation and toppling is an iterated nonlinear redistribution; `conway` is Life only (`jit_fx_vs_ideas.md`, `f_ca` row).

## What already overlaps

See the chain-test line above, and the "What already overlaps" section of `gap_area_module_ideas.md` for what was checked in `jit_fx.md`, `jit_fx_vs_ideas.md` and `module-inventory.md`. Related notes: `f_ca.md`.

## Gates touched

`P-pattern-gen` (reopens when Matt wants another generator).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Is a chain really not enough? The grade is inferred, not tried in Max.

## Sources

- Matt, chat 2026-12-15: the spitball rounds and the chain-test bias. Origin of the idea list: `gap_area_module_ideas.md`.
- Model memory, not checked: the physical or mathematical mechanism named above, described in this note's own words from recollection.
