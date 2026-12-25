# f_engrave

**Type:** Processor: a picture in, an engraving out (print and ink mask). Optional vecfield inlet. Keeps one small state texture (the line phases), fed back one sweep per frame.
**Status:** In stable since 2026-12-25. Plate mode and its Input menu passed Matt's live look that day ("it looks great"). Built 2026-12-07 and revised the same day to the area-defined design below. Live look passed (Matt, 2026-12-09: "it looks really good", with the vecfield, Spacing, Length and Areas). Later live looks (Matt, 2026-12-09) covered Lattice, stacked tone ranges, Angle Spread and the regrouped panel ("panel is good"). The shaders match the Python model on the GPU: codebox bench `bench_engrave.py` 12/12 (`tests/logs/20261209-101150-bench.log`, T044), and the module contract bench passes (`tests/logs/20261209-100147-bench.log`). The model, `tests/modules/engrave/test_engrave.py`, is 20/20 offline.

_Reference written 2026-12-09 from `src/f_engrave/` (definition and shaders), `.specify/stable/f_engrave/{spec,tasks}.md` (Revision 2 and the Record) and `tests/modules/engrave/engrave_mirror.py`._

---

## What it does

Draws a picture the way an engraver does: **the lines exist to define the areas of the picture**, not to sit on top of it as a pattern.

- The picture is blurred and cut into **tone levels** (2 to 8). Each level is an area with its **own line direction**, bent to follow the shape of the area. Lines never cross an area's edge: a line system only agrees with line systems of its own level.
- Tone is shown three ways at once: **line width** (a hairline in the lights that swells in the darks), **mark type** (dots in the lights, dashes in the middle, lines in the darks, a cross set in the deepest darks) and **line spacing** (tighter in the darks).
- A thin **outline** can mark each area's edge. Outline 0 removes it.
- An optional **vecfield** on inlet 1 steers the lines where it has strength, so they can follow contours, shading, or any field you make.

One ink only. In **Picture** mode (the default) the print is dark ink on warm paper; the ink mask comes out separately for coloring or compositing downstream.

**Plate** mode (the Input menu, 2026-12-25) engraves a colored ink on black, such as a plate from `f_separate`. Marks go where the ink is, heavier where there is more, in the plate's own color on black, so engraved plates add up to one color print.

With nothing on inlet 0 the output is black.

---

## Signal Flow

Inlet 0: the picture, plus the control messages. Inlet 1: optional vecfield. Outlet 0: the print. Outlet 1: the ink mask. Outlets 2, 3: the line position across and along the lines.

```
picture -> pre_h -> pre_v -> mask_h -> mask_v -> field -> align <-> hold
                      |                            ^        |
                      |                  vecfield -+        v
                      +-----------------------> phase -> draw -> outlets 0, 1
```

Nine `jit.gl.pix` stages, all float32:

| Stage | Size | What it does |
|---|---|---|
| `pre_h`, `pre_v` | 640 x 360 | Blurred luminance (17 taps each way, sigma = Soften). Cuts the levels and is also the tone. In Plate mode R is 1 minus the brightest channel and G, B, A carry the plate's blurred color |
| `mask_h`, `mask_v` | 320 x 180 | The level masks, blurred (sigma 0.02 frame heights). Two textures of four, so up to eight levels |
| `field` | 640 x 360 | Per texel: line axis, level, and the across period (the spacing). The axis is the level's angle, bent by the gradient of its own level mask, then blended toward the vecfield |
| `align` | 320 x 180 | **The state.** One texel per line kernel (one kernel per pitch cell, jittered). R, G, B = phase across the line, along it, and for the cross set; A = level * 8 + axis + 4. One sweep per frame, fed back through `hold` |
| `hold` | 320 x 180 | Identity; its outlet feeds `phase` and loops back into `align` |
| `phase` | render size | Sums the 3 x 3 kernels around each pixel into three positions (across, along, cross), in cycles |
| `draw` | render size | Turns the positions and the tone into dots, dashes, lines, the cross set and the outline; paper and ink |

`draw` is split from `phase` to stay under the shader compiler's statement budget (an estimate, not measured).

### How the lines hold together

Each kernel stores a phase. Every frame it re-reads its eight neighbors' waves at its own position, flips the sign where the neighbor's line normal points the other way (a line has no direction), and averages. Neighbors of another level count 0.02 as much as its own, which is what stops lines at an area edge. The dots, dashes and lines all come from the one **along** phase, as whole multiples of it, so they stay continuous.

---

## Parameters

