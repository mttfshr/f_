# Tasks: f_wavetable

**Spec**: spec.md · **Plan**: plan.md · Created 2026-11-25 (Claude, offline). No module code yet.
**Build order**: sequential by phase; stop at each checkpoint. All work on main, commits per logical group.

Record format: date, who observed (offline Claude / live Matt), source (log path, commit).

**Gate convention for this list:** a gate ticked here was decided by Matt on the date shown (from the spec). An unticked `[GATE]` is open and is Matt's decision; nothing here decides it. **Bench and contract-bench runs need Matt's go, one named test, `-q`** (CLAUDE.md). Without asking, only the mirror's own tests may run: `tests/run.sh -q tests/modules/wavetable`, for the thing just changed.

## Expected source layout

```
src/f_wavetable/{definition.py, codebox_wavetable.gen}
tests/modules/wavetable/{wavetable_mirror.py, test_wavetable.py, bench_wavetable.py, bench_wavetable_module.py}
package/patchers/f_wavetable.maxpat    docs/f-reference/f_wavetable.md    package/help/f_wavetable.maxhelp
src/f_modules/menu.py (entry)    README.md (Patches row, demo_wavetable Demos stub row)
tests/contracts/bench_modules.py (BYPASS_EXPECT row if needed)
```

## Phase 0: gates, reads, trace, mirror (BLOCKING)

Decided (from the spec):

- [x] T001 [GATE G1] DECIDED (Matt, 2026-11-24): name `f_wavetable`. Folder renamed from `f_wavetable_wfg` on 2026-11-25 (this session; `git mv`, uncommitted until the commit).
- [x] T002 [GATE G2] DECIDED (Matt, 2026-11-24): one module, a `mode` menu (Wavetable, Additive).
- [x] T003 [GATE G3] DECIDED (Matt, 2026-11-24): 2D table, x is waveform phase, y is the frame, `position` from a dial and an optional modulation texture; a 128x1 `f_util_profile` output is the one-frame case.
- [x] T004 [GATE G4] DECIDED (Matt, 2026-11-24): unconnected draws from a built-in procedural table.
- [x] T005 [GATE G5, G6] DECIDED (Matt, 2026-11-24): PWM is a phase warp, position modulation gets its own inlet; table values as given, output clamped 0..1, a `table` unipolar/bipolar menu.
- [x] T006 [GATE G7, G8] DECIDED (Matt, 2026-11-24): `vs_newTime` and `vs_sync` as `vs_wfg_3` (frame-counted); an optional second table inlet with its own `vs_inState`, the dial named `blend`.

Open gates (Matt decides):

- [ ] T007 [GATE G9] Additive mode: harmonic count and cap (placeholder default 16, max 64), normalization, signed amplitudes, `harmonics` above the table width.
- [ ] T008 [GATE G10] Interpolation and wrap at the table ends; `position wrap` option; seam crossfade for non-periodic tables.
- [ ] T009 [GATE G11] Orientation: stripes with `rotation` (proposed); whether a radial `coord` menu ships in v1.
- [ ] T010 [GATE G12] Built-in default table: which frames and how many (proposed sine, triangle, saw, pulse).
- [ ] T011 [GATE G13] Inlet set and polarity: dedicated inlets with black fallback (proposed) versus tagged textures for position mod and blend (`P-mod-textures`, `mod_inlets` `tag`).
- [ ] T012 [GATE G15] Unconnected detection: use the `vs_inState` flag and accept the lag of about 180 ms (proposed).
- [ ] T013 [GATE G16, G17] Table type and size (float32 recommended; x is always the wave axis; a `table axis` menu or an upstream rotate), and Additive anti-aliasing (none in v1, documented, proposed).
- [ ] T014 [GATE G18] Dial set and ranges (`mode`, `freq`, `rotation`, `position`, `blend`, `harmonics`, `fm`, `pm`, `pwm`, `phase`, `speed`, `table`, sync controls) with `vs_wfg_3`'s `vs_range` values; defaults.
- [ ] T015 [GATE G19, G20, G21] Cost target (set after the first bench); menu category (Patterns, proposed; `G-menu` stays open) and helpfile; verification tiers as proposed; and the generator's bypass result (a generator has no source; `f_lfo` and the dual-mode generators are the references; spec US8).

Reads (record the source in the line when done; per the CLAUDE.md reference table):

