---
theme: vector-field
status: concept
checked: 2026-12-15
summary: Use the local area stretch of a UV warp to drive supersampling or blur radius: stretch more, sample more. Possible way around the missing screen-space derivatives. Concept 11.
axes: derived, signal-warp, field
---

# Jacobian determinant as adaptive anti-aliasing

_History: 2026-12-15, Claude with Matt in chat. Split out of `vector_field_math_concepts.md` (numbered list of formal vector and tensor field concepts) so it shows on the idea map; the parent keeps the framing and the comparison. Written offline. Nothing here was built, run or seen in Max._

## Gist

The Jacobian determinant of a coordinate change says how much area stretches or compresses locally, which is what would drive adaptive supersampling or blur radius in a UV warper. The parent connects it to `line_edge_antialiasing.md` (blocked on whether GenExpr exposes screen-space derivatives) and `f_raster.md`. (Parent concept 11.)

## What already overlaps

Overlap with the f_ vector field family was checked in the parent note only as far as it names; not re-checked for this split against `docs/f-reference/module-inventory.md`. Related notes: `line_edge_antialiasing.md`, `f_raster.md`, `tissot_indicatrix_diagnostic.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Everything here is from the parent note and model memory; nothing was tried in Max.

## Sources

- `vector_field_math_concepts.md` (the parent note), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the formal concept, taken from the parent note's reading of the Wikipedia vector field and tensor field articles (not re-read).
- Wikipedia, 'Vector field' and 'Tensor field' articles, as read for the parent note on 2026-10-10 (not opened again for this split). License: not checked. Took: idea.
