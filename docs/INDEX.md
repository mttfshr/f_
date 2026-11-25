# Reference docs index

_Created 2026-11-25._ These docs exist so we do not rediscover what we already learned.
`CLAUDE.md` has the trigger table (task → doc); this file has one "read when" line per
doc. Heads of the docs were read to write the lines; bodies were not, so trust a doc's own
status line over a summary here. When you add a reference doc, add its line here.

## Capability maps (start here when asking "does this already exist?")

| Doc | Read when |
|---|---|
| [f-reference/module-inventory.md](f-reference/module-inventory.md) | Any "does f_ already do X, or does it need a new module?" question; any "can A feed B" question (I/O, temporal flag, bypass table). Answer from it first; open a per-module doc only for detail. |
| [vsynth-reference/module-inventory.md](vsynth-reference/module-inventory.md) | "Does Vsynth already do X?" Flat list of every Vsynth module (type, tier, inlets/outlets). |
| [f-reference/library-characteristics.md](f-reference/library-characteristics.md) | Explaining the library, or checking what a family is *for* and its best-case data flow, before proposing a module in that family. |
| [jit_fx.md](max-reference/jit_fx.md) | Any idea, spec or module that might already be a shipped `jit.fx.*` object (blurs, temporal filters, analysis, transitions, looks). Offline read, not run in Max. |
| [jit_fx_vs_ideas.md](max-reference/jit_fx_vs_ideas.md) | Writing or revising an `ideas/` note: which ideas overlap jit.fx and what is still inferred. Update a grade if a check changes it. |

## Type contracts (read before connecting or building modules across a family)

| Doc | Read when |
|---|---|
| [f-reference/f_vecfield_type.md](f-reference/f_vecfield_type.md) | Building or consuming a vecfield (float32, RG = XY, 0.5 = zero); any `f_vf_*` module. |
| [f-reference/f_tensor_type.md](f-reference/f_tensor_type.md) | Building or consuming a tensor field (raw and packed outlets); any `f_tf_*` module. |
| [f-reference/discrete_item_conventions.md](f-reference/discrete_item_conventions.md) | Building a grid or mark-placement module; naming `density`, `phase`, `size`, `softness`, `shape`. Note its own OPEN item: the `f_weave` description is stale. |

## Max and Jitter architecture (what we learned about the platform)

| Doc | Read when |
|---|---|
| [max-reference/temporal_synthesis_architecture.md](max-reference/temporal_synthesis_architecture.md) | Any module with frame-to-frame memory, feedback, delay or a ping-pong buffer; how `jit.gl.pix`/`slab` copy on a feedback cycle and where one frame of latency comes from. |
| [max-reference/intraframe_multipass_architecture.md](max-reference/intraframe_multipass_architecture.md) | Multi-pass work inside one frame, `jit.gl.node @capture`/`@layer`, or when someone claims a pix can bind in a node's sub-context (a falsified claim recorded there). |
| [max-reference/jit_gl_pass_architecture.md](max-reference/jit_gl_pass_architecture.md) | Considering `jit.gl.pass`: texture-only subpass chains work (scratch-tested 2026-07-01), but it was not used for `f_sirds`. |
| [max-reference/jit_gl_asyncread_architecture.md](max-reference/jit_gl_asyncread_architecture.md) | Any GPU-to-CPU readback (analysis scalars, `f_util_analysis`, envelope inputs). Sourced from Cycling '74 docs, not run. |
| [max-reference/packaging.md](max-reference/packaging.md) | Package structure, `package-info.json`, `build/release.sh`, install or Package Manager questions, Max-version minimums. |

## Vsynth (Kevin Kripper's library; notes only, CC BY-NC 4.0)

| Doc | Read when |
|---|---|
| [vsynth-reference/patterns.md](vsynth-reference/patterns.md) | "How does Kevin solve X?" / "should f_ do the same?"; before inventing an architecture Vsynth may already have. |
| [vsynth-reference/vocabulary.md](vsynth-reference/vocabulary.md) | A Vsynth term, send/receive name or convention you would otherwise have to reconstruct. |

## Per-module docs

[f-reference/](f-reference/) holds one doc per shipped module, named `<module>.md`
(`f_lens.md`, `f_vf_fluid.md`, ...). **Read the module's own doc before changing it, extending it,
writing its helpfile, or citing its behavior.** For chains or comparisons, read the inventory first.
Superseded docs are in [f-reference/superseded/](f-reference/superseded/); do not build on them.

## Other places that hold learned facts (outside `docs/`)

| Place | Read when |
|---|---|
| `ideas/f_tf_research.md` | Tensor-family evidence, including the 2026-10-17 jit.fx platform audit (section 4) and kuwahara (section 5). |
| `ideas/INDEX.md` | Orienting in `ideas/`; a pointer map, trust each file's own status line. |
| `.specify/gates.md` | Any idea, result or decision lands: scan the tripwires. |
| `.claude/local/<skill>.md` | Editing with a skill that has f_-only notes (gen~, jit.gl.pix, maxpat JSON). |
