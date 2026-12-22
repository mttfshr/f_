---
theme: simulation
status: concept
checked: 2026-12-15
summary: Foam and grain-boundary coarsening (a Potts model) and spinodal decomposition; f_vf_ch covers part of the latter. Concept.
axes: emergent, matter, field
needs: P-pattern-gen
---

# Soap-foam and grain-boundary coarsening

_History: 2026-12-15, Claude with Matt in chat. Split out of `phenomena_survey.md` (family: Order, defects and coarsening) so it shows on the idea map; the survey keeps the framing and the comparison. Written offline. Nothing was looked up, built, run or seen in Max: the text below is the survey's own entry, from memory._

## Gist

From the survey: Potts model, spinodal decomposition. `f_vf_ch` covers part of the latter.

Fit with the GPU-pix chain was not assessed in the survey.

## A route: foam as a graph (added 2026-12-21)

_Claude with Matt in chat, offline; nothing run in Max. Inferred unless marked. Idea list: `beyond_pix.md`._

Store the foam as corners and walls in `v8`, not as pixels. Walls pull tight, a wall that shrinks to nothing makes its neighbors swap, and a cell that shrinks to nothing disappears. Small cells vanish and large ones grow. Every cell has an identity, so it can hold a color or a piece of a picture until it pops, and popping can send a bang.

Drawing uses the shared renderer described in `beyond_pix.md`.

**Risk:** the neighbor swaps are fiddly to get right. A NumPy version first would be cheaper than debugging in Max.

## What already overlaps

Not checked individually against jit.fx; the survey's jit.fx check found no pattern-forming solver there. The survey's Vsynth check (2026-11-27) found no Vsynth module that is a PDE solver or a field-dynamics generator. Not checked individually against `docs/f-reference/module-inventory.md` beyond what the survey did. Related notes: `f_vf_ch.md`, `ising_halftone.md`.

## Gates touched

`P-pattern-gen` (reopens when Matt wants another generator).

## Open questions

- Look up the equations or phenomenon before specifying anything (everything here is from memory).
- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)

## Sources

- `phenomena_survey.md` (2026-11-27, Claude offline, from memory), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the phenomenon and its mechanism.
- Addition of 2026-12-21: Matt and Claude, chat (`beyond_pix.md`); object names from the installed Max 9.2.0 refpages, digests only. License: not checked. Took: idea.
- vertex models of foam: from model memory, not checked.
