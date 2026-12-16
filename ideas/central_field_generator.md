---
theme: vector-field
status: concept
checked: 2026-12-15
summary: A radial generator with no curl parameter: vectors point straight at or away from a center, always a gradient field. Convergence sign and falloff only. Concept 2 of the vector-field math list.
axes: derived, signal-warp, field
---

# Central field generator

_History: 2026-12-15, Claude with Matt in chat. Split out of `vector_field_math_concepts.md` (numbered list of formal vector and tensor field concepts) so it shows on the idea map; the parent keeps the framing and the comparison. Written offline. Nothing here was built, run or seen in Max._

## Gist

A central field (invariant under rotation about a point, no twist) is always a gradient field. `f_vf_vortex` with curl 0 already produces one as a special case. The idea is to offer it as its own generator with only convergence sign and falloff, as the cleanest feed for gradient-field consumers. (Parent concept 2.)

## What already overlaps

Overlap with the f_ vector field family was checked in the parent note only as far as it names; not re-checked for this split against `docs/f-reference/module-inventory.md`. `f_vf_vortex` pure convergence already covers the output. Related notes: `f_vf_vortex.md`, `f_vf_fieldmap.md`, `singularity_index_control.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Everything here is from the parent note and model memory; nothing was tried in Max.

## Sources

- `vector_field_math_concepts.md` (the parent note), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the formal concept, taken from the parent note's reading of the Wikipedia vector field and tensor field articles (not re-read).
- Wikipedia, 'Vector field' and 'Tensor field' articles, as read for the parent note on 2026-10-10 (not opened again for this split). License: not checked. Took: idea.
