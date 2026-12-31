# Plan: f_tf_tracer

Spec: `spec.md` (two modes; D1 to D11, Matt 2026-12-30). Rewritten 2026-12-30 (Claude, offline) from the rewritten
spec; the first version (Beads only) is in git at `0f683c83`. The decisions below (P-1 to P-14) are Claude's and have
not been reviewed. Items marked *probe* are answered in Phase 0. P-1 to P-4 keep their numbers, which the recorded
probes cite.

## Summary

A small pix shrinks the incoming raw tensor to a coarse grid. A `v8` script reads it back, moves the dots and writes one
mesh. **Drift** (default, built first) gives each dot its own position and heading on the line under it. **Beads**
(built second) traces lines from singularities and sends dots out and back. Two more pix turn the captured dots into the
two outlets.

## Chain, per frame

```
inlet 0 (raw tensor) -> field (pix, coarse grid) -> jit.gl.asyncread -> f_tf_tracer.js
r draw -> gate (closed by bypass) -> f_tf_tracer.js (v8)
              Drift: note field change, births, move, deaths, tails -> mesh
              Beads: (retrace if the grid changed) move along paths -> mesh
          -> jit.gl.mesh (additive) -> jit.gl.node (float32, render size) -> dots -> outlet 0
inlet 1 (picture, optional) -> vs_inState ---------------------------------> over -> outlet 1
```

## Decisions: both modes

