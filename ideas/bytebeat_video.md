---
theme: standalone
status: built
checked: 2026-12-13
summary: Whether bytebeat's counter-formula-truncate idea carries over to video. It does, best as f(x, y, t) per pixel; a scratch patch with adjustable formulas was fun to play (Matt); module f_bitfield built, with typed formulas, examples and a texture inlet (Matt, live). Picture variables proposed 2026-12-16.
axes: authored, signal-generate, field
---

# Can bytebeat be translated to video synthesis?

_History: 2026-12-13, Claude, at Matt's request, from the Kasser Synths article below. Read offline
(the article through a subagent's summary). Nothing was built, run or seen in Max (a scratch patch was written later the same
day; see below)._

## Question

Bytebeat makes music from one short expression of a counter `t`, keeping only the low 8 bits, played
at 8 kHz. Do the ideas behind it translate to video synthesis?

## Answer

Yes, and in some ways video suits it better than audio does. The part that carries over is not the
sound but the recipe: **no stored state, one counter, a tiny expression, wraparound as the only
shaping.** A shader is already a function evaluated independently per sample, so any frame can be
computed directly from its index. The result is a pattern generator, not an image processor. That
is a judgment from the math.

What bytebeat does, restated for a picture:

| In audio | What makes it work | In video |
|---|---|---|
| Byte wraparound | a ramp for free | `fract()`: repeated gradients, contour bands |
| `t * k` | pitch, harmonics of one base ramp | spatial or temporal frequency |
| `t >> n` | slower clocks, one per octave | coarser blocks, slower motion |
| AND / OR / XOR | one square wave gating another | nested grids and self-similar figures |
| One line of code | a huge space, explored by editing | the formula is the patch |

The octave ladder is the interesting part: one expression gets fine texture, large structure and slow
change from different bits of the same number. In sound those are timbre, melody and form; in a
picture they are grain, composition and movement (inferred, by analogy).

## Three readings of `t`

1. **`t` is the pixel clock (literal).** `t = frame * W * H + y * W + x`, the order a raster is
   scanned. This is the closest to analog video synthesis, where a waveform's frequency against line
   and frame rate decides whether it shows as vertical bars, diagonals or rolling bands. The look
   depends on the render size. At 1920 x 1080, W * H = 2073600 = 8100 * 256, so plain `t` does not
   move at all, and each row holds 7.5 ramps (arithmetic, not observed).
2. **`t` splits into coordinates (recommended).** `v = f(x, y, t)` per pixel, `t` in frames. The
   formula `t & t >> 8` drawn 256 samples per row is a Sierpinski figure in the article; it is the
   same thing as `x & y`. Then `(x ^ y)` animated by `t` gives moving self-similar squares (the old
   "munching squares" display hack). Independent of render size if `x` and `y` are integer cells
   with a cell-size control.
3. **`t` is only time.** One value per frame, used as a control signal. At 60 samples a second a
   formula written for 8000 mostly reads as flicker or noise unless `t` is scaled down. It would be a
   stepped, sequencer-like modulator. The least new of the three: see `f_lfo`.

A fourth route needs no new code: run the formula at audio rate in `gen~` and draw the signal with
Vsynth's audio-to-texture path (`vs_audio2video`, `vs_wfg_av`). That is reading 1 with someone
else's scan. Not tried, and how those modules lock the signal to the frame was not checked.

## What does not carry over

- **Pitch and rhythm.** The musical payoff of a formula does not predict its picture. A dull tune may
  look good and a good one may look like static. Choose formulas by eye.
- **Bits are hard-edged.** Per-bit patterns alias when scaled, rotated or warped. They want integer
  pixel cells and no interpolation; feeding them through `f_droste` or `f_mobius` would shimmer
  (inferred).
- **8 bits is a choice here, not the format.** Truncate deliberately with `mod(v, 256) / 255`;
  float textures would otherwise just clip.
- **Color has no audio counterpart.** Options: a different formula per channel; one formula with a
  time or bit offset per channel; or bytes 0, 1 and 2 of one wider result as R, G, B.

## Making it in gen

