# Blend modes (common image-editor vocabulary), and frequency-band blending

_Captured 2026-12-10 (Matt asked, while looking at the S1 cross-synthesis pictures, to reference common other image editors Photo blend modes). Status: idea, not specced. Claude, offline; the formulas below are from memory of the standard definitions and must be checked against the W3C Compositing and Blending spec (or Adobe's) before anything is built. Not verified in Max._

## What overlaps (read first, per CLAUDE.md)

- **Vsynth `vs_blendmode_mixer`**: 2 inputs, 12 `vs_bm_*.genjit` files (`absdiff add alpha avg exclude max min mod mult negate screen sub`; the inventory says 13, the installed folder has 12, `docs/vsynth-reference/module-inventory.md` vs the folder listing 2026-12-10). It is `@type char` (8-bit; per `ideas/cross_synthesis.md`).
- **jit.fx `co.*` composites** (`docs/max-reference/jit_fx.md`, an offline read, not verified in Max): `additive average brightlight burn darken difference dodge exclude freeze glow hardlight heat inverse lighten multiply negate normal overlay reflect screen softlight stamp subtractive`. So overlay, soft light, hard light, dodge and burn already exist as slabs, two inputs, `amount` per plane.
- **f_ has no blend module.** `f_vf_mix` blends two vecfields only. Several f_ modules end in `mix_pct`, which is a dry/wet blend, not a blend mode.

So the image-editor vocabulary is mostly covered by existing parts at 8 bits. What is missing is below.

## Not covered by either (candidates)

| Group | Modes | Note |
|---|---|---|
| Contrast, linear family | Linear Burn, Linear Light, Vivid Light, Pin Light, Hard Mix | Linear Light = `B + 2A - 1`; the usual partner of a high-pass layer. |
| Division | Divide | `B / A`; flat-field correction, un-multiplying a shading layer. |
| Whole-pixel pick | Darker Color, Lighter Color | Choose the whole pixel by luma, not per channel. |
| Non-separable (HSL-style) | Hue, Saturation, Color, Luminosity | Work on a luma/chroma split; the W3C spec gives the helper functions. |
| Stochastic | Dissolve | Needs a hash per pixel; the sin hash is fine. |

Also worth deciding: float32 throughout (`@type float32`, as the cross-synthesis modules use) so values outside 0..1 survive between modes, which the char path clips.

## Shape options

1. **One `f_blend` module**: two texture inlets, a mode menu, `mix_pct`, bypass. Archetype like `f_crossover`. Modes as a branchless `switch` ladder in one codebox (cost is the same whichever mode is picked; none of these are heavy). Covers the whole image editors list in one place, float32, with the missing groups above.
2. **Only the missing groups**, as a companion to `vs_blendmode_mixer` and `co.*`. Smaller, but a user then has to know which module has which mode.
3. **Part of `f_phasemag`**: no. Blend modes are per-pixel and `f_phasemag` is spectral; folding them in would double the module for unrelated controls. Keep them separate.

My lean (a recommendation, not a decision): option 1, if it is built at all.

## Frequency-band blending (the cross-synthesis tie-in)

Matt's observation on the S1b vocoder pictures (2026-12-10): the vocoder reads as a **lowpass mask**, and that looks useful. The retouching name for the same idea is *frequency separation*: split a picture into a lowpass layer and one or more high-pass bands, then blend each band with its own mode and amount, most often High Pass plus Linear Light or Overlay.

- The 6-band split in `tests/modules/cross_synthesis/spike/s1b_vocoder_variants.py` is already that decomposition (Gaussian differences, residual).
- A blend-mode-per-band module would be the generalization: inputs A and B, a band count, and per band a mode and amount. The vocoder's gain and normalized forms are two special cases (multiply by A's envelope; divide by B's, then multiply by A's).
- A lowpass-mask use of the existing vocoder needs no new module: take the residual from A and the bands from B (S1b: correlation with A +0.25 / +0.40, with B 0.70 / 0.54).

Open: whether this is one module (`f_blend` with a Bands section) or two (`f_blend` plus a band-split module that outputs the bands as textures). The two-module route reuses `f_crossover`, which already splits bands.

## Decisions (Matt, 2026-12-10)

1. **One `f_blend` module with the missing modes, in float32** (option 1). Whether it also repeats the modes `vs_blendmode_mixer` already has is open (a user would expect the full image editors list in one menu).
2. **Band-split-then-blend goes with the cross-synthesis specs** (`.specify/cross_synthesis/overview.md`), not here.
3. Still not specced or built.

## Open questions (Matt's, answered above)

1. Option 1, 2, or leave it to the existing mixers?
2. Is float32 headroom the main reason to build this, or the missing modes?
3. Does the band-split-then-blend idea belong with the cross-synthesis specs or here?

## Not done

No spec, no code, no check of the formulas, no check that the jit.fx composites behave as listed.

## Matte / mask blend module (Matt, 2026-12-10: "neither, we might look at a matte/mask blend module later")

Prompted by Resolve's composite dropdown, which after its 27 blend modes lists five matte entries (Foreground, Alpha, Inverted Alpha, Lum, Inverted Lum; read off Matt's screenshots 2026-12-10, their exact Resolve semantics not read). Decision: **not in `f_blend`** (no Matte menu, no mask inlet there). If it is looked at later: a separate module, probably a mask-driven blend (a mask inlet, or the layer's own luma or alpha as the matte, `result = base + (B - base) * Mix * matte`). Open then: alpha support (f_ ignores alpha, `f_blend` spec G9), whether it composes with `f_blend`'s modes or is its own mixer. Not specced, no tasks.
