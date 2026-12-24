# f_ — Focus

_Goals and Next list rewritten 2026-12-11 (Matt: class within a month, conceptual mapping; no submission for about 6 months). Rewritten 2026-12-07 (Claude, offline docs review against tasks files, gates and git; nothing run in Max)._ Orientation only: what is Active, what is Next, what is owed to Matt. Blocked and parked things are in `.specify/gates.md`. Per-module detail is in `.specify/<module>/tasks.md` and `docs/f-reference/`. Session state is in `HANDOFF.md`. The previous version, with its finished items, is `git show edd9ca0:.specify/plan.md`.

## Active

1. **Notebook mirrors** (`.specify/web_notebook/tasks.md`): every image module has one; all `seen` (T023 to T030; `f_jam` T052, whose physics is a stand-in). Site last synced in full 2026-12-23 (T055). Chains and browser routes are undecided (`ideas/notebook_chains.md`, `P-web-shim`).
2. **Preflight** (`.specify/preflight/`): Phases 0 and 1 and T020 done; T033, T040 and T041 are open (Matt's).
3. **Pattern generators** (gates `P-pattern-gen`; history and per-module records in each `tasks.md`): `f_substitution`, `f_rulerow`, `f_ca`, `f_sandpile`, `f_rivalry` built, benched, looked at by Matt and closed 2026-12-16/17, with its Seamless and Frequency modes added and promoted to `.specify/stable/f_rivalry/` 2026-12-18 on Matt's go; `f_pendulum_field` and `f_pendulum_lfo` promoted to `.specify/stable/` 2026-12-15. Next candidates from the 2026-12-17 survey: excitable media (NumPy spike done 2026-12-17, `ideas/f_excitable_spike.md`: build only as the stimulus-driven module, or drop; Matt chose build 2026-12-17; `f_fn` built, benched and looked at by Matt 2026-12-18, closed 2026-12-18 (T001 to T008 done, all livelooks passed): `.specify/stable/f_fn/`), then Developer (may fold into `f_gs`). Not chosen. `f_talbot` (Talbot-carpet generator, `.specify/paused/f_talbot/spec.md`, recommendations accepted 2026-12-20): plan and tasks written 2026-12-20 (`.specify/paused/f_talbot/tasks.md`, T001 to T023); Phase 0 (the NumPy mirror and tests, T001 to T007) done offline 2026-12-20, 16/16; the codebox benched live 10/10 (T011, Matt's go 2026-12-20; defaults at most 0.73 ms at 1080p); the module is built and contract-tested offline (T012, T013; not yet loaded in Max); the module contract bench is 2/2 live (T014, 2026-12-20); Image at Orders 64 costs 2.06 ms (default Carpet 0.75), default Orders 64 kept (Matt, 2026-12-20); the looks (T015 to T017) passed (Matt, live, 2026-12-20): Soften reversed (0 to 1, T015a), panel re-laid (T015b), cap readout dropped; depth-map input and Tilt added (T017b). **Paused 2026-12-20 (Matt):** Depth and Tilt did not read as parallax; he is researching (T017c). **After that:** rerun both benches (stale since T015a, Matt's go), then close-out (T018 to T023) in a separate session. `f_rt`, Rayleigh-Taylor fingers: built, benched, live look passed 2026-12-20; closed and promoted to `.specify/stable/f_rt/` on Matt's go (T027; preflight 2a text review not run); a Finger (Saffman-Taylor) mode is amendment A1, accepted by Matt 2026-12-21: mirror done (T028, T029), built (T032), then A2 (dark areas as sources, Invert; T040 to T043); benched, documented, live look passes; 1080p cost at render size owed (T045); test patches in `scratch/rt/`, gitignored).
4. **Cross-synthesis specs** (`G-cross-synth`): `f_convolve` built and parked as not stable (`P-convolve`); `f_phasemag` built, looked by Matt (all pass) and parked as not stable (`P-phasemag`); `f_midside` shelved; the rest drafts.
5. **Tensor family**: `f_tf_author` started 2026-12-24, built, benched, Matt's look passes, records and helpfile written; closing it is next (`.specify/f_tf_author/tasks.md`, T015); `f_tf_mix` after it.

