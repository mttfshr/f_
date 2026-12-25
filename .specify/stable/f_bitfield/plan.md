# Plan: f_bitfield

_Created 2026-12-13 (Claude, offline). Spec: `spec.md`. Phase 1 loads in Max (Matt); Phases 0 to 3 and 5 done (Matt); Phase 4 (helpfile, close) left._

## Summary

One stateless `jit.gl.pix` generator, one outlet, built from `src/f_bitfield/definition.py`. The
codebox is a rework of the scratch patch's (which Matt has seen run), cut to the six formulas of D2.

## Technical context

- Max 9, `jit.gl.pix` codebox in the `vsynth` context; builder, menu and launcher as for other modules.
- No integer bit operators in the codebox (from model memory, unconfirmed): bits are done in floats,
  exact up to 2^24.
- Models in the repo: `f_quasi` (generator with `render_dim`, `r draw`, param bypass), `f_wavetable`
  (time from Vsynth's `vs_newTime`).

## Constitution check

- 2, codebox before patcher: Phase 1 is codebox, mirror and bench only (mechanical: mirror, bench).
- 4, spec before building: done (judged).
- 6, numbers before eyes: every formula against an integer reference (mechanical: bench).
- 7, 2 ms at 1080p: cost bench T008 (mechanical). Not measured.

## Structure

```
src/f_bitfield/{definition.py, codebox_bitfield.gen}
tests/modules/bitfield/{test_bitfield.py, bench_bitfield.py}
package/patchers/f_bitfield.maxpat          (built)
package/help/f_bitfield.maxhelp
docs/f-reference/f_bitfield.md
```

## Decisions

1. **Archetype `dual`, one outlet, `@type char`.** Bytes over 255 are exact in char. Inlet 0 goes
   through `vs_inState`, unused until Phase 3, where it becomes the offset texture. Bypass is
   `bypass_gate` and always gives black, connected or not (FR-009): the texture is not a picture source.
2. **Size from `render_dim`.** `dim` reads 1 live. Cells: `x = floor(norm.x * cells)`,
   `y = floor(norm.y * height * cells / width)`, so cells are square. `cells` is capped at the width.
3. **Time (D3).** Vsynth's `vs_newTime`, wired as in `f_wavetable` (it counts seconds). The patcher
   turns its 0..1 phase into a whole step count, `int(phase * 1048576)`, sent as `time_step`; the speed
   control is in steps per second (the patcher divides by 1048576). One jump per 2^20 steps at most
   (4.8 hours at 60 steps/s), and counter plus step stays under 2^24. The scratch default, 1 step per
   frame, is 60 steps per second here.
4. **One formula path, one bit-loop call.** XOR, AND, OR, blocks, two counters and base digits share
   one `bits8`. It keeps the codebox small. (The limit once inferred from a black render with twelve
   copies is in doubt: a typed formula with 10 or so ran, Matt, 2026-12-13.)
5. **Two numbers, not four** (spec FR-003 as revised): `num_a` and `bit_mask`. Choosing a formula loads
   its starting values and renames the `num_a` label (Shift, Block, Diff, Base; FR-014) by a message
   to the label box. Whether preset recall restores `num_a` after the menu's load is unknown (T012).
6. **Widgets by role** (vsynth-bpatcher, "Widget roles and panel layout"): menu `formula` (six
   choices); dials `num_a`, `cells`, `speed` (primary, first row); number boxes `bit_mask`, `mod_n`,
   `thresh_at`, `bit_show` (secondary, second row); title-bar toggle `color_on` (choice of two).
7. **Names** are prefixed where a bare word could be a pix attribute or a reserved name: `formula_sel`,
   `num_a`, `bit_mask`, `mod_n`, `thresh_at`, `bit_show`, `color_on`, `time_step`.

## Starting values

| Menu entry | num_a (meaning, range) | bit_mask |
|---|---|---|
| XOR, AND, OR | 0 (shift, 0-16) | 255 |
| Blocks | 5 (block size 2^n, 0-16) | 7 |
| Two counters | 1 (period difference, 1-32 on the dial) | 255 |
| Base digits | 3 (base, 2-16) | 255 |

Other defaults: XOR, cells 256, speed 60, modulus, threshold and bit plane off, gray.
The base-digits upper range of 16 is Claude's choice, to be tuned live. Built with one `num_a` dial
range for all formulas, 0-32 (the codebox clamps), so preset recall cannot clip it.

## Verification

| Story | Mechanism | When |
|---|---|---|
| US1 play | manual: Matt plays it in a Vsynth chain | Phase 2 end |
| US2 any size | bench at two sizes, one not square | T007 |
| US3 texture | bench (nothing connected is identical) and manual ramp and `f_lfo` | Phase 3 end |

## Phases

0. Codebox and numbers (blocks everything).
1. Module build (US1 and US2).
2. Live tuning with Matt.
3. Texture inlet (US3, droppable).
4. Library conventions (FR-010) and close.
5. Typed formulas (US4, D6, droppable): a script translates the text to codebox math, writes a
   `.genjit` and sends `gen <name>` to the pix, then re-sends the controls. The template must come
   from `codebox_bitfield.gen` so there are not two copies of the shading code. Open until T023: where
   files are written and removed. The typed text is stored in `pattrstorage` (Matt, 2026-12-13). Tried only in the scratch patch
   (`scratch/bf_formula.js`), with the controls re-sent after 300 ms.

## Sources

As in `spec.md`. Nothing further was read while planning; the repo's `f_quasi` and `f_wavetable`
definitions and Vsynth's `vs_newTime` patcher (offline read, wiring behavior only) were consulted.
