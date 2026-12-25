# Spec: f_substitution (working name: a generator that draws substitution tiles)

_Created: 2026-12-16 (Claude, offline). **Status: built, works in Max (Matt, live, 2026-12-16); see `tasks.md`.**_
_Idea note: `ideas/substitution_tiles.md`. Matt asked for this spec; every choice in it is Claude's
proposal unless it says otherwise._

A pattern generator built from a tiny table. There are two symbols. Each one expands into a 2 x 2
block of symbols, each of those expands again by the same table, and so on until a symbol lands on
each cell. A cell's symbol is found from its own position alone, with nothing kept between frames.
With two symbols and 2 x 2 blocks the whole table is 8 bits, so a rule is one number, 0 to 255.

The point, after Matt's remark on bytebeat (`ideas/bytebeat_video.md`): one rule should build a
whole screen, and that screen over time.

## Overlap check

No substitution module found (the idea note lists where it looked; not repeated here, except a text
search of the module inventory and `package/patchers/`, which found none). A text search of
`docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md` found no substitution effect (per those
docs; offline, no grade changes). `f_bitfield` is the
nearest relative: some of its figures are substitutions (`( x & y ) == 0` is the Sierpinski figure),
but it reads formulas, not a table (inferred from its reference doc and codebox). Gate:
`P-pattern-gen`.

## Decided

- **D1 (Matt, 2026-12-16)** Truchet tiles (symbols drawn as arcs or diagonals) and a formula
  choosing the tile per cell are held off.

- **D2 (Matt, 2026-12-16)** Every recommendation under Open questions is accepted as the starting
  point ("Yes, plan both"), to be revisited once it is running: own module (Q1); one level-step
  number (Q2); one bit flips, each level half as often as the one below (Q3); the drift skips rules
  that give both symbols one block (Q4); cut (Q5); black and white (Q6); no texture inlet (Q7); no
  other motion (Q8); `f_substitution` stays the working name (Q9).

## Rule numbering (proposed)

Symbols are A (drawn black) and B (drawn white). A block is read top left, top right, bottom left,
bottom right. The rule's low four bits are A's block in that order (bit 0 is A's top left) and its
high four bits are B's; a set bit means B. The **start** symbol is the one the expansion begins
with. In this numbering the idea note's example (`A -> AB/BA`, `B -> BA/AB`) is rule 150.

## What the 512 pictures are (checked offline, NumPy, 2026-12-16)

256 rules x 2 start symbols at 256 x 256 cells, one rule at every level. A throwaway script, not
kept in the repo.

- 233 different pictures from either start symbol; **450** different over both.
- Treating a picture, its black/white inverse, and its mirrors and quarter turns as one leaves **46**.
- Of the 450: 2 are uniform, 14 are a repeating tile of 4 cells or fewer, 28 are plain stripes, 12
  are nearly uniform (under 1% of cells in the minority), and 394 are none of these. Those 394 are
  not judged for how they look.
- Counted per setting, not per picture, 108 of 512 fall in the four plain classes (36 uniform).
- 16 rules give A and B the same block. They give a tile of 2 cells or fewer: nothing from the
  coarser levels survives.
- Rule 150 from A equals the parity of all the bits of `x` and `y` (two-dimensional Thue-Morse).
- Rule 112 from B lights exactly the cells with `( x & y ) == 0` (Sierpinski).
- Swapping the two symbols' names gives another rule whose picture from the other start is the exact
  inverse.
- Flipping one bit of the rule leaves the picture unchanged in 128 of 4096 cases.

## User stories

### 1. Play a rule (P1)

The player drops the module in, sees a pattern with nothing patched, and changes the rule, the start
symbol, the depth and the cell size.

**Why this priority**: it is the module; the other stories add to it.

**Verify**: manual: Matt plays it in a Vsynth chain

- **Given** nothing is connected, **when** the module loads, **then** it shows a figure with
  structure at several sizes.
- **Given** a new rule number or start symbol, **then** the picture changes on the next frame.
- **Given** a lower depth, **then** the figure is built from fewer levels and repeats across the frame.
- **Given** a saved preset, **when** it is recalled, **then** the same picture returns.

### 2. A screen that composes itself over time (P2)

Levels can use different rules, and the rules change slowly: coarse levels rarely, fine levels often.
The frame then keeps a large layout for a while and reworks its detail inside it.

**Why this priority**: it answers Matt's point about a screen over time. Story 1 alone is a still
picture.

**Verify**: test: module bench at fixed time values against an integer reference; manual: Matt watches
it for a few minutes

- **Given** speed 0 and no difference between levels, **then** the output equals story 1's.
- **Given** speed above 0, **then** the finest level changes most often and each coarser level less
  often than the one below it.
- **Given** speed 0 after running, **then** the picture holds.
- **Given** the same controls and the same time value, **then** the picture is the same (no memory).

### 3. Same picture at any render size (P3)

**Verify**: test: module bench at two sizes, one not square

- **Given** fixed controls, **when** the render size changes, **then** the same cells show the same
  symbols.
- **Given** a render that is not square, **then** cells stay square and the figure is cropped, not
  stretched.

### 4. More symbols (later; may never be built)

Three or four symbols, shown as grays or colors.

**Verify**: none yet

- **Given** a four-symbol table whose blocks use only two symbols, **then** it matches the two-symbol
  rule.
- **Given** any symbol count, **then** each symbol has its own visible tone.

### 5. Bigger blocks (later; may never be built)

3 x 3 blocks, giving figures such as the carpet with a hole in the middle.

**Verify**: none yet

- **Given** 3 x 3 blocks, **then** every block at every level is split in thirds both ways.
- **Given** a return to 2 x 2, **then** the earlier rule and picture come back.

## Requirements

- **FR-001** Every cell's symbol is exactly what the expansion gives for the table, start symbol and
  depth: integer results, no memory between frames.
- **FR-002** A rule control, 0 to 255, numbered as above, and a start control (A or B).
- **FR-003** A depth control, 1 to 9 levels. At depth D the figure is 2^D cells square and repeats
  to fill the frame. Depth does not follow the cells control (see Edge cases).
- **FR-004** A cells control (cells across the width), 1 to 512. Cells are square and have hard
  edges. The figure is anchored at one corner; more cells show more of it.
- **FR-005** Two tones: A black, B white. Color is Q6.
- **FR-006** A way to give levels different rules from the one rule number, with a setting at which
  all levels use the rule number itself (Q2).
- **FR-007** A speed control for how fast the levels' rules change, in steps per second (as
  `f_bitfield`, its D3). Speed 0 holds. Coarser levels change less often than finer ones (Q3). No
  unintended jump for at least 10 minutes at the fastest speed.
