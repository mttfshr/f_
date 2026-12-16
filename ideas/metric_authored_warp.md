---
theme: vector-field
status: concept
checked: 2026-12-15
summary: Author a metric tensor field (how stretchy is space here) and solve for a locally consistent UV warp, instead of starting from a closed-form transform. The one new producer idea in the list. Concept 13.
axes: derived, signal-warp, field
---

# Authoring distortion from a metric

_History: 2026-12-15, Claude with Matt in chat. Split out of `vector_field_math_concepts.md` (numbered list of formal vector and tensor field concepts) so it shows on the idea map; the parent keeps the framing and the comparison. Written offline. Nothing here was built, run or seen in Max._

## Gist

`f_droste`, `f_mobius` and `f_poincare` start from a closed-form transform and distortion is a side effect. The reverse: author or derive a metric tensor field directly and solve for a warp consistent with it, without a global formula. The parent calls it the one genuinely new producer here, closer in spirit to `f_conformal_fill.md` than to the formula-driven warpers. (Parent concept 13.)

## What already overlaps

Overlap with the f_ vector field family was checked in the parent note only as far as it names; not re-checked for this split against `docs/f-reference/module-inventory.md`. Related notes: `f_conformal_fill.md`, `f_tensorfield.md`, `tissot_indicatrix_diagnostic.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Everything here is from the parent note and model memory; nothing was tried in Max.

## Sources

- `vector_field_math_concepts.md` (the parent note), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the formal concept, taken from the parent note's reading of the Wikipedia vector field and tensor field articles (not re-read).
- Wikipedia, 'Vector field' and 'Tensor field' articles, as read for the parent note on 2026-10-10 (not opened again for this split). License: not checked. Took: idea.
