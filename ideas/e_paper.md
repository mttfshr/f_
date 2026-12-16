---
theme: simulation
status: concept
checked: 2026-12-15
summary: A bistable-pigment display stage with partial updates, so ghosts of earlier frames remain; a drive-time dial is the regime control. A chain gives a ghosting look but not the update physics.
axes: derived, display, field
---

# E-paper

_History: 2026-12-15, Claude with Matt in chat. Split out of `gap_area_module_ideas.md` the same day so each idea shows on the idea map (Matt). Written offline from model memory; nothing was built, run or seen in Max. The grade below is inferred from module descriptions, not tried._

## Gist

Bistable pigment particles with partial updates, so ghosts of earlier frames remain; a drive-time dial is the regime control.

**Gap cell (axis space):** stateful display stage. See `axis_placements.md`.

**Chain test: partial (inferred).** What a chain covers, what is missing: `f_dynamics` (Slew, Gate, per-pixel temporal) plus a threshold gives a ghosting look. Missing: partial-update physics (bistable states, drive-time dependent switching). Least covered by any note.

## What already overlaps

See the chain-test line above, and the "What already overlaps" section of `gap_area_module_ideas.md` for what was checked in `jit_fx.md`, `jit_fx_vs_ideas.md` and `module-inventory.md`. Related notes: `f_lc_panel.md`, `media_artifacts_map.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Is a chain really not enough? The grade is inferred, not tried in Max.

## Sources

- Matt, chat 2026-12-15: the spitball rounds and the chain-test bias. Origin of the idea list: `gap_area_module_ideas.md`.
- Model memory, not checked: the physical or mathematical mechanism named above, described in this note's own words from recollection.
