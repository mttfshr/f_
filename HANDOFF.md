## START HERE (2026-12-21, homeostat tested and closed)

**Read order for a new session:** CLAUDE.md, this block, `.specify/plan.md`, `.specify/gates.md`. README.md is NOT required. Older entries are in `HANDOFF_ARCHIVE.md`: grep it, do not read it whole.

### In progress (open items only; finished work is in each `tasks.md`, the full earlier block is in the archive)

**Claude's, waiting on a go**

- **Ideas beyond `jit.gl.pix`:** 22 captured, nothing built (`ideas/beyond_pix.md`). **Later:** the physics spike in `ideas/jammed_grains.md`; plan it with Matt first. Its first question is how many discs hold 60 fps, and it should build the point and line renderer that ideas 1 to 11 mostly share.
- **`f_rt` Finger mode** (Saffman-Taylor; picture's dark areas as sources, Cut, Invert), render-size density grid, Weight Invert, Bend: built, codebox bench 14/14, Matt's live look passes (2026-12-21). Docs and helpfile updated and looked at, preflight 9 ok 0 RED. **Open:** 1080p cost with only the bench patch open (T045). Looks pass for now (Matt, 2026-12-21, T034).
- **`f_talbot`: parked** (Matt, 2026-12-21; `gates.md` P-talbot; `.specify/paused/f_talbot/`). Its source, patcher and test changes are committed as a checkpoint (`2809acb5`); tests and benches not rerun.
- **`f_splitscreen`:** close-out (T010) nearly done 2026-12-21: spec rewritten to the shipped module, doc and hints corrected, preflight 10 ok, 0 RED. **Next, on Matt's go:** the fresh-context text review (preflight 2a), then move to `stable/` (paths to update: three `docs/guides/` files, the reference doc, the definition, the mirror, test and bench docstrings).
- **Doc gaps:** `f_a_purr` has no helpfile; preflight flags `f_modules` (stub doc) and `f_search` (no doc), per a child session, not rerun.
- **`f_rivalry`:** the revised Frequency chain bench is not rerun; T009 (panel layout, Luminance, Mix, global shift, flicker) was recorded as open, not verified against a tasks box. `stable/f_gradmix/tasks.md` still has unticked T002, T008, T008b, T010, some apparently done under `f_rivalry` (inferred): reconcile.

**Matt's (decision, look or listen)**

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

## 2026-12-21: homeostat tested offline and closed

- Matt picked it over the physics spike. Tested offline only: a whole-frame controller on `f_cgl` and `f_gs`, against made-up video (his image: a sailboat autopilot), then a memory per area on `f_gs`, `f_fn` and `f_wc`.
- No look needed it, so Matt closed it. Spec is in `.specify/superseded/f_util_homeostat/`; `G-homeostat` is removed.
- Kept: recipes for `f_gs` and `f_wc` in `ideas/homeostat.md`, none tried in Max. Plain stripes on the `f_gs` map inlet give ribbed maze with gliders between.
- Scripts: `ideas/homeostat_spike.py`, `homeostat_gs_spike.py`, `homeostat_others_spike.py`; their solver steps match the tier-1 mirrors.
- **Next:** Matt's pick. The remaining lean from `ideas/beyond_pix.md` is the physics spike, `ideas/jammed_grains.md`; plan it with him first.
