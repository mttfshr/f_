---
theme: utilities
status: concept
checked: 2026-12-21
summary: Measures a running solver and turns one of its dials to keep it near a chosen level of activity, such as the edge between order and chaos. Concept.
axes: derived, signal-control
---

# Homeostat

_History: 2026-12-21, Claude with Matt in chat, one of the 22 candidates in `beyond_pix.md` (Matt: "Capture all 22"). Written offline; nothing was built, run or seen in Max. Overlap grades are inferred from module descriptions._

## Gist

Many f_ solvers are most alive in a narrow band of one dial. This module watches a measure of activity and adjusts the dial to hold it there. When you disturb the picture, it recovers in its own way, and the recovery is the performance.

## How it might work (inferred)

- **Measure:** one number from the texture, such as mean change between frames, or the count from `f_singularities`.
- **Compare** it with a target and move the dial slowly, with limits.
- **Send** `<param> <value>` to the solver's control inlet.
- The readback adds about a frame of delay and solvers respond slowly, so a fast controller will swing back and forth. That may be a look worth having on a dial.

## What already overlaps

- `f_util_analysis.md` describes a patch aware of its own output; this closes that loop.
- `f_deflicker.md` (idea) holds brightness steady inside a picture, not a solver's dial.
- `reader_closed_loop.md` has objects writing into the field, a different loop.
- jit.fx: `an.mean` and `co.difference` could do the measuring; `an.mean` returns a 1x1 texture that still needs a readback.

## Gates touched

None directly. `P-cores-sibling-reader` does not block it: `f_singularities` already sends a count.

## Open questions

- Which solver first? `f_cgl` with the defect count already has a number coming out.
- Is mean frame change a good measure of "alive"?
- Does it depend on `f_util_envelope.md` for smoothing, or carry its own?

## Sources

- Matt and Claude, chat 2026-12-21; the list and its reasoning are in `beyond_pix.md`.
- Max 9.2.0 refpages (Cycling '74), installed `docs/refpages/` and bundled packages: `jit.gl.asyncread`, `v8`, read 2026-12-21 (digest and description only). License: not checked. Took: idea.
- `docs/f-reference/module-inventory.md`, `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md`, read 2026-12-21 for overlap. Took: nothing.
- feedback control toward a set point: from model memory, not checked.
