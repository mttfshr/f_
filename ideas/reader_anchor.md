---
theme: simulation
status: concept
checked: 2026-12-15
summary: Attach a lens, displacement, droste center or vortex site to the objects a reader finds. Needs positions as numbers unless the effect can read a mark texture. Use 7 of the parent's ten.
axes: derived, signal-analyze, object
needs: P-cores-sibling-reader
---

# Reader as anchor (attach things to objects)

_History: 2026-12-15, Claude with Matt in chat. Split out of `point_readers_downstream.md` (what a point reader can emit and ten downstream uses) so it shows on the idea map; the parent keeps the framing and the comparison. Written offline. Nothing here was built, run or seen in Max._

## Gist

Use 7 (Anchor): attach another thing to the objects: a lens, a displacement, a `f_droste` center, an `f_vf_vortex` site. The parent says this needs positions as numbers (a list) unless the effect can read a mark texture, so it leans on a CPU readback path (precedent: `f_util_profile`).

## A source that is already numbers: hands (added 2026-12-21)

_Claude with Matt in chat, offline; nothing run in Max. Inferred unless marked. Idea list: `beyond_pix.md`._

This note is held up by needing positions as numbers. The Vision package's `jit.vis.hands` already gives 21 points per hand as a matrix with x and y from 0 to 1 (`docs/max-reference/jit_vision.md`). No field reader is needed, so anchoring can be tried without waiting for `P-cores-sibling-reader`.

First patch to try: two fingertips drive two of the three sites in `f_vf_vortex_multi`, and a pinch sets strength.

**Limits:** Vision is a separate package that needs Max 9.2, so this suits a demo before a module. `jit_vision.md` holds the wider spike plan and its undecided questions.

## What already overlaps

Read from the parent only; not re-checked against `docs/f-reference/module-inventory.md`. The parent's own overlap check is in its first section, and its claims are inferred, nothing run. Related notes: `f_singularities.md`, `f_droste.md`, `f_vf_vortex.md`, `point_readers_downstream.md` section 5.

## Gates touched

`P-cores-sibling-reader` (a CPU reader for field features).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Everything here is from the parent note and model memory; nothing was tried in Max.

## Sources

- `point_readers_downstream.md` (the parent note), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the mechanism named above, from memory.
- Addition of 2026-12-21: Matt and Claude, chat (`beyond_pix.md`); object names from the installed Max 9.2.0 refpages, digests only. License: not checked. Took: idea.
- `docs/max-reference/jit_vision.md`, read in part 2026-12-21. Took: nothing beyond the facts cited.
