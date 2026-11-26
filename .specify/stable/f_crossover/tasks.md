# Tasks: f_crossover

**Spec**: spec.md · **Plan**: plan.md · Created 2026-11-25 (Claude, offline). No module code yet.
**Build order**: sequential by phase; stop at each checkpoint. All work on main, commits per logical group.

Record format: date, who observed (offline Claude / live Matt), source (log path, commit).

**Gate convention for this list:** a gate ticked here was decided by Matt on the date shown (from the spec). An unticked `[GATE]` is open and is Matt's decision; nothing here decides it. **Bench and contract-bench runs need Matt's go, one named test, `-q`** (CLAUDE.md). Without asking, only the mirror's own tests may run: `tests/run.sh -q tests/modules/crossover`, for the thing just changed.

## Worker brief (for an omp subagent: read this first, it overrides nothing in the spec)

**Scope: Phase 0 only.** Tasks T015 (reads), T016 (the kernel spike), T017 (**write the probe script only; do not run it**) and T018 to T022 (mirror and tests). Stop at the Phase 0 checkpoint and report. Every other task is **MATT** (needs Max, a bench go, a live look or a decision) or **LEAD** (shared files) and is not yours. T006 to T014 are decided by the table below; do not wait on Matt for them.

**Owned paths (create and edit only these):** `tests/modules/crossover/spike/kernel_spike.py`, `tests/modules/crossover/spike/spike_report.md`, `tests/modules/crossover/spike/probe_mirror_boundmode.py`, `tests/modules/crossover/crossover_mirror.py`, `tests/modules/crossover/test_crossover.py`. Everything else is read-only (including `tests/records/`). **Never touch:** `src/f_modules/menu.py`, `README.md`, `docs/`, anything generated (`package/`), `.specify/gates.md`, `.specify/plan.md`, `spec.md`, `plan.md`, this file's checkboxes, any other module's folder, the installed Vsynth or Max packages. No `git add` or `git commit`.

**Only commands you may run:** reading (`rg`, `sed -n`, `ls`) and, from `/Users/matt/Github/f_`, `tests/run.sh -q tests/modules/crossover/test_crossover.py` and `uv run --no-project --with numpy python3 tests/modules/crossover/spike/kernel_spike.py`. No bench, no `build/` scripts, no installs.

**Rules.** (1) The table below is binding for this run; for a question it does not cover, take the safest default, record it as `needs_decision` with the options, and continue. (2) The mirror's blur is an interface `blur(img, sigma)`; build the mirror and every test on the **exact Gaussian** (separable, mirror boundary, float32) so no test waits on the spike's scheme choice; the spike's scheme is a separate, later swap. (3) Expected values come from the spec's closed forms (telescoping sum, `exp(-2*pi^2*s^2*f^2)`, EQ identities), never from your own mirror; each test's docstring names its spec scenario (for example `US2-1`). (4) Write the mirror for **n crossovers** (a list), with the default test case n = 2, so a four-band decision later changes only the list. (5) Disagreements between the spec and a source file are findings to report, not to fix. (6) Hard-wrap every file at 100 columns.

**Done when:** the test file passes; the spike script runs and `spike_report.md` has the table below; tolerances are in the test header; your reply lists files written, the test result line, the spike's recommendation in three lines, and every `needs_decision`.

**Run note (2026-11-25):** when this list is worked through the omp harness (`f_omp_runs/phase0-1`), the harness brief's paths and commands replace the owned paths and commands above; the Decisions table stays binding. The omp wave covers T018 to T022 only (mirror and tests on the exact Gaussian). **T016 (the kernel spike) and T017 (the boundmode probe) are done directly by the lead, not by omp:** a measurement is a different unit shape the harness does not support, and the spike decides whether the module is buildable.

## Decisions (Claude's recommendations, CONFIRMED by Matt 2026-11-25)

