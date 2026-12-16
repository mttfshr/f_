# Tasks: f_pendulum_field

**Spec**: `.specify/f_pendulum_field/spec.md` · **Plan**: `.specify/f_pendulum_field/plan.md` · Created 2026-12-15 (Claude, offline). No module code yet; nothing run.

One phase per turn, commit at each checkpoint. A tick needs its source on the same line (date, who observed, log or commit). Tags: **[CLAUDE]** offline; **[GO]** needs Matt's go (a test or bench run); **[MATT]** a decision or a live look. Every run is one named file with `-q`. Ports count from 0.

```
src/f_pendulum_field/{definition.py, codebox_pass.gen, codebox_step.gen, codebox_wrap.gen, codebox_flip.gen, codebox_enc.gen}
tests/modules/pendulum_field/{pf_mirror.py, test_pendulum_field.py, bench_pendulum_field.py, bench_pendulum_field_module.py, bench_pendulum_field_cost.py}
```

Stories 1 to 3 are Phases 1 to 3; Phase 4 closes them out. Phases 5 (story 4) and 6 (story 5) are droppable (spec D2).

## Phase 0: Verification (BLOCKING)

- [x] T001 [MATT] Plan asks A1 to A6 (`plan.md` last section): NF-003 thresholds, grid default, coupling form, flip definition, spread cap, menu place. Silence after a go is read as accepting the recommendations; record the answers here. DONE 2026-12-15 (Matt, in chat: "Accept defaults, go"): A1 to A6 as recommended. A7 (dissipative coupling) is new and open. A7 answered the same day: **separate `sync` dial** (Matt, in chat).
- [x] T002 [CLAUDE] DECISION GATE, verification tiers: tier 1 applies (the integrator, the coupling, the seed and the flip rule have closed-form or independent checks); tier 2 applies (compile, GPU against mirror for the first K steps, statistics for long runs, invariants); tier 2 cost applies (NF-001); tier 3 is Matt's look. Chaos rules out frame-by-frame comparison past the horizon (NF-002). Skipped: none. Record here. DONE 2026-12-15 (Claude): tiers 1, 2, cost and 3 all apply, none skipped, as written.
- [x] T003 [CLAUDE] `pf_mirror.py`: accelerations (mass-matrix form), energy, the RK4 step (float32 and float64), the sine-coupling forces and kick, `wr`, `fa`, the seed, the views' encode. Takes the field as an argument; no hash exists, so the seed is exactly reproducible on the GPU. DONE 2026-12-15 (Claude, offline): `tests/modules/pendulum_field/pf_mirror.py`; carries `visc_ratio` (A7, provisional 0.25).
- [x] T004 [CLAUDE] [US2] Equation tests: against the textbook closed form (model memory), against a finite-difference Euler-Lagrange from positions, small-angle normal modes (squared frequencies 2 − √2 and 2 + √2), RK4 order of convergence, float64 energy conservation at tiny `DT`. One mutation (a sign in `r1`), then restore. DONE 2026-12-15 (Claude, offline; `tests/logs/20261215-193056-offline.log`): textbook form 4e-15, finite-difference Lagrange 1e-6 to 2e-6, normal modes exact to 5e-12, RK4 error ratio 17.9 (order 4), float64 energy 8e-12. Mutation check (sign in `r1`) not yet run. Mutation check done 2026-12-15 (sign in `r1`): 8 of 15 fast tests fail; restored.
- [x] T005 [CLAUDE] [US3] Coupling tests: k = 0 independence (exact); roll equivariance along x and y on a non-square grid; lattice energy with the kick (float64); stability sweep k = 0 to 20 without the clamp, sets the dial maximum; synchronization statistic at spread 0.5 and at 1 (records whether the winding blocks it; plan "Coupling"). One mutation (a wrong neighbor), then restore. DONE except the mutation check 2026-12-15 (Claude, offline, same log): explicit-loop neighbor sums match on 5 x 7; k = 0 changes one texel, k = 3 five; lattice energy error 9.9e-4 of scale (first order in `DT`, at the tolerance, dt 0.002); kick stable to k = 40 float32. **Finding:** springs alone never synchronize; a velocity-difference term does (plan "Coupling", ask A7); at spread 1 the winding is not the only obstacle. Mutation check done (a wrong neighbor): 5 of 15 fail; restored. With A7: `sync` term in mirror and codebox, dial 0 to 4 (stable in float32 at k 20), test `test_US3_synchronization_needs_the_sync_term`: at spread 0.5 sync 5 gives mismatch 0.0007 (k 20) and 0.0034 (k 0) against 0.66 uncoupled; spread 1 gives 0.149 and 0.030 against 1.31 (dt 0.01 run).
- [x] T006 [CLAUDE] [US1] Seed and flip tests: closed-form corner and center values, spread scaling, two seeds equal exactly, the all-zero heal, `wr` range and idempotence, `fa` flips once per texel at the right frame against a float64 reference at `DT`/10, `reseed` clears it. One mutation (the flip sign), then restore. DONE except the mutation check 2026-12-15 (Claude, offline, same log): seed closed form, heal, wrap, and flip times within one frame of a float64 dt/10 reference (64 of 192 texels flipped in both, 0 disagree). Mutation check done (flip reads theta1): 1 of 15 fails; restored.
- [x] T007 [CLAUDE] [GO for the slow run] NF-003 measurement: 4096 starts, float32 and float64, `DT` = 0.005, 0.01, 0.02, 57,600 steps at coupling 0; report median, 99th percentile and max of `|ΔE|/6`, and the KS distance of the flip-time distribution across `DT`/2 and across float32 / float64. Choose `DT`; record observed numbers here. Also record the typical |ω| and the fraction flipped by fixed times (they set the Speed and Flip time view scales). DONE 2026-12-15 (Claude, offline, Matt's go; `tests/logs/20261215-193400-offline.log`): all three `DT` pass the plan's thresholds; chosen `DT` = 0.02 (float32 median / p99 / max |dE|/6 = 3.4e-5 / 3.7e-4 / 4.8e-4; flip-time KS at most 0.001). Flipped fraction by 60 time units 0.619; typical |omega| not recorded (view scales stay first guesses).
- [x] T008 [CLAUDE] [GO for the slow run] Chaos curve: float32 against float64 divergence per step over 2000 steps for the energetic and the calm region; fix K (steps compared on the GPU) and the tolerances for T011. DONE 2026-12-15 (Claude, offline; same log, at `DT` 0.02): float32 against float64 p99 divergence, energetic region: 1.5e-6 at 50 steps, 5.5e-6 at 100, 4.6e-5 at 200, 5.0e-4 at 400, 7.1e-2 at 800 (calm region stays below 4e-6 to 800). **K = 100 steps, GPU tolerance 1e-4** (about 18 times the p99 at K); beyond 200 steps compare statistics only.
- [x] T009 [CLAUDE] Write `codebox_pass.gen`, `codebox_step.gen` (kick, RK4 as one four-iteration loop body, index gating), `codebox_wrap.gen`, `codebox_flip.gen`, `codebox_enc.gen` (three views, four-tap color blend, `bypass_gate`). No `dim` read; `grid_w`, `grid_h` Params; no hash. DONE 2026-12-15 (Claude, offline): `src/f_pendulum_field/codebox_{pass,step,wrap,flip,enc}.gen`; **not compiled**; `DT` now 0.02 (T007), `sync` Param (A7); clamp of omega at 60 not mirrored.
- [x] T010 [GO] `tests/run.sh -q tests/modules/pendulum_field/test_pendulum_field.py` (slow tests marked, T007 and T008 run separately). Record counts and the log path. DONE 2026-12-15 (Claude, Matt's go): fast 15/15 and slow run 18/18 (`tests/logs/20261215-193400-offline.log`).
- [x] T011 [GO] (Tier 2) `bench_pendulum_field.py`: **compile check first** (the statement budget; if it fails, see plan "Integrator"), then per stage: step against the mirror for 1, 10 and K steps within T008's tolerance; `n_steps` 0 identity, 3 equals three single steps; coupling 0 and 20; `pass` seed exact; `wr`; `fa`; `enc` at a non-square size; statistics after about 2000 steps against the mirror's seed-to-seed range. Register in `tests/lib/benchdeps.py`. Record measured errors here. DONE 2026-12-15 (Claude, Max bench, Matt's go): `bench_pendulum_field.py` 7/7 (`tests/logs/20261215-194106-bench.log`). All five codeboxes compile (the loop-body RK4 is inside the statement budget); first run failed only on `PI` being a predefined constant in `pass` and `wrap` (fixed: use it unassigned). One step 2.4e-7 to 7.2e-7 against the mirror (coupling 0 and 20, sync 0 and 4); gating exact; K = 100 steps 3.2e-6 (tolerance 1e-4); 300-step statistics equal to 4 digits (mean |omega| 0.7639 both); seed, heal, wrap, flip and the three views at three sizes, 1e-6 to 5e-6. Statistics are weak: mean energy is about 0 by symmetry, so it mostly checks conservation. Not run: cost (T012), module and contract benches (no patcher yet).
- [x] T012 [GO] (Tier 2, cost) `bench_pendulum_field_cost.py`: one stage and the 16-stage chain at 230,400 texels, and the render-size encode at 1080p; speed 0, default and top; coupling 0 and 20. Answers: does an idle stage cost less (the `if`), what does `TEXELS` cost, is 5 ms met. Set `TEXELS` and the stage count `N`; over 5 ms: plan "Cost" fallbacks, then a `gates.md` row. RUN 2026-12-15 (Claude, Max bench, Matt's go; `tests/logs/20261215-194514-bench.log`, `bench_pendulum_field_cost.py` 2/2), **all upper bounds, nothing resolved**: a step stage at 640 x 360 is at most 0.21 to 0.28 ms, the same at coupling 0 and at 20 with sync 4 and the same idle (n_steps 0), so these figures are the bench floor and say nothing about skipping; seed, wrap and flip at most 0.2 to 0.23 ms; the encode to 1080p at most 1.8 to 2.0 ms for each view. Sum 16 steps + seed + wrap + flip + encode: at most 6.0 ms (coupling 0) and 6.9 ms (coupling 20, sync 4), a sum of bounds, so **NF-001 (5 ms) is neither confirmed nor refuted** (the encode bound alone is 2 ms). Large grids stayed bounds too: the step is at most 0.738 ms at 1920 x 1080 and 1.30 ms at 2560 x 1440 (0.35 ms per Mtexel, scaling to at most 0.08 ms per step at 230,400 texels, so at most 1.3 ms for 16: an estimate from a bound). A one-texel-per-pixel grid (plan ask A2) would be at most 11.8 ms for the steps by that bound, so it stays off. **Decision: `TEXELS` stays 230,400 and N stays 16;** nothing measured argues for a change. Resolve later with the whole module's frame time live (as `f_gs` T030), and an amplified step codebox only if that is not enough.
- [ ] T013 Tier 3 is not a Phase 0 task: Phase 1 builds the module from `definition.py`; Phases 1 to 3 tune ranges, defaults and integration live on it.

**Checkpoint**: mirror passes; `DT` and the dial maxima are set from numbers; the codebox compiles and matches within T008's tolerance; cost is known. Commit, then suggest a new session.

## Phase 1: Solver, reset and the Angle view (US1)

- [ ] T020 [CLAUDE] `definition.py`: chain `hold`, `pass`, `s01`..`s16` (index rendered per stage, `gen_code`), `wr`, `enc`; `draw_triggers` `pass`, `enc`; `render_dim` with `area`; param bypass; `view` menu (Angle only for now), `gain` numbox, `reset` and `bypass`. Builder facts to confirm at the build: R1 (`gen_code` template), R2 (raw ids), R3 (`cpuclock`); fall back per plan.
- [ ] T021 [CLAUDE] The step accumulator as raw boxes: `r draw` → clock → `acc += S Δt`, `n = min(floor, 16)`, `acc -= floor`; `prepend param n_steps` cords to the 16 stages; speed fixed at 100 in a message box until Phase 2; the `reset` block (reseed held three draws, no salt) also zeroes the accumulator.
- [ ] T022 [CLAUDE] Build; read the built patcher: ids of `pass` and the 16 stages, cords per control, no `dim`; panel by the widget-roles rules in `parameters-and-ui.md` (say which rule decides each control). Register the `BYPASS_EXPECT` row (black, alpha 1) and the `demo_pendulum_field` `unbuilt` stub row in `README.md` Demos in the same change (CLAUDE.md "Demos").
- [ ] T023 [GO] `bench_pendulum_field_module.py` (seeds on load, changes over frames, `reset` reproduces the opening, non-square render, outlet size) and the contract bench for `f_pendulum_field`.
- [ ] T024 [MATT] [US1] First look: with nothing patched it is smooth then breaks up over seconds; `reset` brings the opening back; two resets match; judged against success criterion 4 (a chaotic lattice, not a stock noise filter). Also: the blended grid at 1080p, the default speed.

**Checkpoint**: story 1 works live. Commit.

## Phase 2: Views, speed, spread, flip time (US2)

- [ ] T030 [CLAUDE] `speed` dial wired to the accumulator and `spread` dial (min 0.01); the numbers' ranges from T007.
- [ ] T031 [CLAUDE] The aux loop: `fa` and `holdA`, `t_now` from the step total, `reseed` clears; `view` gains Speed and Flip time; rebuild, read the wiring.
- [ ] T032 [GO] Bench `fa` and `enc` for all three views against the mirror; module bench rows for `speed` 0 holds exactly and a spread change at reset.
- [ ] T033 [MATT] [US2] Look: the three views read differently from the same run, a view change does not reset, larger spread starts neighbors further apart, higher speed evolves faster without changing character; the Speed and Flip colors.

**Checkpoint**: story 2 works live. Commit.

## Phase 3: Coupling (US3)

- [ ] T040 [CLAUDE] `coupling` dial (0 to 20, default 0) and `sync` dial (0 to 4, default 0) to the 16 stages; rebuild, read the cords.
- [ ] T041 [GO] Module bench rows at coupling 0 and at a moderate value (changes, bounded); contract bench.
- [ ] T042 [MATT] [US3] Sweep `coupling`, then `sync`, on a running pattern: independent cells, domains that persist (springs), a synchronized frame (sync) (acceptance 3.1 to 3.3; 3.3 at spread ≤ 0.8 unless T005 says otherwise). Record what you saw at spread 1.

**Checkpoint**: stories 1 to 3 work live. Commit.

## Phase 4: Docs, registration, close-out (stories 1 to 3 shippable)

- [ ] T050 [GO] Cost of the whole module at 1080p, default settings (T012 recorded the parts; this is the built chain). NF-001 stated with its source; over 5 ms needs a `gates.md` row (`P-cost-over`) with who accepted it.
- [ ] T051 [CLAUDE] `docs/f-reference/f_pendulum_field.md` (equations, the energy criterion result, chaos limits on verification, credits), a row in `docs/f-reference/module-inventory.md`, a provenance row in `docs/provenance.md`.
- [ ] T052 [CLAUDE] Menu entry (`src/f_modules/menu.py`, Patterns), README Patches row (`⚠ Unverified.`, 110 characters), `build/py.sh build/generate_menu.py` and `build/generate_launch.py`; say so in the `G-menu` row.
- [ ] T053 [CLAUDE] Helpfile (`f-helpfile` skill), including that the dial tops out above 16 steps a frame at low frame rates.
- [ ] T054 [MATT] Helpfile look; preflight (`build/py.sh build/preflight.py f_pendulum_field --tests`: cite its counts when closing).
- [ ] T055 [CLAUDE] Reconcile before closing (CLAUDE.md "Claims"): grep `.specify/gates.md`, `.specify/plan.md` and this file; update `P-pattern-gen`, `HANDOFF.md` START HERE; with Matt's go run `tests/run.sh -q tests/build/test_gates.py`.

**Checkpoint**: module closed for stories 1 to 3. Commit. The next two phases are optional.

## Phase 5: Picture inlet (US4, droppable)

- [ ] T060 [MATT] Decide whether to build it, and the mapping from the picture to the angles (proposed: R to θ1 and G to θ2, each times `π·spread·(2c − 1)`).
- [ ] T061 [CLAUDE] A `mod_inlets` entry (`vs_instate`, `state_param: "src_img"`, fanout and `state_nodes` to `pass` only); `pass` reads it only at reseed. Rebuild.
- [ ] T062 [GO] Bench: unconnected equals the gradient seed exactly; connected follows the picture at reset; connecting later changes nothing until reset (acceptance 4.1, 4.2 and the edge case).
- [ ] T063 [MATT] [US4] Look: connect video; the opening follows the picture.

## Phase 6: State outlet (US5, droppable)

- [ ] T070 [MATT] Decide whether to build it, and the encoding (proposed: R and G the wrapped angles over 2π plus ½, B and A the speeds through `½ + ½ tanh(ω/ω_ref)`, so it is a modulation texture, not a vecfield).
- [ ] T071 [CLAUDE] `encs` stage at the render size, outlet 1 via `outlet_source`, `bypass_gate` neutral value chosen and written into a second `BYPASS_EXPECT` row. Rebuild.
- [ ] T072 [GO] Bench `encs` against the mirror; contract bench with both outlets.
- [ ] T073 [MATT] [US5] Look: patch outlet 1 into a modulation inlet (for example `f_lens` aberration mod) and see it move across the frame and over time.

## Order

T001 gates the mirror's content (T003 to T008) only for A3 to A5; start T003 on Matt's go. T007 and T008 gate the codebox (`DT`, K) and T012 gates `TEXELS` and the stage count. Phase 0 blocks Phases 1 to 3, which run in order (Phase 2 needs the accumulator from Phase 1, Phase 3 needs the Phase 1 build). Phase 4 follows Phase 3. Phases 5 and 6 are independent of each other and need only Phase 1.
