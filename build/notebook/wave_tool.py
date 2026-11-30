#!/usr/bin/env python3
"""
wave_tool.py -- run folders for omp fan-out waves that propose notebook cells (contract section 6).

    build/py.sh build/notebook/wave_tool.py setup RUN_DIR [--units a,b,c | --all] [--wave NAME]
    uv run --no-project --with numpy --with pillow python3 build/notebook/wave_tool.py report RUN_DIR [--pyodide]
    build/py.sh build/notebook/wave_tool.py show RUN_DIR UNIT          # failing lines of one unit, for a relay
    build/py.sh build/notebook/wave_tool.py apply RUN_DIR UNIT...      # copy passed proposals into build/notebook/cells/

setup: read-only snapshot of the repo (git archive HEAD of the paths a cell needs), one hard-wrapped brief per unit in
RUN_DIR/briefs/, RUN_DIR/RUN.md (the paste-in prompt). report: runs check_cell on every proposal and renders
RUN_DIR/REPORT.md (script-written, one block per unit). Workers propose files as text in RUN_DIR/proposals/<id>/ and
never touch the repo; apply is a separate, deliberate step. cgl and ks are not units (they are the worked examples).
"""
import argparse
import ast
import json
import re
import shutil
import subprocess
import sys
import textwrap
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parent.parent
SNAPSHOT_PATHS = ["tests/lib", "tests/modules", "build/notebook", "build/export_notebook.py", "ideas", "docs/f-reference"]
UV = "uv run --no-project --with numpy --with pillow python3"


def wrap(text, width=100):
    """Reflow prose to `width` columns (omp's file reader cuts lines at about 768 characters). Fenced blocks, tables,
    headers and indented code are kept as they are; consecutive plain lines and bullet continuations are joined first."""
    out, fence, buf, ind = [], False, [], ""

    def flush():
        nonlocal buf, ind
        if buf:
            t = " ".join(x.strip() for x in buf)
            out.extend(textwrap.wrap(t, width, initial_indent=ind, subsequent_indent=" " * len(ind),
                                     break_on_hyphens=False, break_long_words=False) or [""])
        buf, ind = [], ""

    for line in text.split("\n"):
        if line.startswith("```"):
            flush()
            fence = not fence
            out.append(line)
        elif fence:
            out.append(line)
        elif not line.strip():
            flush()
            out.append("")
        elif line.startswith(("#", "|", "    ")):
            flush()
            out.append(line)
        elif re.match(r"\s*([-*] |\d+\. )", line):
            flush()
            ind = re.match(r"(\s*(?:[-*] |\d+\. ))", line).group(1)
            buf = [line[len(ind):]]
        else:
            buf.append(line)
    flush()
    return "\n".join(out)


def units():
    return json.loads((HERE / "units.json").read_text())


def mirror_files(u):
    if u.get("mirrors"):
        return [REPO / "tests/modules" / m for m in u["mirrors"]]
    return sorted(p for p in (REPO / "tests/modules" / u["id"]).glob("*_mirror.py") if not p.name.startswith("test_"))


def resolve_ref(u):
    d = REPO / "docs/f-reference"
    for c in [u.get("ref"), f"f_{u['id']}", f"f_vf_{u['id']}", f"f_tf_{u['id']}"]:
        if c and (d / f"{c}.md").exists():
            return c
    return None


def resolve_note(u):
    for c in [u.get("note"), f"f_{u['id']}"]:
        if c and (REPO / "ideas" / f"{c}.md").exists():
            return c
    return None


def signatures(path):
    tree = ast.parse(path.read_text(encoding="utf-8"))
    out = []
    for n in tree.body:
        if isinstance(n, ast.FunctionDef) and not n.name.startswith("_"):
            doc = (ast.get_docstring(n) or "").split("\n")[0][:110]
            out.append(f"{n.name}({ast.unparse(n.args)[:170]})" + (f"  # {doc}" if doc else ""))
        elif isinstance(n, ast.ClassDef):
            out.append(f"class {n.name}")
    return out


