# f_splitscreen

Divides the frame into up to four regions, one picture each: straight splits (**Rect**), two lines at any angle through a pivot (**Angle**), rings about the pivot (**Ring**), turning spiral arms (**Spiral**), or scrolling stripes (**Stripes**). The pivot is live, so a boundary can be dragged, LFO'd or animated. Use it for multi-viewport layouts (with **Fit**), moving wipes, a rotating cross, or rings and spirals that cut between sources. A second outlet marks each region's area, so a later module can treat the regions differently.

Written 2026-12-19 (Claude) from `src/f_splitscreen/{definition.py,codebox_split.gen}`, `.specify/stable/f_splitscreen/` and the bench logs under "Status". Ports are counted from 0.

## Inputs and outputs

| Port | Type | What it is |
|---|---|---|
| Inlet 0 | texture + control | picture A; control messages arrive here |
| Inlet 1 | texture | picture B (nothing connected: black) |
| Inlet 2 | texture | picture C (nothing connected: black) |
| Inlet 3 | texture | picture D (nothing connected: black) |
| Inlet 4 | texture | profile, R channel, used in Ring and Stripes (see below) |
| Outlet 0 | texture, float32 | the composite, at the render size |
| Outlet 1 | texture, float32 | region mask: R = A's area, G = B's, B = C's, A = D's; the four sum to 1 |

## Parameters

| Control | Message | Range, default | Modes | Meaning |
|---|---|---|---|---|
| Mode | `split_mode` | 0 to 4, 0 | all | 0 Rect, 1 Angle, 2 Ring, 3 Spiral, 4 Stripes |
| Split | `split_axes` | 0 to 2, 2 | Rect, Angle | 0 X, 1 Y, 2 XY. One line always uses inputs A and B |
| Fit | `fit_mode` | 0 or 1, 0 | Rect | 0 Reveal (a window onto the full frame), 1 Fit (each input fills its region) |
| pad, X, Y | `split_x`, `split_y` | 0 to 1, 0.5 | all | the pivot, across and down. Drag the pad; double-click recenters |
| Angle 1 | `angle1` | 0 to 360, 0 | Angle, Stripes | the line used by Split Y and XY, degrees on screen; in Stripes, the stripes' direction |
| Angle 2 | `angle2` | 0 to 360, 270 | Angle | the line used by Split X and XY. 0 and 270 reproduce Rect |
| Radius | `ring_r` | 0 to 1, 0.5 | Ring, Spiral | the radius one profile width (or `Rings` bands) covers, in frame heights |
| Rings (Bands in Stripes) | `rings` | 1 to 24, 1 | Ring, Spiral, Stripes | even rings inside Radius when no profile is connected; in Spiral, how tightly the bands pack; in Stripes, bands per frame height |
| Arms | `arms` | -8 to 8, 1 | Spiral | how far it winds; each arm carries every connected picture once; negative winds the other way; 0 gives circles |
| Speed | `speed` | -2 to 2, 0.25 | Spiral, Stripes | turns (Spiral) or stripes (Stripes) per second; 0 holds |
| Feather | `feather_px` | 0 to 100, 1 | all | boundary softness, pixels at 1080p (scales with render height); 0 is a hard cut |
| Gap | `gap_px` | 0 to 100, 0 | all | divider, this many pixels at 1080p on each side of a boundary (so twice this wide in all); 0 draws nothing |
| (no control) | `gap_r`, `gap_g`, `gap_b` | 0 to 1, 0 | all | divider color |
| Bypass | | toggle | | picture A out; the mask marks A everywhere |

The panel shows only the controls the current mode uses.

## Regions

- **Rect and Angle, XY:** A, B, C, D in reading order at the default angles. **X or Y alone:** A and B.
- **Angle:** the lines run at true screen angles (45 reads as 45 on any frame shape).
- **Ring, no profile:** `Rings` even circles inside `Radius`, A at the center, cycling A, B, C, D outward, with one more region beyond. The cycle is always four long here, so with fewer pictures connected some rings are black; Spiral, Stripes and a profile cycle only through the connected pictures. A circle stays round at any frame shape.

