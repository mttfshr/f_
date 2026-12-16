---
theme: simulation
status: concept
checked: 2026-12-15
summary: Compare frames of an f_cgl or f_nematic field and send a message on each defect birth and death, to drive audio or control. Needs defect matching between frames and a CPU readback path.
axes: derived, signal-analyze, object
needs: P-cores-sibling-reader
---

# Defect events

_History: 2026-12-15, Claude with Matt in chat. Split out of `gap_area_module_ideas.md` the same day so each idea shows on the idea map (Matt). Written offline from model memory; nothing was built, run or seen in Max. The grade below is inferred from module descriptions, not tried._

## Gist

Compare frames of an `f_cgl` or `f_nematic` field and send a message on each defect birth and death, to drive audio or control.

**Gap cell (axis space):** field to events (axis 11). See `axis_placements.md`.

**Chain test: partial (inferred).** What a chain covers, what is missing: `f_singularities` draws the defects as marks. Missing: matching defects between frames and a CPU readback path (precedent: `f_util_profile`). Notes: `point_readers_downstream.md`, `P-cores-sibling-reader`.

## What already overlaps

See the chain-test line above, and the "What already overlaps" section of `gap_area_module_ideas.md` for what was checked in `jit_fx.md`, `jit_fx_vs_ideas.md` and `module-inventory.md`. Related notes: `point_readers_downstream.md`, `f_defects_spike.md`.

## Gates touched

`P-cores-sibling-reader` (a CPU reader for field features).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Is a chain really not enough? The grade is inferred, not tried in Max.

## Sources

- Matt, chat 2026-12-15: the spitball rounds and the chain-test bias. Origin of the idea list: `gap_area_module_ideas.md`.
- Model memory, not checked: the physical or mathematical mechanism named above, described in this note's own words from recollection.
