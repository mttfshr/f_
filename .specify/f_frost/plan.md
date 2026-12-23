# Plan: f_frost

Spec: `spec.md`. Created 2026-12-22 (Claude, offline). Planning only: nothing is built, run in Max, or seen live.
**D1 to D6 in the spec are Claude's proposals and Matt has not answered them.** This plan assumes them; "If Matt answers differently" says what would change.
The decisions P-1 to P-14 are also Claude's and unreviewed. "Offline" means run in NumPy on 2026-12-22 (`spike/`). "Inferred" means worked out, not run.

## Summary

A generator with an optional picture. The picture is shrunk, blurred twice and slowed; where it is lighter than its surroundings
the ice melts. The ice lives on a grid of hexagonal cells kept in a float32 texture, stepped 0 to 8 times a frame by a clock, and
one stage draws it at the render size with sharp edges.

## Chain, per frame

```
inlet 1 (picture) -> vs_inState -+-> small -> blurx -> blury -> lag <-> hlag       (128 x 128: warm = near blur - wide blur, slowed)
                                 |                               |
                                 |     hold -> pass (reads warm) -> s1 -> ... -> s8 -> hold      (the grid, float32)
                                 |                                             |
                                 +-------------------------------------------> view -> outlet 0 ice, outlet 1 mask   (render size)
```

| Stage | Reads | Writes | Size, type |
|---|---|---|---|
| `small` | picture, 4 x 4 taps per texel; with nothing patched it draws two warm spots | R brightness | 128 x 128 float32 |
| `blurx`, `blury` | the stage before | R near blur, G wide blur | 128 x 128 float32 |
| `lag`, `hlag` | near minus wide, and its own last output | R warm, B valid | 128 x 128 float32 |
| `hold` | `s8` (feedback) | copy | grid, float32 |
| `pass` | `hold`, `lag` | clear, new seeds, warm copied into the state | grid, float32 |
| `s1` to `s8` | the stage before | one growth step if its number is below `n_steps`, else a copy | grid, float32 |
| `view` | `s8`, picture (for bypass) | outlets 0 and 1 | render size, float32 |

State texel: **R** water (1 or more is ice), **G** seconds since it froze, **B** warm (the slowed picture at this cell), **A** 2.
There is no frozen flag: ice is exactly R >= 1, as in the paper and the spike. A = 2 marks a live texel, because a fresh texture
reads 0 or 1 there (the trick is `f_ca`'s, `src/f_ca/codebox_step.gen`).

## What the offline checks showed (Claude, 2026-12-22; made-up pictures, none from a camera)

| Question | Result | Script |
|---|---|---|
| Are arms six-fold in pixels? | With rows sqrt(3)/2 apart: all six arms 225 px at 16:9, 1:1 and 9:16. With square rows, as the spike has, four of the six would be 252 px | `spike/checks.py shape` |
| Does doubling the grid keep the look? | **No.** Arms are a fixed number of cells wide (37 to 39 edges per 100 cells at every size), so they are half as wide on screen. Half cover takes 10 s instead of 5 s | `checks.py gridtest` |
| Can it be compensated? | Speed: yes, exactly, with steps in proportion to the rows (5 s at 180, 360 and 540 cells high). Width: no. Cutting the topping up to a quarter made the arms finer, not wider (42 per 100 cells) | same |
| Busy clip, Fill 0, true hex, closed edges | Lowest contrast over median 0.58 (180 cells high) and 0.52 (360) at a 1.1 s lag; limit 0.25 | `spike/life.py clip` |
| Unconnected, five minutes, Fill 0 | 270 cells high: ice 42 to 49%, gaps 49% of the cold part at five minutes, finite. The same with no new seeds | `spike/final.py` |
| A still picture, five minutes, Fill 0 | Settles at 51% ice (half gaps) and stops dead: 0 cells changing. The spec's 95% was with the gain on | `final.py` |
| A light that comes and goes | Half the hole refreezes in 3.6 to 3.7 s at a lag of 0.2 or 1.1 s, 6.3 s at 3.3 s | `life.py light` |
| Vapor and Fill | Vapor mostly changes speed (2,750 steps to cross at 0.2, 280 at 0.7, 70 at 0.9), with the shape much the same up to 0.7 and spiky stars at 0.9. **Plates come from Fill at low Vapor, not from Vapor** | `spike/extra.py`, `vapor_fill.png` |

Stills for Matt, nothing patched, 75 s in, in `scratch/experiments/picture_materials/frost_plan/` (local, gitignored): `shade_age.png`, `shade_edge.png`, `shade_even.png` (180 cells high on top, 360 below),
`shade_crop.png` and `enlarge.png` (1080p crops at 180, 270, 360), `bent.png`, `vapor_fill.png`.

## Decisions

**P-1. Archetype: `source`, `f_fn`'s shape.** It makes a picture alone, so it is a generator with an optional picture on inlet 1 (`mod_inlets`, which
brings `vs_inState`). A `[t b b ...]` on `r draw` bangs the stages in order, drive first, so the warm map is ready before `pass`; state arrives on cold inlets
and the loop advances once a frame (`src/f_fn/definition.py`). `render_trigger: "inlet"`, so no second trigger.

