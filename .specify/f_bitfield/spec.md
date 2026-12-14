# Spec: f_bitfield (a generator that draws small integer formulas)

_Created: 2026-12-13 (Claude, offline). **Status: built (see `tasks.md`); helpfile and close still open.**_
_Idea note: `ideas/bytebeat_video.md`. A scratch patch (`scratch/build_bytebeat_xor.py`, gitignored)
was seen live by Matt the same day: "it works, really fun to play with". Matt asked for this spec;
every choice in it is Claude's proposal unless it says otherwise. Planned 2026-12-13 (`plan.md`,
`tasks.md`); the working name was `f_bytebeat`._

A pattern generator in the manner of bytebeat: every pixel evaluates a short integer formula of its
position (or a counter) and time, and keeps the low 8 bits. The player picks a formula and changes
the numbers inside it.

## Overlap check

Nothing found that makes bit-logic patterns (see the idea note for where I looked). `f_wavetable` is
the nearest relative (a stripe generator reading a drawn table).

## Decided

- **D1 (Matt, 2026-12-13)** The module ships only formulas of our own, crediting bytebeat and viznut
  for the idea. Neither of the two one-liners in the scratch patch ships, and their templates are not
  the starting point for ours. The plain operators on coordinates (`x ^ y`, `x & y`, `x | y`) are
  general operations, not anyone's formula (Claude's reading), and can stay.
- **D2 (Matt, 2026-12-13)** The first version ships six entries: XOR, AND, OR, Blocks, Two counters,
  Base digits.
- **D3 (Matt, 2026-12-13)** Speed steps per second, not per frame.
- **D4 (Matt, 2026-12-13)** The texture inlet (story 3) is in the first version, built as the last
  phase so it can be dropped.
- **D5 (Matt, 2026-12-13)** The name is `f_bitfield`.
- **D6 (Matt, 2026-12-13)** Typed formulas join the module as their own last phase, which can be
  dropped without holding up the rest (story 4).

## User stories

### 1. Play a pattern (P1)

The player drops the module in, sees a pattern with nothing patched, picks a formula, and changes its
numbers, a modulus, a threshold or bit plane, cell size, speed and color.

**Verify**: manual: Matt plays it in a Vsynth chain

- **Given** nothing is connected, **when** the module loads, **then** it shows a moving pattern.
- **Given** any formula, **when** it is chosen, **then** its number controls take its starting values.
- **Given** a changed number, **then** the picture changes on the next frame.

### 2. Same picture at any render size (P2)

**Verify**: test: module bench at two sizes, one not square

- **Given** fixed controls, **when** the render size changes, **then** the same cells show the same
  values; only their size on screen changes.
- **Given** a render that is not square, **then** cells stay square.

### 3. Patch a texture in (P3)

A texture offsets time per pixel, so an image, gradient or LFO bends the pattern. **Not tried yet**,
including in the scratch patch.

**Verify**: manual: patch a ramp and an `f_lfo` in

- **Given** nothing connected, **then** the output is identical to no inlet at all.
- **Given** a horizontal ramp and offset amount above zero, **then** the pattern's time differs
  from left to right.

### 4. Type a formula (P4)

The player types a formula in a text box and the pattern follows it. Everything else (cells, speed,
modulus, threshold, bit plane, color, texture offset) applies to it as to a menu formula.

**Verify**: test: translator against integer math; manual: Matt types in the built module

- **Given** a valid formula in `x`, `y`, `t`, `f` with C-like operators, **when** return is pressed,
  **then** the picture shows its low 8 bits.
- **Given** a formula with an error, **then** the module says what is wrong and keeps the old picture.
- **Given** a saved preset with a typed formula, **when** it is recalled, **then** the formula returns.
- **Given** a typed formula showing, **when** a menu entry is chosen, **then** the built-in one returns.

- **FR-015** Loading a formula keeps the current control values.
- **FR-017** A menu of example formulas of our own loads each into the text box. It is not stored in
  presets; the text it loads is. (Added 2026-12-13, Matt.)
- **FR-016** Generated files do not pile up without limit, and work from an installed package.

## Formulas (ours; D2)

| Candidate | What it computes | Numbers | Seen by Matt |
|---|---|---|---|
| XOR, AND, OR | cell `x` with `y` shifted down, masked | shift, mask | yes (at shift 0) |
| Blocks | stripes across, their frequency picked by which block the cell is in | block size, mask | yes |
| Two counters | the counter XOR itself wrapped at a slightly shorter period (slow beating) | period difference, mask | yes |
| Base digits | `x` and `y` added digit by digit without carrying, in base 3, 5 and so on | base, mask | yes |

