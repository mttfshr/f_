# f_substitution

**Type:** Generator (one outlet), stateless; the clock lives in the patcher
**Status:** Built 2026-12-16. Codebox benched (6/6, GPU equals the offline mirror; 1.37 ms at 1080p, worst case
tested). Look passed, live by Matt the same day. Preset recall not checked; module contract bench not run.

_Written 2026-12-16 from `src/f_substitution/` and `.specify/stable/f_substitution/`._

## What it does

Two symbols, A (black) and B (white). Each one turns into a 2 x 2 block of symbols, each of those turns into
a block again, and so on until there is a symbol for every cell. One number, the rule, says what the two
blocks are. Every part of the figure is built the same way as the whole.

## Controls

| Control | Message | What it does |
|---|---|---|
| Rule | `rule 0-255` | The two blocks |
| Speed | `speed 0-30` | Changes per second at the finest level; each coarser level changes half as often; 0 holds |
| Cells | `cells 1-512` | Square cells across the width |
| Levels | `levels 1-9` | How many times the blocks expand; the figure is 2 to this many cells square and repeats |
| Step | `step 0-255` | Each level uses the rule plus this much more than the one below it (mod 256); 0 is one rule |
| Start B | `start 0/1` | Which symbol the expansion begins with |

Bypass is black. Nothing patched into the inlet is read; it takes control messages.

## Reading a rule

The rule's low four bits are A's block and its high four bits are B's, each in the order top left, top
right, bottom left, bottom right. A set bit means B. Rule 150 is A's block `A B / B A` and B's `B A / A B`,
which draws the two-dimensional Thue-Morse figure. Rule 112 from Start B draws the Sierpinski triangle.

## Change over time

With Speed above 0, one bit of a level's rule flips at a time, in Gray-code order. The finest level
flips at the Speed rate, the next at half that, and so on, so the large layout holds while the detail
reworks. When a flip would give both symbols the same block, which flattens the figure, the module skips
on by one; two bits change there instead of one.

## Things to try

- Rules with structure at large and small scales: 7, 11, 13, 14, 31, 47, 79, 143.
- Sierpinski-like triangles: 241, 242, 244, 248.
- Many cells make fine texture; 32 to 64 show the blocks.
- Rules 0, 16, 32 and the rest of the multiples of 16 give a solid frame from Start A.

These numbers are picked from offline renders at 32 and 256 cells, start A, 8 and 5 levels (Claude).

## References

Substitution tiles: a rule that replaces each symbol by a block, repeated. Thue-Morse and Sierpinski
are classical figures; Gray code is a classical counting order. The codebox is our own.

## Provenance

- **Used:**
  - Substitution systems and the two-dimensional Thue-Morse figure: standard mathematics, from model
    memory, not checked.
  - The Sierpinski figure: standard mathematics, from model memory, not checked.
  - Gray code, for changing one bit per count: standard technique, from model memory, not checked.
  - The point that one rule should build a whole screen and that screen over time came up while
    looking at bytebeat for `f_bitfield` (Matt); no formula or code from it is used here.
- **License and notices:** none needed; no code or constants taken.
- **Ours:** the codebox, the rule numbering, the level step and the drift.
- **How known:** recorded at the time (2026-12-16).
