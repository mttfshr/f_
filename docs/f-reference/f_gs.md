# f_gs

**Type:** Generator (optional parameter-map inlet; pattern out plus a vecfield out). **Temporal: has memory.**
**Status:** Solver and pattern outlet benched; first live look passed (Matt, 2026-12-14, "looks pass"; no notes on individual items). The map inlet with video works great, and the frame rate with 32 substeps is fine (Matt, 2026-12-14). `mix`, `scale` up to 6 have not been reported on; outlet 1 works (Matt, 2026-12-14); see `.specify/f_gs/tasks.md` for which have been benched.

_Written 2026-12-14 (Claude, offline) from `src/f_gs/`, `.specify/f_gs/` and `tests/modules/gs/`. Inlets and outlets count from 0._

---

## What it does

A **Gray-Scott reaction-diffusion** generator: two chemicals on a periodic grid,

`du/dt = lap(u)/h² + u²v − (a + b)u`, `dv/dt = 2 lap(v)/h² − u²v + a(1 − v)`

with feed `a`, kill `b` and `h` = `scale`. Gliders, mazes, worms, dividing spots and a churning regime grow from seed patches. It runs from load with nothing connected.

The grid has the frame's shape and about 230,400 texels (640 × 360 at 16:9), so texels are square at any aspect ratio and the pattern wraps at the frame edges. The outlets follow the render size.

Overlap: no other module is a two-chemical reaction-diffusion medium (`module-inventory.md`). `f_ks` and `f_cgl` are other self-sustaining pattern generators.

## Inlets and outlets

| Port | What it is |
|---|---|
| inlet 0 | Messages and the draw bang |
| inlet 1 | Parameter map (optional): R sets feed = 0.1 R, G sets kill = 0.04 + 0.06 G, per point |
| outlet 0 | The pattern: `u` times `gain`, gray |
| outlet 1 | The slope of `u` as an `f_vecfield` (R = X, right; G = Y, down; B = 0.5) |

## Controls

| Name | Range | Default | What it does |
|---|---|---|---|
| `regime` | 0 to 4 | 0 | 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed and kill are mixed |
| `scale` | 1 to 6 | 3 | Feature size: higher is finer. Below 2 the pattern also evolves much more slowly |
| `rate` | 0 to 2 | 1 | Speed; 0 holds the picture |
| `gain` | 0 to 10 | 2.4 | Brightness of outlet 0 only |
| `mix` | 0 to 100 | 100 | How far a connected map steers from the regime's feed and kill toward the map's |
| `reset` | button / message | | Reseeds; also happens on load |
| `drop` | held press | | Stamps four patches into the running field |
| `bypass` | toggle | 0 | Outlet 0 black, outlet 1 the zero vector; the solver keeps running. No `bypass 1` message |

Every control except bypass is also a message (`regime 1.5`, `mix 50`).

## Using the map

- A point where the map's R and G are both exactly 0 (or not finite), or with nothing connected, uses `regime`.
- A **grayscale** map drives feed and kill together. In a NumPy ramp at `mix` 100 (`h` 3), patterns formed only for values 0 to about 0.48; above that the field empties. Lower `mix`, or use a colored map.
- An area that has died stays empty until a new pattern spreads into it, or `drop` or `reset`.

## Regimes and scale

Feed and kill: Gliders (0.014, 0.054), Maze (0.029, 0.057), Worms (0.037, 0.06), Mitosis (0.0367, 0.0649), Chaos (0.018, 0.051).

NumPy, `h` 3, long runs: Gliders and Chaos keep moving through 500,000 time units; Maze and Worms end very nearly still; Mitosis changes slowly and fills slowly. At `scale` 6 Mitosis mostly dies out. In a very small render, low `scale` can leave too few features for Gliders to survive.

## Signal flow

```
hold -> pass -> s01 -> ... -> s32 -> hold      (feedback, once per frame)
map  -> vs_inState -> in 2 of s01..s32 ; connected flag -> src_map
s32  -> enc  (render size) -> outlet 0
s32  -> encg (render size) -> outlet 1
```

| Stage | Job |
|---|---|
| `hold` | Identity; the loop break |
| `pass` | Holds the state, or reseeds, or stamps drop patches; reseeds exact (0, 0) texels and zaps non-finite values |
| `s01`..`s32` | One forward Euler substep each, `dt` = `rate`/2 × `dtmax(h)`; `u`, `v` clamped to [0, 4] |
| `enc` | Periodic upsample of `u`, gain |
| `encg` | Central differences of `u`, upsampled, times 10, clamped to [−1, 1] |

`dtmax(h)` is 0.1 h² up to `h` 2, then 0.4, 0.9, 1.0 at 2, 3, 4 (linear between), and 1.0 above 4.

## Cost

Not resolved. The bench gives only upper bounds (2026-12-14, `tests/logs/20261214-091035-bench.log`): substeps `<=` 0.316 ms each at 640 x 360, so `<=` 10.1 ms for the 32; seed `<=` 2.3 ms; encode to 1080p `<=` 2.5 ms; the gradient stage is not measured. The 5 ms target is not measured; Matt found the frame rate fine live (2026-12-14).

## Verification

- `tests/modules/gs/test_gs.py`: NumPy mirror.
- `tests/modules/gs/bench_gs.py`: GPU against the mirror.
- `tests/modules/gs/bench_gs_module.py`: the real patcher.
- `tests/contracts/bench_modules.py`: bypass on both outlets.

## Source files

`src/f_gs/definition.py`, `src/f_gs/codebox_{pass,step,enc,encg}.gen`, `package/patchers/f_gs.maxpat`, `.specify/f_gs/{spec,plan,tasks}.md`.

## Provenance

- **Used:**
  - VisualPDE (`sim/scripts/RD/presets.js`, read 2026-12-14): the Gray-Scott equations, the default and gliders feed/kill pairs, the slider ranges, and the idea of a parameter map.
  - Dave Hoskins, "Hash without Sine" (https://www.shadertoy.com/view/4djSRW): the patch-placement hash, code taken.
  - From memory, not checked: the Maze and Mitosis pairs; John E. Pearson, "Complex Patterns in a Simple System" (1993), for where to look for the Chaos pair.
- **License and notices:** both MIT; the hash notice is in `package/licenses/hash-without-sine-MIT.txt`.
- **Ours:** the codeboxes, the time-step rule, the Chaos pair (chosen from our NumPy runs), the blending, the grid sizing.
- **How known:** recorded at the time (`.specify/f_gs/spec.md`, Sources).

## Sources

- As listed under Provenance.
