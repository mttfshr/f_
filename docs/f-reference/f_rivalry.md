# f_rivalry

**Type:** Generator with memory (two outlets) and two optional texture inlets: a grid of cells with one float32 texel each
**Status:** Built 2026-12-17. NumPy mirror 12/12 and codebox bench 10/10 (`tests/logs/20261217-222854-bench.log`): at most
2.3 ms at 1080p with 256 cells (2.3 ms at 512): the sum of four steps, seed, view and two hold copies, each measured
as an upper bound (`tests/logs/20261217-230703-bench.log`); over the library's 2 ms target. Module contract bench 2/2 (`tests/logs/20261217-224848-bench.log`). Bare module, two patched sources, the
dominance outlet, the helpfile and Rate looked at by Matt (live, 2026-12-17; the first looks were before the `n_steps` fix
below, so at one step per frame; Rate and the module were looked at again after it). Panel name: Rivalry.

_Written 2026-12-17 from `src/f_rivalry/` and `.specify/f_rivalry/`._

## What it does

Two pictures compete for every point of the frame. Where one wins it shows and the other is hidden. The winner tires
(adapts), so after a while it loses to the other, which is now rested. The result is a frame of patches that flip
between the two pictures, with waves of dominance that spread across the frame. One dial, Rivalry, runs from a plain
blend, through alternation, to one picture stuck on top.

With nothing patched it draws two built-in gratings, one tilted each way, in competition.

## Inlets

Both textures are optional. An unpatched inlet is its own built-in grating; a patched one replaces only its own.

| Inlet | What |
|---|---|
| 0 | Picture A, and the control messages |
| 1 | Picture B |

A patched picture's brightness also sets how hard it competes at that point: brighter wins more often (the drive moves
by 0.25 per unit of brightness, so a full-range picture still alternates against a plain one). A built-in picture competes at full strength.

## Outlets

| Outlet | What |
|---|---|
| out0 | The picture: B and A mixed per point by who is dominant, smoothly (Soft sets the edge) |
| out1 | Dominance map: white where A wins, black where B wins, gray in a blend |

Bypass is black on both; the competition keeps running underneath.

out1 can steer other modules: a mask, a warp amount, a blend between two other things.

## Controls

| Control | Message | What it does |
|---|---|---|
| Rivalry | `rivalry 0-1` | How hard each picture pushes the other down. 0 a steady blend, in the middle patches alternate, high one picture holds the frame (default 0.33) |
| Adapt | `adapt 0-1` | How fast the winner tires. 0 never alternates (default 0.5) |
| Coupling | `coupling 0-1` | How far a flip spreads. 0 is speckle, high gives wide patches with travelling edges (default 0.33) |
| Noise | `noise 0-1` | Random push per cell and step that starts flips; a small floor stays at 0 (default 0.2) |
| Balance | `balance -1 to 1` | Bias toward A (negative: B). Past about half, the other picture rarely shows |
| Rate | `rate 0-60` | Steps per second (default 60), at most four per frame; 0 holds, including the built-in gratings |
| Soft | `soft 0-1` | Width of the patch edge in the picture (default 0.3) |
| Cells | `cells 16-512` | Cells across the width, capped at the render width; a change restarts (default 256) |
| Reset | `reset` | Start again from small random values |

Each step is one fixed model step (from a NumPy mirror, constants chosen there); Rate only sets how many run per second.
Dial scales inside: Rivalry x 6, Adapt x 2, Coupling x 0.9, Noise x 1 with a floor of 0.02, Balance x 0.1.

**Offline measurements (the mirror, 48 x 48 cells, 2500 steps; inferred for the module, not seen as numbers in Max).**
Decisive flips per cell per 1000 steps: Rivalry 0 and 0.08 none (a blend), 0.33 about 4.6, 0.5 about 2.4, 0.83 none
(stuck). At 60 steps per second 4.6 is about one flip per cell every 3.6 s. Coupling 0 is speckle; 0.67 gives patches
whose flips cluster. Balance of 0.5 gives A about 88% of the lead.

## Things to try

- Two videos or noise textures into inlets 0 and 1: they trade places in patches.
- Rivalry about 0.5 with Coupling high: slow waves; Coupling 0: fine speckle.
- Rivalry at the top, then Balance to one side and back: which picture holds the frame.
- out1 into a mask or warp module while out0 is the picture.
- Rate 0 to freeze a moment; Reset for a new pattern.

## Limits and dead screens

- At most four steps per frame. At 60 steps per second and 60 fps that is one.
- Rivalry 0 and the top of the dial do not flip, by design.
- Two identical or black pictures still flip dominance but the output does not change.
- Cost: all four step stages render every frame (an idle stage copies the state through), so the cost is the four-step
  one whatever Rate is. Measured stage by stage (upper bounds, `tests/logs/20261217-230703-bench.log`): view 0.74 ms,
  seed 0.21, each step 0.24, each of the two hold copies 0.19; the sum is 2.3 ms at 256 cells and 2.3 ms at 512, over
  the 2 ms target. Each pass costs about 0.2 ms whatever its size, so skipping idle step stages would save about 0.24
  ms each. The sum is not a timing of the loaded module.
- `n_steps` was not sent until a `min` object was fixed to `minimum` on 2026-12-17, so the first live look was at one step
  per frame.

## References

- Binocular rivalry (mutual inhibition with slow adaptation and noise, dominance waves) is a classical subject in
  perception and neural modeling. Described from model memory, not checked; no paper, code or constants taken.

## Provenance

- **Used:**
  - The mechanism (two populations that inhibit each other, slow adaptation, neighbor coupling, noise): from model
    memory, not checked.
  - A modular cubing hash for the random draws: standard technique, from model memory, not checked.
  - The hold and step loop, the clock, the reset and the square cells follow `f_ca` and `f_sandpile` (our own code).
- **License and notices:** none needed; no code or constants taken.
- **Ours:** the codeboxes and the constants, chosen in the mirror (`tests/modules/rivalry/rivalry_mirror.py`) by the
  three behaviors above; the input-brightness drive; the built-in gratings. We have not checked whether others have
  published the same combination.
- **How known:** recorded at the time (2026-12-17).
