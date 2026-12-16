# Tasks: f_freqshift

**Spec**: spec.md · **Plan**: plan.md · Created 2026-11-25 (Claude, offline). No module code yet. **Speculative: Phase 0 is a spike; every later phase is conditional on Matt's answer to Q5.**
**Build order**: sequential by phase; stop at each checkpoint. All work on main, commits per logical group. **Phase 2 waits for `f_convolve` Phase 1.**

Record format: date, who observed (offline Claude / live Matt), source (log path, commit).

**Gate convention:** a ticked `[GATE]` was decided by Matt on the date shown. Every gate here is open. **Bench runs need Matt's go, one named test, `-q`.** Without asking, only the mirror's own tests: `tests/run.sh -q tests/modules/freqshift`.

## Decisions (Claude's recommendations, NOT YET CONFIRMED by Matt)

| Gate | Recommendation | Reverse it if |
|---|---|---|
| G1 | name `f_freqshift` | Matt prefers another |
| G2 / Q5 | spike only; no module until Matt looks at the figures | Matt wants it built regardless |
| G3 | spectral route on the 256² DFT; no Gabor route | Matt prefers the band-limited Gabor version |
| G4 | `sideband` Both / Upper / Lower | n/a |
| G5 | dials `shift_x`, `shift_y` (cycles per frame), `sideband`, `output`, `window`, `mix_pct`, `bypass` | n/a |
| G6 | luma only | n/a |
| G7 | Real part or Magnitude; clamp at outlet | n/a |
| G8 | about 5 passes (inferred) | n/a |
| G9 | menu category at T031 if built (`G-menu` closed 2026-12-16; chosen at build time) | n/a |

## Expected source layout

```
tests/modules/freqshift/{freqshift_spike.py, freqshift_mirror.py, test_freqshift.py, bench_freqshift.py, bench_freqshift_module_cost.py}
src/f_freqshift/{definition.py, codebox_dft_*.gen, codebox_shift.gen, codebox_in.gen, codebox_out.gen}      (if built)
package/patchers/f_freqshift.maxpat    docs/f-reference/f_freqshift.md    package/help/f_freqshift.maxhelp      (if built)
```

## Phase 0: the spike (BLOCKING)

- [ ] T001 [GATE N1, G1] Name. Folder is already `.specify/f_freqshift/`.
- [ ] T010 **MATT'S GO**, then write and run `freqshift_spike.py`: an image of stripes at two frequencies, a ring-modulated version, a single-sideband version by half-plane masking in `fft2`, a time sequence of shifts (frames or a contact sheet); peak-frequency table before and after. Offline, NumPy via `uv run --no-project --with numpy python3`. Record what is seen.
- [ ] T011 Matt looks at the figures. [GATE Q5] Build or close.

**Checkpoint 0 (stop/go):** if close: write the `P-freqshift` row in `.specify/gates.md` (tripwire: a periodic-input use case appears), set this module's spec status to Parked, and stop. Everything below is skipped.

## Phase 1: Mirror and tests (only if build)

- [ ] T020 [GATE G4, G5, G7] Confirm the sideband rule, dial range (below Nyquist) and output default from T010's figures.
- [ ] T021 Write `freqshift_mirror.py` (integer-bin shift, half-plane mask, window, real or magnitude, float32).
- [ ] T022 Write `test_freqshift.py`, expected values from the spec's closed forms: two stripes at f1, f2 appear at f1+k0, f2+k0 with f2-f1 unchanged and no energy at f-k0 (US1-1), Both has both sidebands (US1-2), shift 0 is identity (US1-3), a grating shifted along and across its axis (US2). Tolerances in the header.
- [ ] T023 Run `tests/run.sh -q tests/modules/freqshift`.

## Phase 2: Build (after `f_convolve` T033)

- [ ] T030 Write `codebox_shift.gen` and the in and out stages; use the shared DFT stages (`f_convolve` ADR-1). Skill: `jit-gen-codebox`.
- [ ] T031 `definition.py`, patcher build, drift test, menu entry, README row, `demo_freqshift` stub, launcher regenerate. Skills: `vsynth-bpatcher`, `maxpat-json-authoring`.
- [ ] T032 `bench_freqshift.py` per `bench-test-authoring`: GPU vs mirror on stripes and a grating; no NaN; changed frame in the same frame.
- [ ] T033 **MATT'S GO**, run the bench and the scoped contract bench; log paths.
- [ ] T034 **MATT'S GO**, `bench_freqshift_module_cost.py` at 512 squared and 1080p; target set after, with Matt.

## Phase 3: Looks, docs, preflight

- [ ] T050 Matt, live: a `vs_wfg_3` grating in, a drifting shift out (drifting inharmonic stripes, recorded with the date).
- [ ] T070 `docs/f-reference/f_freqshift.md`, inventory rows; helpfile (`f-helpfile`) saying periodic inputs and the direction choice; Matt looks.
- [ ] T072 Preflight Part 1 (`module-preflight`), `test_gates.py` with Matt's go; Part 2 with Matt; then his go to move to `.specify/stable/f_freqshift/`.

## Record

- 2026-11-25 (Claude, offline): spec, plan and tasks written; nothing run.
