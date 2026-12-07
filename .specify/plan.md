# f_ — Focus

_Rewritten 2026-10-31; reconciled against tasks.md, gates.md and git on 2026-11-27; item 9 and the Conventions line brought current against git and the notebook tasks file on 2026-11-30 (a docs review, nothing re-run)._ Orientation only: what is Active, what is Next, what is owed to Matt. Blocked and parked things are in `.specify/gates.md`. Per-module detail is in `.specify/<module>/tasks.md` and `docs/f-reference/`. Session state is in `HANDOFF.md` (START HERE block). The previous full plan (resolved history, "Still open" 1-14, workstream prose) is in git: `git show b170fa1:.specify/plan.md`. The pre-reconcile version of this file is in git at commit 8e7099e.

## Active

1. **`f_wavetable` Accumulate mode** (Matt, 2026-11-26): bench 14/14 (`tests/logs/20261127-130903-bench.log`), helpfile look passed (Matt, 2026-11-27). MOVED back to `stable/` 2026-12-06 on Matt's go. Record: `.specify/stable/f_wavetable/tasks.md` Phase 6 and the 2026-12-06 note at its end (README Unverified mark cleared 2026-12-06, Matt). Parked offshoots: `P-wavetable-*`, `P-quasi-nwaves`.
2. **Pattern generators: `f_cgl` and `f_nematic`** (Matt, 2026-11-27; gate `P-pattern-gen`): spikes run, Decisions accepted wholesale by Matt for both, Phase 0 mirrors done, Phase 1 built offline and merged. `f_nematic` (level A): bench 5/5, contract 2/2, level C not built; `f_cgl`: Phases 2 to 4 built offline, bench 10/12 (two slow rows timed out) and contract 2/2, module bench 3/3, docs and helpfile written; built and benched; Matt's looks T028, T034, T042 and the helpfile look passed (live, 2026-12-06, per `.specify/f_cgl/tasks.md`); benches rerun green 2026-12-06 and cost within the global 5 ms heavy tier (about 4.5 ms at 1080p, upper bound; gate `W-cgl-cost` removed); preflight Part 1 and 2a done (reviews predate the fixes); Helpfile looks after the layout change passed (Matt, live, 2026-12-06); no new console lines (Matt, 2026-12-06), T054 ticked. `f_nematic` Phase 2 consumer looks passed (T050 to T053, Matt, live, 2026-11-27 and 2026-12-06, Kinem source; Q4 and the strength-100 trap not explicitly answered). Records: `.specify/f_cgl/`, `.specify/f_nematic/`; concept notes in `ideas/`.
3. **UI roles spike** (Matt, 2026-11-22): the rule is applied to 22 shipped modules (committed). Open: Matt's look at the 8 pool panels, J2 sheets; J3 done, inconclusive (3 of 6, chance level); T014's J1 vs J2 half waits on the T011 sheets. Gate `G-ui-density`. Record: `.specify/ui_primary_params/`.
4. **Preflight and verification loops** (`.specify/preflight/`): Phase 0 and Phase 1 (T010 to T013) done 2026-11-27; T014 onward waits for Matt's go.
5. **Cross-synthesis specs** (`f_midside`, `f_vocoder`, `f_convolve`, `f_phasemag`, `f_freqshift`): five draft specs, nothing built, no Matt decisions. Gate `G-cross-synth`.
6. **`f_modules` menu redesign** (Matt's, in progress; `G-menu`; the Audio dropdown look is T076).
7. **`f_singularities`** (renamed from `f_cores` 2026-12-05 and from `f_defects` 2026-11-29, Matt): a shared reader that marks the swirl centers of `f_cgl`, `f_nematic` and any vecfield. Built, benched (tier 1 16/16, codebox bench 7/7, contract bench 2/2, re-run after the rename), registered and committed (`ba67aa4`); Matt's live looks and helpfile look passed. Preflight Part 2a done offline 2026-11-29 (two concerns, status lines fixed), Part 2b console lines passed (Matt, live, 2026-11-29), `test_gates` 5/5. Open: the five follow-ups above. Record: `.specify/stable/f_singularities/tasks.md`.
8. **Record-keeping:** HANDOFF tidied and this file reconciled 2026-11-27. Keep using it; add per-workstream blocks only if `gates.md` is not enough.
9. **Open notebook for mattfisher.io** (gate `P-web-shim`; records `.specify/web_notebook/tasks.md` and `.specify/notebook/contract.md`): the live-cell contract is built (runtime, `check_cell.py`, wave tooling), and per the tasks file and `build/notebook/cells/*.json` 46 cells exist, all marked `seen` (cgl, ks, the three pilot cells and omp wave 1; commit 277ac66). `wave_field` is parked by Matt (T016). Open: Matt's look and go to commit the site repo, which `git status` shows with uncommitted edits (T005), and a `vitepress build` check (T006). `build/export_notebook.py` has an uncommitted edit (README descriptions and source links per cell; not read through).

**Finished and moved to `stable/` 2026-12-06 (Matt's go):** `f_timemap` (per-pixel frame delay; menu place provisional); `f_vf_resonate` (Phases 0 to 5, preflight Part 2 passed 2026-11-25; open: T061 radius ramp on sharp sources, unexplained) (moved to `stable/` 2026-12-06 with that open item recorded); `f_lfo` MOVED to `stable/` 2026-12-06 on Matt's go (preflight signed off 2026-11-24; open on purpose: T053 ms cost, and T025, T033, T044 have no recorded full pass, see the note at the end of `.specify/stable/f_lfo/tasks.md`). `f_wave_field` is done except T041 (the `f_cymascope` front end, not started). `f_vf_stamp` is done; its helpfile still wants a look (per the docs, not verified), menu category provisional.

**Closed, one line (records in each module's `tasks.md`, narrative in `HANDOFF_ARCHIVE.md`):** stable: `f_crossover` (2026-11-26; auto-normalize parked, `P-crossover-autonorm`), `f_dynamics` (G8 target confirmed 2026-11-25), `f_halftone`, `f_vf_erode`, `f_separate`, `f_poincare`, `f_util_vary`, `f_vf_advect` and the 2026-11-06 stable pushes. Also closed: the `render_dim` migration, the `f_weave` rework, `f_tf_hatch`, per-channel saturation in vecfield encoders, the audio archetypes build (A to D, Max checks owed below). `f_ks` docs T040 passed 2026-11-27 (Matt).

## Next (Claude's lean; Matt decides)

0. **`f_particles`** (gate `P-cores-particles`, spec `.specify/f_particles/`): built, benched on the GPU, doc, helpfile and demo written, preflight Part 1 9 ok, Part 2a reviewed, Part 2b passed by Matt (live, 2026-11-29). Open, not blocking: brightness vs render size (normalized 2026-11-29, Matt looked: right). The menu entry is provisional (`G-menu`); Size 4 composite cost is not measured (Matt: ignore, 2026-11-29). `f_singularities` is closed; `f_peaks` is parked.

1. (Done 2026-12-06: `f_wavetable` moved to `stable/`. `f_lfo` and `f_vf_resonate` followed the same day.)
2. **Print-styles:** review the PRELIMINARY gates (`G-print-prelim`) and clarify `f_engrave` (specified, nothing built; `G-engrave-method`); `f_paper` needs a spec; `f_misregister` is paused (the one-plate chain gives the look, folded into `f_util_vary`).
3. **Packaging** (`G-packaging`): the biggest strategic gap; no tag, icon or install test yet.
4. **`f_masonry` adopts tagged textures** (later, not yet; 6 params x 3 spaces = 18 depths; `G-masonry`, the never-regenerate module).
5. **The UI design conversation** toward a design skill: `ideas/ui_design_concepts.md` (`G-ui-density`).
6. **`f_vf_erode` Live-style panel** (Matt chose the layout 2026-11-18, `G-m4l`): apply plan is `.specify/stable/f_vf_erode/tasks.md` Phase 4, T100 to T107, nothing built; waits on Matt's go and the three T100 choices.
7. Phase 1 of four new modules is done for all four (resonate, dynamics, wavetable, crossover); one Max and one bench, so one module per session was the rule.

## Owed to Matt

- **Decisions:** `f_vf_fluid` failing the contract bench on frame size (640 x 640 against 512 x 512: update the expectation or fix the module); the print-styles PRELIMINARY gates and which `f_separate` mode to keep or default to (Unmix, Nearest, Project); `f_engrave`'s method once its spike report exists; whether to drop the `ANTHROPIC_API_KEY` export from `~/.zshrc` (HANDOFF 2026-11-15; not re-read this session).
- **Cross-synthesis (`G-cross-synth`):** answers to the question table in `.specify/cross_synthesis/overview.md` (names, Q1 to Q6), and a go plus one real image pair for the shared NumPy experiment (S1).
- **Audio modules, Max (offline build 2026-11-16, nothing heard):** `f_a_ripple` (`.specify/f_a_ripple/tasks.md` T013), `f_a_purr` (T047, also the first compile of its realism code), `f_a_decorrelate` (T016 spike, T024), and the menu (`.specify/f_modules_menu/tasks.md` T076). The README keeps the warning marks until then. Audio helpfile shape is an unstarted item.
- **Looks:** the 8 pool panels of the UI roles spike and the `f_vf_ch` and `f_wc` helpfile embeds (10 px short); `f_separate` panel, helpfile and four demos (T055, `.specify/stable/f_separate/tasks.md` Phase 4); the new `f_vf_stamp` helpfile; the regenerated `f_modules` dropdowns; the corrected `f_caustic` helpfile (Caustic notes) and its demo chain-cost check (untouched since 2026-10-08).
- **`f_lfo`:** the ms cost (T053, left open on purpose).
- **Preflight (T021 onward, the reviewer procedure):** a go. T014 and T020 are done; `review-rubric.md` is in agent-skills (`fa31549`).
- **`f_nematic` N13 to N15:** done 2026-12-06 (above). `f_cgl` looks and helpfile look are done (2026-12-06).
- **Housekeeping Matt owns:** `~/Github/agent-skills` shows pending zip changes (`git status` there, 2026-11-27); an older note named two `.md` edits there (`omp-fanout/references/lessons.md`, `jit-gen-codebox/references/sampling.md`) that no longer show as pending (not verified further). `tests/build/test_gates.py` is run with Matt's go before the last commit of a session (last run 2026-11-27, 5/5, before the tidy; not rerun since).
- **Optional cleanup:** `scratch/experiments/f_weave_character/` (local, gitignored) is redundant with the shipped `f_weave`; delete whenever.
- **Later, no date:** the `f_weave` name (`G-weave-scope`, question 6).

## Conventions in force

Detail is in `CLAUDE.md`, `.specify/constitution.md` and the skills (installed from agent-skills, not in this repo); the ones that most often decide what a module must look like:

- `definition.py` is the source of truth; a hand edit in Max is written back; `tests/build/test_drift.py` ratchets a shrinking baseline.
- Verification tiers: math mirror, bench execution, live judgment. Pre-convention modules need tier 1 when a closed-form check exists at moderate cost, otherwise a recorded skip.
- Gain / mix split (`gain` unbounded, `mix_pct` 0-100) for additive-layer modules; processors with no dry/wet control don't get `mix_pct`.
- Bypass via a codebox `bypass_gate` Param, never native `@bypass`.
- Outputs follow the render size (`render_dim`); controls named Width / Height are gone.
- Texture modules chain through `jit.gl.pix`; audio modules use MSP cables and can't plug into them (`G-audio`).
- **Cost target (Matt, 2026-12-06):** per-module whole-chain cost at 1080p, default settings, on the cost bench: a typical module at or under **2 ms**; a heavy solver or generator (the `f_ks`, `f_cgl`, `f_nematic`, `f_particles` family) at or under **5 ms**; above 5 ms needs a `gates.md` row saying why and who accepted it. A sum of stage upper bounds counts if labeled inferred. Reasoning (Claude's, a 60 fps frame is about 16.7 ms, a chain of four to six modules), not measured on a real Vsynth frame. In the constitution as Constraint 7 (2026-12-06). Existing per-module targets (`f_nematic` 5 ms, `f_particles` 4 ms) predate it; `f_particles` Size 4 (about 4.8 ms, inferred) would pass at 5.

## Where things live

- `HANDOFF.md`: START HERE and the latest entry. `HANDOFF_ARCHIVE.md`: grep for history.
- `.specify/gates.md`: blocked and parked items with deciders and tripwires.
- `.specify/<module>/{spec,plan,tasks}.md`, with `stable/`, `paused/`, `superseded/`: the module record. Unticked boxes in older build checklists are history, not status.
- `ideas/INDEX.md`: map of idea notes. `docs/f-reference/module-inventory.md`: one line per module.
- README Patches table: the module list and ⚠ markers; it generates `f_Launch`.
