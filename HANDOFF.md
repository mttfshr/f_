# HANDOFF

## START HERE (2026-11-27, tidied)

**Read order for a new session:** CLAUDE.md, this block, `.specify/plan.md` (one-page focus), `.specify/gates.md`. README.md is NOT required. Older entries and the pre-tidy block (2026-11-27, with the full narrative of every closed workstream) are in `HANDOFF_ARCHIVE.md`: grep it, do not read it whole.

**Closed, one line each (records in the module's `tasks.md`, detail in the archive):** `f_crossover` stable 2026-11-26 (auto-normalize parked, `P-crossover-autonorm`); `f_dynamics` stable (Phases 0 to 5, G8 target confirmed by Matt 2026-11-25, `.specify/stable/f_dynamics/tasks.md` T017); per-channel saturation in vecfield encoders (nine modules fixed, benched and looked at 2026-11-16; `f_vf_vortex` and `f_vf_vorticity` left alone on purpose); audio archetypes A to D built 2026-11-16 (Matt's Max checks still owed, below); `f_halftone`, `f_vf_erode`, `f_separate`, `f_poincare`, `f_util_vary` stable; skill evals closed 2026-11-15; `f_vf_optical_flow` renamed `f_vf_lk` 2026-11-22 (Recipes menu off, `RECIPES = []`).

### In progress (one line each: where it stopped, next step)

1. **`f_wavetable` Accumulate mode** (`.specify/f_wavetable/tasks.md` Phase 6). T081 to T084, T086, T087 docs done; T085 bench RUN 2026-11-26: 13/14, the one fail is "held press: step 2 integrates" (2.5e-2 against 1e-4, `tests/logs/20261126-233809-bench.log`), TRACED 2026-11-27 (Claude, offline, inferred until rerun): a test bug, `PINNED_STEP` rate_gain 0.05 x the 0.5 field gives 0.575 not 0.55; test fixed (`rate_gain=0.0`), bench RERUN 2026-11-27 14/14 (`tests/logs/20261127-130903-bench.log`); cost file 2/2 and contract bench 2/2. Preflight Part 2 helpfile look PASSED (Matt, live, 2026-11-27). Move to `stable/` HELD by Matt; waits for his go. Parked offshoots: gates `P-wavetable-*`.
2. **Pattern generators and phenomena** (docs only, `P-pattern-gen`). Concept notes only; nothing specced, built or run. Next is Matt's pick (see Candidates A). Vsynth overlap check done 2026-11-27: no overlap (`vs_chemical_osc` is a feedback loop, not a solver).
3. **Preflight and verification loops** (`.specify/preflight/`, committed). Phase 0 done (T001 to T003); no code written. Next: Matt's go for Phase 1, T010 (move `content_extent` into `build/helpfile_fit.py`). The spec-kit half (against the same two articles) was handed to another conversation and not started.
4. **UI roles spike** (`.specify/ui_primary_params/`, `G-ui-density`). Rule applied to 22 shipped modules (committed; `f_sirds` reverted, it does not reproduce from its definition). Owed: Matt's look at the 8 pool panels, helpfile embeds for `f_vf_ch` and `f_wc` 10 px short, J2 sheets (T011), J3 (T012 to T014) unrun.
5. **Cross-synthesis specs** (`.specify/cross_synthesis/`, `G-cross-synth`). Five draft specs, nothing built, no Matt decisions. Next: Matt answers the overview's questions and gives an image pair for experiment S1; then `f_midside` Phase 1.
6. **Audio modules, Max checks** (`f_a_ripple` T013, `f_a_purr` T047 and the first compile of its realism code, `f_a_decorrelate` T016 and T024, menu T076). Built offline 2026-11-16; nothing heard. README keeps the warning marks until then.

### Candidates (Matt decides)

**A. Needs a pick from Matt**
- Pattern generators, `P-pattern-gen`: (a) NumPy spike over the complex Ginzburg-Landau (c1, c3) plane (`ideas/f_cgl.md`; verifies regimes written from memory), (b) `f_nematic` spike (`ideas/f_nematic.md`), (c) read Aranson and Kramer's CGLE review, (d) none yet.
- `f_vf_resonate` and `f_lfo` are finished (Phases 0 to 5, preflight Part 2 passed live 2026-11-25 and 2026-11-24) but still sit in `.specify/`, not `stable/`. Open on each: resonate T061 (radius ramp on sharp sources, unexplained), lfo T053 (ms cost, open on purpose). Move both, or name what blocks?
- `f_vf_fluid` fails the contract bench on frame size (640 x 640 against 512 x 512): update the expectation or fix the module.
- Print-styles: the PRELIMINARY gates (`G-print-prelim`), the `f_separate` default mode, `f_engrave` method (`G-engrave-method`).

**B. Claude can do on a go (small, offline)**
- Commit the pending zip changes in `~/Github/agent-skills` if Matt wants them (per `git status` the two `.md` edits named in plan.md no longer show as pending; not verified further).
- Unstarted: `f_wave_field` T041 (`f_cymascope` front end), `f_ks` T006 cost experiment (needs the bench).

