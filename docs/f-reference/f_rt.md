# f_rt

**Type:** Generator (optional picture inlet; look, flow vecfield and density out). **Temporal: has memory.**
**Status:** Benched (codebox bench 11/11, contract bench 2/2, 2026-12-20). Passed a live look, including the pour
strength in Image (Matt, 2026-12-20). The separate checks (ten minutes of Pour, outlet 1 into `f_vf_warp`, a wide
frame, the ends of each dial) have not been reported one by one.

_Written 2026-12-20 (Claude, offline) from `src/f_rt/`, `.specify/stable/f_rt/` and `tests/modules/rt/`. Inlets and outlets
count from 0._

---

## What it does

**Rayleigh-Taylor fingers:** a heavy fluid sits over a light one and falls through it in curling, mushroom-capped
plumes. The module runs its own flow solver (256 × 256) and density field (512 × 512). Release it once (**Drop**) or
keep it fed (**Pour**). The fluid can be a slab, a ring that grows fingers inward, or your own picture.

Overlap: `f_vf_fluid` has a flow solver but no dye or buoyancy; `f_vf_advect` carries a picture but does not push
back on the flow (`module-inventory.md`). No other module couples the two.

## Inlets and outlets

| Port | What it is |
|---|---|
| inlet 0 | Messages, and an optional picture or video |
| outlet 0 | The look: a color ramp, the picture's carried colors (Image), or gray |
| outlet 1 | The flow velocity as an `f_vecfield` (R = X, right; G = Y, down; B = 0.5) |
| outlet 2 | The density, gray |

## Controls

| Name | Message | Range | Default | What it does |
|---|---|---|---|---|
| Mode | `mode` | 0 Drop, 1 Pour | 0 | One release, or a continuous feed |
| Shape | `shape` | 0 Down, 1 Ring, 2 Image | 0 | Takes full effect at the next drop |
| Look | `look` | 0 Color, 1 Gray | 0 | What outlet 0 shows |
| Buoyancy | `buoyancy` | 0 to 1 | 0.5 | How hard the heavy fluid is pulled; 0 adds no force |
| Viscosity | `viscosity` | 0 to 1 | 0.3 | Low: thin curling fingers. High: fat, slow ones |
| Ripples | `ripples` | 5 to 24 | 9 | Ripples on the starting boundary, per frame height; read at a drop |
| Flow | `flow` | 0 to 8 | 1 | Strength of outlet 1 only |
| Thresh | `threshold` | 0 to 1 | 0 | Pour in Image: only parts at least this bright are fed in |
| Drop | `drop` | button / message | | Clears the flow and releases a new start; also happens on load |
| Bypass | toggle | | 0 | Outlet 0 black, outlet 1 the zero vector, outlet 2 black. No `bypass 1` message |

## Shapes and modes

- **Down** and **Ring:** a picture on the inlet bends the starting boundary, so fingers grow out of it.
- **Image:** the picture is the fluid. Brightness is the density, and its colors move with the flow. The picture is
  read at the moment of a drop, so press Drop after patching one. With nothing connected the frame is empty.
- **Pour** in Down and Ring: a rippled band at the top (or the outer ring) feeds new fluid and a drain at the other
  side removes it.
- **Pour** in Image: the whole picture is fed in a little each frame (0.005 of the difference), where it is at least
  Thresh bright. No band and no drain. Video stays live. A picture of one brightness settles and stops.

## Limits

- What falls off one edge comes back at the other.
- The picture is held at 512 × 512.
- Ripples 24 with Viscosity 1 nearly stalls (NumPy, 128 grid).

## Signal flow

```
seed -> dye (only while a drop is held)
dye -> adv -> fx -> fy -> spec -> iy -> ix -> vhold -> back to dye, adv   (flow loop)
dye -> dhold -> dye                                                       (density loop)
vhold, dye -> enc (render size) -> outlets 0, 1, 2
```

| Stage | Job |
|---|---|
| `seed` | The starting density and, in Image, color |
| `dye` | Carries density (R) and color (G B A) with the flow; pour and drain |
| `adv` | Self-advection and buoyancy |
| `fx` `fy` `spec` `iy` `ix` | Spectral projection and viscosity (`f_vf_fluid`'s transform) |
| `enc` | Upsample, color, vecfield encode, bypass |

## Cost

About 3.75 ms per frame at 1080p for every stage but `seed`, which runs only during a drop (2026-12-20,
`tests/logs/20261220-235035-bench.log`). Several of the small passes are upper bounds.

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
  - From memory, not checked: the Boussinesq approximation; a spectral solver on a rectangular periodic domain.
- **License and notices:** None needed for a published method; no code taken from outside this library.
- **Ours:** the codeboxes, the constants, the shapes, the picture mode.
- **How known:** recorded at the time (`.specify/stable/f_rt/spec.md`, Sources; `ideas/convection_instabilities.md`).

## Sources

- As listed under Provenance.
