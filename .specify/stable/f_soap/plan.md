# Plan: f_soap

Spec: `spec.md` (D1 to D6, Matt 2026-12-23). Created 2026-12-23 (Claude, offline). The decisions below are Claude's and have not been reviewed. *Probe* marks what is inferred until run in Max.

## Summary

`f_vf_fluid`'s chain with two changes: its transforms use sines and cosines, which gives walls, and the film's thickness pushes
back on the flow. Beside it run a thickness stage and a hole stage at twice the grid. A last stage turns thickness into color.
All of it is in codeboxes. A small script keeps the holes' clocks.

## Chain, per frame

```
f_soap.js: pop and push messages, four hole clocks, time step -> numbers to the stages below (no drawing)

flow (256 x 144)      carry (+ weight, inlet 1, push) -> fx -> fy -> spec -> iy -> ix -> vhold -> carry
holes (512 x 288)     hole (four edge distances, one per channel) -> ohold -> hole
thickness (512 x 288) film (carry, drain, feed, picture, rim, new film) -> fhold -> film, carry
color (2048 x 1)      table (thickness to color)
render size           look: film, table -> outlet 0; thickness -> outlet 1; flow -> outlet 2; bypass
```

`hole` runs before `film`: `film` reads last frame's thickness and holes, this frame's flow, and the new holes.

## Decisions

**P-1. Walls from sines and cosines.** The transform in `f_vf_fluid` is a plain sum over a row or column. Swapping its kernel for sine and cosine sums gives slip walls, exactly as the offline script does, at the same cost per term. Across: sine for the sideways speed, cosine for the vertical one. Down: the other way round. The two speeds are real, so a texel carries two numbers, not four.

**P-2. Cost. Measured with stand-ins 2026-12-23 (T008, Claude, in Max, M3 Max): at most about 4.5 ms at 1080p;** a square frame costs a little less. `look` and the four transforms are most of it. The estimate it replaces: The four transforms read 29 million texels a frame at 256 x 144, against 67 million for `f_vf_fluid` at 256 x 256 (0.44 times). `f_vf_fluid` measured 2.49 ms in all (its reference doc), so the flow should take less than that. The hole and thickness stages do a few dozen reads per texel on 147,000 texels, and `look` about 20 at the render size. **Estimate: 2 to 3.5 ms at 1080p, inferred.** The 12 passes are not the problem by themselves; the limit is reads.

**P-3. Not needed so far (T009; T017: at most 2.8 ms).** If it ever has to be cheaper, in this order: the thickness grid down to 384 x 216, then the flow grid to 192 x 108. Both change the look, so Matt sees them.

**P-4. Grid follows the frame.** The long side has 256 flow cells and the other follows the frame's shape, so cells are square and holes round. All lengths are in long sides. The sum's length is a Param. A loop bound from a Param works at this size (T007, in Max).

**P-5. Hole edges.** Each hole is a distance to its edge, kept in one channel. While opening it takes the smallest value on a ring of 16 samples, while closing the largest. One read returns all four holes, but opening and closing need rings of different sizes, so two rings, 32 reads. **Changed 2026-12-23 (Claude):** the script gives each hole its own opening speed, so one shared opening ring would not match it. Use four opening rings and one closing ring, 80 reads: .1 to .25 ms more (T008). **As written 2026-12-24 (T014): 64 reads,** since a hole is either opening or closing: one ring a hole, sized for what it is doing. Each is blended by hand from four texels (T015), 256 texels in all.

**P-5a. Opening speed** is read from the film 0.035 ahead of the edge, past the rim (T003). Reading it at the edge made the hole's size depend on the frame rate.

**P-5b. The feed band** widens with the film's height along gravity (T004), so tall frames and a film tilted on its side are fed as well as a wide one.

**P-6. The script** counts each hole's time, gives a new pop the oldest channel, adds up pushes that arrive between frames, and sends the time step and the ring's random turn. It makes no textures. Without it, message timing would decide how hard a push is.

**P-7. Seconds.** The step is the frame's measured time, at most 1/30 s. Damping uses exact exponentials. 30 and 60 fps agree offline (T003).

**P-8. Color table.** Thickness 0 to 4 microns in 2048 steps, one row (T006), redrawn each frame. The spectrum is summed in the codebox. The broad light, nine angles in the script, becomes one formula, since the average of a cosine over a range is exact. The lamp is a formula too. Colors stay in linear light until `look`.

**P-9. Smooth color at 1080p.** Color changes fast with thickness, so straight-line reading between cells would show as creases. `look` reads thickness with a smooth 16-point curve (FR-008).

**P-10. Edges of the grid** are read with an explicit clamp (`G-edge-wrap`: `boundmode="clamp"` works on both axes).

**P-11. Inlet 1** is averaged down as in `f_vf_fluid`, including its check for a real vecfield. Hold and Push in (`force`) do nothing when their inlets are empty.

**P-12. One clock for the feed** (T010, 2026-12-24). The streams and the start film are fixed sines, not random ones. The script sends one clock, which wraps after 628 s without a jump. Restart picks a new time and a new start.

**P-13. A pop takes one frame to start.** On its first frame the hole stage only draws the small round hole, so no ring has to read a hole that is not there yet. The script marks that frame with age -1.

