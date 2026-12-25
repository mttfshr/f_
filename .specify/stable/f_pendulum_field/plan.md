# Implementation Plan: f_pendulum_field

**Date**: 2026-12-15
**Spec**: `.specify/stable/f_pendulum_field/spec.md` (D1 to D4 by Matt) · **Tasks**: `.specify/stable/f_pendulum_field/tasks.md` · **Idea note**: `ideas/pendulum_field.md`

Written offline by Claude. Nothing was built, run or seen in Max, and no test or bench was run. Builder facts come from reading `src/f_gs/definition.py`, `.specify/stable/f_gs/plan.md` and `tasks.md`, `docs/f-reference/f_gs.md`, `f_cgl.md`, `f_particles.md` and `vsynth-bpatcher` `references/builder.md`, not from building this module; they are **inferred** until Phase 1 builds it. Inlets and outlets count from 0. Every choice is Claude's proposal unless it says Matt decided it; the asks are in the last section.

## Summary

A generator. A grid of double pendulums (equal masses and lengths, D4) held in one RGBA float32 ping-pong, `R = θ1, G = θ2, B = ω1, A = ω2`. Each frame a chain of 16 `jit.gl.pix` stages advances every pendulum by a whole number of fixed-size RK4 steps, so the sum of steps is what defines the state, not the frame rate (D3). Coupling to the four neighbors (periodic) is a sine-spring kick applied in the same stage before the RK4 step. A wrap stage brings the angles back to (−π, π] once per frame; a small second ping-pong stores the first-flip time. One render-size stage turns the state into a color view. Nothing needs a hash or noise: the opening is a closed-form gradient, so `reset` is exactly reproducible.

## Technical Context

- **Stack:** `jit.gl.pix` codeboxes in a builder-made bpatcher (`src/f_pendulum_field/definition.py` → `build/build_patcher.py`), the `f_gs` / `f_cgl` shape (docs read 2026-12-15: `f_gs.md`, `f_cgl.md`, `f_particles.md`; `temporal_synthesis_architecture.md` Pattern 1: hold → pass feedback, one frame of latency per loop closed).
- **Why this shape:** the pendulum step is pointwise at coupling 0 (no neighbor reads), unlike `f_gs`'s Laplacian, so the cost is trig and divides, not taps (inferred).
- **Dependencies:** none outside the library. No third-party code, no hash, no shipped texture. Provenance is clean unless a source below changes that.
- **Verification:** tier 1 NumPy mirror `tests/modules/pendulum_field/`, tier 2 benches, tier 3 Matt's look; see "Verification" for the chaos-aware design and how each spec **Verify** line runs.
- **Target:** cost per the constitution's heavy-generator line (5 ms at 1080p, default settings, Constraint 7); not yet estimated beyond the bounds in "Cost".

## Where state lives

| Texture | Channels | Written by | Read by |
|---|---|---|---|
| state (float32, grid) | R θ1, G θ2, B ω1, A ω2 (radians, radians per time unit) | `pass`, `s01`..`s16`, `wr` | next stage; `enc` |
| aux (float32, grid) | R first-flip time (0 = not flipped yet), G B A spare | `fa` | `fa` (own previous), `enc` |

- **One state texture, one ping-pong loop**, as `f_cgl` and `f_gs`: `hold` → `pass` → stages → `wr` → `hold`, fed back once per frame.
- **Angles are unwrapped inside a frame and wrapped once per frame.** The 16 steps never wrap; `wr` maps θ1, θ2 to (−π, π] at the end. Inside a frame an angle moves at most about 16 steps × |ω| × dt, a few radians, so float32 precision is fine (inferred), and the stored angle never grows past π, which would cost precision after a long spin (an unwrapped θ near 10⁴ has an ulp near 10⁻³, inferred from float32 spacing).
- **Time unit is √(l/g)** (g = l = m = 1; D4). The module has no mass or length control, so there is nothing to scale. The step size `DT` is a codebox constant chosen by the energy criterion below, not a control.
- **Initial ω is 0** (released from rest); the starting energy comes from the angles, so the corners of the starting map are the energetic region (model memory of the standard flip map, not checked).
- **Flip time needs a fifth value**, so it cannot live in the state texture. The aux texture is the price of the flip-time view (story 2). It is a second one-frame loop (`fa` → `holdA` → `fa`) and is skipped from the build until Phase 2.

## Grid and render size