- [ ] T016 Read `skills/vsynth-bpatcher/SKILL.md` (Dual-Mode Generator, `vs_inState`, `render_dim`), `skills/jit-gen-codebox/SKILL.md` and its `references/sampling.md` and `numerics-and-limits.md`, `skills/bench-test-authoring/SKILL.md`.
- [ ] T017 Read `docs/vsynth-reference/patterns.md` ("Frame-Counted Time", "Triggers Are Bangs and One Global Reset") and `docs/vsynth-reference/vocabulary.md` for `vs_newTime`, `vs_sync`, `vs_inState`.
- [ ] T018 Re-read `~/Documents/Max 9/Packages/Vsynth/patchers/vs_wfg_3.maxpat` and `code/vs_wfg3.genjit`, and **finish the trace the spec left partial**: the full wiring of `vs_newTime` and `vs_sync` (`sync_lock`, `sync_invert`, `trig_res`), and which pix inlet maps to which gen `in N` (the spec inferred this). Record in the plan under ADR-5. Read only; do not edit the installed package.
- [ ] T019 Read `docs/f-reference/f_util_profile.md` (128x1 rows, 1x128 columns, 0..1 luminance) and `docs/f-reference/f_lfo.md` (a generator's bypass and unconnected behavior).
- [ ] T020 Read `P-mod-textures` in `.specify/gates.md` and `ideas/named_mod_textures.md` for the tagged-texture alternative (T011).

Mirror:

- [ ] T021 [US1] Write `tests/modules/wavetable/wavetable_mirror.py`: float32 table read with wrapped linear interpolation from two nearest taps at texel centers, aspect-correct stripes, `rotation`, phase `fract(x * freq * (1 + fm * in2) + pm * in3 - phase + time)` per `vs_wfg_3`.
- [ ] T022 [US1] Write `tests/modules/wavetable/test_wavetable.py` read cases: a 4x1 table 0, 1, 0, 1 at `freq` 1 interpolates with wrap; a 128x1 sine table matches analytic stripes; `rotation` 90 runs stripes along the other axis. Tolerance set at the first run and recorded.
- [ ] T023 [US2] Add frame scan to the mirror: `position` 0 and 1 equal the first and last frame, 0.5 the mix of two rows, a ramp texture on the position inlet gives per-pixel frames, clamped ends.
- [ ] T024 [US3] Add Additive: a single 1 at texel k is a sine at k times the fundamental, two texels sum, `harmonics` caps the count; normalization per the T007 answer.
- [ ] T025 [US4] Add FM, PM and the PWM phase warp (curve per T014): constant 0.5 on FM with `fm` 1 and `freq` 4 gives 6 stripes; PM from a ramp shifts the phase; PWM neutral gives the unwarped read; unconnected mods contribute nothing.
- [ ] T026 [US5] Add `blend`: 0 is table A, 1 is table B, 0.5 the mean of the two reads; nothing on table B means `blend` has no effect; tables of different widths read at their own normalized coordinates.
- [ ] T027 [US6] [US7] [US8] Add the built-in table (T010), outlet 1 equals `1 - outlet 0`, time wrap, `table` unipolar/bipolar mapping, NaN and out-of-range table texels contained, `position` out of 0..1 clamped.

**Checkpoint (Block 1)**: `tests/run.sh -q tests/modules/wavetable` passes for US1 to US8 closed forms; T007, T010 to T015 answered; the `vs_newTime`/`vs_sync` trace is recorded.
**Verify**: test: `tests/modules/wavetable/test_wavetable.py` (mirror only).

## Phase 1: Core read, built-in table, outlets (MVP)

**Goal**: US1 and US6: a table read, a built-in table when nothing is patched, valid outlets, bypass, menu entry.
**Independent Test**: a table of known texels reads out as its closed-form interpolation; an instance with no cords draws non-black stripes.
**Verify**: test: `tests/modules/wavetable/test_wavetable.py`; bench: `tests/modules/wavetable/bench_wavetable.py`; test: contract bench unconnected.

- [ ] T030 [US1] Write `src/f_wavetable/codebox_wavetable.gen` with the table read, `position` and the built-in table, `1 - out0` on outlet 1, and clamping; follow `skills/jit-gen-codebox/SKILL.md` (no `noise()`, rule 9 for sampling).
- [ ] T031 [US1] Count the statements of the codebox against the budget (about 250 per function, 450 per program); if the later phases will not fit, plan the additive branch as a second stage now.
- [ ] T032 [US1] [US6] Write `src/f_wavetable/definition.py` (dual-mode generator, `render_dim`, pix inlets for table A, `vs_inState` with `src_mode`-style flag, Params, `bypass_gate`, two float32 outlets), then `build/py.sh build/build_patcher.py`, `tests/build/test_drift.py`, JSON validate (offline).
- [ ] T033 Add the module to `src/f_modules/menu.py`, `build/py.sh build/generate_menu.py` and `--check`; README Patches row (110 characters) and the `demo_wavetable` `unbuilt` stub row in `## Demos` (FR-012); `build/py.sh build/generate_launch.py`.
- [ ] T034 [US1] Write `bench_wavetable.py` (known-texel tables through the real codebox against the mirror) offline; ask Matt for a go.
- [ ] T035 [US6] [US8] Contract bench: unconnected draws stripes at the render size (not 1x1, not black), bypass row per T015; add a `BYPASS_EXPECT` row only if the generic check fails. Run with Matt's go.
- [ ] T036 [US6] Matt, live: empty patch, add the module, scan `position`; patch and unpatch a table and note the lag; record the date.

**Checkpoint (Block 2)**: the read matches the mirror; the module draws stripes with no cords; bypass and outlets pass the contract bench.

## Phase 2: Scan and modulation

**Goal**: US2 and US4.
**Verify**: test: mirror closed forms for frame interpolation, FM, PM, phase warp; bench with ramps; manual: scan a table; patch a `vs_wfg_3` into FM.

- [ ] T040 [US2] Add the position-mod inlet (behind its own `vs_inState`) and the frame interpolation to the codebox and `definition.py`; rebuild and drift-check.
- [ ] T041 [US4] Add the FM, PM and PWM inlets, each behind its own `vs_inState`, and the phase terms; rebuild and drift-check.
- [ ] T042 [US2] [US4] Extend `bench_wavetable.py` with a ramp on position and constant and ramp modulators; ask Matt for a go.
- [ ] T043 [US2] [US4] Matt, live: scan a table; patch an existing `vs_wfg_3` into FM; record the date.

**Checkpoint (Block 3)**: stripes change smoothly across the picture from a ramp on position; FM, PM and the warp match the closed forms.

## Phase 3: Time and sync

**Goal**: US7.
**Verify**: test: outlet 1 = 1 - outlet 0, time wrap; bench: contract bench both outlets float32; manual: lock to a `vs_wfg_3`.

- [ ] T050 [US7] Wire `vs_newTime` and `vs_sync` controls (`speed`, `sync_lock`, `sync_invert`, `trig_res`) in `definition.py` as `vs_wfg_3`, per the T018 trace; rebuild and drift-check.
- [ ] T051 [US7] Record the units of `speed` at the first bench (the spec says they are recorded then).
- [ ] T052 [US7] Matt, live: lock it to a `vs_wfg_3` at the same `freq` and look; record the date.

**Checkpoint (Block 4)**: sync reset returns time to its start; both outlets are float32 and complementary.

## Phase 4: Blend and Additive

**Goal**: US5 and US3.
**Verify**: test: mirror mix and harmonic sum; bench GPU against mirror at max harmonics; manual: blend two profiles; `f_util_profile` of a striped image into Additive.

- [ ] T060 [US5] Add the table B inlet (own `vs_inState`) and `blend`; rebuild and drift-check.
- [ ] T061 [US3] Add the Additive branch (loop bounded by `harmonics`, cap per T007, normalization) in the same codebox or a second stage per T031; rebuild and drift-check.
- [ ] T062 [US5] [US3] Extend `bench_wavetable.py`: blend 0, 0.5, 1; a single harmonic at texel k; `harmonics` at its maximum at 1080p compiles and renders every frame; ask Matt for a go and report cost with the log path (G19, NF-001).
- [ ] T063 [US3] Matt, live: `f_util_profile` of a striped image patched in, in Additive mode; record the date (spec success criterion 4).

**Checkpoint (Block 5)**: blend equals the mean of the two reads at 0.5; Additive matches the mirror at the maximum count.

## Phase 5: Safety and docs

- [ ] T070 [US8] Confirm NaN or huge table texels leave the output finite and in 0..1 on the GPU, and `position` out of range clamps; extend the bench; ask Matt for a go.
- [ ] T071 Write `docs/f-reference/f_wavetable.md`: the table convention (x wave, y frame), `table` polarity, the `float32` recommendation, the unconnected lag, the `char` quantization warning; add the module's row (and I/O row) to `docs/f-reference/module-inventory.md`.
- [ ] T072 Helpfile `package/help/f_wavetable.maxhelp` through the `f-helpfile` skill, in a Claude session.
- [ ] T073 Run `module-preflight`; with Matt's go run `tests/run.sh -q tests/build/test_gates.py`; reconcile `.specify/gates.md`, `.specify/plan.md` and this file before closing (CLAUDE.md, Claims).

## Dependencies and execution order

Phase 0 blocks everything. Phase 1 blocks Phases 2 to 5. Phases 2 and 3 are independent after Phase 1 but both edit `definition.py`: run one at a time. Phase 4 needs Phases 1 and 2. Phase 5 last.

**Parallel opportunities**: T016 to T020 reads; T040 and T041 touch the same files, so not parallel.

## Implementation strategy

MVP first: Phase 0 and Phase 1, stop, and let Matt look at stripes from a table before adding scan and modulation. Add one capability per phase so the module stays buildable and benchable at each checkpoint.

## Notes

- A radial `coord` menu is not tasked; it enters only if T009 pulls it into v1.
- Stop at any checkpoint to validate; commit at each.
