# Plan: f_tf_tracer

Spec: `spec.md` (D1 to D7, Matt 2026-12-30). Created 2026-12-30 (Claude, offline). The decisions below (P-1 to P-9) are
Claude's and have not been reviewed. Nothing here has been run; items marked *probe* are answered in Phase 0.

## Summary

A small pix shrinks the incoming raw tensor to a coarse grid. A `v8` script reads it back, finds the singularities, traces
the lines and writes one mesh of dots. Two more pix turn the captured dots into the two outlets.

## Chain, per frame

```
inlet 0 (raw tensor) -> field (pix, coarse grid) -> jit.gl.asyncread -> f_tf_tracer.js
r draw -> gate (closed by bypass) -> f_tf_tracer.js (v8): find, trace, move, mesh
       -> jit.gl.mesh (additive) -> jit.gl.node (float32, render size) -> dots -> outlet 0
inlet 1 (picture) -> vs_inState ------------------------------------> over -> outlet 1
```

## Decisions

**P-1. What the grid holds.** `field` averages the raw tensor over each cell and passes it on unchanged in layout. The
script forms the doubled mark vector `m = (B - R, -4 (G - 0.5))`, whose angle is twice the angle the marks lie at, whatever
the producer's strength. It blends `m` between cells, so there is no branch to jump across. Directionality is
`|m| / (R + B)`. A cell with `R + B` near 0 holds no field (an all-zero texture reads as a false axis otherwise,
`f_tensor_type.md`); an unconnected inlet 0 is also gated with `vs_inState`.

**P-2. Finding singularities.** In each square of four cells, count how often `m` turns: +1 is a Loop, -1 a Delta. Same
crossing count as `f_singularities`, done in the script, since it already has the grid. The position is then refined to
where the blended `m` is zero. No GPU readback of `f_singularities` is used: it gives no positions.

**P-3. Exits without a formula.** Around each singularity, test a small circle for bearings at which the line there points
straight out. A Loop gives one, a Delta three. This replaces the scratch patch's closed form. Two half turns of one sign closer
than 3 cells are merged into one whole turn (added after T001): a Cross then gives four exits, and a Whorl, which has no
special lines, gets four evenly spaced.

**P-4. Tracing** as in the scratch patch: midpoint steps, heading kept, stop at a singularity, past the frame, on closing,
or at a maximum length. Also stop where directionality falls below a floor, so flat areas carry no lines. Duplicate lines
dropped; extra lines seeded in the widest gaps.

**P-5. Holding still while the field changes** (FR-007, *probe*). Singularities are matched to the last read by nearest of
the same turn. Extra lines keep their seed points and are reseeded only when a seed's gap closes. Each path keeps its dots'
phase as a fraction of its length, so a change of length moves dots a little rather than jumping them. A field that has not
changed is not retraced.

**P-6. Retrace budget.** The field may be read and retraced every k frames, k set from the measured script time, to hold
NF-001. Dots move every frame on the paths they have.

**P-7. Dots** are small discs, white (D4), added into the capture so overlapping faded dots don't cut each other, then
clamped in the pix. `dots` outputs them over black; `over` mixes them onto inlet 1.

**P-8. Units.** Positions, Size and Fade are in frame heights. The grid follows the frame shape; a new shape starts over.

**P-9. Math apart from Max.** Everything from grid to vertices is plain functions at the top of the script, run under node
by the tests, as in `f_meander.js`. Small functions, one item a call (`docs/max-reference/v8_script_speed.md`).

## Controls

| Name | Range | Default | Widget (proposed) |
|---|---|---|---|
| Speed | 0 to 2 frame heights a second | 0.25 | dial |
| Dots (per line) | 1 to 40 | 4 | dial |
| Extra (lines) | 0 to 32 | 8 | dial |
| Size | 0.002 to 0.06 frame heights | 0.016 | number box |
| Fade | 0 to 0.3 frame heights | 0.12 | number box |
| Bypass | on/off | off | switch |

Ranges come from the scratch patch. Its default Size, .012, looked small in a preview; .016 is a guess, for Matt's look.

## Constitution check

- Codebox first: the script is exception 4, a line kept as a list and drawn as a mesh. Reading, compositing and bypass stay in pix (judged).
- Numbers before eyes: tracing and finding are checked under node against `f_tf_author`'s formula (mechanical: `test_tracer.py`).
- Cost: 2 ms at 1080p. The bench sees only the GPU; script time is read from the script's own log in Max (as `f_meander` D-7).
- One concern: it draws dots on lines; no points, pad or colors of its own (D6).

## Files

```
src/f_tf_tracer/definition.py, codebox_{field,dots,over}.gen
package/javascript/f_tf_tracer.js
tests/modules/tf_tracer/: run_script.js, tracer_mirror.py, test_tracer.py, bench_tracer.py, bench_tracer_module.py
package/patchers/f_tf_tracer.maxpat (built)   package/help/f_tf_tracer.maxhelp   docs/f-reference/f_tf_tracer.md
```

Fields for tests come from `tests/modules/tf_author/tf_author_mirror.py`, `tests/modules/nematic/nematic_mirror.py` and
`tests/modules/tf_tensormap/tf_tensormap_mirror.py`. `f_lines.js` is not reused: these are discs, not lines.

## Verification

| Story | Verify (from spec) | Mechanism | When |
|---|---|---|---|
| 1 | paths against the author formula; Matt compares with the scratch patch | `test_tracer.py`; live | Phase 1, Phase 3 |
| 2 | outlet values; Matt patches Hatch and Glyph into inlet 1 | `bench_tracer_module.py`; live | Phase 3 |
| 3 | singularities on saved fields; Matt patches `f_tf_tensormap` and `f_nematic` | `test_tracer.py`; live | Phase 0, Phase 4 |

## Blocks

| Block | Builds | Checkpoint |
|---|---|---|
| 0 Probes | grid size, moving fields, script time | answers recorded; go or change P-1 to P-6 |
| 1 Offline core | the script, mirror, tests | tests pass |
| 2 Codeboxes | field, dots, over | bench against the mirror |
| 3 Module (stories 1, 2) | definition, panel | Matt: set field, both outlets |
| 4 Moving fields (story 3) | hold-still, budget | Matt: nematic and tensormap |
| 5 Close-out | docs, helpfile, menu, README, preflight | preflight report |

## Risks

- A coarse grid places singularities badly, or a fine one costs too much to read and trace.
- `f_nematic` or a picture gives so many singularities that the paths churn. Fallback: fewer, chosen by directionality around them, or story 3 limited to slow fields.
- Retrace time in Max is much worse than in node.

## Sources

- `spec.md` and its Sources; `.specify/stable/f_meander/{plan,tasks}.md`, `src/f_meander/definition.py`, `src/f_singularities/codebox_detect.gen`, `docs/max-reference/mesh_capture.md`, `jit_gl_asyncread_architecture.md`, read 2026-12-30. Ours. Took: the script-and-capture pattern, the crossing count.
- Winding numbers of a doubled-angle field, Newton's method for a zero of a blended field: from model memory, not checked.
