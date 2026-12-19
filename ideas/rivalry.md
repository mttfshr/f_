---
theme: simulation
status: built
checked: 2026-12-17
summary: Two pictures compete per point with mutual inhibition and slow adaptation: flipping patches and dominance waves, a regime dial from blend to stuck. Built as f_rivalry.
axes: derived, emergent, percept, field
---

# Rivalry

_History: 2026-12-15, Claude with Matt in chat. Split out of `gap_area_module_ideas.md` the same day so each idea shows on the idea map (Matt). Written offline from model memory; nothing was built, run or seen in Max. The grade below is inferred from module descriptions, not tried._

_Addendum 2026-12-17: built as `f_rivalry` (`docs/f-reference/f_rivalry.md`, `.specify/stable/f_rivalry/`)._

## Gist

A mixer of two textures with adaptation and mutual inhibition: dominance flips in patches and waves of dominance travel; a noise versus adaptation dial runs from blend through alternation to stuck.

**Gap cell (axis space):** percept, emergent; regime dial in a processor; events. See `axis_placements.md`.

**Chain test: new (inferred).** Why a chain does not do it: Local coupling plus per-pixel adaptation plus a threshold in one feedback loop; a chain would have to be wired by hand from many pieces (partial at best).

## What already overlaps

See the chain-test line above, and the "What already overlaps" section of `gap_area_module_ideas.md` for what was checked in `jit_fx.md`, `jit_fx_vs_ideas.md` and `module-inventory.md`. Related notes: `f_adapt.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Is a chain really not enough? The grade is inferred, not tried in Max.

## Sources

- Matt, chat 2026-12-15: the spitball rounds and the chain-test bias. Origin of the idea list: `gap_area_module_ideas.md`.
- Model memory, not checked: the physical or mathematical mechanism named above, described in this note's own words from recollection.

_2026-12-18: a follow-up on what it could do beyond a mask, hybrid percepts and a wave vecfield, is in `rivalry_beyond_the_mask.md`._
