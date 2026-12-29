# f_blend

The blend modes of an image editor, in float32. Inlet 0 is the **base** (the backdrop, what is already in the chain), inlet 1 is the **blend layer** (what is laid on it). Pick one of 26 modes, set the two input levels (**In 1**, **In 2**, -1 to 1, the same dials as the mixer), set the result's level with **Master** (0 to 1), and choose whether the result is held to 0 to 1 (**Clamp**) or left alone (**Unbounded**). Use it for a high-pass layer on Linear Light or Overlay, a flat-field Divide, Luminosity or Color to move tone and hue apart, Hard Mix for a posterized mask, Dissolve for a stippled cross-fade.

**Overlap with the mixer (2026-12-29, Matt):** Darken, Multiply, Lighten, Screen, Additive (the mixer's add), Difference, Exclusion and Subtract were left out on 2026-12-10 as duplicates of `vs_blendmode_mixer` and are back. There is no Normal mode: with In 1, In 2 and Master as the only levels, Normal showed the blend layer alone and ignored In 1. The mixer's avg, alpha, negate and mod are still only there. These work in float32 here and 8-bit in the mixer.

Written 2026-12-10 (Claude, offline) from `src/f_blend/{definition.py,codebox_blend.gen}`, `.specify/stable/f_blend/` and the bench logs under "Status". **Looked at in Max for layout only, by Claude (no image run, 2026-12-10); behavior not seen** (Matt's panel look and his other image-editor comparison are open). Ports are counted from 0.

## Inputs and outputs

| Port | Type | What it is |
|---|---|---|
| Inlet 0 | texture + control | the **base** (W3C backdrop). With nothing connected the module sees black. Control messages `in1`, `in2`, `master`, `mode`, `range_mode`, `dissolve_share`, `dissolve_seed` arrive here |
| Inlet 1 | texture | the **blend layer** (W3C source). **Nothing connected: the output is the base times In 1 and Master** |
| Outlet 0 | texture, float32 | the blended picture, at the render size |

R, G and B are blended each on their own except where a mode says whole pixel; alpha of the result is 1 (the base's alpha in bypass). Both inputs' alpha is ignored. A smaller or larger second texture is sampled bilinearly (inferred, not tested).

## Parameters

| Control | Range | Meaning |
|---|---|---|
| In 1 | -1 to 1, default 1 | level of the base, multiplied in before the mode (the mixer's `lvlin1`; message `in1`). 1 as is, 0 black, negative flips the sign (visible with Range Unbounded) |
| In 2 | -1 to 1, default 1 | the same for the blend layer (message `in2`) |
| Master | 0 to 1, default 1 | level of the result, as the mixer's Master: 1 as is, 0 black |
| Mode | 18 entries, default Overlay | see the table below |
| Range | Clamp, Unbounded | Clamp holds the result to 0..1 (the usual behavior). Unbounded does not clamp: Linear Light above 1 and Linear Burn below 0 survive, Divide by black becomes very large (a divisor is floored at 1e-6) |
| Share | 0 to 100, default 50 | Dissolve only (hidden, with Seed, in the other modes): the share of pixels taken from the blend layer |
| Seed | 0 to 100 | Dissolve only: re-rolls the pattern |
| Bypass | | the unscaled base on the outlet |

Control messages: `in1`, `in2`, `master`, `dissolve_share`, `mode` (0 to 25, the menu order), `range_mode` (0 or 1), `dissolve_seed`. `bypass` is the toggle only. In 1, In 2 and Master work as on the mixer (Matt, 2026-12-29): the output is the mode's result of the two scaled inputs, times Master. There is no layer opacity; `mix` was removed.

## Modes

`a` is the base and `b` the blend layer, both after their level dials, 0..1 per channel. **W3C** = the W3C Compositing and Blending Level 1 formula (`Cb` = a, `Cs` = b).

| # | Mode | Result | Source |
|---|---|---|---|
| 0 | Additive | a + b | Wikipedia prose |
| 1 | Dissolve | b at the pixels where a fixed hash is below Share, else a; no other mixing | common editor behavior; no published formula |
| 2 | Darken | min(a, b) | W3C |
| 3 | Multiply | ab | W3C |
| 4 | Color Burn | a = 1: 1; b = 0: 0; else 1 - min(1, (1 - a) / b) | W3C |
| 5 | Linear Burn | a + b - 1 | Wikipedia prose |
| 6 | Darker Color | the whole pixel with the lower luma; tie: a | common editor behavior, **unverified** |
| 7 | Lighten | max(a, b) | W3C |
| 8 | Screen | 1 - (1 - a)(1 - b) | W3C |
| 9 | Color Dodge | a = 0: 0; b = 1: 1; else min(1, a / (1 - b)) | W3C |
| 10 | Lighter Color | the whole pixel with the higher luma; tie: a | as 3, **unverified** |
| 11 | Overlay | a <= 0.5: 2ab; else 1 - 2(1 - a)(1 - b) | W3C |
| 12 | Soft Light | W3C form (a smooth variant; an editor's own differs slightly) | W3C |
| 13 | Hard Light | b <= 0.5: 2ab; else 1 - 2(1 - a)(1 - b) | W3C |
| 14 | Vivid Light | b <= 0.5: burn by 2b, 1 - (1 - a) / 2b; else dodge, a / (2(1 - b)) | derived from Wikipedia prose |
| 15 | Linear Light | a + 2b - 1 | Wikipedia prose |
| 16 | Pin Light | b <= 0.5: min(a, 2b); else max(a, 2b - 1) | memory of common editors, **unverified** |
| 17 | Hard Mix | 1 where a + b >= 1, else 0 (per channel) | memory of common editors (older definition), **unverified** |
| 18 | Difference | abs(a - b) | W3C |
| 19 | Exclusion | a + b - 2ab | W3C |
| 20 | Subtract | a - b | Wikipedia prose |
| 21 | Divide | a / b; b = 0 reads as white in Clamp | Wikipedia prose |
| 22 to 25 | Hue, Saturation, Color, Luminosity | SetLum / SetSat on a luma split (weights 0.3, 0.59, 0.11), ClipColor keeps the result in gamut | W3C |

Linear Light, Pin Light and Vivid Light are the "high-pass layer" family: a high-pass of a picture (mid-gray where flat) laid on the picture with Linear Light sharpens it.

## How it works

One `jit.gl.pix`, `@type float32 @adapt 0`, sized by `render_dim`, running one codebox. Each input is first multiplied by its level and the result by Master (the mixer does the same in `vs_bm_*.genjit`). A function computes the separable modes for a channel (a ladder of `switch` rungs, called for R, G and B); the whole-pixel modes (Darker / Lighter Color, the four HSL modes) are computed alongside, and the mode picks one result; Dissolve, Master, the empty-inlet rule, range and bypass come last. Every divisor is floored so no unselected rung can make infinity or NaN. Stateless, no frame delay; all modes cost the same.

Dissolve: `hash = fract(sin(x * 127.1 + y * 311.7 + seed * 17) * 43758.5453)` on the normalized pixel coordinate; the pixel comes from the blend layer where `hash < Share / 100`. Fixed in time, no anti-aliasing, so the pattern changes with the render size.

## Notes and limits

- **Unverified against another editor:** Pin Light, Hard Mix, Darker / Lighter Color (from memory, no source), Vivid Light (Wikipedia prose only) and Dissolve (no published formula). Pin Light, Hard Mix and Darker / Lighter Color are from memory of common editors' definitions (Hard Mix has an older sum-threshold and a newer vivid-light-threshold form; Darker / Lighter Color may compare channel sums). Check on a test pair before relying on them (`.specify/stable/f_blend/tasks.md` T050). The W3C formulas were read from a summarizing fetch, not verbatim.
- A downstream `@type char` module clips the float32 headroom (and the mixer is `@type char`); Unbounded only helps if the next stages are float32.
- Soft Light is the W3C form; other editors' Soft Light differs slightly.
- Premultiplied or alpha-aware compositing, masks and per-band blending are not here (band-split-then-blend goes with the cross-synthesis specs).

## Compared with other tools

DaVinci Resolve's Edit-page Composite dropdown (read off Matt's screenshots, 2026-12-10) has 27 blend modes: all of `f_blend`'s 18 except Dissolve, Normal, and nine that map onto the Vsynth mixer's modes (Add and Linear Dodge are both the mixer's add; Darken, Lighten, Difference, Exclusion, Multiply, Screen and Subtract are the others; the mixer's avg, alpha, negate and mod have no Resolve entry). Below a separator it lists five matte entries (Foreground, Alpha, Inverted Alpha, Lum, Inverted Lum); `f_blend` has none, by Matt's decision (2026-12-10): a matte / mask blend module may come later (`ideas/blend_modes.md`).

## Status

- Mirror: `tests/modules/blend/` `test_blend.py` 12/12 (offline, Claude, 2026-12-10, after the revision; the scalar W3C port in it was written from the summary).
- Bench (live, Claude): the 27-mode version passed 4/4 on 2026-12-10 (`tests/logs/20261210-154242-bench.log`, worst error 9.2e-7). The revised 18-mode codebox with level dials: `bench_blend.py` 5/5 (live, Claude, 2026-12-10, `tests/logs/20261210-172732-bench.log`, worst error 1.3e-5), contract bench 2/2.
- Cost (live, Claude, 2026-12-10, `bench_blend_module_cost.py`, `tests/logs/20261210-173316-bench.log`): the shipped patcher holds the bench's 60 fps pace at 512 squared, 1080p and 4K (median 16.4 to 17.0 ms in every case, bypass included), so the cost is under one frame but not resolved; no mode costs more than another. The 2 ms library target is not confirmed.
- Not done: Matt's panel look; Matt's other image-editor comparison.

## References

- W3C, "Compositing and Blending Level 1" (Candidate Recommendation Draft, 21 March 2024), sections 10.1 and 10.2: the separable formulas, Lum, ClipColor, SetLum, Sat, SetSat and the four non-separable modes. Algorithm used directly. https://www.w3.org/TR/compositing-1/
- Wikipedia, "Blend modes": prose for Linear Burn, Linear Light, Vivid Light and Divide. https://en.wikipedia.org/wiki/Blend_modes
- Pin Light, Hard Mix, Darker / Lighter Color and Dissolve: the usual behavior as remembered by the author; no source read.
- The sin hash is the library's own idiom (`jit-gen-codebox` skill).

## Provenance

- **Used:**
  - W3C, "Compositing and Blending Level 1", sections 10.1 and 10.2 (https://www.w3.org/TR/compositing-1/): formulas and helper routines, rewritten in GenExpr.
  - Wikipedia, "Blend modes" (https://en.wikipedia.org/wiki/Blend_modes): Linear Burn, Linear Light, Vivid Light and Divide.
  - Pin Light, Hard Mix, Darker and Lighter Color, Dissolve: from memory, no source read.
- **License and notices:** W3C Software and Document License; notice in `package/licenses/w3c-software-document.txt`.
- **Ours:** The float32 treatment, the unbounded range and the module itself. The sine hash is a common idiom.
- **How known:** recorded at the time; checked in the source audit of 2026-12-11 and 12 (Claude, offline; a search of likely sources, not proof).

- Changed 2026-12-29 (Matt: the ins and Master should work as on the Vsynth blend mode mixer): `mix` (layer opacity, 0 to 100) replaced by `master` (result level, 0 to 1); Dissolve's share is the new `dissolve_share`. A patch that sends `mix` must drop it. Offline test 12/12; bench and cost not re-run; not looked at by Matt.
- Changed 2026-12-29 (Matt): the nine modes the mixer also has are back (27 modes, menu indexes renumbered: a patch that sends `mode N` must be updated). Offline test 12/12; bench not re-run.
- Changed 2026-12-29 (Matt): Normal replaced by Additive, which is the former Linear Dodge (Add) moved to index 0; 26 modes, indexes above 10 moved down by one. Offline test; bench not re-run.
