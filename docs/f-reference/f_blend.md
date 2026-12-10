# f_blend

Photoshop / Affinity blend modes for two textures, in float32. Inlet 0 is the **base** (the backdrop, what is already in the chain), inlet 1 is the **blend layer** (what is laid on it). Pick one of 27 modes, set the layer's opacity with **Mix**, and choose whether the result is held to 0 to 1 (**Clamp**) or left alone (**Unbounded**). Use it where `vs_blendmode_mixer` (8-bit, 12 modes) and the jit.fx `co.*` composites (no linear, vivid, pin, hard-mix, divide, color-pick or HSL modes) fall short: a high-pass layer on Linear Light or Overlay, a flat-field Divide, Luminosity or Color to move tone and hue apart, Hard Mix for a posterized mask, Dissolve for a stippled cross-fade.

Written 2026-12-10 (Claude, offline) from `src/f_blend/{definition.py,codebox_blend.gen}`, `.specify/f_blend/` and the bench logs under "Status". **Not looked at in Max** (Matt's panel look and his Photoshop / Affinity comparison are open). Ports are counted from 0.

## Inputs and outputs

| Port | Type | What it is |
|---|---|---|
| Inlet 0 | texture + control | the **base** (W3C backdrop). With nothing connected the module sees black. Control messages `mode`, `mix`, `range_mode`, `dissolve_seed` arrive here |
| Inlet 1 | texture | the **blend layer** (W3C source). **Nothing connected: the output is the base** |
| Outlet 0 | texture, float32 | the blended picture, at the render size |

R, G and B are blended each on their own except where a mode says whole pixel; alpha of the result is 1 (the base's alpha in bypass). Both inputs' alpha is ignored. A smaller or larger second texture is sampled bilinearly (inferred, not tested).

## Parameters

| Control | Range | Meaning |
|---|---|---|
| Mode | 27 entries | see the table below |
| Mix | 0 to 100, default 100 | opacity of the blend layer in percent: 0 is the base, 100 the full mode result. In **Dissolve** it is the share of pixels taken from the blend layer |
| Range | Clamp, Unbounded | Clamp holds the result to 0..1 (Photoshop's behavior). Unbounded does not clamp: Linear Dodge above 1 and Subtract below 0 survive, Divide by black becomes very large (a divisor is floored at 1e-6) |
| Seed | 0 to 100 | Dissolve only: re-rolls the pattern |
| Bypass | | the base on the outlet |

Control messages: `mode` (0 to 26, the menu order), `mix`, `range_mode` (0 or 1), `dissolve_seed`. `bypass` is the toggle only.

## Modes

`a` is the base and `b` the blend layer, 0..1 per channel. **W3C** = the W3C Compositing and Blending Level 1 formula (`Cb` = a, `Cs` = b). "Existing" marks modes `vs_blendmode_mixer` or `co.*` already offer; they are repeated so the whole Photoshop list is in one menu (Matt, 2026-12-10).

| # | Mode | Result | Source |
|---|---|---|---|
| 0 | Normal (existing) | b | W3C |
| 1 | Dissolve | b at the pixels where a fixed hash is below Mix, else a; no other mixing | Photoshop behavior; no published formula |
| 2 | Darken (existing) | min(a, b) | W3C |
| 3 | Multiply (existing) | a b | W3C |
| 4 | Color Burn (existing) | a = 1: 1; b = 0: 0; else 1 - min(1, (1 - a) / b) | W3C |
| 5 | Linear Burn | a + b - 1 | Wikipedia prose |
| 6 | Darker Color | the whole pixel with the lower luma; tie: a | Photoshop behavior, **unverified** |
| 7 | Lighten (existing) | max(a, b) | W3C |
| 8 | Screen (existing) | 1 - (1 - a)(1 - b) | W3C |
| 9 | Color Dodge (existing) | a = 0: 0; b = 1: 1; else min(1, a / (1 - b)) | W3C |
| 10 | Linear Dodge (Add) (existing) | a + b | Wikipedia prose |
| 11 | Lighter Color | the whole pixel with the higher luma; tie: a | as 6, **unverified** |
| 12 | Overlay (existing) | a <= 0.5: 2ab; else 1 - 2(1 - a)(1 - b) | W3C |
| 13 | Soft Light (existing) | W3C form (a smooth variant; Photoshop's own differs slightly) | W3C |
| 14 | Hard Light (existing) | b <= 0.5: 2ab; else 1 - 2(1 - a)(1 - b) | W3C |
| 15 | Vivid Light | b <= 0.5: burn by 2b, 1 - (1 - a) / 2b; else dodge, a / (2(1 - b)) | derived from Wikipedia prose |
| 16 | Linear Light | a + 2b - 1 | Wikipedia prose |
| 17 | Pin Light | b <= 0.5: min(a, 2b); else max(a, 2b - 1) | memory of Photoshop, **unverified** |
| 18 | Hard Mix | 1 where a + b >= 1, else 0 (per channel) | memory of Photoshop (older definition), **unverified** |
| 19 | Difference (existing) | abs(a - b) | W3C |
| 20 | Exclusion (existing) | a + b - 2ab | W3C |
| 21 | Subtract (existing) | a - b | Photoshop (base minus blend) |
| 22 | Divide | a / b; b = 0 reads as white in Clamp | Wikipedia prose |
| 23 to 26 | Hue, Saturation, Color, Luminosity | SetLum / SetSat on a luma split (weights 0.3, 0.59, 0.11), ClipColor keeps the result in gamut | W3C |

Linear Light, Pin Light and Vivid Light are the "high-pass layer" family: a high-pass of a picture (mid-gray where flat) laid on the picture with Linear Light sharpens it. Averaging is Normal at Mix 50. Maximum and minimum are Lighten and Darken; absolute difference is Difference.

## How it works

One `jit.gl.pix`, `@type float32 @adapt 0`, sized by `render_dim`, running one codebox. A function computes the separable modes for a channel (a ladder of `switch` rungs, called for R, G and B); the whole-pixel modes (Darker / Lighter Color, the four HSL modes) are computed alongside, and the mode picks one result; opacity, Dissolve, range, the empty-inlet rule and bypass come last. Every divisor is floored so no unselected rung can make infinity or NaN. Stateless, no frame delay; all modes cost the same.

Dissolve: `hash = fract(sin(x * 127.1 + y * 311.7 + seed * 17) * 43758.5453)` on the normalized pixel coordinate; the pixel comes from the blend layer where `hash < Mix / 100`. Fixed in time, no anti-aliasing, so the pattern changes with the render size.

## Notes and limits

- **Unverified against Adobe:** Pin Light, Hard Mix, Darker Color and Lighter Color are from memory of Photoshop's definitions (Hard Mix has an older sum-threshold and a newer vivid-light-threshold form; Darker / Lighter Color may compare channel sums). Check on a test pair before relying on them (`.specify/f_blend/tasks.md` T050). The W3C formulas were read from a summarizing fetch, not verbatim.
- A downstream `@type char` module clips the float32 headroom; Unbounded only helps if the next stages are float32.
- Soft Light is the W3C variant, not Photoshop's.
- Premultiplied or alpha-aware compositing, masks and per-band blending are not here (band-split-then-blend goes with the cross-synthesis specs).

## Status

- Mirror: `tests/modules/blend/` `test_blend.py` 11/11 (offline, Claude, 2026-12-10; the scalar W3C port in it was written from the summary).
- Bench (live, Claude, 2026-12-10): `bench_blend.py` 4/4, `tests/logs/20261210-154242-bench.log`: all modes in both ranges against the mirror, worst error 9.2e-7; Dissolve share 0.254 / 0.497 / 0.743 at 25 / 50 / 75 percent. Scoped contract bench 2/2.
- Not done: cost at 512 squared and 1080p (T034); Matt's panel look; Matt's Photoshop / Affinity comparison.

## References

- W3C, "Compositing and Blending Level 1" (Candidate Recommendation Draft, 21 March 2024), sections 10.1 and 10.2: the separable formulas, Lum, ClipColor, SetLum, Sat, SetSat and the four non-separable modes. Algorithm used directly. https://www.w3.org/TR/compositing-1/
- Wikipedia, "Blend modes": prose for Linear Burn, Linear Light, Vivid Light, Divide and Linear Dodge. https://en.wikipedia.org/wiki/Blend_modes
- Pin Light, Hard Mix, Darker / Lighter Color and Dissolve: Photoshop's behavior as remembered by the author; no source read.
- The sin hash is the library's own idiom (`jit-gen-codebox` skill).
