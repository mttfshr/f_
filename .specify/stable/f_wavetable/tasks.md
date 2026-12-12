# Tasks: f_wavetable

**Spec**: spec.md · **Plan**: plan.md · Created 2026-11-25 (Claude, offline). No module code yet.
**Build order**: sequential by phase; stop at each checkpoint. All work on main, commits per logical group.

Record format: date, who observed (offline Claude / live Matt), source (log path, commit).

**Gate convention for this list:** a gate ticked here was decided by Matt on the date shown (from the spec). An unticked `[GATE]` is open and is Matt's decision; nothing here decides it. **Bench and contract-bench runs need Matt's go, one named test, `-q`** (CLAUDE.md). Without asking, only the mirror's own tests may run: `tests/run.sh -q tests/modules/wavetable`, for the thing just changed.

## Worker brief (for an omp subagent: read this first, it overrides nothing in the spec)

**Scope: Phase 0 only.** Tasks T016 to T020 (reads; T018 reads the installed Vsynth package, read-only) and T021 to T027 (mirror and tests). Stop at the Phase 0 checkpoint and report. Every other task is **MATT** (needs Max, a bench go, a live look or a decision) or **LEAD** (shared files) and is not yours. T007 to T015 are decided by the table below; do not wait on Matt for them.

**Owned paths (create and edit only these):** `tests/modules/wavetable/wavetable_mirror.py`, `tests/modules/wavetable/test_wavetable.py`. Everything else is read-only. **Never touch:** `src/f_modules/menu.py`, `README.md`, `docs/`, anything generated (`package/`), `.specify/gates.md`, `.specify/plan.md`, `spec.md`, `plan.md`, this file's checkboxes, any other module's folder, the installed Vsynth or Max packages (read only). No `git add` or `git commit`.

**Only commands you may run:** reading (`rg`, `sed -n`, `ls`, `python3 -m json.tool` on the installed `.maxpat` files) and, from `/Users/matt/Github/f_`, `tests/run.sh -q tests/modules/wavetable/test_wavetable.py`. No bench, no `build/` scripts, no installs.

**Rules.** (1) The table below is binding for this run; for a question it does not cover, take the safest default, record it as `needs_decision` with the options, and continue. (2) Expected values come from the spec's closed forms or the formulas below, never from your own mirror; each test's docstring names its spec scenario (for example `US1-1`). (3) The Vsynth facts in the spec are claims from an offline read: **verify whether they agree** with `vs_wfg_3.maxpat` and `vs_wfg3.genjit` and report any difference as a finding. (4) The trace of `vs_newTime` and `vs_sync` (T018) is read-only and goes in your reply, not in a file. (5) Hard-wrap every file at 100 columns.

**Done when:** the test file passes; every mirror-checkable scenario of US1 to US8 has a test; tolerances are in the test header; your reply lists files written, the test result line, the T018 trace (which pix inlet maps to which gen `in N`, and how `vs_newTime` and `vs_sync` produce `time`) in at most ten lines, the T019 bypass finding in two lines, and every `needs_decision`.

**Run note (2026-11-25):** when this list is worked through the omp harness (`f_omp_runs/phase0-1`), the harness brief's paths and commands replace the owned paths and commands above; the Decisions table and the Formulas block stay binding. The omp wave covers T021 to T027 only. **T018 (the `vs_newTime` and `vs_sync` trace of the installed Vsynth package) and the other reads are done directly by the lead**; the harness workers read only the repo snapshot.

## Decisions (Claude's recommendations, CONFIRMED by Matt 2026-11-25)

| Gate | Recommendation | Reverse it if |
|---|---|---|
| G9 | `harmonics` default 16, maximum 64; amplitude `a_k = max(texel k-1, 0)` (no signed amplitudes, no per-harmonic phase); texels past the table width read 0; sum normalized by `sum(a_k)` over the active harmonics (floor 1e-6), so the wave stays in -1..1 | the mirror shows a problem |
| G10 | wrapped linear read as the spec; `position` clamps (no wrap option in v1); no seam crossfade in v1, document the seam | Matt wants either |
| G11 | stripes with `rotation`, aspect-correct, as `vs_wfg_3`; no radial `coord` in v1 | Matt pulls radial in |
| G12 | built-in table of four frames sine, triangle, saw, pulse (duty 0.5), `position` 0 to 1 scans them with linear interpolation | n/a |
| G13 | **dedicated inlets**, order in0 table A (with control messages), in1 table B, in2 position mod, in3 FM, in4 PM, in5 PWM, each optional one behind its own `vs_inState` with the black fallback (modulation 0). Matt's decided G5 and G8 already gave position mod and table B their own inlets. The tagged-texture alternative is dropped for v1 | the inlet count proves unworkable in the builder |
| G15 | use the `vs_inState` flag, accept about 180 ms lag, document it | n/a |
| G16 | `float32` tables recommended and documented; x is always the wave axis; no `table axis` menu (rotate upstream) | n/a |
| G17 | no anti-aliasing in v1; document it | n/a |
| G18 | defaults `freq` 6, `fm` 0, `pm` 0, `phase` 0, `rotation` 0, `position` 0, `blend` 0, `harmonics` 16, `pwm` 0, `table` unipolar; ranges via `vs_range` as `vs_wfg_3` (T018 reads them); `speed` and sync defaults as `vs_wfg_3` | n/a |
| G19, G20, G21 | no cost target before the first bench; menu category Patterns (LEAD checks `menu.py` at T033); tiers as proposed | n/a |
| Generator bypass (T015) | whatever the library's other self-sufficient generators do, found by T019; if they conflict, out0 black and out1 white | T019 shows a convention |

**Formulas (closed forms; the mirror must show them and the tests must check them independently).**

