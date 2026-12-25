# f_channel_grader — Bpatcher Spec

_Last updated: 2026-12-25_
_Status: Working; in stable since 2026-12-25_

## Concept

Per-channel color grading using lift/gamma/gain controls on R, G, B, and Master channels. A standard film-style grading model: lift sets the black point, gamma adjusts midtones, gain sets the white point.

## Parameters

| Name | Type | Range | Default | Description |
|------|------|------|------|-------------|
| `bypass` | toggle | 0/1 | 0 | Bypass processing |
| `r_lift` | float | -1 to 1 | 0 | Red channel lift (black point) |
| `r_gamma` | float | -1 to 1 | 0 | Red channel gamma (midtone) |
| `r_gain` | float | -1 to 1 | 0 | Red channel gain (white point) |
| `g_lift` | float | -1 to 1 | 0 | Green channel lift |
| `g_gamma` | float | -1 to 1 | 0 | Green channel gamma |
| `g_gain` | float | -1 to 1 | 0 | Green channel gain |
| `b_lift` | float | -1 to 1 | 0 | Blue channel lift |
| `b_gamma` | float | -1 to 1 | 0 | Blue channel gamma |
| `b_gain` | float | -1 to 1 | 0 | Blue channel gain |
| `m_lift` | float | -1 to 1 | 0 | Master lift (all channels) |
| `m_gamma` | float | -1 to 1 | 0 | Master gamma |
| `m_gain` | float | -1 to 1 | 0 | Master gain |

Per channel: `2^gain * clamp(x + lift, 0, 1)^(1 / 2^gamma)`, so gain and gamma are in stops and 0 changes nothing. Master runs the same step on the result.

## Signal Chain

```
texture in → jit.gl.pix (lift/gamma/gain codebox, per channel)
           → texture out
```

Parameters routed via `route bypass r_lift r_gamma r_gain g_lift g_gamma g_gain b_lift b_gamma b_gain m_lift m_gamma m_gain`.

## Loose Threads

- None known.

## References

Per-channel lift/gamma/gain color grading is standard colorist practice; the param naming and layout are this library's own convention. No external source was consulted. The dense twelve-dial panel is the shipped legacy design, deliberately reproduced.

See `docs/f-reference/f_channel_grader.md` (this file) for the full parameter reference.

## Provenance

- **Used:** no source recorded. Lift, gamma and gain per channel is standard color-grading practice.
- **License and notices:** none needed that we know of.
- **Ours:** the formula's scaling in stops, the master stage after the channels and the panel; no source consulted that we know of.
- **How known:** the source audit of 2026-12-11 and 12 found nothing (Claude, offline; a search of likely sources, not proof).

## Source File

`package/patchers/f_channel_grader.maxpat`