**C. Parked or strategic (no action unless Matt reopens; each has a gate row)**
`G-packaging` (no tag, icon or install test), `G-menu`, `G-masonry` (tagged textures), `G-m4l`, `f_vf_erode` Live-style panel (T100 to T107), `f_weave` name, `f_vf_erode` 1920 x 3840 and `f_vf_seeds` 1080p cost unmeasured, `P-crossover-autonorm`.

**Known failures, not mine:** `tests/build/test_layout.py` (`f_vf_erode` overlap pair); `test_build_multistage` ("enc follows the render size", `f_vf_fluid`); `test_benchdeps` (two unregistered benches); contract bench 0/2 on `f_a_decorrelate` and `f_a_purr`; `f_util_vary_row` unrouted tokens (Matt: leave). An old `git stash` (WIP on `e2ca2a4`) stays; Matt said keep it.

**Findings to keep (jit.gl.pix):** a Param named `shape` never received its value; `vec(vec3, scalar)` does not build a vec4 (take components); per-component `switch` / `zap` calls tipped the GL3 capture budget where plain arithmetic did not; a live Int parameter spans 256 values; the contract bench leaves controls at 37% of range before its bypass click; a Max launched before a package file existed cannot find it. Matt, 2026-11-14: `f_vf_erode` has a significant learning curve (a candidate for its helpfile or a recipe).

**Process:** discuss design before code; one phase per turn. **Benches (Matt, 2026-11-10):** run one after a NEW codebox step, then plan benches once per major feature evolution (ask once, fold the commit into that ask); no bench for dial, panel, docs or helpfile changes; offline tier-1, contract and drift tests are free to run as you go. The plain Bash tool runs on the Mac. numpy scripts: `uv run --no-project --with numpy python3 script.py` (system `python3` and `build/py.sh` have no numpy); the benches go through `tests/bench.sh -q <file>`; if it says the bench is not reachable, `uv run --no-project --with numpy python3 tests/lib/benchclient.py health` reopens a wedged one. **The contract bench is scoped by default (2026-11-25, Matt):** `tests/bench.sh -q tests/contracts/bench_modules.py` runs only the modules with uncommitted changes (nothing if none); `BENCH_MODULES=f_a,f_b` names modules, `--all-modules` runs every one; a no-file or `--all` run still covers all. (`BENCH_MODULES` used to be cleared by `bench.sh`; it is honored now.) `sed -i` needs an extension on this Mac, so edit with Python. `test_gates.py` is run with Matt's go before the last commit of a session. Do not mention or follow up on demo `.maxpat` files Matt edits (Matt, 2026-11-01); keep them out of commits. `scratch/` is gitignored (local). Helpfiles: the `f-helpfile` skill, model on `package/help/f_vf_stamp.maxhelp`. Hand-authored `.maxpat` JSON is fine only for bpatcher-composition scratch patches (`skills/vsynth-bpatcher`).

**End of session:** update this block (its **In progress** line first: every unfinished workstream, module or not, with where it stopped and the next step) and the `.specify/gates.md` rows you touched. Keep the new entry under about 15 lines; narrative goes in the commit message.

## 2026-11-27: pattern-generator, phenomena, media-artifact and axes notes, docs only (commits 42ddb72, 4a91ac3, 8d63ff4, and this session's)

- **Discussed with Matt:** what could sit near `f_ks` as a demo-source generator; then optics, media artifacts and a lens of eight axes, always as prompts, never rules. Matt's taste (saved to memory): avoid effects that look like ready-made Instagram filters.
- **Written (Claude, offline, docs only):** `ideas/{f_cgl,f_nematic,f_solver_outlets,phenomena_survey,media_artifacts_map,axes_of_investigation}.md`, `docs/f-reference/pattern_formation_orientation.md`, rows in `ideas/INDEX.md` and `docs/INDEX.md`, an addendum in `docs/max-reference/jit_fx_vs_ideas.md`, gate row `P-pattern-gen`, plan item 12.
- **Checked:** the GL equation and the Benjamin-Feir threshold against the Wikipedia page (fetched 2026-11-27); jit.fx against `jit_fx.md` (offline docs, not Max). **Not checked:** every regime claim and "KS is the phase limit of CGLE" (memory); the other equation forms (KS, Swift-Hohenberg, Gray-Scott); overlap with `docs/vsynth-reference/`.
- **Found:** jit.fx ships `crt`, `vhs`, `bitcrush` and `grain`; my first overlap list missed them and the media map was corrected. `f_nematic` would be the first emergent tensor source (the `f_tf_backlog` producers are derived or authored).
- **Also:** committed Matt's `package/examples/f_demo_crossover.maxpat` and `f_demo_wavetable.maxpat` as a save checkpoint (8d63ff4; not reviewed by Claude).
- **Verified:** `tests/build/test_gates.py` 5/5 after the gate row, with Matt's go (`tests/logs/20261127-104027-offline.log`). No other test run. Nothing built, benched or looked at in Max.
- **Noticed, not changed:** `.specify/f_ks/tasks.md` T040 is unticked while `docs/f-reference/f_ks.md` exists (not opened); the START HERE wavetable lines were stale (corrected above).
- **Owed / next (Matt decides):** see Candidates and plan Owed (a CGL spike, an `f_nematic` spike, or neither).
