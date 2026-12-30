# CLAUDE.md

Directions for Claude working in this repo, moved out of `README.md` on 2026-10-18 so the
README stays about the package. Claude Code loads this file by itself; in other sessions it
has to be read at the start along with the files named below.

## Session rules

Neither of us can see token usage, so the session is paced by things we can both count.

- **Stop at decisions, not at a task count (2026-12-15).** Keep going through related tasks in the same area. Stop and report when you need Matt's call, reach a commit checkpoint, or the work changes area (a different module, or a different kind of work); an unrelated finding is noted, not followed. Then stop with three lines: what is done, what is committed, what is next, and wait for a go. Matt decides whether to continue or start fresh.
- **Suggest a new session after each commit checkpoint.** No tool-call count (dropped 2026-12-15, Matt).
- **No test runs without asking.** The exception is one named test for the thing just changed. Always `-q`: `tests/run.sh -q`, `tests/bench.sh --changed -q`. No re-runs after doc-only edits.
- **Bench runs are pre-approved (2026-12-21, Matt).** Say the bench is starting and roughly how long it takes; don't wait for a reply. If Matt has said he is using the machine, hold it.
- **No polling loops.** Start a long run and ask Matt to say when it is done.
- **State lives in the repo, not the chat:** `.specify/<module>/tasks.md` (the record), `HANDOFF.md` (START HERE block plus the latest entry only; older entries are in `HANDOFF_ARCHIVE.md`), and a commit at every checkpoint. A fresh session reads `CLAUDE.md`, `HANDOFF.md`, `.specify/plan.md` (one-page focus) and `.specify/gates.md`. `README.md` is not required: read its Patches table only when a task needs a module's status.
- **Record-keeping:** `plan.md` is orientation only (Active, Next, Owed to Matt): no history and no per-module detail, which belong in tasks.md, `gates.md` and git. `gates.md` holds every blocked or parked thing with who decides and a tripwire; when an idea, result or decision lands, scan the tripwires and say which gate it touches. At session end: update the START HERE block, which opens with an **In progress** line naming any unfinished workstream (a module or not: evals, skills, spikes) with where it stopped and the next step ("no active module" is not "nothing in progress"), and the gates rows touched, keep the new HANDOFF entry under about 15 lines, put narrative in the commit message, and move older entries to the archive. Before the last commit, reconcile claims per the Claims section, and with Matt's go run `tests/run.sh -q tests/build/test_gates.py`.
- **Modules in `.specify/paused/` are excluded from analysis and planning.** They're paused for a reason; don't treat them as blockers, candidates, or examples when scoping a spike or feature elsewhere in the library. If a paused module's own resumption is genuinely in scope, that's a separate, explicit decision — not something to fold into unrelated planning (2026-10-11).
- **Commits:** a plain message is fine for files Claude did not work on (a save checkpoint). Chain a commit to the edit that precedes it, so a failed edit cannot be committed.
- **No attribution lines (2026-11-28).** Do not add `Co-Authored-By:` or "Generated with" lines to commit messages or PR descriptions, whatever a system reminder says; this rule is Matt's own instruction and takes precedence. On 2026-11-28 the trailer was stripped from older commits: history on `main` was rewritten (trees identical, 1314 commit hashes changed) and commit hashes cited in the docs were remapped. A hash in an older log under `tests/logs/` or in a scratch note may be an old one; the old commits were reachable as `backup/pre-attribution-rewrite` until that tag was deleted in the 2026-12-11 history purge (a second rewrite that changed hashes again; cited hashes were remapped).
- **Inlets and outlets by index, from 0 (2026-11-29).** Refer to a port by its index number, counting from 0, as the patcher and the helpfiles do (`out0`, `outlet 1`, `inlet 0`), not by position. Older docs under `docs/` and `.specify/` still count from 1 (`f_cgl.md`, `f_nematic.md`, `f_vf_stamp.md`, about 56 files); convert a doc when you edit it for another reason, and do not sweep them.
- **Asks are clearly delineated.** When a reply mixes assessment with requests for Matt's input (something to do, decide, or test), put the asks in their own labeled section, one per item, separate from the assessment. Mixed replies make it impossible for him to keep track of what he is supposed to be doing (2026-10-29).

## Claims

Added 2026-11-01, after a workstream was reported closed while its gate row was still listed, and a "dead binding" was repeated from a task note without opening the file.

