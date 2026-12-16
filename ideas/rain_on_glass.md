---
theme: simulation
status: concept
checked: 2026-12-15
summary: Drops nucleate, grow, coalesce and run down a pane, each refracting the scene as a small lens. Needs object state with merging, which no module has. Concept.
axes: emergent, camera, object
---

# Rain on glass

_History: 2026-12-15, Claude with Matt in chat. Split out of `gap_area_module_ideas.md` the same day so each idea shows on the idea map (Matt). Written offline from model memory; nothing was built, run or seen in Max. The grade below is inferred from module descriptions, not tried._

## Gist

Drops nucleate, grow, coalesce and run down; each drop refracts the scene as a small lens.

**Gap cell (axis space):** emergent objects at the camera stage, with state. See `axis_placements.md`.

**Chain test: new (inferred).** Why a chain does not do it: Needs object state with coalescence. `f_particles` moves a fixed crowd under a field and has no merging; `f_lens` is static.

## What already overlaps

See the chain-test line above, and the "What already overlaps" section of `gap_area_module_ideas.md` for what was checked in `jit_fx.md`, `jit_fx_vs_ideas.md` and `module-inventory.md`. Related notes: `f_lens.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Is a chain really not enough? The grade is inferred, not tried in Max.

## Sources

- Matt, chat 2026-12-15: the spitball rounds and the chain-test bias. Origin of the idea list: `gap_area_module_ideas.md`.
- Model memory, not checked: the physical or mathematical mechanism named above, described in this note's own words from recollection.
