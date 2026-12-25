# Plan: f_stipple tensor inlet

_2026-12-24, Claude. Spec: `spec_tensor.md`. Tasks: `tasks_tensor.md`. Matt, same day: "Build it", with 16 directions and the wider line spacing._

## Shape

Still one stage and one pass. Pix inlet 1 is new; everything that reaches pix inlet 0 stays as it is.

```
inlet 0, picture and messages -> vs_inState -> stipple (first)     as today, with its own render trigger
inlet 1, raw tensor           -> vs_inState -> stipple (second)
r dim -> width, height Params                                      new; the size message to the pix stays
```

## Decisions

- **ADR-1 Only the line hash is swapped.** Today the grain is mix(directionless hash, line hash, Aniso.). Following replaces the line hash, point by point,
  with lines along the tensor or, where the tensor has no clear direction, with one random phase per pixel. (Not a second copy of
  the directionless hash, as in the prototype: on the pixel grid it draws moire lines, stronger than the real ones at 640 x 360.) All of them are fract(sin(.)), so their values are
  spread the same way and density holds at any Aniso., above 1 too.
- **ADR-2 Points are picked, never averaged:** by Follow (new or today's), by directionality (lines or directionless), and between the two nearest directions.
  Three more fixed random numbers per pixel, from `f_tf_hatch`'s hash12.
- **ADR-3 16 directions over 180 degrees,** numbered so that 180 is 0 again: no seam.
- **ADR-4 Lines at most 0.8 radians a pixel,** about 8 pixels from line to line. Freq., Coarse. and Zoom set the spacing below that. Today's lines keep
  today's formula, Angle fault included, so existing patches don't change.
- **ADR-5 The lines are drawn in pixels,** from `width` and `height` Params (`render_dim`), so their angle is right on a frame that isn't square. `dim` can't be read
  in a live Vsynth chain (`build/spec.md`).
- **ADR-6 An empty inlet is told by content,** as in `f_tf_blend` (its ADR-2): all zeros is not a tensor. No flag, so no late frame. A connected tensor of zero
  strength counts, as having no direction.
- **ADR-7 Along and Across slide the whole pattern** by the same distance as today, as one shift of the frame. Moving each direction along its own axis would send
  lines at 0 and at 170 degrees opposite ways.
- **ADR-8 The shader moves to `src/f_stipple/codebox_stipple.gen`.** `definition.py` keeps the shipped text until the patcher is built (T008), so
  source and patcher never disagree in between.

## Risks

- Line spacing is fixed in pixels at the cap, so the same settings look finer at 1080p than in the 640 stills.
- The random numbers don't move while the picture does. How that shimmers on video is not known (T009).
- `definition.py` finds two boxes by number (obj-5, obj-17) for the render trigger. A new inlet may renumber them; `test_stipple_static.py` checks.

## Sources

`docs/f-reference/f_tensor_type.md`, `src/f_tf_blend/codebox_blend.gen` (empty inlet), `src/f_tf_hatch/codebox_stage_e2.gen` (hash12, which credits Hoskins). Ours.
