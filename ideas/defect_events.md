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

## A route: a tracker in v8 (added 2026-12-21)

_Claude with Matt in chat, offline; nothing run in Max. Inferred unless marked. Idea list: `beyond_pix.md`._

Matching defects between frames is a list problem, which suits `v8`. Take this frame's positions, pair each with the nearest from the last frame that has the same sign, and what is left over is a birth or a death. Outputs: a bang with position and sign for each event, and an ID that follows each defect while it lives.

**What is missing:** `f_singularities` draws marks and sends a count, but not positions. Either its marks are read back and located on the CPU (`cv.jit.label` with `cv.jit.blobs.centroids` is one route; its 8-bit coordinates may be too coarse, see `docs/max-reference/cv_jit.md`), or it gains a list outlet.

**Tracking question:** `field_object_bridge.md` question 3 records that identity has not been needed so far. The cheap test is births and deaths only, since the count's up and down bangs already give part of that.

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
- Addition of 2026-12-21: Matt and Claude, chat (`beyond_pix.md`); object names from the installed Max 9.2.0 refpages, digests only. License: not checked. Took: idea.