| Name | Type | Range | Default | Description |
|---|---|---|---|---|
| `pitch` | float | 0.006–0.05 | 0.0095 | Line spacing in frame heights (before Spacing). The lines take a few seconds to settle after a change |
| `stroke_len` | float | 0–3 | 1 | Length of all marks. 0 = short flicks, 1 = medium, 3 = long unbroken lines. Below 1 each period is cut into more pieces; above 1 the period is stretched (the along period is 9 pitches times Length) |
| `line_angle` | float | -180–180 | 0 | Turns the line directions of all areas, and the vecfield's lines, in degrees |
| `angle_spread` | float | 0–1 | 1 | How different the areas' line directions are. 1 = each area its own direction; 0 = every area the same (horizontal, then turned by Angle). Scales each area's angle toward horizontal, so in between the areas still differ but less |
| `marks` | float | 0–1 | 1 | Mix of marks by tone (dots, dashes, lines). 0 = one kind of line, set by Length, Swell and Hairline |
| `areas` | float | 2–8 | 4 | Number of tone levels. 2 to 4 use fixed cuts; 5 to 8 spread them evenly from 0.16 to 0.76 |
| `soften` | float | 0.002–0.03 | 0.005 | Blur before the areas are cut, in frame heights. Higher = larger, simpler areas |
| `order` | float | 0–1 | 1 | How strongly neighboring kernels agree. 1 = clean stripes; lower pulls each kernel toward its own random phase, giving broken, grainy strokes; 0 = Gabor-style noise that still follows the areas, the vecfield and Angle |
| `drift` | float | 0–1 | 0 | Slides the lines across by this many line spacings, wrapping at 1. No clock inside: drive it from a ramp (an LFO sawtooth) to make the lines flow |
| `spacing` | float | 0–1 | 1 | How much the line spacing follows tone: 0.6 to 1.8 times the pitch at 1, even at 0 |
| `bend` | float | 0–2 | 0.8 | How much the lines bend to follow the shape of their area |
| `outline` | float | 0–1 | 0.9 | Thin line at each area's edge. 0 removes it |
| `swell` | float | 0.5–3 | 1.6 | How line width grows with darkness. Higher = thinner until the deep darks |
| `hairline` | float | 0–0.3 | 0.08 | Thinnest line width, as a fraction of the local spacing |
| `tone_lo` | float | 0–1 | 0 | Lowest tone drawn, as a luma breakpoint like `f_tone_curve`'s. Swapped handles are sorted |
| `tone_hi` | float | 0–1 | 1 | Highest tone drawn. 0 to 1 draws everything |
| `tone_falloff` | float | 0–1 | 0 | Softness of the range's edges (the half-width of a smoothstep, as Edge Falloff in `f_tone_curve`). 0 = a hard step |
| `lattice` | float | 0–1 | 0 | Lines to dots. 0 = lines. Higher brings the along period down from 9 pitches (times Length) to 1 at the value 1, so the across and along phases make a dot lattice: one dot per cell, area a share of the cell set by tone. Cross is faded out as it rises |
| `cross_hatch` | float | 0–1 | 1 | Second set of lines across the darkest tones |
| `field_amt` | float | 0–1 | 1 | How strongly the vecfield on inlet 1 steers the lines. No effect when nothing is connected |
| `plate_mode` | menu | Picture, Plate | Picture | What inlet 0 carries (panel label Input). Picture: engrave its darks on paper. Plate: one colored ink on black; see Plate mode below |
| `bypass` | toggle | 0/1 | 0 | Outlet 0 passes the picture; outlet 1 passes its red channel. The chain keeps running underneath |

Internal, never set by hand: `src_picture`, `src_vec`, `width`, `height`, `bypass_gate`.

Panel (190 x 309; re-laid out 2026-12-16, Input menu added on top 2026-12-25): the five controls Matt rides are dials; the rest are number boxes in captioned groups. Every control has a small glyph (below a dial, above a number box) that shows what it does at its current value. The glyphs are symbols, not renders.

| Row | Controls | Widget |
|---|---|---|
| (top) | Input | menu |
| LINE | Pitch, Length, Angle, Order, Lattice | dials |
| AREAS | Areas, Soften, Spread, Bend, Outline | number boxes (how the picture is cut into areas and how lines sit in them) |
| INK | Marks, Swell, Hairline, Spacing, Cross | number boxes (what the lines are made of) |
| TONE RANGE and FLOW | Tone Lo, Tone Hi, Falloff; Field, Drift | number boxes (which tones this module draws; what moves or steers the lines) |

