---
theme: vector-field
status: concept
checked: 2026-12-15
summary: Split any vecfield into an irrotational gradient part and a divergence-free curl part, built from a scalar potential and a stream function. Concept 3 of the vector-field math list.
axes: derived, signal-analyze, field
---

# Gradient and curl decomposition of any vecfield

_History: 2026-12-15, Claude with Matt in chat. Split out of `vector_field_math_concepts.md` (numbered list of formal vector and tensor field concepts) so it shows on the idea map; the parent keeps the framing and the comparison. Written offline. Nothing here was built, run or seen in Max._

## Gist

Given any vecfield, decompose it into a gradient part (from a scalar potential) and a divergence-free remainder (from a stream function). The parent notes `f_vf_potential` already integrates magnitude over time and `f_vf_vorticity` (parked, unverified) targets curl. (Parent concept 3.)

## What already overlaps

Overlap with the f_ vector field family was checked in the parent note only as far as it names; not re-checked for this split against `docs/f-reference/module-inventory.md`. Overlaps `f_vf_potential` and the parked `f_vf_vorticity`; the parent says re-read both before starting either. Related notes: `f_vf_potential.md`, `f_vf_vorticity.md`, `vorticity_confinement.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Everything here is from the parent note and model memory; nothing was tried in Max.

## Sources

- `vector_field_math_concepts.md` (the parent note), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the formal concept, taken from the parent note's reading of the Wikipedia vector field and tensor field articles (not re-read).
- Wikipedia, 'Vector field' and 'Tensor field' articles, as read for the parent note on 2026-10-10 (not opened again for this split). License: not checked. Took: idea.
