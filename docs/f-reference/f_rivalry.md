# f_rivalry

**Type:** Generator with memory (two outlets) and two optional texture inlets: a grid of cells with one float32 texel each, and two optional modes beyond the plain pixel mix, Seamless and Frequency, both on a fixed 256 x 256 grid
**Status:** Built 2026-12-17. NumPy mirror 12/12 and codebox bench 10/10 (`tests/logs/20261217-222854-bench.log`): at most
1.6 ms at 1080p with 256 cells at one step per frame, 2.3 ms at four (sums of stages each measured as an upper bound,
`tests/logs/20261217-231009-bench.log`). Module contract bench 2/2 (`tests/logs/20261217-224848-bench.log`). Bare module, two patched sources, the
dominance outlet, the helpfile and Rate looked at by Matt (live, 2026-12-17; the first looks were before the `n_steps` fix
below, so at one step per frame; Rate and the module were looked at again after it). Panel name: Rivalry.

**Seamless mode** (added 2026-12-18; spec, plan and tasks `.specify/stable/f_gradmix/`): benches 8/8 and 10/10 (`tests/logs/20261218-164921-bench.log`); the extra stages cost 4.45 ms at 1080p, a sum of stages each measured one by one with upper bounds in it (`bench_gradmix.py`, same log). Looked at by Matt, live, 2026-12-18: "looks much better" with Seamless on; the panel layout, Luminance, Mix, the global shift and flicker are not yet looked at.

**Frequency mode** (added 2026-12-18; spec, plan and tasks `.specify/stable/f_rivalry/{spec,plan,tasks}_freq.md`): the competing cells are Fourier bins, not pixels. Stage benches (`bench_freq.py`, first run 4/6, `tests/logs/20261218-174336-bench.log`): every stage matches its NumPy mirror (at most 7.7e-7); the whole-chain comparison failed at 0.245 because the crossed phase amplifies float32 noise (reproduced offline, see "Limits"); the test was revised and not rerun. Cost of the extra, at 1080p: **6.3 ms, over the 5 ms line, accepted by Matt and logged in `P-cost-over`** (`tasks_freq.md` T005). Module contract bench 2/2 (`tests/logs/20261218-175228-bench.log`; it does not exercise the Mode menu). Looked at by Matt, live, 2026-12-18: it moves, switching modes leaves no stuck frame, and he is going with the look for now ("I don't know tbh"); a provisional acceptance, not a verdict.

_Written 2026-12-17 from `src/f_rivalry/` and `.specify/stable/f_rivalry/`; Seamless and Frequency sections added 2026-12-18._

## What it does

Two pictures compete for every point of the frame. Where one wins it shows and the other is hidden. The winner tires
(adapts), so after a while it loses to the other, which is now rested. The result is a frame of patches that flip
between the two pictures, with waves of dominance that spread across the frame. One dial, Rivalry, runs from a plain
blend, through alternation, to one picture stuck on top.

With nothing patched it draws two built-in gratings, one tilted each way, in competition.

**Seamless** (a mode, off by default). The plain picture is a per-point mix of A and B, so a patch edge is a hard step wherever the two pictures differ. With Seamless on the picture is rebuilt from the mixed gradients, w grad A + (1 - w) grad B (w is the weight the mix uses), by a Poisson solve: each patch keeps its own picture's structure and the brightness and color step across the edge is spread out over the frame. It is a gradient-domain composite, a different operation from the pixel blend modes in `f_blend`. The solve is done on a fixed 256 x 256 grid (box-averaged difference of the pictures, rivalry's own weight sampled at the grid centers, a direct-sum DFT, a divide by the Laplacian's symbol per bin, the inverse), and the soft correction is magnified and added to the plain picture at full resolution, so sharp detail comes from the plain picture and only the smooth correction is soft. The effect is global: one patch changing moves every pixel a little (the mean of each channel stays the plain picture's). In the mirror the 256 route recovers about 82 to 96% of the full-size correction on synthetic pictures with smooth weights, less with sharper ones (offline, `tests/modules/gradmix/test_gradmix.py`).

