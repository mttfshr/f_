# Plan: f_crack

Spec: `spec.md`. Created 2026-12-22 (Claude, offline). D1 to D7 decided by Matt the same day. The decisions below are Claude's and have not been reviewed. *Probe* marks what is inferred until run in Max.

## Summary

The scratch patch becomes a module. One script keeps the film (points, links, breaks), traces the broken links into smooth lines
and writes one mesh. A codebox turns the capture into lines, and a second one draws wetness.

## Chain, per frame

```
inlet 1 (picture; black when unpatched) -> vs_inState -> pic (small, float32) -> jit.gl.asyncread -> f_crack.js
r draw -> gate (closed by bypass) -> f_crack.js (v8): wet, shrink, break, trace, mesh
       -> jit.gl.mesh (depth test) -> jit.gl.node (float32, render size) -> line -> outlet 0; bypass
       -> a second mesh, the film torn along its cracks -> jit.gl.node    -> field -> outlet 1; bypass
```

## Decisions

**P-1. Start from the spike.** `gl_cracks.js` and `codebox_cracks.gen` have already run in Max. Moving them is most of the work; the math changes only where a requirement forces it (P-2, P-3, P-5).

**P-2. Seconds, not frames.** The film dries by 1/150 a frame and creeps by `dry` a frame. Both become rates per second, with a frame counted as at most 50 ms. The ten relaxation passes stay per frame, so at 30 fps the film settles more slowly; test how much it shows before adding passes.

**P-3. Any frame shape.** The film is built at 1280 x 720 today. It becomes 720 high and 720 x aspect wide, as in `f_meander`.

**P-4. Drawing shared (NF-003).** The mesh builder and line codebox take a list of segments with a radius at each end. `f_meander` needs one radius and `f_branch` needs brightness as well, so this module's packed version (radius beside the coordinate) is the general one. The first of the three to be built puts it in its own file, `package/javascript/f_lines.js`; the others include it. *Probe:* `require` from a `v8` script inside an installed package. **Built 2026-12-23:** a radius and a brightness at each end, and thicker lines win where two cross (`f_branch` P-5).

**P-5. The cap.** Sorting all lines by width each frame costs time, so pieces go into a few width classes and are written widest first.

**P-6. `hit x y`.** Links within a radius lose their strength for one frame, and the normal rule does the rest. Tested offline before the module exists; dropped if it only makes a hole. **Tested 2026-12-22: the plain weakening is the weakest of three; Matt chose the dent, 2026-12-23 (`spec.md`, "Hits").** The weakening is not built.

**P-7. Restart cost.** Building the film took up to 22 ms once, with other work in the same window. Measure it alone. If it is over 10 ms, build over several frames while the old film stays up. **Built that way 2026-12-23** (6 to 39 ms in one go in Node): 3 ms a frame, each stretch at most 1.7 ms at the defaults and 7 at Spacing 16.

## Constitution check

- Codebox-first: fourth exception (list kept in a script, drawn as a mesh). Judged; everything after the draw is in codeboxes.
- Cost, Constraint 7: GPU not measured. Phase 2 measures it.

## Files

```
src/f_crack/definition.py (scene inline, as f_jam), codebox_{pic,line,wet}.gen
package/javascript/f_crack.js, f_lines.js (if this module is built first)
tests/modules/crack/: run_script.js, crack_mirror.py, test_crack.py, bench_crack.py, bench_crack_module.py
package/patchers/f_crack.maxpat (built)   package/help/f_crack.maxhelp   docs/f-reference/f_crack.md
```

## Blocks

| Block | Builds | Checkpoint |
|---|---|---|
| 0 Probes | `hit` offline, the sharing probe | probe read |
| 1 Offline core | the script, mirrors | tests pass |
| 2 Codeboxes | pic, line, wet | bench against the mirrors, cost |
| 3 Module | definition, scene, panel | Matt: loads, heals, plays |
| 4 Close-out | docs, helpfile, menu, README | preflight report |

## Risks

- 6,000 pieces may not hold 60 fps: the drawing script already took 2.8 ms near 4,000.
- Script time in Max can be far above Node; keep math in functions and out of script globals.
- Live video may heal and break everywhere at once and read as flicker. The picture may need smoothing over time.

## Sources

- `spec.md`; `.specify/cracks/spike/gl_cracks.js` and `cracks_result_1.txt`; `.specify/stable/f_meander/plan.md`; `src/f_jam/definition.py` (in part), read 2026-12-22. Took: code, numbers, scene pattern.
