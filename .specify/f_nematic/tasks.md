# Tasks: f_nematic

**Spec**: spec.md · **Plan**: plan.md · **Idea note**: ../../ideas/f_nematic.md · Created 2026-11-27 (Claude, offline). No module code yet.
**Build order**: sequential by phase; stop at each checkpoint. One phase or coherent group per turn (CLAUDE.md session rules).

Record format: date, who observed (offline Claude / live Matt), source (log path, commit).

**Gate convention for this list:** every gate N1 to N22 in the spec was **accepted by Matt wholesale in chat 2026-11-27** ("go with all your recommendations"; "take all your recommendations for nematic"), as recommended, no per-row discussion; Phase 0 findings can reopen one. Previously: unticked,
decision, Claude's recommendation in the spec. **Owner tags:** `CLAUDE` = offline, no Max;
`MATT` = needs Max, a bench go, a live look or a decision. **Every bench or contract-bench run needs Matt's go, one named test, `-q`; the bench takes focus,
so run it only when he steps away; no `--changed`.** Without asking, only the mirror's own tests may run:
`tests/run.sh -q tests/modules/nematic`, for the thing just changed. No test or bench was run for this kit.

## Decisions awaiting Matt (summary of spec N1 to N22, recommendation first)

| Gate | Recommendation | Status |
|---|---|---|
| N1 name | `f_nematic` | [x] accepted (Matt, wholesale in chat, 2026-11-27) |
| N2 to N4 levels | C is the module; A is a `source` mode (no cost saved); B no mode (the `zeta` low end) | [x] accepted (Matt, wholesale in chat, 2026-11-27) |
| N5, N6 dials | `zeta` 0 to 4, `lambda` -1 to 1, `gamma` after a sweep, `scale`, `rate`, `reset`, `source`, `look` | [x] accepted (Matt, wholesale in chat, 2026-11-27) |
| N7 seed | quench noise std 0.1 (uniform); no texture inlet in v1 | [x] accepted (Matt, wholesale in chat, 2026-11-27) |
| N8 step | one step per frame, no substeps, `dt_eff = min(rate, 0.2, 0.4/(zeta(1+abs(lambda))))` (ceiling lowered 0.35 to 0.2, Matt 2026-11-27) | [x] accepted (Matt, wholesale in chat, 2026-11-27) |
| N9 grid | 128 squared solver, `scale` = L 48 to 192, 256 the fallback | [x] accepted (Matt, wholesale in chat, 2026-11-27) |
| N10 float32 | float32 throughout; checked at the cap in Phase 0 | [x] accepted (Matt, wholesale in chat, 2026-11-27) |
| N11, N12 outlets | raw, packed, schlieren; no S outlet; flow vecfield deferred (US7) | [x] accepted (Matt, wholesale in chat, 2026-11-27) |
| N13 to N15 emission | spike recipe, trace 1, strength 1, look on A before C | [x] accepted wholesale 2026-11-27; **still inferred, Matt's live look owed in Phase 2 (T050 to T053)** |
| N16 DFT mapping | f_ks chain, 8 to 12 passes, gradient scheme chosen by the mirror | [x] accepted (Matt, wholesale in chat, 2026-11-27) |
| N17 to N19 | `bypass_gate`, neutral per outlet; `render_dim`; menu Patterns (provisional) | [x] accepted (Matt, wholesale in chat, 2026-11-27) |
| N20 `G-tensor-t3` | a new source for the live looks; no row cleared | [x] accepted (Matt, wholesale in chat, 2026-11-27) |
| N21 cost | no target before the first bench | [x] accepted (Matt, wholesale in chat, 2026-11-27) |
| N22 tiers, docs | as proposed | [x] accepted (Matt, wholesale in chat, 2026-11-27) |

## Expected source layout

```
src/f_nematic/{definition.py, codebox_seed.gen, codebox_pass.gen, codebox_dft_*.gen, codebox_flow.gen, codebox_rhs.gen, codebox_upd.gen, codebox_enc.gen}
tests/modules/nematic/{nematic_mirror.py, test_nematic.py, bench_nematic.py, bench_nematic_module.py}
package/patchers/f_nematic.maxpat   docs/f-reference/f_nematic.md   package/help/f_nematic.maxhelp
src/f_modules/menu.py (entry)   README.md (Patches row, demo_nematic stub)   tests/contracts/bench_modules.py (BYPASS_EXPECT rows)
```

## Phase 0: reads, mirror, measurements (BLOCKING; offline)

**Goal**: the spike becomes a tested mirror; R1 and the cap rule are measured before any build. CLAUDE (all of it).
**Verify**: test: `tests/modules/nematic/test_nematic.py` (mirror only; none exists yet).

Reads (record the source in the line when done):

