# f_mobius — Bpatcher Spec

_Last updated: 2026-07-05_
_Status: Working_

## Concept

A UV-space processor: the texture is unchanged, but where each pixel samples from moves. `invert` goes from a rotation and zoom (0, identity at defaults) to the complex inversion `1/z` (1, center and edges trade places). `inv_path` chooses how it gets there:

- **Möbius** (`inv_path` 0, default, 2026-12-27): a Möbius transform at every setting, so circles stay circles (or straight lines) and nothing folds. Rotation and zoom fade out while the sphere under the plane turns by `invert * 90` degrees about its x axis: `(c*w + i*s) / (i*s*w + c)`, `c = cos(invert*pi/2)`, `s = sin(invert*pi/2)`, `w` the faded rotate+zoom of `z`. The dial stops at 1 in this mode.
- **Joukowski** (`inv_path` 1): a straight blend of the two ends, `a*z + b/z` in between. Angles are kept except at two points, but circles become ellipses and the plane is covered twice, so the picture folds. This was the only behavior before 2026-12-27.

## Parameters

| Name | Type | Range | Default | Description |
|------|------|-------|---------|-------------|
| `cx` | float | 0.0–1.0 | 0.5 | Transform center X |
| `cy` | float | 0.0–1.0 | 0.5 | Transform center Y |
| `rotate` | float | 0.0–1.0 | 0.0 | Rotation — full sweep = one revolution (mapped to 0–2π) |
| `zoom` | float | 0.0–1.0 | 0.5 | Zoom — 0.5 = identity, logarithmic scale (`10^((zoom-0.5)*5)`) |
| `invert` | float | 0.0–1.0 (Joukowski: 0.0–10.0) | 0.0 | From rotation/zoom (0) to complex inversion 1/z (1). Joukowski extrapolates beyond 1 |
| `inv_path` | button | Möbius / Joukowski | Möbius | How `invert` gets from 0 to 1 (above) |
| `bypass` | bypass | 0/1 | 0 | Standard bypass — raw texture passthrough |

## Signal Chain

```
in0 (texture + ctrl) → routepass jit_gl_texture jit_matrix

routepass out0 (texture) → mobius_pix in0
routepass unmatched → route cx cy rotate zoom invert inv_path bypass → live.dials → prepend param <name> → mobius_pix in0

mobius_pix out0 → out0
```

## Algorithm

`src/f_mobius/codebox_mobius.gen`; mirror `tests/modules/mobius/mobius_mirror.py`. Both paths are computed, `inv_path` picks one, then the center is added back and the result wrapped with `fract`. The Joukowski path floors `|z|^2` at 1e-4; the Möbius path floors its denominator at 1e-6.

Edge wrapping uses `fract` (tiling), not mirroring — differs from the mirror-edge-guard approach described in `.specify/f_mobius/spec.md`'s original sketch.

## Loose Threads

- `invert` range in `definition.py` is 0.0–10.0 (spec.md describes it as a 0–1 blend) — under Joukowski, values above 1 push past pure inversion into extrapolated territory; expressive but unverified against spec's stated acceptance criteria.
- Loxodromic sweet-spot exploration (spec.md's "budget an exploration session") not confirmed as complete.
- Where the warp shrinks the picture, `sample()` reads the nearest texel (measured 2026-12-28, `bench_mobius.py`), so fine detail can alias there (inferred, not looked at).
- Singularity guard is a fixed `max(mag_sq, 0.0001)` floor — no explicit NaN/inf check beyond that.

## References

Mobius transformations (`z -> (az + b) / (cz + d)`) are classical complex analysis: they map circles and lines to circles and lines and preserve angles. The four composing transformations (translation, rotation, scale, inversion) and the complex-arithmetic encoding are textbook material; no specific source was consulted.

The Möbius path is a rotation of the Riemann sphere, textbook material. The Joukowski blend and the invert-range interaction are this module's own additions. The vecfield-transform question (whether the module could output the transform's Jacobian as a field instead of resampling) was investigated and closed during development: resample is the correct mechanism (`tests/records/spike_mobius_vecfield_transform.py`, 2026-07).

See `docs/f-reference/f_mobius.md` (this file) for the full algorithm and loose threads (invert range, singularity guard).

## Source File

`patchers/f_mobius.maxpat`
