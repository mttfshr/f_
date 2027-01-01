# Tutorial: build a module, from idea to finished

Set up the [development environment](dev-environment.md) first.

You can do every step here yourself, with no AI involved, or ask an agent that has the skills to do it.
Both routes run the same scripts and end with the same files. Part 1 builds a tiny module by hand so you
can see what the tooling does. Part 2 runs the same steps with an agent, with a paper trail that lets you
stop and resume.

```text
                by hand (Part 1)                      with an agent (Part 2)
 plan           your own notes                        ask for a spec, plan, tasks
 write          you edit src/ and tests/              ask for the next task
 run scripts    you type the commands        <same>   the agent runs them
 look           you, in Max                  <same>   you, in Max
 finish         preflight, then fix the list          ask "is it ready?"
```

The rule underneath both is **numbers before eyes**, in three tiers:

1. Is the math right? A NumPy copy of the shader (a "mirror"), no Max.
2. Does the GPU do what the mirror does? The test bench.
3. Does it look and feel right? You, in Max.

## Part 1: a module by hand

The example fades an image toward its negative. It is a teaching module: try it on a branch and
delete it afterwards.

```bash
git switch -c tutorial
```

```bash
mkdir -p src/f_invertfade tests/modules/invertfade
```

### The codebox

`src/f_invertfade/codebox_fade.gen`:

```
Param amount(0.5);
Param bypass_gate(0.0);

c = sample(in1, norm);
inv = vec(1.0 - c.x, 1.0 - c.y, 1.0 - c.z, c.w);
effect = mix(c, inv, amount);

out1 = mix(effect, c, bypass_gate);
```

`bypass_gate` is how `f_` does bypass: the module passes its input through. Don't call it `bypass`.

### The mirror test

`tests/modules/invertfade/test_invertfade.py`:

```python
import sys

import numpy as np

from harness import check, run


def mirror(img, amount=0.5, bypass_gate=0.0):
    """NumPy copy of codebox_fade.gen. img is (H, W, 4) float32."""
    inv = img.copy()
    inv[..., :3] = 1.0 - img[..., :3]
    effect = img + (inv - img) * amount
    return effect + (img - effect) * bypass_gate


IMG = np.random.default_rng(0).uniform(0, 1, (8, 16, 4)).astype(np.float32)


def test_zero_is_input():
    check("amount 0", np.abs(mirror(IMG, 0.0) - IMG).max(), 1e-6)


def test_one_is_negative():
    check("amount 1", np.abs(mirror(IMG, 1.0)[..., :3] - (1 - IMG[..., :3])).max(), 1e-6)


def test_bypass_is_identity():
    check("bypass", np.abs(mirror(IMG, 1.0, 1.0) - IMG).max(), 1e-6)


sys.exit(run(globals()))
```

```bash
tests/run.sh -q tests/modules/invertfade/test_invertfade.py
```

A real module also gets a bench file, so the GPU is compared with the mirror. Start from
`tests/templates/bench_module_template.py`, open `tests/bench/bench.maxpat` in Max, and run
`tests/bench.sh -q <your bench file>`. This tutorial skips that step.

### The definition

`src/f_invertfade/definition.py`:

```python
from pathlib import Path

_HERE = Path(__file__).resolve().parent

patcher = {
    "name":        "f_invertfade",
    "prefix":      "invertfade",
    "object_name": "#0_invertfade_pix",
    "title":       "Invert Fade",
    "archetype":   "processor",
    "bypass_mode": "param",

    "presentation_width":  80,
    "presentation_height": 80,

    "codebox": (_HERE / "codebox_fade.gen").open(newline="").read(),
    "outlets": [{"comment": "texture out"}],

    "params": [
        {"name": "amount", "type": "float", "min": 0.0, "max": 1.0, "default": 0.5,
         "hint": "0 = the input, 1 = its negative"},
        {"name": "bypass", "type": "bypass"},
    ],
}
```

`archetype` says where the picture comes from: a `processor` needs an input, a `source` makes its own,
`dual` does either. `#0` gives each copy of the module its own object name. Every key is described in
[build/spec.md](../../build/spec.md).

### Build and look

```bash
build/py.sh build/build_patcher.py src/f_invertfade/definition.py
```

Restart Max, add `f_invertfade` to a Vsynth patch and feed it a texture. Turn the dial and try bypass.

Change the definition or the codebox and rebuild; don't edit the `.maxpat` in Max. If you move or
restyle a control in Max, `build/capture.py` writes that back into the definition.

### Ask what's left

```bash
build/py.sh build/preflight.py f_invertfade
```

