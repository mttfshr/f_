# f_luma_processor — Bpatcher Spec

_Last updated: 2026-12-25_
_Status: Working; in stable since 2026-12-25_

## Concept

Luminance-selective processing. Isolates a luma range within the input texture and applies saturation, luminance shift, and hue shift within that range. The luma selection band is set by `low_mid` and `mid_high` breakpoints.

## Parameters

| Name | Type | Range | Default | Description |
|------|------|------|------|-------------|
| `bypass` | toggle | 0/1 | 0 | Bypass processing |
| `sat_amt` | float | -1 to 1 | 0 | Saturation adjustment within selected luma range |
| `lum_shift` | float | -1 to 1 | 0 | Luminance shift within selected luma range |
| `hue_shift` | float | -180 to 180 degrees | 0 | Hue rotation within selected luma range |
| `edge_falloff` | float | 0 to 0.5 | 0.1 | Softness of the luma selection boundary |
| `low_mid` | float | 0 to 1 | 0.33 | Breakpoint between low and mid luma bands |
| `mid_high` | float | 0 to 1 | 0.66 | Breakpoint between mid and high luma bands |

## Signal Chain

```
texture in → jit.gl.pix (luma selection + processing codebox)
           → texture out
```

Parameters routed via `route bypass sat_amt lum_shift hue_shift edge_falloff low_mid mid_high`.

## Loose Threads

- None known. Parallel structure to `f_hue_processor` — changes to one often suggest parallel changes to the other.

## References

Luminance-selective processing is the structural parallel of `f_hue_processor`'s band logic applied to luma instead of hue; both were developed in-house, no external source consulted. The hue-to-RGB lines match the widely used form published by Ian Taylor (https://www.chilliant.com). The low/mid/high band split shares the `low_mid`/`mid_high`/`edge_falloff` convention that `f_tone_curve` also uses.

See `docs/f-reference/f_luma_processor.md` (this file) for the full parameter reference.

## Provenance

- **Used:** the hue-to-RGB lines match the widely used form published by Ian Taylor (https://www.chilliant.com).
- **License and notices:** none needed that we know of; a common formula, credited in `package/credits.md`.
- **Ours:** the luma band mask and how it scales the three shifts, parallel to `f_hue_processor`; no source consulted that we know of.
- **How known:** found in the source audit of 2026-12-11 and 12 (Claude, offline; a search of likely sources, not proof). Our copy of the hue lines predates the logs, so where it came from is not recorded.

## Source File

`package/patchers/f_luma_processor.maxpat`