**P-1. What the grid holds.** `field` averages the raw tensor over each cell and passes it on unchanged in layout. The
script forms the doubled mark vector `m = (B - R, -4 (G - 0.5))`, whose angle is twice the angle the marks lie at. It
blends `m` between cells, so there is no branch to jump across. Directionality is `|m| / (R + B)`; edge strength is
`sqrt(R + B)`. A cell with `R + B` near 0 holds no field (`f_tensor_type.md`); an unconnected inlet 0 is also gated with
`vs_inState`. Each mode sets its own grid size: Beads 96 on the long side (T001, T003), Drift 128 (T008, Matt's pick).

**P-7. Dots** are white (D4), composited over each other in the capture (blend 6 7, as the scratch patch), so overlapping
faded dots don't cut each other, then clamped in the pix. Both modes have tails (D11): the last positions of each dot, drawn as two tapered segments, as in `drift.js`.
`dots` outputs them over black; `over` mixes them onto inlet 1.

**P-8. Units.** Positions, Size and Fade are in frame heights, times in seconds. The grid follows the frame shape; a new
shape starts over.

**P-9. Math apart from Max.** Everything from grid to vertices is plain functions at the top of the script, run under node
by the tests, with a seeded random source. Small functions, one dot or line a call
(`docs/max-reference/v8_script_speed.md`); the scratch `bang` loop is split up.

**P-13. One script, one mode at a time.** Only the selected mode runs; a mode change clears the dots. The Mode menu is
added with Beads (Phase 4); the Drift build has no menu and no Beads controls.

## Decisions: Drift

**P-10. Movement** (FR-007), as in `scratch/tracer/drift.js`: one midpoint step a frame along the blended line under the
dot, taking the sign that continues the last step. Half are born heading each way. A dot's position is only ever
advanced, so a changing field cannot make it jump.

**P-11. Births and deaths** (FR-008). A cell can give birth if its edge strength is over Threshold and its directionality
over a floor (scratch: 0.15). Cells are drawn evenly from those that can give birth; a cell already holding 2 dots takes no more,
so dots don't pile up. A dot ends when its edge falls under 0.6 of Threshold (the gap stops flicker), when it leaves the
frame, or when its Life (0.6 to 1.4 of the setting) runs out; it fades in over 0.15 s and out over 0.2 s. Count is a
ceiling: with few edges there are fewer dots.

**P-12. Motion** (FR-009; probes T005, T006 passed). Each cell keeps a "has changed" value from 0 to 1 that rises with change
in the field and decays over a short hold. **Motion thins what is drawn** (Matt, 2026-12-30): a dot is shown if its
own fixed rank is under `1 - Motion + Motion * changed` of the cell it is on, so a still edge shows about `1 - Motion`
of its dots and a changing one all of them. Births ignore Motion. (The first build weighted births instead: with Count
filling every edge, 0 to 0.9 looked the same.) The scratch patch measured change in camera brightness. Here it is
measured on the field. **Measure (T005, T006):** the difference from the last read, relative to strength: with `v = (Jxx, Jyy, Jxy)`
and `|v| = sqrt(Jxx^2 + Jyy^2 + 2 Jxy^2)`, `d = |v - last| / (|v| + |last| + 0.25)`, and changed is
`(d - 0.2) / 0.2` clipped to 0 to 1, held by 0.85 a read. D9 stands: one cord.

## Decisions: Beads (set fields only)

**P-2. Finding singularities.** In each square of four cells, count how often `m` turns: +1 is a Loop, -1 a Delta. The
position is refined to where the blended `m` is zero. Squares found closer than 3 cells are one singularity with their
total turn (two half turns make a Whorl or Cross, T001; a pair of opposite ones is none), at the middle of those that turn
its way (T019: a Whorl on a cell corner also read a spurious opposite pair). The strongest 32 are kept.

**P-3. Exits without a formula.** Around each singularity, test a small circle for bearings at which the line points
straight out. A Loop gives one, a Delta three. A Cross gives four exits, a Whorl four
evenly spaced.

**P-4. Tracing:** midpoint steps, heading kept, stop at a singularity, past the frame, on closing, at a maximum length,
or where directionality falls below a floor. Duplicate lines dropped; Extra lines seeded in the widest gaps.

**P-5. Retrace on change.** The paths are kept until the grid changes, so a set field is traced once and a dragged point
is followed. Moving and noisy fields are not supported: dots jump (T002, T003a).

**P-6. Retrace budget.** A retrace took 2 to 3 ms in Max (T003), over NF-001 by itself, so it runs at most every other
frame. Dots move every frame on the paths they have. A frame with a retrace is over 2 ms; this happens only while the
field is changing.

**P-14. Shared controls with unlike values** (Matt, 2026-12-30: keep separate). Count is total dots in
both modes (D10), but the scratch patches used very different numbers:

| | Drift | Beads |
|---|---|---|
| Count | 3,000 | 4 a line, about 100 in all (inferred) |
| Speed | 0.15 heights a second | 0.25 |
| Size (dot width) | 0.006 heights | 0.016 |

One stored value would leave Beads as solid lines or Drift nearly empty on a mode change. Decided: each mode remembers (the script keeps both sets and drives the dials, T020)
its own Count, Speed and Size, and the three dials show the current mode's.

## Controls

| Name | Mode | Range | Default (Drift) | Widget (proposed) |
|---|---|---|---|---|
| Mode | both | Drift, Beads | Drift | menu |
| Count | both | 10 to 8,000 | 3,000 | dial |
| Speed | both | 0 to 2 heights a second | 0.15 | dial |
| Threshold | Drift | 0.01 to 2 | 0.5 | dial |
| Motion | Drift | 0 to 1 | 0.5 | dial |
| Life | Drift | 0.1 to 8 s | 1.5 | dial |
| Extra | Beads | 0 to 32 lines | 8 | dial |
| Tail | both | 0 to 0.5 s | 0.35 | number box |
| Size | both | 0.001 to 0.06 heights (width) | 0.006 | number box |
| Fade | Beads | 0 to 0.3 heights | 0.12 | number box |
| Bypass | both | on/off | off | switch |

Ranges and defaults come from the scratch patches; the Threshold and Life ranges are Claude's guesses. Threshold's useful
value depends on the source (`f_tf_tensormap` Strength, the lighting).

## Constitution check

- Codebox first: the script is exception 4 (lines or points kept as a list, drawn as a mesh). Grid, compositing and bypass stay in pix (judged).
- Numbers before eyes: Drift's birth and travel rules and Beads' tracing are checked under node (mechanical: `test_tracer.py`).
- Cost: 2 ms at 1080p, script and drawing. Drift measures about 2.0 to 2.1 ms at 3,000 dots, accepted by Matt 2026-12-30 (T007), field and composite pix not counted. The bench sees only the GPU; script time is read from the script's own log in Max (`G-v8-slow`: 5 s windows, five minutes with restarts).
- One concern: it draws moving dots; no points, pad or colors of its own (D6).

## Files

```
src/f_tf_tracer/definition.py, codebox_{field,dots,over}.gen
package/javascript/f_tf_tracer.js
tests/modules/tf_tracer/: run_script.js, tracer_mirror.py, test_tracer.py, bench_tracer.py, bench_tracer_module.py
package/patchers/f_tf_tracer.maxpat (built)   package/help/f_tf_tracer.maxhelp   docs/f-reference/f_tf_tracer.md
```

Test fields come from `tests/modules/tf_author/tf_author_mirror.py` and `tests/modules/tf_tensormap/tf_tensormap_mirror.py`.
`f_lines.js` is not reused: these are discs and short tails.

## Verification

| Story | Mechanism | When |
|---|---|---|
| 1 outlines (Drift) | dots stay on the edges of a saved moving field (`test_tracer.py`); Matt on the webcam | Phase 1, Phase 3 |
| 2 moving edges only (Drift) | births on one moving and one still edge (`test_tracer.py`); Matt walks in and stands still | Phase 0, 1, 3 |
| 3 beads (set field) | paths against the author formula; Matt compares with the scratch patch | Phase 4 |
| 4 over anything | outlet values (`bench_tracer_module.py`); Matt patches the camera into inlet 1 | Phase 3 |

## Blocks

| Block | Builds | Checkpoint |
|---|---|---|
| 0 Probes | Motion from the field, then Drift cost, then grid size | answers recorded; go, or change P-10 to P-12 |
| 1 Offline core | Drift in the script, tests | tests pass |
| 2 Codeboxes | field, dots, over | bench against the mirror |
| 3 Module (stories 1, 2, 4) | definition, panel | Matt: webcam, both outlets |
| 4 Beads (story 3) | tracing, Mode menu | Matt: author field beside the scratch patch |
| 5 Close-out | docs, helpfile, menu, README, preflight | preflight report |

## Risks

- Exposure and lighting changes may read as movement (not tested). A dimmer or noisier camera than Matt's may too: made frames at noise 6/255 failed.
- An edge sliding along itself does not change the field, so at Motion 1 an arm moving sideways can lose outlines. Known limit of D9.
- Script plus drawing misses 2 ms at 1080p. Spec's answer: dots on the GPU, which rewrites P-10, P-11 and Blocks 1 to 3.
- Max scripts can run 10 to 20 times slower for a while (`G-v8-slow`).
- The module bench can crash a fresh Max on the first `v8` it loads (`P-bench-crash`).
- Cluttered scenes fill with dots and people don't stand out (seen on a movie clip).

## Sources

- `spec.md` and its Sources; `ideas/f_tf_tracer.md`. Ours.
- `scratch/tracer/drift.js`, `codebox_drift_grid.gen`, `build_drift.py` and `scratch/tensor_dots/` (ours, gitignored), read 2026-12-30. Ours. Took: structure, defaults, the birth, death and motion rules.
- `.specify/constitution.md`, `docs/max-reference/v8_script_speed.md`, `mesh_capture.md`, `jit_gl_asyncread_architecture.md`; gates `G-v8-slow`, `P-bench-crash`. Ours. Took: conventions, limits.
- Winding numbers of a doubled-angle field, Newton's method for a zero of a blended field, change against a running average (background subtraction): from model memory, not checked.
