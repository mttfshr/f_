---
theme: simulation
status: parked
checked: 2026-12-22
summary: Foam and grain-boundary coarsening (a Potts model) and spinodal decomposition; f_vf_ch covers part of the latter. Offline 2026-12-22: foam as a graph is sound and keeps going, but stills look much like Voronoi, so motion decides it. On hold (Matt, 2026-12-22).
axes: emergent, matter, field
needs: P-foam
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

## Offline test (2026-12-22)

_Sonnet subagent, offline NumPy; stills and report read by Claude, one main case rerun with the same numbers. Nothing run in Max; Matt has not judged the look._

**On hold (Matt, 2026-12-22; gate `P-foam`).** The mechanism is sound; the look is unsettled. Limits were set before the first run.

| Limit | Result |
|---|---|
| Growth depends on side count only | pass, R squared 0.99, zero at about 5.85 sides (ideal 6); rate about 25% low |
| Graph stays valid | pass, 0 faults, 400 to 79 cells, 3 seeds |
| Swaps do not flicker | pass, 1 of 1,445 undone within 10 steps |
| Keeps going | pass, about 300 cells held for 12,000 steps by splitting large cells |
| Follows a picture | pass, cells in the dark 4.8 to 4.9 times larger |

- Walls carry points along them, so they curve. About 900 walls and 3,400 segments; coarse walls (1,870) also pass.
- **A still looks much like a Voronoi diagram.** The clips have not been watched.
- **Pops are nearly invisible:** a cell is under 2% of average size when it goes. A split, a wall appearing at once, is likely the visible event (inferred).
- Best still: cells holding a color from the picture, a mosaic that rearranges. Filled cells need triangles, which the line renderer lacks.
- **Not tested:** Max, video, and a Voronoi whose seeds move, which might give a similar look for less work.

Numbers, constants and rerun commands: `scratch/foam/RESULT.md` (local, gitignored).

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
- vertex models of foam, the T1 and T2 moves, and the von Neumann and Mullins growth law: from model memory, not checked.