| Gate | Recommendation | Reverse it if |
|---|---|---|
| G3b | **Three bands, two crossovers**; out0 processed, out1 high, out2 mid, out3 low. This is the one that most needs Matt's confirmation: his answer was "3 bands + residual low + sum". The mirror takes a list of crossovers so four bands is a list change | Matt wants four bands |
| G9, G10 | decided by the spike under the rule below | the spike finds no scheme |
| G11 | the spec's mapping `s = sqrt(ln2/2)/(pi*f) ~ 0.1874/f` px (this is the half-AMPLITUDE, -6 dB point, where the low-pass and its complement are equal; the spec's words 'half power' are loose, per the run's verifier), `f = cycles / width_px`; dials ordered if crossed; `sigma` clamped to at least 1 px; dial range 4 to 128 cycles per frame width; defaults low 8, high 32; the spike reports whether the floor of 4 is buildable at 1080p (sigma about 90 px there, about 24 px at 512) | the spike shows the floor must rise |
| G12 | R, G, B filtered separately; alpha 1 on every outlet | Matt wants luma-only |
| G13 | v1 ships true signed outlets only | Matt wants a view option |
| G14, G15 | bypass puts the source on every outlet; scalar dials only | n/a |
| G16 | bench plan as the spec; no cost target before the first run | n/a |
| G17 | the overlap record in the spec stands | n/a |
| G18 | menu category chosen by LEAD at T033 by reading `src/f_modules/menu.py` | n/a |

