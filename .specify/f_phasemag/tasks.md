# Tasks: f_phasemag

**Spec**: spec.md · **Plan**: plan.md · Created 2026-11-25 (Claude, offline); Phase 1 specified 2026-12-10. No module code yet.
**Build order**: sequential by phase; stop at each checkpoint. All work on main, commits per logical group. Phase 1 uses the DFT template `f_convolve` already built (T030 there); Checkpoint 0's pictures are S1's, seen by Matt 2026-12-10.

Record format: date, who observed (offline Claude / live Matt), source (log path, commit).

**Gate convention:** a ticked `[GATE]` was decided by Matt on the date shown. D1 and D2 (2026-12-10) are decided; the rest are open. **Bench runs need Matt's go, one named test, `-q`.** Without asking, only the mirror's own tests: `tests/run.sh -q tests/modules/phasemag`.

## Decisions

**Matt, 2026-12-10** (seen the labeled S1 pictures): D1 both global and Hann variants, tiles dropped (G7 closed), global the sharper and the default lean; D2 mixer-shaped: in0 = A magnitude donor, in1 = B phase donor, one outlet, `mix_pct`, `bypass_gate`.

**Claude's proposals, not confirmed by Matt** (spec "Proposed by Claude"):

| Gate | Recommendation | Reverse it if |
|---|---|---|
| G1 | name `f_phasemag` | Matt prefers another |
| G2 | B unconnected = A | n/a |
| G3, G4 | `M * P`, no `atan2`, both `eps` 1e-6, cancelled bins to zero (mirror-tested) | n/a |
| G5 | luma only; packing u = A, v = B (not f_convolve's R+iG / B); color later | Matt wants color now |
| G6 | `window` menu Off / Hann in the minify stage, sin^2((i+0.5)pi/n); default Off | Matt prefers Hann as default |
| G8 | `out_range` menu Mid-gray / Keep mean (default Mid-gray) plus `gain` (default from the mirror, T031); clamp at the outlet; Abs dropped | Matt wants another |
| G9 | 256 grid, 7 pix, cost inferred; f_convolve's bench could not read below 16.7 ms | n/a |
| G10 | bypass = inlet 0 | n/a |
| G11 | menu Space & Optics beside f_convolve (`G-menu`) | n/a |
| G13 | `hybrid_pct` dial (ask A1) | Matt says pure swap |
| ADR-1 | copy the DFT template from f_convolve; factor later under its own gate | Matt prefers factoring first (ask A3) |

## Asks to Matt (2026-12-10, Claude; all answered the same day: "go with your recommendations for all", see T020)

- **A1 Hybrid amount.** Panel control or none? Options: pure swap only (no dial); one `hybrid_pct` dial (0 = pure swap, 100 = reverse swap, magnitude A to B while phase B to A); or two dials. **Lean: the one dial, default 0** (spec G13).
- **A2 Defaults.** Confirm or change: `window` Off, `out_range` Mid-gray (spec G6, G8). You decide after a look at both in Max; no change before Phase 1 is needed.
- **A3 Shared DFT template.** Copy `gen_dft.py` from `f_convolve` a second time (lean), or factor it first under f_convolve T035 (touches `f_vf_fluid`, needs your go and its bench).
- **A4 Color.** Gray only in v1 (spec G5); say if you want Chroma-from-B or per-channel scoped now rather than after the gray look.
- **A5 Go for the one offline mirror run at T031** (real pair, to set the `gain` default; `uv run --no-project --with numpy --with pillow`, no Max).

## Expected source layout

```
tests/modules/phasemag/{phasemag_experiment.py, phasemag_mirror.py, test_phasemag.py, bench_phasemag.py, bench_phasemag_module_cost.py}
src/f_phasemag/{definition.py, codebox_dft_*.gen, codebox_swap.gen, codebox_in.gen, codebox_out.gen}
package/patchers/f_phasemag.maxpat    docs/f-reference/f_phasemag.md    package/help/f_phasemag.maxhelp
src/f_modules/menu.py (entry)    README.md (Patches row, demo_phasemag stub row)
```

## Phase 0: gates, experiment, mirror (BLOCKING)

- [ ] T001 [GATE N1, G1] Name. Folder is already `.specify/f_phasemag/`.
- [ ] T002 [GATE G5] Luma-only v1 (ask A4). Inlet roles settled by Matt 2026-12-10 (D2).
- [ ] T003 [GATE Q1] Matt supplies one real image pair (shared with `f_vocoder` T003).
- [ ] T004 [GATE G6, G8] Window and range defaults (ask A2). Tiling closed: dropped by Matt 2026-12-10 (D1).
- [x] T010 (done 2026-12-09 inside the shared S1 script `tests/modules/cross_synthesis/spike/s1_cross_synthesis.py`, not a separate `phasemag_experiment.py`; Matt's go for S1; results in `overview.md`) **MATT'S GO**, then write and run `phasemag_experiment.py` (shared overview S1, part ii): `fft2` swap on the pair, with and without a Hann window, then per 32x32 tile; correlation with each donor; figures. Offline, NumPy via `uv run --no-project --with numpy python3`. Record what is seen.
- [x] T011 Write `phasemag_mirror.py` (window, `fft2`, `mag_mix` and `phase_mix` morph, both `eps`, `ifft2`, `range`, float32).
- [x] T012 Write `test_phasemag.py`, expected values from the spec's closed forms: swap reads as the phase donor by correlation (US1-1), A = B (US1-2), `phase_mix` 0 gives A (US1-3), endpoints (0,0) and (1,1) (US2-1), opposite-phase construction with no NaN (US2-2), gradient seam energy with and without the window (US3), the three `range` modes. Tolerances in the header.
- [x] T013 Run `tests/run.sh -q tests/modules/phasemag`.

**Checkpoint 0 (stop/go for the module):** T010's pictures. If the swap does not read as B's layout with A's grain on Matt's pair, stop and record; the gate row stays Waiting or the idea is parked with that tripwire.

## Phase 1: Build (after the asks; the DFT template already exists in `src/f_convolve/`)

Spec revised 2026-12-10; Phase 1 below is the specified work, **none of it started**. Nothing is run without Matt's go.

- [x] T020 [GATE A1, A3] Matt, 2026-12-10: "go with your recommendations for all": A1 one `hybrid_pct` dial, default 0; A2 `window` Off, `out_range` Mid-gray (still his to change after the live look); A3 copy the DFT template; A4 gray only in v1; A5 go for the one offline mirror run.
- [x] T030 (2026-12-10, see Record) Copy `src/f_convolve/gen_dft.py` into `src/f_phasemag/` (marked "to be shared", ADR-1) and generate `codebox_dft_{fx,fy,iy,ix}.gen`. Check whether `ix` keeping only the real part of u suffices (it does for luma); no R+iG variant. Skill: `jit-gen-codebox`.
- [x] T031 (done 2026-12-10, see Record; A5 go given) Extend `phasemag_mirror.py` for the module's controls: `window` Off / Hann on the 256 grid, `out_range` Mid-gray (zero bin 0,0, `0.5 + gain * x`) / Keep mean, `gain`, `hybrid` (if A1), `mix_pct`, clamp; add tests (Mid-gray removes the mean, hybrid 0 equals the swap, hybrid 100 the reverse swap). Run the real pair through the mirror (global and Hann, both ranges) and **set the `gain` default** from the fraction inside 0 to 1; record the figures. Mirror tests need Matt's go.
- [x] T032 (2026-12-10, see Record; uncompiled) Write `codebox_min.gen` (both donors at 256 with 8 x 8 `nearest()` taps as f_convolve's, Rec.709 luma, Hann `window`, packing `vec(A, 0, B, 0)`), `codebox_swap.gen` (per-bin `M * P`, writes `vec(Re, Im, 0, 0)`; the `out_range` zeroing of bin (0, 0); `src_b` from `vs_inState`: B unconnected = A) and `codebox_out.gen` (bilinear magnify as f_convolve's, `gain`, `mix_pct`, clamp, `bypass_gate`). Skill: `jit-gen-codebox`.
- [x] T033 (2026-12-10, see Record) `definition.py` (pix `min fx fy swap iy ix out`, `@adapt 0 @type float32`, only `out` at render size), patcher build, drift test, `bench_modules.py` entry (BYPASS_EXPECT, INPUT_SIZE), `benchdeps.py`, menu entry (provisional), README Patches row and `demo_phasemag` stub, launcher and menu regenerate. Skills: `vsynth-bpatcher`, `maxpat-json-authoring`.
- [x] T034 (2026-12-10, written, UNRUN; see Record) Write `bench_phasemag.py` per `bench-test-authoring`: GPU against the mirror on two natural-looking inputs, window Off and Hann, both ranges; endpoints; no NaN or inf at DC, Nyquist and opposite phases; B unconnected = A; changed frame in the same frame. Tolerances are proposals until T040.
- [ ] T040 (run 2026-12-10, 8/9, NOT ticked: opposite-phase row fails; see Record) **MATT'S GO**: run `bench_phasemag.py` and the scoped contract bench; log paths.
- [ ] T041 **MATT'S GO**: `bench_phasemag_module_cost.py` at 512 squared and 1080p. Expect the f_convolve limit (period at the 16.7 ms cap); amplify the chain only with Matt's go. A figure above 2 ms needs a `gates.md` row.

**Checkpoint 1:** bench green, cost on record or recorded as unresolved.

## Phase 2: Live looks (Matt)

- [ ] T050 Matt, live, on his own pair: B's layout with A's grain, or a recorded "does not".
- [ ] T051 Matt: `hybrid_pct` (if built), `window` Off and Hann, both `out_range` modes, animated A; sets the defaults (A2).

## Phase 3: Docs and preflight

- [ ] T070 `docs/f-reference/f_phasemag.md`, inventory rows; helpfile (`f-helpfile`); Matt looks.
- [ ] T072 Preflight Part 1 (`module-preflight`), `test_gates.py` with Matt's go; Part 2 with Matt; then his go to move to `.specify/stable/f_phasemag/`.

## Record

- 2026-11-25 (Claude, offline): spec, plan and tasks written; nothing run.
- 2026-12-09 (Claude, offline; Matt: "start mirror"): T010 to T013 done. `tests/modules/phasemag/phasemag_mirror.py` and `test_phasemag.py`; `tests/run.sh -q tests/modules/phasemag/test_phasemag.py` 11/11 (log `tests/logs/20261209-203057-offline.log`, not committed). Recorded: `IDENT_TOL` 5e-5 (observed identity and closed-form errors 7e-7 to 1.8e-6, float32 FFT, `eps` = `eps_p` = 1e-6); agreement with a float64 `np.angle` reference 1e-6; imaginary residual of the inverse 3e-8 (Hermitian symmetry holds at every mix); opposite phases at `phase_mix` 0.5 give exactly `(A + roll(A)) / 2` with no NaN (G4 behaves as proposed: odd-parity bins fall to zero); mean kept to 5e-7 (G12 holds on these positive images); finite on flat, all-zero and impulse pairs. **Hann window (G6):** high-frequency energy of a planar-gradient seam drops from 1.3e-1 to 1.3e-5 (four orders). **Phase donor leads on two synthetic pairs:** correlation gap 0.28 and 0.33 (window off), 0.58 and 0.53 (window on); `ORDER_MARGIN` 0.2 is about 70% of the smallest, and is empirical (a guess of 0.3 failed the first run and was lowered after seeing the data). Mutations caught: swapped donors, `eps` 0.1 (identity error 9e-2), an ignored `phase_mix`.
- **Findings and open choices from T011/T012 (all Claude's, for Matt):** (1) the swap reads as the phase donor, but weaker on synthetic pairs (gap 0.3) than on the real portrait and gravel pair in S1 (0.62 against about 0); the synthetic "grain" donor has almost no structured phase, so it cannot carry a layout. (2) With the window on, correlation against an unwindowed donor is lifted by the window's own shape (a swapped-donor gap of +0.31 appeared), so correlation figures are only comparable with the window off. (3) Conventions the spec left open, set in the mirror and open for Matt: Hann as `sin^2(pi (i + 0.5) / n)`; Rec.709 luma; the `midgray` range left unclamped; mean kept (G12). (4) The mirror runs at 128 squared for the closed-form tests; the module's grid is 256 squared (S1 ran at 256). (5) No real-image test file: the test environment has numpy only (no image reader); the real pair lives in the S1 script and its montages.
- **Checkpoint 0 status:** mirror and tests pass; gates T001 to T004 and the live look at S1's pictures (T003/T004) are still Matt's. Phase 1 also waits on `f_convolve` Phase 1 for the shared DFT template (plan).
- 2026-12-10 (Claude, offline; Matt's decisions D1 and D2 from the S1 pictures): spec revised and Phase 1 written (T020 to T041). Decided: both variants, tiles dropped, mixer-shaped. Proposed: packing u = A, v = B instead of f_convolve's R+iG / B; `window` and `out_range` menus; `gain` default to be measured (T031); hybrid dial pending (A1). Not run: nothing today; the cited numbers are the 2026-12-09 S1 and mirror results. Found while reading: S1 used `np.hanning`, the mirror `sin^2((i+0.5)pi/n)` (not compared), and S1's 0.32 Hann correlation is taken against the unwindowed donor, so it is not comparable with 0.62 (spec "what S1 does not cover").
- 2026-12-10 (Matt: "go with your recommendations for all"; Claude, offline): T020 ticked (A1 to A5 answered as recommended; A2 stays his to change after the live look). **T031 done.** `phasemag_mirror.module()` added (window, `out_range` midgray / keepmean, `gain`, `hybrid_pct` with mag_mix = h, phase_mix = 1 - h, `mix_pct`, clamp); `test_module_controls` added; `tests/run.sh -q tests/modules/phasemag/test_phasemag.py` **12/12** (log `tests/logs/20261210-152812-offline.log`, not committed). Real pair through the mirror (`tests/modules/phasemag/spike/gain_default.py`; gravel magnitude, portrait phase; pictures in `scratch/phasemag_t031/`, gitignored, not looked at): signed result std 0.213 (window Off) and 0.157 (Hann). Share of pixels inside 0..1: Mid-gray, Off: 97.5% at gain 1, 77.8% at 2; Mid-gray, Hann: 99.0% at 1, 91.1% at 2; Keep mean, Off: 97.4% at 1; Keep mean, Hann: 80.0% at 1 (mean 0.12, so dark, as inferred). **`gain` default set to 1** (the largest value that keeps about 97% or more inside 0..1 for the default Off/Mid-gray; the Hann look may want 2). One pair, gray, Lanczos 256 crops: not a general figure.
- 2026-12-10 (Matt: "go on with T030 and T032"; Claude, offline, nothing compiled or run): **T030 and T032 written, not tested.** `src/f_phasemag/gen_dft.py` (copy of f_convolve's, ADR-1; `ix` keeps Re u only) wrote `codebox_dft_{fx,fy,iy,ix}.gen`; hand-written `codebox_min.gen` (both donors, Rec.709 luma, Hann `window`, `src_b`: B = A when unconnected, packs `vec(A, 0, B, 0)`), `codebox_swap.gen` (`hybrid_pct`, `out_range` DC zeroing, eps 1e-6 as constants) and `codebox_out.gen` (f_convolve's bilinear magnify, `gain`, `out_range` base 0.5, `mix_pct`, clamp, `bypass_gate`). Choices to know: the dry signal in `out` is A's own color (mirror's dry is gray A; they agree on gray inputs, so T034 must compare on gray); the Params are `window`, `src_b`, `hybrid_pct`, `out_range` (0 Mid-gray, 1 Keep mean), `gain`, `mix_pct`, `bypass_gate`. Unverified until T033 builds the patcher and T040 runs the bench: that GenExpr compiles (`twopi`, `sqrt`, `switch`, `mod` are used as in f_convolve; `pq` is used instead of a name that could clash), and the GPU result matches the mirror. No tests were run today after T031's 12/12.
- 2026-12-10 (Matt: "go on with T033"; Claude, offline, nothing run in Max): **T033 done.** `src/f_phasemag/definition.py` (seven pix `min fx fy swap iy ix out`; params `hybrid_pct`, `window`, `out_range` shared by swap and out, `gain`, `mix_pct`, bypass; `src_b` internal on `min` via vs_inState; panel 150 x 150 is a guess, not looked at), built with `build/build_patcher.py` to `package/patchers/f_phasemag.maxpat` (47 boxes); `build/drift.py -v f_phasemag` reproduces exactly; menu entry "Phase Mag" under Space & Optics beside Convolve (provisional, `G-menu`), README Patches row (99 characters) and `demo_phasemag` stub row, `tests/contracts/bench_modules.py` (`BYPASS_EXPECT` and `INPUT_SIZE` as f_convolve), launcher and menu regenerated (75 modules). `benchdeps.py` not touched: `bench_phasemag` does not exist yet (T034). **Not run:** `test_launch.py`, `test_render_dim.py`, the layout and drift test files, the contract bench; the patcher was not opened in Max, so whether the codeboxes compile, the panel layout and the helpfile-less launcher entry (grayed) are all unchecked.
- 2026-12-10 (Matt: "go on with T034"; Claude, offline): **T034 written, not run.** `tests/modules/phasemag/bench_phasemag.py` (9 tests: compile and range; swap vs mirror at window Off and Hann by both ranges; phase donor leads (margin 0.1, a proposal); hybrid 0, 40, 100 and 100 equals the exchanged pure swap; unconnected B = A; DC bin zero in Mid-gray and A's mean times N squared in Keep mean; opposite phases finite and matching; gain, mix 0, bypass; changed input in the same frame), registered in `tests/lib/benchdeps.py` (`bench_phasemag`). Donors are gray 512 squares (factor 2, exact minify) because the out stage's dry is A's own color. The reference is the mirror's `module(raw=True)` plus f_convolve's `box_minify` and `magnify`. Checked offline: the file imports and its reference runs (a 512 square frame, 0.055 to 1.0); no test was run. `TOL_SWAP` 2e-3 is a guess (bins with a tiny |B_hat|), to be calibrated at T040. `benchdeps` freshness test not run.
- 2026-12-10 (Matt: "Run T040"; Claude, live bench): **T040 partly done, not ticked.** `bench_phasemag.py` **8/9**, log `tests/logs/20261210-153313-bench.log`; scoped contract bench for `f_phasemag` **2/2**, log `tests/logs/20261210-153353-bench.log` (every stage compiled; bypass leaves A on the outlet). **Measured GPU against the mirror (max abs, output 0..1):** pure swap 4.3e-6 (Off, Mid-gray), 4.5e-6 (Off, Keep mean), 2.8e-6 and 2.6e-6 (Hann); hybrid 0, 40, 100: 4.5e-6, 4.2e-6, 2.8e-6; unconnected B 3.7e-6. Hybrid 100 equals the pure swap with exchanged donors, B = A when unconnected, mix 0 and bypass_gate exact, changed inputs in the same frame, all passed. The phase donor leads on the GPU: correlation with A 0.053, with B 0.779 (window Off, Keep mean). DC bin in Keep mean 20579.525 against N squared times A's grid mean 20579.543 (relative 8.5e-7); zero in Mid-gray. **TOL_SWAP 2e-3 was loose by a factor of about 400: the observed worst is 4.5e-6; tighten to 5e-5 at the next edit (a proposal, not done).** **Failure:** opposite phases (B = A rolled by half the frame, hybrid 50): finite (no NaN or inf, passed) but GPU vs mirror max error **0.194**. **Inferred, not verified:** at a bin where the two unit phasors cancel exactly, the mirror's float32 arithmetic leaves exactly zero, while the GPU's rounding leaves a residual of about 1e-7; `P / (|P| + 1e-6)` turns a residual of that size into a phasor of about 0.1 times M instead of zero, so those bins differ. It would be an artifact of an exact-cancellation fixture (a real pair almost never cancels exactly), but spec G4 ("a cancelled bin falls to zero") then holds only approximately on the GPU. Options, none applied: (a) loosen the row to a finite check plus a mean-level check; (b) raise `eps_p` (1e-4 would break the mirror's `IDENT_TOL` 5e-5, 1e-5 leaves about 1% residual); (c) probe the swap stage on those bins to confirm the cause first. Matt's pick.
