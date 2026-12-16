---
theme: simulation
status: concept
checked: 2026-12-15
summary: Every core f_singularities finds becomes a vortex or source with dials for curl and convergence, following its core with no tracking. Route 0 works today with limits; the parent's first concrete case.
axes: derived, signal-analyze, object
needs: P-cores-sibling-reader
---

# Reader to force field (cores as controllable vortices)

_History: 2026-12-15, Claude with Matt in chat. Split out of `point_readers_downstream.md` (what a point reader can emit and ten downstream uses) so it shows on the idea map; the parent keeps the framing and the comparison. Written offline. Nothing here was built, run or seen in Max._

## Gist

Use 5 of the parent's ten (Force): each object pushes the rest of the field. Goal: every core found by `f_singularities` becomes a vortex or source whose curl and convergence are dials, each following its core because the marks are redrawn every frame. Route 0 (works today): `f_singularities` out0 into `f_vf_stamp` (Impulse = Swirl), the impulse into `f_vf_fluid`, then `f_vf_advect`; limits are one handedness for all marks and a vortex radius capped by the mark radius. The parent's section 3 holds Route 1 (a chain to check, or a small new module), a movement note and a NumPy spike plan (nothing run).

## What already overlaps

Read from the parent only; not re-checked against `docs/f-reference/module-inventory.md`. The parent's own overlap check is in its first section, and its claims are inferred, nothing run. Related notes: `f_singularities.md`, `f_vf_stamp.md`, `f_vf_fluid.md`, `f_peaks_spike.md`.

## Gates touched

`P-cores-sibling-reader` (a CPU reader for field features).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Everything here is from the parent note and model memory; nothing was tried in Max.

## Sources

- `point_readers_downstream.md` (the parent note), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the mechanism named above, from memory.