**Spike rule (T016).** Schemes: A cascade of small separable passes (G10 quadrature), B looped wide kernel (taps within about 3 sigma, step 1 px), C repeated short kernel, D a reduced-resolution working level for the coarsest blur. For sigma in {1, 2, 4, 8, 16, 32, 64, 90, 180} px, report per scheme: the error against an exact Gaussian in the grating response `exp(-2*pi^2*s^2*f^2)` at f = 0.25, 0.5, 1, 2, 4 times `1/(2*pi*s)`; reads per output pixel (whole ladder, both axes); and passes. **Recommend** the scheme with the fewest reads whose error is at most 2e-3 for every sigma from the 128-cycle value (clamped to 1 px) to the 4-cycle value at 1920 wide, with a soft ceiling of 256 reads per pixel for the whole ladder (an inferred figure; GPU cost is unmeasured, so report, do not fail on it). Ties go to A. D counts only if no other scheme qualifies, and then you write `needs_decision` (the spec's G2 forbids resampled levels without Matt). If none qualifies for 4 cycles, report the lowest cycle count each scheme supports at 1080p and at 512.

## Expected source layout

```
tests/modules/crossover/spike/{kernel_spike.py, spike_report.md}
src/f_crossover/{definition.py, codebox_blur_h.gen, codebox_blur_v.gen, codebox_split.gen, codebox_eq.gen}
tests/modules/crossover/{crossover_mirror.py, test_crossover.py, bench_crossover.py, bench_crossover_module.py}
package/patchers/f_crossover.maxpat    docs/f-reference/f_crossover.md    package/help/f_crossover.maxhelp
src/f_modules/menu.py (entry)    README.md (Patches row, demo_crossover Demos stub row)
```

## Phase 0: gates, reads, spike, mirror (BLOCKING)

Decided (from the spec):

- [x] T001 [GATE G1] DECIDED (Matt, 2026-11-24): name `f_crossover`; folder renamed from `f_spatial_eq` (commit da3a98c).
- [x] T002 [GATE G2] DECIDED (Matt, 2026-11-24): blur ladder then differences; not a Laplacian pyramid, not independent DoG pairs.
- [x] T003 [GATE G4] DECIDED (Matt, 2026-11-24): EQ in the same module behind a `mode` menu (Split, EQ).
- [x] T004 [GATE G5] DECIDED (Matt, 2026-11-24): crossover units are cycles per frame width, two dials.
- [x] T005 [GATE G6, G7, G8] DECIDED (Matt, 2026-11-24): signed float32 bands with no 0.5 offset; mirror at the frame edge; EQ gain a linear 0 to 2 multiplier, 1 = unity, clamp to 0..1 at out0 only.

Open gates, now decided: Matt confirmed Claude's recommendations in the "Decisions" table above on 2026-11-25. Each is ticked below with that date. Workers build on the table and do not reopen these:

- [x] T006 [GATE G3b] Band count versus crossover count. Proposed: three bands and two dials, outlets out0 processed, out1 high, out2 mid, out3 low. If four bands: three dials and an out4. **Settle first; it changes the stage list.** CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T007 [GATE G9/G10] Blur kernel, tap budget and cascade rule. **Decided by the spike at T016, with Matt.** Rule confirmed (Matt, 2026-11-25); the outcome is the spike's. Spike outcome (2026-11-25): A2 qualifies over the whole range. A2 CONFIRMED as the blur scheme (Matt, 2026-11-25, in chat, after the build and bench).
- [x] T008 [GATE G11] Crossover to blur-size mapping (half-power, `s = sqrt(ln 2 / 2) / (pi * f)`), ordering of crossed dials, dial range, default, floor and Nyquist ceiling. CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T009 [GATE G12] Channels: R, G, B each filtered (proposed) versus luma-only bands. CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T010 [GATE G13] Band viewing aid: v1 ships true signed outlets only (proposed); an `encoding` view option stays a later gate. CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T011 [GATE G14, G15] Bypass: source on every outlet (proposed). Modulation: scalar dials only in v1 (proposed). CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T012 [GATE G16] First-bench plan and cost target (512² and 1080p; default and largest radii; reference chain of `vs_filter_lp4x` plus a subtraction). Target set after the first run. CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T013 [GATE G17] Confirm the overlap record as written (`f_tf_aniso_blur`, `f_vf_glow`, `f_tf_sharpen`, `vs_filter_spat`: none splits by spatial frequency with reconstruction). G19 (dominant-frequency tracking) stays out of v1. CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T014 [GATE G18] Menu category (`G-menu` stays open) and helpfile through the `f-helpfile` skill. CONFIRMED (Matt, 2026-11-25), as the Decisions table.

Reads (record the source in the line when done; per the CLAUDE.md reference table):

- [x] T015 Read `skills/vsynth-bpatcher/SKILL.md`, `skills/jit-gen-codebox/SKILL.md` (loops, `boundmode`, sampling rules), `skills/bench-test-authoring/SKILL.md`; `docs/max-reference/intraframe_multipass_architecture.md`; `docs/f-reference/f_tf_aniso_blur.md` (`@adapt 0`, `render_dim`, 49 taps); `docs/f-reference/f_vf_prism.md` and its definition (a multi-outlet float32 build); `docs/vsynth-reference/patterns.md` for `vs_2xblur` and `vs_bline`. Note in the plan how four outlets are built (plan ADR-6). DONE 2026-11-25 (Claude): the skills jit-gen-codebox, bench-test-authoring, vsynth-bpatcher and the builder spec were read; four outlets are one multi-output split pix (primary, `n_outlets` 4) fed by three inlets (source, level 1, level 2), as f_dynamics' three-outlet state pix.
- [x] T016 [US2] **The kernel spike.** Write `tests/modules/crossover/spike/kernel_spike.py` and `spike_report.md`: for sigma from 1 px to the largest the dial range could ask for (at 512² and 1920x1080), compare the candidate schemes of plan ADR-2 (cascade of small passes, looped wide kernel, repeated short kernel, a reduced-resolution working level) against an exact Gaussian; report the error of the grating response and an estimate of taps and passes per frame. No scheme is chosen in the script. Outcome goes to Matt at T007. DONE 2026-11-25 (Claude offline, run by the lead with Matt's go): `tests/modules/crossover/spike/kernel_spike.py` and `spike_report.md`. Recommendation: scheme A2, a doubling Gaussian cascade (15 taps per pass, sigma 2, 4, 8, ... with step sigma/2): error at most 4.9e-4 up to sigma 90 px, ladder cost 270 to 360 reads per pixel at 1920 wide (default 300, just over the soft 256 ceiling), 146 to 210 at 512. Analysis only; nothing measured on a GPU.
- [x] T017 Probe `boundmode` mirror on all four edges: extend or copy `tests/records/bench_boundmode_probes.py` for a mirror case, offline first; ask Matt for a go to run it. If mirror does not work natively, the codebox reflects coordinates (plan ADR-4). DONE 2026-11-25 (Claude, live bench with Matt's go; log tests/logs/20261125-104739-bench.log; probe `tests/modules/crossover/spike/probe_mirror_boundmode.py`). Native `boundmode="mirror"` mirrors on x (below 0 and above 1) but behaves as WRAP on y on both sides. The hand reflection `r = 1 - abs(1 - mod(abs(c), 2))` read with `boundmode="clamp"` reproduced a symmetric reflection on x and y, below 0 and above 1, with error 0.0.

Mirror:

- [x] T018 [US1] [US2] [US4] Write `tests/modules/crossover/crossover_mirror.py`: float32 ladder per the T007 scheme, signed bands, telescoping sum, mirror boundary, round blur in pixels at any aspect, cycles-per-frame-width mapping (T008). LANDED 2026-11-25 (Claude offline; omp run phase0-1 candidate plus two added tests; 21/21 pass via `tests/run.sh -q tests/modules/crossover/test_crossover.py`, log tests/logs/20261125-103936-offline.log).
- [x] T019 [US1] Write `tests/modules/crossover/test_crossover.py` sum cases: high + mid + low equals the input on a noise frame, a gradient and an impulse; flat gray gives zero high and mid bands and low equal to the frame; a bright pixel's energy is mostly in the high band at default crossovers. Tolerance set at the first run and recorded. LANDED 2026-11-25 (Claude offline; omp run phase0-1 candidate plus two added tests; 21/21 pass via `tests/run.sh -q tests/modules/crossover/test_crossover.py`, log tests/logs/20261125-103936-offline.log).
- [x] T020 [US2] Add grating cases: a grating well below, at and well above each crossover splits between the neighboring bands as the G11 closed form predicts within a recorded tolerance, and the same at 512² and 1920x1080. LANDED 2026-11-25 (Claude offline; omp run phase0-1 candidate plus two added tests; 21/21 pass via `tests/run.sh -q tests/modules/crossover/test_crossover.py`, log tests/logs/20261125-103936-offline.log).
- [x] T021 [US3] Add EQ cases: all gains 1 equal the input; `gain_high` 0 equals mid + low; `gain_mid` 0 equals high + low; boost on a grating equals gain times the band amplitude; out0 clamped, bands not. LANDED 2026-11-25 (Claude offline; omp run phase0-1 candidate plus two added tests; 21/21 pass via `tests/run.sh -q tests/modules/crossover/test_crossover.py`, log tests/logs/20261125-103936-offline.log).
- [x] T022 [US4] Add edge cases: uniform frame stays uniform in the low band to the border at the largest radius; impulse one pixel from an edge shows the mirrored reflection (no energy lost); impulse at 1920x1080 is equal in x and y extent. LANDED 2026-11-25 (Claude offline; omp run phase0-1 candidate plus two added tests; 21/21 pass via `tests/run.sh -q tests/modules/crossover/test_crossover.py`, log tests/logs/20261125-103936-offline.log).

**Checkpoint (Block 1)**: spike report exists with numbers and Matt has answered T006 to T008; `tests/run.sh -q tests/modules/crossover` passes for US1, US2, US3, US4.
**Verify**: test: `tests/modules/crossover/test_crossover.py` (mirror only).

## Phase 1: Split module end to end (MVP)

**Goal**: US1 and US2 on the GPU: three signed bands plus the sum, crossovers in cycles per frame width.
**Independent Test**: high + mid + low equals the input; a grating at a crossover splits as predicted, at two render sizes.
**Verify**: test: `tests/modules/crossover/test_crossover.py`; bench: `tests/modules/crossover/bench_crossover.py` GPU against mirror.

- [x] T030 [US1] Write `src/f_crossover/codebox_blur_h.gen` and `codebox_blur_v.gen` for the chosen scheme (T007); `@type float32`, `@adapt 0`; follow `skills/jit-gen-codebox/SKILL.md`; mirror edge per T017. DONE (Claude): one template `src/f_crossover/codebox_blur.gen` rendered per stage by `src/f_crossover/stages.py` (28 stages, closed-form pass sigma per stage, hand reflection plus `boundmode=clamp`), instead of separate blur_h and blur_v files. Bench stage vs mirror 1.3e-4 (`tests/logs/20261125-192121-bench.log`).
- [x] T031 [US1] Write `src/f_crossover/codebox_split.gen`: out1 high = in - blur_hm, out2 mid = blur_hm - blur_ml, out3 low = blur_ml, signed, unclamped; out0 = the sum in Split mode. DONE (Claude): `codebox_split.gen`, the sum, the bands and the EQ recombine in one stage (T050's codebox_eq folded in). Bench: out0 vs input 6e-8, bands signed.
- [x] T032 [US1] [US2] Write `src/f_crossover/definition.py` (stages, `render_dim`, Params `crossover_low`, `crossover_high` in cycles per frame width, the sigma conversion, `mode`, `bypass_gate`), then `build/py.sh build/build_patcher.py`, `tests/build/test_drift.py`, JSON validate (offline). DONE (Claude): `src/f_crossover/definition.py` (29 pix, render_dim, shared attruis, bypass to every stage), built, `test_drift.py` 16/16, panel layout override for the three gains.
- [x] T033 Add the module to `src/f_modules/menu.py`, run `build/py.sh build/generate_menu.py` and `--check`; add the README Patches row (110 characters) and a `demo_crossover` `unbuilt` stub row in `## Demos`; `build/py.sh build/generate_launch.py`. DONE (Claude): menu entry (Color / Tone), `generate_menu.py --check` clean, README Patches row and `demo_crossover` stub, launcher regenerated, `test_launch.py` 8/8.
- [x] T034 [US1] [US2] Write `bench_crossover.py` (sum identity and gratings through the real codebox, 512² and 1080p) offline; ask Matt for a go. DONE (Claude, live with Matt's standing go): `tests/modules/crossover/bench_crossover.py` 11/11 incl. 1920x1080 (`tests/logs/20261125-192121-bench.log`).
- [x] T035 [US5] Contract bench: bypass passes the source on out0 to out3; add a `BYPASS_EXPECT` row only if the generic check fails. Read `tests/contracts/bench_modules.py` first; run with Matt's go. DONE (Claude, live): `BYPASS_EXPECT` row {2,3,4: IN1} and `RENDER_DIM_SIZE` entry added; scoped contract bench 2/2 (`tests/logs/20261125-193018-bench.log`).

**Checkpoint (Block 2)**: sum identity and grating amplitudes match the mirror at both sizes; bands are signed float32 on the GPU (a negative value reads back).

## Phase 2: Edges and aspect

**Goal**: US4.
**Verify**: test: mirror uniform, edge-impulse and wide-aspect impulse; bench: GPU at a non-square size.

- [x] T040 [US4] Put the mirror boundary and the pixel-round blur into the codebox (T017's result decides native or reflected coordinates). DONE (Claude): the reflection is in the template (see T030).
- [x] T041 [US4] Extend `bench_crossover.py` with the three edge cases at 1920x1080; ask Matt for a go. DONE (Claude, live): edge impulse keeps its energy (3e-7), flat frame border exact, impulse round at 640x360 and 1080p (spread = sigma_ml within 0.11%).

**Checkpoint (Block 3)**: the low band of a uniform frame is uniform to the border at the largest radius; an impulse is round.

## Phase 3: EQ

**Goal**: US3.
**Verify**: test: mirror EQ cases; bench: GPU against mirror; manual: cut high softens, boost high sharpens, cut low flattens on a camera feed (Matt, live).

- [x] T050 [US3] Write `src/f_crossover/codebox_eq.gen` (out0 recombine, clamp to 0..1) and add Params `gain_low`, `gain_mid`, `gain_high` (0 to 2, default 1) to `definition.py`; rebuild and drift-check. DONE (Claude): folded into `codebox_split.gen`; gains 0 to 2 in `definition.py`.
- [x] T051 [US3] Extend `bench_crossover.py` with the EQ cases; ask Matt for a go. DONE (Claude, live): EQ cases in `test_split_modes` (gains 1, high 0, mid 0, gain 2 clamps out0 only).
- [x] T052 [US3] Matt, live: camera feed, the three gain moves; record the date and what he saw (spec success criterion 5). PASSED, observed live by Matt 2026-11-25 ("the look passes"); no details reported.

**Checkpoint (Block 4)**: gains all 1 reproduce the input; a gain of 0 removes a band exactly; out0 clamped, bands not.

## Phase 4: Chain behavior and docs

- [x] T060 [US5] Bench a changing input frame: bands change on frame N, not N+1 (no one-frame lag); manual: patch camera or an `f_lfo`-driven pattern in and look at out0 in EQ mode and each band outlet (Matt). Manual half covered by Matt's live look 2026-11-25 (no details); the bench half (a changing input, bands change on frame N) is NOT written or run. BENCH HALF DONE 2026-11-25 (Claude): `tests/modules/crossover/test_crossover_patcher.py` (offline, 2/2: the shipped patcher's pix graph is acyclic, one sink, no delay or memory object; 13 pix) and `test_no_frame_lag_a_b_a` in `bench_crossover.py` (live, 11/11 with the 1080p test skipped; frames A, B, A' each equal the mirror of their own frame, A' equals A exactly). Neither test was mutation-checked (a deliberately added feedback cord was not tried). The live module-level look at a moving camera feed is still Matt's.
- [x] T061 Write `docs/f-reference/f_crossover.md`: say out1 to out3 are signed and that downstream `char` modules clip them (NF-004); the dial units; the spike's result on range. Add the module's row (and I/O row) to `docs/f-reference/module-inventory.md`. DONE (Claude, offline): `docs/f-reference/f_crossover.md` and the inventory rows (not in `docs/INDEX.md`; add its row with the next doc pass).
- [x] T062 Helpfile `package/help/f_crossover.maxhelp` through the `f-helpfile` skill, in a Claude session. DONE 2026-11-25 (Claude, offline; not opened in Max): `package/help/f_crossover.maxhelp`, built from the f_dynamics helpfile layout (one source, bpatcher 191 x 150, one preview on out 0), launcher regenerated, `test_launch.py` 8/8. Matt to look at it live.
- [x] T063 Run `module-preflight`; with Matt's go run `tests/run.sh -q tests/build/test_gates.py`; reconcile `.specify/gates.md`, `.specify/plan.md` and this file before closing (CLAUDE.md, Claims). PART 1 DONE 2026-11-25 (Claude, offline): drift 1/1 reproduces, menu and launcher `--check` clean, test_launch 8/8, test_gates 5/5 (`tests/logs/20261125-194343-offline.log` family), test_render_dim 13/13, mirror 21/21, README row present, bypass is `bypass_gate` on all 29 pix, reference doc present, helpfile bpatcher 191 x 150 against a 190 x 150 footprint. Gates, plan and this file reconciled: gates row G-crossover-cost is the only crossover row; this file's open items are T052, T060, T063 Part 2. PART 2 NOT DONE: needs Matt to open the module and helpfile in Max. Not moved to `.specify/stable/`. Part 2 PASSED, observed live by Matt 2026-11-25 (module and helpfile look; no details reported). Not moved to stable: T060's bench half and G-crossover-cost are open.
- [x] T064 Report cost at 512² and 1080p for Split and EQ separately from the bench with the log path (G16, NF-001). DONE (Claude, live): `tests/modules/crossover/bench_crossover_cost.py`, log `tests/logs/20261125-192945-bench.log`: at 1080p a blur pix at most 0.8 ms (bench floor), split pix 1.1 ms; module up to about 23 ms (inferred); gates row G-crossover-cost. GATE CLOSED 2026-11-25: Matt accepted "at the cap" for the 16 ms target after the 13-pix restructure (1080p Split 16.5 ms, EQ 17.2, largest radius 17.2, `bench_crossover_module_cost.py`). Cost is the module bench's frame period, not resolved below its 16.7 ms cap.

## Revision 2026-11-26 (Matt's requests)

- [x] T080 Band gains, outlet order, Norm, panel. DONE 2026-11-26 (Claude): Low, Mid and High (0 to 4) scale the band outlets in both modes, Mode only picks outlet 0 (Split plain sum, EQ scaled sum clamped); outlets reordered to processed, low, mid, high; manual Norm menu (`norm_on`, +0.5 on mid and high); panel: gains on the dial row, Mode, Low X and High X (numboxes) and Norm below. Bench live by Claude, `tests/logs/20261126-112722-bench.log`: `bench_crossover.py` 11/11 (1080p slow test skipped), contract bench 2/2; mirror 21/21 and patcher 2/2 offline. Live look PASSED, observed by Matt 2026-11-26 (no details reported). The Norm left/right regression case was not mutation-checked. Cause of the first Norm bug: a Param named `norm` shadows the `sample()` coordinate. Automatic peak normalizer not built.

### Auto-normalize: proposed design, not built (2026-11-26, Claude offline; Matt asked "build it", paced to a fresh session by CLAUDE.md)

Proposals marked P are Claude's defaults, not confirmed by Matt.

- P1 **What it does.** Per band, scale by that band's frame peak so the band fills the 0 to 1 range. Peak is taken on the raw band (before the gain dial), then the gain applies after, so the dial stays live: `out = gain * band / peak` for low; `0.5 + 0.5 * gain * band / peak` for mid and high (signed, centered; replaces the fixed +0.5). Peak is the max of |value| over R, G, B and all pixels, with a floor so a flat frame does not blow up.
- P2 **Menu.** Norm becomes Off / Center (today's +0.5) / Auto. Param name stays `norm_on` unless a rename is wanted (never `norm`).
- P3 **No frame lag, no smoothing.** The peak is read in the same frame (FR-010), so the gain can flicker on live video. Attack/release smoothing needs state, which breaks FR-010; separate decision.
- P4 **Reduction in pix, not asyncread** (asyncread is a frame late and a readback). A small chain after the ladder: stage R1 reads source, level 1 and level 2, forms the three bands and writes max |band| per block into a reduced `@dim`; R2 reduces again; R3 to 1x1; the split stage gets the 1x1 as a 4th inlet. Reductions use nearest taps (`sample()` does not interpolate here, per `docs/max-reference/jit_fx_vs_ideas.md`). Block sizes are derived from the render size in closed form, as the blur stages do; the reduced `@dim` is a new case for `render_dim` (it sets stage output to the render size today; `downsample` is a declared option, not yet read for this).
- P5 **Cost.** 3 or 4 more pix, but small outputs. G-crossover-cost was accepted at the 16.7 ms bench cap with 13 pix; this adds work, so it reopens that gate. Cost is a new bench number, not inferred.

- [ ] T081 Matt: confirm or change P1 to P3 (menu shape, peak before or after gain, no smoothing).
- [ ] T082 Read `jit-gen-codebox` numerics-and-limits (loops, statement budget), `docs/f-reference/f_vf_*` or `f_deflicker` notes for an existing reduction, and `render_dim` `downsample` in `build/build_patcher.py`; record what a reduced-`@dim` stage needs.
- [ ] T083 Offline: NumPy mirror of the block-max reduction and the three scalings (`tests/modules/crossover/crossover_mirror.py`), tests: flat frame (floor), a single spike, gain after peak, mid centered at 0.5.
- [ ] T084 Spike on the bench: one reduction stage at 1080p, nearest taps, against the mirror (exactness of the max, and cost per stage).
- [ ] T085 Codebox and patcher: reduction stages, 4th inlet on the split stage, `definition.py` and panel; rebuild and drift-check.
- [ ] T086 Bench: Auto against the mirror at 128x128 and 1080p, cost at 1080p Split and EQ; update `G-crossover-cost`; Matt's live look.

## Dependencies and execution order

Phase 0 blocks everything; inside it T006 (band count) comes first, then the spike (T016). Phase 1 follows. Phases 2 and 3 are independent of each other after Phase 1 (different stages). Phase 4 last.

**Parallel opportunities**: T015 reads; T030 and T031 (different files); T019 to T022 are one test file, write in order.

## Implementation strategy

MVP first: Phase 0 and Phase 1, stop, and let Matt look at the three bands before EQ. If the spike says the full dial range is not buildable, stop at T007 and bring the options (bounded range, or a resampled coarse level) to Matt before any codebox is written.

## Notes

- Stop at any checkpoint to validate; commit at each.
- If T006 changes the band count, rewrite Phase 1 and the plan's stage list together.