- **FR-014** Where a number is not a shift or a mask (period difference, base), its control's label
  says what it is for the chosen formula.

## Requirements

- **FR-001** Each output value is an exact integer result: the formula, then the low 8 bits, shown as
  0 to 1. A right shift uses the full counter, not its low 8 bits.
- **FR-002** A formula menu. Each entry reads either **coordinates** (cell `x`, `y`) or a **counter**
  `t = y * row_width + x`, where `row_width` is the number of cells across.
- **FR-003** Two numbers per formula: one whose meaning the formula sets (a shift, a block size as a
  power of two, a period difference, a base) and one 8-bit mask. (Revised 2026-12-13 at planning: the
  second and third shifts were used only by the two formulas D1 dropped.)
- **FR-011** A modulus, applied to the formula's result (after time is added), from 2 to 256. Off by
  default, which is the plain low 8 bits. With it on, levels run from 0 to modulus - 1 and are shown
  from black to white; the color offsets are thirds of that range. A modulus that does not divide
  the time period may jump once per period (FR-005 still holds).
- **FR-012** A threshold: light where the value is below it, dark elsewhere. Off by default.
- **FR-013** A bit plane: show one bit of the value, 1 (finest) to 8 (coarsest). Off by default, and
  it takes precedence over the threshold. Both apply to every formula, and to each color channel.
- **FR-004** A cells control (cells across the width) and a speed control. Speed 0 holds the picture.
- **FR-005** Time: coordinate formulas add it to the value; counter formulas scroll the counter. Both
  run without a visible jump for at least 10 minutes at speed 1.
- **FR-006** A color control: gray, or the same byte read three times at offsets of a third of its
  range.
- **FR-007** Hard edges: no smoothing between cells.
- **FR-008** Optional texture inlet (story 3), with an offset amount.
- **FR-009** Bypass gives black, as other generators do.
- **FR-010** Panel, menu, launcher, helpfile and README row per the library's conventions.

Non-functional: within Constitution Constraint 7's typical cost (2 ms at 1080p; not measured), and no
more formula copies in the codebox than the compiler takes. A version of the scratch patch with twelve
expanded copies of the bit loop rendered black (no console message; cause not known: a later typed
formula ran with 10 or so).

## Success criteria

1. Matt finds it worth playing after a session with the finished panel.
2. Every formula matches an integer reference on the codebox bench, at default and random numbers.
3. Story 2 and the cost budget pass.

## Edge cases

- Cells above 256: coordinates pass 8 bits and the pattern repeats or changes. Allowed.
- More cells than pixels: aliasing. Proposed: cap cells at the render width.
- A shift large enough to give 0: a flat or black field. Allowed; not clamped.
- Mask 0: black.
- Modulus on: bit planes above its highest bit are black, and a threshold at or above it is all light.
- The counter must stay below 2^24, where float32 stops holding every integer.

## Open questions

None open (D2 to D5). Dials against number boxes is settled by the panel layout rules (`plan.md`).

## Out of scope

Audio output or input, and an image-processing mode. (Typed formulas were out of scope until D6; the
scratch patch behind it was seen by Matt: about 0.25 s hitch per load, at least 10 or so bit
operators.)

## Sources

- Idea note: `ideas/bytebeat_video.md` (formula families, with the pages read for them; the modulus,
  threshold and bit plane came from there. Took: idea.)
- Munching square (Wikipedia), https://en.wikipedia.org/wiki/Munching_square, and MathWorld,
  https://mathworld.wolfram.com/MunchingSquares.html (search summary only), 2026-12-13. License: CC
  BY-SA 4.0; not checked. Took: idea (threshold).
- Patterns in modular arithmetic, https://maxwelldemon.com/2011/11/20/22-1-patterns-in-modular-arithmetic/,
  and https://hackaday.com/2021/04/13/alien-art-drawn-with-surprisingly-simple-math, search summaries
  only, 2026-12-13. License: not checked. Took: idea (modulus).
- Bytebeat: one line of music history (Kasser Synths, no author named),
  https://kassersynths.com/bytebeat-one-line-music-history-psg-fm/, read 2026-12-13 through a
  subagent's summary. License: not checked. Took: idea, formula (`t&t>>8`).
- The "Forty-Two Melody" (found by several people, per the article) and viznut's (Ville-Matias
  Heikkilä) first formula, as quoted in that article, read 2026-12-13 through the same summary.
  License: none stated there. Took: formula (scratch patch only; not shipped, D1).
- Munching squares (recorded in HAKMEM): from model memory, not checked. Took: idea.
