---
theme: vector-field
status: concept
checked: 2026-12-15
summary: A user-facing toggle between the instantaneous streamline view of a time-varying field and the accumulated pathline and streakline views. A reframing of the LIC candidate. Concept 4.
axes: derived, display, field
---

# Streamlines, pathlines and streaklines

_History: 2026-12-15, Claude with Matt in chat. Split out of `vector_field_math_concepts.md` (numbered list of formal vector and tensor field concepts) so it shows on the idea map; the parent keeps the framing and the comparison. Written offline. Nothing here was built, run or seen in Max._

## Gist

Three curves from a time-varying field: a streamline is frozen-instant, a pathline is what one particle did over time, a streakline is what passes one fixed point over time. `f_vf_advect`, `f_vf_streak` and `f_vf_glow` accumulate across frames (pathline and streakline flavored) with no instantaneous streamline view. The parent calls this a reframing of the LIC candidate in `f_vf_smear.md`, not a separate build. (Parent concept 4.)

## What already overlaps

Overlap with the f_ vector field family was checked in the parent note only as far as it names; not re-checked for this split against `docs/f-reference/module-inventory.md`. Overlaps `f_vf_smear.md` (LIC candidate), `f_vf_advect`, `f_vf_streak`. Related notes: `f_vf_smear.md`, `f_vf_advect.md`, `f_vf_streak.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Everything here is from the parent note and model memory; nothing was tried in Max.

## Sources

- `vector_field_math_concepts.md` (the parent note), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the formal concept, taken from the parent note's reading of the Wikipedia vector field and tensor field articles (not re-read).
- Wikipedia, 'Vector field' and 'Tensor field' articles, as read for the parent note on 2026-10-10 (not opened again for this split). License: not checked. Took: idea.