- **The grid follows the frame's aspect with a fixed texel budget**, the `f_gs` mechanism (`render_dim` key `area`, `grid_w` / `grid_h` Params; same non-square checks as `f_gs`'s T017). Default **`TEXELS` = 230,400** (640 × 360 at 16:9), the value `f_gs` runs 32 substeps at and Matt found fine live (`f_gs` tasks T030). Outputs follow the render size via `render_dim size_stages ["enc"]`, `@adapt 0`.
- **Why not one texel per output pixel (1920 × 1080 = 2,073,600):** that is 9 times the texels of the default for every step, and the stages, not the encode, are the cost (inferred, T012 measures it). It is a one-constant change (`TEXELS`) if the look wants it and the cost bench allows it.
- **What the grid costs the look:** at 1080p each grid texel covers about 3 × 3 output pixels. The chaotic state is a pointwise field, so after breakup it is grain at the grid scale; the encode blends the four nearest texels' **colors** (not the angles), so the grain reads soft instead of blocky. Whether that reads right is a tier 3 look, not settled here (ask A2).
- **A size change** reallocates the textures; the all-zero state heals to the seed field (next section), so a resize restarts the pattern. Aux restarts at zero too. Not tested; compare `f_gs` (`.specify/stable/f_gs/plan.md` "Change 2026-12-14", where the same question is open).

## Equations of motion (derived here; to be checked in the mirror)

For equal m and l and g = 1, with δ = θ1 − θ2, the Lagrangian L = T − V has

- T = ω1² + ½ω2² + ω1ω2 cos δ, V = −2 cos θ1 − cos θ2, energy E = T + V.
- Euler-Lagrange gives a 2 × 2 linear system for the angular accelerations (derived by hand, 2026-12-15, Claude):

```
 2 a1 + cosδ a2 = r1 = −ω2² sinδ − 2 sinθ1 + Q1
 cosδ a1 +   a2 = r2 =  ω1² sinδ −   sinθ2 + Q2        det = 2 − cos²δ  (always ≥ 1)
 a1 = (r1 − cosδ r2) / det ,  a2 = (2 r2 − cosδ r1) / det
```

- Q1, Q2 are generalized forces from coupling (zero for a lone pendulum). `det` is never near zero, so there is no singularity to guard (checked by the bound, not yet by a run).
- Only four trig calls per evaluation (sin and cos of θ1 and θ2); sin δ and cos δ come from angle addition, the way `f_cgl` builds its hue without `atan2`.
- **Check before trust:** the mirror compares this against (a) the textbook closed form from model memory, `θ1'' = [−3 sinθ1 − sin(θ1−2θ2) − 2 sinδ (ω2² + ω1² cosδ)] / (3 − cos 2δ)` and `θ2'' = 2 sinδ (2ω1² + 2 cosθ1 + ω2² cosδ) / (3 − cos 2δ)` (not checked against a source), (b) a finite-difference Euler-Lagrange evaluation from positions and the Lagrangian, which shares no algebra with either, and (c) the small-angle normal modes, whose squared frequencies follow from det(K − λM) = 0 at θ = 0 as λ = 2 ∓ √2 (hand-derived here). Hand-derived results are inferred until those tests run (tasks T004).

## Integrator and the energy-drift criterion (NF-003)