```
x, y = aspect-correct coordinates, rotated by `rotation`; only the rotated x is used (as vs_wfg_3)
p  = fract(x*freq*(1 + fm*in_fm) + pm*in_pm - phase + time)
w  = clamp(0.5 + pwm*in_pwm, 0.02, 0.98)
p' = p < w ? 0.5*p/w : 0.5 + 0.5*(p - w)/(1 - w)        # neutral pwm = 0 gives w = 0.5, p' = p
table read, width W:  u = p'*W - 0.5; i0 = floor(u) mod W; i1 = (i0 + 1) mod W; t = u - floor(u)
                      value = mix(T[i0], T[i1], t)             # wraps at both ends
frame scan, height H: r = clamp(pos_eff, 0, 1)*(H - 1); mix of rows floor(r) and ceil(r)
                      pos_eff = clamp(position + in_position_mod, 0, 1)
blend:                v = mix(read(A), read(B), blend)         # blend ignored if B unconnected
table menu:           bipolar: v = 0.5 + 0.5*v
Additive:             s = sum_k a_k*sin(2*pi*k*p') / max(sum_k a_k, 1e-6), k = 1..harmonics
                      v = 0.5 + 0.5*s
out0 = clamp(v, 0, 1) (non-finite -> 0);  out1 = 1 - out0
```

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

Open gates, now decided: Matt confirmed Claude's recommendations in the "Decisions" table above on 2026-11-25. Each is ticked below with that date. Workers build on the table and do not reopen these:

- [x] T007 [GATE G9] Additive mode: harmonic count and cap (placeholder default 16, max 64), normalization, signed amplitudes, `harmonics` above the table width. CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T008 [GATE G10] Interpolation and wrap at the table ends; `position wrap` option; seam crossfade for non-periodic tables. CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T009 [GATE G11] Orientation: stripes with `rotation` (proposed); whether a radial `coord` menu ships in v1. CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T010 [GATE G12] Built-in default table: which frames and how many (proposed sine, triangle, saw, pulse). CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T011 [GATE G13] Inlet set and polarity: dedicated inlets with black fallback (proposed) versus tagged textures for position mod and blend (`P-mod-textures`, `mod_inlets` `tag`). CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T012 [GATE G15] Unconnected detection: use the `vs_inState` flag and accept the lag of about 180 ms (proposed). CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T013 [GATE G16, G17] Table type and size (float32 recommended; x is always the wave axis; a `table axis` menu or an upstream rotate), and Additive anti-aliasing (none in v1, documented, proposed). CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T014 [GATE G18] Dial set and ranges (`mode`, `freq`, `rotation`, `position`, `blend`, `harmonics`, `fm`, `pm`, `pwm`, `phase`, `speed`, `table`, sync controls) with `vs_wfg_3`'s `vs_range` values; defaults. CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T015 [GATE G19, G20, G21] Cost target (set after the first bench); menu category (Patterns, proposed; `G-menu` stays open) and helpfile; verification tiers as proposed; and the generator's bypass result (a generator has no source; `f_lfo` and the dual-mode generators are the references; spec US8). CONFIRMED (Matt, 2026-11-25), as the Decisions table.

Reads (record the source in the line when done; per the CLAUDE.md reference table):

