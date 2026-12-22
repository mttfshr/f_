---
theme: utilities
status: concept
checked: 2026-12-21
summary: Record a dial move by hand, then loop, stretch or scatter it across other dials. Time that is performed, not generated. Concept.
axes: authored, signal-control
---

# Gesture loops

_History: 2026-12-21, Claude with Matt in chat, one of the 22 candidates in `beyond_pix.md` (Matt: "Capture all 22"). Written offline; nothing was built, run or seen in Max. Overlap grades are inferred from module descriptions._

## Gist

f_ has LFOs and random variation, but no way to keep something you did with your hand. Record a move on any dial, loop it, change its speed, and send offset copies to other dials.

## How it might work (inferred)

- `mtr` records and plays back messages (refpage) and may be enough for a first scratch patch. A `v8` version would allow stretching, interpolation and per-copy offsets.
- It works on `<param> <value>` messages, so any module with a control inlet can receive it.
- Playback should use elapsed time, not frame counts (`dspless_control_modules.md`, conventions).

## What already overlaps

- `f_util_vary` adds random offsets to messages; `f_lfo` generates shapes. Neither records.
- Vsynth's preset morph moves between saved states along an easing curve, not along a performed one.
- `f_util_row_engine.md` would fit the one-row-per-loop view.

## Gates touched

None directly. `P-ui-controls` if it needs a new control surface.

## Open questions

- Is `mtr` enough as a recipe, with no module?
- Loops saved with presets, as `f_util_vary` does?
- One recorder per dial, or one that records whatever moves?

## Sources

- Matt and Claude, chat 2026-12-21; the list and its reasoning are in `beyond_pix.md`.
- Max 9.2.0 refpages (Cycling '74), installed `docs/refpages/` and bundled packages: `mtr`, `v8`, read 2026-12-21 (digest and description only). License: not checked. Took: idea.
- `docs/f-reference/module-inventory.md`, `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md`, read 2026-12-21 for overlap. Took: nothing.