- **Choice: RK4, fixed `DT`, per pointwise step.** The double pendulum's Hamiltonian is not separable, so no explicit symplectic scheme exists for it (stated from the structure of the Hamiltonian; the velocity-dependent terms are why); an implicit symplectic one (implicit midpoint with fixed-point iterations) costs at least as many evaluations as RK4 per step and only conserves exactly if the iteration converges (inferred). RK4's energy error is small and slowly drifting; the criterion below decides whether it is small enough. Fallback if the criterion fails at a usable `DT`: implicit midpoint with two or three iterations, same stage layout.
- **Statement budget:** four calls of a big function four times risks the GL3 capture limit (`jit-gen-codebox` `numerics-and-limits.md`: about 250 statements per body, and bodies expanded per call). The four RK4 evaluations therefore run as **one loop body** of four iterations (a `for` body tolerates more; iterations are not statements). Compile in the first bench (T011). If it fails, split into kick and RK4 stages (the aux and hold wiring is unchanged), then RK2.
- **Energy:** E as above; the lattice energy with coupling adds V_c (next section). Units are g = l = m = 1, so the range of E is V's span, 6 (V from −3 to +3).
- **Criterion, to be measured offline in the mirror before the codebox is trusted** (thresholds are Claude's proposals; ask A1):
  1. **Energy.** 4096 starting states drawn over the full spread range, float32 mirror, run for **one minute at the maximum speed** (960 steps/s × 60 s = 57,600 steps), coupling 0: relative energy error `|E(t) − E(0)| / 6` has **median ≤ 1e-4, 99th percentile ≤ 1e-3, no state above 1e-2**. Run at `DT` = 0.005, 0.01 and 0.02; **`DT` is the largest of the three that passes**. **Measured 2026-12-15 (Claude, offline, T007; `tests/logs/20261215-193400-offline.log`): all three pass; float32 median / p99 / max of |ΔE|/6 at 57,600 steps are 2.1e-6 / 1.4e-5 / 2.4e-5 (dt 0.005), 2.2e-6 / 1.5e-5 / 2.3e-5 (0.01), 3.4e-5 / 3.7e-4 / 4.8e-4 (0.02); KS of flip times across dt and dt/2 and float32 against float64 is at most 0.001 at all three. So `DT` = 0.02.** My first estimate (2e-3 at 0.01) was too high by about two orders (the worst-state |ω| assumption). First estimate, not a result: local RK4 error per step near (ω dt)⁵/120 with ω up to about 8 gives about 3e-8 a step, so about 2e-3 over 57,600 steps for the worst states at `DT` 0.01 (inferred; the measurement may reject 0.01).
  2. **Look.** The criterion that matters for the picture: the distribution of first-flip times and the fraction flipped by fixed times must not change with the integrator. Kolmogorov-Smirnov distance of the flip-time distribution between `DT` and `DT`/2, and between float32 and float64 at `DT`, **≤ 0.02** (proposal). Flip times of individual states are not compared past the chaos horizon.
  3. **Random walk of rounding.** Float32 rounding adds about 1e-7 of relative error per step, random in sign if unbiased, so about 2e-5 after 57,600 steps (√N × 1e-7, inferred). The float32 and float64 runs in (1) show whether rounding is biased.
- **Speed in the sim:** at `DT` 0.02 and 50 steps/s one second of the module is one time unit; for a 1 m pendulum with g = 9.81 that is 3.1 times real speed (arithmetic from √(l/g) = 0.32 s). Breakup from neighbor angle differences near 0.01 rad needs an amplification of about 100; at a Lyapunov exponent of order 1 per time unit that is a few time units, so seconds at the default speed. Both numbers are model-memory estimates (inferred); story 1's "over seconds" is a tier 3 look.

## Coupling: four neighbors, periodic

- **Sine springs on both arms.** Potential V_c = −k Σ_links [cos(θ1_i − θ1_j) + cos(θ2_i − θ2_j)], so on site i the generalized forces are Q1 = k Σ_j sin(θ1_j − θ1_i), Q2 likewise over the four neighbors j. The sine makes the force invariant under a 2π shift of a neighbor's angle, so unwrapped and wrapped angles mix freely, and the same function is the natural form for an angle (a Kuramoto-like link; near zero difference it is a linear spring). One dial `coupling` (k). Coupling both arms with one k is a proposal (ask A3).
- **Lie split inside the stage: kick, then flow.** `ω += DT · M(θ)⁻¹ Q` with the neighbors' θ at the start of the stage, then the RK4 step for the isolated pendulum. The kick changes only the momenta, so it is the exact canonical kick of the coupling potential (p = Mω, p' = p + DT·Q, M fixed over the kick), and a composition of symplectic maps with a near-symplectic flow keeps the lattice energy error bounded at first order in `DT` (inferred; T005 measures it in float64). A Strang (half kick) arrangement merges into this one except at the ends of the run, so it is not worth the extra stage.
- **Neighbor reads** use `nearest()` at texel centers with explicit index wrap (`wrap(ix ± 1, 0, grid_w)`, as `f_gs`'s `enc`), not default texture wrap, so the periodic edge is by construction and the same on non-square grids. Periodic edges match the spec's proposal. No `dim` read (`dim` is 1 inside a live Vsynth pix); the grid size comes in as `grid_w` / `grid_h`.
- **k = 0 skips the neighbor reads** inside an `if` on the uniform Param; whether the GPU really skips them is measured (T012). The mirror test is exact independence: perturbing one texel changes no other (FR-004).
- **Stability of the explicit kick:** the stiffest lattice mode has ω_max² ≈ 8k / λ_min(M), with λ_min(M) ≈ 0.38 at worst (eigenvalue of [[2, cosδ],[cosδ, 1]] at cosδ = ±1, hand-derived), so ω_max·`DT` stays under 1 for k up to about 400 at `DT` 0.01 (inferred). The `coupling` dial ends at 20, well inside; the mirror swept k to 40 in float32 at dt 0.01 without trouble (T005).
- **Finding, mirror run 2026-12-15 (Claude, offline; `tests/logs/20261215-193056-offline.log`): sine springs alone never synchronize the lattice.** The spring lattice is Hamiltonian, so it has no dissipation; at spread 0.5 and k = 20 the neighbor mismatch (mean absolute difference of all four state variables between neighbors, 60 time units) is 0.98, against 0.66 at k = 0, and it grew with k (k = 200: 2.49). Adding a velocity-difference term, `Q += γ Σ (ω_nb − ω_i)` with γ = 0.25 k, brings it to 0.0007 at spread 0.5 and 0.149 at spread 1 (k = 0: 0.66 and 1.31). So acceptance 3.3 and the spec's "high values synchronize the frame" need the velocity term, which is **not conservative** (NF-003's energy criterion then holds at coupling 0 only). The synchronized state is calm in the runs (|ω| ≤ 0.4 for k ≥ 5 from rest with random angles): the lattice collapses to the mean angle, not to a synchronized chaotic pendulum (observed in the stability sweep, mechanism inferred). Explicit stability of the term: γ·`DT`·8/λ_min(M) < 2, so γ below about 9.5 at `DT` 0.01 (γ = 20 blew up in a scratch run, k = 20 with γ = 5 did not). **Decided by Matt, 2026-12-15 (A7): a separate `sync` dial** drives the velocity-difference term (γ = `sync`); `coupling` stays the Hamiltonian sine springs (k). The `step` codebox and the mirror take `sync` (0 = off); the stage kicks when `coupling + sync > 0`. At `DT` 0.02 the explicit bound is γ below about 4.75 (inferred, same estimate), so the `sync` dial runs 0 to 4; the mirror's float32 sweep at k = 20 stayed finite and |ω| < 60 at sync 2 and 4 (no clamp).
- **Winding at high spread (a finding to test, not a decision):** at spread 1 the opening has θ1 running −π to π along x and θ2 along y, a field that winds once around each angle circle and, with periodic edges and sine coupling, cannot unwind without a defect (topological argument, inferred, and gravity may let it slip). Acceptance scenario 3.3 ("a large coupling converges toward one state") should therefore hold for spread ≲ 0.8 and may fail at 1. The mirror test runs it at spread 0.5 and 1 (T005); ask A5.

