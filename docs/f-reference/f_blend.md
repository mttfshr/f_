# f_blend

The blend modes other image editors have and Vsynth's `vs_blendmode_mixer` does not, in float32. Inlet 0 is the **base** (the backdrop, what is already in the chain), inlet 1 is the **blend layer** (what is laid on it). Pick one of 18 modes, set the two input levels (**In 1**, **In 2**, -1 to 1, the same dials as the mixer), set the layer's opacity with **Mix**, and choose whether the result is held to 0 to 1 (**Clamp**) or left alone (**Unbounded**). Use it for a high-pass layer on Linear Light or Overlay, a flat-field Divide, Luminosity or Color to move tone and hue apart, Hard Mix for a posterized mask, Dissolve for a stippled cross-fade.

**What is not here, on purpose (Matt, 2026-12-10):** every mode `vs_blendmode_mixer` already offers: add (Linear Dodge), subtract, absdiff (Difference), mult (Multiply), screen, exclude (Exclusion), max (Lighten), min (Darken), avg, alpha, negate, mod. Use the mixer for those. Overlay, Soft / Hard Light, Color Dodge and Color Burn are in `f_blend` although jit.fx `co.*` has them, because the mixer does not.

Written 2026-12-10 (Claude, offline) from `src/f_blend/{definition.py,codebox_blend.gen}`, `.specify/stable/f_blend/` and the bench logs under "Status". **Looked at in Max for layout only, by Claude (no image run, 2026-12-10); behavior not seen** (Matt's panel look and his other image-editor comparison are open). Ports are counted from 0.

## Inputs and outputs

| Port | Type | What it is |
|---|---|---|
| Inlet 0 | texture + control | the **base** (W3C backdrop). With nothing connected the module sees black. Control messages `mode`, `mix`, `range_mode`, `dissolve_seed` arrive here |
| Inlet 1 | texture | the **blend layer** (W3C source). **Nothing connected: the output is the base times In 1** |
| Outlet 0 | texture, float32 | the blended picture, at the render size |

R, G and B are blended each on their own except where a mode says whole pixel; alpha of the result is 1 (the base's alpha in bypass). Both inputs' alpha is ignored. A smaller or larger second texture is sampled bilinearly (inferred, not tested).

## Parameters

| Control | Range | Meaning |
|---|---|---|
| In 1 | -1 to 1, default 1 | level of the base, multiplied in before the mode (the mixer's `lvlin1`; message `in1`). 1 as is, 0 black, negative flips the sign (visible with Range Unbounded) |
| In 2 | -1 to 1, default 1 | the same for the blend layer (message `in2`) |
| Mix | 0 to 100, default 100 | opacity of the blend layer in percent: 0 is the base, 100 the full mode result. In **Dissolve** it is the share of pixels taken from the blend layer |
| Mode | 18 entries, default Overlay | see the table below |
| Range | Clamp, Unbounded | Clamp holds the result to 0..1 (the usual behavior). Unbounded does not clamp: Linear Light above 1 and Linear Burn below 0 survive, Divide by black becomes very large (a divisor is floored at 1e-6) |
| Seed | 0 to 100 | Dissolve only: re-rolls the pattern |
| Bypass | | the unscaled base on the outlet |

Control messages: `in1`, `in2`, `mix`, `mode` (0 to 17, the menu order), `range_mode` (0 or 1), `dissolve_seed`. `bypass` is the toggle only. The Master dial of the mixer is Mix here.

## Modes

`a` is the base and `b` the blend layer, both after their level dials, 0..1 per channel. **W3C** = the W3C Compositing and Blending Level 1 formula (`Cb` = a, `Cs` = b).

| # | Mode | Result | Source |
|---|---|---|---|
| 0 | Dissolve | b at the pixels where a fixed hash is below Mix, else a; no other mixing | common editor behavior; no published formula |
| 1 | Color Burn | a = 1: 1; b = 0: 0; else 1 - min(1, (1 - a) / b) | W3C |
| 2 | Linear Burn | a + b - 1 | Wikipedia prose |
| 3 | Darker Color | the whole pixel with the lower luma; tie: a | common editor behavior, **unverified** |
| 4 | Color Dodge | a = 0: 0; b = 1: 1; else min(1, a / (1 - b)) | W3C |
| 5 | Lighter Color | the whole pixel with the higher luma; tie: a | as 3, **unverified** |
| 6 | Overlay | a <= 0.5: 2ab; else 1 - 2(1 - a)(1 - b) | W3C |
| 7 | Soft Light | W3C form (a smooth variant; an editor's own differs slightly) | W3C |
| 8 | Hard Light | b <= 0.5: 2ab; else 1 - 2(1 - a)(1 - b) | W3C |
| 9 | Vivid Light | b <= 0.5: burn by 2b, 1 - (1 - a) / 2b; else dodge, a / (2(1 - b)) | derived from Wikipedia prose |
| 10 | Linear Light | a + 2b - 1 | Wikipedia prose |
| 11 | Pin Light | b <= 0.5: min(a, 2b); else max(a, 2b - 1) | memory of common editors, **unverified** |
| 12 | Hard Mix | 1 where a + b >= 1, else 0 (per channel) | memory of common editors (older definition), **unverified** |
| 13 | Divide | a / b; b = 0 reads as white in Clamp | Wikipedia prose |
| 14 to 17 | Hue, Saturation, Color, Luminosity | SetLum / SetSat on a luma split (weights 0.3, 0.59, 0.11), ClipColor keeps the result in gamut | W3C |

Linear Light, Pin Light and Vivid Light are the "high-pass layer" family: a high-pass of a picture (mid-gray where flat) laid on the picture with Linear Light sharpens it.

## How it works

One `jit.gl.pix`, `@type float32 @adapt 0`, sized by `render_dim`, running one codebox. Each input is first multiplied by its level (the mixer does the same in `vs_bm_*.genjit`). A function computes the separable modes for a channel (a ladder of `switch` rungs, called for R, G and B); the whole-pixel modes (Darker / Lighter Color, the four HSL modes) are computed alongside, and the mode picks one result; opacity, Dissolve, range, the empty-inlet rule and bypass come last. Every divisor is floored so no unselected rung can make infinity or NaN. Stateless, no frame delay; all modes cost the same.

Dissolve: `hash = fract(sin(x * 127.1 + y * 311.7 + seed * 17) * 43758.5453)` on the normalized pixel coordinate; the pixel comes from the blend layer where `hash < Mix / 100`. Fixed in time, no anti-aliasing, so the pattern changes with the render size.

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