Each row's glyphs are one `jsui` strip running `package/javascript/f_dial_glyphs.js`, which reads each control by scripting name every 50 ms and redraws only when a value changed, so messages and presets show as well as drags. Dragging a glyph up or down changes its control (Shift for fine). Drawing, legibility, updates and cost passed a live look (Matt, 2026-12-16); so did glyph dragging (T074). The control names `length`, `cross` and `angle` are avoided as Param names on purpose (shader operator names); the panel labels read Length, Cross and Angle.

### Plate mode

For a color engraving: `f_separate`, one `f_engrave` in Plate mode per plate, then add their outlet 0s. Give each copy its own **Angle** (0, 30, 60 in the offline stills); equal angles stack the marks into rows.

- The tone is 1 minus the brightest channel, and the marks are the plate's color divided by its brightest channel, so a dim ink gives fewer marks, not darker ones.
- Paper leaves its lightest tones blank; a plate does not. Dots start at 3% coverage and reach the ordinary light dot at 22%, their area following the coverage in between. Noise above 3% in a plate's black therefore draws specks.
- **Tone Lo** and **Tone Hi** act on that tone, so faint ink is near 1: lowering Tone Hi removes the faintest marks.
- The print comes out darker than `f_separate`'s composite (0.74 and 0.68 of its mean in two offline stills). `f_separate`'s Gain lifts it.

Checked offline: the model by `test_engrave.py`, and the shader text of the three changed stages against the model. On the GPU: `bench_engrave.py` 12/12 (`tests/logs/20261225-085156-bench.log`), Plate included; Picture matches the shaders before Plate within 1.2e-7 (one-off comparison, 2026-12-25). Passed live (Matt, 2026-12-25). Its cost has not been measured.

### Giving tone bands their own looks

Stack modules on the same picture and give each a different tone range, set the way `f_tone_curve` sets its bands: two breakpoints on luma and a falloff. The range is judged on the blurred luminance that cuts the areas, so keep **Soften** the same. Each module draws only the pixels in its range: for example one for 0 to 0.4 with lines, and one for 0.4 to 1 with Lattice 1 and a different Angle. The ink masks (outlet 1) combine downstream and can be colored separately. Two ranges that meet at one breakpoint add up exactly to one module drawing everything, with or without falloff (tested offline). If a breakpoint falls inside an area (set **Areas** so the area cuts match), the lines are cut mid-line there, a hard step like `f_tone_curve`'s at falloff 0. Each module runs the whole chain, so cost grows with the number of modules; it has not been measured.

### Looks, by control

- **Calm lights, no herringbone:** Spread 0 (every area runs the same way; Bend still curves the lines around each area).
- **Short flicks:** Marks 0, Length 0.
- **Swell and hairline:** Marks 0, Length 3, then Swell and Hairline.
- **Mixed marks (the default):** Marks 1. Length now scales every mark.
- **Even lines:** Spacing 0.
- **Lines only, no area edges:** Outline 0.

---

## Notes

- **Lattice.** The dot lattice follows the areas and the vecfield, so the rows bend with a contour field. It has defects where a field has a singularity (a spiral at the center of rings; a few radial seams), and dark dots touch and merge. From the offline mock, nearest-neighbor spacing cv 0.06 (straight) and 0.07 (rings, away from the center): `tests/modules/engrave/spike/dots_check.py`. At values between 0 and 1 the cells are elongated, so the dots become short dashes.
- **Phase outlets.** Outlets 2 and 3 give the line position as a sawtooth: 0 to 1 across each line spacing, 0.5 on a line's center, and the same along the marks (period 9 pitches times Length). They follow Drift and the Spacing, are 0 with no picture, and pass the picture's red channel when bypassed. They are **periodic**, so they are not a continuous coordinate: `f_weave`'s across and along inlets expect one (they take the integer part to number the lines), and these will not drive it correctly (read from `f_weave.md`, not tried). Use them for anything that wants a repeating position, such as a custom mark profile through a tone curve.
- **Order.** The anchor is a random phase per kernel (a hash of its cell), pulled in with weight 3 times (1 - Order) while neighbors' weight is scaled by Order. At 0.5 the strokes break up; at 0 the look is anisotropic grain. By eye on the camera test image, offline (`tests/modules/engrave/spike/out/order_check.png`).
- **Vecfield.** It steers direction only; the areas still come from tone. Lines run **along** the vectors as they look on screen (x is multiplied by width / height, 2026-12-24), as strongly as the vector is long: the weight is the vector's length times 4, clamped to 1, times Field. A gradient field (from `f_vf_fieldmap`) points across contours, so set Angle to 90 to run along them. Blur the luminance before the fieldmap (for example `f_crossover`'s low band at about 12 to 30) or the directions are noisy, and give the fieldmap enough gain for the vectors to reach a quarter of full length. This chain was confirmed to look good live (Matt, 2026-12-09). `f_tf_tensormap` into `f_tf_axisflow` also works in principle but fades where an edge is perpendicular to its own Angle (per `f_tf_axisflow.md`; not tried here).
- **Unconnected vecfield** is gated by `src_vec` from `vs_inState`, which lags about 180 ms at load or disconnect (the f_vecfield contract); a brief steer from the empty inlet's black texture is possible then (inferred, not seen).
- **Pitch floor.** The state texture is a fixed 320 x 180, so the kernel pitch is `max(Pitch, 1/180, aspect/320)` frame heights. Spacing's tightest setting (0.6) needs kernels no further apart than the lines are, so very fine pitches with tight spacing may blur (inferred).
- **More than 4 areas.** Narrow bands can be too small to hold a line and read as texture; raise Soften. Five or more use eight angles spread so neighbors differ.
- **Lines settle over frames.** After a change of picture, Pitch or Areas the lines re-align over a few seconds. A still picture is exactly repeatable.
- **The picture is cut at fixed tone cuts**, not adapted to its histogram. A dark or low-contrast picture lands in few areas; adjust the picture upstream.
- **The paper and ink colors are fixed in Picture mode** (warm off-white and near-black). Color the ink mask (outlet 1) downstream to change them.
- **Cost (NF-001, measured 2026-12-09, per pass, chain of 8, upper bounds where the bench cannot resolve):** `phase` 0.22 ms at 640x360 and 1.17 ms at 1080p; `draw` 0.27 ms and 0.75 ms; `align` 0.26 ms; `field` 0.23 ms; the chain is roughly 2 to 3 ms per frame at 1080p (inferred by adding the stages). Stacked modules each run it again (inferred; Matt chose not to measure it, 2026-12-09).
- **Not verified:** behavior at render sizes far from 16:9; the statement budget of the split stages (they compile, per the live look).

