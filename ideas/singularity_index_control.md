---
theme: vector-field
status: concept
checked: 2026-12-15
summary: Let a user pick singularity type (source, sink, saddle, vortex) per site and derive the field from the choice instead of tuning by hand. Concept 1 of the vector-field math list.
axes: derived, signal-warp, field
---

# Singularity index as a design control

_History: 2026-12-15, Claude with Matt in chat. Split out of `vector_field_math_concepts.md` (numbered list of formal vector and tensor field concepts) so it shows on the idea map; the parent keeps the framing and the comparison. Written offline. Nothing here was built, run or seen in Max._

## Gist

A source or sink has index +1 and a saddle has index -1. `f_vf_vortex_multi` places sites with independent convergence and curl, which implicitly picks an index per site, but nothing exposes index as a parameter. A mode or new producer would let you choose singularity type per site and derive the field math from it. (Parent concept 1.)

## What already overlaps

Overlap with the f_ vector field family was checked in the parent note only as far as it names; not re-checked for this split against `docs/f-reference/module-inventory.md`. Overlaps `f_vf_vortex_multi`. Related notes: `f_vf_vortex_multi.md`, `f_vecfield.md`, `f_singularities.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Everything here is from the parent note and model memory; nothing was tried in Max.

## Sources

- `vector_field_math_concepts.md` (the parent note), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the formal concept, taken from the parent note's reading of the Wikipedia vector field and tensor field articles (not re-read).
- Wikipedia, 'Vector field' and 'Tensor field' articles, as read for the parent note on 2026-10-10 (not opened again for this split). License: not checked. Took: idea.
