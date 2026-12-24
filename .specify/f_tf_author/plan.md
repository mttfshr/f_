# Plan: f_tf_author

_2026-12-24, Claude. Spec: `spec.md`. Tasks: `tasks.md`._

## Shape

Stateless, one float32 stage at the render size, archetype `source`.

```
r draw ------------------------------> author (first inlet)
inlet 1, mask -> vs_inState ---------> author (second inlet), and its flag -> src_mask
author -> outlet 0 raw tensor, outlet 1 packed tensor
```

## Decisions

- **ADR-1 Points multiply, no atan2.** The doubled angle is a unit complex number. Each point multiplies it by the unit vector from the
  point to the pixel: Loop as is, Delta mirrored, Whorl squared, Cross squared and mirrored. There is no branch, so there can be no seam.
- **ADR-2 Core softens directionality** by `r^2 / (r^2 + core^2)` per point, multiplied together: 0 on the point, half at Core. Trace stays 1,
  so `f_tf_glyph` draws round marks there, as with `f_nematic`. Core is never under half a pixel.
- **ADR-3 Frame heights, y down.** Points are 0 to 1 of the frame, distances are scaled by the frame shape. Angle turns clockwise.
- **ADR-4 Mask is brightness (Rec. 601)** and scales strength only. Unconnected is read from the `vs_inState` flag, since a black mask
  and an empty inlet look the same. The flag lags at load, so a brief wrong frame is possible; the module holds no state.
- **ADR-5 Param names:** `type_a` to `type_d`, `x_a`, `y_a` and so on. `dx` and `dy` were dropped: they shadowed function arguments.
- **ADR-6 The pad is our own script,** `f_points_pad.js`. Max's `nodes` object reports slider weights, and a node's position only when asked
  (its reference page, read 2026-12-24), so drags and messages would need polling and extra cords. The script polls the controls by
  scripting name and sends drags to them, as `f_panel_graph.js` does. The eight positions stay as number boxes left off the panel, so
  messages (`x1`, `y1`, `type1` and so on), presets and drags meet in the same controls. They reach -0.5 to 1.5; the pad covers 0 to 1.

## Checks

Tier 1: mirror against the published formula, computed with atan2, and the codebox file's own text against the mirror
(`tests/lib/codebox_np.py`). Tier 2: GPU against the mirror, and cost. Tier 3: Matt, live.

## Sources

The spec's list. Nothing else consulted.
