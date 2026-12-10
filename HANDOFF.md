## START HERE (2026-12-09, f_engrave closed out)

**Read order for a new session:** CLAUDE.md, this block, `.specify/plan.md`, `.specify/gates.md`. README.md is NOT required. Older entries are in `HANDOFF_ARCHIVE.md`: grep it, do not read it whole.

### In progress (one line each: where it stopped, next step)

- **Notebook mirrors:** every image module has one (T023 to T030); all `seen`. Audio and control cells would need a new cell type (undecided).
- **`f_engrave`:** closed out 2026-12-09, no open work; menu entry placed under ∇ Effects by Matt 2026-12-09, helpfile look passed (Matt, 2026-12-09). Built, seen live by Matt (lattice, stacked tone ranges, Angle Spread, regrouped panel), pushed (ef379e2). Mirror 20/20, contract bench 2/2, codebox bench 12/12 on the GPU (`tests/logs/20261209-101150-bench.log`), cost recorded in its tasks.md. Not done: the fresh-context text review (preflight 2a) and Matt's helpfile look (2b).
- **Notebook chains** (`ideas/notebook_chains.md`): nothing decided; Matt picks a route, if any.
- **Preflight:** T021 waits for Matt's go.
- **UI roles spike:** J2 sheets (T011) are Matt's.
- **Cross-synthesis:** S1 run 2026-12-09 on synthetic then a real pair (NASA portrait, gravel; `overview.md` "S1 results" and addendum; script `tests/modules/cross_synthesis/spike/s1_cross_synthesis.py`). Phase/magnitude works on real material, vocoder weaker. **`f_convolve` (Matt: "yes, build it", 2026-12-09): Phase 0 done, 12/12; Phase 1 T030 to T032 done offline (codeboxes, `definition.py`, patcher built, drift ok, menu, README, `bench_convolve.py` written and UNRUN); T033 done 2026-12-09: bench 9/9, contract bench 2/2; a no-IR delta bug fixed; a 256-wide source/IR gets a [1 6 1]/8 blur from the sub-texel taps (factors 2, 4, 8 exact), documented; T034 cost: within the 60 fps cap, not resolved. Demo `f_demo_convolve.maxpat` opened by Matt and works. **Parked by Matt 2026-12-09 as 'done for now, not stable' (gate `P-convolve`); nothing to do until its tripwire.** **`f_phasemag` Phase 0 mirror and tests done 2026-12-09 (11/11, `.specify/f_phasemag/tasks.md`); its gates and Matt's look at the S1 pictures are open; Phase 1 also waits on `f_convolve`'s DFT template.** **`f_midside` is shelved (Matt, 2026-12-09; row `P-midside`):** Phase 0 mirror and tests done, 11/11; the overlap check found Vsynth's 8-bit blends can compose it. Nothing to do until the tripwire. Cross-synthesis next candidates: phasemag (works on a real pair) or the vocoder (weaker on the real pair), each needing Matt's go. Matt's look at `scratch/cross_synthesis_s1/` is owed.
- **`f_paper` spec:** paused by Matt 2026-12-09 before any file was written. One answer given: core role = plate compositor plus surface (up to three plate inlets summed additively, then surface effects). Unanswered: which effects (tooth, relief, show-through, plate wipe) and the height source. Resume with the clarify questions; context in `ideas/f_print_styles.md` Stage 5 and the `f_separate` spec (additive light, black background).
- **Audio modules:** built, nothing heard; Max checks are Matt's.

Closed work is recorded in each module's `tasks.md`; decisions and candidates are in `plan.md` and `gates.md`.

**Known failures, not mine (per earlier records, not rerun):** `tests/build/test_layout.py` (`f_vf_erode` overlap pair); `test_build_multistage` ("enc follows the render size", `f_vf_fluid`); `test_benchdeps` (two unregistered benches); contract bench 0/2 on `f_a_decorrelate` and `f_a_purr`; `f_util_vary_row` unrouted tokens (Matt: leave). An old `git stash` (WIP on `e2ca2a4`) stays; Matt said keep it.

**Findings to keep (jit.gl.pix):** a Param named `shape` never received its value; `vec(vec3, scalar)` does not build a vec4 (take components); per-component `switch` / `zap` calls tipped the GL3 capture budget where plain arithmetic did not; a live Int parameter spans 256 values; the contract bench leaves controls at 37% of range before its bypass click; a Max launched before a package file existed cannot find it. Matt, 2026-11-14: `f_vf_erode` has a significant learning curve (a candidate for its helpfile or a recipe).

**Process:** discuss design before code; one phase per turn. **Benches (Matt, 2026-11-10):** run one after a NEW codebox step, then plan benches once per major feature evolution (ask once, fold the commit into that ask); no bench for dial, panel, docs or helpfile changes; offline tier-1, contract and drift tests are free to run as you go. The plain Bash tool runs on the Mac. numpy scripts: `uv run --no-project --with numpy python3 script.py` (system `python3` and `build/py.sh` have no numpy); the benches go through `tests/bench.sh -q <file>`; if it says the bench is not reachable, `uv run --no-project --with numpy python3 tests/lib/benchclient.py health` reopens a wedged one. **The contract bench is scoped by default (2026-11-25, Matt):** `tests/bench.sh -q tests/contracts/bench_modules.py` runs only the modules with uncommitted changes (nothing if none); `BENCH_MODULES=f_a,f_b` names modules, `--all-modules` runs every one; a no-file or `--all` run still covers all. (`BENCH_MODULES` used to be cleared by `bench.sh`; it is honored now.) `sed -i` needs an extension on this Mac, so edit with Python. `test_gates.py` is run with Matt's go before the last commit of a session. Do not mention or follow up on demo `.maxpat` files Matt edits (Matt, 2026-11-01); keep them out of commits. `scratch/` is gitignored (local). Helpfiles: the `f-helpfile` skill, model on `package/help/f_vf_stamp.maxhelp`. Hand-authored `.maxpat` JSON is fine only for bpatcher-composition scratch patches (`skills/vsynth-bpatcher`).

**End of session:** update this block (its **In progress** line first: every unfinished workstream, module or not, with where it stopped and the next step) and the `.specify/gates.md` rows you touched. Keep the new entry under about 15 lines; narrative goes in the commit message.

## 2026-12-09: f_engrave closed out

- **Done:** tone range (Tone Lo, Tone Hi, Falloff; fixed the undefined `level` that made From/To draw only the darkest area), Angle Spread, panel regrouped into four captioned rows (190 x 238), `G-engrave-styles` closed, contract bench entry, codebox bench `bench_engrave.py` 12/12 (T044), pushed to origin/main.
- **Preflight:** `build/preflight.py f_engrave` 8 ok, 1 RED (menu registration), exempted under `G-menu` in `tests/build/preflight_exemptions.json`.
- **Not verified:** `tests/build/test_gates.py` not run (needs Matt's go); `G-print-prelim` still cites f_engrave T003, T004, T006, written for the old flow-field design (unticked, probably moot after the rebuild; Matt's call). Stacked-module cost not measured, by Matt's choice.
- **Next:** menu entry when `G-menu` lands; 2a review and 2b helpfile look if wanted.

## 2026-12-07 (later): planning docs reconciled

- **Done:** `plan.md` rewritten, START HERE shortened, gates `G-cores-next` and `P-cores-particles` removed (answered), stale rows and demo notes fixed.
- **Not verified:** items carried over under "Owed to Matt" and "Known failures"; per-module tasks files were counted, not audited.
