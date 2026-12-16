# f_pendulum_field

**Type:** Generator (optional torque-picture inlet and angles-picture inlet; a picture outlet and a state outlet). **Temporal: has memory.**
**Status:** Benched (codebox 9/9, module 2/2, contract 2/2, `tests/logs/20261215-200739-bench.log`, Claude via Max with Matt's go). Looked at live by Matt on 2026-12-15: the first look ("it works great so far", per `.specify/stable/f_pendulum_field/plan.md`; the per-item checks T024, T033 and T042 are not ticked in `tasks.md`) and the look at damp, kick, push and the 226-wide panel (T083, all yes). The README row stays `⚠ Unverified.` The helpfile look passed (Matt, live, 2026-12-16, "helpfile looks good"). Cost: live 59 to 60 fps (Matt, 2026-12-16); 5 ms not measured (see Cost).

_Written 2026-12-15 (Claude, offline) from `src/f_pendulum_field/`, `package/patchers/f_pendulum_field.maxpat`, `.specify/stable/f_pendulum_field/` and `tests/modules/pendulum_field/`. Inlets and outlets count from 0._

---

## What it does

A grid of **double pendulums**, one per texel (equal masses and lengths, g = l = m = 1, so time is in units of √(l/g)). Each texel holds the two angles and two angular speeds, `R = θ1, G = θ2, B = ω1, A = ω2`. The module opens as a smooth color gradient (every texel released from rest at a different pair of angles) and, over seconds, breaks up into chaos as neighbors that started almost alike drift apart. It runs from load with nothing connected, and `reset` brings back exactly the same opening.

Equations (hand-derived by Claude, 2026-12-15; the mass-matrix form, not a copied source), with δ = θ1 − θ2:

- T = ω1² + ½ω2² + ω1ω2 cos δ, V = −2 cos θ1 − cos θ2, E = T + V.
- 2 a1 + cos δ a2 = −ω2² sin δ − 2 sin θ1 + Q1, cos δ a1 + a2 = ω1² sin δ − sin θ2 + Q2; the determinant 2 − cos² δ is at least 1.

Each frame a chain of 16 `jit.gl.pix` stages advances every pendulum by a whole number of fixed-size RK4 steps (`DT` = 0.02). The state after N steps does not depend on how the steps are grouped into frames.

The grid has the frame's shape and about 230,400 texels (640 × 360 at 16:9) and wraps at the frame edges. The outlet follows the render size; each texel's **color** (not its angle) is blended from the four nearest texels, so the grain reads soft.

Overlap: no other module simulates a lattice of chaotic mechanical oscillators. `f_cgl`, `f_ks`, `f_gs` and `f_nematic` are other self-sustaining pattern generators (PDE-based, not per-pixel ODEs). `module-inventory.md` has the rows.

## Inlets and outlets

| Port | What it is |
|---|---|
| inlet 0 | Messages and the draw bang |
| inlet 1 | Torque picture (optional): R and G push the two arms, mid-gray is no push; used only while `push` is above 0 |
| inlet 2 | Angles picture (optional, added 2026-12-16, US4): at reseed R sets θ1 and G sets θ2 as `π·spread·(2c − 1)`, in place of the gradient, while a picture is connected (the connected flag from `vs_inState`; nothing connected gives the gradient). Read only at reseed and heal: connecting it later changes nothing until `reset` |
| outlet 0 | The picture: the chosen view, times `gain` where it applies |
| outlet 1 | The state as a modulation texture, not a vecfield (added 2026-12-16, US5): R, G = wrapped θ1, θ2 over 2π plus ½; B, A = ½ + ½ tanh(ω/4) for the two speeds, so 0.5 on every channel is angle 0 and no motion. At the render size, four-tap blend, angles blended by shortest difference so the ±π seam stays clean. Bypassed: 0.5 on every channel (alpha is data here, not 1) |

## Controls

| Name | Range | Default | What it does |
|---|---|---|---|
| `view` | menu | Angle | Angle, Speed or Flip time. Changing it does not reset the state |
| `speed` | 0 to 960 | 50 | Steps per second. 0 holds the picture exactly. At `DT` 0.02 and 50, one second is one model time unit |
| `spread` | 0.01 to 1 | 1 | Width of the opening gradient around the hanging position. Read at reseed: a change takes effect at the next `reset` |
| `coupling` (Couple) | 0 to 20 | 0 | Sine springs to the four neighbors on both arms. 0 leaves every cell independent |
| `sync` | 0 to 4 | 0 | A velocity-difference term to the four neighbors. This is the dial that pulls the frame together |
| `damp` | 0 to 5 | 0 | `ω *= 1 − damp·DT` at every step. Energy drains and the cells settle toward hanging |
| `gain` | 0 to 10 | 1 | Brightness of the view (numbox) |
| `push` | 0 to 10 | 0 | How hard a connected torque picture pushes the arms (numbox) |
| `reset` | button / message | | Reseeds; also happens on load. Zeroes the step total, so flip times restart |
| `bypass` | toggle | 0 | Outlet black, alpha 1; the solver keeps running underneath. No `bypass 1` message |

Every control except `bypass` is also a message: `view speed spread coupling sync damp gain push reset` (the `route` in the built patcher).

**Removed 2026-12-16 (Matt: "I think we can remove kick and hit"):** the `kick` button and its `kick_amt` (Hit) numbox, which hit four patches of the running field with a burst of speed. Mentions of kick (the button) in the measured and observed lists below are history: they were benched and looked at before removal. The coupling "kick" inside the step stage is a different thing and stays.

## Views

- **Angle:** hue from θ1 (a cosine palette, no `atan2`), brightness from θ2 (0.6 + 0.4 cos θ2).
- **Speed:** gray from |ω1| + |ω2|, `(s/(1+s))^0.7` with `s = gain (|ω1|+|ω2|)/4`.
- **Flip time:** black until the second arm first passes the inverted position (|θ2| > π at a frame end), then a ramp by `log(1+t)/log(1+60)`, earlier flips brighter. A flip and return inside one frame (at most 16 steps) is not seen.

The view colors are first guesses; Matt's look found them acceptable (T083 covered the panel and the new controls; the color choices are not separately recorded).

## Behavior notes

- **Speed and frame rate.** At most 16 steps run per frame, so the dial tops out at 16 × frame rate (960 only at 60 fps). Below that the module runs slower than the dial says.
- **Coupling.** `coupling` (springs) alone never synchronizes the lattice: it is Hamiltonian, so it has no dissipation. In the NumPy mirror at spread 0.5, k = 20 gave a neighbor mismatch of 0.98 against 0.66 uncoupled (`tests/logs/20261215-193056-offline.log`). `sync` is what converges the frame; with sync 5 and spread 0.5 the mismatch fell to 0.0007 (k 20) and 0.0034 (k 0) in the mirror. The synchronized state is calm (|ω| ≤ 0.4), because the lattice collapses toward a mean angle, not to a synchronized chaotic pendulum (observed, mechanism inferred).
- **Spread 1 and winding.** At spread 1 the opening winds once around each angle circle; the mirror's sync result there was weaker (mismatch 0.149 at k 20, 0.030 at k 0, against 1.31 uncoupled) and the winding is not the only obstacle. What it looks like live at spread 1 is owed (`tasks.md` T042).
- **`damp`, `sync` and `push` are not energy-conserving.** The energy criterion below holds at `damp` 0, `sync` 0 and `push` 0 only.
- **Push.** The torque is applied as one lump per frame (`n_steps · DT · M⁻¹Q`), not inside each RK4 step, so it scales with the step count. Gray, nothing connected, or `push` 0 means no push. A reset still gives the gradient seed; the picture sets no angles.
- **Angles picture.** Mid-gray is the hanging position; a picture equal to the gradient reproduces the gradient seed (mirror test). The picture is sampled bilinearly at the grid size, so a video of another size is resampled. A reset with the picture connected is as reproducible as the picture is. The picture is read only at reseed, so the connected flag's lag (about 180 ms at load and disconnect) cannot damage a running field; a picture connected at load may miss the load reseed, press `reset`. An unbound `jit.gl.pix` inlet reads as opaque black, not zero, so the flag is the only way to tell connected from not.
- **Resize.** A size change reallocates the textures; the all-zero state heals to the seed, so a resize restarts the pattern. Not tested live.
- **Chaos limits what can be checked.** float32 and float64 differ by 1.5e-6 (p99) after 50 steps and 7e-2 after 800 in the energetic region, so GPU and mirror agree for the first K = 100 steps (tolerance 1e-4) and by statistics after that, never frame by frame (measured, T008).

## Signal flow

```
hold -> pass -> s01 -> ... -> s16 -> wr -> hold          (state loop, once per frame)
s16 + holdA -> fa -> holdA                                (flip-time loop)
wr + fa -> enc (render size) -> outlet 0
inlet 1 -> vs_inState -> pass (in 2) ; connected flag -> src_torque
inlet 2 -> vs_inState -> pass (in 3) ; connected flag -> src_img
wr -> encs (render size) -> outlet 1
```

| Stage | Job |
|---|---|
| `hold` | Identity; the loop break |
| `pass` | Holds the state, or writes the closed-form seed (reseed, exact all-zero texel, non-finite value) or, with an angles picture connected, the picture's seed; adds the torque lump |
| `s01`..`s16` | Stage i runs one step only if `i < n_steps`, else passes through: coupling kick (when `coupling + sync > 0`), `damp`, then one RK4 step; ω clamped to ±60 as a guard |
| `wr` | Wraps θ1 and θ2 to (−π, π] once per frame |
| `fa` | First-flip time per texel, from `t_now`; `reseed` clears it |
| `holdA` | Identity for the aux loop |
| `enc` | Render-size stage: view color per tap, four-tap periodic blend, `gain`, `bypass_gate` |
| `encs` | Render-size stage for outlet 1: the state encoding above, `bypass_gate` |

The step count comes from an accumulator of raw boxes in the patcher: `r draw`, `cpuclock`, `acc += speed × Δt` (Δt clamped to 100 ms), `n = min(floor(acc), 16)`, the excess over 16 dropped.

## Measured, and inferred

**Measured offline (Claude, NumPy mirror, `tests/modules/pendulum_field/`; Matt's go for the slow runs):**

- The mirror's equations agree with the textbook closed form to 4e-15, with a finite-difference Euler-Lagrange evaluation to 1e-6 to 2e-6, and with the small-angle normal modes (squared frequencies 2 ∓ √2) to 5e-12; RK4's error ratio on halving `DT` is 17.9 (order 4); float64 energy at tiny `DT` holds to 8e-12 (`tests/logs/20261215-193056-offline.log`). Mutation checks (a sign in `r1`, a wrong neighbor, the flip reading θ1) each made tests fail, then were restored.
- Energy drift (NF-003), 4096 starts, 57,600 steps, coupling 0, float32, |ΔE|/6 median / p99 / max: 2.1e-6 / 1.4e-5 / 2.4e-5 (`DT` 0.005), 2.2e-6 / 1.5e-5 / 2.3e-5 (0.01), 3.4e-5 / 3.7e-4 / 4.8e-4 (0.02). All pass the thresholds (median 1e-4, p99 1e-3, none above 1e-2); `DT` = 0.02, the largest. The flip-time KS distance across `DT`/2 and float32/float64 is at most 0.001 (`tests/logs/20261215-193400-offline.log`). Fraction flipped by 60 time units: 0.619.
- Tests: mirror 18/18 (`tests/logs/20261215-200203-offline.log`) with `damp` and torque checked against independent forms (a linear solve, an explicit cone loop).

**Measured on the GPU (Claude, Max bench, Matt's go):** all five codeboxes compile; one step against the mirror 2.4e-7 to 7.2e-7; K = 100 steps 3.2e-6; 300-step statistics equal to four digits (`tests/logs/20261215-194106-bench.log`). Damp, torque and kick match the mirror (kick max error 9.5e-7), module bench 2/2, contract bench 2/2 including the bypass row (`tests/logs/20261215-200739-bench.log`). The statistics test is weak: mean energy is about 0 by symmetry, so it mostly checks conservation.

**Phases 5 and 6 (written 2026-12-16, Claude):** mirror tests `test_US4_angles_picture_seed` and `test_US5_state_encode` pass (mirror 20/20: the picture seed against the gradient seed and closed-form corners; the state encode against an explicit four-tap loop, the grid-size decode, the ±π seam, bypass). **Benched 2026-12-16 (Claude, Max bench, Matt's go; `tests/logs/20261215-204302-bench.log` codebox 11/11 and contract 2/2 incl. the outlet-1 bypass row; module bench 4/4 in `tests/logs/20261215-204131-bench.log`):** the picture seed matches the mirror (2.4e-7), nothing connected gives the gradient, a connected picture changes nothing in a running state; the state encode matches the mirror at three sizes (at most 3.9e-6) and bypasses to 0.5; the module's outlet 1 varies across the frame and over time and a noise picture on inlet 2 changes the opening. **Found on the way (twice):** (1) the module bench feeds a neutral gray into every inlet it is not given, so inlet 2 looked connected; the module bench now uses `caustic_runner.run`, which leaves inlets open. (2) Matt reported 2026-12-16 that Flip time looked black: a first fix that treated alpha above 0 as connected failed because an unbound inlet reads as opaque black, which seeded every texel at −π (the unstable equilibrium), so nothing ever flipped; the flag design is back, and the module bench now checks the Flip time view lights 64% of pixels after about 3 s at speed 960 (mirror: 62% flipped by 60 time units) with nothing connected. Final benches: codebox 11/11 (`tests/logs/20261215-205537-bench.log`), module 5/5 and contract 2/2 (`tests/logs/20261215-205645-bench.log` and the run before it). The state outlet's scale (ω/4) and the angles mapping are Claude's first guesses and were looked at live by Matt 2026-12-16 and "looked fine" (tasks T063, T073).

**Observed live (Matt, 2026-12-15):** the first look found it working ("it works great so far", quoted in `plan.md`; that it moves at load and breaks up is **inferred** from that, not itemized); kick sends a ripple and a repeat press lands elsewhere; damp settles the field and speed 0 still holds it; a connected picture with Push up steers the field; the 226-wide panel looks right.

**Inferred, not verified:** the typical |ω| (not recorded; the Speed view scale is a first guess); how an idle stage costs (below); the mechanism of the synchronized collapse; that the explicit `sync` stability bound is about 4.75 at `DT` 0.02 (the dial stops at 4 and the mirror was finite at sync 4, k 20); that a flip and return inside one frame is rare; that frame-order lag by one frame in the step counts does not change the total.

## Cost

Not resolved offline; live it ran at 59 to 60 fps (Matt). The cost bench gave only upper bounds (first run `tests/logs/20261215-194514-bench.log`; re-run after `damp`, kick and torque 2026-12-16, `tests/logs/20261215-201742-bench.log`: sums of bounds 5.5 to 7.2 ms across grids and settings, step at most 0.73 ms at 1080p, same conclusion; it times stages, not the built module). The built module's frame period (`bench_pendulum_field_module_cost.py`, 2026-12-16, Max bench) was 16.2 to 17.8 ms in every case, at the bench's 60 fps pacing cap, at 640 x 640 only: it fits a 60 fps frame there, and nothing finer or at 1080p is resolved. First-run figures: a step stage at 640 × 360 at most 0.21 to 0.28 ms, the same idle and busy, at coupling 0 and 20; seed, wrap and flip at most 0.2 to 0.23 ms; the encode to 1080p at most 1.8 to 2.0 ms per view. The sum of bounds for the whole chain is at most 6.0 ms (coupling 0) and 6.9 ms (coupling 20, sync 4), so the 5 ms target (NF-001) is neither confirmed nor refuted. Matt's live frame rate was 59 to 60 fps (chat, 2026-12-16, at 1920 x 1080; settings not stated). A one-texel-per-pixel grid would cost about nine times the steps and is not used.

## Verification

- `tests/modules/pendulum_field/test_pendulum_field.py` (mirror `pf_mirror.py`): the NumPy mirror and the energy and chaos measurements.
- `tests/modules/pendulum_field/bench_pendulum_field.py`: the five codeboxes against the mirror.
- `tests/modules/pendulum_field/bench_pendulum_field_module.py`: the real patcher.
- `tests/modules/pendulum_field/bench_pendulum_field_cost.py`: the cost bounds.
- `tests/contracts/bench_modules.py`: bypass (black, alpha 1).

## Source files

`src/f_pendulum_field/definition.py`, `src/f_pendulum_field/codebox_{pass,step,wrap,flip,enc,encs}.gen`, `package/patchers/f_pendulum_field.maxpat`, `.specify/stable/f_pendulum_field/{spec,plan,tasks}.md`.

## References

The module is original work: a double pendulum is textbook mechanics and its equations here were derived by hand, then checked.

- Equations of motion, energy, the sine-spring coupling, the velocity-difference term and the stability bounds: derived by Claude on 2026-12-15, not from a source; checked in the mirror against a finite-difference Euler-Lagrange evaluation and the small-angle normal modes.
- Textbook closed form of the accelerations, the character of the flip map, a Lyapunov exponent of order 1 and RK4's local error order: model memory, used only as checks, not verified against a source.
- No third-party code: since kick and Hit were removed (2026-12-16) the module uses no hash; the seed is a closed-form gradient.

## Provenance

- **Used:** the structure of `f_gs` and `f_cgl` (hold, pass and step stages, the `reset` block, the `render_dim` area), this repository's own code, structure only.
- **License and notices:** none needed. The `kick` and Hit controls (2026-12-15) used Hoskins' hash (MIT) for patch placement; they were removed 2026-12-16 and the module was taken out of the hash lists in `package/credits.md` and `package/license.md`.
- **Ours:** the equations as written here, the codeboxes, the accumulator, the views, the sync, damp and push controls.
- **Origin:** Matt, chat 2026-12-15: the spitball rounds, the chain-test bias and the pick of this idea (`ideas/gap_area_module_ideas.md`, `ideas/pendulum_field.md`).
- **Model memory, not checked:** the double pendulum's chaotic behavior and the flip-time map; the physical mechanism described in the idea note, from recollection.
- **Read for conventions (2026-12-15, heads only):** `docs/f-reference/f_gs.md`, `f_particles.md`, `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md`. Took: the structure of a state-holding generator, nothing else.
- **No outside source was consulted** for the equations, constants or code, at all.
- **How known:** recorded at the time (`.specify/stable/f_pendulum_field/plan.md`, Sources).

## Open items

- Cost of the whole built module at 1080p, default settings (`tasks.md` T050), and the cost bench after the new controls.
- The unticked looks T024, T033, T042 (what spread 1 looks like with `sync`).
- Phases 5 and 6 are built and benched (2026-12-16); Matt's looks T063 and T073 passed (live, 2026-12-16, "looked fine", no detail).

## Sources

- As listed under References and Provenance.
