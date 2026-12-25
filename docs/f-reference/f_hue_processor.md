# f_hue_processor — Bpatcher Spec

_Last updated: 2026-12-25_
_Status: Working; in stable since 2026-12-25. The band editor was rewired that day and passed Matt's live look._

## Concept

Hue-selective processing. Isolates a flat-topped hue band — centered on `hue_center`, extending `hue_lower` degrees below and `hue_upper` degrees above, with a `edge_falloff`-degree smoothstep at each boundary — and applies saturation, luminance, and hue-rotation adjustments only within that band. A low-saturation gate (`smoothstep(0.05, 0.15, S)`) suppresses the effect on near-gray pixels regardless of hue, avoiding hue-selection noise in desaturated regions.

## Parameters

| Name | Type | Range | Default | Description |
|------|------|-------|---------|-------------|
| `hue_center` | float | 0–360 | 120.0 | Hue band center, in degrees |
| `hue_lower` | float | 0–180 | 36.0 | Flat-top extent below center, in degrees |
| `hue_upper` | float | 0–180 | 36.0 | Flat-top extent above center, in degrees |
| `edge_falloff` | float | 0–180 | 10.0 in the shader; the dial has no opening value of its own | Smoothstep falloff width at each boundary, in degrees — 0=hard edge |
| `sat_amt` | float | -1–1 | 0.0 | -1=full desaturate, 0=unchanged, 1=full boost, within the band |
| `lum_shift` | float | -1–1 | 0.0 | Additive luminance shift within the band |
| `hue_shift` | float | -180–180 | 0.0 | Hue rotation within the band, in degrees |
| `bypass` | toggle | 0/1 | 0 | Bypass processing |

## Signal Chain

```
texture in → jit.gl.pix (HSV decode → flat-top hue-band mask → HSV re-encode)
           → texture out
```

`sat_amt`, `lum_shift`, `hue_shift`, `edge_falloff` and `bypass` are routed to their controls.

### How the band is set

- **Panel:** the two number boxes hold the ends of the band in degrees (84 and 156 on opening). Dragging the strip writes to the boxes. The boxes update the strip and `hue_range.js`, which sends the shader a center and two half-widths (120, 36, 36). The band lies between the two values whichever is larger.
- **Messages:** `hue_center`, `hue_lower` and `hue_upper` go straight to the shader and do not move the panel; the next panel change replaces them. They can place a band across red (for example center 0, lower 30, upper 30), which the strip cannot, since it runs 0 to 360 without wrapping.

## Loose Threads

- **Band bug, fixed 2026-12-25 (T001).** The number boxes were bound straight to `hue_lower` and `hue_upper`, so an end in degrees arrived as a half-width: the top end, 156, became "156 above center". Typing never reached `hue_range.js`. A patch saved before then can open with a narrower band than it showed; the band now matches the panel.
- `hue_upper` defaulted to 156 from 2026-10-15 to 2026-12-25 because of that bug; it is 36 again, the panel's own band.

## References

Hue-band selective processing via HSV round-trip with an asymmetric flat-top band (`hue_center` + `hue_lower`/`hue_upper` + `edge_falloff`) was built in this project; no external source was consulted for it. The hue-to-RGB lines match the widely used form published by Ian Taylor (https://www.chilliant.com). The band math (`mod(hue - hue_c + 0.5, 1.0) - 0.5`, two smoothstep shoulders, saturation gate) is the precedent `f_dither_grain` reuses (its ADR-4).

See `docs/f-reference/f_hue_processor.md` (this file) for the full parameter reference.

## Provenance

- **Used:** the hue-to-RGB lines, in the shader and the strip script, match the widely used form published by Ian Taylor (https://www.chilliant.com).
- **License and notices:** none needed that we know of; a common formula, credited in `package/credits.md`.
- **Ours:** the flat-topped band with separate half-widths, the gray gate and the band editor; no source consulted that we know of.
- **How known:** the source audit of 2026-12-11 and 12 found only the hue lines (Claude, offline; a search of likely sources, not proof). Where our copy came from is not recorded.

## Source File

`package/patchers/f_hue_processor.maxpat`