A module this new shows `RED` lines: it has no help patch, reference doc, source record, or place in
the menu and README table. That list is what separates "it runs" from "it's finished":

| Preflight asks for | Where |
|---|---|
| README row, then regenerate the launcher | `README.md` Patches table, `build/generate_launch.py` |
| Menu entry, then regenerate | `src/f_modules/menu.py`, `build/generate_menu.py` |
| Help patch | `package/help/f_invertfade.maxhelp` |
| Reference doc | `docs/f-reference/f_invertfade.md` |
| Where the technique came from | [docs/provenance.md](../provenance.md) |

The repository also expects a demo stub row in [the demo status table](../../.specify/demos/status.md) for every new patcher.

Once the README row and the reference doc exist, run `build/py.sh build/generate_refpages.py`: it writes the
module's page for Max's documentation window (`package/docs/f_invertfade.maxref.xml`). Preflight does not
ask for it yet; `tests/build/test_refpages.py` fails if the page is missing or stale.

### Clean up

This deletes the tutorial's files. Look at the list first:

```bash
git status --short
```

```bash
rm -r src/f_invertfade tests/modules/invertfade package/patchers/f_invertfade.maxpat
```

```bash
git switch main
```

## Part 2: the same work with the skills

A skill is a set of instructions the agent loads for one kind of task. You don't need to name them;
asking for the thing is usually enough. Naming one helps when the agent misses it.

### The lifecycle

| Stage | You ask for | Skill | Result | Scripts | Your decision |
|---|---|---|---|---|---|
| Idea | "Write an ideas note about …" | `f-idea-note` | `ideas/<name>.md` |  | Is it worth building? Does something already do it? |
| Specify | "Write a spec from that note" | `specify-workflow` | `.specify/<module>/spec.md` |  | What it is for, and what "working" means |
| Clarify | "What's still ambiguous?" | `clarify-spec-workflow` | Answers added to the spec |  | Answer the questions |
| Plan | "Plan it" | `plan-workflow` | `plan.md` |  | Approach and how it will be verified |
| Tasks | "Break it into tasks" | `tasks-generator-workflow` | `tasks.md` |  | Order and checkpoints |
| Check | "Check these are consistent" | `analyze-consistency-workflow` | A report |  | What to fix |
| Build | "Do the next task" | `implement-workflow`, `vsynth-bpatcher`, `jit-gen-codebox`, `bench-test-authoring` | Codebox, mirror, bench, patcher | `tests/run.sh`, `tests/bench.sh`, `build/build_patcher.py` | Allow bench runs; keep Max open |
| Look | (you, in Max) |  | What you saw, recorded in `tasks.md` | `build/capture.py`, if you moved controls | Ranges, defaults, whether it's any good |
| Document | "Write the help patch" | `f-helpfile` | `.maxhelp` and `docs/f-reference/<module>.md` | `build/generate_refpages.py` | Does it say what the module is for? |
| Close | "Is it ready?" | `module-preflight` | A checklist | `build/preflight.py` | Fix or accept what's left |
| Stop | "Let's stop here" | `finishing-a-session` | Updated `HANDOFF.md` and a commit |  | Commit |

The spec-workflow skills are general and assume one spec at `.specify/spec.md`. `f_` keeps one folder
per module, so say which: "write the spec in `.specify/f_invertfade/`".

A change this small would not need a spec. Use the whole chain when there are real choices to make,
and skip to the codebox when there are none.

### A real example to read

`f_splitscreen` (up to four textures in one frame) went through these stages. Read them in order:

1. [ideas/f_splitscreen.md](../../ideas/f_splitscreen.md): the description and the first decisions
2. [spec.md](../../.specify/stable/f_splitscreen/spec.md): user stories, each with a way to verify it
3. [plan.md](../../.specify/stable/f_splitscreen/plan.md): approach, risks
4. [tasks.md](../../.specify/stable/f_splitscreen/tasks.md): what was done, and who observed what
5. [f_splitscreen.md](../f-reference/f_splitscreen.md): the reference doc

The design changed while it was being built. The task list and the reference doc follow those changes;
the spec and plan still describe much of the earlier design. Read them for the original intent, and
the reference doc for what the module does.

### Working habits that matter

- **Start a session by pointing at the state:** `CLAUDE.md`, `HANDOFF.md`, `.specify/plan.md` and
  `.specify/gates.md` (the list of blocked and parked decisions).
- **Ask where a claim comes from.** "Passing" should name a log, a commit or a ticked task.
- **A passing test is not a look.** The bench says the GPU matches the math. Only you can say the
  result is worth having.
- **Commit at each checkpoint**, and start a fresh session when the work changes.
