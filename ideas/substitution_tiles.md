---
theme: standalone
status: built
checked: 2026-12-16
summary: Pattern generator from a tiny substitution table, each symbol expanding into a block at every scale; computable per cell without state. Module f_substitution built 2026-12-16, look passed (Matt, live).
axes: authored, signal-generate, field
---

# Substitution tiles

_History: 2026-12-16, Claude, from a chat with Matt about what else is like `f_bitfield`; Matt asked
for this note. Offline; nothing built, rendered or seen in Max._

## Gist

A few symbols, and each one expands into a small block of symbols, again and again until the screen is
full:

```
A  ->  A B        B  ->  B A
       B A               A B
```

This rule gives the two-dimensional Thue-Morse figure. Every block is built of smaller blocks made the
same way, so there is structure at every size. It shares what makes `f_bitfield` fun: a tiny program,
a discrete grid, and (expected, not tested) a picture from almost any rule.

## Why it suits the library (inferred)

- **No memory.** A cell reads its symbol by walking the digits of its coordinates from the largest
  down: `s = table[s][digit]`. At 256 cells with 2 x 2 blocks that is 8 steps.
- **The whole rule can be one number.** With two symbols and 2 x 2 blocks, each symbol's block is 4
  bits, so a rule is one byte: 256 rules, on one number box. Start symbol is one more switch.
- **One edit acts at every scale.** Changing one entry changes the figure from grain to whole frame.
- **Composition over time.** A different table per level, or one that changes on slow time: coarse
  levels change rarely and fine levels often. This is Matt's bytebeat point (`bytebeat_video.md`):
  one rule building a whole screen, and that screen over time.

## Possible shape

A generator with no required input: rule number (or a small table for 3 or 4 symbols), block size
(2 or 3), cells, speed, and a level control for how deep the expansion goes. Symbols shown as gray or
color. Cost and whether gen's limits allow a four-symbol table are not checked.

## What already overlaps

- `f_bitfield` already draws some of these: figures such as `( x & y ) == 0` (Sierpinski) are
  substitutions, and its Base digits formula works digit by digit in other bases. It cannot take an
  arbitrary table (inferred from reading its formulas).
- No substitution module found: text searches of the module inventory, the ideas index, `jit_fx.md`
  and `jit_fx_vs_ideas.md`, and Vsynth patcher names. No grade changes.
- Gate: `P-pattern-gen` (further generators); this would be a candidate under it.

## From the spec (2026-12-16)

Spec: `.specify/stable/f_substitution/spec.md` (draft). An offline NumPy count by a subagent, one rule at
every level, narrows two statements above:

- "A picture from almost any rule" is only partly true: 450 distinct pictures over both start symbols,
  46 once inverses, mirrors and quarter turns count as one, and 108 of 512 settings are uniform, small
  tiles, stripes or nearly empty. How the rest look is not judged.
- If the finest level gives both symbols the same block (16 rules), the frame is a 2-cell tile
  whatever the coarser levels do.
- Depth has to be its own control, or changing the cell count changes the figure.

## Set aside

Drawing the symbols as Truchet tiles (arcs or diagonals, turned by symbol), which would give
continuous curves arranged at several scales, and a formula choosing the tile per cell. Matt,
2026-12-16: hold off.

## Open questions

- How many of the 256 one-byte rules look distinct and worth keeping? A NumPy sheet of all of them
  would answer it, and is the cheapest first test.
- Is this its own module, or a formula entry in `f_bitfield`?
- What should a rule change look like live: a cut, or a crossfade per level?

## Sources

- Substitution systems and the two-dimensional Thue-Morse figure: standard mathematics, from model
  memory, not checked. Took: idea.
- Truchet tiles (for what was set aside): from model memory, not checked. Took: nothing.
