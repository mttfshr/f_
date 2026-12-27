---
theme: vector-field
status: building
checked: 2026-12-27
summary: Continuous lines along a tensor field, grown by feedback. Built into f_tf_hatch as its Lines style; Matt's looks at the module are open.
axes: emergent, derived, field, signal-marks
---

# f_tf_stripes: continuous lines along a tensor field

_History: 2026-12-27, Claude with Matt. Matt noticed we keep reaching for `f_tf_hatch` to show tensors and asked for other
showcases, brush features, and whether the gaps between its strokes could close. Offline mock, GPU check of the shaders, then
a scratch patch in Max. Matt, live, 2026-12-27: "Good when moving". Planned first as a separate module; the same day he asked why, and chose to put it in hatch._

_Addendum, 2026-12-27 (later the same day): built as hatch's Lines style (`tasks_lines.md` T101 to T108), so the text
below that says "not built" is history. Brush 3 below (curved strokes with ends) is now how hatch draws Strokes, and a
picture can be the brush (`f_brush`). The other showcase ideas are in `tensor_showcases.md`._

## Gist

Each frame, average the previous frame a short way along the tensor's lines, then subtract a wide blur from a narrow one
across them, and feed the result back. A little fixed noise starts it. Evenly spaced stripes grow that follow the field,
including the half-turn defects a vecfield cannot hold. Spec, plan and tasks: `.specify/stable/f_tf_hatch/` (`spec_lines.md` and the two beside it); code in
`spike/lines/`.

## Why hatch has gaps

- **By design:** hatch smears sparse dots along each line, so a stroke ends about one Length either side of its dot. Raising
  Length and Density mostly whitens the frame.
- **A flaw:** strokes come out dotted or comb-like because 16 march steps are far apart for the dot size, at default settings
  too (offline mirror, zoomed; not checked in Max). 48 steps mostly fixes it, at an estimated 10 ms against hatch's 4.6.

## Observed

- Offline (Claude, NumPy, synthetic static field): unbroken lines, mostly settled by 12 frames, some zigzags early.
- GPU (Claude, codebox bench, 480 x 270, synthetic field): the shaders compile and grow stripes; slight fine zigzag in
  near-vertical lines. The image was looked at; only a contrast check was numeric. No mirror comparison.
- Max (Claude, screenshot): on the fruit still the lines wrap each ball; about 60 fps with `f_tf_hatch` running beside it.
- Max (Matt, 2026-12-27): good when moving.
- Not measured: cost of the stripe passes alone. Not reported: camera against turning still, each control.

## What already overlaps

- **`f_engrave`** is the close one: it already draws continuous lines along a field, keeps state between frames and flips
  phase where a line's normal flips. It is built around the picture's tone areas, takes a vecfield, and runs nine stages.
  Giving it a tensor inlet is another route; it was not put to Matt as a choice. (An earlier version of this line said he
  chose a separate module over it; that overstated it, corrected 2026-12-27.)
- `f_tf_hatch`, `f_tf_glyph`, `f_tf_aniso_blur`: the other tensor consumers. None keeps state or makes continuous lines.
- `f_gs` Maze, `f_ks`, `f_wc`, `f_swift`, `f_turing`: stripes that grow by themselves, without a field to follow.
- `f_gabor` (not built): an oriented band-pass of a picture, not a pattern generator.
- jit.fx: none found that grows oriented stripes (`jit_fx.md`, grep, 2026-12-27; `cf.kuwahara` reads a structure tensor to
  smooth a picture). No grade in `jit_fx_vs_ideas.md` changes. Vsynth: nothing in its inventory (grep, 2026-12-27).
- Gates: none touched.

## Brushes (asked the same day)

1. **Tone-driven width:** the line threshold follows the picture. In the scratch patch as `tone`; in the module's first version.
2. **Stamped marks:** a variant of `f_tf_glyph` drawing a brush image in each cell. Straight marks; not tried.
3. **True curved strokes** with a start and an end, able to taper: the most work; not tried.

## Other ways to show tensors (not chosen)

Polarized light (color fringes and dark brushes with a turnable polarizer; `f_nematic` has its own version, nothing for a
general tensor; no memory, likely cheap, the second pick); `f_tf_aniso_blur` as a painterly smear (built); two stripe
families from `f_tf_strain` (stretch and squeeze lines); brushed-metal highlights (`f_tf_backlog.md`).

## Open questions

The proposals are listed in `spec_lines.md` (L1 to L5); the cost of idle stages is measured first (T101).

## Sources

- Line integral convolution (Cabral and Leedom, 1993): from model memory, not checked here (hatch's source). Took: idea.
- Reaction-diffusion textures with directions (Witkin and Kass, 1991): from model memory, not checked. Took: nothing.
- Coherence-enhancing diffusion and shock filtering (Weickert): from model memory, not checked. Took: nothing.
- Fingerprint synthesis by repeated oriented (Gabor) filtering of noise along an orientation field (SFinGe, Cappelli and
  others, about 2000): from model memory, not checked. Close prior art for the loop. Took: nothing (recalled after the build).
- Difference of Gaussians as a band-pass: from model memory, not checked. Took: formula.
- "Hash without Sine" (Dave Hoskins), https://www.shadertoy.com/view/4djSRW, not reopened; copied from `f_tf_hatch`'s
  codebox. License: MIT, `package/licenses/hash-without-sine-MIT.txt`. Took: code.