## Steps per second (D3)

- **Fixed `DT`, an integer number of steps per frame, chosen from a clock.** An accumulator in the patcher: on each `r draw`, `acc += speed × Δt_wall`, `n = min(floor(acc), 16)`, `acc −= floor(acc)` (the excess beyond 16 is dropped, so a slow frame cannot trigger a burst). Δt_wall comes from `cpuclock` differences between draws, clamped to 100 ms. **Why this and not a per-frame `dt` scale:** the state after k steps is the same however the k steps are grouped into frames, so two resets give the same opening to the step (acceptance 1.3, up to one frame's worth of steps) and the integrator is measured at one `DT` (inferred from the determinism of the arithmetic).
- **Reaching the stages:** `n_steps` goes to all 16 stages; stage `i` runs its step if its index `< n_steps`, else passes the state through. Each stage's index is a Param written by the definition when it renders the 16 codeboxes (`gen_code` per node, `Param idx(i)` replaced from the one file; the bench loads the file as is and sets `idx` by message). `n_steps` and `t_now` (steps so far × `DT`, for `fa`) are sent from the accumulator by `prepend param ...` boxes with cords to the stages, written as a list comprehension in the definition's `raw_lines` as `f_gs` does for its reset. Cord target ids are read from the built patcher, not assumed (the builder moves the support-node id base when widget ids would collide).
- **Dial:** `speed` 0 to 960 steps/s, default 50 (at `DT` 0.02, one model time unit per second) (16 × 60: the top is reachable only at 60 fps; below that the sim runs slower than the dial says, and the helpfile says so). 0 holds the picture exactly.
- **Frame timing detail:** parameter messages from the same `r draw` may reach a stage after it renders, so a step count can be applied one frame late; the total number of steps is unaffected, so determinism holds (inferred).

## Stage chain

```
hold -> pass -> s01 -> s02 -> ... -> s16 -> wr -> hold            (state loop, once per frame)
                                    s16 -> fa  (in 1 = s16, in 2 = holdA) -> holdA -> fa   (aux loop; Phase 2)
wr, fa -> enc (render size) -> outlet 0
[Phase 5] picture inlet -> vs_inState -> pass (in 3) ; flag -> param src_img -> pass (built 2026-12-16)
[Phase 6] wr -> encs (render size) -> outlet 1
```

| Stage | Codebox | Size | Inlets | Params |
|---|---|---|---|---|
| `hold` | `pass` (identity) | grid, float32 | 1 | none |
| `pass` | `codebox_pass.gen` | grid, float32 | draw bang; state (cold) | `reseed`, `spread`, `grid_w`, `grid_h` |
| `s01`..`s16` | `codebox_step.gen` | grid, float32 | state | `idx`, `n_steps`, `coupling`, `sync`, `grid_w`, `grid_h` |
| `wr` | `codebox_wrap.gen` | grid, float32 | state | none |
| `fa` | `codebox_flip.gen` | grid, float32 | state (unwrapped); previous aux (cold) | `reseed`, `t_now` |
| `holdA` | `pass` | grid, float32 | 1 | none |
| `enc` | `codebox_enc.gen` | render, float32 | draw bang; state; aux | `view`, `gain`, `bypass_gate`, `grid_w`, `grid_h` |

- **`pass`** holds the state, or writes the **seed field**, or heals. Seed (closed form, deterministic): with texel-center coordinates u = (ix + 0.5)/grid_w and v = (iy + 0.5)/grid_h, `θ1 = π·spread·(2u − 1)`, `θ2 = π·spread·(2v − 1)`, `ω = 0`. Spread 1 is the full (−π, π)² map; smaller spread zooms into the calm region around the hanging position. The seed is the state when `reseed` = 1, and also where the state is exactly (0, 0, 0, 0) (a context rebuild or a resize; a legitimate rest at exactly zero is replaced by its own seed, which for that texel is the same unless the spread changed) or not finite. No `salt`, no hash: **two resets with the same spread and picture give the same opening** (FR-003, acceptance 1.3). `reset` is the `f_gs` raw block (reseed held for three draw bangs, never a timer) with no salt counter, plus: it zeroes the accumulator and the step total, so the flip times restart.
- **`s01`..`s16`** each do: if `idx >= n_steps`, pass the state through; else the kick (if `coupling > 0`) then one RK4 step. A non-finite or |ω| > 60 value is clamped, since coupling from a bad neighbor must not spread NaN (the pendulum map itself is bounded in energy, inferred, so this should never act; the stability test runs without the clamp).
- **`wr`** maps θ1 and θ2 to (−π, π] with `θ − 2π·floor((θ + π)/2π)`; ω unchanged.
- **`fa`** (Phase 2): reads the unwrapped θ2 from `s16` and its own previous aux; a texel flips when `|θ2| > π` at the frame end and `aux.R` is still 0, and then stores `t_now`. `reseed` clears it. Missed case, accepted: a flip and a return inside one frame (at most 16 steps; rare; inferred) is not seen. **Flip definition** is the second arm passing the inverted position, the classic flip map's rule (model memory, not checked; ask A4).
- **`enc`**: periodic four-tap bilinear blend of the **view color** of each tap (the color is computed per tap, then blended), so the angle cycle never blends through a wrong hue.

## Views and the controls

| Control | Type | Range | Default | Notes |
|---|---|---|---|---|
| `view` | menu | Angle, Speed, Flip time | Angle | does not reset the state (FR-005); read only by `enc` |
| `speed` | dial | 0 to 960 steps/s | 50 | the accumulator; 0 holds |
| `spread` | dial | 0.01 to 1 | 1 | read at reseed; a change takes effect at the next reset (as the picture inlet does) |
| `coupling` | dial | 0 to 20 | 0 | Phase 3: sine springs (k) |
| `sync` | dial | 0 to 4 | 0 | Phase 3: velocity-difference term (γ); the synchronizing regime |
| `gain` | numbox | 0 to 10 | 1 | brightness of the view, as `f_gs` |
| `reset` | button | | | also on load |
| `bypass` | toggle | | 0 | |

- **Angle:** hue from θ1 as a cosine palette (`rgb_j = 0.5 + 0.5 cos(θ1 − 2πj/3)`, the `f_cgl` construction: no `atan2`), brightness from θ2 (`0.6 + 0.4 cos θ2`), so both angles show (Claude's first guess; judged live, tier 3).
- **Speed:** luma from |ω1| + |ω2|, `(s/(1 + s))^0.7` with `s = gain × (|ω1| + |ω2|)/4`, gray (a first guess; the typical |ω| is unknown until the mirror's long runs, T007).
- **Flip time:** black until flipped, then a ramp by `log(1 + t)/log(1 + 60)`, earlier flips brighter, times in the time unit above. Reads `aux`; before Phase 2 the menu has only Angle.
- **Spread min 0.01, not 0** (the spec's open edge): a zero spread is a single pendulum filling the frame, which reads as broken. At 0.01 neighbors differ by about 1e-4 rad, still a few float32 ulps of an angle near 1 (inferred), so the opening is smooth and then breaks.
- **Panel:** dials `speed`, `spread`, `coupling` on the first row, `gain` numbox on the second, `view` menu in the title bar; checked against `vsynth-bpatcher` `references/parameters-and-ui.md` "Widget roles" at the build task, saying which rule decides each control.

## Controls added after the first look (2026-12-15)

Matt, live, after the first look: "it works great so far", asked for a control that makes it more responsive once running, then "add all 3". Built offline by Claude, not yet run in Max:

- **`damp`** (dial 0 to 5, default 0, to the 16 steps): `ω *= 1 − damp DT` once per step, before RK4. Energy drains and the cells settle toward hanging; NF-003's energy criterion holds at `damp` 0 only (as for `sync`). Mirror `damp_stage`.
- **`kick`** (REMOVED 2026-12-16, tasks T084; held button, like `f_gs` drop) with a **`kick_amt`** numbox (0 to 20, default 6, labeled Hit): while held, `pass` adds `kick_amt` times a cone profile (radius 12 texels, periodic, four patches placed by the f_gs hash from `kick_salt`) to both speeds, once per frame. Each press counts `kick_salt` up, so it lands somewhere new. Mirror `kick_stage`, `kick_bump`, `hash2`.
- **Torque picture inlet** (a second inlet, `vs_inState` flag `src_torque`) with a **`push`** numbox (0 to 10, default 0): `pass` adds `n_steps DT M⁻¹ Q` once per frame, `Q1 = push (2R − 1)`, `Q2 = push (2G − 1)`; gray is no push, unconnected is no push (flag), `push` 0 ignores the picture. The torque is applied as one lump per frame, not inside the RK4 step, so it scales with the step count (a design choice, to read the picture once instead of in all 16 stages). Mirror `torque_stage`, `torque_from_texture`. This is not US4: the picture sets no angles and a reset still gives the gradient seed.
- Panel widened to 226 for the fifth dial; second row: gain, push, hit numboxes, kick and reset buttons. Not looked at.

## Bypass

`bypass_mode: "param"` (a `bypass_gate` Param on `enc`; never native `@bypass`). **Outlet 0 black, alpha 1; the solver keeps running underneath** (`f_gs` and `f_cgl` convention; releasing resumes a warm field). A `BYPASS_EXPECT` row for outlet 0 in `tests/contracts/bench_modules.py` (neutral = black, alpha 1), and the same for outlet 1 when it exists: **outlet 1 (Phase 6) is a state texture, not a vecfield**, so its bypassed value is its own neutral, chosen then and recorded in the row. The native `bypass 1` message does nothing in param-bypass modules (same note as `f_gs`'s contract report).

## Builder: what is expressible, and the risks

From reading `f_gs`'s `definition.py` and `builder.md`; **not yet built**:

- 16 step nodes and the loop wiring are Python in `definition.py` (list comprehensions), as `f_gs`'s 32.
- Per-stage index by `gen_code` templating (T019 keys, `builder.md`). **Risk R1:** `gen_code` is loud when combined with `gen`; the plan keeps the file as the one source and renders the 16 copies from it in the definition. Fallback: 16 literal `Param idx` messages from raw boxes.
- `n_steps` to 16 stages: `ui: False` cannot be combined with `pix_shared_attrui` (`builder.md`: "loud ... with `ui: False`"), so the plan uses raw boxes and cords, not a hidden shared attrui. **Risk R2:** hard-coded object ids in `raw_lines`, as `f_gs` (`_PASS = "obj-51"`); a contract row checks the wiring.
- The accumulator is a short network of stock objects (`r draw`, `cpuclock`, `expr`, `+`, `i`, `prepend`). **Risk R3:** `cpuclock` resolution and its draw-thread behavior are not verified; fallback is a small `js` helper under `package/javascript/` (a new file to package).
- Picture inlet (Phase 5): one `mod_inlets` entry, `vs_instate: True`, `state_param: "src_img"`, `fanout` and `state_nodes` to `pass` only. It is read only at reseed, so the connected-flag lag (about 180 ms at load and at disconnect, `vsynth-bpatcher`) cannot damage a running field, unlike `f_gs`'s map.
- `render_dim: {"size_stages": ["enc"], "area": {...}}`, `draw_triggers: ["pass", "enc"]`, `outlet_source` only when outlet 1 exists.
- Chain nodes at most 21 (hold, pass, 16 steps, wr, holdA, fa, enc), 22 with Phase 6's `encs`; `f_gs` has more.
- **Edit view and layout:** unknown until built; cosmetic.

## Cost (NF-001, not yet estimated by measurement)

- **Per stage:** one RK4 step is four evaluations of four trig calls, two divisions and some products, plus eight `sin` for the kick at k > 0; no taps at k = 0. `f_gs` records a substep at most 0.316 ms at 640 × 360 (an upper bound from the amplified method; `f_gs.md` Cost, `tests/logs/20261214-091035-bench.log`), so a first guess for 16 pendulum stages is 3 to 6 ms (inferred, an order of magnitude from analogy, not from the pendulum's arithmetic). **That would be at or over the 5 ms line at full speed.**
- **At the default speed** (50 steps/s: about one step per frame) the useful work is two stages, but if the GPU does not skip the idle stages all 16 still read and write the state: 16 × (read + write) of a 230,400 × 16-byte texture is under 120 MB a frame, small against memory bandwidth, so the idle cost should be mostly the fixed per-pass overhead (inferred). T012 measures the chain at speed 0, default and 960 and at coupling 0 and 20.
- **Fallbacks, in order, if over 5 ms** (constitution Constraint 7, which needs a `gates.md` row saying why and who accepted it above 5 ms): (1) the `if` on `idx` and `coupling` if the compiler does not branch; (2) a lower `TEXELS`; (3) 8 stages (top speed 480 steps/s); (4) RK2 or RK3 if the drift criterion still passes at a smaller `DT`; (5) a gates row, Matt decides.
- `enc` at 1080p: four view evaluations per pixel (cosines for hue), `f_cgl`'s render stages were upper bounds of about 0.7 ms each (`f_gs` plan, inferred for ours).

## Verification

Tier decisions are recorded at tasks T002. Where "correct" can be stated as numbers, tiers 1 and 2 come before any live look (constitution, Verification Tiers).

- **Tier 1, the NumPy mirror** (`tests/modules/pendulum_field/pf_mirror.py`, `test_pendulum_field.py`), float32 and float64 variants, independent ground truth:
  - equations of motion: three checks, in "Equations of motion"; RK4's order of convergence (halving `DT` divides the energy error by about 16 in float64); energy conserved to float64 round-off at tiny `DT`;
  - coupling: k = 0 independence (one texel changed, no other changes, exactly); **roll equivariance** (rolling the state by one texel along x or y and stepping equals stepping then rolling, on a **non-square** grid, which also catches swapped axes and a wrong edge); lattice energy with the kick bounded; the stability sweep to k = 20 without the clamp;
  - seed and reset: closed-form seed values at the corners and center; two seeds equal exactly; spread scaling; the all-zero heal; `wr` idempotent and range; `fa` flips exactly once per texel, at the right frame, against a float64 reference of the same trajectory at `DT`/10;
  - the NF-003 measurement and the chaos curve (T007, T008), slow-marked;
  - one mutation check per group (a sign in the equations, a wrong neighbor, a missing wrap).
- **Chaos and tier 2 comparisons (NF-002).** Float32 rounding grows by the Lyapunov factor, so a GPU run will not match a mirror frame for frame (`f_cgl.md`: 30 frames 1.1e-5, 100 frames 2.1e-4, about 2× per 25 to 30 frames; same effect here, growth rate inferred). The benches therefore compare **(a) the first K steps per texel**, with K and the tolerance set from the mirror's own float32-versus-float64 divergence curve (T008): GPU against float32 mirror must stay within a small multiple of that curve; **(b) statistics at long run time**: mean and spread of E, fraction flipped by fixed times, mean |ω|, and the flip-time distribution, each against the mirror's own seed-to-seed range at the same size, never frame by frame; **(c) invariants**: `n_steps` 0 is the exact identity, 3 steps equal three single steps, coupling 0 independent, `wr` range, `speed` 0 holds the frame.
- **Bench files:** `bench_pendulum_field.py` (codebox stages, one per stage; compile check first, the statement budget), `bench_pendulum_field_module.py` (the real patcher: it seeds, it changes, `reset` reproduces the opening within the step grouping, `speed` 0 holds, outlet size, a non-square render), `bench_pendulum_field_cost.py` (chain at 1080p; speed 0, default, 960; coupling 0, 20), registered in `tests/lib/benchdeps.py`; plus the contract bench bypass row. Each is one named file with `-q`, run only with Matt's go (CLAUDE.md session rules); conventions from the `bench-test-authoring` skill apply at write time.
- **Tier 3, Matt's looks**, mapped to the spec's **Verify** lines: story 1 (starts coherent, breaks up over seconds, reset reproduces), story 2 (three views differ, view change keeps the state, spread and speed), story 3 (the dial shows independent, domain and synchronized regimes), and success criterion 4 (reads as a chaotic lattice, not a stock noise filter; the risk the `f_nematic` into `f_halftone` run showed). What is *not* mirrored: color choices, the blend look, the speed default, and the grid size.

## Spec trace

| Spec item | Where it is met |
|---|---|
| FR-001 generate with nothing connected | generator archetype, `draw_triggers`, `@adapt 0`, `render_dim`; picture inlet absent until Phase 5 |
| FR-002 persistent state, pendulum equations | state loop; RK4 of the derived equations |
| FR-003 reproducible `reset` | closed-form seed, no hash; fixed `DT` and integer steps |
| FR-004 coupling, 0 independent | kick skipped at k = 0; mirror independence test |
| FR-005 view without reset | `view` read only by `enc` |
| FR-006 steps per second | accumulator and integer `n_steps` (D3) |
| FR-007 bypass on every outlet | `bypass_gate` on `enc` (and `encs`); contract bench rows |
| FR-008 ports from 0 | all docs and wiring |
| NF-001 60 fps at 1080p | T012 and cost section; unmeasured |
| NF-002 chaos and comparisons | "Chaos and tier 2 comparisons" |
| NF-003 energy drift | criterion above, measured at T007; sets `DT` |
| Edge: spread 0 | min 0.01 |
| Edge: very high speed | at most 16 steps per frame; kick stability bound |
| Edge: render size change | grid by `area`; heals to the seed; restarts the pattern |
| Edge: periodic edges | explicit index wrap |
| Edge: inlet connected later | read at reseed only |

## Gates touched

- `P-pattern-gen`: tripwire already fired and noted (spec "Gate"); this plan and `tasks.md` are added to its row's pointer.
- `G-menu`: a menu entry is needed (Patterns, beside `f_cgl` and `f_gs`, Claude's provisional; ask A6).
- `P-cost-over`: touched only if T012 puts the module over 5 ms.
- No Waiting row blocks this module. `plan.md` (focus) gets one Active line.

## Asks for Matt

A1 to A6 were accepted as recommended on 2026-12-15 (Matt: "Accept defaults, go"). A7 (from the Phase 0 mirror run) was answered the same day: a separate `sync` dial.

- **A1. Thresholds for NF-003.** Median energy error ≤ 1e-4, 99th percentile ≤ 1e-3, none above 1e-2 over one minute at top speed (relative to the energy span 6), and a flip-time distribution that moves by at most 0.02 (KS distance) when `DT` is halved. `DT` = the largest of 0.005, 0.01, 0.02 that passes. OK, or looser (a shorter horizon, say 10 seconds)?
- **A2. Grid.** Default about 230,400 texels (640 × 360 at 16:9, like `f_gs`), view colors blended bilinearly between texels. The alternative, one texel per output pixel at 1080p, is 9 times the cost. Keep the default and judge at your first look?
- **A3. Coupling form.** One dial, sine springs on both arms. Alternative: only the first arm, or two dials. Keep one dial?
- **A4. Flip definition.** First time the **second** arm passes the inverted position (model memory of the classic flip map). Alternative: either arm. Second arm only?
- **A5. Spread and winding.** Spread 1 is the full ±π map and winds the starting field around both angle circles, so strong coupling may not synchronize it (inferred). Keep the range to 1 and test acceptance 3.3 at spread ≤ 0.8, or cap the dial at about 0.8?
- **A6. Menu place.** Patterns, beside `f_cgl` and `f_gs`.
- **A7. Dissipative coupling: decided, Matt 2026-12-15: a separate `sync` dial** (springs on `coupling`, the velocity term on `sync`). Alternatives were one dial driving both, or springs only.
- **Owed later (live looks, not decisions now):** the default speed (50 steps/s is a guess), the view colors, and the softness of the blended grid.

## Sources

- Spec and idea note: `.specify/stable/f_pendulum_field/spec.md`, `ideas/pendulum_field.md`.
- Stage chain, seed and reset block, `render_dim` area, `gen_code` and the draw-bang loop: `src/f_gs/definition.py`, `src/f_cgl/`, `docs/f-reference/f_gs.md`, `f_cgl.md`, `.specify/stable/f_gs/plan.md`, this repo. Took: structure, no code.
- Hue by angle addition without `atan2`, and the cosine palette: `docs/f-reference/f_cgl.md` (this repo).
- Frame-order and one-frame latency: `docs/max-reference/temporal_synthesis_architecture.md` (Pattern 1).
- Statement budget and function expansion: `jit-gen-codebox` skill, `references/numerics-and-limits.md`.
- **Derived by Claude on 2026-12-15, not from a source, to be checked by the mirror:** the mass-matrix form of the equations of motion, the energy, the sine-coupling forces and kick, the normal-mode values 2 ∓ √2, the stability bound, and every cost and timing estimate marked inferred.
- **Model memory, not checked:** the textbook closed form of the double pendulum's accelerations (used only as one of three checks), the flip map's character and flip rule, a Lyapunov exponent of order 1 for the energetic regime, RK4's local error order, and that no explicit symplectic scheme exists for a non-separable Hamiltonian. No outside source, constants or code were consulted.
