# Tasks: f_cgl

**Spec**: `.specify/f_cgl/spec.md` · **Plan**: `.specify/f_cgl/plan.md` · **Idea note**: `ideas/f_cgl.md` · Created 2026-11-27 (Claude, offline). No module code yet.
**Build order**: sequential by phase; stop at each checkpoint (CLAUDE.md: one phase per turn). Commit at every checkpoint.

Record format: date, who observed (offline Claude / live Matt), source (log path, commit). A tick needs its source in the same line (CLAUDE.md, Claims).

**Owner tags**: `[CLAUDE]` offline work, no Max. `[GO]` Claude runs it only after Matt's go (an offline NumPy sweep or a named test). `[MATT]` needs Max, a bench go, a live look or a decision. **Every bench and contract-bench run needs Matt's go, one named test, `-q`** (CLAUDE.md); no `--changed`, announce first, run when Matt steps away (memory: bench steals focus), and batch bench runs per new codebox step then once per major feature (memory: batch bench runs). Without asking, only the mirror's own tests may run: `tests/run.sh -q tests/modules/cgl/test_cgl.py`, for the thing just changed. Nothing here edits `src/f_ks/`, `src/f_vf_fluid/` or their docs, tests or baselines (FR-014).

## Decisions: all CONFIRMED (Matt, 2026-11-27)

The Decisions table (D1 to D22) is in `spec.md` "Clarifications". Matt accepted every recommendation on 2026-11-27 (chat, no per-row discussion), so T001 to T005 are ticked. Reversals stay possible where a row names a test: D14 and D15 by T014 and T015, D10 by the live look at T042, ranges and defaults by T006, T007, T025 and the first bench; D20 stays a gate until T053. Defaults and ranges in the spec are placeholders until T006, T007 and the first bench.

## Expected source layout

```
src/f_cgl/{definition.py, gen_dft.py, codebox_seed.gen, codebox_pass.gen, codebox_dft_fx.gen,
           codebox_dft_fy.gen, codebox_dft_iy.gen, codebox_dft_ix.gen, codebox_spec.gen,
           codebox_nl.gen, codebox_enc.gen, codebox_encv.gen}
tests/modules/cgl/{cgl_mirror.py, test_cgl.py, bench_cgl.py, bench_cgl_module.py, bench_cgl_cost.py}
tests/records/spike_cgl_ranges.py      (T006 and T007, a record script like spike_ks_stability.py)
package/patchers/f_cgl.maxpat   docs/f-reference/f_cgl.md   package/help/f_cgl.maxhelp
src/f_modules/menu.py (entry)   README.md (Patches row, demo_cgl stub)
tests/contracts/bench_modules.py (BYPASS_EXPECT rows)   docs/f-reference/module-inventory.md (rows)
```

## Phase 0: Gates, reads, sweep, NumPy mirror (BLOCKING)

### Gates (Matt decides; each question has its recommendation in the spec)

- [x] T001 [MATT] [GATE D2, D3] Dial pair `c1` and `eps` (with `c3` derived, clamped to [-3, 2], ranges `c1` 0.5 to 4, `eps` -1.5 to +0.5), or raw (c1, c3). Recommendation: (c1, eps). Source for the evidence: `ideas/f_cgl.md` "Spike result" (offline, Claude). CONFIRMED (Matt, 2026-11-27, in chat: "take all your recommendations for all gates").
- [x] T002 [MATT] [GATE D4, D5, D6, D7] `scale` 50 to 200 default 200 at N = 256; `rate` 0 to 0.2 default 0.1, one step per frame; `reset` as `f_ks`, no warm start; `seed` menu Noise and Uniform. Recommendation as the spec; T006 and T007 refine the numbers. CONFIRMED (Matt, 2026-11-27, in chat: "take all your recommendations for all gates").
- [x] T003 [MATT] [GATE D8, D9, D10, D11, D12] Outputs: no texture inlet in v1; `view` menu (Hue+Luma, Phase, Amplitude, Gradient) with `twist` and `gain`; two outlets (look, `A` as a vecfield); no marks outlet in v1; no `atan2` (cosine palette). The vecfield-of-`A` choice (D10) is the one Claude is least sure Matt will like: it is not a gradient and its magnitude is near 1 almost everywhere. CONFIRMED (Matt, 2026-11-27, in chat: "take all your recommendations for all gates").
- [x] T004 [MATT] [GATE D13 to D17] Solver internals (complex packing and own `gen_dft.py`, co-rotating frame, merged Strang, containment and self-heal, mean mode not zeroed). Claude's recommendation stands unless Phase 0's equivalence tests (T014, T015) fail; Matt confirms or defers. CONFIRMED (Matt, 2026-11-27, in chat: "take all your recommendations for all gates").
- [x] T005 [MATT] [GATE D1, D18, D19, D20, D21, D22] Name and title; bypass values per outlet; render-size following; cost target set after the first bench (a gates row); menu category (`G-menu`, provisional); real GL not v1. CONFIRMED (Matt, 2026-11-27, in chat: "take all your recommendations for all gates").