## Spiral

The bands of Ring wound about the pivot and turned by a clock inside the module. The number of bands per turn is `Arms` times the number of pictures (2 to 4, by the highest connected inlet), so the circle closes with no seam. The pattern repeats outward; the profile inlet is ignored. `Feather` and `Gap` work along the radius, so they look thinner close to the center.

## Stripes

Parallel bands at `Angle 1`, cycling through the connected pictures, scrolled by `Speed` (at angle 0, positive moves down). `Bands` (the `rings` message) is the number per frame height. The pad slides the pattern.

With a picture on inlet 4 (a waveform generator, say), Stripes reads it: its width runs across the stripes, one width per frame height, repeating; its height runs along them. Brightness picks the input, so the generator's frequency and waveform set the stripes' number and widths, and a modulated or angled one bends or breaks them. `Bands` then does not set the spacing, only how fast `Speed` moves it.

## Ring profiles

With a picture on inlet 4, Ring reads it as a **polar map**: across the picture is radius (one width = `Radius`, repeating outward), down the picture is angle (the seam is on the left). Its brightness picks the input: `floor(value * n)`, where n is 2, 3 or 4 by the highest connected picture inlet. So:

- vertical stripes give circles, at whatever spacing the stripes have;
- diagonal stripes give spirals;
- scrolling the profile across moves rings in or out; scrolling it down rotates the shape;
- noise or a drawn texture gives irregular, organic boundaries.

## How it works

One stateless `jit.gl.pix`, float32, at the render size. Each pixel gets four region weights that sum to 1: from the signed distance to the two lines (Rect, Angle), or from 16 samples across the boundary for the feather (Ring, Spiral, Stripes). The composite is the weighted sum of the four pictures, and the same weights go out as the mask. The pad is Vsynth's `vsc_center_ctrl`.

## Notes and limits

- Fit works in Rect only (a wedge or a ring has no natural rectangle).
- The pad is square: it places the pivot correctly but does not show the frame's shape.
- A saved setup that used the earlier `split_lines`, Profile or Wavy controls no longer applies them.
- **Cost** of the worst case (feather, gap and Fit) is over the library's 2 ms target and under 5 ms. Spiral and Stripes are not timed on their own (they share Ring's sampling).

## Status

- Mirror: `tests/modules/splitscreen/test_splitscreen.py` 35/35 (offline, Claude, 2026-12-19).
- Bench (live, 2026-12-19): codebox 15/15 (`tests/logs/20261219-234048-bench.log`), contract bench 2/2 (`tests/logs/20261219-234020-bench.log`). Ring profiles differ from the mirror on under 1% of pixels, at edges.
- Seen in Max: Matt, 2026-12-19 (pad, per-mode panel, rings). Spiral, Stripes and the helpfile: Matt, 2026-12-20.
- Cost (1080p, chain 8, 2026-12-19, `tests/logs/20261219-234048-bench.log`): Rect default 1.12 ms, Ring 1.30, Rect with feather, gap and Fit 2.82. Readings taken earlier that evening on a busier machine were about three times higher.

## References

No outside code. The ring lookup (a texture row read along the radius, then a polar map) is a common technique, from model memory, not checked against a source.

## Provenance

- **Used:**
  - `ideas/f_splitscreen.md`: the module, captured from Matt's description, with his decisions. The line-partition math, the packed mask and the Reveal / Fit choice are the note's own.
  - The library's own conventions (`f_rivalry`'s composite-plus-mask outlets).
  - `docs/f-reference/module-inventory.md` and `docs/max-reference/jit_fx.md`: the overlap check only; nothing taken.
  - Vsynth's `vsc_center_ctrl`, loaded from the installed Vsynth package as the pivot pad, not copied.
  - The polar ramp: from model memory, no source consulted.
- **License and notices:** none needed.
- **Ours:** the module, its mirror and codebox.
- **How known:** recorded at the time.