## Goals, next 6 months (Matt, 2026-12-11)

- **Class (starts within about a month):** Matt will teach an informal class / study group on Max, Vsynth and `f_` (core Vsynth first, `f_` second: a continuation, Matt 2026-12-15), and wants a few modules he can present and others can install and use. Needs a working install, a chosen showcase set, and UI polish for that set.
- **Conceptual map (for library development and coverage, not class planning; Matt 2026-12-15):** the project's territory and intent are still being established; Matt wants to flesh out what the library is for (starting from `ideas/`, `module-inventory.md`, `pattern_formation_orientation.md`, `phenomena_survey.md`, `axes_of_investigation.md`; Claude read them via digests 2026-12-11, see `ideas/territory_map.md`). Matt 2026-12-11: f_ is open-ended exploration and the map charts an idea space, not a statement of intent; audio is not in the class.
- Package Manager submission is about 6 months out (about 2027-06) and is not a goal for the class.

## Next (Claude's lean from those goals; Matt decides, not a ranking he has confirmed)

1. **Showcase set** (Matt's choice, not yet made; **Matt, 2026-12-17: wait another week, revisit about 2026-12-24**): the modules he will teach first. Install-test and polish only that set. Modules with a live look recorded in the docs: `f_halftone`, `f_engrave`, `f_singularities` (and its two demos), `f_cgl`, `f_nematic`; not judged for fit.
2. **Class install** (`G-packaging`, `packaging/T008`, `T009`, `T010`): a release zip has never been installed anywhere; do it on a second machine or a clean Packages folder, and find out the students' Max and Vsynth versions.
3. **UI polish for the showcase set:** look at any unlooked-at panels among them, helpfile and demo consistency (rules: `ideas/ui_design_concepts.md`).
4. **Conceptual map:** an outline of axes and open questions from the existing idea notes, for Matt to answer; form (doc or conversation) not yet chosen.
5. **Demo wiring cleanup** for demos in the showcase set (`packaging/T024`, the 2026-12-11 audit).
6. **Preflight** (T033, T040, T041), then the later items: print-styles `f_paper` (needs Matt's answers), `f_vf_erode` Live-style panel (`G-m4l`), `f_masonry` tagged textures (`G-masonry`), UI design skill from the confirmed rules.
7. **Ideas beyond `jit.gl.pix`** (22 captured 2026-12-21, `ideas/beyond_pix.md`): two chosen: cracks (item 8) and the growing line, spec drafted 2026-12-22 (`.specify/f_meander/spec.md`, all questions answered; plan and tasks written the same day). Two are finished: the homeostat (closed, not built) and the physics spike (`f_jam`, stable).
8. **NumPy exploration sessions** (Matt, 2026-12-22): first round run 2026-12-22 (Sonnet subagents, offline). **Growing line:** drift and inside mask work offline; `f_meander` plan and tasks written, Phase 0 probes next. **Cracks:** chosen by Matt, scratch patch holds 60 fps and his look passed (2026-12-22); spec, plan and tasks drafted the same day (`.specify/stable/f_crack/`), all questions answered; module built and benched 2026-12-23, flow and flash outlets added and benched the same day (T029), closed the same day on Matt's go, Matt's looks owed (below). **Foam:** on hold (gate `P-foam`). **Seven more specs from the 2026-12-22 offline tests now have plans and tasks,** nothing built except `f_slip` (built, played live and closed 2026-12-23, `.specify/stable/f_slip/`) `f_branch` (the same, `.specify/stable/f_branch/`) and `f_rain` (built 2026-12-23, played live and closed 2026-12-24, `.specify/stable/f_rain/`): `f_firefly`, `f_faraday`, `f_orbit`, `f_attractor` (one line each in `HANDOFF.md`). **Soap film:** `f_soap`, draft spec, plan and tasks 2026-12-23 (`.specify/f_soap/`), D1 to D6 decided by Matt; cost test passed 2026-12-23 (T008), module not built. **Second round, 2026-12-22 (Claude, offline):** cores to a force field works; `f_lc_panel`, `f_epaper` and `f_frost` have draft specs on Matt's ask (`.specify/f_lc_panel/` and the two beside it), now with plans and tasks; on hold (Matt, 2026-12-23; `P-picture-materials`). **Order of work (Claude's proposal 2026-12-23; build order confirmed by Matt the same day):** finish the offline tests (done 2026-12-23, choices settled the same day), then every Max probe in one session (`f_meander`, `f_branch`, `f_rain`, `f_orbit`, `f_soap`), then one module at a time to close-out: `f_slip`, `f_crack`, `f_branch`, `f_rain`, `f_faraday`, `f_soap`, then `f_firefly`, `f_orbit`, `f_attractor`, `f_meander` as the probes suggest. **Third round, same day (Claude, offline):** moving dots and spectral effects; results are in each idea note.

## Owed to Matt

- **`f_crack` (moved to stable 2026-12-23, on Matt's go):** play the finished module, with Reach, Fade and the new panel, and set defaults (`.specify/stable/f_crack/tasks.md` T014, T015); two copies in one patch and the frame rate (T016); open its helpfile (T019).
- **Class first modules (2026-12-11, reframed 2026-12-15):** the class teaches core Vsynth first and `f_` second, a continuation. Which one or two `f_` modules open the second half; Matt is still thinking (not decided; `ideas/territory_map.md` section 9).
- **Doc refresh:** `.specify/docs_refresh/tasks.md`: D01 to D14 done except D08 (port numbering, converted only as docs are edited); D15, the general docs, done 2026-12-24.

Carried from the earlier plan unless a date says otherwise; not re-verified.

- **Packaging:** look at `package/icon.png`; open `f_demo_advect` to confirm the moved preset restores.
- **Decisions:** `f_vf_fluid` contract-bench frame size (640 against 512: change the expectation or the module); which `f_separate` mode to default to; the `ANTHROPIC_API_KEY` export in `~/.zshrc`.
- **`f_blend` (moved to stable 2026-12-10, on Matt's go):** a look at the patcher panel and helpfile in Max (Part 2b), and another image-editor comparison of Pin Light, Hard Mix, Vivid Light, Darker/Lighter Color (`.specify/stable/f_blend/tasks.md` T050, row `G-blend`).
- **Cross-synthesis:** the question table in `.specify/cross_synthesis/overview.md`, plus a go and an image pair for S1.
- **Audio, in Max (nothing heard):** `f_a_ripple` T013, `f_a_purr` T047, `f_a_decorrelate` T016 and T024, menu T076.
- **Looks:** `f_vf_fieldmap` on a wide frame after the 2026-12-22 stretch fix (11 or more demos use it); the 8 pool panels; `f_vf_ch` and `f_wc` helpfile embeds (10 px short); `f_separate` T055; the `f_vf_stamp` helpfile; the `f_sandpile` start mean of 2.3 (spec D6); the `f_modules` dropdowns and Audio entries (`.specify/f_modules_menu/tasks.md` T037, T076, T082); the edit-view layout of the 10 modules regenerated 2026-09-24 (`build/layout.py`); the `f_caustic` helpfile and demo cost.
- **Open on stable modules:** `f_vf_resonate` T061 (unexplained radius ramp), `f_lfo` T053 (ms cost, left open on purpose), `f_wave_field` T041 (`f_cymascope` front end, not started).
- **agent-skills repo** (checked 2026-12-13): nothing unpushed; four zip files in `packages/f-library/skills/` deleted or modified, uncommitted.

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
