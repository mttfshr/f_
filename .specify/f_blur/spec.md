# Spec: f_blur

2026-12-31 (Claude). Matt: "let's make it general and call it blur or something like that", after asking whether the
dot-hills module was a blur. Tasks: `tasks.md`. **No code yet. B1 to B5 accepted by Matt as proposed, 2026-12-31.**

## What it is for

A wide, smooth blur that keeps color and stays smooth at large widths, for any picture. With two extra controls it also
turns dots into soft hills: patched into `f_vf_fieldmap`, their slopes are a force field that pulls, swirls or pushes
whatever the field drives (`f_vf_warp`, `f_vf_advect`, `f_vf_fluid`).

```
any picture -> f_blur -> ...
dots (f_tf_tracer out0, f_singularities out1) -> f_blur (Gain about 20) -> f_vf_fieldmap (Rotate) -> vecfield
```

## Seen so far

- The dots chain with a test blur passed Matt's look (`scratch/dots/look5.maxpat`, 2026-12-31): dots visibly cause the
  motion, every Rotate setting is worth using, Width up to about 0.1 most useful, gain about 20.
- In `look6.maxpat` the test blur beat `vs_2xblur` and `jit.fx.cf.gaussian` for this job "by a large margin" (Matt,
  2026-12-31).
- The test blur is gray only, two 49-tap passes at render size, seen at 640 x 320 only. At 1080p and Width 0.1 its taps
  would be about 11 px apart, wider than a small dot, so **it cannot be copied as it is** (worked out, not seen).

## Behavior

- **Inlet 0:** a picture. **Outlet 0:** the blurred picture, float32, render size. Values over 1 and under 0 pass.
- **Width** is the blur's sigma as a share of the frame height, the same look at any render size. At 0 the picture
  passes unchanged.
- **Gain** multiplies the result. A small dot spread wide is very faint, so dots need a high Gain.
- **Charge, Off:** each color channel is blurred on its own.
- **Charge, On:** red counts up and green counts down (the two kinds from `f_singularities`). Out is gray: 0.5 plus Gain
  times the blurred difference, so flat ground is 0.5.
- **Smooth over the whole range:** no blocks, grain or repeated copies, and a dot a few pixels wide is not lost.
- **Bypass** passes the input. **No input:** black (0.5 gray with Charge on).
- Nothing is stored between frames.

## Controls

| Label | Widget | Range | Default | Panel rule |
|---|---|---|---|---|
| Charge | menu: Off, On | 0, 1 | Off | a choice is a menu |
| Width | dial | 0 to 0.2 | 0.02 | primary: sets the character |
| Gain | number box, bottom right | 0 to 200 | 1 | gain is a number box, bottom right |

## Design (inferred, not tried)

- Shrink the picture by **averaging areas** until Width is a few texels, blur there with a small separable Gaussian,
  read back up smoothly. An offline test found a blur at quarter size accurate enough for discs, and single-pixel marks
  only with an area sum (`ideas/point_readers_downstream.md`, T1.4).
- Gain and the Charge step in the last stage.

## Done means

- A NumPy mirror: one dot gives a round Gaussian within 5% of the exact one at Width 0.005, 0.05 and 0.2, at a 16:9 and
  an odd size; a color picture keeps its channels apart; nothing jumps as Width crosses a change of shrink factor; Width
  0 returns the input.
- Cost at 1080p at most 2 ms (constitution, Constraint 7), measured in Max.
- Matt's look: on a picture, and in the dots chain with both dot sources. Reference doc, helpfile, menu, reference pages
  and demo row; preflight cited.

## Decisions (Claude's proposals; accepted by Matt 2026-12-31)

| | Question | Proposal |
|---|---|---|
| B1 | Name and panel title | `f_blur`, "Blur" |
| B2 | Charge as a menu here, or two inlets | Menu; one inlet |
| B3 | Edges | Repeat the edge pixel, as the test did; look for smearing |
| B4 | A dry/wet control | None; `f_blend` mixes a blurred and a sharp picture |
| B5 | `f_vf_fieldmap` Thresh must be below 0 for valleys to push | Say so in the helpfile; change nothing in fieldmap |

## Out of scope

Directional, radial or picture-steered blur (`f_tf_aniso_blur` follows a tensor); a Width texture inlet; dot velocity
or tracking; a vecfield outlet (`f_vf_fieldmap`'s job).

## Sources

- Separable Gaussian blur and shrink, blur, enlarge: standard methods from model memory, not checked. License: not
  applicable. Took: idea.
- The dots to potential to force chain: Matt and Claude, `ideas/point_readers_downstream.md` section 3. Ours.
