# Plan: f_slip

Spec: `spec.md` (D1 to D7, Matt 2026-12-22). Created 2026-12-22 (Claude, offline). The decisions below are Claude's and have not been reviewed. *Probe* marks what is inferred until run in Max.

## Summary

A small codebox measures the brightness at the picture's right edge, one value per row. A script runs the locking loop down 540
rows and writes a strip of shifts. A codebox slides each row of the picture by its shift.

## Chain, per frame

```
picture (inlet 0), or the last output when Feedback is on -> edge (1 x 540, float32) -> jit.gl.asyncread -> f_slip.js
the picture's arrival, before it is moved -> gate (closed by bypass) -> f_slip.js (v8): roll, loop over 540 rows
       -> matrix 1 x 540 float32 -> jit.gl.texture (linear)
picture + shift strip -> move -> outlet 0; bypass passes the picture
shift strip           -> map  -> outlet 1 (0.5 is none); bypass 0.5
```

_Changed in T009 (2026-12-23, Claude): the first version ran the script on `r draw`, whose order against the picture is not fixed, so the two outlets could have shown different frames._

## Decisions

**P-1. The loop is `Slip`** from `.specify/stable/f_slip/spike/late_pull.py`, with gains per second (`rows2`) and the plain form of Pull. The whole loop sits in one function, since script globals in a loop cost 12 times as much in the cracks test.

**P-2. Why a script.** Each row starts from the one above, 540 deep, which a codebox cannot do in one pass. It is a list computed in a script and passed as a small texture; nothing is drawn. **The codebox-first rule has no exception worded for this.** `f_util_profile` and `f_lfo` already send script values as textures, so it counts as control data and needs no new exception (Matt, 2026-12-23, T002).

**P-3. Reading the edge.** One pass averages the right eighth of each row into a 1 x 540 strip, so 540 values are read and not a frame. **Green carries the whole row's brightness** (added with T003, 2026-12-23): in the clip, the pull on Roll came from the full width of the picture's lowest eighth, which the right edge alone does not give. It comes in the same readback at no extra read. A texture one pixel wide survives the readback (T010, 2026-12-23).

**P-4. Red is plane 1** in what the readback gives, and floats arrive exact (`docs/max-reference/jit_gl_asyncread_architecture.md`). `f_util_profile` may weight its channels wrongly for this reason, so its code is not copied.

**P-5. The Detune dial** is `dial()` from the same spike, laid out for Grip .5 and Damping .5. In the script it is a function, `detuning()`, with those two settings fixed; it runs only when the dial moves.

**P-6. Damping and strength stay linked.** Turning Damping down also loosens the hold, as D7's note records. Separating them would make low Damping ring without slipping, which is a duller failure. Matt can judge it live (T013).

**P-7. Wrapping without a seam.** The strip holds shifts that may pass a whole width. Between two rows that sit a width apart, plain blending would smear one row across the frame. The script unwraps rows before writing, and `move` wraps after blending.

**P-8. Feedback** measures the moved picture right after it is drawn. Changed in T009 (2026-12-23): no pass-and-hold pair, since the loop passes through the readback and no texture feeds itself. That saves a full-size pass and a frame of delay, which the test found closer to the clip.

## Constitution check

- Codebox-first: see P-2. Agreed by Matt 2026-12-23.
- Cost, Constraint 7: 2 ms at 1080p. Three light passes; expected well under (inferred).

## Files

```
src/f_slip/definition.py (script chain as raw boxes), codebox_{edge,move,map}.gen
package/javascript/f_slip.js
tests/modules/slip/: run_script.js, slip_mirror.py, test_slip.py, bench_slip.py, bench_slip_module.py
package/patchers/f_slip.maxpat (built)   package/help/f_slip.maxhelp   docs/f-reference/f_slip.md
```

## Blocks

| Block | Builds | Checkpoint |
|---|---|---|
| 0 Answers | source read, the rule question | Matt answers |
| 1 Offline core | the script, mirrors | tests pass |
| 2 Codeboxes | edge, move, map | bench, cost |
| 3 Module | definition, readback, panel | Matt: hit, pull, lose, catch |
| 4 Close-out | docs, helpfile, menu, README | preflight report |

## Risks

- Slants looked softer at 60 fps than at 30 in the offline stills. Judged by eye in T013.
- At 1080p each loop row covers two picture rows, so steep bends are interpolated. Check for stair steps.
- The look must stay a mechanism and not a retro filter: nothing is added to the picture (FR-003).

## Sources

- `spec.md`; `.specify/stable/f_slip/spike/late_pull.py` (in part); `docs/max-reference/jit_gl_asyncread_architecture.md`; `.specify/cracks/spike/gl_cracks.js`, read 2026-12-22. Took: code, numbers, readback facts.
