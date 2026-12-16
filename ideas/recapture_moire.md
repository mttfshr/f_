---
theme: simulation
status: concept
checked: 2026-12-15
summary: Apply a display stage and then a capture stage so two grids interfere: moiré between pixel grid and sensor, found-footage look. Shared with optics_map's moire row. Priority 4 of the media map.
axes: derived, camera, display, field
---

# Re-capture moiré

_History: 2026-12-15, Claude with Matt in chat. Split out of `media_artifacts_map.md` (map of the signal path from capture to screen) so it shows on the idea map; the parent keeps the framing and the comparison. Written offline. Nothing here was built, run or seen in Max._

## Gist

Photograph a screen and new artifacts appear that neither device has alone: moiré between the pixel grid and the sensor, rolling-shutter banding against the refresh. A mechanism-free version applies the display stage and then a capture stage so two grids interfere. The parent says to check whether `f_weave` or two-grating moiré in `optics_map.md` already gives the interference half. Parent priority 4.

## What already overlaps

Not in jit.fx (parent's check). Shares the interference half with `moire_gratings.md` and `beat_heterodyne.md`; `optics_map.md` has a moire row. Related notes: `moire_gratings.md`, `beat_heterodyne.md`, `optics_map.md`, `f_weave.md`, `f_raster.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Everything here is from the parent note and model memory; nothing was tried in Max.

## Sources

- `media_artifacts_map.md` (the parent note), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the mechanism named above, from memory.

