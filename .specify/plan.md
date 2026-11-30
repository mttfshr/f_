# f_ — Focus

_Rewritten 2026-10-31; reconciled against tasks.md, gates.md and git on 2026-11-27._ Orientation only: what is Active, what is Next, what is owed to Matt. Blocked and parked things are in `.specify/gates.md`. Per-module detail is in `.specify/<module>/tasks.md` and `docs/f-reference/`. Session state is in `HANDOFF.md` (START HERE block). The previous full plan (resolved history, "Still open" 1-14, workstream prose) is in git: `git show b170fa1:.specify/plan.md`. The pre-reconcile version of this file is in git at commit 8e7099e.

## Active

1. **`f_wavetable` Accumulate mode** (Matt, 2026-11-26): bench 14/14 (`tests/logs/20261127-130903-bench.log`), helpfile look passed (Matt, 2026-11-27). The move back to `stable/` is HELD by Matt. Record: `.specify/f_wavetable/tasks.md` Phase 6. Parked offshoots: `P-wavetable-*`, `P-quasi-nwaves`.
2. **Pattern generators: `f_cgl` and `f_nematic`** (Matt, 2026-11-27; gate `P-pattern-gen`): spikes run, Decisions accepted wholesale by Matt for both, Phase 0 mirrors done, Phase 1 built offline and merged. `f_nematic` (level A): bench 5/5, contract 2/2, level C not built; `f_cgl`: Phases 2 to 4 built offline, bench 10/12 (two slow rows timed out) and contract 2/2, module bench 3/3, docs and helpfile written; built and benched, NOT closed: open are Matt's looks (T028, T034, T042), preflight Part 2 (T054) and the D20 cost target (gate `W-cgl-cost`). T025's first look passed (Matt, 2026-11-27); nothing else looked at for either. Records: `.specify/f_cgl/`, `.specify/f_nematic/`; concept notes in `ideas/`.
3. **UI roles spike** (Matt, 2026-11-22): the rule is applied to 22 shipped modules (committed). Open: Matt's look at the 8 pool panels, J2 sheets; J3 done, inconclusive (3 of 6, chance level); T014's J1 vs J2 half waits on the T011 sheets. Gate `G-ui-density`. Record: `.specify/ui_primary_params/`.
4. **Preflight and verification loops** (`.specify/preflight/`): Phase 0 and Phase 1 (T010 to T013) done 2026-11-27; T014 onward waits for Matt's go.
5. **Cross-synthesis specs** (`f_midside`, `f_vocoder`, `f_convolve`, `f_phasemag`, `f_freqshift`): five draft specs, nothing built, no Matt decisions. Gate `G-cross-synth`.
6. **`f_modules` menu redesign** (Matt's, in progress; `G-menu`; the Audio dropdown look is T076).
7. **`f_cores`** (renamed from `f_defects` 2026-11-29, Matt): a shared reader that marks the swirl centers of `f_cgl`, `f_nematic` and any vecfield. Built, benched (tier 1 16/16, codebox bench 7/7, contract bench 2/2, re-run after the rename), registered and committed (`ba67aa4`); Matt's live looks and helpfile look passed. Preflight Part 2a done offline 2026-11-29 (two concerns, status lines fixed), Part 2b console lines passed (Matt, live, 2026-11-29), `test_gates` 5/5. Open: the five follow-ups above. Record: `.specify/stable/f_cores/tasks.md`.
8. **Record-keeping:** HANDOFF tidied and this file reconciled 2026-11-27. Keep using it; add per-workstream blocks only if `gates.md` is not enough.

**Finished, not yet `stable/` (Matt's call):** `f_vf_resonate` (Phases 0 to 5, preflight Part 2 passed 2026-11-25; open: T061 radius ramp on sharp sources, unexplained) and `f_lfo` (preflight signed off 2026-11-24; T053 ms cost open on purpose). `f_wave_field` is done except T041 (the `f_cymascope` front end, not started). `f_vf_stamp` is done; its helpfile still wants a look (per the docs, not verified), menu category provisional.

**Closed, one line (records in each module's `tasks.md`, narrative in `HANDOFF_ARCHIVE.md`):** stable: `f_crossover` (2026-11-26; auto-normalize parked, `P-crossover-autonorm`), `f_dynamics` (G8 target confirmed 2026-11-25), `f_halftone`, `f_vf_erode`, `f_separate`, `f_poincare`, `f_util_vary`, `f_vf_advect` and the 2026-11-06 stable pushes. Also closed: the `render_dim` migration, the `f_weave` rework, `f_tf_hatch`, per-channel saturation in vecfield encoders, the audio archetypes build (A to D, Max checks owed below). `f_ks` docs T040 passed 2026-11-27 (Matt).

## Next (Claude's lean; Matt decides)

0. **`f_cores` follow-ups** (captured 2026-11-29 in `ideas/cores_next_steps.md`, gate `G-cores-next`): 1 close out (bridge-note update, the fresh-context review, `test_gates`), 2 a demo (`demo_cores`), 3 a count and event outlet; 5 a particle layer reopened 2026-11-29: spike plan `ideas/f_particles_spike.md` written, nothing run (`P-cores-particles`; Jitter's `jit.p.*` objects found and compared in the plan; D1 to D7 accepted; NumPy tier run 2026-11-29, no stop rule triggered; tier 2: T2.1 position update run live 2026-11-29 (0.04 ms at 262k particles, matches the mirror); T2.2 scatter run live 2026-11-29 (exact against the mirror; 1.7 ms per scatter at 262k converged particles, so the GPU path fits the 4 ms budget at 262k); T2.3 CPU chain not run; **module spec written 2026-11-29 in `.specify/f_particles/` (Matt: "Spec the module"), decisions D1 to D10 are his, nothing built**); **4 a sibling reader reopened 2026-11-29: spike plan `ideas/f_peaks_spike.md`, NumPy tier run, result appended (`P-cores-sibling-reader`).** Items 1 to 3 done 2026-11-29; the count (item 3) was merged into `f_cores` as outlets 2 to 5 (Matt, "merge it"; record `.specify/stable/f_cores/count/`). Benches re-run live on the merged module 2026-11-29 (marks 7/7, count 5/5, contract 2/2) and Matt saw count, bangs and debounce move. Part 2a review done and acted on, `demo_cores_count` triaged (polishing), count cost resolved (0.25 ms per frame at 1080p). D1 to D6 of the peaks spike accepted (Matt, 2026-11-29); its NumPy tier ran 2026-11-29 (Claude, offline): stop rule 2 triggered on `f_vf_ch` (droplets are flat-topped blobs, not peaks); candidate C also run (accurate on compact droplets, multi-pass, count chatters); Matt PARKED it 2026-11-29 (gate `P-cores-sibling-reader`); D2 stays open.

1. **Rerun and close `f_wavetable`:** Matt's go to move it to `stable/` (held).
2. **Print-styles:** review the PRELIMINARY gates (`G-print-prelim`) and clarify `f_engrave` (specified, nothing built; `G-engrave-method`); `f_paper` needs a spec; `f_misregister` is paused (the one-plate chain gives the look, folded into `f_util_vary`).
3. **Packaging** (`G-packaging`): the biggest strategic gap; no tag, icon or install test yet.
4. **`f_masonry` adopts tagged textures** (later, not yet; 6 params x 3 spaces = 18 depths; `G-masonry`, the never-regenerate module).
5. **The UI design conversation** toward a design skill: `ideas/ui_design_concepts.md` (`G-ui-density`).
6. **`f_vf_erode` Live-style panel** (Matt chose the layout 2026-11-18, `G-m4l`): apply plan is `.specify/stable/f_vf_erode/tasks.md` Phase 4, T100 to T107, nothing built; waits on Matt's go and the three T100 choices.
7. Phase 1 of four new modules is done for all four (resonate, dynamics, wavetable, crossover); one Max and one bench, so one module per session was the rule.

## Owed to Matt

- **Decisions:** whether `f_vf_resonate` and `f_lfo` move to `stable/`; `f_vf_fluid` failing the contract bench on frame size (640 x 640 against 512 x 512: update the expectation or fix the module); the print-styles PRELIMINARY gates and which `f_separate` mode to keep or default to (Unmix, Nearest, Project); `f_engrave`'s method once its spike report exists; whether to drop the `ANTHROPIC_API_KEY` export from `~/.zshrc` (HANDOFF 2026-11-15; not re-read this session).
- **Cross-synthesis (`G-cross-synth`):** answers to the question table in `.specify/cross_synthesis/overview.md` (names, Q1 to Q6), and a go plus one real image pair for the shared NumPy experiment (S1).
- **Audio modules, Max (offline build 2026-11-16, nothing heard):** `f_a_ripple` (`.specify/f_a_ripple/tasks.md` T013), `f_a_purr` (T047, also the first compile of its realism code), `f_a_decorrelate` (T016 spike, T024), and the menu (`.specify/f_modules_menu/tasks.md` T076). The README keeps the warning marks until then. Audio helpfile shape is an unstarted item.
- **Looks:** the 8 pool panels of the UI roles spike and the `f_vf_ch` and `f_wc` helpfile embeds (10 px short); `f_separate` panel, helpfile and four demos (T055, `.specify/stable/f_separate/tasks.md` Phase 4); the new `f_vf_stamp` helpfile; the regenerated `f_modules` dropdowns; the corrected `f_caustic` helpfile (Caustic notes) and its demo chain-cost check (untouched since 2026-10-08).
- **`f_lfo`:** the ms cost (T053, left open on purpose).
- **Preflight (T021 onward, the reviewer procedure):** a go. T014 and T020 are done; `review-rubric.md` is in agent-skills (`fa31549`).
- **`f_nematic` N13 to N15:** your live look at `f_nematic` outlet 1 in `f_tf_hatch`, `f_tf_glyph`, `f_tf_aniso_blur` (strength 1, angle_offset 0; Phase 2 of its tasks). Also your `f_cgl` looks (T028 PT texture, T034 views, T042 outlet 2) and the helpfile look (T054); bench results are recorded.
- **Housekeeping Matt owns:** `~/Github/agent-skills` shows pending zip changes (`git status` there, 2026-11-27); an older note named two `.md` edits there (`omp-fanout/references/lessons.md`, `jit-gen-codebox/references/sampling.md`) that no longer show as pending (not verified further). `tests/build/test_gates.py` is run with Matt's go before the last commit of a session (last run 2026-11-27, 5/5, before the tidy; not rerun since).
- **Optional cleanup:** `scratch/experiments/f_weave_character/` (local, gitignored) is redundant with the shipped `f_weave`; delete whenever.
- **Later, no date:** the `f_weave` name (`G-weave-scope`, question 6).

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
