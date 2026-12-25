# f_bitfield

**Type:** Generator (one outlet), stateless; the clock lives in the patcher
**Status:** Built, with a helpfile (looked at by Matt); readiness checks pass, text review run. Benched 2026-12-13 (codebox 7/7, module contract 2/2).
Live by Matt the same day: menu formulas, typed formulas, preset recall, tuning, examples menu. The
texture inlet (spec story 3) is built, benched (8/8, module contract 2/2) and works with a ramp and `f_lfo` (Matt).

_Written 2026-12-13 from `src/f_bitfield/`, `package/javascript/f_bitfield_formula.js` and
`.specify/stable/f_bitfield/`._

## What it does

Every cell of a grid evaluates a small integer formula and keeps the low 8 bits, after the idea of
bytebeat. Pick a built-in formula from the menu, pick an example, or type your own.

## Controls

| Control | Message | What it does |
|---|---|---|
| Formula | `formula 0-5` | XOR, AND, OR, Blocks, Two counters, Base digits. Loads the two starting numbers |
| Examples | (panel only) | Puts a ready-made formula in the text box and runs it |
| Text box | (panel only) | Type a formula and press return |
| Shift / Block / Diff / Base | `num` | The menu formula's number, 0-32; the label says which. No effect on a typed formula |
| Cells | `cells 1-512` | Square cells across the width |
| Speed | `speed 0-600` | Time steps per second; 0 holds |
| Mask | `mask 0-255` | Which bits are kept (menu formulas only) |
| Mod | `modulus 0-256` | Wrap the result at this number; 0 is off |
| Thresh | `threshold 0-255` | Light below the value, dark above; 0 is off |
| Bit | `bit 0-8` | Show one bit, 1 (finest) to 8; wins over Thresh; 0 is off |
| Color | `color 0/1` | The value three times, a third of its range apart |
| Offset | `offset 0-1024` | Time steps a white texture adds, cell by cell. Nothing patched adds none |

Bypass is black. A preset stores the typed text (`pattr formula_store`).

## Writing a formula

| Name | Meaning |
|---|---|
| `x`, `y` | the cell's column and row, from the start of the matrix |
| `z` | the bits of `x` and `y` interleaved (x0 y0 x1 y1 ...): cells numbered quadrant within quadrant. Bit operators see 16 bits of it, enough up to 256 cells |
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
- `f >> 8` where a number would go: the figure changes in sections (about every 4 s at speed 60).
- `z >> 8`: large blocks by quadrant; `z + f` runs one count through them (not seen in Max).
- `+ f` at the end: brightness cycles. `f` inside (`(x + f) ^ y`): the shape itself moves.
- `t`: scan-line textures; `t % 255 ^ t % 257` beats two nearly equal counters.

### Things that catch you

- An examples-menu entry that starts with `(` and ends with `)` shows grayed out; end it with `+ 0`.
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
| `( x ^ y ) * ( ( f >> 8 ) % 7 + 1 ) + f` | squares that change in sections |
| `( x & y + ( f >> 6 ) ) * ( ( f >> 9 ) % 5 + 3 ) + 0` | tiles that slide and re-scale |
| `( x * y >> ( ( f >> 9 ) & 3 ) + 2 ) ^ x + f >> 4` | hyperbolas against drifting bands |

Picture words are from offline renders at 256 cells, gray (Claude, 2026-12-13). The last three are
described from the math, not rendered; Matt ran them live (2026-12-16): "the formulas look great".

## References

The idea: bytebeat, short integer formulas of a counter (Ville-Matias Heikkilä, "viznut", and others).
The formulas and examples are our own or plain operators.
XOR squares over a counter are an old display hack, "munching squares".

The outlet is an ordinary texture; it suits processors such as `f_halftone`, `f_droste` or
`f_vf_warp` as a source (not tried).

## Provenance

- **Used:**
  - Bytebeat, the idea of a short integer formula of a counter with the low byte kept (Ville-Matias
    Heikkilä, "viznut", and others). Read through summaries:
    https://kassersynths.com/bytebeat-one-line-music-history-psg-fm ,
    https://arxiv.org/abs/1112.1368 ,
    http://countercomplex.blogspot.com/2011/10/some-deep-analysis-of-one-line-music.html
  - Munching squares (HAKMEM; from model memory) and https://en.wikipedia.org/wiki/Munching_square:
    the ideas of an XOR pattern over a moving counter and of lighting cells below a threshold.
  - Background on patterns in modular arithmetic and in video logic, seen only as search summaries:
    https://mathworld.wolfram.com/MunchingSquares.html ,
    https://maxwelldemon.com/2011/11/20/22-1-patterns-in-modular-arithmetic ,
    https://hackaday.com/2021/04/13/alien-art-drawn-with-surprisingly-simple-math ,
    https://websites.delta.edu/bdredman/fractals/pascal/patterns.html ,
    https://analoguehaven.com/lzx-industries/video-logic
  - Interleaving the bits of two coordinates (Morton, or Z-order), for `z`: standard technique, from
    model memory, not checked.
  - Gray code, bit reversal, Thue-Morse, other bases, Lucas's theorem, and parsing typed formulas by
    recursive descent with C precedence: standard techniques, from model memory, not checked.
  - The Kasser Synths article quotes two formulas by others (the "Forty-Two Melody" and viznut's
    first). They were tried in a scratch patch only; neither ships.
- **License and notices:** none needed; no code or constants taken.
- **Ours:** the codebox, the translator, the menu formulas and the examples, composed from general
  operators. They were not compared against the sources formula by formula.
- **How known:** recorded at the time (2026-12-13).