### Decisions on record (Matt)

- The look is defined by areas, not a pattern over the photo; one ink (Revision 2, 2026-12-07).
- Picture / Plate replaces the Channels / Single plate toggle planned before Revision 2; marks start at 3% coverage (2026-12-25).
- The earlier flow-field build, which took a tensor map and three color plates, read as hatching and was replaced; its model is `tests/modules/engrave/spike/flow_mirror.py`.
- Vecfield, up to 8 areas, Length to 3 and tone-following Spacing were added 2026-12-07 to 2026-12-09, each on Matt's request after an offline mock or a question answered first.

---

## References

Original design, built from published ideas:

- Knoppel, Crane, Pinkall, Schroder (2015). "Stripe Patterns on Surfaces." SIGGRAPH. Read 2026-12-07 (sections 3 and 4): the line field's double cover (flip the phase where the normal flips) and the measure of a stripe field's quality. The module does **not** use the paper's global solve; the spike (`tests/modules/engrave/spike/spike_report.md`) found it clean but not shader work.
- Lagae, Lefebvre, Drettakis, Dutre (2009). "Procedural Noise using Sparse Gabor Convolution." SIGGRAPH. Recalled, not read: the idea of oriented phasor kernels on a jittered grid, summed per pixel.
- Tricard and others (2019), "Procedural Phasor Noise". Summing Gaussian-windowed complex waves and taking the angle of the sum is that paper's step; no code was taken.
- The aligned-kernel update (each kernel pulled toward its neighbors' waves, one sweep per frame, with an area gate) is original to this module and was developed in the spike.
- The hash is the mod-289 permutation hash from Ashima Arts' and Stefan Gustavson's webgl-noise (MIT, `package/licenses/permutation-hash-MIT.txt`), in a float32-exact variant checked in the mirror.

See also `.specify/stable/f_engrave/spec.md` (Revision 2) and `tests/modules/engrave/spike/spike_report.md`.

## Provenance

- **Used:**
  - Knoppel, Crane, Pinkall and Schroder (2015), "Stripe Patterns on Surfaces": the line field's double cover and a quality measure; its global solve is not used.
  - Lagae and others (2009), sparse Gabor convolution: recalled, not read.
  - Tricard and others (2019), "Procedural Phasor Noise": the angle of summed Gaussian-windowed waves; no code taken.
  - webgl-noise by Ashima Arts and Stefan Gustavson (https://github.com/stegu/webgl-noise): the mod-289 permutation hash, code taken.
- **License and notices:** MIT for the hash; notice in `package/licenses/permutation-hash-MIT.txt`.
- **Ours:** The aligned-kernel update and area gate, developed in our spike.
- **How known:** recorded at the time; checked in the source audit of 2026-12-11 and 12 (Claude, offline; a search of likely sources, not proof).
