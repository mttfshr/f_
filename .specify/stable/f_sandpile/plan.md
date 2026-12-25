# Plan: f_sandpile

_Created 2026-12-17 (Claude, offline). Spec: `spec.md` (D1 to D11). Nothing built._

## Summary

A generator with memory, two outlets. A pix loop holds the sand at one texel per cell; a last stage
draws it at the render size. Model: `f_ca` (hold and step loop, clock, counted reset, grid-sized
float32 state, square cells).

## Stages

```
hold -> step1 -> step2 -> step3 -> step4 -> view (out0 heights, out1 topplings)    step4 -> hold (feedback)
```

The four step stages run one codebox. Each applies one generation if one is still owed and copies
otherwise. The first to see a new clock count owes `min(new - old, 4)`; the difference is taken modulo
the clock's range, so its wrap (about 73 minutes at speed 240) is not a jump.

## State

| Channel | Holds |
|---|---|
| R | grains in the cell, a whole number |
| G | generations since the cell last toppled: 1 just now, 0 never (the view turns it into the trail) |
| B | 8 x clock count + generations still owed (stays below 2^24) |
| A | last reset count applied, plus 2 |

## One generation

`t = floor(z/4)` in each cell; `z' = z - 4t + t(left) + t(right) + t(up) + t(down) + drop`. Beyond the
edges reads 0, so grains leave. Both `t` and the drop are whole numbers.

**Drops.** Spread: a cell gets one grain with chance `rain x weight / (cells in the grid)`, weight 1,
or the texture's luma when one is patched. Center: the middle cell gets `rain` grains, the fraction
rounded at random. `rain = 64 x knob^3`, default knob 0.4 (about 4).

**Random numbers.** The `f_ca` modular hash (our own code), per cell, generation and reset count, with one
change (T001): its high digit is now the sum of both chains. As it was, a cell's high digit ran through
every value once per 4091 generations, so rare drops came evenly spaced. The
chance per cell at rain 4 is about 0.0001 on a 256 x 144 grid and about 0.0000005 at one cell per
pixel; the hash resolves about 0.00000006, so the low end of the dial gets coarse on the finest grids.
Not measured.

## Controls

| Control | Range | Default | Widget |
|---|---|---|---|
| `drop` | Spread / Center | Spread | menu |
| `start` | Random / Empty | Random | menu, applies at reset |
| `reset` | button, message | | button |
| `rain` | 0-1 (0 to 64 grains) | 0.4 | dial |
| `speed` | 0-240 | 60 | dial |
| `cells` | 1-3840 | 256 | numbox; a change restarts |
| `trail` | 0-1 | 0.9 | numbox |

Widgets to be confirmed against the `vsynth-bpatcher` widget rules when the definition is written. One
texture inlet: drop weight, ignored in Center.

## View

Square cells, as `f_ca`. Out0: `min(z, 3) / 3`. Out1: `trail^(since - 1)`, so topplings from the
generations between two frames still show. Bypass blacks this stage only.

## Cost

Measured as upper bounds at T005 (`tasks.md`): <= 2.09 ms at 256 cells, <= 3.69 ms at one cell per pixel. The
estimate made before the bench follows.

Inferred from `f_ca`'s bench (step about 0.24 ms at 256 cells, view about 0.73 ms at
1080p, hold not counted): four steps come to about 1.7 ms, near the 2 ms line. At one cell per pixel
about 3.5 ms or more. Each sandpile step reads fewer cells than `f_ca`'s and draws the same hash, so
these may be high. T005 measures; over 2 ms at the default grid goes to Matt with the choices (fewer
stages, a cheaper hash, a lower cell cap).

## Verification

NumPy mirror in integers: conservation (grains in = grains held + grains lost), order independence,
four-fold symmetry of the center pile, drop rate and weighting, trail recurrence. Bench: short runs
against the mirror from a fixed state with rain 0 (exact), the owed count over several frame advances,
drops compared cell for cell if the hash allows, two render sizes (one not square).

The spec's offline table was run on 256 x 256; the default grid at 16:9 is 256 x 144. The mirror
reruns it at that shape and fixes the random start's mix of heights before codebox work.

## Phases

0. Mirror, codeboxes, bench, cost.
1. Module: avalanches, trail, rain from a texture (stories 1 to 3).
2. Center pile (story 4).
3. Conventions and close.

## Version 2: threshold image, mask, wind, leak (spec stories 5 to 8, D12 to D17)

_Planned 2026-12-17 (Claude, offline). Nothing built. Replaces "Stages", "State" and "One generation" above
where they differ._

**Stages.** Two map stages run once a frame, before the four step stages, so the textures are sampled once
and no codebox has more than three inputs (the codebox bench's limit).

```
maps_a (rain, threshold) -> maps_b (maps_a, mask, wind) -> step1..4 (state, maps) -> view (state, maps)
```

Bang order: `maps_a`, `maps_b`, the steps, then `view`.

**Maps texture,** one texel per cell: R rain weight, G `k` + 8 x inside-mask, B and A the wind (x, y),
each -1 to 1: `wind x` the decoded vecfield where one is patched, else zero.

**State.** R grains. G becomes since + 4096 x (k - 1). B and A as before.

**One generation,** for cells inside the mask:
1. A cell's toppling count comes from the state alone: `t = floor(z / 4k) x k` with its stored `k`.
2. Wind moves `m = floor(t x |w| + dither)` grains on each axis from the upwind side to the downwind side.
   A toppling still sends `4t`.
3. Incoming grains: neighbors outside the mask give none. Leak removes `floor(incoming x leak + dither)`.
4. Add the drop, subtract `4t`, then, if the map's `k` differs from the stored one, scale by their ratio.

A cell outside the mask keeps its state, and grains sent to it are never read.

**Dither** instead of a random draw: `((xi x a + yi x b + generation x c) mod 4091) / 4091`, a different
`a, b, c` for wind x, wind y and leak. A neighbor can then work out what its giver sent without another
hash. It may show a lattice pattern; the mirror checks that first, with the hash as the fallback.

**Controls added:** `depth` 0-1 (dial, default 0.5), `wind` 0-1 (dial, 0), (`angle` dropped 2026-12-17; `wind` now defaults to 1),
`leak` 0-1 (dial, 0; chance per grain `0.1 x leak^2`). With the threshold inlet unpatched `k` is 1.

**Inlets:** 0 rain (as now), 1 threshold, 2 mask, 3 wind vecfield. Each has its own connected flag; an
unpatched vecfield reads as full -1 and must be gated. Whether the builder can route four inlets to chosen
stages is not checked.

**Cost:** not measured; more work per cell than now, at 2.09 ms already (upper bound). D16.

## Sources

As in `spec.md`. The hash, clock, sizing and reset wiring follow `f_ca` (our own code).
