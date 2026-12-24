# f_rt

**Type:** Generator (optional picture inlet; look, flow vecfield and density out). **Temporal: has memory.**
**Status:** Codebox bench 14/14, 2 cost rows skipped (`tests/logs/20261221-171651-bench.log`). Matt's live looks:
the Weight module (2026-12-20); Finger with a picture, Invert and Bend (2026-12-21). Not reported: Finger without a
picture, ten minutes of Pour, outlet 1 into `f_vf_warp`, the ends of each dial. Cost at render size not measured.

_Written 2026-12-20, updated 2026-12-21 (Claude, offline) from `src/f_rt/`, `.specify/stable/f_rt/` and
`tests/modules/rt/`. Inlets and outlets count from 0._

---

## What it does

Fluid instabilities that make fingers, on the module's own flow solver (256 × 256) with the density and colors at
your render size. **Physics** picks the kind:

- **Weight** (Rayleigh-Taylor): a heavy fluid sits over a light one and falls through it in curling, mushroom-capped
  plumes.
- **Finger** (Saffman-Taylor): a thin fluid is pushed into a thick one between two close plates and breaks into
  branching, tip-splitting fingers.

The fluid can be a slab, a ring or your own picture.

Overlap: `f_vf_fluid` has a flow solver but no dye or buoyancy; `f_vf_advect` carries a picture but does not push
back on the flow (`module-inventory.md`). No other module couples the two.

## Inlets and outlets

| Port | What it is |
|---|---|
| inlet 0 | Messages, and an optional picture or video |
| outlet 0 | The look: a color ramp, the picture's carried colors (Image), or gray |
| outlet 1 | The flow velocity as an `f_vecfield` (R = X, right; G = Y, down; B = 0.5), in fractions of the frame's width and height |
| outlet 2 | The density (Weight) or the thin fluid's share (Finger), gray |

## Controls

| Name | Message | Range | Default | What it does |
|---|---|---|---|---|
| Physics | `physics` | 0 Weight, 1 Finger | 0 | Which instability. Takes full effect at the next drop |
| Mode | `mode` | 0 Drop, 1 Pour | 0 | One release, or a continuous feed. No effect in Finger |
| Shape | `shape` | 0 Down, 1 Ring, 2 Image | 0 | Takes full effect at the next drop |
| Look | `look` | 0 Color, 1 Gray | 0 | What outlet 0 shows |
| Drive | `buoyancy` | 0 to 1 | 0.5 | Weight: how hard the heavy fluid is pulled. Finger: how fast thin fluid is injected. 0 holds still |
| Viscosity | `viscosity` | 0 to 1 | 0.3 | Weight: low gives thin curling fingers, high fat slow ones. Finger: how much thicker the outer fluid is; higher branches more |
| Ripples | `ripples` | 5 to 24 | 9 | Weight: ripples on the starting boundary. Finger: grain of the plate's roughness, which steers the branching. Read at a drop |
| Flow | `flow` | 0 to 8 | 1 | Strength of outlet 1 only |
| Thresh | `threshold` | 0 to 1 | 0 | Weight, Pour in Image: only parts at least this bright (dark, with Invert) are fed in |
| Cut | `cut` | 0 to 1 | 0.35 | Finger in Image: parts darker than this are where the fluid comes from |
| Bend | `bend` | 0 to 1 | 0 | Down and Ring: how far the picture's brightness pushes the starting edge. Read at a drop |
| Invert | `invert` | 0 or 1 | 0 | Image only, live. Weight: dark is heavy. Finger: light parts are the sources |
| Drop | `drop` | button / message | | Clears the flow and releases a new start; also happens on load |
| Bypass | toggle | | 0 | Outlet 0 black, outlet 1 the zero vector, outlet 2 black. No `bypass 1` message |

## Weight

- **Down** and **Ring** ignore the picture unless **Bend** is up; then its bright parts push the starting edge out,
  by up to about a tenth of the frame height. Hard-edged pictures show as cut-outs.
- **Image:** the picture is the fluid. Brightness is the density (darkness with **Invert**), and its colors move with
  the flow. The picture is read at the moment of a drop, so press Drop after patching one. With nothing connected
  the frame is empty.
