# Plan: f_tf_strain

_2026-12-24, Claude. Spec: `spec.md`. Tasks: `tasks.md`._

## Shape

Stateless, four float32 stages at the render size. Closest relative: `f_tf_tensormap`.

```
vecfield -> vs_inState -> a   (flow gradient -> tensor; spreading and spin)
r draw ----------------> a
a  out 0 -> bh -> bv -> c   (averaged tensor -> gain, floor, axis, both encodings)
a  out 1 -------------> c   (spreading and spin, not averaged)
c  out 0..3 -> outlets 0..3
```

## Decisions

- **ADR-1 Average the tensor, not the flow.** Averaging the flow only blurs it, and a flow that doesn't spread would still read fully
  directional. Averaging the tensor is what lets directions disagree. Averaging valid tensors gives a valid tensor.
- **ADR-2 17 readings per pass, spread over the distance**, tent-weighted, instead of tensormap's one reading per pixel. 3% of the height
  is 32 pixels at 1080p, which would need 65. The gradient is already smooth over Size, so the gaps between readings (an
  eighth of Average) don't show while Average is under about 8 times Size. Cost is the same at any setting.
- **ADR-3 Units (changed 2026-12-24, Matt: standardize on the contract).** x is a fraction of the frame's width, y of the height,
  as `f_vecfield_type.md` says; stage a multiplies x by the frame ratio. The first version had a `units` message because producers
  disagree; those producers are being changed instead (branch `claude/vecfield-units-labels-ae957c`), so the message is gone.
- **ADR-4 Axis is applied last.** Squeeze is the same tensor turned 90 degrees: swap xx and yy, negate xy. So it can't disagree with
  the averaging.
- **ADR-5 Edges:** readings stop at the first and last pixel, and the difference is divided by the distance really used, so an even stretch reads
  right up to the frame edge.
- **ADR-6 No atan2.** cos 2t and sin 2t come from the tensor directly, which avoids the (0, 0) NaN.
- **ADR-7 Unconnected:** the connected flag and a content test (a vecfield has B = 0.5, `vs_black` has 0), as in `f_vf_fluid`. `r draw`
  keeps it rendering with nothing connected, so consumers get neutral and not the last picture.
- **ADR-8 Floor fades** from hidden at Floor to full at twice Floor, on strength after Gain. It scales the whole tensor, so
  direction and directionality are unchanged where anything is left.
- **Gain default 0.2:** the 90th percentile of strength was 3.4 on the fluid still and 14 on the `f_rt` still (vector units per frame height).
  Provisional until the live look.

## Checks

Tier 1: NumPy mirror against exact answers. Tier 2: GPU against the mirror, and cost. Tier 3: Matt, live.

## Risks

- `r draw` and the texture arrive separately, so the module may run one frame behind. `f_vf_fluid` does the same. Not measured.
- A finished vecfield that reached its limit has false strain at the edge of the limited area (spec, edge cases).

## Sources

The spec's list, plus the codeboxes named in ADR-3. Nothing external consulted.
