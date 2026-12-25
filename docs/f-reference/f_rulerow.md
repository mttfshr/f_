# f_rulerow

**Type:** Generator (one outlet) with memory: a 512 x 512 history, one optional seed texture
**Status:** Built 2026-12-16. Panel played and passed as it is, live by Matt the same day (T009). Cell and random
seed, and the texture seed, benched (9/9, at most 0.99 ms at 1080p). Texture seed and helpfile seen live by Matt.
Module contract bench passed 2026-12-17 (black on bypass).

_Written 2026-12-16 from `src/f_rulerow/` and `.specify/stable/f_rulerow/`._

## What it does

A row of on / off cells makes the next row: each new cell depends on the three above it (left, self, right).
There are eight such neighborhoods, so the whole program is one number, the rule, 0 to 255. The screen scrolls
the history, newest row at the bottom, so a change of rule stays on screen as a band.

## Controls

| Control | Message | What it does |
|---|---|---|
| Rule | `rule 0-255` | The program. A change applies from the next row and clears nothing |
| Speed | `speed 0-60` | Rows per second, at most one per frame; 0 holds |
| Cells | `cells 1-512` | Square cells across the width; a change restarts the history |
| Seed | `seed 0/1/2` | Cell, Random or Texture; takes effect at the next reset |
| Edge | `edge 0/1` | Wrap (the row is a ring) or Off (cells beyond the sides are off) |
| Reset | `reset` | Clear and start again from the seed |
| Spark | `spark` | Flip the middle cell of the newest row |

Bypass is black; the history keeps running underneath.

**Seed: Texture.** A texture on the inlet starts the history from its middle row: a cell is on where the image
at that column is lighter than 0.5 luma. It is read at Reset and at Spark, not every row. A spark then flips
the cells the row lights, instead of the middle one. With nothing patched it falls back to the single cell. An image narrower than the row of cells is read with
neighboring pixels blended (GPU behavior, seen on the bench).

## Reading a rule

Number the eight neighborhoods 0 to 7 as `4 x left + 2 x self + right`. A cell turns on if that bit of the
rule is set. Rule 90 is "left or right, not both"; 30 is "left, XOR (self or right)".

## Dead screens

- A row that is all off or all on stays uniform under **every** rule when Edge is Wrap, so the screen goes
  black, white or striped. Sweeping the Rule dial gets there easily. Spark or Reset is the way back; spark on a
  blank row has no lasting effect under a rule that kills a single cell.
- With Wrap and a power-of-two cell count, rule 90 from a single cell goes blank after half that many rows
  (128 rows at 256 cells). Widths 255 and 257 survive (offline count).

## Things to try

- 30 (random-looking), 90 (nested triangles), 110 (moving structures that collide).
- Turn the dial slowly and leave each rule up for a while: the frame shows the order of the piece.
- Seed Texture with a live image, then Reset or Spark on a beat.

The looks of 30, 90 and 110 are from model memory and Matt's session, not measured.

## Limits

- At most one row per frame. 256 cells on 16:9 shows 144 rows, 2.4 s at 60 rows per second.
- The history is 512 rows: a render taller than wide can show more rows than are kept, which stay dark.
- Cells is capped at the render width.
- A preset recalled with Seed Texture seeds at load, possibly before the texture arrives.

## References

Elementary (one-row, two-state, three-neighbor) cellular automata with Wolfram's rule numbering: a classical
construction, from model memory, not checked. The codebox is our own.

## Provenance

- **Used:**
  - Elementary cellular automata, Wolfram's numbering and the character of rules 30, 90 and 110: from model
    memory, not checked.
  - A modular squaring hash for the random seed row: standard technique, from model memory, not checked.
  - The point that one rule should build a whole screen and that screen over time came up while looking at
    bytebeat for `f_bitfield` (Matt); no formula or code from it is used here.
  - The hold and step loop follows `f_wave_field`, square cells follow `f_bitfield` (our own code).
- **License and notices:** none needed; no code or constants taken.
- **Ours:** the codeboxes, the event counting, the flipping spark and the texture seed.
- **How known:** recorded at the time (2026-12-16).
