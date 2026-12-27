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

- **Skipping:** in Strokes the five new stages return at once and are sized to a few texels (a `dim` message, restored for
  Lines), so idle cost is the draw calls alone. In Lines `e2` returns at once.
- **Builder:** feedback wire as `f_engrave` (`align` and `hold`); the loop grid through `render_dim`'s `area` option, beside
  the existing `downsample` (`build/spec.md`). Panel swapping by menu is new: `panel_toggle` swaps faces from a button, so
  either it learns to follow a menu or the menu gets a small script.
- **Units:** the spike uses pixels of a 540-row grid. Spacing becomes frame heights.
- **Tone:** `e3` reads the pre-stage's quarter-size picture.
- **Axis:** E1 leaves the axis unset at a zero tensor; `along` needs a fallback there (the spike used horizontal).
- **Unconnected:** all zeros decodes to a false direction (`f_tensor_type.md` rule 5): E1's presence must still gate it.

## Risks

- **Idle cost** (T101): at most 0.80 ms at full grid size, not resolved further; shrinking the idle stages should remove
  nearly all of it (not measured). The module bench (T106) checks Strokes against the 5 ms gate.
- **Sizing by Style** is new beside `render_dim`'s `area`; settle how in T107.
- **Zigzag in near-vertical lines** (seen on the GPU): settled in the mirror (T102). Equal march steps of a whole number of
  texels pass a ripple of that period. The `along` codebox takes uneven steps (`uneven_steps` in the mirror).
- **Lines that never settle** (Matt, live, 2026-12-27): the march took straight steps, landed outside every curve and
  dragged the pattern inward for good (circles in the mirror: 0.04 to 0.07 change per frame at frame 480). Fixed with a
  midpoint step (under 0.001 and falling; GPU bench 8/8). Around defects about 0.009 remains.
- **Creep around defects** (T103, before that fix): on a still field with defects the lines keep moving slowly (mean change about 0.015 per
  frame, no pixel jumps). Whether that looks alive or wrong is for Matt's look (T109); a blend with the previous state
  would slow it, not tried.
- **Tone is moderate:** on saturated lines it moves mean ink from about 0.38 (dark) to 0.58 (bright).
- **Lines cost:** at most 0.89 ms for the five loop stages (T101), plus `e1` and `e3`.
- **Settling speed depends on frame rate** (one sweep per frame).