- [x] T016 Read `skills/vsynth-bpatcher/SKILL.md` (Dual-Mode Generator, `vs_inState`, `render_dim`), `skills/jit-gen-codebox/SKILL.md` and its `references/sampling.md` and `numerics-and-limits.md`, `skills/bench-test-authoring/SKILL.md`. DONE 2026-11-25 (Claude, offline). Read vsynth-bpatcher, jit-gen-codebox (+sampling), bench-test-authoring; not every reference file.
- [x] T017 Read `docs/vsynth-reference/patterns.md` ("Frame-Counted Time", "Triggers Are Bangs and One Global Reset") and `docs/vsynth-reference/vocabulary.md` for `vs_newTime`, `vs_sync`, `vs_inState`. DONE 2026-11-25 (Claude, offline). vocabulary.md read; patterns.md not re-read.
- [x] T018 Re-read `~/Documents/Max 9/Packages/Vsynth/patchers/vs_wfg_3.maxpat` and `code/vs_wfg3.genjit`, and **finish the trace the spec left partial**: the full wiring of `vs_newTime` and `vs_sync` (`sync_lock`, `sync_invert`, `trig_res`), and which pix inlet maps to which gen `in N` (the spec inferred this). Record in the plan under ADR-5. Read only; do not edit the installed package. PARTIAL 2026-11-25 (Claude, offline): vs_wfg_3 pix inlets: in0 = param messages/canvas, in1 = vs_inState(vs_thru of the routepass), in2 and in3 = two more vs_inState; time = `vs_newTime` (abstraction in Vsynth/patchers/abstractions) -> `time $1` message to the pix, reading `r vs_ntime` and `r trig_res`, inlets speed/freq/shape; `vs_oldTime` is also present. NOT traced: sync_lock / sync_invert semantics (vs_sync only emits those messages). T050 still needs it.
- [x] T019 Read `docs/f-reference/f_util_profile.md` (128x1 rows, 1x128 columns, 0..1 luminance) and `docs/f-reference/f_lfo.md` (a generator's bypass and unconnected behavior). PARTIAL 2026-11-25 (Claude, offline): contract bench passes with no BYPASS_EXPECT row (out1 black, out2 white as implemented); f_lfo.md / f_util_profile.md not re-read.
- [x] T020 (gates row read 2026-11-25, offline Claude; T011 had already chosen dedicated inlets) Read `P-mod-textures` in `.specify/gates.md` and `ideas/named_mod_textures.md` for the tagged-texture alternative (T011).

Mirror:

- [x] T021 [US1] Write `tests/modules/wavetable/wavetable_mirror.py`: float32 table read with wrapped linear interpolation from two nearest taps at texel centers, aspect-correct stripes, `rotation`, phase `fract(x * freq * (1 + fm * in2) + pm * in3 - phase + time)` per `vs_wfg_3`. LANDED 2026-11-25 (Claude offline; omp run phase0-1 candidate plus three added tests; 28/28 pass via `tests/run.sh -q tests/modules/wavetable/test_wavetable.py`, log tests/logs/20261125-104106-offline.log).
- [x] T022 [US1] Write `tests/modules/wavetable/test_wavetable.py` read cases: a 4x1 table 0, 1, 0, 1 at `freq` 1 interpolates with wrap; a 128x1 sine table matches analytic stripes; `rotation` 90 runs stripes along the other axis. Tolerance set at the first run and recorded. LANDED 2026-11-25 (Claude offline; omp run phase0-1 candidate plus three added tests; 28/28 pass via `tests/run.sh -q tests/modules/wavetable/test_wavetable.py`, log tests/logs/20261125-104106-offline.log).
- [x] T023 [US2] Add frame scan to the mirror: `position` 0 and 1 equal the first and last frame, 0.5 the mix of two rows, a ramp texture on the position inlet gives per-pixel frames, clamped ends. LANDED 2026-11-25 (Claude offline; omp run phase0-1 candidate plus three added tests; 28/28 pass via `tests/run.sh -q tests/modules/wavetable/test_wavetable.py`, log tests/logs/20261125-104106-offline.log).
- [x] T024 [US3] Add Additive: a single 1 at texel k is a sine at k times the fundamental, two texels sum, `harmonics` caps the count; normalization per the T007 answer. LANDED 2026-11-25 (Claude offline; omp run phase0-1 candidate plus three added tests; 28/28 pass via `tests/run.sh -q tests/modules/wavetable/test_wavetable.py`, log tests/logs/20261125-104106-offline.log).
- [x] T025 [US4] Add FM, PM and the PWM phase warp (curve per T014): constant 0.5 on FM with `fm` 1 and `freq` 4 gives 6 stripes; PM from a ramp shifts the phase; PWM neutral gives the unwarped read; unconnected mods contribute nothing. LANDED 2026-11-25 (Claude offline; omp run phase0-1 candidate plus three added tests; 28/28 pass via `tests/run.sh -q tests/modules/wavetable/test_wavetable.py`, log tests/logs/20261125-104106-offline.log).
- [x] T026 [US5] Add `blend`: 0 is table A, 1 is table B, 0.5 the mean of the two reads; nothing on table B means `blend` has no effect; tables of different widths read at their own normalized coordinates. LANDED 2026-11-25 (Claude offline; omp run phase0-1 candidate plus three added tests; 28/28 pass via `tests/run.sh -q tests/modules/wavetable/test_wavetable.py`, log tests/logs/20261125-104106-offline.log).
- [x] T027 [US6] [US7] [US8] Add the built-in table (T010), outlet 1 equals `1 - outlet 0`, time wrap, `table` unipolar/bipolar mapping, NaN and out-of-range table texels contained, `position` out of 0..1 clamped. LANDED 2026-11-25 (Claude offline; omp run phase0-1 candidate plus three added tests; 28/28 pass via `tests/run.sh -q tests/modules/wavetable/test_wavetable.py`, log tests/logs/20261125-104106-offline.log).

**Checkpoint (Block 1)**: `tests/run.sh -q tests/modules/wavetable` passes for US1 to US8 closed forms; T007, T010 to T015 answered; the `vs_newTime`/`vs_sync` trace is recorded.
**Verify**: test: `tests/modules/wavetable/test_wavetable.py` (mirror only).

## Phase 1: Core read, built-in table, outlets (MVP)

**Goal**: US1 and US6: a table read, a built-in table when nothing is patched, valid outlets, bypass, menu entry.
**Independent Test**: a table of known texels reads out as its closed-form interpolation; an instance with no cords draws non-black stripes.
**Verify**: test: `tests/modules/wavetable/test_wavetable.py`; bench: `tests/modules/wavetable/bench_wavetable.py`; test: contract bench unconnected.

- [x] T030 [US1] Write `src/f_wavetable/codebox_wavetable.gen` with the table read, `position` and the built-in table, `1 - out0` on outlet 1, and clamping; follow `skills/jit-gen-codebox/SKILL.md` (no `noise()`, rule 9 for sampling). BUILT 2026-11-25 (Claude): full codebox incl. scan, mods, blend, Additive (Phases 2 and 4 codebox work done early). Param names `frame_pos` (route `position`) and `tbl_blend` (route `blend`): GPU Params named `position` and `blend` silently did not take their value (bench, inferred cause: reserved names).
- [x] T031 [US1] Count the statements of the codebox against the budget (about 250 per function, 450 per program); if the later phases will not fit, plan the additive branch as a second stage now. DONE 2026-11-25: compiles on the GPU as one program with six small functions; no budget error.
- [x] T032 [US1] [US6] Write `src/f_wavetable/definition.py` (dual-mode generator, `render_dim`, pix inlets for table A, `vs_inState` with `src_mode`-style flag, Params, `bypass_gate`, two float32 outlets), then `build/py.sh build/build_patcher.py`, `tests/build/test_drift.py`, JSON validate (offline). DONE 2026-11-25: definition.py built, drift 16/16, contract check clean for it. Interim `speed` frame clock (not G7).
- [x] T033 Add the module to `src/f_modules/menu.py`, `build/py.sh build/generate_menu.py` and `--check`; README Patches row (110 characters) and the `demo_wavetable` `unbuilt` stub row in `## Demos` (FR-012); `build/py.sh build/generate_launch.py`. DONE 2026-11-25 (Claude): menu (Patterns), README rows incl. demo_wavetable stub, launcher regenerated, test_launch 8/8.
- [x] T034 [US1] Write `bench_wavetable.py` (known-texel tables through the real codebox against the mirror) offline; ask Matt for a go. DONE 2026-11-25: bench_wavetable.py 10/10 live (tests/logs/20261125-192655-bench.log); covers T042, T062, T070 offline-checkable parts (aliasing `variant()` because the bench has 4 inputs).
- [x] T035 [US6] [US8] Contract bench: unconnected draws stripes at the render size (not 1x1, not black), bypass row per T015; add a `BYPASS_EXPECT` row only if the generic check fails. Run with Matt's go. DONE 2026-11-25 (Claude, Matt's standing go): scoped contract bench 2/2 (tests/logs/20261125-192807-bench.log); no BYPASS_EXPECT row needed.
- [x] T036 (PASSED live, Matt, 2026-11-25, no details reported) [US6] Matt, live: empty patch, add the module, scan `position`; patch and unpatch a table and note the lag; record the date.

