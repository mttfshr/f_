# Reference docs index

_Created 2026-11-25; dates added the same day._ These docs exist so we do not rediscover what
we already learned. `CLAUDE.md` has the trigger table (task → doc); this file has one
"read when" line per doc and how far to trust it. Heads of the docs were read to write the
lines; bodies were not, so trust a doc's own status line over a summary here. When you add a
reference doc, add its row here.

## How to read the dates

- **Doc dated** is the date the doc gives itself (created, written, last updated), copied
  from its head on 2026-11-25. "not stated" means the head has no date. A git commit date is
  not used: several of these were touched by repo-wide edits (for example spelling) on
  2026-11-22 to 2026-11-24 without being re-checked.
- **Last verified** is the last time someone compared the doc with the thing it describes
  (Max, the installed objects, or the module code) and recorded it, with who and how.
  `—` means no verification is recorded; treat the doc as a lead, not a fact, when it matters.
- **When you verify a doc** (live in Max, or by reading the code it describes), update its
  row here in the same change: date, who (Claude offline, or Matt live), and what was checked.
  A fix to a doc is not a verification unless you checked the claim it fixed.

## Guides for newcomers

Public-facing introductions. They repeat facts from the README, `tests/README.md` and the skills, so update them when those change.

| Doc | Doc dated | Last verified | Read when |
|---|---|---|---|
| [guides/newcomers.md](guides/newcomers.md) | 2026-12-20 | — (simplified from the concepts guide) | Changing folder layout, the build or test flow, or anything a first-time visitor would see. |
| [guides/concepts.md](guides/concepts.md) | 2026-12-20 | 2027-01-01, Claude offline: only the script names and what each does, from the scripts' headers; nothing run | Changing definition keys, drift, verification tiers or the planning files. |
| [guides/documentation-trail.md](guides/documentation-trail.md) | 2026-12-20 | 2026-12-20, Claude offline: folders and `f_splitscreen`'s files checked on disk | Changing where module documents live, or the lifecycle folders. |
| [guides/install.md](guides/install.md) | 2026-12-20 | 2026-12-24, Claude offline: only the Max and Vsynth versions (9.2.0, 1.7.0 installed on the dev machine); a fresh install was not tried | Changing how `f_` or Vsynth is installed. |
| [guides/dev-environment.md](guides/dev-environment.md) | 2026-12-20 | 2027-01-01, Claude offline: only the own-library copy list, by building the tutorial module in an empty folder; other commands and paths read from the scripts; not tried on a clean machine | Changing build or test tooling, or the skills' setup. |
| [guides/development-flow.md](guides/development-flow.md) | 2026-12-20 | 2026-12-20, Claude offline: the example module builds, passes its 3 mirror tests and reproduces in a scratch copy; not opened in Max | Changing the builder's definition schema, preflight, or the lifecycle skills. |

## Before building from research

| Doc | Doc dated | Last verified | Read when |
|---|---|---|---|
| [provenance.md](provenance.md) | 2026-12-12 | 2026-12-12, Claude offline: log and git start dates; `f_quasi` traced; other rows from the audit; legal and patent points against the cited pages (passages only) | Building from anything researched, crediting it, or asking whether a borrowing is fair |

## Capability maps (start here when asking "does this already exist?")