**Frequency** (a mode, Mode menu). Pixels competes per point; Frequency lets the Fourier bins of the two pictures compete instead. Each bin has its own dominance state (the module's one state texture, 256 x 256, read as a spectrum with the zero frequency at the center); where A leads a bin the picture takes A's magnitude with B's phase there, and the reverse where B leads, so the picture is never a pixel selection: the structure of one picture is carried by the other's detail, and the arrangement slowly changes as bins flip. Rivalry, Adapt, Coupling, Noise, Balance and Rate act on the bins as they act on cells in Pixels, with every bin driven equally (the picture's brightness is ignored; the competition alone decides). The pictures are reduced to 128 across and mirrored to a square before the transform, so the picture is soft (128 across) and has no edge crossing; a faint seam and a dark dot at the center are the mirror. Per channel only; the spread is not normalized (see Limits). Cells and Color have no effect in this mode. out1 is the dominance map of the raw state at the render size (Soft sets its edge), a picture of the competition over frequency with the zero frequency at the center, not a picture of the scene; the picture itself uses a smoothed, symmetrized weight (widened by a fixed 0.8, Gaussian of 3 bins), so out1 approximates it. Mix 0 gives the plain 50/50 mix, 100 the full effect. Spec decisions: D1 and D2, `.specify/stable/f_rivalry/spec_freq.md`.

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
| out0 | The picture: B and A mixed per point by who is dominant, smoothly (Soft sets the edge); with Seamless on, rebuilt from the mixed gradients; with Frequency on, the crossed-bin hybrid |
| out1 | Dominance map: white where A wins, black where B wins, gray in a blend. In Frequency mode it maps the competition over frequency (zero frequency at the center), not the scene |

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
| Cells | `cells 16-512` | Cells across the width, capped at the render width; a change restarts (default 256). Ignored in Frequency |
| Mode | `mode 0/1/2` | Pixels (0, default), Seamless (1: rebuild the picture from the mixed gradients, no hard patch edges, a solve each frame) or Frequency (2: the bins compete). A change restarts the state. The earlier `seamless 0/1` message is gone |
| Color | `color 0/1` | Seamless only (Frequency is always per channel). Per channel (0, default): each color channel rebuilt on its own. Luminance (1): only brightness rebuilt, the hue stays the plain mix's |
| Mix | `mix 0-100` | Seamless and Frequency. 0 is the plain picture (the 50/50 mix in Frequency), 100 (default) the full effect |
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
- Mode Frequency with two pictures that differ in structure (rings and noise, or a pattern and a photograph): watch the structure of one carry the detail of the other; out1 shows which picture leads where in frequency. Rivalry 0 gives a steady 50/50 crossed picture; Rate 0 holds it.
- Seamless on, with Mix from 0 up to 100: watch the patch edges lose their hard step. Luminance for a gentler change.

## Limits and dead screens

- At most four steps per frame. At 60 steps per second and 60 fps that is one.
- Rivalry 0 and the top of the dial do not flip, by design.
- Two identical or black pictures still flip dominance but the output does not change.
- Cost: a step stage renders only when it has work (a frame's step count is at most four), so the cost grows with the
  steps per frame. Sum of the stages measured one by one (upper bounds, `tests/logs/20261217-231009-bench.log`), at 256
  cells: one step per frame 1.6 ms, two 1.8 ms, four 2.3 ms; at 512 cells 1.8, 2.1 and 2.6 ms. View 0.74 ms, seed 0.21,
  each step 0.24, each of the two hold copies 0.19. At the default Rate of 60 and 60 fps that is one step per frame.
  The sum is not a timing of the loaded module.
- Seamless costs, at 1080p (a sum of the stages measured one by one, upper bounds inside, `tests/logs/20261218-164921-bench.log`): grid weight at most 0.24 ms, picture difference 0.82, right-hand side at most 0.28, four transform stages about 0.5 each, the divide at most 0.24, the final stage at most 0.79: **4.45 ms**, on top of the rivalry chain above, and not a timing of the loaded module. None of it runs while Seamless is off.
- Seamless uses wrapped edges (the picture is treated as periodic); an Edge Mirror option is not built. The solve is soft at 256: the correction does not follow detail finer than the grid.
- The final stage is 8-bit (char), as the view was; the bench ran it as float32.
- Frequency costs, at 1080p (the stages measured one by one, `tests/logs/20261218-174336-bench.log`): the two picture stages 1.38 and 1.32 ms, the weight stages at most 0.28 and 0.21, the per-bin stage at most 0.22, six transform stages about 0.5 each: **about 6.3 ms** on top of the rivalry chain, over the 5 ms line (accepted, `P-cost-over`). The sum is not a timing of the loaded module.
- Frequency: the result is soft (128 across); the render should be at least 256 wide (inferred, not tested); Cells and Color do nothing; the spread of the result is not normalized (a pix stage cannot take a global mean or deviation; the mirror without it shows a mean distance from the A to B line of 0.168 and 0.092 on its two test pairs against 0.170 and 0.111 with it). The crossed phase normalizes a sum of two unit phases, so float32 noise in a bin is amplified where one picture's bin is below the noise or the two phases nearly cancel: offline, noise of 1e-6 of the largest bin gave 14% rms of the result's spread, so the GPU picture is a different realization from a float64 one, noise-like and not systematic (inferred from a numpy probe, not seen on the GPU).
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

### Seamless (2026-12-18)

- **Used:** the gradient-domain idea (a composite whose gradient is the mixed gradient, found by a Poisson solve) is a standard image-editing technique (Perez, Gangnet and Blake, 2003, as recalled; **from model memory, not opened**); the per-bin divide by the discrete Laplacian's symbol is the standard Fourier solver, also from model memory. The correction identity (the rebuilt picture is the plain mix plus a correction that solves a Poisson equation whose source is the divergence of the one-cell-ahead difference times the weight's gradient) was worked out in `ideas/rivalry_gradmix_check.py` and tested exactly at full size (`tests/modules/gradmix/test_gradmix.py`). The transform stages are our own, copied from `f_phasemag`, `f_convolve` and `f_vf_fluid` (ADR-1).
- **License and notices:** none; no code or constants taken.
- **Ours:** the grid weight, the 256 soft route, the packing of R, G, B and luma into two complex fields, the stages and the controls.

### Frequency (2026-12-18)

- **Used:** crossing the magnitude of one picture's spectrum with the phase of the other is the classical phase and magnitude swap (also `f_phasemag` here); separating two real signals packed in one complex transform by Hermitian symmetry, mirror padding against edge crossing, and Gaussian smoothing are standard remedies, **from model memory, not checked**. The weight per bin comes from the competition model above run on bins instead of cells.
- **License and notices:** none; no code or constants taken.
- **Ours:** the equal-drive competition over frequency, the shared weight across channels, the crossed mix with eps guards (the guard values follow `f_phasemag`, our own), the stage chain and the controls. The tamed recipe came from NumPy spikes: `ideas/rivalry_beyond_the_mask.md`, `ideas/rivalry_freq_tame_spike.py`.