**P-2. Hex cells on a square texture.** One texel per cell. Odd rows sit half a cell to the right, so a row's neighbors above and below are columns
i-1 and i (even row) or i and i+1 (odd row), as in the spike's `nb()`. New here: rows are sqrt(3)/2 of a cell apart. With C cells down the frame,
`rows = round(C / 0.8660254)`, `cols = round(C x W / H)`. The cell center in frame heights is `((i + 0.25 + 0.5 x odd) / C, (j + 0.5) / rows)`.
**The spike and its clips do not have the row spacing** (it shows one texel per pixel), so its crystals are about 15% too tall.

**P-3. Closed edges, no wrap.** Reads use `boundmode="clamp"`. The spike wraps, so ferns grow in from the far side, where the picture is different. Closing
the edge also frees the row count from having to be even. All offline runs above use it.

**P-4. One step, one stage, 19 reads.** Whether a neighbor's vapor may move depends on that neighbor's neighbors, so a step looks two cells out: 19 cells. One stage
with 19 `nearest()` reads, not two stages with 7 each: half the textures and simpler to compare with the mirror. The other is the fallback if it costs too much.
The step, with s the water:
- a cell is *held* if it or any of its six neighbors is ice; free vapor u = 0 there, else u = s
- held: `s + mean6(u) / 2 + fill`; free: `s + (mean6(u) - s) / 2 + 0.02 (vapor - s)`
- warm above Melt: a cell that is not ice may not freeze; ice loses 0.06 a step, and below 1 it goes straight to the vapor level
- the ceiling is 1.6; G adds the step's length while the cell stays ice, else 0

The first two lines at `0.02 = 0` are the paper's model (alpha = 1). The topping up, melting and ceiling are ours. Dropping melted water to the vapor level is new since
the spike: it cut the single cells that flash on the melting rim from 262 to 176 a second (offline); the rest grow honestly and are then caught by the warm.

**P-5. Growth in seconds.** `f_pendulum_field`'s accumulator: `cpuclock` gives the frame time (capped at 100 ms), `owed += rate x dt`, `n_steps = min(floor(owed), 8)`, and stage k runs while
k < n_steps (`src/f_pendulum_field/definition.py`). `rate = growth x C / 3` steps per second, which keeps speed on screen the same at any Size. At the default
(growth 1, C 270) that is 90 a second. The worst case planned for, growth 2 at C 360, is 240: 4 a frame at 60 fps, 8 at 30. Below that it slows down instead of catching up. The spike ran 2 steps per 30 fps frame at C 180, the same speed.

