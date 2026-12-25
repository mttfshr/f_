# Plan: f_ca

_Created 2026-12-17 (Claude, offline). Spec: `spec.md` (D1, D2). Nothing built._

## Summary

A generator with memory, two outlets: a pix loop holds the grid at a fixed size and a last stage draws
it at the render size. Model: `f_rulerow` (hold and step loop, clock, counted events, square cells).

## Stages

```
hold -> step -> half -> view (out0 cells, out1 trail)        half -> hold (feedback)
```

`hold`, `step`, `half` are 512 x 512 float32. `half` updates the second checkerboard color for Ising
and copies for every other rule, so a generation stays one per frame.

## State

| Channel | Holds |
|---|---|
| R | cell state: 0 / 1; forest fire 0 empty, 0.5 tree, 1 burning (so the view shows the state itself) |
| G | trail, 0..1 |
| B | 2 x last clock step + 1 while `half` still owes its color |
| A | last reset count applied, plus 2 |

The grid is `cells` across and `cells x height / width`, rounded up, down (at most 512), in the state's
corner. A size change at the same aspect keeps it; an aspect change moves the wrap line.

## Rules

One menu, `rule`: Life, HighLife, Day & Night, Seeds, Maze, Ising, Forest fire. This folds the spec's
Life presets into the rule menu, one control fewer. Changes among the first five keep the grid; any
change of family adds a reset. Forest fire joins the menu in Phase 3.

Life rule sets (born / survives), from model memory, checked in the mirror against known patterns:
B3/S23, B36/S23, B3678/S34678, B2/S none, B3/S12345.

## Controls

| Control | Range | Default | Note |
|---|---|---|---|
| `rule` | menu | Life | |
| `a` | 0-1 | 0 | label follows the rule |
| `b` | 0-1 | 0.5 | label follows the rule; unused in Life |
| `speed` | 0-60 | 30 | generations per second |
| `cells` | 1-512 | 256 | change restarts |
| `trail` | 0-1 | 0.9 | kept per generation |
| `density` | 0-1 | 0.35 | random start |
| `seed` | random / texture | random | |
| `edge` | wrap / off | wrap | |
| `reset` | button, message | | |

| Rule | `a` | `b` |
|---|---|---|
| Life family | Noise (birth chance, curved so low values are fine) | unused, label blank |
| Ising | Temp, 0 to 5 | Field, -1 to 1, centered; texture can set it per cell |
| Forest | Grow chance | Lightning chance, curved |

Labels change by sending `set <text>` to the label comments from the rule menu (raw boxes; from model
memory, to be confirmed in Max, T008). Known cost of shared dials: a value carries over when the rule
changes, and the number shown is 0-1, not the temperature. Separate dials shown and hidden per rule
are the fallback if that plays badly.

One inlet for the texture: with Seed on Texture it is the start (luma above 0.5); in Ising it is also
the per-cell field (luma around 0.5, added to `b`). Unpatched adds nothing.

## Random numbers

Per cell, generation and reset count. An integer hash built as in `f_rulerow`, two 4093 outputs
combined so chances down to about 1e-7 resolve and every intermediate stays below 2^24. The mirror
checks histogram and correlation across neighbors and generations before any codebox work. If it
fails, a sin hash, and the bench compares with a tolerance.

## View

Square cells. Out0: cell on = white; forest tree = mid gray, burning = white. Out1: trail in gray.
Bypass blacks this stage only.

## Verification

Mirror: known Life patterns, long runs, Ising statistics at three temperatures. Bench: as
`bench_rulerow.py`, short runs against the mirror from a fixed state; Ising with a small tolerance on
mismatched cells (the acceptance threshold can round differently). The bench cannot run 1000
generations (spec criterion 2); the mirror covers that.

## Phases

0. Hash, mirror, codeboxes, bench, cost (Life family and Ising).
1. Module: Life family with trail (stories 1, 2).
2. Ising and changing labels (story 3).
3. Forest fire (story 4).
4. Conventions and close.

River (story 5) is not planned. Constitution: codebox first, integer reference, 2 ms cost bench, spec
first.

## Sources

As in `spec.md`. The modular hash: standard technique, from model memory, not checked. Took: idea.
Max comment `set` message: from model memory, not checked.
