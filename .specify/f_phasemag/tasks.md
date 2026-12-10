# Tasks: f_phasemag

**Spec**: spec.md · **Plan**: plan.md · Created 2026-11-25 (Claude, offline). No module code yet.
**Build order**: sequential by phase; stop at each checkpoint. All work on main, commits per logical group. **Phase 1 waits for `f_convolve` Phase 1** (shared DFT template) and for Checkpoint 0's pictures.

Record format: date, who observed (offline Claude / live Matt), source (log path, commit).

**Gate convention:** a ticked `[GATE]` was decided by Matt on the date shown. Every gate here is open. **Bench runs need Matt's go, one named test, `-q`.** Without asking, only the mirror's own tests: `tests/run.sh -q tests/modules/phasemag`.

## Decisions (Claude's recommendations, NOT YET CONFIRMED by Matt)

| Gate | Recommendation | Reverse it if |
|---|---|---|
| G1 | name `f_phasemag` | Matt prefers another |
| G2 | inlet 0 = A magnitude donor, inlet 1 = B phase donor (empty = A) | Matt wants them swapped |
| G3 | `M * P` with no `atan2`; `mag_mix` 0, `phase_mix` 1 defaults | the experiment says otherwise |
| G4 | second `eps` on phasor renormalization; cancelled bins fall to zero | n/a |
| G5 | luma only in v1; color a later gate | Matt wants color now (needs conjugate separation) |
| G6 | Hann `window` toggle, default on | the experiment shows no benefit |
| G7 | whole-frame only | the experiment shows a tile version is needed |
| G8 | `range` menu Clamp / Mid-gray / Abs; default from the experiment | n/a |
| G9 | 256² grid, about 5 passes (inferred) | n/a |
| G10 | bypass = inlet 0 | n/a |
| G11 | menu category at T031 (`G-menu` open) | n/a |

## Expected source layout

```
tests/modules/phasemag/{phasemag_experiment.py, phasemag_mirror.py, test_phasemag.py, bench_phasemag.py, bench_phasemag_module_cost.py}
src/f_phasemag/{definition.py, codebox_dft_*.gen, codebox_swap.gen, codebox_in.gen, codebox_out.gen}
package/patchers/f_phasemag.maxpat    docs/f-reference/f_phasemag.md    package/help/f_phasemag.maxhelp
src/f_modules/menu.py (entry)    README.md (Patches row, demo_phasemag stub row)
```

## Phase 0: gates, experiment, mirror (BLOCKING)

