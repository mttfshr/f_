## START HERE (2026-12-20, f_rt codeboxes benched; next: Matt's looks on f_rt)

**Read order for a new session:** CLAUDE.md, this block, `.specify/plan.md`, `.specify/gates.md`. README.md is NOT required. Older entries are in `HANDOFF_ARCHIVE.md`: grep it, do not read it whole.

### In progress (open items only; finished work is in each `tasks.md`, the full earlier block is in the archive)

**Claude's, waiting on a go**

- **`f_rt`** (Rayleigh-Taylor fingers): Phases 0 and 1 done 2026-12-20 (mirror 17/17; codeboxes in `src/f_rt/`, codebox bench 10/10 live, at most 3.67 ms at 1080p; T001 to T014). Plan decisions not reviewed by Matt. Module built and benched (T015 to T019: contract bench 2/2, codebox bench 10/10 rerun, 3.79 ms at 1080p). Shape Image with whole-frame Pour and Thresh added the same day (T019a, T019b); both benches rerun and passing. **Next:** Matt's looks (T020 to T023).
- **`f_talbot`:** built; Matt's looks passed 2026-12-20 (T015 to T017); a depth-map input with Depth and Tilt added the same day. **Paused by Matt 2026-12-20:** the depth and Tilt effect did not give him parallax (T017c); he is thinking and researching. Uncommitted. **When he returns:** keep or remove Depth and Tilt, then rerun the codebox and contract benches (stale since the Soften change), then close-out T018 to T023 in a separate session. Not yet in the menu, README or demo table.
- **`f_splitscreen`:** built, Matt's looks passed 2026-12-20. **Next:** T010 (text review, preflight, gates and plan, promote on Matt's go; spec FR requirements are stale).
- **Doc gaps:** `f_a_purr` has no helpfile; preflight flags `f_modules` (stub doc) and `f_search` (no doc), per a child session, not rerun.
- **`f_rivalry`:** the revised Frequency chain bench is not rerun; T009 (panel layout, Luminance, Mix, global shift, flicker) was recorded as open, not verified against a tasks box. `stable/f_gradmix/tasks.md` still has unticked T002, T008, T008b, T010, some apparently done under `f_rivalry` (inferred): reconcile.

**Matt's (decision, look or listen)**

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

## 2026-12-20: f_rt Phase 0

- Mirror and 17 tests (T001 to T008), all offline by Claude; nothing run in Max. Full-grid 3000-frame pour checked in a scratch script.
- Corner for Matt's look: Ripples 24 with Viscosity 1 nearly stalls (T022).
- Phase 1 (T009 to T014): codeboxes, then the codebox bench 10/10 live; cost at most 3.67 ms (6 of 10 passes are upper bounds).
- Phase 2 (T015 to T018): module built, offline tests pass except the launcher and ref page ones (no README Patches row yet: `f_rt` and `f_talbot`). T019 passed the same day.
- T019a: Image shape with carried colors and live Pour; mirror 21/21; benched 11/11 and 2/2, 3.75 ms at 1080p; not seen.