### Range sweep (offline NumPy, extends the spike where it was silent)

The spike left these untested: other `N`, other `L`, `dt` above 0.2, nonrandom starts (`ideas/f_cgl.md` "Not tested at all").

- [x] T006 [GO] [CLAUDE] `tests/records/spike_cgl_ranges.py`: at N = 256 (the GPU grid), run the spike integrator (a `ideas/f_cgl_spike.py` port, citing it) over `L` in {50, 100, 200} x `dt` in {0.1, 0.2, 0.3, 0.4} x three points (a PT point near1 start: c1 = 2, eps = -0.4; a DT point white start: c1 = 2, c3 = -1; an `eps > 0` white-start point), seed 1, T = 300 each (36 runs). Record: finite or not, defect count, mean `|A|`, `act`, the regime label by the spike's rules. Settles `scale` and `rate` ranges and defaults (D4, D5) and whether `dt` has a ceiling. **Cost estimate to state before running** (inferred from the spike's 0.8 ms per step at 128 squared, about 4x at 256 squared, not measured): about 3 to 9 s per run on one core, a few minutes in all on 8 workers; scratch outputs go to a gitignored `scratch/experiments/cgl_phase0/`. Ask Matt for the go first; no re-run after a doc-only edit. RUN 2026-11-27 (Claude, offline NumPy float64, Matt's go; raw output `tests/records/cgl_ranges_20261127.log`, script `tests/records/spike_cgl_ranges.py`, 36 runs, 24 s wall on 8 workers, not Matt live). OBSERVED: all 36 runs finite, + and - defect counts equal at every sample, no `dt` ceiling up to 0.4 at T = 300. Amplitude bias from the splitting grows as dt squared: PT mean `|A|` 1.0008, 1.0033, 1.0074, 1.0133 at dt 0.1, 0.2, 0.3, 0.4 (L = 50), so 0.3% at 0.2 and 1.3% at 0.4. Defect counts follow area: the DT point (c1 2, c3 -1, white) gave about 9 to 12 defects at L = 50, 37 to 44 at L = 100, 148 to 157 at L = 200, with no trend in dt (one seed, counts noisy). The PT point (c1 2, eps -0.4, near1) was PT at all L and dt by T = 300 except one label flip at L = 50, dt 0.4 to 'uniform' with `act` 0.0019 against the 2e-3 threshold (a borderline label, not a regime change; inferred); `act` grows with L (about 0.0024, 0.005, 0.0105 at L = 50, 100, 200), so PT is quieter in small boxes (inferred: fewer unstable modes fit, k_min = 2 pi / L). The eps +0.5 white point kept 2 defects at L = 50 (static) and 18 (constant count, active amplitude) at L = 100, 62 to 70 at L = 200: bistable with uniform, as the spike found. EFFECT ON D4, D5: ranges stand (L 50 to 200 and dt up to 0.2 both worked; no ceiling found, so the dial top could be raised toward 0.4 at a cost of about 1% amplitude bias: Matt's call, D5 is not changed here). One seed per point, T = 300 only.
- [x] T007 [GO] [CLAUDE] In the same script: Uniform seed perturbation amplitude {0.05, 0.1, 0.2} at the PT points c1 = 1 (eps -0.2) and c1 = 2 (eps -0.3 and -0.4), dt 0.2, two seeds, T = 600, N = 128 for comparability with the spike (12 runs). Question: does a larger perturbation cut the slow PT start after `reset` (D6) without planting defects? Also the c1 and eps defaults for D3 from the spike's `runs_*.csv` (not in this checkout; the script re-derives them). Same go rule. RUN 2026-11-27 (same run and files; 18 runs, 6 s wall; the task text said 12, the 3 points x 3 amplitudes x 2 seeds are 18). OBSERVED: at all three points (c1, eps) = (1, -0.2), (2, -0.3), (2, -0.4) every run was PT at T = 600 with perturbation 0.05, 0.1 and 0.2, zero defects, mean `|A|` 0.9994 to 1.0026; a 0.2 perturbation planted no defects. **The question was not answered**: these points were already PT with 0.05 within T = 600, so the runs cannot show a faster onset (only the final window was measured, not time to onset). A follow-up needs the slow points (eps -0.1, where the spike stayed uniform to T = 2000) and an onset-time measure; not run. The c1 and eps defaults could not be re-derived (the spike's `runs_*.csv` is not in this checkout); T006 supports (c1 2, eps -1) as a defect-turbulence default from a white start at N = 256 and (c1 2, eps -0.4) as a PT preset from a uniform start.

