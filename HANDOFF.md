## START HERE (2026-12-22, three planned modules wait for Matt's look; f_meander has a plan and tasks; cracks needs a spec)

**Read order for a new session:** CLAUDE.md, this block, `.specify/plan.md`, `.specify/gates.md`. README.md is NOT required. Older entries are in `HANDOFF_ARCHIVE.md`: grep it, do not read it whole.

### In progress (open items only; finished work is in each `tasks.md`, the full earlier block is in the archive)

**Claude's, waiting on a go**

- **`f_meander`** (a line that grows in a picture's light and never crosses itself): spec, plan and tasks written (`.specify/f_meander/`; the plan's decisions are Claude's, not reviewed); works in a scratch patch, not built as a module. Drift (D2) and inside mask (D3) tested offline 2026-12-22, both workable (spec, "Offline tests"). **Next:** Phase 0 (T001 to T003), one probe patch for Matt to run: the mask's additive blending, and why some stretches took about 6 ms per step. Code to build from: `.specify/f_meander/spike/` (its README says what each file is).
- **Cracks** (a drying film that cracks and heals; no module name yet): the scratch patch holds 60 fps and Matt's look passed (2026-12-22, live). Code: `.specify/cracks/spike/`; notes: `ideas/cracks_craquelure.md`. **Next:** a spec, with name, healing by band or picture, the line cap, and whether it shares line drawing with `f_meander`. Foam is on hold (gate `P-foam`).
- **`f_branch`** (branches that reach for light and let go): spec 2026-12-22, `.specify/f_branch/spec.md`, D1 to D6 decided by Matt; nothing built. Offline clips: "Feels expressive", "all these effects are great" (Matt). Growth script fast in Node, not run in Max. **Next:** a plan, starting with two probes in Max: branch thickness and real speed.
- **Firefly clocks** (`ideas/firefly_clocks.md`): offline test 2026-12-22; the edge between random and locked is wide in a ring, a cliff when everyone is connected. "yes it's useful" (Matt, clip). Related to `f_wc` (Matt; see the note); with its wiring, near pull and far push, groups hold and never lock. No spec. **Next:** Matt listens to `firefly_nearfar.mp4`.
- **`f_lc_panel`, `f_epaper`, `f_frost`** (2026-12-22): draft specs, plans and tasks in `.specify/`; nothing built, and every decision is Claude's proposal. Each opens with a look: `f_lc_panel` T001 to T003, `f_epaper` T001 to T005, `f_frost` T001 and T002. Real footage has been run through all three (clips in `scratch/experiments/look/`, local; results in each `tasks.md`): frost and e-paper hold up, liquid crystal tangles on detailed footage and wants a Smooth control. Two follow-up mirrors: frost can grow on a turned grid, but costs 1.7 to 1.9 times the cells and still looks engraved; e-paper needs wider picture reads (6 px) for coarse video noise. Matt, 2026-12-22: mirror work only this session, nothing built; frost's appeal is expressive, performable growth, not accurate frost (`f_frost/spec.md`, Aim and Playing it). On the offline clip at Slowness 0.2 s, Melt 0.12 he said "Feels connected"; T002's other questions are open. **Next:** Matt's look at the clips and his answers. Frost stills: `scratch/experiments/picture_materials/frost_plan/` (local).
- **`f_rt` Finger mode** (Saffman-Taylor; picture's dark areas as sources, Cut, Invert), render-size density grid, Weight Invert, Bend: built, codebox bench 14/14, Matt's live look passes (2026-12-21). Docs and helpfile updated and looked at, preflight 9 ok 0 RED. **Open:** 1080p cost with only the bench patch open (T045). Looks pass for now (Matt, 2026-12-21, T034).
- **`f_talbot`: parked** (Matt, 2026-12-21; `gates.md` P-talbot; `.specify/paused/f_talbot/`). Its source, patcher and test changes are committed as a checkpoint (`2809acb5`); tests and benches not rerun.
- **`f_util_profile`, suspected (2026-12-21, from reading code, not run):** `profile_rows.js`, `profile_cols.js` and `profile_compute.js` weight planes 0, 1, 2 as R, G, B, but a matrix read back from a texture is A, R, G, B, so its luminance would be off. Check on a pure red, green and blue frame before changing it.
- **mattfisher.io action fails on every recent push:** "Pre-Build Cache Setup" runs `npm run generate-og-cache`, which `package.json` does not have (Claude, failed-run log, 2026-12-22). The site still updates. Either drop the step or restore the script; not started.
- **Doc gaps:** `f_a_purr` has no helpfile; preflight flags `f_modules` (stub doc) and `f_search` (no doc), per a child session, not rerun.
- **`f_rivalry`:** the revised Frequency chain bench is not rerun; T009 (panel layout, Luminance, Mix, global shift, flicker) was recorded as open, not verified against a tasks box. `stable/f_gradmix/tasks.md` still has unticked T002, T008, T008b, T010, some apparently done under `f_rivalry` (inferred): reconcile.

**Matt's (decision, look or listen)**

- **`f_modules` split (2026-12-22):** Patterns is now Solvers, Cells and Patterns; Jam and Particles are in Discrete Items (now above ∇ Fields); the fluid, lbm and ch solvers are in Solvers. Built offline; look owed (`.specify/f_modules_menu/tasks.md` T082).
- **Two recipes to try in Max** when he likes: shaped regions on `f_gs`, steady drive on `f_wc` (`ideas/homeostat.md`, "Closed").
- **Guides:** his read. Not tried: install on a clean machine, the tutorial's bench step, a full APM install from GitHub.
- **`f_blend`:** panel and helpfile look, image-editor comparison (T050, `G-blend`).
- **Preflight:** T033, T040, T041.
- **Chain recipes:** compare lens preview 3, judge whether the caustic is worth pursuing.
- **Territory map:** its 12 questions; which gap ideas to try; reconcile the two axis-placement files; the first class chain.
- **Credits and licensing** (`packaging/T025`): `f_wc` long-term route, the orange five, wording of `package/credits.md`.
- **Audio modules:** built, nothing heard.
- **`f_bitfield`:** `i` / `j` variables and a sibling with memory, proposed, not decided.
- **UI:** name ridden controls that should be number boxes; J2 sheets (T011).

**Parked or undecided** (see `gates.md` where it has a row): `f_rivalry` Hybrid (`spec_hybrid.md`), per Matt use `f_blend` Color; `f_paper` spec (which effects and height source unanswered); notebook chains and audio or control cells; cross-synthesis vocoder; `f_pendulum_lfo` Phase 5 (twin outlets).

**Known failures, not mine (per earlier records, not rerun):** `test_build_multistage` ("enc follows the render size", `f_vf_fluid`; waits on Matt's 640 / 512 call); contract bench 0/2 on `f_a_decorrelate` and `f_a_purr`; `f_util_vary_row` unrouted tokens (Matt: leave). Fixed 2026-12-15 (Claude, offline): `test_layout` (pix stack now starts below extra attrui rows), `test_drift` (`f_search` is out of scope in the drift baseline), `test_benchdeps` (benches registered; ties in bench `ORDER` allowed). An old `git stash` (WIP on `e2ca2a4`) stays; Matt said keep it.

**Findings to keep (jit.gl.pix):** a Param named `shape` never received its value; `vec(vec3, scalar)` does not build a vec4 (take components); per-component `switch` / `zap` calls tipped the GL3 capture budget where plain arithmetic did not; a live Int parameter spans 256 values; the contract bench leaves controls at 37% of range before its bypass click; a Max launched before a package file existed cannot find it. Matt, 2026-11-14: `f_vf_erode` has a significant learning curve (a candidate for its helpfile or a recipe).

**Process:** discuss design before code; one phase per turn. **Benches (Matt, 2026-11-10):** run one after a NEW codebox step, then plan benches once per major feature evolution (ask once, fold the commit into that ask); no bench for dial, panel, docs or helpfile changes; offline tier-1, contract and drift tests are free to run as you go. The plain Bash tool runs on the Mac. numpy scripts: `uv run --no-project --with numpy python3 script.py` (system `python3` and `build/py.sh` have no numpy); the benches go through `tests/bench.sh -q <file>`; if it says the bench is not reachable, `uv run --no-project --with numpy python3 tests/lib/benchclient.py health` reopens a wedged one. **The contract bench is scoped by default (2026-11-25, Matt):** `tests/bench.sh -q tests/contracts/bench_modules.py` runs only the modules with uncommitted changes (nothing if none); `BENCH_MODULES=f_a,f_b` names modules, `--all-modules` runs every one; a no-file or `--all` run still covers all. (`BENCH_MODULES` used to be cleared by `bench.sh`; it is honored now.) `sed -i` needs an extension on this Mac, so edit with Python. `test_gates.py` is run with Matt's go before the last commit of a session. Do not mention or follow up on demo `.maxpat` files Matt edits (Matt, 2026-11-01); keep them out of commits. `scratch/` is gitignored (local). Helpfiles: the `f-helpfile` skill, model on `package/help/f_vf_stamp.maxhelp`. Hand-authored `.maxpat` JSON is fine only for bpatcher-composition scratch patches (`skills/vsynth-bpatcher`).

**End of session:** update this block (its **In progress** line first: every unfinished workstream, module or not, with where it stopped and the next step) and the `.specify/gates.md` rows you touched. Keep the new entry under about 15 lines; narrative goes in the commit message.

## 2026-12-22 (evening): three specs, offline mirror round 3

- Matt: "write the spec for all three, but i also want to do more mirrors". Read as the three clips: liquid crystal, e-paper, frost. Specs are drafts; every decision in them is Claude's proposal.
- Scripts: `ideas/picture_materials_followup.py`, `ideas/spectral_spike.py`, `ideas/moving_dots_spike.py`. All offline by Claude; no Max, no bench.
- **For the specs:** the ghost in `f_lc_panel` is one dial; no chain of ours matches `f_epaper`; `f_frost` survives busy motion once the picture is slowed, and its ferns stay open with self-fill off.
- **Moving dots:** relaxed points follow a picture if some may jump; rain settles by itself; point morph pairs well enough; the one-line picture flickers on moving pictures; defect tracking works but gives too many events.
- **Spectral:** propagate and speckle work; freeze is mostly an `f_phasemag` recipe; the frequency shifter looks much like a ring modulator (lean: park).
- Nothing pushed.
- **Plans (same evening, three subagents, checked by Claude):** citations spot-checked, main offline runs repeated with the same numbers. They corrected the specs: longer ghosts for `f_lc_panel`, weaker ones for `f_epaper`, and Fill, not Vapor, makes plates in `f_frost`. Cost at 1080p, inferred: about 4.4, 0.5 to 1, and 4 to 4.6 ms.