- **Pour** in Down and Ring: a rippled band at the top (or the outer ring) feeds new fluid and a drain at the other
  side removes it.
- **Pour** in Image: the whole picture is fed in a little each frame (0.005 of the difference), where it passes
  Thresh. No band and no drain. Video stays live. A picture of one brightness settles and stops.
- **Invert** switches live: the fluid has momentum, so it slows and turns around over a moment.

## Finger

- **Down** and **Ring** (no difference): a small round source in the middle grows branching fingers, in the color ramp.
- **Image:** there is no central source. The parts of the picture darker than **Cut** are the sources, read from the
  picture as it is now, so video moves them. The same amount is drawn out through the other parts, the brightest
  most, so the flow runs toward the light. The fingers carry the color of the area they came from.
- **Invert** swaps it: light parts are the sources and the flow runs toward the dark.
- It injects until the next **Drop**. A frame that is all source (all black, or nothing connected) does not flow.

## Limits

- What falls off one edge comes back at the other. In Finger with a picture this also means light at one edge pulls
  from just past the opposite edge; the direction is clear when the light is nearer one way round.
- Blocks in a compressed source (8 × 8 pixels) can be stretched into long stair steps. Blur the source slightly or
  use a cleaner one (Matt, live, 2026-12-21: gone with a generated source).
- Ripples 24 with Viscosity 1 nearly stalls Weight (NumPy, 128 grid).

## Signal flow

```
seed -> dye (only while a drop is held)
dye -> adv -> fx -> fy -> spec -> iy -> ix -> vhold -> back to dye, adv   (flow loop)
dye -> dhold -> dye                                                       (density loop)
vhold, dye -> enc -> outlets 0, 1, 2
```

| Stage | Size | Job |
|---|---|---|
| `seed` | render | The starting density and, in Image, color |
| `dye` `dhold` | render | Carries density (R) and color (G B A) with the flow; pour, drain, sources; keeps last frame |
| `adv` | 256 | Weight: self-advection and buoyancy. Finger: the rotation of the flow from the thickness edges, and the sources |
| `fx` `fy` `spec` `iy` `ix` | 256 | Spectral solve (`f_vf_fluid`'s transform): projection and viscosity, or in Finger the flow from its rotation and sources |
| `enc` | render | Color, vecfield encode, bypass |

## Cost

**Not measured at the current size.** With the density grid at 512 × 512 (before 2026-12-21) Weight took about 4.1 ms
per frame at 1080p and Finger about 4.2, several passes being upper bounds (`tests/logs/20261221-095917-bench.log`).
The density stages now cover about 8 times as many cells at 1080p, so expect more than the 5 ms target.

## Verification

- `tests/modules/rt/test_rt.py`: NumPy mirror.
- `tests/modules/rt/bench_rt.py`: GPU against the mirror, and cost.
- `tests/contracts/bench_modules.py`: outlets and bypass on the real patcher.

## Source files

`src/f_rt/definition.py`, `src/f_rt/codebox_*.gen`, `package/patchers/f_rt.maxpat`, `.specify/stable/f_rt/{spec,plan,tasks}.md`.

## Provenance

- **Used:**
  - Jos Stam, "A Simple Fluid Solver based on the FFT" (2001): the method of the flow solver, through `f_vf_fluid`.
  - Rayleigh–Taylor instability (Wikipedia contributors), https://en.wikipedia.org/wiki/Rayleigh%E2%80%93Taylor_instability:
    the idea and the formula, through a summary (2026-12-20).
  - Saffman and Taylor (1958), Proc. R. Soc. A 245: the instability behind Finger. From memory, not reread.
  - Tan and Homsy (1988), Physics of Fluids 31: miscible fingering written as vorticity with log viscosity. From
    memory, not reread.
  - From memory, not checked: the Boussinesq approximation; a spectral solver on a rectangular periodic domain.
- **License and notices:** None needed for a published method; no code taken from outside this library.
- **Ours:** the codeboxes, the constants, the shapes, the picture modes, the dark areas as sources.
- **How known:** recorded at the time (`.specify/stable/f_rt/spec.md`, Sources; `ideas/convection_instabilities.md`).

## Sources

- As listed under Provenance.
