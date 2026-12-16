---
theme: vector-field
status: concept
checked: 2026-12-15
summary: Tune a field so trajectories genuinely diverge in finite simulated time, as a design axis rather than an edge case. Speculative, research-grade. Concept 8.
axes: derived, matter, field
---

# Deliberate finite-time blow-up (incomplete fields)

_History: 2026-12-15, Claude with Matt in chat. Split out of `vector_field_math_concepts.md` (numbered list of formal vector and tensor field concepts) so it shows on the idea map; the parent keeps the framing and the comparison. Written offline. Nothing here was built, run or seen in Max._

## Gist

A field is incomplete if some flow lines escape in finite time (the article's example is dx/dt = x^2). `f_vf_advect`'s note that decay above 1.0 is excitable is this phenomenon appearing informally. The idea is to treat it as a deliberate axis. The parent calls it speculative and research-grade and pairs it with `vorticity_confinement.md` and the ceyron notes' open questions about real-time cost. (Parent concept 8.)

## What already overlaps

Overlap with the f_ vector field family was checked in the parent note only as far as it names; not re-checked for this split against `docs/f-reference/module-inventory.md`. Related notes: `f_vf_advect.md`, `vorticity_confinement.md`, `ceyron_simulation_scripts_notes.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Everything here is from the parent note and model memory; nothing was tried in Max.

## Sources

- `vector_field_math_concepts.md` (the parent note), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the formal concept, taken from the parent note's reading of the Wikipedia vector field and tensor field articles (not re-read).
- Wikipedia, 'Vector field' and 'Tensor field' articles, as read for the parent note on 2026-10-10 (not opened again for this split). License: not checked. Took: idea.
