# f_ — Focus

_Rewritten 2026-10-31, updated 2026-11-27._ Orientation only: what is Active, what is Next, what is owed to Matt. Blocked and parked things are in `.specify/gates.md`. Per-module detail is in `.specify/<module>/tasks.md` and `docs/f-reference/`. Session state is in `HANDOFF.md` (START HERE block). The previous full plan (resolved history, "Still open" 1-14, workstream prose) is in git: `git show 76c2ab8:.specify/plan.md`.

## Active

1. **Record-keeping.** HANDOFF trimmed (older entries in `HANDOFF_ARCHIVE.md`), this focus doc and `gates.md` written 2026-10-31. Next: use it for a few sessions and measure the startup read; add per-workstream blocks and a generated survey only if the gates file isn't enough.
2. **`f_modules` menu redesign** (Matt's, in progress). See `G-menu`.
3. **`f_wave_field` redesign** (Matt's, 2026-11-04): done 2026-11-05 except T041: outline strike, LFO inlet, held press (T042), docs and helpfile (T040), in the menu under ∇ Fields, README ⚠ removed; live looks passed and benches green on the four-input harness. T041 (the `f_cymascope` audio front end) is not started. Record: `.specify/f_wave_field/tasks.md`.
4. **`f_vf_stamp`** (done 2026-11-06: built, benches green, live looks passed, documented): a gated stamping tool (texture + vecfield in; ink + impulse out; radial / swirl switch). Only the menu category is provisional (`G-menu`); the helpfile still wants a look. Record: `.specify/f_vf_stamp/tasks.md`.

5. **Print-styles family** (Matt, 2026-11-07/08): print behaviours as composable `f_` modules for screens and projection (print is a vocabulary; `ideas/f_print_styles.md`). `f_separate` is BUILT and its plates show in Max (Matt, live, 2026-11-08, after `aeaf7b3`); codebox bench 5/5 (`tests/logs/20261108-222210-bench.log`). Module bench 5/5 (`tests/logs/20261108-224811-bench.log`), contract bench 2/2 (`tests/logs/20261108-224839-bench.log`). Documented and registered (T040). Looks passed (T030-T032, Matt). The 1080p cost is recorded as unmeasured (T022, Matt). Preflight passed (T041) and moved to `.specify/stable/f_separate/` 2026-11-08. Record: `.specify/stable/f_separate/tasks.md`. `f_vf_erode` is closed and stable; `f_halftone` is CLOSED and moved to `.specify/stable/f_halftone/` 2026-11-14 (built, benched, every look passed, documented, preflight passed; plate outlets for per-plate effects; record there, `docs/f-reference/f_halftone.md`; T011 linear light deferred, `G-linear-light`); `f_engrave` is specified, not built; `f_misregister` and `f_paper` have no spec. Open gates: `G-print-prelim`, `G-engrave-method`.

6. **`f_util_vary`** (Matt's, control utility): CLOSED 2026-11-13 and moved to `.specify/stable/f_util_vary/` (preflight T030; live checks T003, Matt). 8 destination outlets, + row UI, saves through the presets `pattrstorage`. Groups explained in the helpfile and reference doc (`92821c0`, Matt: looks good). Record: `.specify/stable/f_util_vary/tasks.md`.

Closed 2026-11-07: `f_poincare` (built, benched, documented, preflight passed T052), moved to `.specify/stable/f_poincare/` (record there; `ideas/f_poincare_lessons.md` for what transfers to `f_apollonian` and `f_conformal_fill`).

Closed 2026-11-01: the render-trigger check (`f_stipple` gated `r draw` plus `render_dim` size, T044/T045; `f_weave` unconnected lines and optional inlets (reworked later the same day, below), live contract bench green 2/2; `f_vf_flow` needs a texture, re-typed processor), and `f_wave_field` T030 (Matt: passes with the existing defaults, no change; no bench re-run needed).

Closed 2026-11-01 (evening): `f_weave` rework and promotion: the vecfield inlet retired (`G-weave-scope` Q1), the irregularity variants, `offset`, texture-modulated weight / marklen / irreg (tagged textures on inlet 0, via the new `mod_inlets` `tag` builder key), a compact panel with the mode controls in the title bar, `shape` removed, type dots gray. Live look, variant checks, `marklen_tex` and the live contract bench passed (Matt; bench log `tests/logs/20261101-210309-bench.log`); offline suite green (67 files). Details: `docs/f-reference/f_weave.md` "Promoted", `.specify/f_weave/tasks.md` T063-T066.

Closed 2026-10-30/31: the `render_dim` migration (all tensor modules, vorticity, quasi, grain, seeds; `f_masonry` and `f_cmap` stay exempt), its live contract bench (green 2026-10-31 after a harness input-size fix), the `f_vf_advect` Trail rework, and `f_tf_hatch` (v2 built, benched, helpfile checked; the spike-script tidy closed 2026-11-06, T064; hub Q17, NaN masking in its E1 stage, probed clean 2026-11-01).

7. **UI roles spike** (Matt's idea, 2026-11-22): do params split into primary (character) and secondary, so dials mean primary and number boxes secondary? Scaffolded offline: `.specify/ui_primary_params/` (spec, tasks, param inventory). Spec approved, 8 scratch layouts looked at (Matt: great), rule written down in `ideas/ui_design_concepts.md` 2026-11-22; shipped modules unchanged. Open: apply to the 8, extend, or J2/J3. Gate `G-ui-density`.

8. **`f_lfo`** (CPU LFO, Matt's, 2026-11-23): built, evolved live 2026-11-24 (Hz only, `shape`, `ripple`, steps, range menu); engine test and module bench pass, drift baselined, registered, helpfile and reference doc written; preflight Part 1 run 2026-11-24, Part 2 and Matt's remaining looks owed. Record: `.specify/f_lfo/spec.md` ("Current state"), `tasks.md`.

9. **Four new modules** (`f_dynamics`, `f_crossover`, `f_wavetable`, `f_vf_resonate`; specced 2026-11-24): Phase 0 done 2026-11-25 (mirrors and tests landed, 31 / 21 / 28 / 26 pass; decisions confirmed by Matt; `f_crossover` spike and boundmode probe done). Phase 1: `f_vf_resonate` Phases 1 to 3 committed 2026-11-25 (bench 24/24, `tests/logs/20261125-112318-bench.log`; Phase 4 mods built, bench 30/30 (`20261125-113200-bench.log`), radius-ramp shape on sharp sources unexplained (tasks T061), contract bench clean for it, committed 00ec462; Phase 5 2026-11-25: reference doc, inventory rows and helpfile written (offline), cost bench run (log 20261125-115113; target 5 ms at 1080p, Matt), preflight Part 2 and `test_gates.py` owed); `f_dynamics` Phases 1 to 4 built and benched (23/23, `tests/logs/20261125-154028-bench.log`; panel accepted live by Matt 2026-11-25; T063 `f_lfo` + `vs_vca` look passed, Matt live), Phase 5 2026-11-25: reference doc, helpfile written offline (not opened in Max), preflight Part 1 run, cost bench run (about 2 ms or less at 1080p, `tests/logs/20261125-173504-bench.log`; G8 target proposed, Matt to confirm); helpfile looked at live (Matt, "looks good"); `f_wavetable` built 2026-11-25 (Claude): codebox, patcher, menu, README, reference doc, bench 10/10 (`tests/logs/20261125-192655-bench.log`), contract bench 2/2; interim `speed` clock, vs_newTime / vs_sync (T050) and helpfile, cost bench, preflight, Matt's live looks open at the time (record now `.specify/f_wavetable/tasks.md`, moved back 2026-11-26 for Accumulate, Active 11); `f_crossover` stable 2026-11-26 (band gains, dial-order outlets, manual Norm; auto-normalize parked, gate P-crossover-autonorm). Records: `.specify/<module>/{spec,plan,tasks}.md`; omp run `../f_omp_runs/phase0-1`.

10. **Cross-synthesis specs** (2026-11-25, offline, Claude): five draft specs from `ideas/cross_synthesis.md` (`f_midside`, `f_vocoder`, `f_convolve`, `f_phasemag`, `f_freqshift`) plus `.specify/cross_synthesis/overview.md`. Nothing built or run; no Matt decisions yet (`G-cross-synth`).

12. **Pattern generators and phenomena exploration** (Matt's questions, 2026-11-27; docs only): what could sit near `f_ks` as demo input, then optics, media artifacts and a lens of eight axes. Concept notes in `ideas/` (`f_cgl.md`, `f_nematic.md`, `f_solver_outlets.md`, `phenomena_survey.md`, `media_artifacts_map.md`, `axes_of_investigation.md`) and `docs/f-reference/pattern_formation_orientation.md`; nothing specced or built. Gate `P-pattern-gen`.

## Next (Claude's lean; Matt decides)

0. Stable push (Matt, 2026-11-06): batch 3, `f_tf_tensormap`, `f_tf_hatch`, `f_tf_axisflow`, `f_vf_fieldmap`, `f_vf_potential`, `f_vf_flow` and `f_tone_curve` moved, so all seven are in `.specify/stable/`; batch 4 triage is done (`.specify/maintenance/batch4_triage_2026-11-06.md`), Group A (`f_vf_warp`, `f_stipple`, `f_vf_glow`, `f_vf_prism`) moved to `.specify/stable/` 2026-11-06; Group B (`f_vf_advect`, `f_vf_streak`) moved to `.specify/stable/` 2026-11-06; `f_vf_optical_flow` and `f_vf_seeds` bypass passthrough done 2026-11-06 (look and bench passed); `f_vf_vortex` moved to `.specify/stable/` 2026-11-06, batch 4 done; bar is in `HANDOFF_ARCHIVE.md`, 2026-11-06 entries.

1. Print-styles: review the PRELIMINARY gates and clarify `f_halftone` and `f_engrave`; `f_vf_erode` Phase 0 done 2026-11-08 (T016, T017; T015 accepted for now). **`f_vf_erode` (2026-11-10): CLOSED and moved to `.specify/stable/f_vf_erode/` (preflight T042). Built, benched (codebox 17/17, module 5/5; tier 1 11/11) and looked at by Matt at all defaults (it looks right, with Feed and Fade on an animated input); Feed and Fade are in. Render-size scaling, docs, helpfile, panel and menu are done; the menu category stays provisional (`G-menu`). Not blocking: the 1920 x 3840 cost is unmeasured.** `f_paper` (now additive) still needs a spec; `f_misregister` is PAUSED (Matt, 2026-11-10) until the scoped-presets spike (`ideas/f_util_scoped_presets.md`) shows whether it needs to be a module (2026-11-12: the one-plate chain gives the look as plain Vsynth modules, Matt live; the variation half is folded into `f_util_vary`, see HANDOFF). Nothing runs without Matt's go.
2. `f_ks`: its docs (T040) remain (name closed 2026-11-06, T010) (tuning done 2026-10-31: map, defaults and ranges unchanged).
3. Packaging (`G-packaging`): the biggest strategic gap; no tag, icon or install test yet.
4. `f_masonry` adopts tagged textures (Matt, 2026-11-01: later, not yet). Its modulation is by space (slot, brick, pixel) with a depth per appearance param in each: 6 params x 3 spaces = 18 depths, so "one tag per named `<param>_tex`" needs a decision about the spaces. It is the module on the never-regenerate list (`G-masonry`).
5. The UI design conversation toward a design skill: `ideas/ui_design_concepts.md` (gate `G-ui-density`).

7. **Phase 1 of the four new modules, one Claude Code session each, one at a time (one Max, one bench):** `f_vf_resonate` first, then `f_dynamics`, `f_wavetable` (starts with the unread `vs_newTime` / `vs_sync` trace, T018), `f_crossover` (the 18 to 24 pass ladder is the cost risk).

11. **`f_wavetable` Accumulate mode** (Matt, 2026-11-26): a temporal Phase mode (Stateless / Accumulate; FM inlet = integrated rate in cycles per frame, flat seed, leak plus reset). Moved back from `.specify/stable/` for it. Built offline 2026-11-26 (T081 to T084 and the T087 docs), no bench run. Record: `.specify/f_wavetable/tasks.md` Phase 6 (T081 to T087), spec User Story 9. Parked offshoots in `.specify/gates.md` (`P-wavetable-seed`, `P-wavetable-couple`, `P-wavetable-tile`, `P-wavetable-clip`, `P-quasi-nwaves`).
6. **`f_vf_erode` Live-style panel** (Matt chose the layout 2026-11-18, `ideas/m4l_ui_design.md`; gate `G-m4l`): apply plan drafted as `.specify/stable/f_vf_erode/tasks.md` Phase 4, T100-T107, nothing built; waits on Matt's go and the three T100 choices.

## Owed to Matt

- **Pattern generators (2026-11-27):** which direction, if any: a NumPy spike over the complex Ginzburg–Landau (c1, c3) plane (verifies the regimes, written from memory), an `f_nematic` spike, reading Aranson and Kramer's CGLE review, or none yet. Optional: a look at jit.fx `crt` and `vhs` in Max (judged from attribute names only). Vsynth overlap check done 2026-11-27 (no overlap). Gate `P-pattern-gen`.
- **Cross-synthesis specs (2026-11-25):** answers to the question table in `.specify/cross_synthesis/overview.md` (names, Q1 to Q6), and a go plus one real image pair for the shared offline NumPy experiment (overview S1). Gate `G-cross-synth`.
- **`f_vf_resonate` Phase 5 (2026-11-25):** nothing (helpfile passed live, Matt 2026-11-25); the stale `G-helpfiles` gate row was closed (removed) at Matt's word, 2026-11-25 (the 13-helpfile audit stays in `ideas/f_helpfile_content_audit_2026-10-13.md`).
- **Four new modules (2026-11-25):** `f_dynamics`: G8 target CONFIRMED (Matt, 2026-11-25, `.specify/stable/f_dynamics/tasks.md` T017; the 2026-11-27 tidy found this line stale); a go for each other Phase 1 bench run (one named test, `-q`); commit of two edits in `~/Github/agent-skills` (`omp-fanout/references/lessons.md`, `jit-gen-codebox/references/sampling.md`); `tests/build/test_gates.py` was not run this session (run with Matt's go before the commit that lands these records).

- **`f_wavetable` Accumulate (2026-11-26):** built offline through T083, panel by recommendation (T084), docs and helpfile written (T087). T085 bench RUN 2026-11-26: 13/14, one fail ("held press: step 2 integrates", `tests/logs/20261126-233809-bench.log`, cause not investigated); cost 2/2, contract 2/2. T086 passed (Matt, live, 2026-11-26). Failing row traced 2026-11-27 (a test bug, fixed, rerun 14/14 2026-11-27); preflight Part 2 (the helpfile look), then your go to move it back to `stable/`. Record: `.specify/f_wavetable/tasks.md` Phase 6.

- **`f_lfo` (2026-11-24):** Matt's live looks are done (preset recall, pill, two copies, outlets against `vs_lfo`: fine, Matt 2026-11-24). Preflight signed off (Matt, 2026-11-24). Owed: the ms cost (T053, left open on purpose); `.specify/f_lfo/tasks.md`.

- **Audio modules, Max (2026-11-16; offline build by Claude, nothing heard):** `f_a_ripple` (`.specify/f_a_ripple/tasks.md` T013), `f_a_purr` (`.specify/f_a_purr/tasks.md` T047: also the first compile of its realism code), `f_a_decorrelate` (`.specify/f_a_decorrelate/tasks.md` T016 spike and T024), and the menu (`.specify/f_modules_menu/tasks.md` T076). Until then the README keeps the warning marks. Audio helpfile shape is an unstarted item.
- **Runs and looks:** the `f_separate` revision of 2026-11-14 (HSL ink table with clickable swatches, composite on outlet 0, three inks): benched green 2026-11-14 (T054); owed: a live look at the panel, helpfile and four demos (T055), record `.specify/stable/f_separate/tasks.md` Phase 4; the new `f_vf_stamp` helpfile; the regenerated `f_modules` dropdowns; the corrected helpfile (Caustic notes); `f_caustic` demo-patch chain-cost check (untouched since 2026-10-08).
- **Decisions (print-styles):** the PRELIMINARY gates in the `f_vf_erode` and `f_engrave` `tasks.md` files (`f_halftone`'s all confirmed 2026-11-14) and the remaining ones in `f_separate` (`G-print-prelim`); which `f_separate` mode to keep or default to (Unmix, Nearest, Project); then `f_engrave`'s method, once its spike report exists (`G-engrave-method`).
- **Decisions:** Batch 4: the remaining calls are the optical_flow / seeds passthrough details and the vortex mod-inlet gating (Matt: later).
- **Decision:** whether to drop the `ANTHROPIC_API_KEY` export from `~/.zshrc` line 8 (it makes `claude -p` bill an empty API account; HANDOFF 2026-11-15).
- **Optional cleanup:** `scratch/experiments/f_weave_character/` (local, gitignored) is redundant with the shipped `f_weave`; delete whenever.
- **Later, no date:** the `f_weave` name (`G-weave-scope`, question 6): revisit once the module is better known.

## Conventions in force

Detail is in `CLAUDE.md`, `.specify/constitution.md` and `skills/`; the ones that most often decide what a module must look like:

- `definition.py` is the source of truth; a hand edit in Max is written back; `tests/build/test_drift.py` ratchets a shrinking baseline.
- Verification tiers: math mirror, bench execution, live judgment. Pre-convention modules need tier 1 when a closed-form check exists at moderate cost, otherwise a recorded skip.
- Gain / mix split (`gain` unbounded, `mix_pct` 0-100) for additive-layer modules; processors with no dry/wet control don't get `mix_pct`.
- Bypass via a codebox `bypass_gate` Param, never native `@bypass`.
- Outputs follow the render size (`render_dim`); controls named Width / Height are gone.
- Texture modules chain through `jit.gl.pix`; audio modules use MSP cables and can't plug into them (`G-audio`).

## Where things live

- `HANDOFF.md`: START HERE and the latest entry. `HANDOFF_ARCHIVE.md`: grep for history.
- `.specify/gates.md`: blocked and parked items with deciders and tripwires.
- `.specify/<module>/{spec,plan,tasks}.md`, with `stable/`, `paused/`, `superseded/`: the module record. Unticked boxes in older build checklists are history, not status.
- `ideas/INDEX.md`: map of idea notes. `docs/f-reference/module-inventory.md`: one line per module.
- README Patches table: the module list and ⚠ markers; it generates `f_Launch`.