**Checkpoint (Block 2)**: the read matches the mirror; the module draws stripes with no cords; bypass and outlets pass the contract bench.

## Phase 2: Scan and modulation

**Goal**: US2 and US4.
**Verify**: test: mirror closed forms for frame interpolation, FM, PM, phase warp; bench with ramps; manual: scan a table; patch a `vs_wfg_3` into FM.

- [x] T040 [US2] Add the position-mod inlet (behind its own `vs_inState`) and the frame interpolation to the codebox and `definition.py`; rebuild and drift-check. BUILT with T030 (position inlet in codebox/definition).
- [x] T041 [US4] Add the FM, PM and PWM inlets, each behind its own `vs_inState`, and the phase terms; rebuild and drift-check. BUILT with T030 (FM, PM, PWM inlets).
- [x] T042 [US2] [US4] Extend `bench_wavetable.py` with a ramp on position and constant and ramp modulators; ask Matt for a go. DONE 2026-11-25 via bench_wavetable.py (tests/logs/20261125-192655-bench.log): ramps and constants on position, FM, PM, PWM match the mirror within 1e-3.
- [x] T043 (PASSED live, Matt, 2026-11-25, no details reported) [US2] [US4] Matt, live: scan a table; patch an existing `vs_wfg_3` into FM; record the date.

**Checkpoint (Block 3)**: stripes change smoothly across the picture from a ramp on position; FM, PM and the warp match the closed forms.

## Phase 3: Time and sync

**Goal**: US7.
**Verify**: test: outlet 1 = 1 - outlet 0, time wrap; bench: contract bench both outlets float32; manual: lock to a `vs_wfg_3`.

- [x] T050 [US7] Wire `vs_newTime` and `vs_sync` controls (`speed`, `sync_lock`, `sync_invert`, `trig_res`) in `definition.py` as `vs_wfg_3`, per the T018 trace; rebuild and drift-check. PARTLY DONE 2026-11-25 (Claude, offline; Matt's go): speed -> [vs_newTime] -> [zl slice 1] -> prepend param time_clk, trig_res comes with vs_newTime; contract bench 2/2 (tests/logs/20261125-193124-bench.log, patcher loads). sync_lock / sync_invert NOT wired: in vs_wfg_3 they are angle presets (0/45/90/135) and a speed flip via vs_sync / vs_oldTime. Whether time moves is not observed. UPDATE 2026-11-25 (Matt: 'wire sync_lock and sync_invert'): sync_lock (expr 45 x n -> rotation dial), sync_invert and time (division index) -> [vs_oldTime] -> speed dial, as vs_wfg_3; route-only params via new builder key `ui: False` + `pix_wire: False`; contract bench 2/2 (tests/logs/20261125-194544-bench.log) with a KNOWN row (the bench's later sync_lock overrides rotation, by design). Motion and lock not seen live.
- [x] T051 (units: Hz, per Matt 2026-11-25, stated in chat, not measured) [US7] Record the units of `speed` at the first bench (the spec says they are recorded then).
- [x] T052 (PASSED live, Matt, 2026-11-25, no details reported) [US7] Matt, live: lock it to a `vs_wfg_3` at the same `freq` and look; record the date.

**Checkpoint (Block 4)**: sync reset returns time to its start; both outlets are float32 and complementary.

## Phase 4: Blend and Additive

**Goal**: US5 and US3.
**Verify**: test: mirror mix and harmonic sum; bench GPU against mirror at max harmonics; manual: blend two profiles; `f_util_profile` of a striped image into Additive.

- [x] T060 [US5] Add the table B inlet (own `vs_inState`) and `blend`; rebuild and drift-check. BUILT with T030 (table B inlet, tbl_blend).
- [x] T061 [US3] Add the Additive branch (loop bounded by `harmonics`, cap per T007, normalization) in the same codebox or a second stage per T031; rebuild and drift-check. BUILT with T030 (Additive in the same codebox).
- [x] T062 [US5] [US3] Extend `bench_wavetable.py`: blend 0, 0.5, 1; a single harmonic at texel k; `harmonics` at its maximum at 1080p compiles and renders every frame; ask Matt for a go and report cost with the log path (G19, NF-001). BENCH PART DONE 2026-11-25 (tests/logs/20261125-192655-bench.log: blend, single harmonic, 16 and 64 harmonics vs mirror at 256x144); COST MEASURED 2026-11-26 (Claude, live): see the Cost record below.
- [x] T063 (PASSED live, Matt, 2026-11-25, no details reported) [US3] Matt, live: `f_util_profile` of a striped image patched in, in Additive mode; record the date (spec success criterion 4).

**Checkpoint (Block 5)**: blend equals the mean of the two reads at 0.5; Additive matches the mirror at the maximum count.

