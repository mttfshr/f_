---
theme: simulation
status: concept
checked: 2026-12-15
summary: A scope-style module measuring a reader's object set: nearest-neighbor distance, charge balance, clustering. None built. Use 9 of the parent's ten.
axes: derived, signal-analyze, object
needs: P-cores-sibling-reader
---

# Reader statistics (a scope for object sets)

_History: 2026-12-15, Claude with Matt in chat. Split out of `point_readers_downstream.md` (what a point reader can emit and ten downstream uses) so it shows on the idea map; the parent keeps the framing and the comparison. Written offline. Nothing here was built, run or seen in Max._

## Gist

Use 9 (Measure): statistics of the set, such as nearest-neighbor distance, charge balance and clustering. A scope-style module; the parent says none is built. `f_singularities` outlets 2 to 5 already give counts (use 3, Count and gate).

## What already overlaps

Read from the parent only; not re-checked against `docs/f-reference/module-inventory.md`. The parent's own overlap check is in its first section, and its claims are inferred, nothing run. Related notes: `f_singularities.md`, `f_util_profile.md`, `point_readers_downstream.md` section 5.

## Gates touched

`P-cores-sibling-reader` (a CPU reader for field features).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Everything here is from the parent note and model memory; nothing was tried in Max.

## Sources

- `point_readers_downstream.md` (the parent note), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the mechanism named above, from memory.

