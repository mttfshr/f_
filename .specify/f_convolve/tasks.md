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
- [ ] T010 Read `src/f_vf_fluid/gen_dft.py` in full, `src/f_ks/` DFT use, `tests/modules/fluid/fluid_mirror.py`, and locate the `test_fft_separable` the docstring names (not found under `tests/math` this session); record the template's interface and any stage-name or guard coupling to `f_vf_fluid`.
- [ ] T011 Write `convolve_mirror.py`: minify to 256², `np.fft.fft2`, IR luma and normalize, multiply, `ifft2`, magnify; the R+iG / B packing; Wrap and Pad. Also a direct circular convolution reference for small cases.
- [ ] T012 Write `test_convolve.py`, expected values from closed forms and the direct reference, not from the mirror's fft path: impulse returns the IR (US1-1), Gaussian IR equals a Gaussian blur using the `f_crossover` mirror's exact Gaussian (US1-2), no-IR case (US1-3), packing leaks nothing between R and G (US2-1), normalize keeps level (US2-2), Wrap versus Pad edge impulse (US3). Tolerances in the header.
- [ ] T013 Run `tests/run.sh -q tests/modules/convolve`; save a figure of a star IR on a sparse source in both edge modes for Matt (offline).
- [ ] T014 [GATE ADR-1] Decide where the shared generator lives and how the IR spectrum is packed (separate pass pair, or conjugate separation in field 2).

**Checkpoint 0:** mirror tests pass; the packing check is on record.

## Phase 1: Build

- [ ] T030 Copy the DFT template into `src/f_convolve/gen_dft.py` (marked "to be shared"), extend for the stage list: minify-in, `fx fy` on source and on IR, multiply (complex, per bin), `iy ix`, magnify-out with gain and mix, `bypass_gate`. Skill: `jit-gen-codebox`.
- [ ] T031 `definition.py`, patcher build, drift test, menu entry, README row, `demo_convolve` stub, launcher regenerate. Skills: `vsynth-bpatcher`, `maxpat-json-authoring`.
- [ ] T032 `bench_convolve.py` per `bench-test-authoring`: GPU vs mirror on a dot, a line, noise; Gaussian IR vs blur; packing leak; Wrap versus Pad; changed source or IR appears in the same frame.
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

