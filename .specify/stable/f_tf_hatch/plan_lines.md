# Plan: f_tf_hatch, Lines style

_2026-12-27 (Claude, offline). Spec: `spec_lines.md`. Proposals, not reviewed._

## Stages (all float32)

```
tensor -> e1 -> e2 -----------------------------------> e3 -> outlets
tensor -> blur_h -> blur_v -> axis -> along <-> across --^
                              (loop grid; across is the state)
```

| Stage | Does |
|---|---|
| `blur_h`, `blur_v` (new) | Soften: blur the raw tensor |
| `axis` (new node, E1's codebox again) | Line direction with Offset, and presence against Floor |
| `along` (new) | Average the previous state along the lines, add noise; restart |
| `across` (new) | Difference of Gaussians across the lines. **The state**, fed back to `along` |
| `e3` (changed) | Takes the state on a second inlet; Style picks the source; Tone, then Line and Contrast as now |

- **Skipping:** in Strokes the five new stages return at once; in Lines `e2` does. The passes themselves still run.
- **Builder:** feedback wire as `f_engrave` (`align` and `hold`); the loop grid through `render_dim`'s `area` option, beside
  the existing `downsample` (`build/spec.md`). Panel swapping by menu is new: `panel_toggle` swaps faces from a button, so
  either it learns to follow a menu or the menu gets a small script.
- **Units:** the spike uses pixels of a 540-row grid. Spacing becomes frame heights.
- **Tone:** `e3` reads the pre-stage's quarter-size picture.
- **Axis:** E1 leaves the axis unset at a zero tensor; `along` needs a fallback there (the spike used horizontal).
- **Unconnected:** all zeros decodes to a false direction (`f_tensor_type.md` rule 5): E1's presence must still gate it.

## Risks

- **Idle cost.** Strokes is at about 4.6 ms of its 5 ms gate, and five more passes have a floor. Measured first (T101);
  if it does not fit, the fallback is a separate module (the earlier plan is in git, commit `9eb81238`).
- **Zigzag in near-vertical lines** (seen on the GPU). Cause not known; candidates are the nearest-texel axis read and the
  2 px march step. Settle it in the mirror.
- **Lines cost unmeasured:** about 70 texture reads per loop texel.
- **Settling speed depends on frame rate** (one sweep per frame).