- [ ] T001 [GATE N1, G1] Name. Folder is already `.specify/f_phasemag/`.
- [ ] T002 [GATE G2, G5] Inlet roles; luma-only v1.
- [ ] T003 [GATE Q1] Matt supplies one real image pair (shared with `f_vocoder` T003).
- [ ] T004 [GATE G6, G7, G8] Window, tiling, range default: decided from T011's figures, with Matt.
- [x] T010 (done 2026-12-09 inside the shared S1 script `tests/modules/cross_synthesis/spike/s1_cross_synthesis.py`, not a separate `phasemag_experiment.py`; Matt's go for S1; results in `overview.md`) **MATT'S GO**, then write and run `phasemag_experiment.py` (shared overview S1, part ii): `fft2` swap on the pair, with and without a Hann window, then per 32x32 tile; correlation with each donor; figures. Offline, NumPy via `uv run --no-project --with numpy python3`. Record what is seen.
- [x] T011 Write `phasemag_mirror.py` (window, `fft2`, `mag_mix` and `phase_mix` morph, both `eps`, `ifft2`, `range`, float32).
- [x] T012 Write `test_phasemag.py`, expected values from the spec's closed forms: swap reads as the phase donor by correlation (US1-1), A = B (US1-2), `phase_mix` 0 gives A (US1-3), endpoints (0,0) and (1,1) (US2-1), opposite-phase construction with no NaN (US2-2), gradient seam energy with and without the window (US3), the three `range` modes. Tolerances in the header.
- [x] T013 Run `tests/run.sh -q tests/modules/phasemag`.

**Checkpoint 0 (stop/go for the module):** T010's pictures. If the swap does not read as B's layout with A's grain on Matt's pair, stop and record; the gate row stays Waiting or the idea is parked with that tripwire.

## Phase 1: Build (after `f_convolve` T033)

- [ ] T030 Write `codebox_swap.gen` (per-bin `M * P`, both mixes, both eps), the input stage (minify, luma, Hann window, field packing) and the output stage (real part, `range`, magnify, `bypass_gate`); use the shared DFT stages from `f_convolve` (copy or shared per its ADR-1). Skill: `jit-gen-codebox`.
- [ ] T031 `definition.py`, patcher build, drift test, menu entry, README row, `demo_phasemag` stub, launcher regenerate. Skills: `vsynth-bpatcher`, `maxpat-json-authoring`.
- [ ] T032 `bench_phasemag.py` per `bench-test-authoring`: GPU vs mirror on two natural-looking inputs and the endpoint cases; no NaN or inf at DC, Nyquist and opposite phases; changed frame in the same frame.
- [ ] T033 **MATT'S GO**, run the bench and the scoped contract bench; log paths.
- [ ] T034 **MATT'S GO**, `bench_phasemag_module_cost.py` at 512 squared and 1080p (NF-001); target set after, with Matt.

## Phase 2: Live looks (Matt)

- [ ] T050 Matt, live, on his own pair: B's layout with A's grain, or a recorded "does not".
- [ ] T051 Matt: the two mix dials, window on and off, the three range modes, animated A.

## Phase 3: Docs and preflight

- [ ] T070 `docs/f-reference/f_phasemag.md`, inventory rows; helpfile (`f-helpfile`); Matt looks.
- [ ] T072 Preflight Part 1 (`module-preflight`), `test_gates.py` with Matt's go; Part 2 with Matt; then his go to move to `.specify/stable/f_phasemag/`.

## Record

- 2026-11-25 (Claude, offline): spec, plan and tasks written; nothing run.
- 2026-12-09 (Claude, offline; Matt: "start mirror"): T010 to T013 done. `tests/modules/phasemag/phasemag_mirror.py` and `test_phasemag.py`; `tests/run.sh -q tests/modules/phasemag/test_phasemag.py` 11/11 (log `tests/logs/20261209-203057-offline.log`, not committed). Recorded: `IDENT_TOL` 5e-5 (observed identity and closed-form errors 7e-7 to 1.8e-6, float32 FFT, `eps` = `eps_p` = 1e-6); agreement with a float64 `np.angle` reference 1e-6; imaginary residual of the inverse 3e-8 (Hermitian symmetry holds at every mix); opposite phases at `phase_mix` 0.5 give exactly `(A + roll(A)) / 2` with no NaN (G4 behaves as proposed: odd-parity bins fall to zero); mean kept to 5e-7 (G12 holds on these positive images); finite on flat, all-zero and impulse pairs. **Hann window (G6):** high-frequency energy of a planar-gradient seam drops from 1.3e-1 to 1.3e-5 (four orders). **Phase donor leads on two synthetic pairs:** correlation gap 0.28 and 0.33 (window off), 0.58 and 0.53 (window on); `ORDER_MARGIN` 0.2 is about 70% of the smallest, and is empirical (a guess of 0.3 failed the first run and was lowered after seeing the data). Mutations caught: swapped donors, `eps` 0.1 (identity error 9e-2), an ignored `phase_mix`.
- **Findings and open choices from T011/T012 (all Claude's, for Matt):** (1) the swap reads as the phase donor, but weaker on synthetic pairs (gap 0.3) than on the real portrait and gravel pair in S1 (0.62 against about 0); the synthetic "grain" donor has almost no structured phase, so it cannot carry a layout. (2) With the window on, correlation against an unwindowed donor is lifted by the window's own shape (a swapped-donor gap of +0.31 appeared), so correlation figures are only comparable with the window off. (3) Conventions the spec left open, set in the mirror and open for Matt: Hann as `sin^2(pi (i + 0.5) / n)`; Rec.709 luma; the `midgray` range left unclamped; mean kept (G12). (4) The mirror runs at 128 squared for the closed-form tests; the module's grid is 256 squared (S1 ran at 256). (5) No real-image test file: the test environment has numpy only (no image reader); the real pair lives in the S1 script and its montages.
- **Checkpoint 0 status:** mirror and tests pass; gates T001 to T004 and the live look at S1's pictures (T003/T004) are still Matt's. Phase 1 also waits on `f_convolve` Phase 1 for the shared DFT template (plan).
