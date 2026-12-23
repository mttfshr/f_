---
theme: simulation
status: concept
checked: 2026-12-22
summary: The consumer writes into the very field the reader reads, so objects shape the field that makes them. Offline 2026-12-22: on f_nematic it stays bounded and adds curls and cores, but it cannot keep a passive field alive.
axes: emergent, signal-analyze, object
---

# Closing the loop: objects shape the field that makes them

_History: 2026-12-15, Claude with Matt in chat. Split out of `point_readers_downstream.md` (what a point reader can emit and ten downstream uses) so it shows on the idea map; the parent keeps the framing and the comparison. Written offline. Nothing here was built, run or seen in Max._

## Gist

Use 10 (Close the loop): the consumer writes into the very field the reader reads. The parent calls this bridge direction C (active matter, flocking), powerful, and the one that can run away (its section 4 covers the commonalities across readers and a boids vocabulary). Related idea: `agent_systems.md`.

## What already overlaps

Read from the parent only; not re-checked against `docs/f-reference/module-inventory.md`. The parent's own overlap check is in its first section, and its claims are inferred, nothing run. Related notes: `f_singularities.md`, `field_object_bridge.md`, `agent_systems.md`, `f_nematic.md`.

## Gates touched

None. `P-cores-sibling-reader` was listed here until 2026-12-22, but that gate is about peaks in scalar fields, and this uses cores, which `f_singularities` already reads.

## Offline test (2026-12-22)

_Claude, offline NumPy, 2026-12-22: `ideas/point_field_spike.py`; limits written before the first run. Nothing in Max._ `f_nematic`'s solver at 128 x 128, 10,000 steps, one seed; every core pushes the field it sits in as a vortex.

| Push | Cores, active field (late average) | Cores, passive field |
|---|---|---|
| none | 51 | 0 |
| 2, either direction | 67 | 0 or 2 |
| 6, either direction | 83 | 0 or 2 |

- **It does not run away.** Limits were: bounded, never stuck at 0, under 3 times the undriven count. The active field passes at every push tried.
- **It changes the look.** The stills show many small hooks and curls where the undriven field has broad folds (`scratch/experiments/point_field/loop_sheet.png`, local, gitignored).
- **It does not create life.** With activity off, the field still settles; the loop needs a field that already makes cores.
- **Not tested:** `f_cgl`, longer runs, other vortex sizes, Max. In a patch the push would need a vecfield inlet, which `f_nematic` does not have.

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Everything here is from the parent note and model memory; nothing was tried in Max.

## Sources

- `point_readers_downstream.md` (the parent note), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the mechanism named above, from memory.

