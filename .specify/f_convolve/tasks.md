# Tasks: f_convolve

**Spec**: spec.md · **Plan**: plan.md · Created 2026-11-25 (Claude, offline). No module code yet.
**Build order**: sequential by phase; stop at each checkpoint. All work on main, commits per logical group. **Phase 1 of this module precedes Phase 1 of `f_phasemag` and `f_freqshift`** (shared DFT stages).

Record format: date, who observed (offline Claude / live Matt), source (log path, commit).

**Gate convention:** a ticked `[GATE]` was decided by Matt on the date shown. Every gate here is open. **Bench runs need Matt's go, one named test, `-q`.** Without asking, only the mirror's own tests: `tests/run.sh -q tests/modules/convolve`.

## Decisions (Claude's recommendations, NOT YET CONFIRMED by Matt)

| Gate | Recommendation | Reverse it if |
|---|---|---|
| G1 | name `f_convolve` | Matt prefers another |
| G2 | the repo's 256² DFT, per-module chain (overview Q6 option a) | Matt picks Q6 (b) or (c) |
| G3 | accept the soft 256² result (overview Q4) | Matt needs render-size crisp |
| G4 | IR on inlet 1 (optional); none connected = delta | n/a |
| G5 | `ir_normalize` default on, guard for non-positive sum | n/a |
| G6 | R+iG and B packing, monochrome IR shared by channels | the packing test leaks |
| G7 | `edge` Wrap / Pad; default chosen after Matt looks | n/a |
| G8 | IR transformed in the chain every frame in v1 | cost says route d is needed |
| G9, G10 | real part, `gain`, `mix_pct`, clamp at outlet | n/a |
| G11 | bypass = source | n/a |
| G12 | menu category at T031 (`G-menu` open) | n/a |
| ADR-1 | copy the DFT template first; factor under a gate | n/a |

## Expected source layout

```
tests/modules/convolve/{convolve_mirror.py, test_convolve.py, bench_convolve.py, bench_convolve_module_cost.py}
src/f_convolve/{definition.py, gen_dft.py, codebox_dft_*.gen, codebox_mul.gen, codebox_in.gen, codebox_out.gen}
package/patchers/f_convolve.maxpat    docs/f-reference/f_convolve.md    package/help/f_convolve.maxhelp
src/f_modules/menu.py (entry)    README.md (Patches row, demo_convolve stub row)
```

## Phase 0: gates and mirror (BLOCKING)

