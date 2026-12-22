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

## A route: lines as strokes (added 2026-12-21)

_Claude with Matt in chat, offline; nothing run in Max. Inferred unless marked. Idea list: `beyond_pix.md`._

Trace the curves in `v8` from a small readback of the field and draw them as real strokes with even spacing, width and dashes. The three views become three ways to fill the same list of points:

- **Streamline:** step through the current field, all in one frame.
- **Pathline:** keep every place one particle has been.
- **Streakline:** keep releasing particles from one spot and join them.

Drawing uses the shared renderer described in `beyond_pix.md`.

**Overlap:** `f_tf_hatch` gives streamline texture from a tensor, `f_engrave` steers lines by a vecfield, and jit.fx `ge.flowfield` draws lines from an input image. None keeps a line as an object. Try `ge.flowfield` first.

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
- Addition of 2026-12-21: Matt and Claude, chat (`beyond_pix.md`); object names from the installed Max 9.2.0 refpages, digests only. License: not checked. Took: idea.
- evenly spaced streamline placement: from model memory, not checked.