- **Bit operators.** I believe GenExpr in `jit.gl.pix` has no integer bitwise operators (from model
  memory; `gpu_gems_research.md` says the same, unconfirmed). Bits can be done in floats: bit `k` of
  `v` is `mod(floor(v / 2^k), 2)`, and AND / XOR are then per-bit products and sums. An 8-bit AND is
  an 8-term sum, so a formula with several operators costs some tens of operations per pixel. Likely
  cheap (inferred, not measured).
- **Precision.** float32 holds integers exactly only up to 2^24 (about 16.7 million). The literal
  pixel clock passes that in about 8 frames at 1080p, so keep `frame`, `x` and `y` separate and wrap
  each step. `+` and `*` can be wrapped to 256 as you go; a right shift cannot, because it needs the
  high bits.
- **CPU route.** `jit.op` has bitwise and / or / xor / complement (checked in its maxref), on char
  matrices. Fine for a quick sketch at low resolution, not for a module.

## Module shape, if it went ahead

A generator with no required input:

- a menu of a few formula families rather than a free text field, each with two or three integer
  coefficients on number boxes (the performable part)
- `cell` (pixel size of one step of `x` / `y`), `rate` (how fast `t` advances), `bits` (how many low
  bits to keep), a color mode
- an optional texture inlet that offsets `t` per pixel, so an image or an LFO can bend the pattern
  (the main thing analog-style patching would add)

A free-typed formula is the truest translation, since editing is the instrument. It would mean
rewriting and recompiling a codebox from a patcher message; whether that is smooth enough to perform
with is unknown.

**Cheapest first test:** one scratch `jit.gl.pix` with `x ^ y` and `(x ^ y) + t` kept to 8 bits.
Ten minutes of looking answers whether this is worth a module.

2026-12-13: that scratch patch is written (`scratch/build_bytebeat_xor.py` makes
`scratch/bytebeat_xor.maxpat`; both gitignored). The float XOR was checked in Python against integer
XOR for all 8-bit pairs. The patch has not been opened in Max.

Seen live, 2026-12-13 (Matt, screenshot): it renders, with the nested XOR squares in both windows and,
in the animated one, hard black-to-white edges where the byte wraps. Matt: "looks great so far".
Speed 1, cells 256; other settings not reported.

Same day, after that look: a formula menu (`x ^ y`, `x & y`, `x | y` on coordinates; `t & t>>8`,
`t * (42 & t>>10)` and viznut's first formula on a raster counter `t = y * cells + x`) and a color
toggle (the byte read three times, a third of the range apart). The float versions match integer math
in Python. That version rendered black in Max (Matt, 2026-12-13). The bit loop's call sites were
cut from twelve expanded copies to four, on the inferred cause that the codebox exceeded the gen
compiler's limit (no console message seen). The smaller version was then seen live
(Matt, 2026-12-13): "really interesting so far". Which formulas, cell counts and the color toggle
were tried was not reported. That it now renders supports the compiler-limit cause (inferred).

2026-12-13, later: the scratch patch's constants are now adjustable (shifts A, B, C and a mask;
choosing a formula loads its original values). The templates match integer math in Python. Seen
live (Matt, 2026-12-13): "it works, really fun to play with". This answers the open question of whether
a formula menu keeps the fun, at least with adjustable constants; live typing was not tried.

2026-12-13: a module spec is drafted at `.specify/stable/f_bitfield/spec.md`
(named `f_bitfield` and planned the same day, Matt; `plan.md` and `tasks.md` beside it).

2026-12-13, typed formulas: a second scratch patch (`scratch/build_bytebeat_type.py` and
`scratch/bf_formula.js`, gitignored) has a text box. The script translates a C-like formula of `x`,
`y`, `t`, `f` into codebox math, writes a `.genjit` and sends `gen <name>` to the running pix. The
translator matched integer math offline (19 formulas, random values; Claude). **Seen live by Matt:**
it renders and changes on a new formula; each load hitches about 0.25 s; at least 10 or so `& | ^`
operators work; no console errors. So the earlier reading, that twelve copies of the bit loop made
the menu patch render black because of a compiler limit, is in doubt: the cause is not known.

## What already overlaps

