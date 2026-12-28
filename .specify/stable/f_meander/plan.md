# Plan: f_meander

Spec: `spec.md` (D1 to D5, Matt 2026-12-22). Created 2026-12-22 (Claude, offline). The decisions below are Claude's and have not been reviewed. Items marked *probe* are inferred until run in Max.

## Summary

One script grows the line and writes two meshes: the line (tents and cones, as in the scratch patch) and a fan for the inside
mask. Each is drawn into its own float32 capture, and one pix per outlet turns the capture into a picture.

## Chain, per frame

```
inlet 1 (picture) -> vs_inState -> pic (64 cells on the long side) -> jit.gl.asyncread -> f_meander.js
r draw -> gate (closed by bypass) -> f_meander.js (v8): drift, growth steps, both meshes
       -> jit.gl.mesh (depth test)      -> jit.gl.node (float32, render size) -> line   outlet 0; bypass
       -> jit.gl.mesh (additive blend)  -> jit.gl.node (float32, render size) -> mask   outlet 1; bypass
```

## Decisions

**D-1. Units.** The script works in a frame 720 units high and 720 x aspect wide, so Spacing and Width are shares of the height
and the look does not change with the render size. `r dim` restarts only when the frame shape changes.

**D-2. Drift.** As tested offline (`spike/offline_d2_d3/`): a starved ring heads for the nearest lit area with room for it,
velocity smoothed, 0.1 frame heights per second, added inside the step's own speed limit. The rate is tied to time, not to
growth steps, so Speed does not change it (the offline version did scale with Speed). At Speed 0 there is no drift: the line holds still.

**D-3. Mask.** One triangle per link from the frame center, orientation counted in R or G, additive blend, then
`mod(r + g, 2)` in the mask pix. *Probe:* float blending into a capture, with multisampling off. Fallback if it fails: one mesh
per orientation, or an even-odd fill computed in the script at a lower size. Neither has been tried.
The edge is hard. A soft edge can come from the line capture, which already knows the distance to the line near it.

**D-4. The 6 ms.** Seen again 2026-12-23; likely the script engine running the step uncompiled, fixed by writing the step as small functions (T003, `docs/max-reference/v8_script_speed.md`). Four of six 30 s windows in Matt's second run took 5.7 to 6.5 ms per step, at fewer points than
the fast ones. NF-001 fails if that stays. Measured before the module is built, because the cause may change the script.
Suspects, all inferred: a new sampling function made every frame, a control changed mid-run, memory cleanup, or other work in Max.
Evidence against the first (2026-12-22): the cracks patch also makes one every frame and its net step never averaged over 1.0 ms in ten windows.

**D-5. Nothing patched.** The `pic` stage draws the two orbiting lights unless inlet 1 is connected; `vs_inState` tells it which.

**D-6. Line drawing kept apart (NF-003).** `build()` and the line codebox take a list of segments and a radius and know nothing
of growth. They stay in the module's own files until a second line module exists. Cracks may be that one.

**D-7. Two kinds of cost.** The bench measures the GPU chain (5 ms at 1080p). It does not see the script, so NF-001 is read from
the script's own log in Max.

## Built (Phase 1, 2026-12-27, Claude, offline; not reviewed)

- **D-6 replaced:** the line is drawn with `package/javascript/f_lines.js`, the shared drawer `f_crack` and `f_branch` use (`f_crack` plan P-4). The line codebox can be `f_crack`'s `codebox_line` with the pad at 1; Phase 2 decides.
- **D-3:** every fan triangle is colored (1, 0, 0, 1), not split into R and G by orientation; `mod(r + g, 2)` gives the same answer.
- **Ranges** (panel units are pixels of a frame 720 high): grow 0 to .2 (.03), shrink .001 to .3 (.05), spacing 24 to 90 (36), stiffness 0 to .3 (.3; capped by Matt 2026-12-27, tasks T006), speed whole steps 0 to 4 (1), width 1 to 60 (10, the line's full width), level 0 to 1 (.5). Point cap 3,000.
- **Outlets of the script:** line vertices and colors, mask vertices and colors, the full-line note, timing (`timing 1`: step, drawing, slowest, points).
- **Restart** takes the brightest 5 x 5 patch, the one nearest the middle among equals, so the middle in the dark. The first ring waits for 10 frames with a picture.
- **Drift** is updated once a frame and shared among that frame's steps.
- **Codeboxes:** `pic` follows `f_branch`'s: the script sends its grid (64 on the long side) and the lights' place, and it averages the
  picture by 8 x 8 reads a cell. `line` is `f_crack`'s arithmetic. `mask` as D-3.

## Files

```
src/f_meander/definition.py (scene inline), codebox_{pic,line,mask}.gen
package/javascript/f_meander.js
tests/modules/meander/: run_script.js, meander_mirror.py, test_meander.py, bench_meander.py, bench_meander_module.py
package/patchers/f_meander.maxpat (built)   package/help/f_meander.maxhelp   docs/f-reference/f_meander.md
```

## Blocks

| Block | Builds | Checkpoint |
|---|---|---|
| 0 Probes | mask blending, step-time log | Matt runs one patch; both answered |
| 1 Offline core | the script, mirrors | tests pass |
| 2 Codeboxes | pic, line, mask | bench against the mirrors |
| 3 Module | definition, scene, panel | Matt: loads, follows, survives a cut |
| 4 Close-out | docs, helpfile, menu, README, preflight | preflight report |

## Risks

- The mask blend does not work in a capture (D-3).
- The slow stretches have no fix in the script (D-4). Then lower the point cap.
- A ring still waits in a corner after a moving bar carries it there; drift shortens this but does not remove it.

## Sources

- `spec.md` and its Sources; `spike/offline_d2_d3/RESULT.md`; `.specify/stable/f_jam/plan.md` and `src/f_jam/definition.py`, read 2026-12-22. Took: the scene pattern, the numbers.
- Parity of a triangle fan for inside tests: from model memory, checked offline against an exact test, not against a source.
