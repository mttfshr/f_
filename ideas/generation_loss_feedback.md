---
theme: simulation
status: concept
checked: 2026-12-15
summary: Iterate a degrade step (quantize, blur chroma, re-encode) inside a feedback loop so the image evolves and builds up damage, instead of carrying a fixed filter. Concept, priority 2 of the media map.
axes: derived, medium, field
---

# Generation loss as real feedback

_History: 2026-12-15, Claude with Matt in chat. Split out of `media_artifacts_map.md` (map of the signal path from capture to screen) so it shows on the idea map; the parent keeps the framing and the comparison. Written offline. Nothing here was built, run or seen in Max._

## Gist

Iterate a degrade step (quantize, blur chroma, re-encode) inside a loop so the picture evolves instead of carrying a fixed filter. The parent ranks it second among its candidate priorities (revised 2026-11-27 after the taste filter). Its stage-4 table lists generation loss as 'Compose': iterate the chain, using `f_vf_advect` or `vs_feedback`-style feedback with a degrade step in the loop.

## What already overlaps

The parent's jit.fx check (2026-11-27, offline) found `tp.delay`, `tp.warp`, `repos`, `slide` and `wake` as possible building blocks or precedents, and `crt`, `vhs`, `bitcrush` and `grain` as stock single-pass looks; none was run in Max. Passes the parent's taste filter (content or state dependent, not an overlay), which is an inference from Matt's remark, not his statement. `slide`, `wake` and `conway` are one-slab feedback loops and so precedents; none has a degrade step inside the loop. Overlap with `f_vf_advect` and Vsynth `vs_feedback` is unchecked. Related notes: `f_mosh.md`, `f_vf_advect.md`, `twin_run.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Which degrade step carries the look, and does a chain-of-existing-modules loop already do it? A quick recipe test is cheap.
- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Everything here is from the parent note and model memory; nothing was tried in Max.

## Sources

- `media_artifacts_map.md` (the parent note), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the mechanism named above, from memory.