### Reads (record the source in the line when done)

- [ ] T008 [CLAUDE] Read `jit-gen-codebox` `references/numerics-and-limits.md` (trig precision for a large angle, the statement budget, `log` and `sqrt` behavior), `vsynth-bpatcher` `SKILL.md` and `references/parameters-and-ui.md`, and `bench-test-authoring` `SKILL.md`.
- [ ] T009 [CLAUDE] Read `src/f_vf_fluid/` (`definition.py`, `gen_dft.py`, `codebox_spec.gen`) and `docs/f-reference/f_vf_fluid.md` to confirm the complex-pair packing and the template option for D13 (the spec labels it "not read" and "inferred"). Read `src/f_ks/gen_dft.py` and `tests/modules/ks/ks_mirror.py` as the shape for the mirror. Read `docs/f-reference/module-inventory.md` for the `f_ks` rows and neighbors; read `src/f_modules/menu.py` for where `f_ks` sits (D21).
- [ ] T010 [CLAUDE] Read `docs/f-reference/f_vf_prism.md` or another multi-outlet float32 generator doc (`f_chladni.md`, `f_quasi.md`) for the per-outlet bypass convention and `BYPASS_EXPECT` format; read `tests/contracts/bench_modules.py` (`BYPASS_EXPECT`, `INPUT_SIZE`).

### Mirror and tests (`tests/modules/cgl/`; expected values come from closed forms or the spike's observations, never from the mirror itself)