**P-6. Grid size: C = 270 by default (480 x 312 at 16:9), with a Size control.** Since a finer grid means finer ferns, grid size is a look, not a quality setting. It replaces
the spec's "fixed size" and adds one control to FR-007: numbox `size`, 120 to 360 cells down the frame, a change starts over. The builder's `render_dim` "area" key makes square texels
(`build/spec.md`), which is wrong here, so the grid is sized by raw boxes as `f_fn`'s Curl does. A new render size with the same frame shape gives the same grid, so it should keep the ice;
a new shape starts over. Whether a `dim` message with unchanged numbers clears a float texture is not known: send it through `[zl change]` (T017).

**P-7. The drive.** Blurring and slowing are both linear, so the wide blur can be taken first and only `warm = near - wide` slowed. That needs one small loop, not two. `f_jam`'s blur is the model
(`src/f_jam/codebox_blur.gen`): 128 x 128, sigma as a share of the frame's shorter side, reflected edges by hand, 111 taps in all. Near sigma 6/180 and wide sigma 25.7/180 (the spike blurred the near blur by 25, which adds in squares)
come out of the same loop in R and G. `pass` reads it with one `sample()`, which is smooth because the map is being enlarged.
Lag: `1 - exp(0 - dt / slowness)`, time-based, 0 to 10 s, default 1.1 (the spike's 0.03 a frame at 30 fps).

**P-8. Seeds.** `f_ca`'s cube-mod-4091 hash, not `noise()` (always black in a pix) and not the sine hash (does not match a mirror pixel by pixel). One draw per cell per step would need a chance of 2e-7 to 5e-7,
only 4 to 9 of the hash's 16.7 million levels. So each block of 16 x 16 cells draws **once a frame**, chance `seeds x block area x elapsed growth time`, and a second draw picks the cell.
A seed lands only in cold, free vapor, so it cannot slowly plug the gaps between arms. Rate is per second per square frame height; default 3.9, which is the spike's. `clear` seeds the frame from the same blocks at the spike's density (about 20 per square frame height), whatever Seeds says.

**P-9. Enlarging.** `view` does not enlarge the water. It weighs the ice flag of the nearest cells with a small round bump (`(1 - d^2 / 1.5)^3`, d in cells, at most 9 to 12 cells), then cuts at one half with an edge about one pixel soft.
Offline at 1080p this shows no hexagons and is not soft, at 180, 270 and 360 (`enlarge.png`: nearest cell, smoothed, smoothed then cut). It answers the spec's "could soften the arms" edge case. The mask is the same cut, so it is 0 and 1 with a one-pixel gray edge, not strictly 0 and 1.
Cell positions are computed by hand from Params; reads are `nearest()`.

**P-10. Shading with Fill off.** Three looks in the stills: even gray; **age** (white when new, fading to 0.3 over about 15 s); **edge** (dark rim, light core). Claude's pick is age: it shows where the warmth has passed, so the picture stays readable, and frozen areas stay
quiet. Edge is bright everywhere, because arms are only 2 to 4 cells wide. Age rises over 0.8 s, so rim flashes stay dim. `view` can do all three for the same reads, so T019 lets Matt compare live behind a menu; the losers are then removed.
With Fill above 0, thickness is added to the brightness, which keeps FR-002.

**P-11. Nothing patched.** `small` draws the two warm spots from a time Param when `src_pic` is 0 (`vs_inState` outlet 1), the paths of `scratch/experiments/picture_materials/frost_drift.py` in frame heights. The switch happens before the lag,
so patching or unplugging a picture fades across over Slowness, and the roughly 180 ms flag delay (`vsynth-bpatcher` skill) is hidden. A black picture that is patched is flat: no melting.

**P-12. Clear, bypass, size.** `clear` is `f_fn`'s reset: `reseed` 1 for three draws, a count that changes the hash, and a load bang. Bypass is `bypass_mode: "param"` on `view`: outlet 0 the picture (black if none), outlet 1 black; the ice keeps growing underneath.

**P-13. Panel** (rules: `vsynth-bpatcher`, widget roles; menus, then dials, then numboxes). Dials: Growth, Slowness, Vapor, Melt. Numboxes: Seeds, Fill, Size. Button: Clear. Proposed ranges, to be settled by T008: Growth 0 to 2 (1); Slowness 0 to 10 s (1.1);
Vapor 0.3 to 0.7 (0.45); Melt 0.02 to 0.3 (0.06, lower melts more, so the dial is turned round); Seeds 0 to 20 (3.9); Fill 0 to 0.02 (0). Vapor also changes speed about 6 times across that range; the hint says so.

**P-14. Traps that apply** (`jit-gen-codebox`, `.claude/local/jit-gen-codebox.md`): `dim` reads 1 in a live pix, so every size is a Param; `nearest()` takes normalized texel centers; no `.x` on a stored variable; the word for an inlet or outlet plus a number must not appear in a comment
unless it exists; under 250 statements at the top level and few calls to big functions (`step`: about 40, `pass`: about 60, inferred); `0 - (...)` before a parenthesis; Param names checked against the pix's attributes; pix names start `#0_`.

## Cost (inferred, not measured)

Upper bounds from other modules' benches, whose floor hides most of the real cost:

| Part | Basis | At most |
|---|---|---|
| 8 steps | `f_fn`'s step, 0.28 ms at 640 x 360 (`docs/f-reference/f_fn.md`); ours is 65% of the cells but 19 reads against 5 | 2.2 ms |
| `pass` | `f_fn`'s pass, 0.26 | 0.3 |
| `small`, two blurs, `lag` | `f_ks`'s small stages, 0.06 to 0.10 (`docs/f-reference/f_ks.md`); blurs taken at 0.2 | 0.6 |
| `view` at 1080p | `f_fn`'s encoder, 0.74, 8 reads against about 20 | 0.8 to 1.5 |
| **Sum** | copies not counted | **about 4 to 4.6 ms** |

Under 5 ms, not by much. Steps that do not run still copy the grid. If it is over: 4 stages (Growth tops out sooner), then P-4's two-stage step.

## Where the spec needs correcting (T002 updates it)

- Story 3 and FR-007: Vapor does not take crystals "from thin ferns to full plates". Fill does, at low Vapor. Vapor sets speed, and spiky stars near the top.
- FR-002 "thicker is brighter" and D6 pull apart: with Fill off all ice is about equally thick.
- "Freezes over, 95%" and "65 to 87% ice" were measured with the gain on. With Fill off a full frame is about half ice.
- "Gaps hold at about 49% of the frozen area": the script counts gaps in the cold part of the frame (`frost_fill.py`), not in the frozen area.
- NF-001 "a fixed size, enlarged": the grid size sets how fine the ferns are, so it becomes a control (P-6).
- Story 4: the mask has a one-pixel gray edge, so it is not strictly 0 or 1.

## If Matt answers differently

| Assumed | If not |
|---|---|
| D1 name `f_frost` | Rename before T013; only names change |
| D2 two warm spots alone | `small` draws something else or black; black means it freezes over and rests. The five-minute test changes |
| D3 a still picture freezes over and rests | Add the spots underneath a patched picture (one Param); not tested. Ageing is a dead end per the spec |
| D4 no refraction inside | A new stage and a reason against "one bpatcher, one concern"; replan |
| D5 two outlets | One: drop the second output of `view`. Three (age, or warm): cheap, `view` already reads both |
| D6 Fill off, shaded by age | Edge or even: one line in `view`. Fill on by default: gaps close to 2 to 15% (offline at 0.0015, before the melt-rim change), and ice is bright from thickness alone |

## Files

```
src/f_frost/definition.py, codebox_{small,blur,lag,pass,step,view}.gen
tests/modules/frost/: frost_mirror.py, test_frost.py, bench_frost.py, bench_frost_module.py
package/patchers/f_frost.maxpat (built)   package/help/f_frost.maxhelp   docs/f-reference/f_frost.md
.specify/f_frost/spike/: frost_core.py and the check scripts (planning only, not the mirror)
```

## Constitution check

Codebox first and numbers before eyes: Phases 1 and 2 come before the module. One concern: no refraction, no color. Cost target: 5 ms (Constraint 7), not measured. Tiers 1, 2 and 3 all apply.

## Verification

| Story | Test | Look |
|---|---|---|
| 1 melts and regrows | contrast limit on the clip; half back within 6 s at the default lag | Matt, slow live picture |
| 2 alive alone | ice 30 to 95% and gaps over 15% of the cold part for five minutes | Matt, unconnected |
| 3 play it | both ends of every control, five minutes, finite; Seeds 0; `clear` | Matt |
| 4 see through it | mask 1 inside ice, 0 off it, gray only at the edge | Matt, with a mixer and a warp |

## Blocks

| Block | Builds | Checkpoint |
|---|---|---|
| 0 Look | a clip and the stills | Matt: worth building? age, edge or even; size; straight or bent |
| 1 Mirror | numbers, defaults, ranges | tests pass |
| 2 Codeboxes | six codeboxes | bench against the mirror; cost |
| 3 Module | definition, panel | contract bench; Matt looks |
| 4 Close-out | docs, helpfile, registration | preflight |

## Risks

- **The look, first.** Every crystal shares the same three directions, because there is one grid. Across a full frame it can read as engraved hatching more than window frost, and nobody but Claude has seen it. `bent.png` shows the same ice read through a slow bend, which curves the ferns. It is only a
  picture trick so far: it leaves holes at the frame's edge, so the grid would have to be larger than the frame, and the warm map would have to be bent to match. It would also give up FR-003's straight six-fold arms. Not in the plan unless Matt asks.
  **Tested 2026-12-22** (Claude, offline, `spike/bent_growth.py`; limits written first): the grid itself can live in a turned space, with an exact inverse, so there are no holes at the frame's edge and warmth lands in the right place (hole center within 0.1% of the height). Ice stays 39 to 52% unpatched for five minutes; on real footage lowest contrast is 0.59 to 0.63 of median. The three shared directions go: six-fold order of the fern spacing 0.51 straight, 0.06 at turn 0.7, 0.05 at 1.1 (this measure was added after the first run; the one written first scored even the straight grid only 0.12). Fern size varies from 0.71 to 1.42 at turn 0.7 and 0.58 to 1.73 at 1.1. **It misses the cost limit of 1.6 times the cells: 1.66 at 0.7, 1.94 at 1.1.** Varying the vapor from place to place adds little. Claude's reading of stills: less like a grid, but still engraved, since the fine parallel side branches are what read as hatching. Not adopted; for Matt to judge (T002).
- **Real footage** has driven it offline once (`tasks.md` T001), never a live camera.
- The rule has a hard threshold, so a rounding difference on the GPU can freeze a cell a step early and two runs part ways. The bench compares single steps closely and long runs by amounts of ice, not cell by cell.
- Vapor alone changes speed 40-fold from 0.2 to 0.9; the ranges in P-13 are guesses until T008.

## Sources

- C. Reiter, "A local cellular model for snow crystal growth", preprint, https://webbox.lafayette.edu/~reiterc/mvp/sfn/sfn_pp.pdf. Text of pages 1 to 10 read by Claude 2026-12-22 (figures not seen). License: not checked. Took: the method, in our own words. It confirms the spike's memory of the rule (half own value, half the mean of six neighbors; cells of 1 or more are ice), and that plates need the constant gain. The paper holds the far edge at the background level; topping up everywhere is ours.
- `ideas/picture_materials_spike.py`, `ideas/picture_materials_followup.py`, `scratch/experiments/picture_materials/frost_drift.py`, `frost_fill.py`: the tested model, the clip, the limits, the warm spots.
- `src/f_fn/`, `src/f_ca/`, `src/f_gs/`, `src/f_jam/`, `src/f_pendulum_field/`, `build/spec.md`: read 2026-12-22. Took: loop, draw order, reset, hash, blur, step clock. Our own code.
- The enlarging kernel, the shading and the bend: ours, set by eye offline.
