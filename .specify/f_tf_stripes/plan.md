# Plan: f_tf_stripes

_2026-12-27 (Claude, offline). Spec: `spec.md`. Proposals, not reviewed._

## Stages (all float32)

| Stage | Size | Does |
|---|---|---|
| `blur_h`, `blur_v` | loop grid | Soften: blur the raw tensor |
| `axis` | loop grid | Line direction (with Turn) and trace |
| `along` | loop grid | Average the previous state along the lines, add noise; restart |
| `across` | loop grid | Difference of Gaussians across the lines. **The state**, fed back to `along` |
| `draw` | render size | Line threshold (with Tone), Floor, bypass; both outlets |

- **Builder:** feedback wire as `f_engrave` (`align` and `hold`); the loop grid through `render_dim`'s `area` option
  (`build/spec.md`), which gives the frame's shape at a fixed texel count.
- **Units:** the spike uses pixels of a 540-row grid. The module's Spacing is in frame heights; codeboxes convert with the
  grid height.
- **Decode:** `atan2` gets the +1e-7 bias (`f_tensor_type.md` rule 6). An unconnected inlet reads all zeros, which decodes
  to a false direction (rule 5): gate on the in-state flag.

## Risks

- **Zigzag in near-vertical lines** (seen on the GPU). Cause not known; candidates are the nearest-texel axis read and the
  2 px march step. Settle it in the mirror before the codeboxes.
- **Speed of settling depends on frame rate** (one sweep per frame). Accepted unless a look says otherwise.
- **Cost unmeasured.** The sum is about 70 texture reads per loop texel. Measure first; if over 2 ms, shrink the grid.
- **8-bit upstream:** not tested.
