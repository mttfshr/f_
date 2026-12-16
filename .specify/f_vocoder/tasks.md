# Tasks: f_vocoder

**Spec**: spec.md · **Plan**: plan.md · Created 2026-11-25 (Claude, offline). No module code yet.
**Build order**: sequential by phase; stop at each checkpoint. All work on main, commits per logical group.

Record format: date, who observed (offline Claude / live Matt), source (log path, commit).

**Gate convention:** a ticked `[GATE]` was decided by Matt on the date shown. Every gate here is open. **Bench runs need Matt's go, one named test, `-q`; Max runs of a scratch patch need Matt present.** Without asking, only the mirror's own tests: `tests/run.sh -q tests/modules/vocoder`.

## Decisions (Claude's recommendations, NOT YET CONFIRMED by Matt)

| Gate | Recommendation | Reverse it if |
|---|---|---|
| G1 | name `f_vocoder` | Matt prefers another |
| G2 | three bands, two crossovers, `f_crossover` units | Matt wants more bands |
| G3 | Phase 1 scratch patch from two shipped `f_crossover`; module structure by ADR-1 after the cost figure | n/a |
| G4 | envelope = blur of abs(band), sigma = `env_width` x band sigma, default 2 | the experiment says otherwise |
| G5 | both forms; default form chosen from the experiment | n/a |
| G6 | dials: `form`, `depth_low/mid/high` 0 to 2, `env_width`, `eps`, `gain_max`, `residual`, `mix_pct`, `bypass` | n/a |
| G7 | one outlet (result), clamped 0 to 1 | Matt wants envelope outlets |
| G8 | modulator unconnected = the carrier | n/a |
| G9 | per-channel envelopes (alternative: luma envelope) | the experiment prefers luma |
| G10, G11 | bypass = carrier; scalar dials only | n/a |
| G12 | makeup gain for Gain form decided from figures | n/a |
| G13 | no cost target before the first measurement | n/a |
| G14 | menu category chosen at T031 (`G-menu` closed 2026-12-16; chosen at build time) | n/a |

## Expected source layout

```
tests/modules/vocoder/{vocoder_experiment.py, vocoder_mirror.py, test_vocoder.py, bench_vocoder.py, bench_vocoder_module_cost.py}
src/f_vocoder/{definition.py, codebox_*.gen}      (stage list from ADR-1)
package/patchers/f_vocoder.maxpat    docs/f-reference/f_vocoder.md    package/help/f_vocoder.maxhelp
src/f_modules/menu.py (entry)    README.md (Patches row, demo_vocoder stub row)
```

## Phase 0: gates, experiment, mirror (BLOCKING)

- [ ] T001 [GATE N1, G1] Name. Folder is already `.specify/f_vocoder/`.
- [ ] T002 [GATE G2, G9] Band count; per-channel versus luma envelope.
- [ ] T003 [GATE Q1] Matt supplies one real image pair (carrier, modulator) and says whether the modulator is usually a camera or a generator.
- [ ] T004 [GATE G5, G12] Default form and makeup gain: decided from T011's figures, with Matt.
- [ ] T010 Read `tests/modules/crossover/crossover_mirror.py` and `src/f_crossover/codebox_blur.gen`; record the interface to reuse (split, blur, mirror edge).
- [ ] T011 **MATT'S GO**, then write and run `vocoder_experiment.py` (shared overview S1, part i): 3-band split, both forms, envelope at 2x band sigma, `eps` 0.02; two figures on the pair; record what is seen. Offline, NumPy via `uv run --no-project --with numpy python3`.
- [ ] T012 Write `vocoder_mirror.py` (float32, n-band list, both forms, `residual`, `mix`).
- [ ] T013 Write `test_vocoder.py`, expected values from the spec's closed forms: noise carrier plus half-textured modulator (US1-1), flat modulator (US1-2), modulator = carrier in Normalized form (US1-3, G8), `depth_k` 0 and 1 (US2), flat and impulse carriers with no NaN and the `gain_max` bound (US3). Tolerances in the header.
- [ ] T014 Run `tests/run.sh -q tests/modules/vocoder`.

**Checkpoint 0 (stop/go for the module):** T011's pictures. If the carrier's grain does not visibly follow the modulator on Matt's pair, stop and record; the gate row stays Waiting.

## Phase 1: Max look and structure decision

- [ ] T020 Build a scratch patch in `scratch/experiments/f_vocoder_two_crossover/`: two shipped `f_crossover` instances (carrier, modulator), a float32 `abs`-and-blur envelope stage on each modulator band, a hand-written float32 gain-and-sum pix. Skills: `max-patch-notation`, `maxpat-json-authoring` (scratch composition only).
- [ ] T021 Matt opens it and looks (live, with the date); record cost by eye only, no bench.
- [ ] T022 [GATE ADR-1] Structure A, B or C, with Matt, from T021 and a measured cost (T023).
- [ ] T023 **MATT'S GO**: a cost bench of the scratch patch at 512 squared and 1080p (one named test, `-q`, announce, Max foreground per `feedback_bench_steals_focus`). Record the log path.

**Checkpoint 1:** structure chosen and a cost figure on record.

## Phase 2: Build

- [ ] T030 Write the codeboxes for the chosen structure (envelope blur from `f_crossover`'s cascade; gain and sum; both forms; `bypass_gate`). Skill: `jit-gen-codebox`.
- [ ] T031 `definition.py`, patcher build, drift test, menu entry, README row, `demo_vocoder` stub, launcher regenerate. Skills: `vsynth-bpatcher`, `maxpat-json-authoring`.
- [ ] T032 `bench_vocoder.py` per `bench-test-authoring`: GPU vs mirror in both forms; identity case; flat carrier; no NaN; changed frame in the same frame; non-square round envelope blur.
- [ ] T033 **MATT'S GO**, run the bench and the scoped contract bench; log paths.
- [ ] T034 **MATT'S GO**, `bench_vocoder_module_cost.py`: cost Gain and Normalized forms at 512 squared and 1080p (NF-002). Target set after, with Matt.

## Phase 3: Looks, docs, preflight

- [ ] T050 Matt, live, on his own pair: does the carrier's grain follow the modulator's layout (record with the date).
- [ ] T051 Matt: per-band depth, both forms, bypass, empty modulator.
- [ ] T070 `docs/f-reference/f_vocoder.md`, inventory rows; helpfile (`f-helpfile` skill); Matt looks.
- [ ] T072 Preflight Part 1 (`module-preflight`), `test_gates.py` with Matt's go; Part 2 with Matt; then his go to move to `.specify/stable/f_vocoder/`.

## Record

- 2026-11-25 (Claude, offline): spec, plan and tasks written; nothing run.
