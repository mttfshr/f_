---
theme: simulation
status: concept
checked: 2026-12-31
summary: Every core f_singularities finds becomes a vortex or source with dials for curl and convergence, following its core with no tracking. Route 1 passed Matt's live look 2026-12-31; only its blur is not yet a module.
axes: derived, signal-analyze, object
---

# Reader to force field (cores as controllable vortices)

_History: 2026-12-15, Claude with Matt in chat. Split out of `point_readers_downstream.md` (what a point reader can emit and ten downstream uses) so it shows on the idea map; the parent keeps the framing and the comparison. Written offline. Nothing here was built, run or seen in Max._

## Gist

Use 5 of the parent's ten (Force): each object pushes the rest of the field. Goal: every core found by `f_singularities` becomes a vortex or source whose curl and convergence are dials, each following its core because the marks are redrawn every frame. Route 0 (works today): `f_singularities` out0 into `f_vf_stamp` (Impulse = Swirl), the impulse into `f_vf_fluid`, then `f_vf_advect`; limits are one handedness for all marks and a vortex radius capped by the mark radius. The parent's section 3 holds Route 1 (a chain to check, or a small new module), a movement note and a NumPy spike plan (nothing run).

## What already overlaps

Read from the parent only; not re-checked against `docs/f-reference/module-inventory.md`. The parent's own overlap check is in its first section, and its claims are inferred, nothing run. Related notes: `f_singularities.md`, `f_vf_stamp.md`, `f_vf_fluid.md`, `f_peaks_spike.md`.

## Gates touched

None. `P-cores-sibling-reader` was listed here until 2026-12-22, but that gate is about peaks in scalar fields, and this uses cores, which `f_singularities` already reads.

## Offline test (2026-12-22)

_Claude, offline NumPy, 2026-12-22: `ideas/point_field_spike.py`; limits written before the first run. Nothing in Max._

Route 1 (marks, blur, `f_vf_fieldmap` at `rotate` 90) gives each core a clean vortex, with opposite spin on opposite charges. It needs no new module. `f_vf_fieldmap` stretched the field on wide frames; fixed the same day. Table and limits: `point_readers_downstream.md`, "Tier 1 result".

## Live test (2026-12-31)

Route 1 ran in Max (`scratch/dots/look5.maxpat`) with a blur written for the test patch, and passed Matt's look. Details: `point_readers_downstream.md`, sections 2 and 3. The "nothing tried" lines here date from before it.

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Where the blur comes from: a small dots-to-field module, or an existing blur.

## Sources

- `point_readers_downstream.md` (the parent note), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the mechanism named above, from memory.

