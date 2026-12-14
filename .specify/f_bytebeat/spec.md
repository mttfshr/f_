# Spec: f_bytebeat (a generator that draws small integer formulas)

_Created: 2026-12-13 (Claude, offline). **Status: draft. Nothing is built as a module.**_
_Idea note: `ideas/bytebeat_video.md`. A scratch patch (`scratch/build_bytebeat_xor.py`, gitignored)
was seen live by Matt the same day: "it works, really fun to play with". Matt asked for this spec;
every choice in it is Claude's proposal unless it says otherwise. `f_bytebeat` is a working name._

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

## User stories

### 1. Play a pattern (P1)

The player drops the module in, sees a pattern with nothing patched, picks a formula, and changes its
numbers, cell size, speed and color.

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

## Requirements

- **FR-001** Each output value is an exact integer result: the formula, then the low 8 bits, shown as
  0 to 1. A right shift uses the full counter, not its low 8 bits.
- **FR-002** A formula menu. Each entry reads either **coordinates** (cell `x`, `y`) or a **counter**
  `t = y * row_width + x`, where `row_width` is the number of cells across.
- **FR-003** Up to four numbers per formula: three shifts and one 8-bit mask. Controls a formula does
  not use have no effect.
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
more formula copies in the codebox than the compiler takes. Twelve expanded copies of the bit loop
rendered black in the scratch patch and two to four worked (cause inferred; no console message seen).

## Success criteria

1. Matt finds it worth playing after a session with the finished panel.
2. Every formula matches an integer reference on the codebox bench, at default and random numbers.
3. Story 2 and the cost budget pass.

## Edge cases

- Cells above 256: coordinates pass 8 bits and the pattern repeats or changes. Allowed.
- More cells than pixels: aliasing. Proposed: cap cells at the render width.
- A shift large enough to give 0: a flat or black field. Allowed; not clamped.
- Mask 0: black.
- The counter must stay below 2^24, where float32 stops holding every integer.

## Open questions for Matt

1. **Which formulas of our own?** (The source of them is decided below; the set is not.)
2. **Speed per frame or per second?** The scratch patch steps per frame. Per second behaves the same
   at any frame rate.
3. **Dials or number boxes** for the shifts and mask? (Settle with the panel layout rules.)
4. **Is the texture inlet in the first version,** or added after playing with it?
5. **Name.**

## Out of scope

Typing a formula freely (needs a recompile from a message; untested), audio output or input, and an
image-processing mode.

## Sources

- Idea note: `ideas/bytebeat_video.md`
- Bytebeat: one line of music history (Kasser Synths, no author named),
  https://kassersynths.com/bytebeat-one-line-music-history-psg-fm/, read 2026-12-13 through a
  subagent's summary. License: not checked. Took: idea, formula (`t&t>>8`).
- The "Forty-Two Melody" (found by several people, per the article) and viznut's (Ville-Matias
  Heikkilä) first formula, as quoted in that article, read 2026-12-13 through the same summary.
  License: none stated there. Took: formula (scratch patch only; not shipped, D1).
- Munching squares (recorded in HAKMEM): from model memory, not checked. Took: idea.
