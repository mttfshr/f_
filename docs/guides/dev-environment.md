# Set up a development environment for f_ style modules

This sets up what you need to build your own modules the way `f_` builds them. A module is **not**
patched by hand: you write the shader and a definition file, and a script generates the `.maxpat`.

Finish the [install guide](install.md) first, using the Git route.

There are two ways to work. **What you need** and **The agent skills** apply to both.

- **Work on `f_`** (change its modules or add to them): follow [Get the repository](#get-the-repository).
- **Start your own library** with the same build tooling: follow [Start your own library](#start-your-own-library).

## What you need

| Tool | Used for |
|---|---|
| Max 9 and Vsynth | Running the modules and the GPU tests |
| Git | Versioning |
| Python 3 from [Homebrew](https://brew.sh) | The build scripts (`build/py.sh` looks in `/opt/homebrew/bin` first) |
| [uv](https://docs.astral.sh/uv/) | Running tests with NumPy without installing it system-wide |
| Claude Code, optional | The agent workflow in the [next guide](development-flow.md) |

```bash
brew install git python uv
```

## Get the repository

Fork `mttfshr/f_` on GitHub if you want to keep your own changes, clone it, and link `package/` into
Max as in the install guide. With the link in place, a module you build appears in Max after a restart.

Run the following commands from the repository root.

## Layout

| Folder | What is in it |
|---|---|
| `src/<module>/` | `definition.py` and `codebox_*.gen`: the source of a module |
| `build/` | `build_patcher.py` and the generators; the schema is in [build/spec.md](../../build/spec.md) |
| `package/` | What Max loads: patchers, help, examples, JavaScript |
| `tests/` | NumPy tests and the Max test bench; see [tests/README.md](../../tests/README.md) |
| `.specify/` | Specs, plans, task lists, open decisions |
| `ideas/`, `docs/` | Research notes and reference docs |

How the folders feed each other:

```text
src/<module>/  ──  build/  ──>  package/  ──  symlink  ──>  Max's Packages folder
     │
     └──  tests/  (the same codebox, checked in NumPy and in Max)
```

## Check the setup

Each command reads or tests; none of them needs Max.

Check one module's patcher against its definition:

```bash
build/py.sh build/drift.py -v f_blend
```

Run one test file:

```bash
tests/run.sh -q tests/toolchain/test_gpu_sim.py
```

`tests/check.sh quick` runs the whole offline suite.

## The test bench (needs Max)

The bench runs your codebox on the GPU and compares it with a NumPy version.

1. Open `tests/bench/bench.maxpat` in Max and leave it open. Do not edit or save it.
2. Run one bench file:

```bash
tests/bench.sh -q tests/modules/blend/bench_blend.py
```

Keep Max in the foreground while it runs. The bench talks to Python over UDP ports 7471 and 7472.
If Max is not in `/Applications/Max.app`, set `MAX_APP` to its path.

## The agent skills (optional)

The conventions are written down as agent skills. Install them with
[APM](https://microsoft.github.io/apm/), the Agent Package Manager:

```bash
brew install apm
```

The repository's `apm.yml` lists what to install, so from the root of your `f_` clone run:

```bash
apm install
```

| Package | What it gives you |
|---|---|
| `spec-workflow` | Constitution, spec, clarify, plan, tasks, analyze, implement |
| `session-hygiene` | Debugging, verification and end-of-session routines |
| `max-msp` | What works in `jit.gl.pix` and `gen~` codeboxes, and writing `.maxpat` files |
| `f-library` | `f_` module, help patch, bench test and preflight conventions |

The skills land in `.claude/skills/`, for this project only. That folder, APM's downloads in
`apm_modules/` and its `apm.lock.yaml` are ignored by Git. To get newer versions later:

```bash
apm update
```

They are useful to read even if you don't use an agent: `vsynth-bpatcher` is the module conventions,
`jit-gen-codebox` is what does and doesn't work in a `jit.gl.pix` codebox.

## If you fork

- `CLAUDE.md` holds the maintainer's personal working rules (when to stop, how to commit, when tests
  may run). Read it and replace those with yours.
- `.claude/local/` holds `f_`-only additions to the skills.
- `package/` and `src/` are CC BY-NC 4.0, and some files have other terms: read
  [LICENSE.md](../../LICENSE.md) and `package/license.md` before you redistribute anything.

## Start your own library

You don't need a fork. Your library is its own repository that borrows `f_`'s build script and test
tools. The install guide already put a copy of `f_` in `~/f_` to borrow from.

The steps below use `mylib` for the library and `my_` for its module names. Pick your own.

```bash
mkdir -p ~/mylib/{build,src,tests/modules,package/patchers,package/javascript}
```

```bash
cd ~/mylib && git init
```

Copy the builder:

```bash
cp ~/f_/build/{py.sh,build_patcher.py,layout.py,arrange.py,skin.py,cords.py,check_cords.py} build/
```

Copy the test runner, its libraries, the bench and the test template:

```bash
cp -R ~/f_/tests/{run.sh,py.sh,_log.sh,lib,bench,templates} tests/
```

Copy the bypass switch that generated modules load:

```bash
cp ~/f_/package/javascript/bypass_toggle.js package/javascript/
```

Keep test output out of Git:

```bash
printf '__pycache__/\ntests/logs/\ntests/jobs/\ntests/.state/\ntests/bench/job_*\ntests/bench/mjob_*\n' > .gitignore
```

Tell Max about the package by saving this as `package/package-info.json`:

```json
{
    "name": "mylib",
    "version": "0.1.0",
    "author": "Your name",
    "description": "My Vsynth modules. Requires the Vsynth package."
}
```

Link it into Max:

```bash
ln -s ~/mylib/package "$HOME/Documents/Max 9/Packages/mylib"
```

Now do [Part 1 of the tutorial](development-flow.md#part-1-a-module-by-hand) in `~/mylib`, with
`my_` wherever it says `f_`. Stop after **Build and look**: preflight and the clean-up steps belong
to the `f_` repository.

What to know:

- **What was tried:** in an empty folder, the builder made the tutorial's module. The mirror test,
  the bench and loading the module in Max from a fresh library have not been tried with the scripts
  listed above.
- **Bench files:** `tests/bench.sh` keeps a list of `f_`'s own bench files, so it isn't copied. Run a
  bench file of yours with `tests/py.sh path/to/bench_file.py`, with `bench.maxpat` open.
- **Not copied:** the module menu, launcher, preflight and drift check are written around `f_`'s
  layout. Borrow them when you want them.
- **With `f_` also installed:** both packages then hold a `bypass_toggle.js`, and Max may warn about
  the duplicate file name.
- **Licenses:** `build/`, `tests/` and `bypass_toggle.js` are MIT, so you can use them in a library
  under any terms. Keep the notice with them: copy `~/f_/LICENSE.md`'s MIT section for `build/` and
  `tests/`; the script carries its own. The rest of `package/` and `src/` is not MIT. See
  [LICENSE.md](../../LICENSE.md).
- **Agent skills:** copy `~/f_/apm.yml`, change its `name`, and run `apm install`. The Max skills are
  general; the `f-library` ones describe `f_`'s layout and names, so tell the agent yours or drop
  that package.
