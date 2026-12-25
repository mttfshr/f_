# Tasks: f_gs

**Spec**: `.specify/stable/f_gs/spec.md` · **Plan**: `.specify/stable/f_gs/plan.md` · Created 2026-12-14 (Claude, offline). No module code yet.

One phase per turn, commit at each checkpoint. A tick needs its source on the same line (date, who observed, log or commit). Tags: **[CLAUDE]** offline; **[GO]** needs Matt's go (a test or bench run); **[MATT]** a decision or a live look. Every run is one named file with `-q`.

```
src/f_gs/{definition.py, codebox_pass.gen, codebox_step.gen, codebox_enc.gen, codebox_encg.gen}
tests/modules/gs/{gs_mirror.py, test_gs.py, bench_gs.py, bench_gs_module.py, bench_gs_cost.py}
```

## Phase 0: decisions and mirror (blocks the rest)

- [x] T001 [MATT] Plan Q1: black map texels (R and G exactly 0) use the menu's regime. DONE: Matt, 2026-12-14, in chat ("Accept all four").
- [x] T002 [MATT] Plan Q2 (`drop` stamps while held, 4 patches) and Q3 (fixed gradient factor, `gain` on outlet 0 only). DONE: Matt, 2026-12-14, in chat ("Accept all four").
- [x] T003 [MATT] Plan Q4: menu place is Patterns, beside `f_cgl`. DONE: Matt, 2026-12-14, in chat ("Accept all four").
- [x] T004 [CLAUDE] `gs_mirror.py`: stages in float32 and float64 (seed field, reseed and drop priority, one step with regime, `h`, `rate`, map and containment switch, both encodes). Seed positions may differ from the GPU hash; take the field as an argument for parity. DONE 2026-12-14 (Claude, offline): `tests/modules/gs/gs_mirror.py`.
- [x] T005 [CLAUDE] Write `codebox_pass.gen` and `codebox_step.gen` (literal 256, no `dim`; `codebox_enc.gen` follows at T013). DONE 2026-12-14 (Claude, offline): both files written, **not compiled or run on the GPU**; the step has no map branch yet (T020).
- [x] T006 [CLAUDE] [US1] Tests of one step against independent ground truth: the uniform state (0, 1) is fixed; a uniform field follows the reaction ODE; a single Fourier mode with no reaction decays by the stencil's closed-form factor; periodic wrap across both edges. Mutation-check once. DONE 2026-12-14 (Claude, offline): in `test_gs.py`; three mutations (D_v = 1, a lap neighbor, a reaction sign) each failed tests, restored (`tests/logs/20261214-073957-offline.log`).
- [x] T007 [CLAUDE] [US1] Tests of the seed stage: (0, 0) heals to the seed field; `drop` changes only its patches; a new salt moves them; `reset` gives background plus 20 patches. DONE 2026-12-14 (Claude, offline): in `test_gs.py`. Mirror only; the GPU's hashed patch positions are untested.
- [x] T008 [CLAUDE] [US2] Stability sweep for the interpolated time step: `h` = 2.0 to 4.0 in 0.25 steps at `dtmax(h)`, the four regimes and the four map corners, **no clamp**: finite, max below 2, no checkerboard (Nyquist power), alive where the regime lives at `h` = 3. Control: 1.2 `h²/8` blows up. Record which values are observed. DONE 2026-12-14 (Claude, offline, NumPy, 128 x 128, T = 1000, `tests/logs/20261214-073931-offline.log`): observed at `h` 2 to 4 in 0.25 steps, all four regimes and four map corners finite, max 1.0, no checkerboard; regimes alive at every `h`; 1.2 `h²/8` blew up at `h` 2, 3, 4. Feed 0 corners die at every `h`. Feed 0.1 / kill 0.04 stays uniform to `h` 3.25 and forms a pattern from 3.5. "Alive" is max `u` > 0.15, so it does not show a pattern. The checkerboard measure first failed on roundoff in a uniform field and got a floor (std < 1e-4).
- [x] T009 [CLAUDE] Long runs, marked slow [GO]: every regime non-empty after 10,000 time units (success criterion 2), Gliders still changing. Set `gain` default and `GRAD_K` from the observed ranges of `u` and its gradient. DONE 2026-12-14 (Claude, offline, Matt's go; 17/17, `tests/logs/20261214-080311-offline.log`): at 256 x 256, `h` 3, all four regimes non-empty; Gliders change 0.032 over the last 100 units, maze and worms under 0.001, mitosis 0.0037. Max `u` 0.35 to 0.42, 99th pct |du/dx| 0.068 to 0.096, so `gain` default 2.4 and `GRAD_K` 10. Other `h` not measured.
- [x] T010 [GO] `tests/run.sh -q tests/modules/gs/test_gs.py`. DONE 2026-12-14 (Claude): 16/16, 1 slow skipped (`tests/logs/20261214-073957-offline.log`).

**Checkpoint**: mirror passes; the time-step rule holds or is changed and the spec's D4 row updated.

## Phase 1: solver and look outlet (US1, US2)

- [x] T011 [CLAUDE] `definition.py`: chain `hold`, `pass`, 16 step nodes, `enc`; `draw_triggers`, `render_dim`, param bypass; `regime`, `scale`, `rate`, `gain` with shared attruis. DONE 2026-12-14 (Claude, offline): `src/f_gs/definition.py`, built to `package/patchers/f_gs.maxpat`; never opened in Max.
- [x] T012 [CLAUDE] Reset raw boxes (from `f_cgl`) and the `drop` gate_button with its salt counter. DONE 2026-12-14 (Claude, offline): wiring only; `reset` and `drop` not exercised in Max.
- [x] T013 [CLAUDE] `codebox_enc.gen`; build; check the wiring by reading the patcher (16 cords per control, `obj-51` is `pass`). DONE 2026-12-14 (Claude, offline): 16 cords per control, `obj-51` is `pass`; `gain` numbox on the second row by override. Offline: `test_render_dim` 13/13; no `f_gs` finding in contracts or layout (`tests/logs/20261214-080518-offline.log`, whose other failures are in other modules).
- [x] T014 [CLAUDE] `bench_gs.py` (step and pass against the mirror, 20 chained substeps within 1e-4, encode, off sizes) and `bench_gs_module.py` (seeds on load, changes, `reset`, `drop`, `rate` 0 holds, outlet size); register in `tests/lib/benchdeps.py`. `BYPASS_EXPECT` row. DONE 2026-12-14 (Claude, offline): both bench files written, **not run**; the module bench does not send `reset`, `drop` or `rate` 0 (codebox bench and T016 cover them).
- [x] T015 [GO] Run `bench_gs.py`, then the module and contract benches. DONE 2026-12-14 (Claude, Max, Matt's go): `bench_gs.py` 5/5 (`tests/logs/20261214-081441-bench.log`: substep 1.2e-7, 20 substeps 4.8e-7, encode 5.7e-6), `bench_gs_module.py` 1/1 (`20261214-081455-bench.log`: output 640 x 640, changes between frames 30 and 240), contract bench for `f_gs` 2/2 (`20261214-081505-bench.log`). Two test-side floors added at 1e-30: the GPU flushes denormals in `u`. The contract report notes `bypass 1` as a message does nothing (builder default).
- [x] T016 [MATT] [US1] First look: Gliders reads as moving, the five regimes differ, Chaos keeps churning, `scale` and `rate` ranges, `drop` feel, panel. DONE 2026-12-14 (Matt, live): passed ("looks pass"); no notes on individual items.

- [x] T017 [CLAUDE] Grid follows the frame's aspect (Matt, 2026-12-14): builder `render_dim.area`, codeboxes, definition. DONE 2026-12-14 (Claude, offline): `test_render_dim` 15/15, `test_gs` 17/17, no `f_gs` finding elsewhere (`tests/logs/20261214-082813-offline.log`).
- [x] T035 [CLAUDE] `regime` dial 0..4 with blending, `scale` down to 1 (Matt, 2026-12-14). DONE 2026-12-14 (Claude, offline): `test_gs` 18/18. Benches (Matt's go): `bench_gs` 6/6 with blended and `scale` 1 cases (`tests/logs/20261214-085238-bench.log`), module bench 1/1, contract bench 2/2 (`20261214-085256`).
- [x] T019 [CLAUDE] Long runs for lasting motion, and a fifth regime Chaos (Matt, 2026-12-14). DONE 2026-12-14 (Claude, offline, NumPy): `tests/records/spike_gs_longrun.py`; results in spec.md under D-notes.
- [x] T018 [GO] Rerun `bench_gs.py` (adds a non-square case) and the module bench; run `bench_gs_cost.py` and set `TEXELS` from it. DONE 2026-12-14 (Claude, Max bench, Matt's go): `bench_gs` 6/6 (`tests/logs/20261214-084059-bench.log`) after fixing a seed patch that could lose a column on grids that do not divide evenly, and raising the encode tolerance to 1e-4 (2.05e-5 at 640 wide, float32, inferred); module bench 1/1 (`20261214-083740`); cost (`20261214-083913`): substep `<=` 0.261 ms at 640x360, 0.300 at 960x540, `<=` 0.781 at 1920x1080. All bounds, so `TEXELS` stays 230400; the 5 ms target is not confirmed. Contract bench on the rebuilt module 2/2 (`20261214-084255`).

**Checkpoint**: benches pass; Matt's look recorded.

## Phase 2: map inlet (US3)

- [x] T020 [CLAUDE] `mod_inlets` entry with fanout and `state_nodes`; map branch per T001. Rebuild. DONE 2026-12-14 (Claude, offline): `test_gs` 19/19 (`tests/logs/20261214-085500-offline.log`); not compiled on the GPU. A NumPy ramp map (grayscale, `h` 3, T 20,000) formed patterns only for values 0 to about 0.48; above that the field is empty (D7 mapping).
- [x] T021 [GO] Bench a two-value map against the mirror, unconnected equals the menu, black texel per T001. DONE 2026-12-14 (Claude, Max bench, Matt's go): `bench_gs` 7/7 with the map case, contract bench 2/2 (`tests/logs/20261214-085833-bench.log`), module bench 2/2 (`20261214-085917`): a black map gives the pattern, a gray 0.5 map an empty field. A truly uncabled inlet is not benched (T022).
- [x] T023 [CLAUDE] `mix` control for the map (Matt, 2026-12-14). DONE 2026-12-14 (Claude, offline): `test_gs` 20/20 (`tests/logs/20261214-090259-offline.log`); benches not rerun.
- [x] T024 [CLAUDE] `scale` up to 6 (Matt, 2026-12-14). DONE 2026-12-14 (Claude, offline): `test_gs` 20/20; benches not rerun.
- [x] T022 [MATT] A ramp gives different types left to right; pulling the cable returns to the menu without damage. DONE 2026-12-14 (Matt, live): "map inlet with video works great"; the ramp and pulling the cable were not separately reported.

## Phase 3: gradient outlet (US4)

- [x] T028 [CLAUDE] 32 substeps, `rate` 0..2 with 1 the old speed (Matt, 2026-12-14). DONE 2026-12-14 (Claude, offline); not benched.
- [x] T025 [CLAUDE] `codebox_encg.gen`, outlet 1, `BYPASS_EXPECT` neutral entry. DONE 2026-12-14 (Claude, offline): `codebox_encg.gen`, outlet 1, `BYPASS_EXPECT`; not run on the GPU (T026).
- [x] T026 [GO] Bench against the mirror; flat field reads exactly (0.5, 0.5). DONE 2026-12-14 (Claude, Max bench, Matt's go): `bench_gs` 8/8, module bench 3/3 (`tests/logs/20261214-091035-bench.log`), contract bench 2/2 with both outlets (`20261214-091213`). Covers T023, T024, T028 too.
- [x] T027 [MATT] Outlet 1 into `f_vf_warp`: useful or not; settle `GRAD_K`. DONE 2026-12-14 (Matt, live): "the gradient outlet works"; `GRAD_K` stays 10.

## Phase 4: cost, docs, registration

- [x] T030 [GO] `bench_gs_cost.py`: whole module at 1080p (NF-001, 5 ms). Over: see plan "Cost". RUN 2026-12-14 (`20261214-091035`), bench: all upper bounds; 32 substeps `<=` 10.1 ms at 640 x 360 (0.316 each), seed `<=` 2.3, encode `<=` 2.5; `encg` not measured. NF-001 (5 ms) not confirmed. CLOSED on a live check (Matt, 2026-12-14): "the frame rate is fine" with the 32-substep module; render size and frame time not recorded.
- [x] T031 [CLAUDE] `docs/f-reference/f_gs.md` (with VisualPDE and hash credits), module inventory rows. DONE 2026-12-14 (Claude, offline): `docs/f-reference/f_gs.md`, two inventory rows, provenance row.
- [x] T032 [CLAUDE] Menu entry, README Patches row, `demo_gs` `unbuilt` stub row, regenerate menu and launcher. (The new patcher gets its Demos row in the same change as T013.) PARTLY DONE 2026-12-14 (Claude): menu entry (Patterns), README Patches row (`⚠ Unverified.`), `demo_gs` stub, menu and launcher regenerated, pulled forward because `test_launch` needs the row; `test_launch` 10/10. Left: the menu entry gains the vecfield mark at T025. DONE 2026-12-14 (Claude): menu entry carries the vecfield mark.
- [x] T033 [CLAUDE] Helpfile (`f-helpfile` skill). DONE 2026-12-14 (Claude, offline): `package/help/f_gs.maxhelp`, adapted from `f_cgl`'s; not opened in Max (T034).
- [x] T034 [MATT] Helpfile look; preflight. Preflight Part 1 run 2026-12-14 (Claude, `build/preflight.py f_gs --tests`): 10 ok; 1 RED, `test_generate_menu` 14/15, a stale test ("Tensor Fields") unrelated to `f_gs`; carryover sources confirmed by eye. Open: the helpfile look (Matt), the 2a text review (not run). CLOSED 2026-12-14: helpfile look passed (Matt, live: "helpfile looks good, text is fine"); preflight rerun 11 ok, 0 RED (menu test fixed). The 2a fresh-context review was not run.

## Order

T001 to T003 are independent of T004 to T010; T001 gates T020, T002 gates T012 and T025, T003 gates T032. Phase 1 blocks 2 and 3.

## 2026-12-25: moved to stable/ (Matt's go)

Matt: move a module now if all it waits on is a helpfile check. `build/py.sh build/preflight.py f_gs` 2026-12-25: 0 RED. No open task; helpfile look passed 2026-12-14. The collapsible drawing added 2026-12-16 has no recorded look.
