# f_ — Focus

_Rewritten 2026-12-07 (Claude, offline docs review against tasks files, gates and git; nothing run in Max)._ Orientation only: what is Active, what is Next, what is owed to Matt. Blocked and parked things are in `.specify/gates.md`. Per-module detail is in `.specify/<module>/tasks.md` and `docs/f-reference/`. Session state is in `HANDOFF.md`. The previous version, with its finished items, is `git show 2158d60:.specify/plan.md`.

## Active

1. **Notebook mirrors** (`.specify/web_notebook/tasks.md`): every image module has one; all `seen` (T023 to T030). Chains and browser routes are undecided (`ideas/notebook_chains.md`, `P-web-shim`).
2. **Preflight** (`.specify/preflight/`): Phases 0 and 1 and T020 done; T021 onward waits for Matt's go.
3. **UI roles spike** (`.specify/ui_primary_params/`, `G-ui-density`): T011 (J2 sheets) and the J1 vs J2 half of T014 are open.
4. **`f_modules` menu redesign** (Matt's; `G-menu`).
5. **Cross-synthesis specs** (`G-cross-synth`): `f_convolve` built and parked as not stable (`P-convolve`); `f_phasemag` Phase 0 done, Phase 1 specified 2026-12-10, asks answered, T031 mirror done (global and Hann, mixer-shaped; patcher built offline, Phase 1 built (T030 to T041): bench 9/9, contract 2/2, cost within budget but unresolved; panel not yet looked at; next Matt's live looks T050 and T051); `f_midside` shelved; the rest drafts.

6. **`f_blend`** (`.specify/f_blend/`, `G-blend`): spec, plan and tasks written 2026-12-10 (offline, nothing run); Matt accepted the proposals and Phase 0 (NumPy mirror, 11/11) is done; Phase 1 built offline 2026-12-10 (patcher, menu, README, bench written, unrun); revised 2026-12-10 to 18 modes with In 1 / In 2 level dials (Matt), rebuilt and benched (5/5, contract 2/2, cost under one frame, unresolved); doc, helpfile (unopened) and preflight Part 1 done; cost and his looks remain.

## Next (Claude's lean; Matt decides)

1. **Packaging** (`G-packaging`): the biggest strategic gap; no tag, icon or install test.
2. **Print-styles:** `f_engrave` closed out 2026-12-09 (menu: ∇ Effects; its T003, T004 and T006 still cited by `G-print-prelim`, likely moot); `f_paper` needs a spec (started and paused 2026-12-09; core role chosen, see `HANDOFF.md`).
3. **`f_vf_erode` Live-style panel** (`G-m4l`): `.specify/stable/f_vf_erode/tasks.md` T100 to T107, needs Matt's go and the T100 choices.
4. **`f_masonry` tagged textures** (`G-masonry`; later).
5. **UI design conversation** toward a design skill (`ideas/ui_design_concepts.md`).

## Owed to Matt

Carried from the earlier plan unless a date says otherwise; not re-verified.

- **Decisions:** `f_vf_fluid` contract-bench frame size (640 against 512: change the expectation or the module); which `f_separate` mode to default to; the `ANTHROPIC_API_KEY` export in `~/.zshrc`.
- **`f_blend` (2026-12-10):** a look at the patcher panel, a go for the cost run (T034), and a Photoshop / Affinity comparison of Pin Light, Hard Mix, Vivid Light, Darker/Lighter Color (`.specify/f_blend/tasks.md` T050).
- **Cross-synthesis:** the question table in `.specify/cross_synthesis/overview.md`, plus a go and an image pair for S1.
- **Audio, in Max (nothing heard):** `f_a_ripple` T013, `f_a_purr` T047, `f_a_decorrelate` T016 and T024, menu T076.
- **Looks:** the 8 pool panels; `f_vf_ch` and `f_wc` helpfile embeds (10 px short); `f_separate` T055; the `f_vf_stamp` helpfile; the `f_modules` dropdowns; the `f_caustic` helpfile and demo cost.
- **Open on stable modules:** `f_vf_resonate` T061 (unexplained radius ramp), `f_lfo` T053 (ms cost, left open on purpose), `f_wave_field` T041 (`f_cymascope` front end, not started).
- **agent-skills repo** (checked 2026-12-07): 11 commits unpushed; four zip files in `packages/f-library/skills/` deleted or modified, uncommitted.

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
