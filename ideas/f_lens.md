---
theme: optics
status: built
checked: 2026-12-13
summary: Future directions for f_lens, which ships. Ghosts and halation have since been added; anamorphic character is its own note.
axes: derived, light, camera, field
---

# f_lens — Future Directions

_Built and working. Last updated: 2026-06-09._
_As-built reference: `docs/f-reference/f_lens.md`._

## Open questions from original ideation

### Inter-reflection / ghost images
Not in v1. Light bouncing between parallel glass surfaces — a cascade of ghost copies, each offset, attenuated, and slightly color-shifted. Very distinct "looking through something" signal. Could be a param cluster within f_lens or its own bpatcher (`f_interreflect`). Additive superposition of source sampled at progressively offset and attenuated UV coordinates — straightforward in a codebox.

### Anamorphic character
Directional distortion on one axis — characteristic of widescreen cinema lenses. Oval bokeh, horizontal flare character. Whether this is worth a dedicated param or sub-mode depends on how specific the reference feels in performance use.

### Halation
Soft additive glow around bright regions, warm/amber color-shifted. Distinct from digital bloom. Not currently in f_lens — would require a separate additive pass. Could be a thin companion bpatcher or a mode.

## History: former INDEX.md entry

Moved here 2026-12-13, as written; the header at the top is current.

Built and working; moved to `.specify/stable/`
2026-10-13 with v2 (ghost images + halation) closed. Tilt-shift left for `f_focus`
(paused, never built). The note's future-directions list predates that; anamorphic
character is split out (see below).
