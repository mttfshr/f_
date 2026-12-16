---
theme: simulation
status: concept
checked: 2026-12-15
summary: Vertical roll and horizontal tearing driven by a lock that is lost and regained, with state, not a fixed overlay. Needs a frame clock. Concept from the media map.
axes: derived, medium, field
---

# Sync loss as a signal with state

_History: 2026-12-15, Claude with Matt in chat. Split out of `media_artifacts_map.md` (map of the signal path from capture to screen) so it shows on the idea map; the parent keeps the framing and the comparison. Written offline. Nothing here was built, run or seen in Max._

## Gist

Row-offset ramps with a wrap, vertical roll and horizontal tearing, behaving like a loop that loses and regains lock. The parent's stage-5 table says it needs a frame clock and that `vs_sync` is a different thing (global time). The taste filter lists 'sync loss as a signal with state' as likely to pass; hum bars and stock rolling bars would not.

## What already overlaps

The parent's jit.fx check (2026-11-27, offline) found `tp.delay`, `tp.warp`, `repos`, `slide` and `wake` as possible building blocks or precedents, and `crt`, `vhs`, `bitcrush` and `grain` as stock single-pass looks; none was run in Max. Passes the parent's taste filter (content or state dependent, not an overlay), which is an inference from Matt's remark, not his statement. `jit.fx crt` has `roll_line_amount` and `roll_speed`, a rolling bar overlay by its attribute names; that is the stock version, not a state-dependent one. Related notes: `interlace_tearing_rolling_shutter.md`, `f_lfo.md`, `variable_framerate.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Everything here is from the parent note and model memory; nothing was tried in Max.

## Sources

- `media_artifacts_map.md` (the parent note), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the mechanism named above, from memory.