CLASS_GUIDE = {
    "S": "Class S, a time-stepping simulation. init builds the seeded state; step advances it (several mirror steps\n"
         "per displayed frame if the pattern would otherwise crawl, as the ks example does with a `steps` param);\n"
         "render displays it. Set reseed true. If the pattern starts faint, say so in the controls text.",
    "F": "Class F, a feedback processor: it needs an input and keeps its own previous output in the state. Default the\n"
         "input source to `moving`. step does the work and stores the new output; render converts it for display.",
    "P": "Class P, a stateless per-frame processor: state is None, step is omitted, render does all the work from\n"
         "ctx.src. Offer the sources that show the module best (bars shows color, rings shows geometry). Most\n"
         "processor modules have bypass parameters: do not offer bypass as a control.",
    "G": "Class G, a stateless generator: no inputs, state is None. If the module has no time, the cell is just its\n"
         "sliders; where a parameter can animate, you may advance it with ctx.t (say so in the controls text).",
}


def brief(u):
    mirrors = mirror_files(u)
    ref, note = resolve_ref(u), resolve_note(u)
    cards = []
    for m in mirrors:
        cards.append(f"Mirror file: snapshot/tests/modules/{m.relative_to(REPO / 'tests/modules')}\n```\n" + "\n".join(signatures(m)) + "\n```")
    head = f"""# Brief: build the notebook cell `{u['id']}`

You are writing ONE live notebook cell for the f_ project: a small Python adapter plus a JSON definition that
steps a NumPy mirror (tested reference math for a Max/Jitter module) in the browser. You write two files and a
notes file as text into your own folder. You change nothing else. Setup is already done; do not re-run it.

## Your unit
- id: `{u['id']}`   class: {u['cls']}   suggested size: {u['size']}   suggested inputs: {u['inputs']}
- Reference doc (claims to check against the mirror, it can be stale): {('snapshot/docs/f-reference/' + ref + '.md') if ref else 'none found'}
- Idea note (dated, header and status only): {('snapshot/ideas/' + note + '.md') if note else 'none found'}
- Facts from the architect. These are CLAIMS to verify against the mirror source, not facts:
  {u['hint']}

{chr(10).join(cards)}

{CLASS_GUIDE[u['cls']]}
"""
    return head