**P-14. `push x y dx dy`** (Claude's reading of FR-005, Matt has not seen it): dx and dy are how far the hand moved, 1 being the whole frame. The film gains 10 times that in speed, whatever the message or frame rate. Up to four separate places a frame; nearer than Pushsize, they join. A hard push is let out over a few frames.

**P-15. Inlet 1's Push in (`force`)** is an acceleration in long sides a second squared, with the vecfield turned from frame fractions to screen first (`f_vecfield_type.md`). 1 is a first guess.

**P-16. Half the waves** (T015a, 2026-12-24, Matt asked for savings). The transforms work out only the 128 longest waves along the long side and as many as fit the other way, not 256: damping wipes out the finer ones within a frame or two. Offline the finer half holds 1e-7 of the flow's energy, and 40 frames with a pop and a push differ by .1% of the picture's spread. `fx` draws 128 x 144 texels, `fy` and `spec` 128 x 72, `iy` 128 x 144, `ix` 256 x 144 (at 16:9).

**P-17. Fewer reads** (T015a). One read a term in the transforms and a tap in `carry`, where there were two. `film` keeps the distance to the nearest hole in its second channel, so `look` reads one texture 16 times and not two; only the crease where two holes meet changes (59 pixels of 1920 x 1080 by more than 1/255, .09 at worst). `hole` reads no ring for a hole that is not there (`ring_a` to `ring_d` from the script), and `film` reads no picture when none is plugged in.

**P-18. A mask as a wall** (inlet 3, white = film; Matt 2026-12-24: the wall, not a cut-out). A new stage at the film's grid holds the mask averaged down, and how much of what lies just above and just below along gravity is wall (four reads each way, .003 to .03 long sides). `carry` slows the flow before the transforms by 4 (1 - m) / m a second (black stops it), so gray drags as much at any frame rate; `film` holds the film only near black (m under .25), and only that counts as wall for the feed (T017c). `look` dims all three outlets by the mask. `film` feeds thick or thin film where the wall lies above or below, and keeps a fresh start film inside the wall, so uncovered places are not empty. `look` cuts the picture with the mask at the render size. All white, every added term is zero. Built (T017b); about .4 ms, mask or not.

## Constitution check

- Codebox-first: every texture is made in a codebox. The script sends numbers, as `f_singularities` and `f_jam` have scripts beside their codeboxes. Agreed by Matt (D4).
- One concern: flow and film are one coupled system, so they cannot be two modules without a frame of delay between them.
- Cost, Constraint 7 (heavy, 5 ms): P-2 and P-3.

## Files

```
src/f_soap/definition.py, gen_dst.py, codebox_{carry,spec,hole,film,table,look}.gen, codebox_dst_{fx,fy,iy,ix}.gen (generated)
package/javascript/f_soap.js
tests/modules/soap/: soap_mirror.py, make_soap_reference.py, reference.npz, run_script.js, test_soap.py, bench_soap.py, bench_soap_module.py
package/patchers/f_soap.maxpat (built)   package/help/f_soap.maxhelp   docs/f-reference/f_soap.md
```

## Blocks

| Block | Builds | Checkpoint |
|---|---|---|
| 0 Offline tests | draining alone, 30 fps, frame shapes, Heal, table size | numbers recorded |
| 1 Cost probe | transforms and film stages in Max | measured against 5 ms |
| 2 Mirror and script | the module's own stages in NumPy; the clocks | tests pass |
| 3 Codeboxes | the chain | bench against the mirror, cost |
| 4 Module | definition, messages, panel | Matt plays it |
| 5 Close-out | docs, helpfile, menu, README | preflight report |

## Risks

- **Cost:** about 3.5 ms at 1080p at worst, 4.1 in a square frame, after the cuts (T015a, inferred from 3.20 and 3.80 measured plus .3). **The built module: 1.9 to 2.8 ms** (T017, measured). If the module goes over, P-3.
- **The film is chaotic,** so the GPU and the mirror drift apart. The bench compares single steps and averages, not long runs.
- **Six rounds of tuning** went into the script. A change of grid or time step may need more.
- **Two feedback loops that feed each other.** The five-minute corner test runs on the mirror and again on the bench.

## Sources

- `spec.md`; `ideas/soap_film_spike.py`; `src/f_vf_fluid/` (definition, `carry`, `spec`, `enc` and transform codeboxes) and `docs/f-reference/f_vf_fluid.md`; `docs/f-reference/f_rt.md`; `.specify/gates.md` (`G-edge-wrap`), read 2026-12-23. Took: chain, code to start from, measured cost.
- That a cosine averaged over a range has an exact formula: textbook math, from model memory.
- Simple Analytic Approximations to the CIE XYZ Color Matching Functions (Wyman, Sloan, Shirley), https://jcgt.org/published/0002/02/01/paper.pdf, read 2026-12-25 (license, equation 2, listing). License: CC BY-ND 3.0. Took: constants (equation 2); not its code.
- 17 USC 102, https://www.law.cornell.edu/uscode/text/17/102, and CC BY-ND 3.0 legal code, https://creativecommons.org/licenses/by-nd/3.0/legalcode, read 2026-12-25. License: not checked. Took: facts (what copyright and the license cover).
- The type II sine and cosine transforms and their inverses (T007): textbook formulas, from model memory, checked against SciPy to 1e-12.
