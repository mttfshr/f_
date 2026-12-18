# f_fn

**Type:** Generator with memory (two outlets) and one optional texture inlet: an excitable medium on a periodic grid of float32 texels, two numbers each (u, v)
**Status:** Built 2026-12-17 to 2026-12-18. NumPy mirror and tests 14/14 (`tests/logs/20261218-*-offline.log`, last full run before this doc), codebox bench 7/7 (`tests/logs/20261218-090550-bench.log`), module contract bench 2/2 (same day, git `0337d70e`). Looked at by Matt live, 2026-12-18 ("looks great", after the Curl grid change and Trigger; which clip was not recorded). Panel name: FitzHugh-Nagumo. Renamed from `f_excitable` to `f_fn` on 2026-12-18 (Matt); the idea notes and spike under `ideas/` keep the old name, and `tests/logs/` entries before the rename use it.

_Written 2026-12-18 from `src/f_fn/`, `.specify/stable/f_fn/` and `ideas/f_excitable_spike.md`._

## What it does

A medium that rests until it is kicked. A kick above a threshold launches a wave that travels outward, leaves a refractory tail behind it (the medium cannot fire again there for a while), meets other waves and annihilates with them. Patch a picture on inlet 1 and its change from frame to frame (or its brightness) is the kick: a moving object leaves a wake of rings, a flash launches a ring, a static picture does nothing. With nothing patched, Auto life starts a field of spirals that keeps turning.

The model is FitzHugh-Nagumo, forward Euler, eight substeps a frame: `du/dt = u - u^3/3 - v + laplacian(u)`, `dv/dt = eps (u + a - 0.8 v)`. Two things set it apart from the other pattern modules:

- **A true rest state and a threshold.** Two rings that meet annihilate and the field returns to rest. `f_cgl` and `f_wc` sustain themselves by their own oscillation; this does not.
- **The picture drives it.** The wave pattern answers what you patch in, instead of being a generator you can only tune.

## Inlets

| Inlet | What |
|---|---|
| 0 | Control messages and the draw bang (no texture) |
| 1 | Stimulus picture (optional): its change or brightness kicks the medium. Unpatched reads as black |

The stimulus is read with one bilinear sample at the solver grid, so a picture much larger than the grid is read nearly nearest and thin features can alias.

## Outlets

| Outlet | What |
|---|---|
| out0 | The wave picture. Phase look: the (u, v) state as hue, rest black. Gray look: u as gray. A = 1 |
| out1 | The recovery variable v, as gray (A = 1) |

Bypass is black with A = 1 on both outlets; the solver keeps running underneath.

## Controls

| Control | Message | What it does |
|---|---|---|
| Stimulus | `mode 0-2` | Difference (default): what changes from frame to frame kicks it. Level: brightness above Floor kicks every frame. Trigger: brightness kicks once, on the frame it first rises above Floor |
| Life | `life 0-3` | Auto (default): spirals when no stimulus is patched, else Reactive. Reactive: rests when nothing moves. Seeded: always starts spirals. Noise: slow random kicks |
| Look | `look 0-1` | Gray: u as gray. Phase (default): hue by where each point is in the wave cycle, rest black |
| Pattern | `pattern 0-2` | What a reset starts from in Seeded or Auto: Spirals (default), Rings (burst from a point), Waves (straight fronts) |
| Excite | `excitability 0-1` | How easily a kick starts a wave (default 0.8). High sits near the edge of oscillating; low lets spirals die out |
| Recover | `recovery 0.01-0.1` | How fast it recovers after a wave (default 0.08). Low gives long tails and slow, wide spirals |
| Curl | `curl 0-1` | How tight the pattern is on screen (default 0.75). Sets the grid, 320 to 800 cells across; the speed does not change. A change restarts the picture |
| Rate | `rate 0-1` | Speed (default 1). 0 holds the picture. 1 is the fastest stable step |
| Gain | `gain 0-10` | How hard the stimulus kicks (default 3) |
| Floor | `floor 0-0.5` | Changes or brightness below this are ignored (default 0.02) |
| Noise | `noise 0-0.05` | Random kicks per 4 x 4 block per frame, in Noise life only (default 0.002) |
| Hue | `hue 0-360` | Turns the palette around the color wheel, in degrees (Phase look) |
| Cores | `cores 1-6` | Spiral or ring cores across the frame; neighbors turn opposite ways. Takes effect at the next reset |
| Reset | `reset` | Start again from a new seed (also sent at load) |

