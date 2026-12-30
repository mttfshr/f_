# How f_ modules are developed: the concepts

For people who are comfortable patching in Max and want to know why this repository has so many files
that aren't patches. If code and repositories are new to you, read
[Start here if you don't write code](newcomers.md) first.

## Not every module is a `jit.gl.pix`

Many of the picture modules are built around `jit.gl.pix`, and this page mostly follows that kind. Others
work differently: the `f_a_` audio modules are built on `gen~` or `pfft~`, and some modules rely on
scripts or other Max objects.

## The patch is a build product

In most Max projects the `.maxpat` is the thing you edit. Here it is **generated**. A `jit.gl.pix` module
has two kinds of source in `src/<module>/`:

| File | Holds |
|---|---|
| `codebox_*.gen` | The GenExpr code that computes each pixel |
| `definition.py` | Everything else: name, title, inlets, outlets, parameters and their ranges, panel size, where the codebox is |

A script, `build/build_patcher.py`, reads them and writes `package/patchers/<module>.maxpat`: the
`jit.gl.pix`, the `route`, the dials, the bypass switch, the panel.

```
codebox_*.gen  ─┐
                ├─>  build_patcher.py  ─>  f_name.maxpat
definition.py  ─┘
```

Why: thirty controls wired the same way by hand will not stay the same. A generated patch gets the
house conventions for free, a change to them can be applied to every module, and a change to a module
reads as a few lines of text in Git rather than a reshuffled JSON file.

`definition.py` is a Python file, but you can mostly read it as a settings list:

```python
{"name": "amount", "type": "float", "min": 0.0, "max": 1.0, "default": 0.5}
```

That line is a dial, its range, its parameter name and the message that sets it.

### Drift

If you edit a generated patch in Max, the patch and its definition disagree. That is **drift**, and
`build/drift.py` reports it. The fix is to write the change back into the definition. For moving or
restyling controls, `build/capture.py` does that for you: tune it in Max, save, capture. Those
hand-tuned values live in the definition's `overrides` block.

## A pix codebox is a function of one pixel

A `jit.gl.pix` codebox runs once for every output pixel, on the GPU. It reads its input textures and
Params and returns one color. It has no memory of its neighbors' results, and nothing to print. When
it is wrong you usually get black, or a picture that is nearly right.

It is also not ordinary programming: some things fail silently. The `jit-gen-codebox` skill is the
running list of what we have found.

## Three questions, asked separately

Looking at a patch tests everything at once. If it looks wrong, is the math wrong, is the GPU doing
something unexpected, or is it just not a good idea? `f_` asks these one at a time, cheapest first.
The project calls them **verification tiers**, and the slogan is *numbers before eyes*.

| Tier | Question | Tool | Needs Max |
|---|---|---|---|
| 1 | Is the math right? | Mirror | No |
| 2 | Does the GPU do the same thing? | Bench | Yes |
| 3 | Is it any good? | You, looking | Yes |

### Mirror

A **mirror** is a second copy of the codebox's math written in Python with NumPy, a library that does
arithmetic on whole grids of numbers. An image is a grid of numbers, so the mirror can compute the
same picture the shader should, on the CPU, where you can inspect any value.

A mirror alone proves little: it can repeat your mistake. So it is checked against something
**independent**: a formula with a known answer, a symmetry that has to hold, a case you can work out
by hand. "At angle 0 and 270 the angled split must equal the plain four-way split" is such a check.

### Bench

The **test bench** is a Max patch (`tests/bench/bench.maxpat`) that Python drives. It loads your real
codebox file, runs it on the GPU with known inputs and Params, reads the pixels back and compares them
with the mirror. You leave it open and don't touch it.

It catches what only happens on the GPU: code that doesn't compile, sampling at texture edges,
precision. It can also time a codebox, to check what it costs per frame.

A passing bench means "for these inputs, the GPU matched". It says nothing about inputs you didn't
feed it.

### Looking

Range, default, feel, whether the knob does something worth turning: no test answers these. You open
the built module in a Vsynth patch and judge it. Whatever you change goes back into the codebox or
definition, and the first two tiers run again.

Not every module needs all three. A trivial one can skip the mirror, as long as the task list says so
and why.

## Other checks you will meet

| Name | What it checks |
|---|---|
| **Contract tests** | The wiring: every message reaches a control and a Param, no Param is undriven. One runs without Max; another loads each module in Vsynth's render context |
| **Preflight** | The finishing list for one module: help patch, reference doc, menu entry, credits and so on |

## The paper trail

Work often spans many sessions, much of it done with an AI agent that does not remember the last one.
So the state is written into the repository.

| File | Answers |
|---|---|
| `ideas/*.md` | What might be worth making |
| `.specify/<module>/spec.md` | What this module is for, and how we'll know it works |
| `.specify/<module>/plan.md` | How it will be built |
| `.specify/<module>/tasks.md` | What is done, and who observed what |
| `.specify/gates.md` | What is blocked or parked, and who decides |
| `HANDOFF.md` | Where the last session stopped |
| `docs/f-reference/<module>.md` | How the finished module works |

[Where to find a module's documentation](documentation-trail.md) follows these through a module's life.

One habit matters more than the files: a claim says where it comes from. "Benched" points at a log,
"looks right" says who looked and when.

## Next

- [Build a module, from idea to finished](development-flow.md): these concepts, hands on
- [Set up a development environment](dev-environment.md)
- [tests/README.md](../../tests/README.md): the mirror and bench in detail
- [build/spec.md](../../build/spec.md): every definition key