- **FR-008** Bypass gives black, as other generators do.
- **FR-009** Panel (widget roles per the `vsynth-bpatcher` skill), menu, launcher, helpfile, demo row
  and README row per the library's conventions.

### Non-functional

- **NF-001** Within Constitution Constraint 7's typical cost, 2 ms at 1080p. Not measured.

### Feasibility (inferred from the skills and `f_bitfield`'s codebox; nothing compiled)

- No arrays or integer bit operators in gen: the table lives in float Params and a bit is read with
  floor, divide and mod. An 8-bit rule is exact.
- The expansion is a loop of up to 9 passes, one per level. Loop passes do not count against the
  compiler's statement limit. Separate rules per level need one value per level or a rule worked out
  from the level number; either looks small.
- Story 4: four symbols need 8 bits per symbol, 32 in all, more than the 24 a float32 holds exactly,
  so at least two numbers (one per symbol is the plain choice). Three symbols have 3^12 = 531441
  tables.
- Story 5: two symbols with 3 x 3 blocks are 18 bits, 262144 tables. It fits one float but is a poor
  single control.

## Success criteria

1. Matt finds it worth playing after a session with the finished panel.
2. Every one of the 256 rules, with both starts, matches an integer reference on the codebox bench,
   and so do per-level cases at fixed time values.
3. Story 3 and NF-001 pass.

## Edge cases

- Rules where A and B have the same block: a 2-cell tile or flat. If that happens at the **finest**
  level, the whole frame is that tile whatever the other levels do (checked offline). A changing
  finest rule would pass through such states (16 of 256 values); see Q4.
- A symbol whose block is all itself is never left once reached: large solid areas. If the start
  symbol's block is all itself, the frame is flat at every setting of depth. Allowed.
- A bit in the block of a symbol that never appears does nothing. Allowed.
- Why depth is its own control: if depth were set by the cells, going from 256 to 512 cells would
  change the top left 256 x 256 for 120 of the 256 rules from start A (136 stay the same; offline).
- Depth above what the frame shows: only a corner of the figure is visible. Allowed.
- Cells that are not a power of two: the figure is cropped or repeated partway. Allowed.
- More cells than pixels: aliasing. Proposed: cap cells at the render width.

## Open questions (recommendations are Claude's; all accepted, D2)

- **Q1 Own module or a `f_bitfield` entry?** Recommend own module: a table, a start symbol, a depth
  and per-level rules have no place among `f_bitfield`'s two numbers, mask and formulas.
- **Q2 How are level rules set?** (a) One "level step" number: each level uses rule + level x step,
  mod 256. (b) A separate rule box per level (up to 9 boxes). (c) Rules picked from a seed.
  Recommend (a): one control, 0 gives story 1, every value can be checked against integers. How
  varied it looks is not checked.
- **Q3 What changes over time, and how often?** (a) A level's rule number counts up. (b) One bit of
  it flips. Recommend (b), with each level half as often as the one below: one-bit changes are
  smaller and the rule stays near what the player set. Not rendered.
- **Q4 Should changing rules skip the flattening ones** (A and B the same block)? Recommend skipping
  them for the drift only, never for the player's own rule number. Judge after seeing it.
- **Q5 Cut or crossfade when a level's rule changes?** Recommend a cut; crossfade later if cuts read
  as flicker.
- **Q6 Color?** Recommend black and white in the first version; `f_halftone` or a Vsynth color
  module downstream (not tried).
- **Q7 Texture inlet?** (`f_bitfield` has one; the idea note asks only for no required input.)
  Recommend leaving it out of the first version. A candidate later: a texture that shifts the depth
  or the rule cell by cell.
- **Q8 Should anything besides rules move**, such as the figure scrolling? Recommend not in the first
  version.
- **Q9 Name.** `f_substitution` is a working name.

## Out of scope

Truchet tiles and formula-chosen tiles (D1). Audio. An image-processing mode. Arbitrary tables typed
as text.

## Sources

- Idea note: `ideas/substitution_tiles.md`.
- Substitution systems and the two-dimensional Thue-Morse figure: standard mathematics, from model
  memory, not checked. Took: idea. (Rules 150 and 112 above are checked numerically against their
  bit formulas.)
- The Sierpinski carpet (story 5): standard mathematics, from model memory, not checked. Took: idea.
- Truchet tiles (out of scope): from model memory, not checked. Took: nothing.
- The bytebeat idea note and the `f_bitfield` spec (repo): the one-rule-over-time point, the spec's shape
  and the speed convention. Took nothing from their outside sources.
