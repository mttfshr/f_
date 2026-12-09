## START HERE (2026-12-07, planning docs brought current)

**Read order for a new session:** CLAUDE.md, this block, `.specify/plan.md`, `.specify/gates.md`. README.md is NOT required. Older entries are in `HANDOFF_ARCHIVE.md`: grep it, do not read it whole.

### In progress (one line each: where it stopped, next step)

- **Notebook mirrors:** every image module has one (T023 to T030); all `seen`. Audio and control cells would need a new cell type (undecided).
- **`f_engrave`** (`.specify/f_engrave/tasks.md`, Record): rebuilt as area-defined engraving (spec Revision 2), now with a vecfield inlet, up to 8 areas, Length to 3, tone-following Spacing; mirror 14/14, built offline, loads and looks good live (Matt, 2026-12-09); Order, Drift, phase outlets and Lattice built after that and not yet seen live; per-area styles scoped and held (`G-engrave-styles`, waits on his Lattice look); next T044 (bench, with his go), reference doc, helpfile, menu.
- **Notebook chains** (`ideas/notebook_chains.md`): nothing decided; Matt picks a route, if any.
- **Preflight:** T021 waits for Matt's go.
- **UI roles spike:** J2 sheets (T011) are Matt's.
- **Cross-synthesis:** waiting on Matt's answers and an image pair.
- **Audio modules:** built, nothing heard; Max checks are Matt's.

Closed work is recorded in each module's `tasks.md`; decisions and candidates are in `plan.md` and `gates.md`.

**Known failures, not mine (per earlier records, not rerun):** `tests/build/test_layout.py` (`f_vf_erode` overlap pair); `test_build_multistage` ("enc follows the render size", `f_vf_fluid`); `test_benchdeps` (two unregistered benches); contract bench 0/2 on `f_a_decorrelate` and `f_a_purr`; `f_util_vary_row` unrouted tokens (Matt: leave). An old `git stash` (WIP on `e2ca2a4`) stays; Matt said keep it.

**Findings to keep (jit.gl.pix):** a Param named `shape` never received its value; `vec(vec3, scalar)` does not build a vec4 (take components); per-component `switch` / `zap` calls tipped the GL3 capture budget where plain arithmetic did not; a live Int parameter spans 256 values; the contract bench leaves controls at 37% of range before its bypass click; a Max launched before a package file existed cannot find it. Matt, 2026-11-14: `f_vf_erode` has a significant learning curve (a candidate for its helpfile or a recipe).

**Process:** discuss design before code; one phase per turn. **Benches (Matt, 2026-11-10):** run one after a NEW codebox step, then plan benches once per major feature evolution (ask once, fold the commit into that ask); no bench for dial, panel, docs or helpfile changes; offline tier-1, contract and drift tests are free to run as you go. The plain Bash tool runs on the Mac. numpy scripts: `uv run --no-project --with numpy python3 script.py` (system `python3` and `build/py.sh` have no numpy); the benches go through `tests/bench.sh -q <file>`; if it says the bench is not reachable, `uv run --no-project --with numpy python3 tests/lib/benchclient.py health` reopens a wedged one. **The contract bench is scoped by default (2026-11-25, Matt):** `tests/bench.sh -q tests/contracts/bench_modules.py` runs only the modules with uncommitted changes (nothing if none); `BENCH_MODULES=f_a,f_b` names modules, `--all-modules` runs every one; a no-file or `--all` run still covers all. (`BENCH_MODULES` used to be cleared by `bench.sh`; it is honored now.) `sed -i` needs an extension on this Mac, so edit with Python. `test_gates.py` is run with Matt's go before the last commit of a session. Do not mention or follow up on demo `.maxpat` files Matt edits (Matt, 2026-11-01); keep them out of commits. `scratch/` is gitignored (local). Helpfiles: the `f-helpfile` skill, model on `package/help/f_vf_stamp.maxhelp`. Hand-authored `.maxpat` JSON is fine only for bpatcher-composition scratch patches (`skills/vsynth-bpatcher`).

**End of session:** update this block (its **In progress** line first: every unfinished workstream, module or not, with where it stopped and the next step) and the `.specify/gates.md` rows you touched. Keep the new entry under about 15 lines; narrative goes in the commit message.

## 2026-12-07 (later): planning docs reconciled

- **Done:** `plan.md` rewritten, START HERE shortened, gates `G-cores-next` and `P-cores-particles` removed (answered), stale rows and demo notes fixed.
- **Not verified:** items carried over under "Owed to Matt" and "Known failures"; per-module tasks files were counted, not audited.
