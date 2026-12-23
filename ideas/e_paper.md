---
theme: simulation
status: concept
checked: 2026-12-22
summary: A bistable-pigment display stage with partial updates, so ghosts of earlier frames remain; a drive-time dial is the regime control. Passes offline, and no chain of ours matches it. Spec drafted 2026-12-22. Not built.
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

## Offline test (2026-12-22)

_Claude, offline NumPy, 2026-12-22: `ideas/picture_materials_spike.py`, 320 x 180, one made-up clip (no real video); limits written before the first run. Clip, picture left and result right: `scratch/experiments/picture_materials/epaper.mp4` (local, gitignored). Equations from model memory. Nothing in Max; Matt has not judged the look._

- **Passes every limit, first settings:** simple filters explain 49% (limit under 80%), contrast 0.58, still remembers a different past 2 s after a cut (0.30, limit 0.10), follows the picture (1.08).
- **What it looks like:** two tones with grain. A moving disc leaves rings, and after a cut to dark the old scene stays as a gray ghost until something passes over it.
- **Cheapest of the set:** no neighbor reads, one step per frame, five refreshes a second.
- **Risk (Claude's reading):** the hard grain may read as a retro display filter. A chain of `f_dynamics` and a threshold was not compared directly, only a mix of linear filters.

## Second offline test (2026-12-22)

_Claude, offline NumPy, 2026-12-22: `ideas/picture_materials_followup.py`; limits written before the first run. Method from model memory. Nothing in Max; Matt has not judged the look._ Spec: `.specify/f_epaper/spec.md`.

- **A chain does not do it.** A threshold followed by attack and release, at its best settings, explains 49% of the result; slew then threshold 36%; holding five frames a second 30%.
- **Drive sets the ghost:** contrast left 2 s after a cut to black is about 0.34 at 1 to 3 pulses, 0.14 at 8 and 0.02 at 12. A full refresh clears it all.
- **Grain can go:** without it the result keeps its ghosts and rings and looks less like a filter (Claude's reading of stills).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Is a chain really not enough? The grade is inferred, not tried in Max.

## Sources

- Matt, chat 2026-12-15: the spitball rounds and the chain-test bias. Origin of the idea list: `gap_area_module_ideas.md`.
- Model memory, not checked: the physical or mathematical mechanism named above, described in this note's own words from recollection.
