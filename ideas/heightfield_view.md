---
theme: simulation
status: concept
checked: 2026-12-15
summary: Render a solver's scalar field as a lit 3D landscape. Max can do this natively; the f_ value would be a wrapper that follows the texture type. Feasibility in the pix chain is unknown.
axes: derived, display, field
---

# Heightfield view

_History: 2026-12-15, Claude with Matt in chat. Split out of `gap_area_module_ideas.md` the same day so each idea shows on the idea map (Matt). Written offline from model memory; nothing was built, run or seen in Max. The grade below is inferred from module descriptions, not tried._

## Gist

Render a solver's scalar as a lit 3D landscape.

**Gap cell (axis space):** dimensionality (outside the axes). See `axis_placements.md`.

**Chain test: partial (inferred).** What a chain covers, what is missing: Max can do this natively (`jit.gl` objects); the f_ value would be a wrapper that follows the texture type. Feasibility in the pix chain is unknown.

## What already overlaps

See the chain-test line above, and the "What already overlaps" section of `gap_area_module_ideas.md` for what was checked in `jit_fx.md`, `jit_fx_vs_ideas.md` and `module-inventory.md`. Related notes: `f_ks.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Is a chain really not enough? The grade is inferred, not tried in Max.

## Sources

- Matt, chat 2026-12-15: the spitball rounds and the chain-test bias. Origin of the idea list: `gap_area_module_ideas.md`.
- Model memory, not checked: the physical or mathematical mechanism named above, described in this note's own words from recollection.
