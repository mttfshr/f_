# Plan: f_branch

Spec: `spec.md` (D1 to D6, Matt 2026-12-22). Created 2026-12-22 (Claude, offline). The decisions below are Claude's and have not been reviewed. *Probe* marks what is inferred until run in Max.

## Summary

One script grows the tree, pulls it back and handles root, cuts and falling pieces. It writes two meshes: the branches, with a
width and a brightness per segment, and a dot per tip. One codebox per outlet turns a capture into a picture; the flow and the flash (spec D7) read the same capture as the branches.

## Chain, per frame

```
inlet 1 (picture) -> vs_inState -> pic (160 x 90 at 16:9, float32) -> jit.gl.asyncread -> f_branch.js
r draw -> gate (closed by bypass) -> f_branch.js (v8): growth steps, pull back, rope, falling pieces, both meshes
       -> jit.gl.mesh (depth test) -> jit.gl.node (float32, render size) -> line -> outlet 0; bypass
       -> jit.gl.mesh (depth test) -> jit.gl.node (float32, render size) -> tips -> outlet 1; bypass
       the first capture again -> flow (Reach, Gain; two outputs) -> outlets 2 and 3; bypass
```

## Decisions

**P-1. Growth from the Node version.** `ideas/light_branches_speed.js` already matches the mirror's segment count on every frame and keeps its nearest-segment answers between frames. It becomes the core. Dragging, cutting and falling exist only in Python (`ideas/light_branches_play.py`) and are ported.

**P-2. Seconds, not steps.** Speed is growth steps per second. Leftover time carries over, up to two frames' worth, so a pause gives no burst (FR-008).

**P-3. The worst frame.** A flash over the whole frame took 15 ms in Node, because every point searches for its nearest segment at once. Searches are limited per frame; points that miss their turn wait for the next one. At 60 fps a delay of a few frames is under 0.1 s.

**P-4. Width and brightness.** The capture's four channels hold the segment's two ends. Cracks already packs a radius beside a coordinate (`.specify/cracks/spike/codebox_cracks.gen`); brightness goes beside the other coordinate the same way. *Probe:* that both survive the capture bit-exact.

**P-5. Which segment is on top.** The depth test keeps the nearest center line, so a thin twig over a thick trunk could cut into it. Depth is scaled by width, so the thicker one wins inside its own body. Checked offline 2026-12-23 (`.specify/max_probes/`): with depth as the distance inside each line's own outline, on one scale for all, the picture is right at all but 2 of 62,000 line pixels at 4,000 segments.

**P-6. Shared drawing (NF-003).** The mesh builder takes segments with a radius and a brightness at each end and knows nothing of growth. Whichever of `f_branch`, `f_crack` and `f_meander` is built first makes `package/javascript/f_lines.js` (`f_crack` plan P-4 has the probe).

**P-7. Falling pieces** keep their own list, so growth never looks at them. They count toward the 4,000 cap, and the oldest go first.

**P-8. Two costs.** The bench sees only the GPU. NF-001 is read from the script's own log in Max.

**P-9. What building the script settled (Claude, 2026-12-23, offline).**
- **Two brightnesses, two meanings.** A segment is only 6 pixels long at 720, so the second brightness of each piece carries how new it is (the flash) and the first is the branch's own. `f_lines.js` is unchanged. A cut piece never flashes.
- **Tips** are pieces of no length, drawn by the same mesh builder in their own mesh, radius 9 at 720.
- **Lights live in the script.** `patched 0` (the default) draws them; `patched 1` listens to the picture. The module must send this message from its input state.
- **Density** picks how many of 9,216 points (at 16:9) are used, in an order that is even at any length, so moving it adds or removes points and leaves the rest alone. The default .5 gives the 4,600 the clips had.
- **Speed** is frame heights per second (1 is about 118 steps, the clips' 4 steps at 30 fps). Below .5 pulling back slows with it; at 0 everything holds, pulling back included. Falling pieces and dragging go on.
- **Level** is the lowest brightness that counts; each point needs between Level and .95. Black never counts.
- **Width** also widens a twig a little where it leaves its parent (1.25 times its own radius at most).
- **Searches** are limited to 600 a frame. After a drag, points keep their old nearest segment until their turn comes.
- **`replant`** moves the one root and drops the whole tree. There is always exactly one.
- **When dark** the root shows as one dot on outlets 0 and 1.

## Constitution check

- Codebox-first: fourth exception (a network kept as a list), which Matt worded to cover this module. Judged.
- Cost, Constraint 7: the four codeboxes take at most 2.4 ms at 1080p (T012); the two mesh draws are not measured.

## Files

```
src/f_branch/definition.py (scene inline, as f_jam), codebox_{pic,line,tips,flow}.gen
package/javascript/f_branch.js; f_lines.js (exists, unchanged)
tests/modules/branch/: run_script.js, branch_mirror.py, test_branch.py, bench_branch.py, bench_branch_module.py
package/patchers/f_branch.maxpat (built)   package/help/f_branch.maxhelp   docs/f-reference/f_branch.md
```

## Blocks

| Block | Builds | Checkpoint |
|---|---|---|
| 0 Probes | thickness and brightness in one capture; growth speed in Max | Matt runs one patch |
| 1 Offline core | the script, mirrors | tests pass |
| 2 Codeboxes | pic, line, tips, flow (with the flash) | bench, cost |
| 3 Module | definition, scene, panel, messages | Matt: reaches, drags, cuts |
| 4 Close-out | docs, helpfile, menu, README | preflight report |

## Risks

- Max may run the script several times slower than Node, as it did for the first growing line (`beyond_pix.md`).
- Matt will play it from a controller, with many `root` messages per frame. Only the last one per frame counts.
- P-5 may still leave notches where a twig leaves a trunk.

## Sources

- `spec.md`; `ideas/light_branches_speed.js` and `light_branches_play.py` (in part); `.specify/stable/f_meander/plan.md`; `.specify/cracks/spike/codebox_cracks.gen`, read 2026-12-22. Took: code, numbers, packing.
