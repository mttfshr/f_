# f_jam

**Type:** Generator with memory (three outlets): up to 3,000 discs with real contact, one optional vecfield
**Status:** Built 2026-12-21. Benches pass (`.specify/f_jam/tasks.md` T009, T012); the built module has not been looked at
live yet. Panel name: Jam.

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

## Limits

- **Count costs CPU, not GPU.** The physics runs on the CPU, so the GPU timing does not show it. At 3,000 discs the bench ran
  at about 22 ms per frame. Below 60 fps the discs move in slow motion; they do not jump to catch up.
- **Open defect: few discs are crushed by gravity.** At the default Gravity and Fill, a pile of 1,000 discs keeps about 93
  percent of its area visible, but 300 keep about 39 percent and 100 about 20 percent, whatever the Size mix. Gravity 2
  brings 300 discs back to about 82 percent. Cause not known (`.specify/f_jam/tasks.md` T021).
- **Strong pushing squashes the pack.** Contact is slightly soft. With 1,000 discs driven into a corner, Push 10 kept every
  disc visible and Push 30 buried about 3 percent under others; into a central sink, Push 30 buried none and Push 100 about
  6 percent. For speed without the squash, lower Drag before raising Push. No disc was seen to leave the frame for good.
- The walls are the frame edges. A change of frame shape starts over; a change of size does not.
- GPU cost at 1080p is at most about 4 ms, an upper bound.

## References

- Contact and stacking are done by Max's own physics objects (`jit.phys`).

## Provenance

- **Used:**
  - `jit.phys.world`, `jit.phys.multiple` and `jit.phys.body`, from Max's reference pages and the `jit.phys.multiple` help
    patch: attribute names and the matrix wiring.
  - Jump flooding, which fills the gaps between discs: from model memory, not checked.
- **License and notices:** none needed; no code or constants taken.
- **Ours:** the script and the codeboxes.
- **How known:** recorded at the time (2026-12-21).