- [ ] T001 CLAUDE Read `skills/vsynth-bpatcher/SKILL.md` (archetype `source`, `render_dim`, bypass, outlets) and `skills/jit-gen-codebox/SKILL.md` with `references/numerics-and-limits.md` and `sampling.md` (atan2 NaN, `nearest()`, `boundmode`, statement budget).
- [x] T002 DONE 2026-11-27 (Claude, offline): `src/f_vf_fluid/gen_dft.py` has `N = 256` as a module constant substituted into a template (`N = {n};`, loop bound), and asserts the literal appears exactly twice per file; `src/f_ks/gen_dft.py` re-renders fluid's template and asserts its CODE lines are identical to fluid's. So **N = 128 is not a flag: Phase 3 needs a nematic generator that sets N itself** (it cannot reuse f_ks's identical-lines assert). Non-adjacent stage reads in one frame: not checked (open, Phase 3). ORIGINAL: CLAUDE Read `src/f_ks/gen_dft.py`: can it emit N = 128; how the packing carries two complex fields; and check whether a later stage can read a non-adjacent earlier stage's texture in one frame (plan ADR-3 open reads). Record the answer here.
- [ ] T003 CLAUDE Read `src/f_vf_fluid/codebox_adv.gen` and `codebox_enc.gen` (periodic 4-tap, content gate) and `docs/f-reference/f_vecfield_type.md` (only for US7).
- [ ] T004 CLAUDE Read `docs/f-reference/f_tf_hatch.md`, `f_tf_glyph.md`, `f_tf_aniso_blur.md` in full (not grepped) for how each decodes the raw tensor and what they do at coherence 0 and trace 1 (N13, N14 stay inferred until Matt's look).
- [x] T005 DONE 2026-11-27 (Claude, offline; partial): read `tests/modules/ks/test_ks.py` head and tail, `ks_mirror.py` head, `tests/run.sh`, `tests/_log.sh` (PYTHONPATH includes every `tests/modules/*/`), `tests/lib/harness.py` (`check`, `note`, `run`, `slow`). `tests/lib/benchdeps.py` not read. ORIGINAL: CLAUDE Read `tests/modules/ks/ks_mirror.py` and `test_ks.py` for the mirror and test layout to copy; `tests/lib/benchdeps.py` for bench registration.

Mirror and tests (expected values from the spec's closed forms or the spike's numbers, never from the mirror itself; each test docstring names its story, for example `US1-1`; tolerances in the test header):

- [x] T020 DONE 2026-11-27 (Claude, offline): `tests/modules/nematic/nematic_mirror.py` (spike integrators with `dx` as an argument; both gradient schemes; test-only level B; seeds; containment; cap rule; emission; schlieren; level A). 17/17 via `tests/run.sh -q tests/modules/nematic/test_nematic.py`, `tests/logs/20261127-151135-offline.log`. ORIGINAL: [US2] CLAUDE Create `tests/modules/nematic/nematic_mirror.py` from `ideas/f_nematic_spike.py`: the simulator class (`step_C`, `flow_field`, `energy`, `winding`, `defect_counts`), a **test-only** level B integrator (`step_B`, not shipped, N3), float32 and float64, and the **two gradient schemes** of plan ADR-3 (spectral as the spike; real-space central differences). Hard-wrap at 100.
- [x] T021 DONE 2026-11-27 (Claude, offline; `tests/logs/20261127-151135-offline.log`): `test_equal_defect_counts_and_level_b_settles`: equal counts at every record for a C run and for level B seeds 0, 1, 2 at 128 squared (T = 1000, dt 0.5); all three B runs end at 0 defects, S = 1. ORIGINAL: [US2] CLAUDE Test equal counts: at every record of a C run and a B run, +1/2 count equals -1/2 count (spike: equal at all 27 runs, claim 1). Short runs only in the default suite; long runs gated by an environment flag.
- [x] T022 DONE 2026-11-27 (Claude, offline; `tests/logs/20261127-151135-offline.log`): emission hand cases (director 0 and 45 degrees), round trip on a developed state (trace 1, coherence = min(S,1) 1e-9, axis error 1e-9, psd, packed A = S, packed axis 1e-6), float32 1e-5, q = 0 and |q| > 1 cases. The packed algebra `(cos 2t, sin 2t) = -q/S` (plan ADR-1) holds in the mirror. ORIGINAL: [US1] CLAUDE Test the emission: `J = 1/2 [[1 - c1, -c2], [-c2, 1 + c1]]` decodes with the documented raw decode to trace 1, coherence = min(S,1), dominant eigenvector at director + 90 degrees; packed from `(-q1, -q2)/(S + 1e-7)` equals packed from the eigen-decomposition (plan ADR-1); positive semi-definite after the clamp; no NaN at |q| = 0. Float64 tolerance 1e-12; float32 starting point 1e-5 (inferred). Spike reference: 3e-16 and 4e-16 rad.
- [x] T023 Measured 2026-11-27 (Claude, offline, `tests/modules/nematic/measure_phase0.py`, stages `r1`; raw log copy in the shared notes folder `nematic_phase0_measure_20261127.log`, JSON in gitignored `scratch/experiments/nematic_phase0/`). Findings in "Phase 0 findings" below. ORIGINAL: [US2] CLAUDE **R1:** run the mirror at the shipped step (0.35, then the cap rule) from a developed state at zeta 2, lambda 0, 128 squared dx 0.5, T = 600 time units, seeds 0 to 2, in float32; record the defect band, S, |q|max and whether the population is sustained (spike's band at dt 0.05: 34 to 66). **Estimate first (CLAUDE.md, offline NumPy so no `claude -p` cost):** about 0.8 ms per step times about 1700 steps times 3 seeds is about 4 s of compute plus the developed-state warm-up. Record in this file; if the population decays or blows up, the cap rule (N8) is lowered and the spec's N8 row is updated.
- [x] T024 DONE 2026-11-27 (Claude, offline; `tests/logs/20261127-151135-offline.log`): passive control from this mirror's developed state (52 defects) is 0 at t = 100 and t = 300 (spike: 46 to 4). Symmetry `(q, zeta, lambda)` to `(-q, -zeta, -lambda)` gives `q' -> -q'` to 1e-12 for both gradient schemes: **the inferred symmetry of spec N6 holds** (as an identity of the scheme; not a physical-statistics test). ORIGINAL: [US3] CLAUDE Test the passive control and the symmetry: `zeta` 0 from a developed state falls below a quarter of its count by t = 100 and does not recover by t = 300 (spike 46 to 4, claim 7); and `(zeta, lambda, q)` against `(-zeta, -lambda, -q)` evolve to equal fields (inferred symmetry, N6; if it fails the dial's sign choice is reopened).
- [x] T025 Measured 2026-11-27 (Claude, offline, `tests/modules/nematic/measure_phase0.py`, stages `seed`; raw log copy in the shared notes folder `nematic_phase0_measure_20261127.log`, JSON in gitignored `scratch/experiments/nematic_phase0/`). Findings in "Phase 0 findings" below. ORIGINAL: [US3] CLAUDE Test seed independence: uniform noise std 0.1 against Gaussian sigma 0.1 give statistically similar defect counts (spike used Gaussian; N7 inferred equivalence). Report the difference, do not force a pass.
- [x] T026 Measured 2026-11-27 (Claude, offline, `tests/modules/nematic/measure_phase0.py`, stages `cap` and `gamma`; raw log copy in the shared notes folder `nematic_phase0_measure_20261127.log`, JSON in gitignored `scratch/experiments/nematic_phase0/`). Findings in "Phase 0 findings" below. ORIGINAL: [US3] CLAUDE Cap rule: scan dt over a (zeta, lambda) grid (zeta 0.5, 1, 2, 4; lambda -1, 0, 1) at 128 squared, float32, using the spike's "usable" definition (defect count within 30 percent of the dt 0.02 run over 60 time units); compare with `dt_eff = min(rate, 0.35, 0.4/(zeta(1 + |lambda|)))` and with both gradient schemes of ADR-3. Record the table; set `c` from it (N8) and decide scheme (a) or (b). The `gamma` sweep (0.05, 0.1, 0.3, 1) with the defect density and `u_rms` goes in the same task (N5).
- [x] T027 Measured 2026-11-27 (Claude, offline, `tests/modules/nematic/measure_phase0.py`, stages `dx`; raw log copy in the shared notes folder `nematic_phase0_measure_20261127.log`, JSON in gitignored `scratch/experiments/nematic_phase0/`). Findings in "Phase 0 findings" below. ORIGINAL: [US3] CLAUDE Test dx and float32: dx 0.375, 0.5, 1.0, 1.5 at 128 squared, zeta 2, bounded and sustained at the capped dt (spike tested 0.5 to 2 at dt 0.05; below 0.5 untested, N9, claim 12); float32 against float64 at the cap (N10). Set the `scale` range from it.
- [x] T028 DONE 2026-11-27 (Claude, offline; `tests/logs/20261127-151135-offline.log`): level A closed form and winding (+1 and -1 at the two defects, zero interior charge, S small at cores), schlieren equals S^2 sin^2(2(phi - pol)). ORIGINAL: [US4] CLAUDE Test level A closed form: `phi = theta0 + sum s_i atan2(...)`, winding of `2 phi` is +/- 1 at each defect, zero net charge for pairs, core profile `tanh(r/r_core)` goes to 0 at the core; plus the schlieren polynomial `(c2 cos 2p - c1 sin 2p)^2` (US5, spike's fig3) and its zeros (director parallel to the polarizer, `q` = 0).
- [x] T029 DONE 2026-11-27 (Claude, offline; `tests/logs/20261127-151135-offline.log`): containment, self-heal of exact zeros, q = 0 fixed point, seed statistics (std 0.1 both shapes). ORIGINAL: [US6] CLAUDE Test containment: an injected NaN or Inf texel and an all-zero state are reseeded or zapped; `q = 0` is a fixed point of the unreseeded step (inferred from the equation).

### Phase 0 findings (2026-11-27, Claude offline, NumPy mirror; observed in NumPy, nothing in Max or on a GPU)

All runs 128 squared, dx 0.5 unless stated, zeta 2, lambda 0, single seeds as stated. Counts are defect totals.

- **R1 answered (T023): sustained at the shipped step.** Float32, T = 600, seeds 0 to 2, band after t = 100: dt 0.35 mean 68.0 / 68.6 / 68.9 (min 46, max 86); dt 0.2 mean 60.3 / 58.9 / 59.1; dt 0.05 (reference) 53.8 / 50.9 / 52.3. No blow-up, + and - counts equal at every record. **The count drifts up with dt** (about +25 to 30 percent at 0.35, +12 to 15 percent at 0.2, against dt 0.05) and S_late 0.81 / 0.79 / 0.77: the pattern is alive but not step-converged, as the spike's 30 percent "usable" criterion already allowed.
- **N8 ceiling: DECIDED by Matt 2026-11-27, lowered to 0.2 (mirror `DT_CAP` and test updated, see below). Original finding:** the containment clamp (limit 1.5 per component) is **hit** at dt 0.35 (|q|max 1.5 in all 3 seeds) and nearly at dt 0.2 (1.30 to 1.50); at dt 0.1 |q|max is 1.03 to 1.07, at dt 0.05 1.005. So the clamp is not an inert backstop at the confirmed ceiling. The emission clamp to |q| <= 1 hides it visually, but the state overshoots. Options: lower `DT_CAP` from 0.35 to about 0.2 (zeta 2 already gets 0.2 from the rule), or raise the clamp limit and accept the overshoot. Recommendation: lower the ceiling to 0.2 (cost: slower pattern per frame at low activity).
- **Cap rule (T026), spike's usable-dt method, float64, one developed state per cell:** the rule `min(rate, 0.35, 0.4/(zeta(1+|lambda|)))` was **at or under the usable dt in all 24 cells** (zeta 0.5, 1, 2, 4 x lambda -1, 0, 1 x both schemes). Tightest: zeta 4, lambda -1: usable 0.05 = rule 0.05 (both schemes); zeta 2, lambda -1: usable 0.25 (spectral) / 0.18 (fd) against rule 0.10; zeta 4, lambda 0: 0.12 against 0.10. Generous for lambda +1 (zeta 4: usable 0.25 / 0.18 against 0.05; zeta 2: 0.5 against 0.1). **Observation:** the `(1 + |lambda|)` factor is needed only for negative lambda at positive zeta; `0.4/(zeta (1 + max(0, -lambda)))` would also sit under every usable value (zeta 4, lambda 1: 0.10 against 0.18 to 0.25; zeta 2, lambda 1: 0.20 against 0.5). Single seed, single state: the usable value jumps between ladder steps, so treat as indicative. `c` stays 0.4 (provisional).
- **Scheme (a) spectral against (b) central-difference gradients (T026):** usable dt agrees within one ladder step in 23 of 24 cells (zeta 0.5, lambda 0: 1.0 against 2.0), reference counts agree within noise (some cells differ by more, e.g. zeta 1, lambda 1: 11 against 19.6 counts on small totals). **Stability is not a reason to prefer (a)**; defect statistics over long runs were not compared (not done). (b) saves 2 to 4 DFT passes (plan ADR-3). Decision stays: build (a), keep (b) as a measured saver; a long-run statistics comparison is a Phase 3 mirror task if cost forces (b).
- **Seed shape (T025):** uniform against Gaussian noise (std 0.1), dt 0.2, T = 300, seeds 0 to 2: late means 59.3 / 62.0 / 59.6 against 56.5 / 61.3 / 58.2. No difference beyond noise: **N7's uniform seed is fine.** (The script's `t_half` column is meaningless, counts noise defects at t = 0; ignore it.)
- **dx and float32 (T027):** dx 0.375, 0.5, 1.0, 1.5 (L 48, 64, 128, 192 at N = 128), dt 0.2 and 0.1: all bounded and sustained; defects per 100 core areas 1.34 to 1.54 (rising slowly with dx, as the spike); means 31, 56, 237, 567 defects at dt 0.2. **The dial range L 48 to 192 holds** (dx below 0.5 now tested down to 0.375 at both steps). Note the density: L 192 is about 550 defects in the frame, very dense. Float32 against float64 at dt 0.2 from a developed state, T = 300: late mean 57.9 against 59.9, S 0.791 against 0.795, bounded (qmax 1.40 against 1.27): **agree in the mirror** (FFT arithmetic is still float64; GPU untested).
- **gamma (N5 sweep):** zeta 2, dt 0.2 / 0.1, late mean count (u_rms): gamma 0.05: 65.2 / 60.6 (2.15 / 1.95); 0.1: 55.6 / 53.4 (1.75 / 1.61); 0.3: 47.5 / 43.9 (1.02 / 0.95); 1.0: 20.6 / 24.9 (0.44 / 0.42), S_late 0.89 at gamma 1. All sustained and bounded. `gamma` is a real "look" dial (flow screening, defect density falls and order rises with it), and 0.05 to 1 stays alive at zeta 2. At gamma 0.05 and dt 0.2 the clamp is hit (qmax 1.5), so the cap should shrink with small gamma if that end ships. Whether `gamma` ships as a dial stays Matt's look (T072).
- **Spec and doc points still open or not done this turn:** reads T001, T003, T004 (skills, fluid enc/adv, hatch/glyph/aniso_blur docs in full) were not done; core speeds and the spike's other statistics (tracking, Lyapunov) were not reproduced; long-run cap statistics at dt 0.35 in float32 beyond T = 600 not run. The Phase 0 checkpoint below is therefore **met for the mirror and measurements, not for the reads**.

**Checkpoint (Block 1)** (mirror and measurements met 2026-11-27, reads T001, T003, T004 outstanding): `tests/run.sh -q tests/modules/nematic` passes T021 to T029; R1 answered (T023); cap constant `c`, scheme (a)/(b), `gamma`, `scale` range and `strength` handling recorded here as findings; N1 to N22 still Matt's.
**Verify**: test: `tests/modules/nematic/test_nematic.py` (mirror only).

## Phase 1: Level A end to end (the cheap first module step) 🎯

**Goal**: a patcher whose render stage emits the three outlets from an analytic field, with the shared emission and bypass, no solver. Needs N2 and N11 confirmed.
**Independent Test**: the A field's raw tensor decodes to the expected eigenstructure on the GPU.
**Verify**: test: the mirror tests above; bench: `tests/modules/nematic/bench_nematic.py` GPU render stage against the mirror (MATT's go); test: contract bench rows (MATT's go).

- [x] T030 [US4] CLAUDE DONE 2026-11-27 (Claude, offline): `src/f_nematic/codebox_enc.gen`, level A render stage and the shared emission (raw, packed, schlieren, bypass neutrals); about 45 statements counted by eye (budget 250 per function, skill figure, not re-measured); not compiled on the GPU yet. Mirror: `kinematic_render`, `encode_outlets` (18/18, `tests/logs/20261127-152521-offline.log`). ORIGINAL: Write `src/f_nematic/codebox_enc.gen`: periodic 4-tap read of the state (unused in A), `source` branch to analytic `q`, clamp, emission of the three outlets, `bypass_gate` neutral values. Count statements by eye and say so (budget 250 per function, skill figure).
- [x] T031 [US4] CLAUDE DONE 2026-11-27 (Claude, offline): `src/f_nematic/definition.py` (archetype `source`, single codebox, `render_dim`, Params `defects` (default 2), `orbit`, `look`, internal `ph`, `bypass_gate`, `width`, `height`; clock raw boxes as f_quasi; outlets typed tensor so the tie-bar dots are amber); `build/py.sh build/build_patcher.py` wrote `package/patchers/f_nematic.maxpat` (41 boxes, 36 lines, pix has 3 outlets plus dumpout, no missing ids); `build/drift.py -v f_nematic` reproduces exactly; `test_drift.py` 16/16, `test_generate_menu.py` 14/14, `test_launch.py` 8/8 (`tests/logs/20261127-152521-offline.log`). Not opened in Max. First build had two faults the offline checks caught and I fixed: a title-bar `signal_type` (retired) and a dial default 2 against codebox 1. ORIGINAL: Write `src/f_nematic/definition.py` (archetype `source`, `render_dim`, Params `source`, `defects`, `orbit`, `look`, `bypass`, `bypass_gate`; no solver stages yet) and build with `build/py.sh build/build_patcher.py src/f_nematic/definition.py`; `tests/build/test_drift.py` (MATT's go). Check the phase accumulator against `f_lfo`'s mechanism (plan ADR-2).
- [x] T032 CLAUDE DONE 2026-11-27 (Claude, offline): menu entry `Nematic` (tensor kind `T`) under Patterns in `src/f_modules/menu.py`, `generate_menu.py` wrote and `--check` up to date; README Patches row (107 characters, marked Unverified) and `demo_nematic` unbuilt stub row; `generate_launch.py` wrote `f_Launch` (67 modules, 13 marked). `tests/contracts/test_module_contracts.py` lists no issue for f_nematic (it still fails as a whole on f_a_decorrelate, f_a_purr, f_util_vary_row and f_wavetable, which are not this module's). Not opened in Max. ORIGINAL: Menu entry in `src/f_modules/menu.py` (Patterns, provisional, N19), `build/py.sh build/generate_menu.py`, README Patches row (110 chars, mark Unverified) and the `demo_nematic` unbuilt stub row, `build/py.sh build/generate_launch.py`.
- [x] T033 [US4] MATT RUN 2026-11-27 (Claude ran, Matt's go; `tests/logs/20261127-153236-bench.log`, Max 9.2.0): 5/5. The codebox compiles clean and all three outlets match the mirror: raw 3.5e-7 / 8.0e-7 / 2.2e-6 (one, two, four pairs), packed R,G 1.0e-6 / 8.2e-6 / 1.5e-5 (S > 0.1), packed A 5.7e-7 to 4.5e-6, schlieren 7.5e-7 to 4.1e-6; the GPU raw decodes to trace 1 (3e-8), coherence = S (1.9e-6) and the structure axis equal to the director (3.8e-6 rad); bypass exact on all three; ph 0.25 and 1.25 identical to 1.3e-5. The starting tolerances (1e-3, 2e-3) are about 100 to 1000 times looser than the observed errors and can be tightened. Float32 trig on the GPU is not a limit for level A. WRITTEN 2026-11-27 (Claude, offline; 5 tests: compile and three outlets, outlets against mirror at three cases, GPU raw decodes to the director, bypass exact, ph wrap; registered in `tests/lib/benchdeps.py`; syntax checked only, NOT RUN, tolerances inferred). OWED: needs Matt's go, one named test, `-q`, Max in the foreground. ORIGINAL: Write `tests/modules/nematic/bench_nematic.py` (CLAUDE writes it offline) and run it with Matt's go: A render stage against the mirror, per outlet. Record the log path.
- [x] T034 [US6] MATT DONE 2026-11-27 (Claude ran, Matt's go; `tests/logs/20261127-153518-bench.log`, `BENCH_MODULES=f_nematic`): after the branch was merged into main the module loads, outlets 1 to 3 produce frames and bypass matches the row on all three; one real fault found and fixed: the `source` archetype wires `r draw` to the codebox's second inlet and Max gives a codebox only the inlets it references, so the module reported 'patchcord inlet out of range' until `codebox_enc.gen` read `in2` (times 0); `bench_nematic.py` now passes two inputs and is 5/5 again. EARLIER ATTEMPT (kept): PARTLY DONE: the `BYPASS_EXPECT` row for f_nematic is added to `tests/contracts/bench_modules.py` (raw (0, 0.5, 0, 1), packed (0.5, 0.5, 0, 0), schlieren black A = 1; no `INPUT_SIZE` entry: the const expectations skip the shape check, as f_ks). The live contract run (`BENCH_MODULES=f_nematic`, Matt's go, `tests/logs/20261127-153334-bench.log`) could NOT test the module: it reported 'error loading patcher f_nematic.maxpat', 'patchcord inlet/outlet out of range', no frames, no `defects`/`look` attribute. **Cause (inferred, strongly supported):** Max's package `~/Documents/Max 9/Packages/f_` is a symlink to `/Users/matt/Github/f_/package` (the main checkout, `ls -l` read 2026-11-27) and `package/patchers/f_nematic.maxpat` does not exist there yet (main at b27491e merged Phase 0 only), so the bpatcher loads as an empty box. **Rerun after the Phase 1 branch is merged into main**; until then T034 is not verified. ORIGINAL: Add `BYPASS_EXPECT` rows (raw (0, 0.5, 0, 1), packed (0.5, 0.5, 0, 0), schlieren black A = 1) and an `INPUT_SIZE` entry to `tests/contracts/bench_modules.py`; run the contract bench with Matt's go (it fails as a whole on the audio modules today per `f_vf_resonate` T035; judge only this module's rows).

**Checkpoint (Block 2)**: outlets match the mirror within the recorded tolerance; contract rows pass.

## Phase 2: Consumer looks on level A (gate for the emission convention)

**Goal**: settle Q1, Q3, Q4 before paying for C. **All MATT (live, Max).**
**Verify**: manual: `f_tf_hatch`, `f_tf_glyph`, `f_tf_aniso_blur` on outlet 0.

- [x] T050 [US1] MATT DONE 2026-11-27 (live, Matt: "Strokes run along the director"; which consumer, the settings and whether `angle_offset` was 0 were not given, per his message): the emission convention of N13 holds for the stroke direction, no sign flip. T051 to T053 (glyph, aniso_blur, cores, packed and axisflow, schlieren) were not reported and stay open. ORIGINAL: `f_nematic` (Kinematic) raw outlet into `f_tf_hatch`: do strokes follow the director with `angle_offset` 0? Record date and settings. If across, flip the sign in `codebox_enc.gen` (one place) and rebuild.
- [ ] T051 [US1] MATT Into `f_tf_glyph`: glyphs aligned with the director? Cores: round glyphs (trace 1) or dropped (trace S)? Answers N14 and Q3.
- [ ] T052 [US1] MATT Into `f_tf_aniso_blur` with a source texture, consumer `strength` set to 1 (N14): blurs along the director? Does the strength pairing note hold?
- [ ] T053 MATT Cores as feature or flaw (Q4); packed outlet into `f_vf_split` and `f_tf_axisflow` once, to see the type story hold. Record in this file and update N13 to N15.

**Checkpoint (Block 3)**: convention confirmed or changed; N13 to N15 answered by Matt.

## Phase 3: The solver (level C)

**Goal**: US2 on the GPU. Needs N8, N9, N16 confirmed and Phase 0's findings. Each codebox stage is checked against the mirror on the GPU, one stage at a time.
**Independent Test**: the stage chain's one-frame output equals the mirror's `step_C` within the recorded tolerance, and a module run keeps the defect population alive.
**Verify**: test: mirror tests; bench: `bench_nematic.py` stage rows (MATT's go); manual: Matt watches 10 minutes (Phase 5).

- [x] T060 [US2] CLAUDE DONE 2026-11-27 (Claude, offline): `src/f_nematic/gen_dft.py` renders f_vf_fluid's DFT template at N = 128 (its N is a module global read at call time; f_ks's generator cannot be reused, it asserts fluid's 256) and asserts the CODE lines equal fluid's 256 rendering with 256 replaced by 128; wrote `codebox_dft_{fx,fy,iy,ix}.gen`. `codebox_seed.gen` (two hashes, 128), `codebox_pass.gen` (hold / reseed / zero self-heal; uniform noise std 0.1). State packing `(q1, 0, q2, 0)` is the DFT template's two-field layout. Not compiled on the GPU yet. ORIGINAL: Generate the DFT stages with `gen_dft.py` at the solver size (T002 says whether N = 128 is supported; else 256) and write `codebox_seed.gen`, `codebox_pass.gen` (ADR-4; zero self-heal) copying f_ks's with the two-component state.
- [x] T061 [US2] CLAUDE DONE 2026-11-27 (Claude, offline): `codebox_flow.gen` (Stokes flow per bin, operator wavenumbers zeroed at Nyquist as f_vf_fluid, full k^2 in the denominator) and `codebox_rhs.gen` (advection, corotation, strain, Landau by periodic central differences). **Scheme decision (T026 follow-up, `measure_phase0.py scheme`, 3 seeds, T = 600, dt 0.2, float64): gradients by central differences of u (plan ADR-3 (b)) give defect means 56.8 / 59.0 / 56.7 against the spectral gradients' 57.9 / 60.2 / 58.4, S_late 0.797 / 0.793 / 0.795 against 0.797 / 0.791 / 0.792, u_rms within 6 percent: equal within noise, so (b) is built (8 DFT passes instead of 12), a change from the plan's build-(a)-first order decided on that evidence.** **Design points found while writing it:** `rhs` cannot take q from `pass` by a cord fan-out (Max fires a fan-out in an order that is not guaranteed, so rhs could pair this frame's u with last frame's q); it reads the `hold` and `seed` textures and re-resolves the state exactly as `pass` does. `rhs` outputs q + dt rhs, so `upd` is just the per-bin factor 1/(1 + dt k^2) and needs no saved q hat (same fan-out reason). Mirror stage functions and 3 tests (21/21, `tests/logs/20261127-154716-offline.log`): chain equals `step_C(fd)` to 1e-4, stage closed forms, 300 chain steps alive with equal counts. ORIGINAL: Write `codebox_flow.gen` (per-bin Stokes force, projection with Nyquist-zeroed operator wavenumbers as `f_vf_fluid/codebox_spec.gen`, divide by `gamma + eta k^2`, gradient hats; the number of parallel stages per T026's choice of scheme) and `codebox_rhs.gen` (advection by central differences with `wrap()` indices, corotation, strain, Landau term).
- [x] T062 [US2] CLAUDE DONE 2026-11-27 (Claude, offline): `codebox_upd.gen`, `codebox_nl.gen`; `codebox_enc.gen` now reads the state (periodic bilinear of q before emission) and a `source` Param (Active / Kinematic); `definition.py` is the 16-stage chain (hold, seed, pass, fx, fy, flow, iy, ix, rhs, fx2, fy2, upd, iy2, ix2, nl, enc), dials `zeta`, `align`, `gamma` (0.1 to 1: the Phase 0 clamp-hit at 0.05 sets the floor), `scale` (L 48 to 192), `rate` (0 to 0.2, Matt's ceiling), `defects`, `orbit`, `look`, `source` text button, reset logic (button, message, load, `reseed` held three draw bangs, `salt` counter) and the orbit clock; panel 190 x 150, builder grid, no overrides. `build_patcher.py` wrote the patcher (94 boxes, 106 lines, 15 solver pix + enc, no missing ids), `drift.py -v f_nematic` reproduces exactly, `generate_menu.py` rewritten (panel size), `test_drift` 16/16, `test_generate_menu` 14/14, `test_launch` 8/8, offline contract test lists no f_nematic issue (`tests/logs/20261127-154716-offline.log`). Not opened in Max, not compiled on the GPU. ORIGINAL: Write `codebox_upd.gen` (per-bin semi-implicit update, containment, ADR-5) and update `definition.py`: the stages, the feedback edge, the `source` menu to select. Rebuild; `test_drift.py` with Matt's go.
- [ ] T063 [US2] MATT `bench_nematic.py` extended 2026-11-27 (Claude, offline; stage rows for the DFT stages, flow, rhs incl. reseed and zero heal, upd, nl, pass, seed statistics, and 12 host-sequenced chain frames against `step_chain`); syntax checked only, NOT RUN. OWED: Matt's go. ORIGINAL: Extend `bench_nematic.py` with per-stage rows (flow, rhs, upd, whole step) against the mirror; run with Matt's go; log path. Include a float32 `nearest()` index probe if a stage reads at integer indices (`f_tensor_type.md` rule 6b for sampled reads).
- [ ] T064 [US2] MATT Module bench `bench_nematic_module.py` (seeds on load, a pattern develops within seconds, evolves, equal-sign defect counts if a readback count is feasible): run with Matt's go.

**Checkpoint (Block 4)**: stage rows match the mirror; the module develops a pattern and keeps moving.

## Phase 4: Dials, cap, reset

**Goal**: US3.
**Verify**: test: mirror dial sweep; bench: GPU extremes; manual: Matt's feel.

- [ ] T070 [US3] CLAUDE Add Params `zeta`, `lambda`, `gamma` (if T026 keeps it), `scale`, `rate` with the cap computed in the patcher (ADR-4); ranges from T026 and T027; `reset` logic as f_ks; panel provisional (`G-ui-density`).
- [ ] T071 [US3] MATT Bench: boundedness at dial extremes (all combinations of the ends of `zeta`, `lambda`, `scale`, `rate`) on the GPU; the cap in force; no non-finite texel. Matt's go.
- [ ] T072 [US3] MATT Live: the dials' feel and ranges, defect density against `zeta`, `scale` look at 1080p (decides N9's 128 against 256).

**Checkpoint (Block 5)**: no extreme produces a non-finite texel; ranges judged.

## Phase 5: Consumer looks on level C

**All MATT (live).**
**Verify**: manual.

- [ ] T080 [US2] MATT 10-minute watch: the pattern keeps moving; defects nucleate and annihilate; no freeze (spec success criterion 4). Record date.
- [ ] T081 [US1] MATT Raw outlet into `f_tf_hatch`, `f_tf_glyph`, `f_tf_aniso_blur`, `f_tf_smooth` (the temporal consumer) on the living field; packed into `f_tf_axisflow` then `f_vf_advect`. Record in this file which looks settle any `G-tensor-t3` item (N20): Matt names them; nothing is cleared by Claude.
- [ ] T082 [US5] MATT Schlieren look at several `look` angles.

**Checkpoint**: the module reads as a demo source with consumers patched.

## Phase 6: Docs, helpfile, preflight, cost

- [ ] T090 CLAUDE `docs/f-reference/f_nematic.md` written from the shipped codeboxes and bench logs (observed against inferred separated; NF-003), a row and an I/O row in `docs/f-reference/module-inventory.md`, a line in `docs/INDEX.md` only if the index lists per-module docs (the resonate record says it does not).
- [ ] T091 CLAUDE Helpfile `package/help/f_nematic.maxhelp` through the `f-helpfile` skill in a Claude session (never an API call from a script, CLAUDE.md Helpfiles).
- [ ] T092 MATT Cost bench: per stage and whole chain at the solver size, active and bypassed, 512 squared and 1080p; log path; **the cost target is Matt's decision from it** (N21). Float32 against a `char` variant is not needed here (float32 is the type).
- [ ] T093 CLAUDE+MATT Run `module-preflight`; with Matt's go `tests/run.sh -q tests/build/test_gates.py`; reconcile `.specify/gates.md`, `.specify/plan.md` and this file (CLAUDE.md Claims); confirm `git diff --stat` shows nothing under `f_tf_*`, `f_ks`, `f_vf_fluid`.
- [ ] T094 MATT Optional: US7 flow vecfield outlet (Phase 7) if he wants it; otherwise leave unbuilt and add no gates row unless he asks.

## Dependencies and execution order

Phase 0 blocks everything. Phase 1 needs N2, N11, N13 (recommended values may be used for the build, reversed cheaply). Phase 2 is the gate for Phase 3 (convention). Phase 3 needs T023 (R1) and T026 (cap). Phases 4, 5, 6 in order.

**Parallel opportunities**: T001 to T005 reads; T020 to T029 are the same two files (sequential); T030 (`codebox_enc.gen`) and T032 (menu, README) touch different files.

## Implementation strategy

MVP first: Phase 0 and Phase 1, stop, let Matt do Phase 2 on level A. The solver is paid for only after the emission looks right in a consumer. Nothing in this module changes a shipped one, so it can be cut at any checkpoint without cleanup.

## Handover (for the main session; not applied here)

Proposed `.specify/gates.md` changes (the main session owns the file):

- `P-pattern-gen`: its tripwire "the `f_cgl` and `f_nematic` specs land (then this row moves to their folders)" is half met: add "`f_nematic` spec kit landed 2026-11-27 (`.specify/f_nematic/`, Claude, offline; every Decision UNCONFIRMED)".
- New row **`G-nematic-spec`**: the `f_nematic` Decisions N1 to N22, who decides: Matt; tripwire: Matt answers the table, or says go for the Phase 0 mirror (offline NumPy only). Most needing his answer: N2 (A as a mode), N8 (no substeps), N9 (128 against 256), N12 (flow vecfield).
- New row **`G-nematic-convention`** (or a note on `G-tensor-t3`): the Q1/Q3/Q4 consumer look (T050 to T053); who decides: Matt, live; tripwire: Phase 1 built.
- `G-tensor-t3`: add a one-line note that `f_nematic` could be the source for its live looks (N20); **no row cleared**.
- `G-menu`: `f_nematic` category provisional (Patterns).

Proposed `.specify/plan.md` lines: Next: "`f_nematic` Phase 0 mirror (offline NumPy, `.specify/f_nematic/tasks.md` T020 to T029), after Matt answers N2/N8/N9"; Owed to Matt: "answer the `f_nematic` Decisions table; later the Phase 2 consumer look".

## Notes

- Stop at any checkpoint to validate; commit at each.
- Placeholders until Phase 0 numbers exist: `c` = 0.4, the containment limit 1.5, `gamma` and `scale` ranges, tolerances.
- Evidence labels: the spike's numbers are NumPy float64 offline (Claude, 2026-11-27); nothing is observed in Max.