- [ ] T001 [GATE N1, G1] Name. Folder is already `.specify/f_convolve/`.
- [ ] T002 [GATE Q6, G2] DFT pair shape; if not option (a), stop and write a spectrum-contract spec first.
- [ ] T003 [GATE Q4, G3] Soft 256² result accepted.
- [ ] T004 [GATE G6, G7] Monochrome IR and packing; Wrap versus Pad default (after T013's figures).
- [x] T010 Read `src/f_vf_fluid/gen_dft.py` in full, `src/f_ks/` DFT use, `tests/modules/fluid/fluid_mirror.py`, and locate the `test_fft_separable` the docstring names (not found under `tests/math` this session); record the template's interface and any stage-name or guard coupling to `f_vf_fluid`.
- [x] T011 Write `convolve_mirror.py`: minify to 256², `np.fft.fft2`, IR luma and normalize, multiply, `ifft2`, magnify; the R+iG / B packing; Wrap and Pad. Also a direct circular convolution reference for small cases.
- [x] T012 Write `test_convolve.py`, expected values from closed forms and the direct reference, not from the mirror's fft path: impulse returns the IR (US1-1), Gaussian IR equals a Gaussian blur using the `f_crossover` mirror's exact Gaussian (US1-2), no-IR case (US1-3), packing leaks nothing between R and G (US2-1), normalize keeps level (US2-2), Wrap versus Pad edge impulse (US3). Tolerances in the header.
- [x] T013 Run `tests/run.sh -q tests/modules/convolve`; save a figure of a star IR on a sparse source in both edge modes for Matt (offline).
- [ ] T014 [GATE ADR-1] Decide where the shared generator lives and how the IR spectrum is packed (separate pass pair, or conjugate separation in field 2).

**Checkpoint 0:** mirror tests pass; the packing check is on record. **Reached 2026-12-09** (see Record). T001 to T004 and T014 are not formally answered by Matt; his "yes, build it" (2026-12-09) is taken as accepting the Decisions table's proposals, with the Wrap/Pad default and the normalization default (gain range) still his to set after live looks.

## Phase 1: Build

- [x] T030 Copy the DFT template into `src/f_convolve/gen_dft.py` (marked "to be shared"), extend for the stage list: minify-in, `fx fy` on source and on IR, multiply (complex, per bin), `iy ix`, magnify-out with gain and mix, `bypass_gate`. Skill: `jit-gen-codebox`.
- [x] T031 `definition.py`, patcher build, drift test, menu entry, README row, `demo_convolve` stub, launcher regenerate. Skills: `vsynth-bpatcher`, `maxpat-json-authoring`.
- [x] T032 `bench_convolve.py` per `bench-test-authoring`: GPU vs mirror on a dot, a line, noise; Gaussian IR vs blur; packing leak; Wrap versus Pad; changed source or IR appears in the same frame.
- [ ] T033 **MATT'S GO**, run the bench and the scoped contract bench; log paths.
- [ ] T034 **MATT'S GO**, `bench_convolve_module_cost.py` at 512 squared and 1080p (NF-001); target set after, with Matt. If over budget, open the route d gate (precomputed IR spectrum).
- [ ] T035 [GATE ADR-1 factoring] With Matt's go: factor the template into the shared generator; `f_vf_fluid`'s output must stay byte-identical (drift test, its bench as the check, one named test each). Not before `f_phasemag` needs it.

**Checkpoint 1:** bench green; cost on record.

## Phase 2: Live looks (Matt)

- [ ] T050 Matt: star and ring IRs on a sparse bright-on-dark source; the output reads as the IR repeated at each feature.
- [ ] T051 Matt: Wrap versus Pad; chooses the default.
- [ ] T052 Matt: a living IR (`f_ks`, `f_wc` output) and `ir_normalize` off.

## Phase 3: Docs and preflight

- [ ] T070 `docs/f-reference/f_convolve.md`, inventory rows; helpfile (`f-helpfile`) with a real IR demo; Matt looks.
- [ ] T072 Preflight Part 1 (`module-preflight`), `test_gates.py` with Matt's go; Part 2 with Matt; then his go to move to `.specify/stable/f_convolve/`.

## Record

- 2026-11-25 (Claude, offline): spec, plan and tasks written; nothing run. `gen_dft.py` head read; `tests/math/test_fft_separable.py` not found by `ls tests/math` (T010 confirms).
- 2026-12-09 (Claude, offline; Matt asked whether ours is needed given Vsynth's convolve; read the installed files, nothing run in Max): **Vsynth `vs_convolve` is a 3x3 only**: `jit.gl.pix vsynth @type char` (8-bit) with nine kernel cells and a 12-entry preset menu (`vs_convolve.maxpat`, help text "Implements a 3x3 convolution kernel"); no texture IR input. Vsynth's other filters (`vs_filter_lp2x`, `lp4x`, `hp4x`, `spat`, `temp`) are fixed blurs or temporal. Max's native `jit.convolve` (`docs/refpages/jit-ref/jit.convolve.maxref.xml`) takes an image matrix and a kernel matrix of any size (default 3x3 float32; it is correlation, so rotate the kernel 180 degrees for true convolution): a CPU matrix object, so a GPU texture needs readback; cost never measured here. f_ modules: `f_lens` halation and `f_vf_glow` are fixed-shape glows; none takes an IR texture (per `module-inventory.md` greps). **The gap is real but narrow:** an arbitrary, large IR supplied as a texture (star, ring, photo, a living `f_ks` field), on the GPU. **Cost arithmetic (inferred, mine):** the repo's DFT stages are direct O(N) per output texel, so one pass at 256 squared is N^3 = 16.8 M taps and the whole chain about 6 passes, about 100 M taps; direct spatial convolution costs (pixels x IR texels), which equals that at about a 100 x 100 grid with a full-grid IR, or at a 256 x 256 grid with an IR of about 40 x 40 texels (65 k x 1.6 k). So for IRs under about 40 texels a one-pix tap-sum is the same cost as the DFT chain, with no wrap, no packing and per-channel IRs for free; above that the DFT chain wins. **Weak point of the module as specced:** the 256 squared grid makes the output soft, so the "glint" and "crisp star" uses in the idea note are smeared 4x at 1080p; it suits halos, bokeh discs and soft living IRs. **Not built, nothing decided:** options are in the chat record (build the DFT chain; a tap-sum module for small IRs; a recipe with `jit.convolve`; shelve).
- 2026-12-09 (Claude, offline NumPy + pillow; Matt: "look first"; Matt viewed the sheet): `tests/modules/convolve/spike/convolve_figure.py`, pictures in `scratch/convolve_phase0/` (gitignored): `convolve_sheet.png` (rows star, ring, disc; columns source, IR, module Wrap, module Pad, crisp 1024 reference) and `star_crop_module_vs_crisp.png`. Source 1024, grid 256, IR texels at 1024: star 8.8 k, ring 9.1 k, disc 11.8 k. **Seen (Claude, by eye on the pictures):** each bright feature becomes a copy of the IR; a dot at the right edge wraps to the left in Wrap and not in Pad; Pad is a little softer (128 squared useful). **Measured (this run):** correlation of the module path with the crisp result 0.986 (star), 0.990 (ring), 0.998 (disc); peak 0.98, 0.99, 1.00 of crisp. So the 256 grid costs little for bold IRs (rays about 1.8 texels wide at the grid); only hairline shapes would smear. **IR extents at the grid:** star about 100 texels across, ring about 51, disc about 31: the star and ring are beyond the tap-sum alternative's range (about 40), so the transform route is justified for them. **Finding:** with `ir_normalize` on, a sparse source's peak output is only 0.045 to 0.062 of the source peak, so G5's default (normalize on) needs a gain of about 16 to 22 to look like the pictures (they were scaled per row), or a different normalization (G5 and G10 for Matt). The Phase 0 mirror and tests (T011 to T013) are not written yet; T010's read of `gen_dft.py` found its last stage `ix` keeps only the real part of each field, so the R+iG packing needs a variant that keeps both parts; the `test_fft_separable.py` source named in its docstring is missing (only `.pyc` files remain).
- 2026-12-09 (Claude, offline; Matt: "yes, build it"): **Phase 0 done, T010 to T013 ticked.** `tests/modules/convolve/convolve_mirror.py` and `test_convolve.py`: `tests/run.sh -q tests/modules/convolve/test_convolve.py` 12/12 (log `tests/logs/20261209-204400-offline.log` and a re-run after fixing an error helper that had discarded imaginary parts; not committed). `TOL` 2e-5; observed errors 1e-8 to 5e-7 on every convolution check (the DFT stages match `np.fft` to 8e-8 relative, float32). References are a direct circular and a direct zero-padded convolution from the definition, not the FFT path. Mutations caught: an uncentered IR, a reflected IR (correlation), and a real-part-only inverse (G-channel error 0.67). **Findings for Phase 1 (all offline):** (1) `gen_dft.py`'s `ix` stage keeps only the real part of each field and would zero the G channel under the R + iG packing; `f_convolve` needs a variant that writes `vec(Re u, Im u, Re v, 0)`. (2) A centered IR needs no shift pass: multiply its spectrum by (-1)^(kx + ky) (exact for even g; the codebox can compute the sign from the bin indices). (3) The IR can ride in the imaginary part of the B field (`v = B + i IR`) and be separated in the multiply stage by conjugate symmetry (needs a read of the mirrored bin (N-k) mod N); tested exact in float64, not in float32 or on the GPU. That would save two of about six passes (T014 option, inferred about 1 ms, not measured); the simple alternative is a separate forward pair for the IR. Chosen for the first build: the separate pair (no new risk); the packing is the later cost gate. (4) The gate `ADR-1` question of where the shared generator lives stays open: `f_vf_fluid`'s `gen_dft.py` has a missing test source (`tests/math/test_fft_separable.py`, only `.pyc`), so refactoring it is not safe yet. (5) Pad needs the IR and the picture both minified to half the grid, so the IR's physical size stays the same relative to the picture.
- 2026-12-09 (Claude, offline; nothing run in Max): **Phase 1 T030 to T032 done, bench unrun; stopped before T033.** Built: `src/f_convolve/` (`gen_dft.py` copied from `f_vf_fluid` and marked to be shared, writes `codebox_dft_{fx,fy,iy,ix}.gen`; `ix` keeps `vec(Re u, Im u, Re v, 0)`; hand-written `codebox_min_src.gen`, `codebox_min_ir.gen`, `codebox_mul.gen`, `codebox_out.gen`), `definition.py` (ten pix: `smin sfx sfy`, `imin ifx ify`, `mul iy ix`, `out`; the IR transform is its own forward pair, packing deferred as planned), `package/patchers/f_convolve.maxpat`, menu entry (Space & Optics beside Timemap, provisional, recorded in `G-menu`), README Patches row and `demo_convolve` stub, launcher and menu regenerated, `tests/contracts/bench_modules.py` (`BYPASS_EXPECT` `{1: IN1}` and `INPUT_SIZE` 640), `tests/lib/benchdeps.py` entry, `tests/modules/convolve/bench_convolve.py` (8 tests, imports cleanly, unrun, tolerances are proposals: `TOL_CONV` 2e-3, `TOL_LEAK` 1e-3, `TOL_EXACT` 1e-6, to be calibrated at T033). **Offline checks run (Claude):** `test_convolve.py` 12/12; `build/drift.py -v f_convolve` reproduces exactly; `test_launch.py` 10/10, `test_render_dim.py` 13/13, `test_generate_menu.py`, `test_build_conventions.py`, `test_codebox_constants.py`, `test_bench_expect.py` (f_convolve not flagged); the offline contract test and layout test flag nothing for f_convolve (their other failures, f_particles, f_search, layout overlaps, audio modules, are not this module's). **Design choices where the spec was silent (inferred, unverified on the GPU):** the minify is 8 x 8 `nearest()` taps per grid texel (exact for sources of 256 x 1, 2, 4 or 8 only; other sizes alias a little, the mirror uses an exact integer-factor box); the IR luma weights are 0.299/0.587/0.114; normalization divides the IR spectrum by its DC bin (equal to the IR's sum) with the delta guard at 1e-6; the Param is `edge_mode` (not `edge`, a generic name, per the jit-gen-codebox warning) and `mix_pct` answers to `mix`; `gain` runs 0 to 32 with exponent 2. The DC/`nearest()` sub-texel tap reads, the `ix` variant on the GPU and the whole chain are unverified until T033.
- 2026-12-09 (Claude, live bench, Matt's go "run both"): **T033 partly done, NOT ticked.** First run `tests/logs/20261209-211343-bench.log` 4/8; re-run after fixes `tests/logs/20261209-211443-bench.log` **7/8**; scoped contract bench `tests/logs/20261209-211524-bench.log` **2/2** (f_convolve: 10 pix, bypass leaves all active; its note that `bypass 1` as a control message does not reach the jsui is the library's usual param-bypass note). **Bug found by the bench and fixed (`codebox_mul.gen`):** the no-IR delta spectrum was the sign ramp, but the centering ramp is already part of a centered delta's spectrum, so the product is 1: the no-IR output was shifted by half the grid (error 0.62); now `wr = mix(1, sg * H, usir)`. After the fix no IR vs mirror 7.7e-6 and a black IR with Normalize on (the guard) 7.7e-6. **Bench-fixture errors fixed:** the dot's not-blank threshold (peak is about 0.01 at gain 16), the mix-50 check (compared against a clamped result), and the noise row ran at gain 16 and saturated (now gain 1; not yet re-run). **Measured GPU vs mirror (max abs, output 0..1):** dot 6e-8, line 3.2e-6, Wrap and Pad edge impulse 1.2e-7 and 6e-8, new source / new IR in a chained frame 1.7e-6 and 3.2e-6, normalize on keeps 0.5 to 5e-7, normalize off scales by the IR sum to 2.7e-6, packing leak between channels at most 2.6e-6, mix 50 3e-8, mix 0 and bypass exact (0). Wrap leaks 0.065 at the left edge, Pad 8e-9. **Still failing: Gaussian IR (sigma 3 grid texels) vs a float64 circular blur, 4.4e-3 (tol 2e-3).** The Phase 0 mirror agrees with that reference to 1.8e-6 offline, so this is a GPU difference on a broadband (noise) source; cause NOT known (candidates, inferred: float32 DFT error on white noise, the DC-bin normalization, the 8 x 8 tap minify at factor 1; none checked). Next: a probe comparing the GPU grid stages to the mirror stage by stage (needs Matt's go), then calibrate tolerances. T034 (cost) not started.