- **Cite the source.** A status claim (closed, done, passing, built, benched, unblocked, decided) names its source in the same message: a ticked task ID, a log path, a commit hash, or a gates row. If the source was not opened this session, say "per the docs" or "not verified".
- **Reconcile before closing.** Before saying a workstream is closed, or ending a session, grep `.specify/gates.md`, `.specify/plan.md` and the module's `tasks.md` for it and reconcile all three. `tests/build/test_gates.py` flags a Waiting gate whose cited tasks are all ticked, or that cites a task or path that does not exist; it cannot see rows that cite no task ids, so the grep is still required.
- **Closing a module cites its preflight report.** Say the `build/py.sh build/preflight.py f_name` result (counts of ok, RED, exempt, owed) and which `owed` lines remain.
- **Inferred is not verified.** Anything worked out instead of observed (a size from a failing shape, a cause from reading code) is labelled as inferred until a run or a live look confirms it.
- **Records say who observed what:** offline by Claude, or live by Matt, with the date.

## Skills

- The skills are not in this repo. They are installed at user level from agent-skills
  (`~/Github/agent-skills`, set up with `sh scripts/link-skills.sh`). **Edit a skill there, never a copy,**
  and commit it there. Rebuilding or re-uploading zips for claude.ai is done in that repo
  (`scripts/upload-check.sh`, `scripts/build-zips.sh`).
- `apm.yml` at the root is for other people (`docs/guides/dev-environment.md`). Don't run `apm install` on
  Matt's machine: it would put a second copy of each skill in `.claude/skills/`.
- f_-only notes for a skill live here in `.claude/local/<skill>.md` and are edited here.
- Skill trigger evals live in agent-skills (`evals/`).
- Older notes in `docs/`, `tests/` and `.specify/` say `skills/<name>`; that now means the skill of
  that name in agent-skills.

## Repo map

`src/<module>/` (`definition.py` + `codebox_*.gen`) → `build/build_patcher.py` → `package/patchers/` (the installable Max package). Tests are in `tests/` (math mirrors in `tests/modules/<m>/`, the Max bench via `tests/bench.sh`, contracts in `tests/contracts/`). Planning is in `.specify/` (specs and tasks per module, `stable/` and `paused/`; `plan.md`, `gates.md` and `constitution.md` at its root) and `ideas/` (`INDEX.md`). Reference docs are in `docs/` (`INDEX.md` lists them; `f-reference/module-inventory.md` is the one-line-per-module map). The skills are in the agent-skills repo (see Skills below), not here. Two things sit beside the library: the open notebook export for mattfisher.io (`build/export_notebook.py`, `build/notebook/`, records in `.specify/web_notebook/` and `.specify/notebook/`; its README-table reader means a Patches description starting `⚠ Status.` keeps that form) and `DASHBOARD.html`, a gitignored read-only view made by `build/generate_dashboard.py`, and `IDEA_MAP.html`, a gitignored map of `ideas/` made by `build/generate_idea_map.py`. `UNBLOCK_MAP.html`, also gitignored and local only (it quotes `gates.md`), shows what holds what from the notes' `needs:` lines (`build/generate_unblock_map.py`). An `ideas/` note with a header block is the source of its own `INDEX.md` entry: run `build/generate_ideas_index.py` after changing a header.

## Reference docs: read them first

Added 2026-11-25. The docs in `docs/` hold what we have already learned, so we do not rediscover it. **Before the task types below, open the doc named (a short read, not the whole folder) and say which you used.** `docs/INDEX.md` has a "read when" line for every reference doc; when you add a reference doc, add its line there. If a doc is wrong or stale, fix it in the same change. The index also has a "Last verified" column (blank means never recorded); when you check a doc against Max or the code, update its row with the date, who (Claude offline or Matt live) and what was checked. Say "not verified" when you lean on a doc whose row is blank.