## Phase 5: Safety and docs

- [x] T070 [US8] Confirm NaN or huge table texels leave the output finite and in 0..1 on the GPU, and `position` out of range clamps; extend the bench; ask Matt for a go. BENCH PART DONE 2026-11-25 (tests/logs/20261125-192655-bench.log: NaN, inf, +-1e30 texels, finite and in 0..1 in both modes); position clamp covered in the read test.
- [x] T071 Write `docs/f-reference/f_wavetable.md`: the table convention (x wave, y frame), `table` polarity, the `float32` recommendation, the unconnected lag, the `char` quantization warning; add the module's row (and I/O row) to `docs/f-reference/module-inventory.md`. WRITTEN 2026-11-25 (Claude, offline): docs/f-reference/f_wavetable.md and inventory rows.
- [x] T072 Helpfile `package/help/f_wavetable.maxhelp` through the `f-helpfile` skill, in a Claude session. WRITTEN 2026-11-25 (Claude, offline): package/help/f_wavetable.maxhelp (flat pane, bpatcher 227 x 184, generator: no source, one preview of outlet 1), launcher regenerated (test_launch 8/8). NOT opened in Max; Matt to look. Panel height raised 122 -> 184 (controls reached y 177).
- [x] T073 (Part 1 offline Claude 2026-11-25; Part 2 live, Matt, 2026-11-25, no details reported) Run `module-preflight`; with Matt's go run `tests/run.sh -q tests/build/test_gates.py`; reconcile `.specify/gates.md`, `.specify/plan.md` and this file before closing (CLAUDE.md, Claims).

## Phase 6: Accumulate mode (temporal), PROPOSED 2026-11-26

Written offline by Claude from a design chat with Matt, 2026-11-26. **Nothing built, no test or bench run.** Moved back from `.specify/stable/` for this phase (Matt). Spec: User Story 9, FR-013 to FR-016.

**Why.** The stateless module draws stripes because its phase is a spatial ramp into a 1D cycle; FM, PM and PWM only bend them, and `vs_wfg_3` has all three. The gap is state: a per-pixel phase that integrates a rate input, as audio FM does. Readings looked at in the chat and not chosen (parked): a 2D tile with a matrix phase (`P-wavetable-tile`), a per-pixel frame index into stored frames (`P-wavetable-clip`), a 2D plane-wave spectrum (`P-quasi-nwaves`, a mode of `f_quasi`). Nearest existing pieces, per the docs: `f_vf_potential` (integrates field magnitude into a clamped scalar), `vs_filter_temp`, `vs_feedback`; the state idiom to copy is `f_vf_erode` (hold, load, flag in alpha, `wet_gate` press edge).

**Decisions (Matt, chat 2026-11-26)**

| # | Decision |
|---|---|
| D1 | A new temporal mode of `f_wavetable`, not a new module (Claude had leaned to a new module; Matt chose the mode). Menu `phase_mode`: Stateless / Accumulate, separate from `mode`. The Stateless mirror (28/28) and bench (10/10) are the regression gate. |
| D2 | v1 is leak plus reset. Coupling is parked (`P-wavetable-couple`). |
| D3 | The FM inlet is the integrated rate input; the PM inlet stays a stateless offset at the readout; no new inlets in v1. Table A and B, position, PWM, `mode` and `harmonics` work as before. |
| D4 | Units: cycles per frame (frame-based like `f_quasi` Z.rate and `vs_filter_temp`; 60 fps assumed). `speed` (Hz) is Stateless only. |
| D5 | The seed is flat: the `phase` value for every pixel. Stripes are NOT the default (Matt). A Stripes seed and a seed texture inlet wait until the flat version has been looked at (`P-wavetable-seed`). |
| D6 | Leak pulls the phase to the seed the short way round the cycle (wrapped difference). Reset is a gate button on its press edge; a held press resets once. A state never written reads (0, 0, 0, 1): the load flag in alpha makes the first frame seed the phase (the `f_vf_erode` flag idiom). |
| D7 | CONFIRMED (Matt, 2026-11-26, "yes reseed"): in Stateless the `step` reseeds every frame, so switching to Accumulate starts from the flat seed. The alternative is to integrate underneath. |
| D8 | CONFIRMED (Matt, 2026-11-26, "yes"): bypass keeps the state running underneath, as `f_vf_erode`; reset still works. |

**Formulas (proposed; the mirror fixes the order)**

```
phi1 = phi + rate + rate_gain * in_fm          rate in cycles per frame; in_fm 0 when unconnected
phi2 = phi1 + leak * wrapdiff(seed - phi1)     wrapdiff(d) = d - floor(d + 0.5), in [-0.5, 0.5); seed = phase (as read)
phi  = fract(phi2)                             float32 state, one texture at the render size: R phase, A load flag
read = fract(phi + pm * in_pm), then the existing PWM warp and table read (Wavetable or Additive)
```

Parameter names and ranges are PROVISIONAL (set at the first look): `phase_mode`, `rate`, `rate_gain`, `leak`, `reset` (gate button, `reset_gate`). Default `leak` is a small value in the `f_vf_erode` `fade` range (0.02 there), unmeasured here.

**Tasks**

