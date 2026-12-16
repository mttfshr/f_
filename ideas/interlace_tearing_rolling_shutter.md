---
theme: simulation
status: concept
checked: 2026-12-15
summary: Artifacts that depend on real motion between frames: interlace combing, display tearing, rolling-shutter skew. Needs two-frame memory or a moving source. Priority 3 of the media map.
axes: derived, camera, display, field
---

# Interlacing, tearing and rolling shutter

_History: 2026-12-15, Claude with Matt in chat. Split out of `media_artifacts_map.md` (map of the signal path from capture to screen) so it shows on the idea map; the parent keeps the framing and the comparison. Written offline. Nothing here was built, run or seen in Max._

## Gist

Alternate rows from two frames (interlace combing and field order), split a row between two frames (tearing and vsync loss), and apply a per-row time offset to a moving source (rolling-shutter skew and wobble). All need two-frame memory or a source with motion; the parent suggests a live source or an `f_vf_lk` motion field. Parent priority 3. Motion blur from shutter angle is listed as 'Compose, inferred' with `f_vf_streak`.

## What already overlaps

The parent's jit.fx check (2026-11-27, offline) found `tp.delay`, `tp.warp`, `repos`, `slide` and `wake` as possible building blocks or precedents, and `crt`, `vhs`, `bitcrush` and `grain` as stock single-pass looks; none was run in Max. Passes the parent's taste filter (content or state dependent, not an overlay), which is an inference from Matt's remark, not his statement. `tp.warp` lets a second input's luminance pick the time slice; whether it is a usable base for rolling shutter is open (parent, live in Max). Related notes: `f_vf_lk.md`, `f_vf_streak.md`, `variable_framerate.md`, `f_mosh.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Everything here is from the parent note and model memory; nothing was tried in Max.

## Sources

- `media_artifacts_map.md` (the parent note), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the mechanism named above, from memory.

