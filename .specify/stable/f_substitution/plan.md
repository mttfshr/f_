# Plan: f_substitution

_Created 2026-12-16 (Claude, offline). Spec: `spec.md` (D1, D2). Nothing built._

## Summary

One stateless `jit.gl.pix` generator, one outlet, built from `src/f_substitution/definition.py`.
Models: `f_bitfield` (square cells, `vs_newTime` clock, char output) and `f_quasi` (generator with
`render_dim`, `r draw`, param bypass).

## The codebox

- Cell `(xi, yi)` as in `f_bitfield`; `cells` capped at the width. Inside the figure:
  `lx = mod(xi, 2^depth)`, `ly` likewise.
- `s = start`. For level `L` from `depth - 1` down to 0: `q = bit L of lx + 2 * bit L of ly`;
  `s = bit (4 s + q) of r_L`. Output `s` (A black, B white).
- **Level rule:** `base_L = mod(rule + L * level_step, 256)`, `L` counted from the finest level, so
  changing depth does not move the fine levels' rules.
- **Drift:** `n` is the whole step count; `c_L = floor(n / 2^L)`, and
  `r_L = base_L XOR gray(c_L mod 256)`. A Gray code changes one bit per count and needs no memory.
  `c = 0` gives the player's rule.
- **Skipping flat rules** (spec Q4): if `c > 0` and `r_L` gives A and B one block, use `gray(c + 1)`.
  The neighbor one bit away cannot also be flat.
- The clock counts to 2^20 as `f_bitfield`'s does; for levels 0 to 8 the wrap is a one-bit change,
  not a jump.
- No bit operators: bits by floor, divide, mod. At most 9 levels with a 4-step check each; compile
  and cost are not verified.

## Controls

| Control | Range | Default | Note |
|---|---|---|---|
| `rule` (`sub_rule`) | 0-255 | 150 | primary dial |
| `speed` | 0-30 steps/s | 0 | finest level's change rate |
| `cells` | 1-512 | 64 | Matt, 2026-12-16 |
| `levels` (`sub_levels`) | 1-9 | 6 | spec's "depth"; `depth` is a pix attribute |
| `level_step` | 0-255 | 0 | |
| `start` (`start_sym`) | A / B | A | title-bar choice |

Widget roles and layout follow the `vsynth-bpatcher` skill and are settled at the build task. The
ranges and defaults are Claude's, to be tuned live.

## Constitution check

Codebox, mirror and bench before the patcher; every value against an integer reference; 2 ms at
1080p measured by a cost bench; spec written first (done).

## Phases

0. Sheet of all 256 rules (offline), then codebox, mirror, bench.
1. Module build (stories 1 and 3).
2. Levels over time (story 2), live tuning with Matt.
3. Library conventions and close.

Stories 4 and 5 (more symbols, 3 x 3 blocks) are not planned.

## Sources

As in `spec.md`. Gray code: standard technique, from model memory, not checked. Took: idea, formula.
