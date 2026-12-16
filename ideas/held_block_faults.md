---
theme: simulation
status: concept
checked: 2026-12-15
summary: Hash-selected blocks hold the previous frame, so a stale patch persists after a bad decode; the held-reference half of f_mosh with a patchy refresh mask. Concept.
axes: derived, medium, field
---

# Held-block and reference-frame faults

_History: 2026-12-15, Claude with Matt in chat. Split out of `media_artifacts_map.md` (map of the signal path from capture to screen) so it shows on the idea map; the parent keeps the framing and the comparison. Written offline. Nothing here was built, run or seen in Max._

## Gist

Frozen blocks or stale regions after a bad decode, and dropped packets or wrong-size blocks: hash-selected blocks hold the previous frame (the parent's stage 3 and 5 tables list both as 'Compose / Build'). It is the held-reference half of `f_mosh`, with a patchy refresh mask. The parent's taste filter lists 'reference-frame drift and held-block faults' as likely to pass.

## What already overlaps

The parent's jit.fx check (2026-11-27, offline) found `tp.delay`, `tp.warp`, `repos`, `slide` and `wake` as possible building blocks or precedents, and `crt`, `vhs`, `bitcrush` and `grain` as stock single-pass looks; none was run in Max. Passes the parent's taste filter (content or state dependent, not an overlay), which is an inference from Matt's remark, not his statement. `tp.delay` is a GPU frame ring with fractional read; the parent notes it has no block-wise holds or key-frame refresh. Related notes: `f_mosh.md`, `f_deflicker.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Everything here is from the parent note and model memory; nothing was tried in Max.

## Sources

- `media_artifacts_map.md` (the parent note), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the mechanism named above, from memory.

