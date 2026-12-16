---
theme: vector-field
status: research
checked: 2026-12-15
summary: Warp through field A then B versus B then A and show the difference, which renders the Lie bracket. Spiked in NumPy 2026-10-10: visibly non-commuting; not tried in Max. Concept 5.
axes: derived, signal-analyze, field
---

# Lie bracket: composing two fields in both orders

_History: 2026-12-15, Claude with Matt in chat. Split out of `vector_field_math_concepts.md` (numbered list of formal vector and tensor field concepts) so it shows on the idea map; the parent keeps the framing and the comparison. Written offline. Nothing here was built, run or seen in Max._

## Gist

The Lie bracket measures how two flows fail to commute. Cheaply testable with existing modules: feed `f_vf_warp` through A then B versus B then A and diff the results. Per the parent, spiked 2026-10-10 in NumPy (`tests/records/spike_lie_bracket.py`): confirmed visibly non-commuting; not run in Max. (Parent concept 5.)

## What already overlaps

Overlap with the f_ vector field family was checked in the parent note only as far as it names; not re-checked for this split against `docs/f-reference/module-inventory.md`. Needs no new code to try; `f_vf_warp` is the existing module. Related notes: `f_vf_warp.md`, `f_vecfield.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Everything here is from the parent note and model memory; nothing was tried in Max.

## Sources

- `vector_field_math_concepts.md` (the parent note), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the formal concept, taken from the parent note's reading of the Wikipedia vector field and tensor field articles (not re-read).
- Wikipedia, 'Vector field' and 'Tensor field' articles, as read for the parent note on 2026-10-10 (not opened again for this split). License: not checked. Took: idea.