Nothing found that does bit-logic patterns. Looked at: `module-inventory.md`, a text search of
`ideas/`, `docs/` and `src/` for bytebeat and bitwise terms, matching lines in `jit_fx.md` and
`jit_fx_vs_ideas.md` (not the whole of either), and Vsynth patcher names.

- `f_wavetable`: the nearest relative (stripe generator with FM and a phase accumulator), but it
  reads a drawn table, not an expression.
- `f_halftone`: its Bayer mode already uses per-bit XOR math in a codebox
  (`src/f_halftone/codebox_halftone.gen`), so float bit extraction is proven in this library.
- `jit.fx` `bitcrush`: reduces the color levels of an input. It quantizes; it does not generate.
- `genexpr_interpreter.md`: unrelated despite the name (testing codeboxes offline).

No grade in `jit_fx_vs_ideas.md` changes.

Gate: `P-pattern-gen` (further generators) reopens if Matt wants another generator; this note would
be a candidate under it.

## Open questions

- Which reading does Matt care about: a texture generator (2), a signal-like raster (1), or a
  modulator (3)?
- Does a formula menu keep what makes bytebeat fun, or is live typing the point?
- Do the known audio formulas look like anything at 256 pixels per row, beyond the Sierpinski one?

## Formula families and adjacent techniques (2026-12-13, research for the spec)

_Claude, from web searches and two subagent page reads. None of the families below has been drawn or
tried unless it says so. "Ours" means the picture formulas would be written here (spec D1); the
operations themselves are general and mostly old._

