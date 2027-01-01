# f_blur

A wide, smooth blur that keeps color, set as a share of the frame height so it looks the same at any render size. With
Gain and Charge it also turns dots into soft hills, whose slopes `f_vf_fieldmap` turns into a force field.

Written 2026-12-31 (Claude) from `src/f_blur/{definition.py, codebox_*.gen}`, `package/javascript/f_blur.js` and
`.specify/stable/f_blur/{spec,plan,tasks}.md`.

## Inputs and outputs

| Port | Type | What it is |
|---|---|---|
| Inlet 0 | texture + control | the picture |
| Outlet 0 | texture, float32 | the blurred picture times Gain, at render size; values under 0 and over 1 pass; alpha 1. Bypass: the input |

Ports are counted from 0.

## Parameters

| Control | Range | Meaning |
|---|---|---|
| Charge (menu) | Off, On (default Off) | Off: each color channel is blurred on its own. On: red counts up and green down, and the result is gray, 0.5 plus Gain times the blurred (red - green). Flat ground is 0.5 |
| Width (dial) | 0 to 0.2, default 0.02 | the blur's sigma as a share of the frame height. 0 passes the picture unchanged. The dial is curved, so small widths get more of its travel. Above 512 pixels of sigma it stops growing (only above 2560 rows) |
| Gain (number box) | 0 to 200, default 1 | multiplies the result. A small dot spread wide is very faint, so dots need about 20 |
| Bypass | | the input on the outlet |

Messages: `charge`, `width`, `gain`.

## What it is for

```
any picture -> f_blur -> ...
dots (f_tf_tracer out0, f_singularities out1) -> f_blur (Gain about 20) -> f_vf_fieldmap -> vecfield
```

- **Dots as forces.** The slopes of the hills are a field: `f_vf_fieldmap`'s `rotate` at 0 pulls toward the dots, 90
  swirls around them, 180 pushes. With `f_singularities` use Charge On, so the two kinds turn opposite ways.
  White tracer dots need Charge Off (red minus green would be zero).
- **Set `f_vf_fieldmap`'s Thresh below 0** (the test patches use -1). At its default 0 it zeroes the field wherever the
  input is 0 or less, which with Charge On is the bottom of a deep green valley. (Inferred from fieldmap's Thresh rule.)
- Settings seen to work with fieldmap: Width 0.05, Gain 20, fieldmap gain 4, scale 0.004, thresh -1. Width up to about
  0.1 was most useful in the dots chain (Matt, on the test blur).

## How it works

Ten `jit.gl.pix` stages, a forward chain with nothing stored between frames: up to seven halvings (weights 1, 3, 3, 1),
a 25-tap Gaussian across and down at the small size, then a cubic B-spline enlarge to render size where Gain and Charge
apply. `f_blur.js` runs only when a message arrives: from the render size and Width it picks the number of halvings,
opens the gates past the stages in use and sizes each one. A stage not in use does not render.

Edges mirror the picture.

## Notes and limits

- **Cost:** 0.5 to 1.6 ms a copy at 1920 x 1080 (Claude, live, 2026-12-31, a scratch chain of the same codeboxes; the
  dearest case is a Width too small to halve). 4K not measured. A single-frame hitch when Width crosses a halving
  level was not measured.
- **Bypass does not save the cost:** it switches the last stage alone, and the other stages keep rendering.
- **Nothing patched:** pulling the cable leaves black; a module never patched shows an empty texture. Nothing redraws
  while unpatched, so turning Charge on does not make it gray.
- Not a dry/wet: `f_blend` mixes the blurred and sharp pictures.
- Not directional: `f_tf_aniso_blur` blurs along a tensor field.

## Status

- Built and benched 2026-12-31 (live): module bench 3/3, contract bench 2/2, codebox bench 5/5.
- Looked at live by Matt, 2026-12-31: a picture at several widths, the borders, the dots chain with both dot sources,
  the panel, the opening Width and Gain. All passed.

## Provenance

- **Used:** standard methods, from model memory with nothing opened or checked, idea only, no code: separable Gaussian
  blur and shrink, blur, enlarge; halving with weights 1, 3, 3, 1 as in "dual filtering" (M. Bjorge, SIGGRAPH 2015);
  cubic B-spline in four bilinear reads (C. Sigg and M. Hadwiger, GPU Gems 2, chapter 20). The dots-to-force chain is
  from `ideas/point_readers_downstream.md` section 3.
- **License and notices:** none needed.
- **Ours:** the codeboxes, the level rule and small-size sigma, the script, and the dots chain.
- **How known:** recorded at the time, 2026-12-31.