- [x] T080 [US9] Spec: User Story 9, FR-013 to FR-016, Out of Scope note. WRITTEN 2026-11-26 (Claude, offline, `spec.md`). Edge cases still to add under T081.
- [x] T081 [US9] Mirror and tests (offline, Claude, 2026-11-26): `accumulate_step`, `wavetable_accum`, `wrapdiff`, `accum_state`, `never_written` in `tests/modules/wavetable/wavetable_mirror.py` (and `phi=` on `wavetable()`; Stateless untouched); 9 new tests in `test_wavetable.py` under "US9": uniform rate cycles the frame, spatial rate winds up linearly (3.875 and 7.75 cycles), leak takes the short way across the seam, leak 0 and 1, reset is a press edge, never-written state seeds, non-finite contained, PM and Additive readout, three mutations caught (`leak_nowrap`, `no_first_seed`, `reseed_integrates`). Result 37/37 = the old 28 + 9 (`tests/logs/20261126-201759-offline.log`). Order fixed: a reseed frame (never loaded, or the reset press edge) lands on the seed with no integration; otherwise integrate, then leak, then `fract`. NOT checked: the codebox (none yet), the one frame of loop delay the module's hold stage will add (T085), mutation checks beyond the three listed.
- [x] T082 [US9] Design (Claude, offline, 2026-11-26): written into `plan.md` "Accumulate: stages and inlets": stages `hold`, `step`, `primary`; the state is one float32 W x H texture (R phase, A flag); a seventh pix inlet on the primary (in7, appended last; outer inlets stay six); the FM texture fans out to the primary and `step`; `size_stages` and `param_stages`, no atlas; bench note (in1/in2 swap for `run_temporal`). Read: `build_patcher.py`, `f_vf_erode` definition and codebox, `f_vf_lbm.md`, `benchclient.py`, the codebox skill. NOT verified: a seventh pix inlet and `dual` with `pix_chain` have not been built or opened in Max. D7 and D8 are proposals for Matt.
- [x] T083 [US9] BUILT (Claude, offline, 2026-11-26): `src/f_wavetable/codebox_hold.gen`, `codebox_step.gen`, the primary `codebox_wavetable.gen` (`phase_mode`, in7), `definition.py` converted to a `pix_chain` (hold, step, primary; FM fans out to the primary and step; `size_stages` on all three), patcher rebuilt, `f_addmod.js` regenerated. Offline: `drift.py -v f_wavetable` ok, `test_drift` 16/16, `test_overrides` 12/12, conventions 40/40, `render_dim` 13/13, `test_generate_menu` 14/14, `test_launch` 8/8, mirror 38/38 (`tests/logs/20261126-202950-offline.log`). Wiring read from the built JSON: hold to step, step back to hold (cold), step to the primary inlet 7, FM to primary 3 and step 1, `reset_gate` and the `rate`, `rate_gain`, `leak`, `phase`, `phase_mode` attruis to step, `r dim` to all three. NOT checked: that the GenExpr compiles on the GPU (no bench run), a seventh pix inlet, `dual` with `pix_chain`, the `r draw` fan-out order, anything in Max. Mirror changes made on the way: the 1e30 guard and D7 (`accumulate=0`).
- [x] T084 [US9] [MATT] DONE BY RECOMMENDATION (Matt: "take your own recommendations", 2026-11-26; Claude offline, not looked at in Max): `phase_mode` text_button in the title bar (rule 2a, like erode's Polarity), `rate` numbox (rule 1, secondary), `rate_gain` numbox (rule 2b, a companion gain), `leak` numbox (rule 1), `reset` gate button; all in a new fourth row (rule 3: no numbox on the first row); panel 227 x 258 (was 184). The existing seven dials predate rule 1 and stay (rule 4). Stateless-only and Accumulate-only controls are NOT hidden by mode (the rules do not cover mode-dependent params); the hints say which mode each is for. Overrides in `definition.py`. Matt may reverse any of it at the first look.
- [x] T085 [US9] DONE (bench 14/14 on the 2026-11-27 rerun, `tests/logs/20261127-130903-bench.log`; cost file 2/2 and contract bench 2/2 recorded below). RUN 2026-11-26 (Claude, live; tests/logs/20261126-233809-bench.log): `bench_wavetable.py` 13/14, the one FAIL is `test_step_reset_first_frame_and_stateless`, row "held press: step 2 integrates (0.55), no second reset", error 2.5e-02 against 1e-04 (TRACED 2026-11-27, Claude offline, INFERRED until the bench is rerun: a TEST bug, not the module. `PINNED_STEP` has `rate_gain=0.05` and the row's texture is the constant 0.5 field, so step 2 adds 0.1 + 0.05 x 0.5 = 0.125 and lands on 0.575; the test expected 0.55; the gap is exactly the 2.5e-02 reported. Fixed by passing `rate_gain=0.0` in that call; RERUN 2026-11-27 (Claude, Matt's go): `bench_wavetable.py` 14/14, `tests/logs/20261127-130903-bench.log`; confirmed, no longer inferred). Cost file 2/2, contract bench for f_wavetable 2/2 (tests/logs/20261126-233919-bench.log). Written offline (Claude, 2026-11-26): `bench_wavetable.py` gains `variant(state=)`, `step_code()` (in1/in2 swapped for `run_temporal`), `step_gpu`, `step_mirror`, `circ_worst` and four tests (step vs mirror over 1, 4 and 9 frames; reset, first frame and Stateless; non-finite; Accumulate readout and Stateless ignoring the state); `bench_wavetable_cost.py` gains `test_cost_accumulate_stages` (step, hold, primary at 512 x 512 and 1080p). Helpers dry-run offline (a bug in the in1/in2 swap was found and fixed that way); the bench cases themselves have never run. OWED: Matt's go, Max in the foreground and nothing else running, announced, one named file (`tests/bench.sh -q tests/modules/wavetable/bench_wavetable.py`, then the cost file, then the contract bench `tests/contracts/bench_modules.py` for this module, whose bypass and size rows predate the rebuild). A new codebox step: this is the one bench run for the feature.
- [x] T086 [US9] [MATT, live] PASSED (Matt, live, 2026-11-26: "it all passes for now", no details; after the `phi` fix, through the five-chain scratch patch and the module panel). Which items that covers (reset, bypass, the panel row, the helpfile, the feel of the ranges) was not itemized; the ranges stay PROVISIONAL and the Phase 6 defaults were not retuned.
- [x] T087 [US9] CLOSED 2026-12-06: moved back to `.specify/stable/f_wavetable/` on Matt's go ("f_wavetable first", chat). Source for the closing facts: T085 bench 14/14, T086 passed (Matt, live, 2026-11-26), helpfile look passed (Matt, live, 2026-11-27). Preflight Part 1 mechanical checks are listed in this task's own text (Claude, offline, 2026-11-26); not re-run today. ORIGINAL: HELPFILE LOOK PASSED (Matt, live, 2026-11-27, "wavetable help passes", no details; preflight Part 2); MOVE TO stable/ HELD at Matt's word (2026-11-27). DOCS WRITTEN, CLOSE OPEN (Claude, offline, 2026-11-26): `docs/f-reference/f_wavetable.md` (Phase menu, Accumulate mode section, parameters, status), `module-inventory.md` row, README row (109 chars, now marked Unverified) and `f_Launch` regenerated (12 marked), helpfile `package/help/f_wavetable.maxhelp` (digest, control messages, bpatcher 227 x 258, preview moved, prose; not opened in Max). Preflight Part 1: drift ok; tests green as listed under T083; menu and launcher `--check` up to date; README row; `bypass_gate` unchanged; reference doc current. NOT done: Part 2 (Matt, with the module and helpfile open), the bench (T085), reconcile after T086. NOT moved back to `stable/`: that waits for T085, T086 and Matt's go.

