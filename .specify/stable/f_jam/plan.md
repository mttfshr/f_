# Plan: f_jam

Spec: `spec.md` (D1 to D6, Matt 2026-12-21). Created 2026-12-21 (Claude, offline). The decisions below are Claude's and have not been reviewed. Items marked *probe* are inferred until run in Max.

## Summary

One script lays out the discs and turns the field into forces; `jit.phys` moves them; one draw writes each disc's
center, radius and shade into a float32 capture. Everything seen or sent downstream is made from that capture in
pix codeboxes. The spike's gray circles are dropped: the disc picture is computed from the center map, so discs are
smooth-edged and the scene is drawn once.

## Chain, per frame

```
r draw -> f_jam.js (v8): turn gravity, force per disc from the last field readback
       -> jit.phys.world (one step) -> jit.phys.multiple -> positions
       -> f_jam.js: position, scale and "color" (center x, center y, radius, shade) matrices
       -> jit.gl.multiple -> jit.gl.gridshape circle -> jit.gl.node (float32, render size, no blending)
inlet 1 (field) -> vs_inState -> small (128 x 72, float32) -> jit.gl.asyncread -> f_jam.js

capture -> half -> flood (N jump-flood passes, half size, float32)   fills the gaps between discs
capture + flood -> comp    outlet 0 discs; outlet 1 center map; bypass
center map -> cov (128 x 128) -> blur x -> blur y -> dens     outlet 2; bypass
```

## Decisions

**D-1. Centers go through the draw's color, and the flood fills only the gaps.** Pixels inside a disc get its exact center
from the draw. Gaps are filled by jump flooding on distance to the disc's *edge*, which suits mixed sizes. Alternatives:
large cones with a depth test (about 1,000 near-full-frame draws in an open frame) or a loop over all discs per pixel
(1,000 reads per pixel); both rejected on cost, by reasoning. Confirmed live 2026-12-21 (T010): `color` through
`jit.gl.multiple` reaches a float32 capture bit-exact.

**D-2. Passes.** Jump flooding needs about log2 of the longest side: 11 at 1080p, for an empty region of any size. Measured
2026-12-21 (bench): at the render size the chain cost 6.4 ms at 1080p, over the target, so the flood runs at half size (11
passes) and `comp` takes disc interiors from the full-size capture, and elsewhere the nearest disc among four flood texels.
At most 3.0 ms.

**D-2a. Density (settled while writing the mirror, 2026-12-21).** Covered share on 128 x 128 texels for any frame shape, from
16 point reads each of the center map; a Gaussian whose width is Spread (0.03 to 0.12 of the shorter side), 97 reads per
axis; reads past the frame reflect, so walls do not darken the pack and the average is kept.

**D-3. One script.** `package/javascript/f_jam.js` merges the spike's two scripts (layout, gravity, force lookup) and adds
the color matrix. The math sits in plain functions with no Max calls, so it can be tested outside Max.

**D-4. Physics units.** The box is 20 units high, as in the spike, and 20 x aspect wide. `r dim` moves the walls and
restarts when the frame shape changes; a size change of the same shape does not restart.

**D-5. Order and names.** The world runs with `@automatic 0` at 120 Hz, two steps per frame (T012: one step squashes a pile), stepped by the draw bang in the spike's order. World, node and
walls use `#0` names so instances stay apart.

**D-6. Bypass.** `bypass_gate` blacks out `comp` and `dens`, and the same toggle disables the physics world.

**D-7. Cost has two parts.** The cost bench measures the GPU chain (heavy-module target, 5 ms at 1080p). Physics is CPU
time the bench does not see, so it is judged by the frame rate Matt reads at the default Count.

## Files

```
src/f_jam/definition.py (the scene is inline), codebox_{half,flood,comp,cov,blur,dens}.gen
package/javascript/f_jam.js
tests/modules/jam/jam_mirror.py, test_jam.py, bench_jam.py
package/patchers/f_jam.maxpat (built)   package/help/f_jam.maxhelp   docs/f-reference/f_jam.md
```

## Blocks

| Block | Builds | Checkpoint |
|---|---|---|
| 1 Offline core | script functions, map and density mirrors | tests pass |
| 2 Codeboxes | flood, comp, density stages | bench against the mirrors |
| 3 Module | definition, scene, panel | Matt: loads, pushes, avalanches, two instances |
| 4 First reader | a module that takes the center map in | Matt: marks ride the discs |
| 5 Close-out | docs, helpfile, menu, README, preflight | preflight report |

**Block 4, first reader.** Recommend a new optional input on `f_vf_seeds`: when a center map is connected, it replaces the
module's own seed search. The marks, orientation and coloring already exist there. It is a stable module with a six-stage
chain at a known compiler limit, so the change should sit in its small merge stage (1c), where the seed candidates are
already reduced: it passes on each seed's position and the pixel's offset from it, both of which the map supplies
(`codebox_seeds_merge.gen` read 2026-12-21; whether another input fits the compiler limit is not tested). Its overlapping second mark has no counterpart in
this map, so that rank would be empty. Alternative: a small new module that only stamps a mark per center.

## Risks

- The field readback's delay and vertical direction are not confirmed live (T001).
- Very fast discs pass through each other or a wall: find the limit, then cap Push (spec, edge cases).

## Sources

- `spec.md` and its Sources. `docs/f-reference/f_vf_seeds.md` and `f_particles.md`, `src/f_particles/particles_scene.py`, `src/f_timemap/timemap_scene.py`, read in part 2026-12-21. Took: the map format, the scene-script pattern.
- Jump flooding, and drawing cones for nearest-point maps: from model memory, not checked.
