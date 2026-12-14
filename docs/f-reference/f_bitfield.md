# f_bitfield

**Type:** Generator (one outlet), stateless; the clock lives in the patcher
**Status:** Built; helpfile written, not yet looked at. Benched 2026-12-13 (codebox 7/7, module contract 2/2).
Live by Matt the same day: menu formulas, typed formulas, preset recall, tuning, examples menu. The
texture inlet (spec story 3) is built, benched (8/8, module contract 2/2) and works with a ramp and `f_lfo` (Matt).

_Written 2026-12-13 from `src/f_bitfield/`, `package/javascript/f_bitfield_formula.js` and
`.specify/f_bitfield/`._

## What it does

Every cell of a grid evaluates a small integer formula and keeps the low 8 bits, after the idea of
bytebeat. Pick a built-in formula from the menu, pick an example, or type your own.

## Controls

| Control | Message | What it does |
|---|---|---|
| Formula | `formula 0-5` | XOR, AND, OR, Blocks, Two counters, Base digits. Loads the two starting numbers |
| Examples | (panel only) | Puts a ready-made formula in the text box and runs it |
| Text box | (panel only) | Type a formula and press return |
| Shift / Block / Diff / Base | `num` | The menu formula's number; the label says which. No effect on a typed formula |
| Cells | `cells 1-512` | Square cells across the width |
| Speed | `speed 0-600` | Time steps per second; 0 holds |
| Mask | `mask 0-255` | Which bits are kept (menu formulas only) |
| Mod | `modulus` | Wrap the result at this number; 0 is off |
| Thresh | `threshold` | Light below the value, dark above; 0 is off |
| Bit | `bit 1-8` | Show one bit; wins over Thresh |
| Color | `color 0/1` | The value three times, a third of its range apart |
| Offset | `offset 0-1024` | Time steps a white texture adds, cell by cell. Nothing patched adds none |

Bypass is black. A preset stores the typed text (`pattr formula_store`).

## Writing a formula

| Name | Meaning |
|---|---|
| `x`, `y` | the cell's column and row, from the start of the matrix |
| `t` | a counter, `y * cells + x`, which advances one row per time step |
| `f` | the number of time steps so far |

Operators, as in C: `+ - * / %`, `<< >>`, `< > <= >= == !=`, `& ^ |`, `~`, brackets, decimal or `0x`
numbers. The result's low 8 bits are the brightness.

### Moves

- `x ^ y`, `x & y`, `x | y`: nested squares that repeat at powers of two.
- `x + y`, `x - y` inside a bit operator: turns the squares into diamonds.
- `v ^ (v >> 1)`: reorders the steps of a ramp.
- `x * y`: hyperbolas. `x * x + y * y`: circles. Shift them down (`>> 4`, `>> 5`) to widen the bands.
- `% n`: repeats every `n`. On `x` and `y` it tiles; on a result it bands, more so with a `* k` after.
- `>> n`: divides by 2^n, so coarser blocks or wider bands.
- `== 0`, or `& 1` then `* 255`: two tones.
- `+ f` at the end: brightness cycles. `f` inside (`(x + f) ^ y`): the shape itself moves.
- `t`: scan-line textures; `t % 255 ^ t % 257` beats two nearly equal counters.

### Things that catch you

- `x % 40 * x % 40` is `((x % 40) * x) % 40`. Bracket each part.
- `==` binds tighter than `&`, so write `((x & y) == 0)`.
- A result from 0 to 1 is nearly black: multiply by 255.
- Bit operators see the low 16 bits, and `*` keeps the low 16 bits of the product.
- `/ 0` and `% 0` give 0.
- `t` wraps after 32256 time steps (about 9 minutes at speed 60).
- Each load hitches about a quarter second (Matt, live). At least 10 bit operators work.

## Examples

The panel's menu (all ours; `EXAMPLES` in `src/f_bitfield/definition.py`).

| Formula | Picture |
|---|---|
| `( x ^ y ) + f` | nested squares |
| `( x & y ) * 4 + f` | repeating shaded tiles |
| `( x + y ^ x - y ) + f` | diamonds |
| `( x ^ y ) * 5 + f` | broken squares with diagonal chains |
| `( x ^ x >> 1 ) + ( y ^ y >> 1 ) + f` | soft blocks with small dark crosses |
| `( x + y & x - y ) * 3 + f` | woven diamonds |
| `( ( x + f ) ^ y ) % 17 * 15` | fine weave, moving |
| `( x * y + f * 64 ) >> 5` | hyperbolas |
| `( x * x + y * y >> 4 ) - f * 4` | rings from a corner |
| `( x * x + y * y ) % 251 + f` | moiré circles |
| `( x * y ) % 31 * 8 + f` | tiled whorls |
| `( x % 32 ) * ( y % 32 ) + f` | tiles of arcs |
| `( x >> 3 ) * ( y >> 3 ) * 9 + f` | blocky rings |
| `( ( x & y + f ) == 0 ) * 255` | Sierpinski triangles, moving |
| `( x * x + y * y + f * 64 >> 6 & 1 ) * 255` | two-tone rings |
| `( t % 255 ^ t % 257 ) + f` | diamonds from two counters |

Picture words are from offline renders at 256 cells, gray (Claude, 2026-12-13).

## References

The idea: bytebeat, short integer formulas of a counter (Ville-Matias Heikkilä, "viznut", and others).
The formulas and examples are our own or plain operators.

## Sources

- The idea: bytebeat (Ville-Matias Heikkilä, "viznut", and others). `ideas/bytebeat_video.md` lists
  what was read.
- The formulas and examples use general operations and are our own; none is copied from a source.
  Sierpinski from `x & y` and circles from `x * x + y * y` are common mathematics, from model memory.