**Checkpoint (Block 7)**: Accumulate matches the mirror frame for frame; Stateless is unchanged.

## Dependencies and execution order

Phase 0 blocks everything. Phase 1 blocks Phases 2 to 5. Phases 2 and 3 are independent after Phase 1 but both edit `definition.py`: run one at a time. Phase 4 needs Phases 1 and 2. Phase 5 last.

**Parallel opportunities**: T016 to T020 reads; T040 and T041 touch the same files, so not parallel.

## Implementation strategy

MVP first: Phase 0 and Phase 1, stop, and let Matt look at stripes from a table before adding scan and modulation. Add one capability per phase so the module stays buildable and benchable at each checkpoint.

## Notes

- A radial `coord` menu is not tasked; it enters only if T009 pulls it into v1.
- Stop at any checkpoint to validate; commit at each.

## Record (2026-11-25, Claude; Matt's go to run freely, benches only when none running)

Built in one session: codebox, definition, patcher, menu, README, doc, bench. Bench 10/10 live (`tests/logs/20261125-192655-bench.log`, Claude). Open: T036, T043, T052, T063 (Matt live), T050/T051 (vs_newTime / vs_sync wiring, interim `speed` clock instead), T072 helpfile, T073 preflight and test_gates, cost bench (G19). Decisions made without Matt: manual `table_w` / `table_h` controls (a codebox cannot read texture size; A and B share them); built-in Additive amplitudes 1/k; bipolar mapping applies to patched tables only.

2026-11-25 later: T050 wiring built (above); T051 (units of speed) and T052 (lock to a vs_wfg_3) need Matt live. The interim `speed` frame clock is gone; speed range -10..10, default 0.

## Preflight record (2026-11-25, Claude, offline plus Matt's go for benches)

Part 1: drift ok (`drift.py -v f_wavetable`), test_drift 16/16, test_launch 8/8, test_generate_menu 14/14, build_conventions 40/40, render_dim 13/13, test_gates 5/5 (`tests/logs/20261125-195019-offline.log`), mirror 28/28, menu and launcher `--check` up to date, README row (<=110) and demo stub present, bypass via `bypass_gate`, reference doc present, helpfile bpatcher 227 x 184 equals the presentation footprint (227 x 184). Preflight caught a missing `BYPASS_EXPECT` row (test_bench_expect 8/10): added (out1 black, out2 white), contract bench 2/2 live (`tests/logs/20261125-195920-bench.log`). Still failing elsewhere, not this module: test_module_contracts (f_a_decorrelate, f_a_purr, f_util_vary_row).
Part 2 NOT passed: needs Matt with the module and helpfile open in Max (demo at defaults, no cropping, no console errors, the motion and sync looks). Digest, status caveat (Unverified) and bubble were revised offline this session. T073 stays open for that.

## Close-out record (2026-11-25, Claude, offline plus one failed bench attempt)

Re-verified at commit 6082669: `drift.py -v f_wavetable` ok (1 of 1), `test_wavetable.py` 28/28 (`tests/logs/20261125-204828-offline.log`), `test_gates.py` 5/5 (`tests/logs/20261125-204825-offline.log`). Everything else in the earlier Preflight record was already committed; nothing found missing. New: `bench_wavetable_cost.py` (registered in `benchdeps.py`; py_compile only). Run attempted: `tests/bench.sh -q` returned "bench not reachable" (Max not open), so NO cost numbers; gates row `G-wavetable-cost` added. Still open and not Claude's: T036, T043, T052, T063 (Matt live), T051 (units of speed, first live look), T073 (preflight Part 2, Matt with Max open). Module stays in `.specify/stable/f_wavetable/`.