| Doc | Doc dated | Last verified | Read when |
|---|---|---|---|
| [f-reference/module-inventory.md](f-reference/module-inventory.md) | 2026-09-20 (drafted), regrouped 2026-12-24 | 2026-12-24, Claude offline: every module in the README's Patches table except `f_modules` and `f_search` has a row in both halves; port numbers converted to count from 0; inlets and outlets of `f_lfo`, `f_pendulum_lfo`, `f_util_vary`, `f_wave_field`, `f_ks` and the three `f_a_` modules read from the patchers; `f_lens` and `f_a_ripple` contradictions fixed. Other rows' inlet and outlet counts were last checked 2026-11-25. Not checked: descriptions, temporal flags, bypass behavior | Any "does f_ already do X, or does it need a new module?" question; any "can A feed B" question (I/O, temporal flag, bypass table). Answer from it first; open a per-module doc only for detail. |
| [vsynth-reference/module-inventory.md](vsynth-reference/module-inventory.md) | 2026-05-31 | 2026-12-28, Claude offline: only the row for `vs_offset`, against the installed patcher. 2026-12-24, Claude offline: the blend mode count (12), against the installed 1.7.0 files. 2026-12-21, Claude offline: only the rows for `vs_snapshot`, `vs_snapshot_2`, `vsc_presets`, `vs_video_monitors`, `vs_title_generator`, `vs_xyz_disp`, against the installed 1.7.0 patchers | "Does Vsynth already do X?" Flat list of every Vsynth module (type, tier, inlets/outlets). Predates later Vsynth versions, if any. |
| [f-reference/library-characteristics.md](f-reference/library-characteristics.md) | 2026-12-24 (trimmed to the family overview) | — (2026-12-24, Claude offline: port numbers and module names read against the per-module docs' summaries; no flow opened in Max) | Explaining the library, or checking what a family is *for* and an example data flow, before proposing a module in that family. Not a module list: use `module-inventory.md` for that. |
| [f-reference/pattern_formation_orientation.md](f-reference/pattern_formation_orientation.md) | 2026-11-27 | — (only the GL equations checked, against Wikipedia, 2026-11-27, Claude offline; rest from memory) | Scoping a self-sustaining or pattern-forming generator (`f_ks`, `f_wc` family): what field it belongs to, which equation relates to which, what to read. Not a module doc. |
| [max-reference/jit_fx.md](max-reference/jit_fx.md) | 2026-11-25 | 2026-11-25, Claude offline: read against the installed Jitter Tools 1.3.0 files. Not run in Max | Any idea, spec or module that might already be a shipped `jit.fx.*` object (blurs, temporal filters, analysis, transitions, looks). Items marked inferred are unchecked. |
| [max-reference/cv_jit.md](max-reference/cv_jit.md) | 2026-11-29 | 2026-11-29, Claude offline: read from the installed package and Max help files. Not run in Max | Any idea that might use `cv.jit` (blob labelling, centroids, tracking) or Jitter's `jit.p.*` particle objects; says what each does and its limits. Items marked inferred are unchecked. |
| [max-reference/jit_vision.md](max-reference/jit_vision.md) | 2026-12-06 | 2026-12-06, Claude offline: read from the installed Vision 1.0.2 package (refpages, help comments, model manifest) and the package page. Not run in Max; example patchers and `.parts` helps not read | Any idea that might use the `jit.vis.*` objects (hand, body, face tracking, person mask, depth, segmentation, detection, OCR); says what each outputs, the two engines (apple and web), and what is unknown until a live look. Items marked inferred are unchecked. |
| [max-reference/jit_fx_vs_ideas.md](max-reference/jit_fx_vs_ideas.md) | 2026-11-25 | — (about 24 of 109 ideas files read; inferred grades unchecked) | Writing or revising an `ideas/` note: which ideas overlap jit.fx. Update a grade if a check changes it. |

## Type contracts (read before connecting or building modules across a family)

| Doc | Doc dated | Last verified | Read when |
|---|---|---|---|
| [f-reference/f_vecfield_type.md](f-reference/f_vecfield_type.md) | 2026-06-06 (created; head says Draft) | — | Building or consuming a vecfield (float32, RG = XY, 0.5 = zero); any `f_vf_*` module. |
| [f-reference/f_tensor_type.md](f-reference/f_tensor_type.md) | 2026-10-16 (created) | — | Building or consuming a tensor field (raw and packed outlets); any `f_tf_*` module. |
| [f-reference/discrete_item_conventions.md](f-reference/discrete_item_conventions.md) | 2026-12-24 | 2026-12-24, Claude offline: `density`, `size`, `offset`, `regularity`, `softness` and `shape` against the four modules' definitions and codeboxes; not looked at in Max | Building a grid or mark-placement module; naming `density`, `phase`, `size`, `softness`. Its OPEN item: `density` and `size` mean different things per module. |

## Max and Jitter architecture (what we learned about the platform)

| Doc | Doc dated | Last verified | Read when |
|---|---|---|---|
| [max-reference/temporal_synthesis_architecture.md](max-reference/temporal_synthesis_architecture.md) | 2026-06-09, last edit 2026-12-24 | — | Any module with frame-to-frame memory, feedback, delay or a ping-pong buffer; why a feedback cycle adds one frame of latency (copy on cycle). |
| [max-reference/intraframe_multipass_architecture.md](max-reference/intraframe_multipass_architecture.md) | 2026-07-05 | — | Multi-pass work inside one frame, `jit.gl.node @capture`/`@layer`, or a claim that a pix can bind in a node's sub-context (falsified there by an isolated test, per the doc). |
| [max-reference/jit_gl_pass_architecture.md](max-reference/jit_gl_pass_architecture.md) | created 2026-07-01, tightened 2026-07-05 | 2026-07-01 scratch test (per the doc; who not stated): texture-only subpass chains work | Considering `jit.gl.pass`. Not used for `f_sirds`. |
| [max-reference/mesh_capture.md](max-reference/mesh_capture.md) | 2026-12-23 | 2026-12-22 and 2026-12-23, Matt live (two runs, read by Claude): the "What holds" table except the row's offline figure; slice errors are offline. 2026-12-23, Claude in Max: `smooth_shading` | Drawing lines, patches or a filled shape from a script into a texture; packing values into a capture; additive blending. |
| [max-reference/v8_script_speed.md](max-reference/v8_script_speed.md) | 2026-12-23 | 2026-12-23, Matt live (two runs, read by Claude): the timings, the small-functions fix and `require`; the cause is inferred | Writing or timing a `v8` script that works every frame, receiving matrices or named messages in one, or loading a second script file. |
| [max-reference/jit_gl_asyncread_architecture.md](max-reference/jit_gl_asyncread_architecture.md) | 2026-07-01, status and fit rewritten 2026-12-24 | 2026-12-24, Claude offline: which modules use it, from `src/` and the module docs. 2026-12-21, Matt live: plane order (A, R, G, B) and exact float32. The mechanism is sourced from Cycling '74 docs, not run | Any GPU-to-CPU readback (analysis scalars, `f_util_analysis`, envelope inputs). |
| [max-reference/packaging.md](max-reference/packaging.md) | 2026-10-01 | 2026-12-24, Claude offline: the icon, the license files, `homepatcher` and the versions the patches were saved in, against git and the package (the doc marks its other facts verified or unverified; check those marks) | Package structure, `package-info.json`, `build/release.sh`, install or Package Manager questions, Max-version minimums. |

## Vsynth (Kevin Kripper's library; notes only, CC BY-NC 4.0)

| Doc | Doc dated | Last verified | Read when |
|---|---|---|---|
| [vsynth-reference/patterns.md](vsynth-reference/patterns.md) | 2026-05-31, corrected 2026-12-24 | 2026-12-24, Claude offline: the blend mode count against the installed files; frame delay and node binding made to agree with the two `max-reference` multipass docs. The rest is not checked | "How does Kevin solve X?" / "should f_ do the same?"; before inventing an architecture Vsynth may already have. |
| [vsynth-reference/vocabulary.md](vsynth-reference/vocabulary.md) | 2026-05-31 | — | A Vsynth term, send/receive name or convention you would otherwise have to reconstruct. |

## Per-module docs

[f-reference/](f-reference/) holds one doc per shipped module, named `<module>.md`
(`f_lens.md`, `f_vf_fluid.md`, ...). **Read the module's own doc before changing it, extending it,
writing its helpfile, or citing its behavior.** Each carries its own dates; none is listed
here. For chains or comparisons, read the inventory first. Superseded docs are in
[f-reference/superseded/](f-reference/superseded/); do not build on them.

- Newest: [f-reference/f_blur.md](f-reference/f_blur.md) | doc dated 2026-12-31 | Last verified: 2026-12-31, Claude, against `definition.py`, the codeboxes and the bench records; the looks it cites are Matt's live (2026-12-31) | read when changing, extending or citing the blur, or turning dots into a field.
- Also new: [f-reference/f_pendulum_field.md](f-reference/f_pendulum_field.md) | doc dated 2026-12-15 | Last verified: 2026-12-15, Claude offline, against `definition.py`, the built patcher's `route` and the task and log records, nothing run in Max for this doc; the looks it cites are Matt's live (2026-12-15) | read when changing, extending or citing the double pendulum field.
- Also new: [f-reference/f_pendulum_lfo.md](f-reference/f_pendulum_lfo.md) | doc dated 2026-12-15 | Last verified: 2026-12-15, Claude offline, against the engine, the builder, the task and log records and the bench log; Matt's first live look (display, restart) is the only live check recorded | read when changing, extending or citing
- [f-reference/f_splitscreen.md](f-reference/f_splitscreen.md) | doc dated 2026-12-19 | Last verified: 2026-12-19, Claude, against `definition.py`, the codebox and the bench logs; module looks and helpfile are Matt's live (2026-12-20); text re-read against the codebox 2026-12-21, Claude, offline | read when changing, extending or citing splitscreen.

## Other places that hold learned facts (outside `docs/`)

| Place | Read when |
|---|---|
| `ideas/f_tf_research.md` (last commit 2026-10-18) | Tensor-family evidence, including the 2026-10-17 jit.fx platform audit (section 4) and kuwahara (section 5). |
| `ideas/INDEX.md` (last brought current 2026-11-30, per its head) | Orienting in `ideas/`; a pointer map, trust each file's own status line. |
| `.specify/gates.md` | Any idea, result or decision lands: scan the tripwires. |
| `.specify/plan.md`, `HANDOFF.md` (START HERE) | What is Active, Next and owed to Matt; where the last session stopped. |
| `.specify/notebook/contract.md`, `.specify/web_notebook/tasks.md` | The open notebook export for mattfisher.io (`build/export_notebook.py`): what a cell is, how it is checked, what is published. |
| `DASHBOARD.html` (gitignored; `build/py.sh build/generate_dashboard.py`) | A read-only view of plan, gates, task ticks and idea statuses; it shows what the docs say, not verified status. |
| `.claude/local/<skill>.md` | Editing with a skill that has f_-only notes (gen~, jit.gl.pix, maxpat JSON). |
