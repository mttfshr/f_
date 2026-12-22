# Where to find a module's documentation

A module is documented in several places, each written at a different point in its life and for a
different reader. This guide follows one module's trail and says where to look.

## The short answer

| You want to know | Look at |
|---|---|
| What it actually does right now | `src/<module>/definition.py` and `codebox_*.gen` |
| How to use it | Its help patch, `package/help/<module>.maxhelp` |
| Its ports and messages, from inside Max | The reference page in Max's documentation window (generated: `package/docs/<module>.maxref.xml`) |
| What every control and port does, and how it works | `docs/f-reference/<module>.md` |
| What it does in one line, or whether it's ready | The [Patches table](../../README.md#patches) (⚠ means unfinished or unverified) |
| Why it was built this way | `spec.md` and `plan.md` in its `.specify/` folder |
| What was tested, and who saw what | `tasks.md` in the same folder |
| Where the idea came from | `ideas/`, and the reference doc's Provenance section |
| Why it's stuck | [.specify/gates.md](../../.specify/gates.md) |

Not every module has every document. Small or early ones skipped stages, and some predate these
conventions.

## The trail, stage by stage

```
idea  ->  spec  ->  plan  ->  tasks  ->  reference doc  ->  help patch  ->  stable
```

### 1. Idea: `ideas/<name>.md`

The first written home of a thought: a description, a question, a comparison with what already exists.
It commits nobody to building anything, and many notes never become modules.
[ideas/INDEX.md](../../ideas/INDEX.md) is the map, with a status for each.

Don't use it to learn how a finished module behaves. The design often moves on.

### 2. Spec: `.specify/<module>/spec.md`

What the module is for, what you can do with it (**user stories**), and how each will be checked.
Read this to learn the intent.

Spec, plan and task files are **development aids**. They aren't kept up as a description of the finished
module: if a spec and the reference doc disagree, the reference doc wins.

### 3. Plan: `.specify/<module>/plan.md`

The approach: which existing module it is patterned on, how the math will be checked, the risks.

### 4. Tasks: `.specify/<module>/tasks.md`

A checklist that turns into a logbook. Ticked entries say what was done, on what date, and whether it
was checked by a test or by a person looking. It is dense, and it is the best place to find out whether
something was actually observed.

### 5. Reference doc: `docs/f-reference/<module>.md`

The record of the module **as built**: ports, parameters, how it works, limits, what has been
verified, references and provenance. This is the document to read before changing a module.

Max's own reference page for the module is generated from it, so what you write here is also what a
user sees in Max's documentation window. The generator reads `## What it does` (or `## Concept`) as the
description and `## How it works`, `## Notes and limits` and `## References` as the discussion; it
leaves the rest out (Provenance, Status, Loose Threads, Source File). It drops file paths and task IDs
from that text, so keep a sentence's meaning without them. Ports and messages come from the built patcher
and `definition.py`, not from this file. After editing a doc, a definition or the README row, run
`build/py.sh build/generate_refpages.py`; `tests/build/test_refpages.py` fails while a page is stale.
Never edit the XML by hand.

### 6. Help patch: `package/help/<module>.maxhelp`

The same knowledge cut down for someone at the Max window: a working example and short explanations.
It is written from the reference doc and links to it. Open it from **f_Launch**, or as you would any
Max help patch. The generated reference page (`package/docs/<module>.maxref.xml`) has an **Open Help**
button that leads here.

### 7. Stable: `.specify/stable/<module>/`

When a module passes its preflight checklist and nothing is outstanding, its spec, plan and tasks
folder moves here. The reference doc and help patch stay where they are.

## Which folder is it in?

| Folder | Means |
|---|---|
| `.specify/<module>/` | Being worked on, or built with something still outstanding |
| `.specify/stable/<module>/` | Finished and checked |
| `.specify/paused/<module>/` | Set aside on purpose |
| `.specify/superseded/<module>/` | Replaced by something else |

## `definition.py`: the source of truth

Everything above *describes* a module. `src/<module>/definition.py`, with the `codebox_*.gen` files it
loads, *is* the module: `build/build_patcher.py` generates the patch in `package/patchers/` from them.

```
spec, plan          what we meant to build
        |
definition.py + codebox   ->  build  ->  package/patchers/<module>.maxpat
        |
reference doc, help patch   what we say about what got built
```

It comes into the trail between the plan and the reference doc, and stays for the module's whole life.

Look there for:

- every inlet, outlet and control, with its range, default and the message that sets it
- the short hint on each control
- the archetype (whether the module needs an input picture or makes its own)
- panel size and hand-tuned layout
- which codebox does the math

What follows from this:

- **Change the definition, not the patch.** A change made only in Max is lost on the next build.
  `build/drift.py` reports where patch and definition differ, and `tests/build/test_drift.py` enforces
  it. The few modules that don't yet rebuild exactly are listed in
  `tests/build/drift_baseline.json`; for those, check the patch too.
- **Write docs from it.** Ranges and port lists in the reference doc and help patch are copied from the
  definition. Nothing updates them automatically, so a change to the definition means updating both.
- **It holds the what, not the why.** Comments in the file explain some choices, but reasons and
  observations belong in the spec and tasks.

A few modules that need more than the builder offers have their own `build_*.py` script beside the
definition. Every key is described in [build/spec.md](../../build/spec.md).

## When documents disagree

- **About what the module does now,** `definition.py` and its codebox win. A reference doc or help
  patch that says otherwise has a bug.
- **Between a reference doc and a spec or plan,** the reference doc wins.
- **About why,** the spec and plan are the record, including ideas later dropped.
- **About whether it works,** believe entries that name their evidence: a test log, a commit, or who
  looked and when.

## An example to walk

`f_splitscreen` has the whole trail, and is finished, so its records are in `stable/`:

1. [ideas/f_splitscreen.md](../../ideas/f_splitscreen.md)
2. [spec.md](../../.specify/stable/f_splitscreen/spec.md)
3. [plan.md](../../.specify/stable/f_splitscreen/plan.md)
4. [tasks.md](../../.specify/stable/f_splitscreen/tasks.md)
5. [definition.py](../../src/f_splitscreen/definition.py)
6. [docs/f-reference/f_splitscreen.md](../f-reference/f_splitscreen.md)
7. `package/help/f_splitscreen.maxhelp` (open in Max)

Compare the idea note with the reference doc: it began with split lines and angles, and ended with
rings, spirals and stripes as well.

## Documents that aren't about one module

| File | What it holds |
|---|---|
| `HANDOFF.md` | Where the last work session stopped |
| `.specify/plan.md` | What is active and next across the project |
| `.specify/constitution.md` | What the project is and the rules it builds by |
| [docs/INDEX.md](../INDEX.md) | Every reference doc, with when to read it |
| [docs/provenance.md](../provenance.md) | How sources are recorded |

## Next

[Build a module, from idea to finished](development-flow.md) shows how each of these gets written.