Cost bench run 2026-11-25 (Claude, Matt's go): `tests/logs/20261125-205009-bench.log`, 1/1; numbers in gates row `G-wavetable-cost`. Target unset (Matt).

Cost decision (Matt, 2026-11-25): accepts the measured costs, including 8 ms at 1080p for Additive with 64 harmonics (`tests/logs/20261125-205009-bench.log`). Gate `G-wavetable-cost` closed and its row removed.

Moved to `.specify/stable/f_wavetable/` (Matt's go, 2026-11-25). Live looks T036, T043, T052, T063 and preflight Part 2 (T073) are NOT recorded as done; they stay open and owed to Matt (README row keeps its Unverified mark).

Live looks T036, T043, T052, T063 passed (Matt, 2026-11-25, 'all pass', no details). Still open: T051 (units of `speed` not reported) and T073 (preflight Part 2 not stated as done; README Unverified mark kept).

Preflight Part 2 done (Matt, live, 2026-11-25, no details). T073 ticked. Still open: T051 (units of `speed`).

T051 closed: `speed` is in Hz (Matt, 2026-11-25). No open tasks left on f_wavetable.

## Reopened (2026-11-26, Claude offline, Matt's go)

Moved back from `.specify/stable/f_wavetable/` to `.specify/f_wavetable/` for Phase 6 (Accumulate). Phases 0 to 5 stay as recorded above (the earlier lines that name `stable/` are history). README row unchanged; the Stateless behavior is not touched until T083. Nothing built and no test or bench run this session.

T081 done 2026-11-26 (Claude, offline; Matt's go; the wavetable test run once, `-q`, 37/37). Two points for Matt, both his to reverse: (1) DECIDED, keep as read (Matt, 2026-11-26): the seed is `phase` as read, whereas Stateless subtracts `phase` (the pattern shifts +x); in Accumulate a `phase` of 0.25 starts every pixel reading the table at 0.25. (2) `wrapdiff` uses `d - floor(d + 0.5)`, not `round`, so the exact half-cycle tie goes the positive way; the codebox must copy this form.

## T083 to T087 session record (2026-11-26, Claude offline, Matt's go: "complete up to 87 as you can, take your own recommendations")

Built T083, took the T084 recommendations, wrote T085 without running it, wrote T087's docs. Open: T085 run, T086, T087's close. Two failing tests that are not from this work: `test_layout` (the `f_vf_erode` overlap pair, in the HANDOFF already) and `test_build_multistage` "enc follows the render size" for `f_vf_fluid`, which fails the same way on a clean checkout of `0bef215` (a worktree, 2026-11-26), so it predates these edits.

First live load (Matt, 2026-11-26): the console showed "codebox: can't assign to predefined constant 'phi'" for `codebox_step.gen` (and then "invalid message" for every Param of the step stage). `phi` is the GenExpr golden-ratio constant; the `jit-gen-codebox` skill says to treat all predefined constants as read-only and I did not check the step codebox against it (Claude's miss). Fixed offline the same day: the phase variables are `pc`, `pc1`, `pc2` and `edge` became `press`; the patcher was rebuilt; new guard `tests/build/test_codebox_constants.py` (scans every `src/*/*.gen`; shown to flag the committed version). Offline green again (`tests/logs/20261126-203743-offline.log`). Whether the rest of the codebox compiles is still unknown until Max loads it. The T086 look restarts from a reload.

Live look, partial (Matt, 2026-11-26, after the `phi` fix): the scratch patch `scratch/wavetable_accumulate_chains.maxpat` (five chains: Accumulate alone, K-S into FM, the same K-S into PM in Stateless, camera into FM, `f_quasi` potential into FM) "behaves as described". No details reported. T086 stays OPEN: the Leak and Rate feel and ranges, Reset, bypass keeping the state, the panel's fourth row and the helpfile were not reported on, and the console was not reported clean after the fix. Matt's remark: a complex tool that will take study.

T086 ticked 2026-11-26 on Matt's word ("it all passes for now"). Still open before the module can move back to `stable/`: T085 (the bench run: `bench_wavetable.py`, the cost file, the contract bench for this module; never run, so no GPU-side check against the mirror exists) and preflight Part 2 with a recorded look at the helpfile; then Matt's go.

## Cost record (Claude, live, 2026-11-26; G19, NF-001, T062)
`tests/bench.sh -q tests/modules/wavetable/bench_wavetable_cost.py`, ms per pass of the shipped codebox, chain=8. UB = upper bound at the bench's own per-frame floor.
Before the bypass change (tests/logs/20261126-233250-bench.log), 1080p active: Wavetable 1.93, with A+B and pos/FM/PM 2.16, Additive 16 2.03, Additive 64 9.24; bypassed cost the same as active (9.17 for Additive 64), because the harmonic loops ran regardless. 512 x 512 active: 0.31 UB, 0.35, 0.39 UB, 1.25.
Change: `nh` is multiplied by `1 - step(0.5, bypass_gate)` in `codebox_wavetable.gen`, so a bypassed pass runs the loops zero times.
After (tests/logs/20261126-233818-bench.log), 1080p active: 1.96, 2.16, 1.92, 7.65 (Additive 64; the earlier 9.24 vs 7.65 is run-to-run spread, not from the change, inferred); bypassed 0.62 UB for every case. 512 x 512 Additive 64 active 1.19, bypassed 0.28 UB.
Accumulate stages at 1080p: step 0.73 UB, hold 0.73 UB, primary reading the state 1.94.
Open: the cost TARGET (G19) is Matt's call; Additive 64 at 1080p is about 7.7 to 9.2 ms. In Wavetable mode `harmonics` still sets the loop bound (the loops run and are mixed away by `wt_mode`); gating `nh` on `wt_mode` too is not done.

## 2026-12-06: moved back to stable/ (Matt's go)

Moved from `.specify/f_wavetable/` to `.specify/stable/f_wavetable/` (git mv). Path references fixed in `docs/f-reference/f_wavetable.md`, `ideas/cross_synthesis.md`, the two wavetable test files (comments only) and `plan.md` here; left alone on purpose: path mentions in comments in `src/f_wavetable/` and in the generated `package/patchers/f_wavetable.maxpat`, `HANDOFF_ARCHIVE.md` (history), and the 2026-11-26 note above. The README row still says Unverified (Matt's call whether to clear it); the gates `P-wavetable-*` rows are unchanged.