- [ ] T011 [CLAUDE] [US1] Write `tests/modules/cgl/cgl_mirror.py`: a stage-decomposed mirror in the `ks_mirror.py` shape, with a float64 path and a float32 stage path: `seed_state(mode)` (Noise: component std 0.5; Uniform: `1 + 0.05 noise`), `fwd_dft`, `spec_stage` (complex factor `exp((1 - k2) dt) exp(i (c3 - c1 k2) dt)`, no DC special case), `inv_dft_complex`, `cubic_step`, `nonlinear_stage` with containment (non-finite to 0, components clamped to +-4) and self-heal of an exact `(0, 0)` texel, `derive_c3(c1, eps)` with the clamp, `cgl_frame`. Plus a labeled port of the spike's lab-frame Strang integrator, `defects`, `phase_grad_rms`, `act` and the label rule (cite `ideas/f_cgl_spike.py`; copied, not imported, with one optional test that imports the spike by file path as a cross-check). No codebox, no `definition.py`.
- [ ] T012 [CLAUDE] [US1] [US2] Tests, linear stage: the spike's `linear_check` list (the eighth case replaced by (0.5, 1.0) as the spike did): measured growth rate of a plane perturbation vs the closed-form eigenvalue of `[[-(2 + k^2), c1 k^2], [-(c1 k^2 + 2 c3), -k^2]]`, **pass: absolute error below 1e-4** (spike: 1e-6 to 7e-5 in 7 of 8 cases); an **independent second route** for the eigenvalue (a finite-difference Jacobian of the linear plus cubic right-hand side at the uniform state for one `k`), since the spike's formula was hand-derived and only matched against its own integrator; the same rates measured in the co-rotating frame (a gauge change must not alter growth rates).
- [ ] T013 [CLAUDE] [US1] Tests, cubic step: against an RK4 integration of `dA/dt = -(1 + i c3)|A|^2 A` at small steps (**pass: 1e-8**), `|A|^2 -> |A|^2 / (1 + 2|A|^2 dt)`, phase shift `-(c3 / 2) ln(1 + 2|A|^2 dt)`, `A = 0` unchanged, a texel with `|A|` of 1 at `c3` 0 keeps its phase.
- [ ] T014 [CLAUDE] [US1] Tests, frame and splitting (D14, D15; both derived by hand, so these tests are their only support): (a) rotating frame times `exp(-i c3 t)` equals the lab-frame run to roundoff in float64 (pass 1e-10 over 200 steps), `|A|` and defect counts identical; (b) the merged scheme started from `L(-h) X0` equals the Strang mid-step state `P_n` to 1e-10, and the merged scheme from `X0` agrees with Strang statistically (defect count and mean `|A|` within the spike's seed-to-seed spread) at one DT and one PT point.
- [ ] T015 [CLAUDE] [US2] Tests, uniform state: `A = 1` in the rotating frame stays 1 to 1e-6 for 1000 steps at several (c1, c3); the k = 0 bin factor equals `exp(dt) exp(i c3 dt)` and is not zeroed; Uniform seed at `eps >= 0` (c1 = 1 to 4, `eps` 0.2 and 0) stays uniform to T = 600, defect-free (spike: uniform at all such points).
- [ ] T016 [CLAUDE] [US1] [US2] Tests, regimes, marked slow (run only with Matt's go; each is a few seconds to tens of seconds, inferred from the spike's 5 s per run at 128 squared): **(a)** equal + and - defect counts at every sample, several points, seeds 1 and 2, T = 100 to 600 (spike: all 308 runs); **(b)** conjugation symmetry `(c1, c3) -> (-c1, -c3)`: the run equals the conjugate field to roundoff (a closed form, not a spike number); **(c)** PT spot: Uniform, c1 = 1, eps = -0.2 (c3 = -1.2), T = 600: zero defects at every sample, mean `|A|` 0.97 to 1.00, `act` above 2e-3; **(d)** DT spots from a white start, T = 600, last 25%: defect count above 0 and at least 3 count changes at (c1, c3) = (1, -0.5), (0.5, -1.5), (0, -3), (0, 2); count 40 to 80 at (0, +2) and (0, -2) (spike 56 to 63, a loose band around two seeds, inferred); **(e)** KS link at one of the spike's five points, e.g. c1 = 2 and eps = -0.2: rescaled gradient-squared ratio 0.75 to 1.0 and rms wavenumber ratio 0.8 to 1.0 against 2D KS in the `f_ks` form (spike: 0.78 to 0.84 and 0.85 to 0.94 for the two quantities; the cause of the offset is untested, so these bands are loose on purpose).
- [ ] T017 [CLAUDE] [US3] [US4] Tests, encodes: the cosine palette `0.5 + 0.5 cos(phi - 2 pi j / 3)` at a grid of phases (independent, not from the mirror's own function); Amplitude `|A|`; Gradient of a plane wave `A = a exp(i k x)` equals `a^2 sin(k dx) / dx` for central differences (k below Nyquist); finite output at `A = 0` for every view; `twist` n multiplies the phase range by n; vecfield encode: `(0.6, -0.3)` to `(0.8, 0.35)`, `0` to exactly `(0.5, 0.5)`, components above 1 clamp; bypass values (look black A = 1, vecfield `(0.5, 0.5, 0.5, 1)`). Test names carry the story scenario (for example `US3-2`).
- [ ] T018 [CLAUDE] [US5] Tests, safety: Noise statistics (component std 0.5 within sampling error) and Uniform (mean 1, no exact zeros); the same `salt` gives the same field, a new `salt` a different one; a boundedness sweep over the dial extremes (`c1` and `eps` corners, the `c3` clamp active, `rate` 0 and the top of the range, both seeds, 300 frames): no non-finite texel, no component above the clamp; self-heal reseeds an all-zero state; float32 stage path vs float64 over 30 frames (pixel tolerance set at the first run, starts at 1e-4, inferred) and over 200 frames compared by statistics.
- [ ] T019 [CLAUDE] Phase 0 checkpoint: with Matt's go (one named test, `-q`) `tests/run.sh -q tests/modules/cgl/test_cgl.py` for the fast tests; the slow set of T016 on its own go. Record the tolerances in the test header; update the spec's Provenance (derived items now tested or not). **Verify**: test: `tests/modules/cgl/test_cgl.py` (mirror only). T001 to T005 answered or explicitly defaulted by Matt.

**Checkpoint (Block 1)**: mirror tests pass the spike's observations as regression targets; D14 and D15 either hold (tests T014) or are revised; ranges for D3 to D7 recorded from T006 and T007.

## Phase 1: Solver and Hue+Luma, end to end (MVP)

**Goal**: US1, US2 and US5 on the GPU: the solver chain, Noise and Uniform seeds, reset, bypass, one look outlet with Hue+Luma only.
**Independent Test**: the stages match the mirror; the real patcher seeds on load, grows structure and evolves.
**Verify**: test: `tests/modules/cgl/test_cgl.py`; bench: `tests/modules/cgl/bench_cgl.py` and `bench_cgl_module.py`; test: contract bench.

- [ ] T020 [CLAUDE] [US5] `src/f_cgl/definition.py` and `src/f_cgl/gen_dft.py`: the 10-stage chain of plan ADR-1 (one outlet for now), `source` archetype, `bypass_mode: "param"`, `draw_triggers` seed, pass, enc, the `f_ks` reset raw boxes with the `seed` mode send, `c3` derived and clamped in a patcher `expr` or by dial range (decide here, D3), `r dim` into `enc`. `gen_dft.py` is `f_ks`'s with a keep-complex option on the last inverse stage; the option defaults to the current behavior. Build with `build/py.sh build/build_patcher.py src/f_cgl/definition.py`; `tests/build/test_drift.py` is the check (needs Matt's go).
- [ ] T021 [CLAUDE] [US5] `codebox_seed.gen`: two decorrelated arithmetic-hash noises (no `sin()`), output R = n1, G = n2, Param `salt`. Header names its mirror function. Follow the `f_ks` seed header rules (scalars only, never name a variable `e` or `phi`).
- [ ] T022 [CLAUDE] [US5] `codebox_pass.gen`: hold or reseed (Params `reseed`, `mode`, `amp`), `switch()` selection, NaN guard `abs(x) < 1e30`, self-heal of an exact `(0, 0)` texel (D16).
- [ ] T023 [CLAUDE] [US1] `codebox_spec.gen` (Params `dt`, `L`, `c1`, `c3`: complex factor per bin, signed bin index from `floor(norm * N)`, angle reduced with `mod` before `cos` and `sin`, no DC special case) and `codebox_nl.gen` (exact cubic step with `log`, `cos`, `sin`, `sqrt`; containment; output R, G = `A`, B = 0, A = 1; `0 - ...` instead of unary minus).
- [ ] T024 [CLAUDE] [US1] `codebox_enc.gen` MVP: periodic 4-tap upsample of `A`, Hue+Luma only (cosine palette times `clamp(|A|)`), `bypass_gate`. Build, `test_drift.py` (Matt's go).
- [ ] T025 [MATT] [US1] Panel and first look: Matt opens `f_cgl` in Vsynth, looks at the default setting, the `c1` and `eps` sweep, `scale`, `rate`, and both seeds; settles the dial set, ranges and defaults (D2 to D7 numbers) and the panel split (`G-ui-density` open; `vsynth-bpatcher` widget-roles rules, name the rule that decides each control). Record the date; what he looked at must be named.
- [ ] T026 [MATT] [US1] [US2] Bench, with Matt's go (one named test, `-q`, announce first): `tests/modules/cgl/bench_cgl.py` written offline by Claude first (spec, nl and enc stages against the mirror, including the keep-complex `ix` stage and `spec` at a large angle; a frame-exact 30-frame host-sequenced run as `f_ks`'s T007), tolerance set and recorded at the first run. Batch the stages in one run per the bench-batching rule.
- [ ] T027 [MATT] [US5] `tests/modules/cgl/bench_cgl_module.py` (the real patcher: seeds on load, grows structure, evolves, outlet size follows the render size) and a `BYPASS_EXPECT` row (black A = 1) in `tests/contracts/bench_modules.py`; contract bench with Matt's go. Live look at the render-size following (`f_ks`'s T022 is the same open item).
- [ ] T028 [MATT] [US2] Live: from the Uniform seed near the line, does PT read as a KS-like texture with the Gradient view still absent? Record the date and what he saw (spec success criterion 5).

