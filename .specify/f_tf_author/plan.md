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
- **ADR-6 Position pad: open until Phase 2.** `f_vf_vortex_multi` ships Max's `nodes` object as a three-point pad. Whether it can carry four
  points, y down, and stay in step with messages (FR-005) hasn't been checked. If not, number boxes (spec D5).

## Checks

Tier 1: mirror against the published formula, computed with atan2, and the codebox file's own text against the mirror
(`tests/lib/codebox_np.py`). Tier 2: GPU against the mirror, and cost. Tier 3: Matt, live.

## Sources

The spec's list. Nothing else consulted.
