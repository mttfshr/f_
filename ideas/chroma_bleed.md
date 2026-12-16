---
theme: simulation
status: concept
checked: 2026-12-15
summary: Blur only the chroma planes so color smears wider than luma; the one encode step other looks lean on. Worth building only if another artifact needs it. Concept.
axes: derived, signal-color, field
---

# Chroma separation and bleed

_History: 2026-12-15, Claude with Matt in chat. Split out of `media_artifacts_map.md` (map of the signal path from capture to screen) so it shows on the idea map; the parent keeps the framing and the comparison. Written offline. Nothing here was built, run or seen in Max._

## Gist

Chroma subsampling and bleed, and chroma noise on tape (the parent's stage 2 and 4 tables, 'Build, cheap'): blur only the chroma planes, which needs a luma and chroma split first. The parent's priority list puts it last: still the one stage-2 step other looks lean on, but only worth building if one of the others needs it. Plain chroma bleed alone is close to a stock VHS look and would fail the taste filter.

## What already overlaps

The parent's jit.fx check (2026-11-27, offline) found `tp.delay`, `tp.warp`, `repos`, `slide` and `wake` as possible building blocks or precedents, and `crt`, `vhs`, `bitcrush` and `grain` as stock single-pass looks; none was run in Max. Plain chroma bleed is close to a stock look, so it does not clearly pass the parent's taste filter (an inference from Matt's remark, not his statement). `jit.fx vhs` has `smear` (what it smears is unread; whether it acts on chroma is open). Whether `f_crossover` can split luma and chroma is unchecked. Related notes: `composite_ringing.md`, `f_crossover.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Everything here is from the parent note and model memory; nothing was tried in Max.

## Sources

- `media_artifacts_map.md` (the parent note), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the mechanism named above, from memory.

