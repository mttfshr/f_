# f_jam

**Type:** Generator with memory (three outlets): up to 3,000 discs with real contact, one optional vecfield
**Status:** Built 2026-12-21. Benches pass (`.specify/stable/f_jam/tasks.md` T009, T012); Matt's live looks
passed 2026-12-22 (T013, T014, T017). Panel name: Jam.

_Written 2026-12-21 from `src/f_jam/`, `package/javascript/f_jam.js` and the bench runs._

## What it does

Discs collide, wedge, stack and let go. A vecfield pushes them, gravity pulls them, or both. Where the push converges they
crowd and jam; when it changes, the jam holds, then slips. With nothing patched they fall into a pile, and gravity turns
slowly so the pile keeps sliding.

Its main use is feeding other modules: outlet 1 says, for every pixel, where the disc it belongs to is.

## Inlets

| Inlet | What |
|---|---|
| 0 | Control messages |
| 1 | Vecfield that pushes the discs (optional). It is read back from the GPU, so the push arrives a frame or more late |

## Outlets

| Outlet | What |
|---|---|
| out0 | Discs over black, gray, with a one-pixel soft edge |
| out1 | Center map, float32: R, G = the center of the pixel's disc (0 to 1, y down), B = its radius in frame heights, A = 1. Between discs, the disc whose edge is nearest |
| out2 | Density: brighter where discs are packed, smooth, at the render size |

In a codebox that reads out1, the position inside a disc is `(norm - center) / radius` with x multiplied by the aspect
ratio. Read it with `nearest()`: blending two centers gives a place where no disc is.

`f_vf_seeds` reads out1 on its inlet 4: its marks then ride the discs, one mark per disc, sized to it.

Bypass is black on all three and stops the physics.

## Controls

| Control | Message | What it does |
|---|---|---|
| Push | `push 0-100` | How hard the vecfield pushes |
| Drag | `drag 0-1` | Slows moving discs; with Push it sets how fast they travel |
| Gravity | `gravity 0-20` | Constant pull toward Angle; 0 leaves only the field |
| Angle | `angle -180-180` | Which way gravity pulls: 0 down, 90 right |
| Turn | `turn -60-60` | Turns gravity, in degrees per second; 0 holds it |
| Count | `count 1-3000` | How many discs; a change starts over |
| Fill | `fill 0.05-0.6` | Share of the frame they cover; a change starts over |
| Size mix | `sizemix 1-3` | How much larger the large half is; a change starts over. 1 is all equal, which packs in neat rows |
| Friction | `friction 0-1` | Grip between touching discs |
| Shade | `shade 0-1` | out0: a different gray per disc; 0 draws all white |
| Spread | `spread 0.03-0.12` | out2: how far the density is smoothed |
| Restart | `restart` | Lay the discs out again, at rest |

The line at the bottom right of the panel shows the count, and says when the discs had to be made smaller than Fill asks.

## How it works

Max's physics engine moves the discs and keeps them apart, two steps per frame, in a flat box the shape of the frame. A script
reads the vecfield at each disc's center and turns it into a push, as strong sideways as down for the same distance on screen. Every disc is then drawn in a color that holds its own
center and size, and the gaps are filled with the nearest disc's values: that is the center map. The picture and the density
are both made from it.

## Notes and limits

- **Count costs CPU, not GPU.** The physics runs on the CPU, so the GPU timing does not show it. On the bench a pile of 3,000
  discs held 60 fps (16.6 ms per frame, the bench's own pacing, 2026-12-21). Below 60 fps the discs move in slow motion;
  they do not jump to catch up.
- **Strong pushing squashes the pack.** Contact is slightly soft. With discs driven into a corner for four seconds, Push 10
  kept all 1,000 visible, Push 30 buried about 2 percent and Push 100 about 14 percent. More discs squash sooner: at Push 30,
  300 lost none and 3,000 lost about 19 percent. For speed without the squash, lower Drag before raising Push.
- The walls are the frame edges. A change of frame shape starts over; a change of size does not.
- GPU cost at 1080p is at most about 4 ms, an upper bound.

## References

- Contact and stacking are done by Max's own physics objects (`jit.phys`).

## Provenance

- **Used:**
  - `jit.phys.world`, `jit.phys.multiple` and `jit.phys.body`, from Max's reference pages and the `jit.phys.multiple` help
    patch: attribute names and the matrix wiring.
  - Jump flooding, which fills the gaps between discs: from model memory, not checked.
  - That discs under drag settle to a steady speed, and that equal discs pack in rows: from model memory, not checked.
- **License and notices:** none needed; no code or constants taken.
- **Ours:** the script and the codeboxes.
- **How known:** recorded at the time (2026-12-21).