| Family | What it does in a picture | Basis |
|---|---|---|
| Bit logic on coordinates (`x`, `y`, shifts, mask) | nested squares and triangles | tried (scratch patch) |
| Threshold instead of gray: light where value < n | hard one-bit figures; sweeping n grows them. The classic munching squares is drawn this way | MathWorld, search summary |
| One bit plane: show bit k only | one "octave" of the pattern; k picks coarse or fine | search summary |
| Arithmetic then a modulus that is not a power of two (`x*y`, `x*x + y*y`, `x ^ y`, all mod n) | breaks the square grid: rings, stars, woven figures that change sharply with n | Maxwell's Demon and Hackaday, search summaries |
| Counter times a value picked by slower bits | each block gets its own stripe frequency (viznut's pitch technique, in space) | viznut |
| Add or subtract a constant before truncating | moves where the wrap falls; isolated hard flashes | viznut (percussive sounds) |
| Two counters with nearly equal periods (256 and 255) | slow beating, like moiré | viznut (drones) |
| Digits in another base instead of bits (add digits mod 3, 5) | the same self-similarity on a 3 x 3 or 5 x 5 grid | inferred; from model memory |
| Pascal's triangle mod a prime | Sierpinski-like figures for each prime; computable per pixel digit by digit | Dave's Web Corner (search summary); the per-pixel method is from model memory |
| Gray code, bit reversal, parity of the bit count (Thue-Morse) | reshuffle the same coordinates: smoother steps, dither-like scatter, non-repeating checkers | from model memory |

The most useful addition is probably **the non-power-of-two modulus**: today's formulas all keep the
power-of-two grid, and one number would break it. **Threshold** and **bit plane** are cheap output
modes that would apply to every formula instead of being formulas themselves (inferred).

2026-12-13, later: the scratch patch now has the modulus, threshold and bit plane (each off at 0).
Seen live (Matt,
2026-12-13): "great", and added to the spec (FR-011 to FR-013).

2026-12-13, later: blocks, two counters and base digits are in the scratch patch and the spec. They
match integer math in Python. Seen live (Matt, 2026-12-13):
"those work".

Adjacent techniques, not formulas:

- **Hardware video logic.** LZX's Video Logic module applies boolean operations to video-rate signals.
  The f_ form would be bit operations between two incoming textures: a processor or an `f_blend`
  mode, not this generator. `f_blend` has no bitwise modes (module inventory).
- **State.** Cellular automata and "numerical carpets" build each cell from its neighbors. They need
  feedback or multiple passes, so they are a different module.
- **A small language.** viznut moved on to a stack language (IBNIZ) to make short programs easy to
  type and mutate. The same idea would be the route to live editing without recompiling a codebox:
  an interpreter in the shader, or a chain of chosen operators (inferred).

Not found: anything on coprime (gcd) grids, or a systematic account of which moduli give which
figures.

## Picture variables (2026-12-16, proposal; not specced or built)

_Claude, from a chat with Matt. Read offline: the codebox, the translator, `definition.py` and the
module inventory. Nothing run; every picture described here is inferred._

**Question.** Is there more power next to `f_bitfield`? A formula sees only `x`, `y`, `t`, `f`, and a
patched texture can only add time. More formulas add variety; letting pictures into the formula adds
a new kind of thing to compute with.

**Proposal.** Two new names in typed formulas:

- `i`: the patched texture's value in this cell, as an integer 0-255.
- `j`: the same for a second texture.

| Formula | Expected picture (inferred) |
|---|---|
| `i ^ x ^ y` | the image scrambled through the XOR lattice, still readable |
| `( x + i ) & y` | the image bending the geometry |
| `i & 0xE0 \| ( x ^ y ) & 0x1F` | image in the high bits, pattern in the low ones |
| `i ^ j` | bit logic between two videos |

With `i` and `j` the module is a processor as well as a generator.

**What the code already gives.** The codebox reads the texture once per cell, at its center, for the
time offset (`tone`, red channel), so `i` is that value times 255. The translator needs the name in
`VARS`. `j` needs a second texture inlet and a second read, so `i` alone is the smaller first step.
Cost is not measured.

**Where to stop (Claude's recommendation, not a decision).** This tends toward live shader coding,
which already exists as a codebox in `jit.gl.pix`. What makes the module fun is that the language is
small: integers, cells and wraparound, so most lines typed make a picture. So add things to compute
with, be sparing with operations (perhaps `min`, `max`, an if-else), add no floats, `sin` or user
functions, and keep a formula to one line. Test for an addition: typed half at random, is the result
usually worth looking at?

**Set aside for now.**

- Memory (`p` for the cell's previous value, `l r u d` for neighbors), which would write cellular
  automata. Needs feedback, seeding and reset; a sibling module rather than an addition (see
  "State" above).
- Other readings of the result (palette index, vector direction, tile choice): partly patchable
  downstream.
- New coordinates (radius, angle, bit-reversed `x`): cheap, but more of the same kind.
- The performance side (stepping through your own formulas, changing one operator at a time,
  crossfading two) may matter more than new names. Each typed formula recompiles and hitches about
  0.25 s; no way around that is known.

**Overlap.** No bitwise mixing found: `f_blend` has none (module inventory); no match for bit or
boolean logic in `jit_fx.md` or `jit_fx_vs_ideas.md` (text search); Vsynth patcher names show mixers,
`vs_blendmode_mixer` and `vs_comparator`, none named for bit logic (names only, not opened). No grade
changes. No gate in `.specify/gates.md` holds this: it extends a built module, and `P-pattern-gen`
is about further generators.

**Open.**

- A patched texture would both shift time and supply `i`. Does the Offset dial at 0 suffice, or
  should using `i` turn the offset off? The default is 64.
- Unpatched reads as black, so `i & x` is blank until something is patched.
- `i` from red (as now) or luma? Per-channel color would cost three evaluations.
- Menu formulas would not see `i`; is typed and examples only enough?

## Slow time and a hierarchical counter (2026-12-16, proposal; not built)

_Claude, from Matt's point in chat. Written offline; Matt then ran the three formulas (below)._

**Matt's point.** Part of bytebeat's appeal is that one line makes the sound and also the larger
patterns, tempo and eventually the composition. The mapping to aim for is how the code adds up into a
whole screen, and that screen over time.

**Reading (Claude).** In bytebeat one number carries every timescale: low bits are tone, higher bits
rhythm, higher still form. On screen there are two ladders, space (grain to large divisions of the
frame) and time (flicker or drift to sections). Here `x`, `y` and `f` are separate, so the two do not
join, and most examples end in `+ f`, which cycles the brightness of a fixed picture.

**Slow time changes the rule.** Put high bits of `f` where a constant would go, and the figure
reorganizes in sections. At speed 60, `f >> 8` steps about every 4 s and `f >> 11` about every 34 s.
These work in typed formulas now. Seen live (Matt, 2026-12-16): "the formulas look great".
Speed, cells and how long each ran were not reported.

```
( x ^ y ) * ( ( f >> 8 ) % 7 + 1 ) + f
( x & y + ( f >> 6 ) ) * ( ( f >> 9 ) % 5 + 3 )
( x * y >> ( ( f >> 9 ) & 3 ) + 2 ) ^ ( x + f >> 4 )
```

**`z`, a counter that covers the screen hierarchically** (built 2026-12-16 for typed formulas, with the
three formulas in the examples menu; `z` not yet seen in Max). `t` runs in scan order, so its structure is
mostly stripes. `z` would interleave the bits of `x` and `y` (x0 y0 x1 y1 ...), numbering the screen
as quadrants within quadrants, so each higher bit of `z` is a larger region. `z + f` would then run
one arithmetic from grain up to the whole frame and on into form (inferred).

- A variable in the codebox and a name in the translator's `VARS`; a short per-bit loop, cost not
  measured.
- At 256 cells `z` is 16 bits, the most the bit operators see. Above 256 cells the top bits are lost
  to them.
- The result keeps its low 8 bits, so bare `z` repeats every 16 x 16 cells; `z >> 8` shows the large
  divisions.

**Effect on priority (Claude's recommendation, not a decision).** For what Matt describes, slow-time
formulas and `z` may do more than picture variables, and both are cheaper. Memory is a different
thing: it grows its history, while here any moment of a long piece is computed directly from the
counter.

## Sources

- Bytebeat: one line of music history (Kasser Synths, no author named),
  https://kassersynths.com/bytebeat-one-line-music-history-psg-fm/, read 2026-12-13 through a
  subagent's summary. License: not checked. Took: idea, formula (`t&t>>8`; the scratch
  patch also uses the two below).
- The "Forty-Two Melody" `t*(42&t>>10)` (found by several people, per the article) and viznut's
  (Ville-Matias Heikkilä) first formula, both as quoted in the Kasser Synths article above, read
  2026-12-13 through the same summary. License: none stated there. Took: formula (scratch patch
  only; decide before any of it ships in a module).
- Munching squares (a PDP-1 era display hack, recorded in HAKMEM): from model memory, not checked.
  Took: idea.
- tixy.land and similar small-expression visual toys (per-cell function of time and position): from
  model memory, not checked. Took: nothing.
- `jit.op` reference page (Cycling '74), installed with Max, read 2026-12-13 (matching lines only).
  Took: nothing beyond which operators exist.
- `src/f_halftone/codebox_halftone.gen` (this repo), matching line read 2026-12-13. Took: nothing.
- Discovering novel computer music techniques by exploring the space of short computer programs
  (Ville-Matias Heikkilä), https://arxiv.org/abs/1112.1368 (ar5iv render), read 2026-12-13 through a
  subagent's summary. License: not confirmed. Took: idea.
- Some deep analysis of one-line music programs (viznut),
  http://countercomplex.blogspot.com/2011/10/some-deep-analysis-of-one-line-music.html, read
  2026-12-13 through a subagent's summary (page truncated). License: none stated. Took: idea.
- Munching square (Wikipedia), https://en.wikipedia.org/wiki/Munching_square, read 2026-12-13 through
  a subagent's summary. License: CC BY-SA 4.0. Took: idea.
- Search-result summaries only, pages not opened, 2026-12-13, license not checked. Took: idea.
  https://mathworld.wolfram.com/MunchingSquares.html,
  https://maxwelldemon.com/2011/11/20/22-1-patterns-in-modular-arithmetic/,
  https://hackaday.com/2021/04/13/alien-art-drawn-with-surprisingly-simple-math,
  https://websites.delta.edu/bdredman/fractals/pascal/patterns.html,
  https://analoguehaven.com/lzx-industries/video-logic
- Gray code, bit reversal, Thue-Morse, digit-wise operations in other bases, Lucas's theorem: from
  model memory, not checked.
- Image bits mixed with pattern bits by masking, and bit logic between two pictures: standard
  techniques, from model memory, not checked. Took: idea (2026-12-16; nothing built).
- Interleaving the bits of two coordinates (Morton, or Z-order): standard technique, from model
  memory, not checked. Took: idea (2026-12-16; nothing built).