BRIEF_COMMON = """
## What you write (exactly these three files, nowhere else)
Folder: `{RUN}/proposals/{ID}/`
- `{ID}.py`: the adapter. `{ID}.json`: the cell definition (schema below). `notes.md`: at most 15 lines with
  these headings: Mirror functions used / Defaults chosen and why / Unsure / Unread / Cost guess.
- Scratch files and probes go in `{RUN}/scratch/{ID}/`, never anywhere else. The shell's current directory
  is not the repo: give every path in full.

## The adapter contract
Read `snapshot/.specify/notebook/contract.md` if present, otherwise this summary is enough. The adapter is a Python
module `{ID}.py` that imports the mirror UNMODIFIED by its plain module name (flat bundle: `import ks_mirror as m`,
`from gpu_sim import texture`). Mirrors are tested math: never edit one, never copy its code; a mirror bug or a
doubt goes in notes.md under Unsure, with the line you read.

```python
def init(ctx):          # -> state (any object; None if stateless)
def step(state, ctx):   # -> state (optional; omit for stateless cells)
def render(state, ctx):  # -> numpy uint8 array (ctx.n, ctx.n, 3), C-contiguous
def info(state, ctx):   # -> str, optional one-line readout
```

`ctx` fields: `ctx.n` (square size), `ctx.params` (dict, already clamped), `ctx.fixed` (the JSON `fixed` dict),
`ctx.seed` (int; init must be deterministic in it), `ctx.t` (frame counter since reset), `ctx.src` (float32
`(n, n, 4)` texture [y, x] from the selected input, or None), `ctx.src2` (second input if the JSON asks for one),
`ctx.event` (None, or a button id for one frame), `ctx.viz` (display helpers).

`ctx.viz` helpers (each returns uint8 (h, w, 3)): `tex_to_rgb(t)` clips RGB of an RGBA/RGB float texture;
`scalar_to_rgb(a, lo, hi)`; `signed_to_rgb(a, scale)`; `vec_to_rgb(t, gain)` for an f_vecfield texture (R, G are
v * 0.5 + 0.5); `tensor_to_rgb(t, packed)` for an f_tensor texture. Mirror textures are float32 `(h, w, 4)` indexed
[y, x]; `tests/lib/gpu_sim.py` has `texture(h, w)` and `grid(h, w)`.

Input sources (the runtime builds them; you only name them in the JSON): kind `image`: bars, rings, noise, moving,
gradient. kind `vecfield`: swirl, shear, uniform, curlnoise, moving. kind `scalar`: blobs, ramp, noise. kind
`tensor`: rings, noise (made by the tf_tensormap mirror, outlet 0). For a second input add `"second": {{"kind": ..,
"default": ..}}` inside `inputs`; it arrives as `ctx.src2`. If a mirror wants a tensor outlet 1 (packed) or other
derived data, compute it in the adapter by calling the tf_tensormap mirror (`import tf_tensormap_mirror as tm`;
`tm.stage_c(...)` returns (outlet0, outlet1)); the export bundles what the adapter imports.

Adapter rules (a script enforces them): imports only numpy, math, dataclasses, functools, typing, files from the
mirror folders, viz, sources; no open, eval, exec, os, sys, subprocess, print in step/render; render returns
uint8 exactly (n, n, 3); the state must stay finite for 60+ frames at every parameter extreme.

## The JSON (`{ID}.json`), all fields
```json
{{
  "id": "{ID}", "title": "f_xxx: short name (NumPy mirror)", "module": "f_xxx", "class": "{CLS}",
  "adapter": "{ID}.py", "size": 256,
  "params": {{
    "name": {{"label": "name", "default": 0.5, "min": 0.0, "max": 1.0, "step": 0.01}},
    "view": {{"label": "view", "type": "choice", "options": ["a", "b"], "default": "a"}}
  }},
  "fixed": {{}}, "inputs": null,
  "reseed": false, "buttons": [{{"id": "strike", "label": "Strike"}}],
  "note": "ideas slug, optional", "reference": "docs/f-reference slug, optional (at least one of the two)",
  "blurb": "One or two plain sentences saying what the module does (20 to 300 characters).",
  "controls": ["one bullet per param, per button and for the input select: what it does"],
  "status": "proposed"
}}
```
`inputs` is null or `{{"kind": "image", "sources": ["bars", "rings"], "default": "bars"}}`. `size` is 128, 192 or 256.
At most 8 params: pick the ones that change the picture most, from the mirror's own parameters; default
values come from the mirror (a Params dataclass or function defaults); say in notes.md why you chose them.
Delete keys you do not use (buttons, reseed). Never offer a bypass parameter as a control (any class).
`info` is optional: write it only if it shows a real number from the state, otherwise omit it. US spelling. The text says what the module does, never that the cell
is identical to or bit-exact with the Max patch (the page already says it is a NumPy mirror, not the patch).

## Working loop
1. Read the mirror file, and the reference doc only for what the mirror leaves open. Do not read other modules.
2. Look at the two worked examples below (a simulation) and write your files.
3. Run the check (at most 3 times; the third failure means stop and explain in notes.md):
```
cd {RUN}/scratch && PYTHONDONTWRITEBYTECODE=1 {UV} {RUN}/snapshot/build/notebook/check_cell.py {ID} --run-dir {RUN}/proposals --out {RUN}/check --count-attempts --n 20
```
It prints PASS / WARN / FAIL lines. Fix every FAIL. A WARN "slow" means over 60 ms per frame natively at your size:
use a smaller size (128) or fewer mirror steps per frame. A WARN "no visible effect" means a slider does nothing
at the start of a run: check whether it matters later (slow simulations), whether it only selects what other
controls change (then give those controls non-neutral defaults so the cell shows something at load), or drop it. Your only commands are that
check line, reading files, and writing your three files. Do not run setup, git, or any other script.
4. If the mirror cannot make a picture at all (no state init, a stage that needs a file, a render that is not
mirrored), write notes.md saying so and a JSON with `"status": "parked"` plus `"parked_reason"`; no adapter needed.

Rules again: the mirror is never edited; your only writes are your folder and scratch; an empty or parked result is
valid; unsure goes in notes.md; do not guess a parameter range the mirror or doc does not support.
"""


def examples():
    cg = (HERE / "cells/ks.py").read_text()
    cj = (HERE / "cells/ks.json").read_text()
    return f"""
## Worked example (class S, the ks cell, already accepted)
`ks.py`:
```python
{cg.rstrip()}
```
`ks.json`:
```json
{cj.rstrip()}
```
"""


