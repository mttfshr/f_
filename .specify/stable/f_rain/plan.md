# Plan: f_rain

Spec: `spec.md` (D1 to D7, Matt 2026-12-22). Created 2026-12-22 (Claude, offline). The decisions below are Claude's and have not been reviewed. *Probe* marks what is inferred until run in Max.

## Summary

One script keeps the drops. It writes a mesh of bumps, one per drop, and a mesh of short strokes behind the running ones. The
bumps add up in one float capture; the strokes feed a slowly drying film. A codebox makes the water's height from the two, and
another bends the picture by its slope.

## Chain, per frame

```
steering picture (inlet 1, else inlet 0) -> pic (96 x 54 at 16:9) -> jit.gl.asyncread -> f_rain.js
r draw -> gate (closed by bypass) -> f_rain.js (v8): land, hold, run, bead, join, finger; both meshes
       -> jit.gl.mesh (bump texture, additive) -> jit.gl.node (float32) -> bumps
       -> jit.gl.mesh (strokes)                -> jit.gl.node (float32) -> strokes
strokes + film (last frame) -> film (keeps the larger; thins and dries) -> film (feedback)
bumps + film  -> water (threshold, height)  -> outlet 1; bypass
picture (inlet 0) -> half -> quarter -> eighth
picture, its three small copies, water -> look (slope moves the lookup; edge shading) -> outlet 0; bypass
```

## Decisions

**P-1. The list from the mirror.** `step()` and `finger()` in `ideas/rain_glass_spike.py` are plain loops over a flat array, so they port line by line. The Python version stays as the test's reference.

**P-2. A bump is a picture on four corners.** Each drop is one quad that carries a small smooth bump texture, stretched into a pear by moving its corners. That needs no shader of our own. The color holds two sums: height, and height times radius. *Probe:* additive blending into a float32 capture. `f_caustic` already does this with points. **Changed 2026-12-23 (Claude, offline, `.specify/max_probes/`):** four corners are not enough for a pear, because flat triangles bend the texture. Split along the middle, the largest error in the summed height (highest sum 3.2) is .20 with 4 slices, .11 with 8, .05 with 16; plain ovals .001. The probe uses 8 (96 corners a drop). Whether .11 shows is not judged yet.

**P-3. If additive fails,** draw the bumps in codeboxes from a list texture over a coarse grid of cells. Slower and more work; only if the probe fails.

**P-4. The film keeps the larger of two values,** which is a codebox step, so the strokes need no special blending among themselves beyond the depth test, with stronger strokes nearer.

**P-5. Small copies of the picture (FR-006).** Three passes, each half the size. `look` picks between two of them by how much the drop shrinks the picture. The exact rule is in the mirror.

**P-6. The finger (D4).** Wider, and tested offline before the script is ported, since it changes `finger()`. Tested 2026-12-23: radius .09 (T001).

**P-7. The edge (D5)** is a faint darkening from the slope of the height, near the outline only, times the Edge dial. It is tried in the mirror on the white-sky clip first. Tested 2026-12-23: a smooth step on the bend from .5 to 2, times .83 at full (`light()` in the mirror, T002).

**P-8. Two versions of time.** The mirror runs at 60 steps a second. In Max a frame takes one step of its own length, up to 1/30 s; longer frames take two. Runs at 30 and 60 fps are compared by cover and running drops, not drop by drop.

**P-9. Steering.** One small picture is read back; Land and Slip each turn it toward dark or bright.

**P-10. Two costs.** The bench sees only the GPU. NF-001 is read from the script's own log.

**P-11. As built in Phase 2 (2026-12-23, Claude, offline; not run in Max).**

- **One mesh and one capture, not two.** The strokes go into the same added-up mesh as the bumps, in the capture's third channel, with their own profile in the third channel of the bump texture. This replaces the second mesh and capture in the chain above and the depth test in P-4: few drops run at once, so strokes seldom overlap.
- **Slices by need (P-2):** 1 for a drop that does not sag, 4 or 8 for one that does. About 39,000 corners at 780 drops instead of 75,000.
- **The unevenness of the glass** is a small wrapping texture the script sends once. The film and water stages read it.
- **The script tells the film stage** the step, the finger's stroke and Clear, as params.
- **Size scales every length:** drops, growth, the size at which they run. Cover grows with it (14% at .7, 31% at 2.5).
- **Rain is per 16:9 frame,** scaled by the frame's width, so any shape is equally wet. At 4:1 and Size 1 about 1,850 drops stand, near the limit.

**P-12. The motion field (D8, 2026-12-23, Claude).** A second mesh, one comet of 12 corners a moving drop: head on the drop, 1.6 radii wide, fading over the way it came in the last .3 s. Added up in its own capture: strength, and strength times speed (stored as speed / 4 + .5, so nothing drawn is negative). `codebox_motion.gen` divides the two, so overlapping comets average. At Gain 1 one frame height a second is a full-length arrow; faster is held at that length.

**P-13. Rain alone and the lens field (D9, 2026-12-24, Claude).** Two more outs of the look stage, no new pass. Outlet 3 is dry picture times Mix plus the drops, alpha included, so it is premultiplied. Outlet 4 is the lookup offset over .5, held to length 1: `f_vf_warp` at Gain .5 bends as Lens 1 does. Lens does not change it. Clear moved up beside Slip to make room for Mix.

**P-14. Landings (D10, 2026-12-24, Claude).** The script keeps the last 1,000 landings (the rain and `drop`; not beads or the finger) and draws each in the second mesh as a square in alpha only: a disc of 3 drop radii, fading over .25 s. The comets have alpha 0, so neither touches the other. `codebox_motion.gen` puts alpha out as gray. No new pass or capture.

## Constitution check

- Codebox-first: fourth exception, widened to drops (Matt, D7). Everything after the two draws is in codeboxes.
- Cost, Constraint 7 (heavy, 5 ms): not measured. Eight small to full-size passes and two captures; Phase 3 measures it.

## Files

```
src/f_rain/definition.py (scene inline, as f_jam), codebox_{pic,film,water,half,look}.gen
package/javascript/f_rain.js
tests/modules/rain/: run_script.js, rain_mirror.py, test_rain.py, bench_rain.py, bench_rain_module.py
package/patchers/f_rain.maxpat (built)   package/help/f_rain.maxhelp   docs/f-reference/f_rain.md
```

## Blocks

| Block | Builds | Checkpoint |
|---|---|---|
| 0 Offline tests | wider finger, edge shading | Matt looks at a short clip |
| 1 Probe in Max | script speed, bumps, strokes | Matt runs one patch |
| 2 Offline core | the script, mirrors | tests pass |
| 3 Codeboxes | film, water, look | bench, cost |
| 4 Module | definition, scene, panel | Matt: rain, gusts, finger |
| 5 Close-out | docs, helpfile, menu, README | preflight report |

## Risks

- Script time: 0.18 ms compiled could be ten times that in Max. 3 ms is the limit.
- Many overlapping quads at 1080p in heavy rain. Drops cover under a fifth of the frame, so probably fine (inferred).
- Faint cross-ridges in trails, seen in stills, may be worse with real strokes than in the mirror.

## Sources

- `spec.md`; `ideas/rain_glass_spike.py` (in part); `.specify/stable/f_meander/plan.md`; `src/f_jam/definition.py` and the constitution's line on `f_caustic` (in part), read 2026-12-22. Took: code, numbers, scene pattern.