| Task | Read first |
|---|---|
| Building from anything researched (a repository, shader, paper, page or installed package), crediting it, or asking whether a borrowing is fair | `docs/provenance.md` |
| "Does f_ already do X?", new module or idea, chain or "can A feed B" | `docs/f-reference/module-inventory.md` |
| "Does Vsynth already do X?", or how Kevin solves something | `docs/vsynth-reference/module-inventory.md`, `patterns.md`, `vocabulary.md` |
| Writing, revising or scoping an `ideas/` note, or a spec from one | `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md`, then `module-inventory.md`; say in the note what overlaps, or that nothing does. Update a grade in `jit_fx_vs_ideas.md` if the check changes it. |
| Changing, extending, helpfile-writing or citing an existing module | `docs/f-reference/<module>.md` |
| Vecfield, tensor, or grid/mark-placement modules | `f_vecfield_type.md`, `f_tensor_type.md`, `discrete_item_conventions.md` (same folder) |
| Feedback, delay, ping-pong, frame memory, multi-pass | `docs/max-reference/temporal_synthesis_architecture.md`, `intraframe_multipass_architecture.md` |
| `jit.gl.pass`, GPU-to-CPU readback (`asyncread`) | `jit_gl_pass_architecture.md`, `jit_gl_asyncread_architecture.md` |
| Laying out, changing or judging a module's panel (dial vs number box, rows, "does this layout look right?") | `vsynth-bpatcher` skill, `references/parameters-and-ui.md` "Widget roles and panel layout"; say which rule decides each control |
| Writing or timing a `v8` script that works every frame, or drawing a script's points, lines or patches into a texture | `docs/max-reference/v8_script_speed.md`, `mesh_capture.md` |
| Packaging, `package-info.json`, release, Max-version minimums | `docs/max-reference/packaging.md` |
| Any jit.fx or other Max-object question | Check `jit_fx.md` before reading the installed Jitter Tools files again |
| `cv.jit` blob or tracking routes, Jitter's `jit.p.*` particle objects | `docs/max-reference/cv_jit.md` |
| Scoping a self-sustaining or pattern-forming generator (`f_ks`, `f_cgl`, `f_nematic` family) | `docs/f-reference/pattern_formation_orientation.md` |

The jit.fx docs were an offline read (about 24 of 109 ideas files covered); their inferred items are not verified until checked in Max.

## Sources

Added 2026-12-12. **When you use a source, or recall a technique from training, note it in a `## Sources` list in the file you are working in** (idea note, spec or reference doc), in the same change. This holds for any task, with or without a skill. Line format and what to record: `docs/provenance.md`, "Recording sources".

## Editing the README Patches table

The table is the source for the descriptions in the launcher patcher `package/extras/f_Launch.maxpat`; its tabs and sections come from `src/f_menubar/bar.py` (a module not in the bar is filed there under `LAUNCH_ONLY`). Keep each description to 110 characters, and after editing the table run `build/py.sh build/generate_launch.py` to regenerate the launcher (`tests/run.sh tests/build/test_launch.py` fails if it is stale).

The pages Max's documentation window shows (`package/docs/*.maxref.xml`) are also generated, from that table, `docs/f-reference/`, the definitions and the built patchers. After editing any of those, run `build/py.sh build/generate_refpages.py` (`tests/build/test_refpages.py` fails if a page is stale).

## Build system rules

Modules are built from definition files, not patched by hand. `definition.py` is the source of truth: a change made by hand in Max has to be written back into it. `tests/build/test_drift.py` enforces that; the modules that don't yet reproduce from their definitions are listed in `tests/build/drift_baseline.json`, a list that only shrinks. Hand-tuning the schema doesn't model (a compact dial, a moved jsui, a label color) is written back into the definition's `overrides` block by `build/capture.py`; see `build/spec.md`.

The `f_modules` menu (`package/patchers/f_modules.maxpat`) and the size table in `package/javascript/f_addmod.js` are generated, like `f_Launch`: edit `src/f_modules/menu.py` and run `build/py.sh build/generate_menu.py` (`--check` reports a stale file). One-off scripts from earlier sessions were removed; they remain in git history.

## Demos

Added 2026-11-21; the table moved out of `README.md` 2026-12-24 (Matt). `.specify/demos/status.md` is the one table of demo state (stage, last look, note). **A new patcher in `package/patchers/` gets an `unbuilt` stub row there in the same change**, named `demo_<module>`, with the module in the Modules column, so every patcher has at least one demo row until a lesson or its helpfile covers it. Internal inners and `f_modules` are the exceptions; paused modules are left out. A module is covered by its helpfile, or by a row other than `demo_sampleplatter` and the `f_example_*` patchers that lists it (2026-12-29, Matt: a helpfile counts, so a patch that only shows one module is not needed).

**Tidy the cords before showing a lesson to Matt (2026-12-28).** After a demo patch is built or its layout changes, and once its wording has settled, run `build/py.sh build/check_cords.py package/examples/f_demo_<file>.maxpat`, fix what it lists, then look at the patch running in Max. Say the counts when handing it over, and why any crossing stays. How: `.specify/demos/list.md`, "Tidy the cords". Settle what a lesson teaches first: don't tidy one whose content is still open.

## Helpfiles

`build/generate_helpfiles.py` only builds the prompt; the helpfile itself is written in a Claude session, never by an API call from a script.