def make_brief(u, run):
    body = brief(u) + BRIEF_COMMON.format(RUN=run, ID=u["id"], CLS=u["cls"], UV=UV) + examples()
    return wrap(body)


def cmd_setup(a):
    run = Path(a.run_dir).resolve()
    if run.exists() and any(run.iterdir()):
        sys.exit(f"{run} is not empty")
    if str(run).startswith(str(REPO) + "/"):
        sys.exit("the run folder must be outside the repo")
    us = units()
    if a.units:
        want = a.units.split(",")
        missing = [w for w in want if w not in {u["id"] for u in us}]
        if missing:
            sys.exit("unknown units: " + ",".join(missing))
        byid = {u["id"]: u for u in us}
        us = [byid[w] for w in want]  # the given order is the order the lead runs them in
    elif not a.all:
        sys.exit("give --units a,b or --all")
    for d in ("snapshot", "proposals", "briefs", "check", "scratch"):
        (run / d).mkdir(parents=True, exist_ok=True)
    arc = subprocess.run(["git", "archive", "HEAD", "--", *SNAPSHOT_PATHS, ".specify/notebook"], cwd=REPO, capture_output=True, check=True)
    subprocess.run(["tar", "-x", "-C", str(run / "snapshot")], input=arc.stdout, check=True)
    # build/notebook comes from the working tree, so the snapshot carries the checker as it is now
    nb = run / "snapshot" / "build" / "notebook"
    shutil.rmtree(nb, ignore_errors=True)
    shutil.copytree(HERE, nb, ignore=shutil.ignore_patterns("__pycache__"))
    sha = subprocess.run(["git", "rev-parse", "HEAD"], cwd=REPO, capture_output=True, text=True).stdout.strip()
    dirty = subprocess.run(["git", "status", "--short"], cwd=REPO, capture_output=True, text=True).stdout.strip()
    (run / "SHA").write_text(sha + "\n" + ("UNCOMMITTED in the repo (not in the snapshot):\n" + dirty + "\n" if dirty else ""))
    for u in us:
        (run / "briefs" / f"{u['id']}.md").write_text(make_brief(u, run) + "\n")
        (run / "proposals" / u["id"]).mkdir(exist_ok=True)
        (run / "scratch" / u["id"]).mkdir(exist_ok=True)
    unresolved = [u["id"] for u in us if not resolve_ref(u) and not resolve_note(u)]
    (run / "UNITS.txt").write_text("\n".join(u["id"] for u in us) + "\n")
    tpl = (HERE / "wave_prompt.md").read_text()
    prompt = tpl.replace("<<RUN>>", str(run)).replace("<<WAVE>>", a.wave or run.name) \
        .replace("<<UNITS>>", " ".join(u["id"] for u in us)).replace("<<N>>", str(len(us))).replace("<<UV>>", UV) \
        .replace("<<REPO_SCRIPTS>>", str(HERE))
    assert "<<" not in prompt, "unfilled marker in the prompt"
    (run / "RUN.md").write_text(wrap(prompt) + "\n")
    subprocess.run(["chmod", "-R", "a-w", str(run / "snapshot")], check=True)
    print(f"{len(us)} units; snapshot at {sha[:7]}" + (" (repo has uncommitted changes, not in the snapshot)" if dirty else ""))
    if unresolved:
        print("units with neither a reference doc nor an idea note (the check will fail them): " + " ".join(unresolved))
    print(f"paste into omp: Read {run}/RUN.md and follow it exactly.")


def run_check(run, uid, pyodide):
    cmd = [*UV.split(), str(HERE / "check_cell.py"), uid, "--run-dir", str(run / "proposals"), "--out", str(run / "check_final"), "--sheet"]
    if pyodide:
        cmd.append("--pyodide")
    r = subprocess.run(cmd, capture_output=True, text=True, cwd=REPO, env={**__import__("os").environ, "PYTHONDONTWRITEBYTECODE": "1"})
    f = run / "check_final" / f"{uid}.json"
    return json.loads(f.read_text()) if f.exists() else {"passed": False, "lines": [{"level": "FAIL", "name": "checker crashed", "detail": (r.stderr or r.stdout)[-300:]}]}