Fixed inside: eps range 0.01 to 0.1 (period 133 time units at 0.01, 39 at 0.08, measured in the spike), `a = 0.7 - 0.25 x Excite` (0.45 is the edge of oscillating, 0.7 lets spirals die), `b = 0.8`, step `dt = 0.2 x Rate`, eight substeps a frame, u clamped to -2.5 to 1.8 and v to -1.5 to 1.5. A spiral turns about 48 texels per arm whatever the grid.

## Things to try

- A clip with moving subjects into inlet 1, Stimulus Difference, Life Reactive: motion leaves rings.
- A bright shape appearing and disappearing, Stimulus Trigger: each appearance fires once.
- Nothing patched, Life Auto: spirals; Curl to either end, Recover low for wide slow ones.
- Pattern Rings with Cores 3: three bursts that annihilate where they meet; Pattern Waves: straight fronts that keep circling.
- out1 into a mask or warp: v is smooth and lags the waves, which gives a different shape than out0.
- Rate 0 to freeze a moment; Reset for a new pattern.

## Limits and dead screens

- A still picture kicks nothing in Difference or Trigger: the field is quiet. That is by design.
- Level keeps kicking every frame while a bright area stays up, so it floods easily: raise Floor or lower Gain.
- Noise life flickers: in the mirror the excited share ran 4% to 28%, mean 28% (not tuned).
- Rings annihilate across the periodic edge and the field returns to rest (0% excited by frame 250 in the mirror); Spirals and Waves keep going (Waves 21% at frame 250).
- Excite at 0 (a = 0.7) is excitable but a spiral there dies out (spike, FHN a = 0.7); Recover below 0.01 gave no sustained spiral (0.005, spike). The dial ranges stop at the edges the spike found, but Recover at 0.01 with Excite low was not run, so those corners may lose the spirals.
- Changing Curl, or any grid-size change, restarts the picture.
- Bench and mirror agree to about 5e-7 for the solver; the seeded pattern and the Phase look carry atan2 and cos, so they agree to about 1e-5 and the whole-frame check is by cell counts, not a single maximum.
- Cost: sum of stages measured as upper bounds, at the 640 x 360 grid, 3.0 ms for eight steps, pass, stim and enc (`tests/logs/20261218-090550-bench.log`); step 0.28 ms, pass 0.26, stim 0.21, each encoder to 1080p about 0.74. At 800 cells across the grid is about 1.56 times the texels, so about 1.5 times the cost (inferred, not benched). Simulated at 1080p the chain would be about 8.1 ms, over the 5 ms heavy target, so the grid stays small and is upsampled. Never GPU bound at 640 x 360.

## Compared with `vs_chemical_osc`

`vs_chemical_osc` is a feedback loop (blend with the last frame, hue and saturation shift, two blurs, rotate and zoom, a luma key, sine color banding); it has no reaction terms, no recovery variable and no diffusion step (read from the patcher 2026-12-18, `docs/vsynth-reference/module-inventory.md`). The pictures overlap when spirals are unforced. This module differs by its rest state and threshold, its refractory tail and annihilation, and a wave speed set by the medium, not by a rotate-and-zoom setting.

## References

- FitzHugh-Nagumo model of an excitable medium (FitzHugh 1961, Nagumo and others 1962): from model memory, not checked. Barkley's variant was tried in the spike and set aside (its small epsilon is stiff).

## Provenance

- **Used:**
  - The FitzHugh-Nagumo equations and the broken-wave and phase-field spiral seeds: standard technique, from model memory, not checked.
  - The stepper layout, the hold and step loop, and the grid-sizing boxes follow `f_gs` and `f_rivalry` (our own code); the random kicks use the `f_ca` hash.
  - The seed's wave path (13 points from a 0D run of our own integration) is ours.
- **License and notices:** none needed; no code or constants taken. The VisualPDE preset constants were looked at in the spike and not used (the preset is oscillatory, an inference from our own calculation).
- **Ours:** the codeboxes, the stimulus stages (Difference, Level, Trigger), the Phase look (hue from the angle of (u, v) about the rest state), the Curl grid mapping, and the constants chosen in the mirror (`tests/modules/fn/fn_mirror.py`) and the spike (`ideas/f_excitable_spike.md`). We have not checked whether others have published the same combination.
- **How known:** recorded at the time (2026-12-17 to 2026-12-18).
