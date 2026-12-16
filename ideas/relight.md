---
theme: simulation
status: concept
checked: 2026-12-15
summary: Treat luma as a height map and add a movable authored light. A gradient plus a shading blend does most of it; the risk is that it reads as an emboss filter unless the light motion carries it.
axes: derived, light, field
---

# Relight

_History: 2026-12-15, Claude with Matt in chat. Split out of `gap_area_module_ideas.md` the same day so each idea shows on the idea map (Matt). Written offline from model memory; nothing was built, run or seen in Max. The grade below is inferred from module descriptions, not tried._

## Gist

Treat luma as a height map and add a movable authored light.

**Gap cell (axis space):** authored light on a plain texture. See `axis_placements.md`.

**Chain test: partial (inferred).** What a chain covers, what is missing: `f_vf_fieldmap` (gradient) plus a shading blend, or `f_lens`'s emboss. Risk: reads as an emboss filter unless the light motion carries it (Matt's sensibility, `media_artifacts_map.md`).

## What already overlaps

See the chain-test line above, and the "What already overlaps" section of `gap_area_module_ideas.md` for what was checked in `jit_fx.md`, `jit_fx_vs_ideas.md` and `module-inventory.md`. Related notes: `media_artifacts_map.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Is a chain really not enough? The grade is inferred, not tried in Max.

## Sources

- Matt, chat 2026-12-15: the spitball rounds and the chain-test bias. Origin of the idea list: `gap_area_module_ideas.md`.
- Model memory, not checked: the physical or mathematical mechanism named above, described in this note's own words from recollection.