def notes_summary(run, uid):
    p = run / "proposals" / uid / "notes.md"
    if not p.exists():
        return None
    txt = p.read_text()
    m = re.search(r"(?is)^#*\s*\**unsure\**\s*\n(.*?)(?=^#|\Z)", txt, re.M)
    return (m.group(1).strip()[:500] if m else None)


def cmd_report(a):
    run = Path(a.run_dir).resolve()
    ids = [x for x in (run / "UNITS.txt").read_text().split() if x]
    rows, blocks = [], []
    for uid in ids:
        pdir = run / "proposals" / uid
        if not (pdir / f"{uid}.json").exists():
            rows.append((uid, "MISSING", "", "", ""))
            continue
        cj = json.loads((pdir / f"{uid}.json").read_text())
        if cj.get("status") == "parked":
            rows.append((uid, "PARKED", "", "", cj.get("parked_reason", "")[:80]))
            blocks.append(f"### {uid}: parked\n{cj.get('parked_reason', '')}\n")
            continue
        print(f"checking {uid} ...", flush=True)
        res = run_check(run, uid, a.pyodide)
        ms = res.get("ms_native_median", "")
        bad = [l for l in res["lines"] if l["level"] in ("FAIL", "WARN")]
        rows.append((uid, "ok" if res["passed"] else "FAIL", ms, cj.get("size", ""), "; ".join(f"{l['level']} {l['name']}" for l in bad)[:140]))
        b = [f"### {uid}: {'ok' if res['passed'] else 'FAIL'}   size {cj.get('size')}, {ms} ms native" + (f", {res.get('ms_pyodide_median')} ms Pyodide" if res.get("ms_pyodide_median") else ""),
             f"sheet: {run}/check_final/{uid}.png"]
        b += [f"- {l['level']} {l['name']}: {l['detail']}" for l in bad]
        un = notes_summary(run, uid)
        if un:
            b.append(f"worker's Unsure: {un}")
        blocks.append("\n".join(b) + "\n")
    ok = sum(1 for r in rows if r[1] == "ok")
    out = [f"# Wave report: {run.name}", "", f"{ok} of {len(ids)} ok; "
           f"{sum(1 for r in rows if r[1] == 'FAIL')} failed; {sum(1 for r in rows if r[1] == 'PARKED')} parked; "
           f"{sum(1 for r in rows if r[1] == 'MISSING')} missing. Timings are native NumPy at the cell size.", "",
           "| unit | result | ms | size | flags |", "|---|---|---|---|---|"]
    out += [f"| {r[0]} | {r[1]} | {r[2]} | {r[3]} | {r[4]} |" for r in rows]
    out += ["", *blocks]
    (run / "REPORT.md").write_text("\n".join(out) + "\n")
    print(f"{ok} of {len(ids)} ok -> {run}/REPORT.md")


def cmd_show(a):
    run = Path(a.run_dir).resolve()
    f = run / "check_final" / f"{a.unit}.json"
    if not f.exists():
        sys.exit("no check result; run report first")
    for l in json.loads(f.read_text())["lines"]:
        if l["level"] in ("FAIL", "WARN"):
            print(f"{l['level']} {l['name']}: {l['detail']}")


def cmd_apply(a):
    run = Path(a.run_dir).resolve()
    for uid in a.units:
        f = run / "check_final" / f"{uid}.json"
        if not f.exists() or not json.loads(f.read_text())["passed"]:
            print(f"skip {uid}: no passing check in check_final")
            continue
        for ext in (".py", ".json"):
            shutil.copyfile(run / "proposals" / uid / f"{uid}{ext}", HERE / "cells" / f"{uid}{ext}")
        print(f"applied {uid} (status stays proposed)")


def main():
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest="cmd", required=True)
    s = sub.add_parser("setup"); s.add_argument("run_dir"); s.add_argument("--units"); s.add_argument("--all", action="store_true"); s.add_argument("--wave")
    r = sub.add_parser("report"); r.add_argument("run_dir"); r.add_argument("--pyodide", action="store_true")
    w = sub.add_parser("show"); w.add_argument("run_dir"); w.add_argument("unit")
    p = sub.add_parser("apply"); p.add_argument("run_dir"); p.add_argument("units", nargs="+")
    a = ap.parse_args()
    {"setup": cmd_setup, "report": cmd_report, "show": cmd_show, "apply": cmd_apply}[a.cmd](a)


if __name__ == "__main__":
    main()
