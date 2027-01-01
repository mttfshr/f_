# How f_ modules are developed

An `f_` module isn't patched by hand. You decide what it should do, write the code that does it, check
that code, and a script builds the patch. This page explains why, then follows a module through each
stage.

If you already patch in Max and know what a script and a repository are, skip to
[why the patch is generated](#why-the-patch-is-generated).

## New to Max?

You only need a few ideas to follow the rest of this page, and you don't need to install anything.

[Max](https://cycling74.com/) is a program for making sound, video, and interactive work. Instead of
typing instructions, you connect boxes with lines, and the result is called a patch. It's a very broad
toolbox for signal processing, and it offers many ways to create and manipulate images.
[Vsynth](https://www.kevinkripper.com/vsynth), by Kevin Kripper, adds a video synthesizer to Max, with
boxes that make patterns and boxes that bend and color them.

`f_` is my set of extra pieces for Vsynth. Each one is a **module**: a small panel with dials that does
one thing, eg. splitting the frame between pictures, adding grain, or swirling an image. Some modules
work with sound or send control signals instead of pictures.

![A Max patch: four pictures go through a router, then into a Splitscreen module and a Blend module](images/demo-route.png)

*One of the demo patches. Pictures flow down the cords; the black panels are `f_` modules.*

A common way to make images in Max is with a **shader**, a rule that answers one question: what color
should a given pixel be? The graphics chip asks that for every pixel at once, many times a second. To fade
toward the negative, for example, you take the original pixel, work out its opposite color, and mix the
two by however far the dial is turned. Many `f_` picture modules are built on shaders. Others use
different parts of Max, including its audio objects and scripts.

The rest of the page also talks about code. The code lives in a
[repository](https://github.com/mttfshr/f_), a project folder that keeps its own history. A **script**
is a small program that does a repetitive job, such as building a patch or checking it.

## Why the patch is generated

`f_` generates its patches so that every module's panel comes out consistent and ready to play.

Normally you build a Max patch by hand, adding boxes and dragging cords. The patch layout IS the code's
representation, and the dials and switches sit in the same window as the boxes that do the work. So
your layout matters a lot, since it needs to be clear. Vsynth goes further than much of Max here: most
of its modules have a presentation layout that's ready to perform with, with well labeled and
thoughtfully arranged dials and sliders.

I wanted that for `f_` without arranging every panel by hand. Thirty controls wired the same way by
hand will not stay the same. So a script generates the layout:

- every module gets the same conventions, and the bypass switch lands in the same place
- when I improve the script, every module can pick up the change
- a change to a module reads as a few lines of text, not a reshuffled patch file

I'm getting better at this kind of templated layout, and I admit some layouts are more successful than
others.

## The development cycle

A module goes through six stages, and it often loops back from looking to writing.

```text
 1 PLAN               idea note, spec, tasks
        │             hands off: what "working" means
        v
 2 WRITE  <────────┐  codebox, definition, mirror
        │          │  hands off: files in src/ and tests/
        v          │
 3 CHECK           │  hands off: numbers that agree
        │          │
        v          │
 4 BUILD           │  hands off: a patch to open
        │          │
        v          │
 5 LOOK  ──────────┘  you, in Max (a bigger change of mind goes back to 1)
        │
        v
 6 FINISH             help patch, reference doc, menu entry
```

Stages 2 to 6 produce files, and scripts do the repetitive parts. You can run each script yourself or
ask an agent to run it; the [tutorial](development-flow.md) shows both.

| Stage | Script | What it does |
|---|---|---|
| Check | `tests/run.sh -q <test file>` | Checks the math, without Max |
| Check | `tests/bench.sh -q <bench file>` | Runs the codebox on the GPU and compares it with the mirror |
| Build | `build/py.sh build/build_patcher.py <definition>` | Generates the patch |
| Look | `build/py.sh build/capture.py <definition>` | Writes a control you moved in Max back into the definition |
| Finish | `build/generate_menu.py`, `generate_launch.py`, `generate_refpages.py` | Regenerate the menu, the launcher and Max's reference pages |
| Finish | `build/py.sh build/preflight.py <module>` | Lists what is still missing |
| Any time | `build/py.sh build/drift.py` | Lists patches that no longer match their definitions |
| Before a commit | `tests/check.sh quick` | Runs every test that doesn't need Max |

## 1. Plan

Planning settles what the module is for before there's any code. An idea starts as a note in `ideas/`.
If it's worth building, it becomes a spec (what it's for and how we'll know it works), a plan, and a
task list. [How I build with AI and specs](method.md) says more about why.

## 2. Write

Writing a module means writing its source files in `src/<module>/`. What goes in them depends on which
parts of Max it uses. A shader module, the common case, has two files plus a test copy of its math.

| File | Holds |
|---|---|
| `codebox_*.gen` | The shader: GenExpr code that computes each pixel |
| `definition.py` | Everything else: name, title, inlets, outlets, parameters and their ranges, panel size, where the codebox is |
| `tests/modules/<module>/` | The **mirror**, a second copy of the shader's math in Python |

The rest of this page uses a shader module as its example, built on Max's `jit.gl.pix` object. Other
modules differ mainly in the code and how it's checked: the `f_a_` audio modules are built on `gen~` or
`pfft~`, and some modules rely on scripts or other Max objects.

**The codebox** runs once for every output pixel, on the GPU. It reads its input textures and Params
and returns one color. It has no memory of its neighbors' results, and nothing to print. Some things
fail silently, and the `jit-gen-codebox` skill is the running list of what we have found.

**The definition** is a Python file, but you can mostly read it as a settings list. This line is a
dial, its range, its parameter name and the message that sets it:

```python
{"name": "amount", "type": "float", "min": 0.0, "max": 1.0, "default": 0.5}
```

![The Splitscreen module's panel: three menus, a position pad, two number boxes and two small controls](images/splitscreen-panel.png)

*The generated panel for `f_splitscreen`. Each control on it is an entry in its definition.*

**The mirror** uses NumPy, a library that does arithmetic on whole grids of numbers. An image is a grid
of numbers, so the mirror can compute the same picture the shader should, where you can inspect any
value.

## 3. Check

Checking asks whether the math is right and whether Max agrees, before anyone judges the result. For a
shader, Max runs the math on the graphics chip (the GPU). A broken shader often just shows black, or something that looks almost right, so looking is a poor way to
find mistakes. The project calls the questions **verification tiers**, and the slogan is *numbers
before eyes*.

| Tier | Question | Tool | Needs Max |
|---|---|---|---|
| 1 | Is the math right? | Mirror | No |
| 2 | Does the GPU do the same thing? | Bench | Yes |
| 3 | Is it any good? | You, looking (stage 5) | Yes |

**Tier 1.** A mirror alone proves little: it can repeat your mistake. So it is checked against
something **independent**: a formula with a known answer, a symmetry that has to hold, or a case you
can work out by hand. "At angle 0 and 270 the angled split must equal the plain four-way split" is such
a check.

**Tier 2.** The **test bench** is a Max patch (`tests/bench/bench.maxpat`) that Python drives. It runs
your codebox on the GPU with known inputs and Params, reads the pixels back, and compares them with the
mirror. It catches what only happens on the GPU: code that doesn't compile, sampling at texture edges,
precision. If the bench disagrees with a mirror I trust, I know the problem is in the shader and the
idea is probably fine. A passing bench means "for these inputs, the GPU matched", and nothing more.

A trivial module can skip the mirror, as long as the task list says so and why. Separately, **contract
tests** check the wiring: every message reaches a control and a Param, and no Param is left undriven.

## 4. Build

A script turns the source files into a patch. For a shader module, `build/build_patcher.py` reads the
definition and the codebox and writes `package/patchers/<module>.maxpat`: the `jit.gl.pix`, the
`route`, the dials, the bypass switch, and the panel.

```text
 codebox_*.gen  ──┐
                  ├──>  build_patcher.py  ──>  f_name.maxpat
 definition.py  ──┘
```

## 5. Look

Looking answers what no test can: range, default, feel, and whether a dial is worth turning. You open
the module in a Vsynth patch and play it. Whatever you change goes back into the codebox or definition,
and the checks run again.

Don't leave a change in the patch alone, because the next build overwrites it. A patch that disagrees
with its definition has **drifted**, and `build/drift.py` reports it. For controls you've moved or
restyled, save the patch and run `build/capture.py`, which writes them into the definition's
`overrides` block.

```text
 definition.py  ──  build_patcher.py  ──>  f_name.maxpat
       ^                                        │  you move a dial, and save
       └──────────────  capture.py  <───────────┘
```

## 6. Finish

A module that works still isn't finished until someone else can find it and learn it. It needs a help
patch, a reference doc, a menu entry, credits, and so on. **Preflight** (`build/preflight.py`) checks
that list for one module and says what's missing.

## Where things are kept

Everything about a module is written into the repository, because work often spans many sessions, much
of it done with an AI agent that does not remember the last one.

| Folder or file | What's in it |
|---|---|
| `ideas/` | Notes on things I might make |
| `.specify/<module>/` | The spec, plan, and task list; the task list records who observed what |
| `src/` | The codeboxes and definitions |
| `tests/` | The checks |
| `build/` | The scripts that turn `src/` into `package/` |
| `package/` | The finished modules, which is what you install |
| `docs/` | The manuals, including a reference page per module |
| `.specify/gates.md` | What is blocked or parked, and who decides |
| `HANDOFF.md` | Where the last session stopped |

One habit matters more than the files: a claim says where it comes from. "Benched" points at a log,
"looks right" says who looked and when.

To see one module's whole trail, look at `f_gs`, which grows spots, worms, and mazes out of a simulated
chemical reaction (Gray-Scott reaction-diffusion): the
[idea note](https://github.com/mttfshr/f_/blob/main/ideas/f_gs.md), the
[spec](https://github.com/mttfshr/f_/blob/main/.specify/stable/f_gs/spec.md), the
[task list](https://github.com/mttfshr/f_/blob/main/.specify/stable/f_gs/tasks.md), and the
[reference page](https://github.com/mttfshr/f_/blob/main/docs/f-reference/f_gs.md). The
[credits](../../package/credits.md) say what follows other people's work, what license that's under,
and what was cited from memory.

## Next

- [Build a module, from idea to finished](development-flow.md): the same stages, hands on
- [Set up a development environment](dev-environment.md)
- [Where to find a module's documentation](documentation-trail.md)
- [tests/README.md](../../tests/README.md): the mirror and bench in detail
- [build/spec.md](../../build/spec.md): every definition key

If something here didn't make sense, please [open an issue](https://github.com/mttfshr/f_/issues) and
tell me where you got lost.