**Checkpoint (Block 2)**: stages match the mirror within the recorded tolerance; the patcher seeds and evolves; contract bench clean for this module; Matt's first look recorded.

## Phase 2: Views

**Goal**: US3: Phase, Amplitude, Gradient, `twist`, `gain`.
**Independent Test**: each view equals its closed form on a constructed field.
**Verify**: test: mirror closed forms (T017); bench: `enc` against the mirror at off-size render targets; manual: Matt looks at PT and DT in each view.

- [ ] T030 [CLAUDE] [US3] `codebox_enc.gen`: the `view` menu, `twist` (repeated complex multiplication, no `atan2`), `gain`, the Gradient view as `Im(conj(A) grad A)` with central differences and `dx = L / N`. Params `view`, `twist`, `gain`; `definition.py` controls. Rebuild; drift check (Matt's go).
- [ ] T031 [CLAUDE] [US3] Decide and record where Gradient is evaluated (at the 256 texels then upsampled, or at render size from the upsampled `A`): the first keeps `dx` exact and costs fewer reads; the second changes with render size. Default to the first; write the choice and the reason in the codebox header.
- [ ] T032 [MATT] [US3] Bench with Matt's go: `bench_cgl.py` rows for each view, the palette at a grid of phases, the plane-wave gradient, `A = 0` finite, off-size render targets. One run.
- [ ] T033 [GO] [US3] If Matt chooses exact HSV at T003 (D12 reversed), add `atan2(y, x + 1e-7)` with a bench row that feeds `A = 0` and checks for NaN (`jit-gen-codebox` rule 11). Skipped when the cosine palette stands.
- [ ] T034 [MATT] [US3] Live: each view on PT and DT; is Gradient the informative PT view the spike predicts (rms 0.01 to 0.14 in PT)? Is `twist` useful? Record date and findings.

**Checkpoint (Block 3)**: view closed forms match on the bench; Matt's look recorded.

## Phase 3: Vecfield outlet

**Goal**: US4.
**Independent Test**: `(0.6, -0.3)` encodes to `(0.8, 0.35)`; zero encodes to exactly neutral.
**Verify**: test: mirror closed forms (T017); bench: GPU against the mirror; test: contract bench `BYPASS_EXPECT` row for outlet 2; manual: patch into a consumer.

- [ ] T040 [CLAUDE] [US4] `codebox_encv.gen`: periodic 4-tap upsample of `A`, encode per `f_vecfield_type.md` (R, G = `0.5 + 0.5 clamp(A, -1, 1)`, B = 0.5, A = 1), `bypass_gate` to `(0.5, 0.5, 0.5, 1)`. `definition.py`: second outlet, second `draw_triggers` entry; `r dim` into it. Rebuild, drift check (Matt's go).
- [ ] T041 [MATT] [US4] Bench with Matt's go: encode closed forms against the mirror; contract bench: `BYPASS_EXPECT` row for outlet 2 (`{2: neutral vecfield}` in whatever form the file uses, read at T010).
- [ ] T042 [MATT] [US4] Live: `f_cgl` outlet 1 into `f_vf_warp` or `f_vf_advect`; does a swirl field with neutral cores drive a consumer in a useful way (spec D10's risk: magnitude near 1 nearly everywhere)? Record date and what he saw. If not useful, drop outlet 1 for v1 (revert D10).

**Checkpoint (Block 4)**: vecfield closed forms match; contract bench clean for both outlets.

## Phase 4: Docs, registration, release readiness

- [ ] T050 [CLAUDE] `docs/f-reference/f_cgl.md` from the shipped codeboxes, definition and the bench logs: the regime map in (c1, eps) with the spike as source (observed vs inferred), seed dependence, the `c3` clamp, the co-rotating frame, hue palette note, outlets, bypass values, cost (or "not measured"); add the module row and I/O row to `docs/f-reference/module-inventory.md`; add a "Last verified" row in `docs/INDEX.md` only if one is added for per-module docs (it lists them generically for `f_vf_resonate`).
- [ ] T051 [CLAUDE] Menu entry in `src/f_modules/menu.py` in the category decided at T005 (D21, `G-menu` provisional), `build/py.sh build/generate_menu.py` and `--check`; README Patches row (110 characters) and a `demo_cgl` `unbuilt` stub row under `## Demos`; `build/py.sh build/generate_launch.py` (CLAUDE.md). `test_launch` and `test_generate_menu` with Matt's go.
- [ ] T052 [CLAUDE] Helpfile `package/help/f_cgl.maxhelp` through the `f-helpfile` skill, written in a Claude session (CLAUDE.md "Helpfiles"); module box at its real footprint; the digest says what the module is for (a self-sustaining color pattern with defects, KS-like at the calm end).
- [ ] T053 [MATT] [GO] Cost bench `tests/modules/cgl/bench_cgl_cost.py`, with Matt's go, registered in `tests/lib/benchdeps.py`: ms per frame for the chain and per stage at 256 squared, active and bypassed, and the render-size encodes at 512 squared and 1080p. **Set the cost target afterwards (D20, a gates row)**; the orientation figure to compare is `f_ks` at 2.39 ms (its doc, bench).
- [ ] T054 [MATT] Run `module-preflight`; Part 2 (live helpfile look) is Matt's. With Matt's go, `tests/run.sh -q tests/build/test_gates.py`. Before closing, grep `.specify/gates.md`, `.specify/plan.md` and this file for `f_cgl` and reconcile all three (CLAUDE.md, Claims); `git diff --stat` shows nothing under `src/f_ks/` or `src/f_vf_fluid/` (FR-014).
- [ ] T055 [CLAUDE] Not v1, left unbuilt: Texture seed and the defect-marks outlet (User Story 6), real GL (D22). Add a gates row only if Matt wants them tracked.

## Dependencies and execution order

Phase 0 blocks everything. Within Phase 0 the gates T001 to T005 and the reads T008 to T010 are independent; T006 and T007 need Matt's go and inform T001, T002 and the mirror's defaults; T011 comes before T012 to T018; T014 and T015 are the tests that confirm or reverse D14 and D15 and so gate T023. Phase 1 blocks Phases 2 and 3; Phases 2 and 3 edit different stages and run one at a time. Phase 4 last.

**Parallel opportunities**: T008 to T010 (reads); T012 to T018 are different test groups in one file, so serial unless split into modules; T021 and T022 are different files.

## Implementation strategy

MVP first: Phase 0 and Phase 1, stop, and let Matt look at the color pattern and the PT start before adding views and the vecfield. The two risks that can reshape the plan cheaply are found offline in Phase 0: the frame and splitting equivalences (T014) and the range sweep (T006, T007). Nothing in this module changes a shipped one, so it can be cut at any checkpoint without cleanup.

## Notes

- Every number in the spec's Decisions is a placeholder until the sweep and the first bench exist.
- Chaotic runs are compared by statistics, never pixels, beyond a short horizon (`f_ks` bench precedent: 30 frames at 4.6e-7, 100 at 2.3e-6).
- Claims in this file about what the spike observed are per `ideas/f_cgl.md` "Spike result" (Claude offline, 2026-11-27); the raw runs were not in this checkout and were not re-read.
