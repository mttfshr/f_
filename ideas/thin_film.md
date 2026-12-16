---
theme: simulation
status: concept
checked: 2026-12-15
summary: A draining soap film: thickness is advected, drains and evaporates, and color comes from interference thickness. Partly a chain (fluid advection plus a thickness-to-color map); the drain and burst dynamics are missing.
axes: emergent, medium, field
---

# Thin film

_History: 2026-12-15, Claude with Matt in chat. Split out of `gap_area_module_ideas.md` the same day so each idea shows on the idea map (Matt). Written offline from model memory; nothing was built, run or seen in Max. The grade below is inferred from module descriptions, not tried._

## Gist

A draining soap film: thickness is advected, drains and evaporates; color comes from interference thickness.

**Gap cell (axis space):** emergent at the medium stage. See `axis_placements.md`.

**Chain test: partial (inferred).** What a chain covers, what is missing: `f_vf_fluid` and `f_vf_advect` move a field. Missing: the thickness-to-spectrum color map (`spectral_rainbow_colormap.md`; no jit.fx object does it) and the drain and burst dynamics.

## What already overlaps

See the chain-test line above, and the "What already overlaps" section of `gap_area_module_ideas.md` for what was checked in `jit_fx.md`, `jit_fx_vs_ideas.md` and `module-inventory.md`. Related notes: `spectral_rainbow_colormap.md`, `phenomena_survey.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Is a chain really not enough? The grade is inferred, not tried in Max.

## Sources

- Matt, chat 2026-12-15: the spitball rounds and the chain-test bias. Origin of the idea list: `gap_area_module_ideas.md`.
- Model memory, not checked: the physical or mathematical mechanism named above, described in this note's own words from recollection.
