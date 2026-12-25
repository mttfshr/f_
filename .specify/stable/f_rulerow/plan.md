# Plan: f_rulerow

_Created 2026-12-16 (Claude, offline). Spec: `spec.md` (D1, D2). Nothing built._

## Summary

A generator with memory, one outlet: a pix loop holds the history at a fixed size and a last stage
draws it at the render size. Models: `f_wave_field` (hold and step loop, fixed float32 state, separate
output stage) and `f_bitfield` (square cells, `vs_newTime` clock).

## Stages

```
hold -> step -> view        step -> hold (feedback)
```

`hold` and `step` are 512 x 512 float32; `view` is at the render size. `r draw` bangs `step` and
`view`.

## State

| Channel | Holds |
|---|---|
| R | the cell, 0 or 1; row 511 is newest; columns 0 to `cells - 1` used |
| G | the last clock step applied |
| B | the last spark count applied |
| A | the last reset count applied |

**Events are counts, not pulses.** `step` acts when a Param differs from what the state remembers:

- `tick` (whole rows from the clock): shift every row up one and compute row 511 from the old row
  511. One row per change, so no row is drawn twice and nothing depends on pulse timing.
- `reset_num` (button, message, load, or a change of `cells`): clear, write the seed row.
- `spark_num`: flip the middle cell of the newest row (D3) (with texture seed, OR in the sampled row).
- None of these: copy.

`reset_num` starts at 1 so a fresh state seeds itself. This design is Claude's and untried; in
particular, whether A survives the loop as written is to be confirmed on the bench.

## Step and seed

- New cell: bit `4 l + 2 c + r` of the rule; neighbors wrap at `cells` or read 0.
- Random seed: an integer hash of column and `reset_num` that stays below 2^24, so the mirror matches
  exactly. Its randomness is checked in the mirror, not assumed.

## View

Square cells; the newest row at the bottom edge; row `k` from the bottom reads state row `511 - k`.
`cells` capped at the width. Bypass blacks this stage only, so the history keeps running.

## Controls

| Control | Range | Default |
|---|---|---|
| `rule` (`row_rule`) | 0-255 | 30 (primary dial) |
| `speed` | 0-60 rows/s | 30 |
| `cells` | 1-512 | 256 |
| `seed` | cell / random (texture in Phase 3) | cell |
| `edge` | wrap / off | wrap |
| `reset`, `spark` | buttons and messages | |

Ranges and the speed default are Claude's.

## Verification

The codebox bench's temporal mode keeps Params fixed, so a changing `tick` is driven by calling one
pass per step and feeding the output back. That limits GPU runs to hundreds of steps: all 256 rules
for one step from a random row, then a few long runs. **This is less than the spec's success
criterion 3** (10 minutes on the bench); the mirror covers the long run, and Matt's live session the
rest.

## Phases

0. Codebox, mirror, bench for `step` and `view`.
1. Module with rule, cells, speed (stories 1 and 2).
2. Seed, reset, spark, edge; size independence (stories 3 and 4); live tuning.
3. Texture seed (story 5).
4. Conventions and close. Story 6 (rule by texture) is left out until asked for.

Constitution: codebox first, integer reference, 2 ms cost bench, spec first.

## Sources

As in `spec.md`. The modular hash for the random seed: standard technique, from model memory, not
checked. Took: idea.
