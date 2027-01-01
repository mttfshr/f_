#!/opt/homebrew/bin/python3.13
"""
export_notebook.py -- export the public "open notebook" content for the mattfisher.io /f/ section.

Public by intent (Matt, 2026-11-29): ideas/*.md and docs/f-reference/*.md; docs/guides/*.md added
2026-12-20 (Matt). No other notes are published (not HANDOFF.md, .specify/, gates.md, the README Demos
table); a guide's link to a repo file that is not published goes to it on GitHub.

Writes to build/notebook_out/ (gitignored; regenerate any time):
    manifest.json       one entry per note: kind, slug, path, title, summary, status_emoji, status_text
    notes/ideas/*.md    copies of the notes
    notes/reference/*.md
    notes/guides/*.md   the newcomer guides, listed in GUIDES order
    mirror/*.py         flat, importable bundle for Pyodide: the union of every cell's closure (adapter, mirrors,
                        tests/lib files, build/notebook/runtime files); see build/notebook/ and .specify/notebook/contract.md
    map.html            build/generate_idea_map.py's map, linked to the published notes (/f/map.html on the site); it
                        takes placements from .specify/axis_placements.toml and whether a spec is open from .specify/
    cells.json          cell id -> the cell's JSON (build/notebook/cells/<id>.json) plus generated `bundle` (flat file list)
    listed.json         modules with no "seen" cell (name, description, patcher): listed on the site without a demo
    status.html         the DASHBOARD.html review view (build/generate_dashboard.py, regenerated here) as a body fragment
                        for the site's /f/status page: no <style> or <script> (the site supplies both), header/nav/main
                        renamed to divs, repo-relative links rewritten (public notes link into /f/, other paths become
                        plain text)

The site copies this directory at site build time (mattfisher.io: scripts/sync-f-notebook.mjs).

Usage:
    build/py.sh build/export_notebook.py            # write build/notebook_out/
    build/py.sh build/export_notebook.py --check    # exit 1 if a mirror file or cell source is missing
"""

import html
import json
import re
import shutil
import subprocess
import sys
from pathlib import Path

import ideas_header

REPO_ROOT = Path(__file__).parent.parent
OUT = REPO_ROOT / "build" / "notebook_out"

SOURCES = [
    ("ideas", REPO_ROOT / "ideas"),
    ("reference", REPO_ROOT / "docs" / "f-reference"),
    ("guides", REPO_ROOT / "docs" / "guides"),
]

# The site lists the guides in this order with these lines; a guide not named here follows, with its first paragraph.
GUIDES = {
    "overview": "What it is, how it started and where it's going.",
    "newcomers": "A tour of the repository and how modules get made.",
    "install": "Vsynth first, then f_ from GitHub.",
    "method": "How a module goes from idea to finished, working with AI and specs.",
    "concepts": "Definitions, mirrors and the bench, for people who already patch in Max.",
    "dev-environment": "Set up to work on f_, or to start your own library.",
    "development-flow": "Build a module by hand, then see the same steps with an agent and its skills.",
    "documentation-trail": "From idea note to help patch.",
}
# The site groups the guides under these headings; a guide not named here goes under Development.
GUIDE_SECTIONS = {"overview": "Overview", "newcomers": "Overview", "method": "Overview", "install": "Quickstart"}
REPO_URL = "https://github.com/mttfshr/f_/blob/main/"
RAW_URL = "https://raw.githubusercontent.com/mttfshr/f_/main/"    # images: the file itself, not its page


def link_to_repo(text, source):
    """A guide's relative links to files the site does not publish become GitHub links; links to published
    notes stay relative, for the site to rewrite."""
    published = [src.resolve() for _, src in SOURCES]

    def fix(m):
        href = m.group(2)
        if re.match(r"(https?:|mailto:|#|/)", href):
            return m.group(0)
        path, _, anchor = href.partition("#")
        target = (source.parent / path).resolve()
        if target.suffix == ".md" and target.parent in published and target.exists():
            return m.group(0)
        if not target.exists() or not target.is_relative_to(REPO_ROOT.resolve()):
            return m.group(0)
        image = target.suffix.lower() in (".png", ".jpg", ".jpeg", ".gif", ".svg")
        url = (RAW_URL if image else REPO_URL) + target.relative_to(REPO_ROOT.resolve()).as_posix() + (f"#{anchor}" if anchor else "")
        return f"[{m.group(1)}]({url})"

    return re.sub(r"\[([^\]]+)\]\(([^)\s]+)\)", fix, text)

NB = REPO_ROOT / "build" / "notebook"
CELLS_DIR = NB / "cells"
RUNTIME_DIR = NB / "runtime"
BASE_RUNTIME = ["cellrun", "viz"]  # every cell; sources joins when a cell has inputs
CELL_STATUSES = ("proposed", "checked", "seen", "parked")


def file_index():
    """Module stem -> path for everything a bundle may contain: runtime, adapters, tests/lib, mirrors."""
    idx = {}
    for d in [REPO_ROOT / "tests" / "lib", *sorted((REPO_ROOT / "tests" / "modules").glob("*")), RUNTIME_DIR, CELLS_DIR]:
        if not d.is_dir():
            continue
        for p in sorted(d.glob("*.py")):
            if p.name.startswith(("test_", "bench_")):
                continue
            if p.stem in idx and idx[p.stem] != p:
                raise SystemExit(f"two files named {p.name}: {idx[p.stem]} and {p}")
            idx[p.stem] = p
    return idx


def imports_of(path):
    import ast
    names = set()
    for node in ast.walk(ast.parse(path.read_text(encoding="utf-8"))):
        if isinstance(node, ast.Import):
            names.update(a.name.split(".")[0] for a in node.names)
        elif isinstance(node, ast.ImportFrom) and node.module and node.level == 0:
            names.add(node.module.split(".")[0])
    return names


def closure(roots, idx):
    """Transitive imports among files in idx (anything else, such as numpy or math, is not bundled)."""
    seen, todo = {}, list(roots)
    while todo:
        stem = todo.pop()
        if stem in seen or stem not in idx:
            continue
        seen[stem] = idx[stem]
        todo.extend(imports_of(idx[stem]))
    return seen


def scene_names():
    """Names in build/notebook/runtime/scenes.py SCENES, read without importing it (it needs numpy)."""
    import ast
    for node in ast.parse((RUNTIME_DIR / "scenes.py").read_text(encoding="utf-8")).body:
        if isinstance(node, ast.Assign) and node.targets[0].id == "SCENES":
            return [e.id for e in node.value.generators[0].iter.elts]
    raise SystemExit("scenes.py: no SCENES")


def menu_places():
    """{module (no f_): (menu, display, kinds, order, section)} placed as the menu bar places it (src/f_menubar/bar.py,
    LAUNCH_ONLY included), so the site groups cells the way the Max menu bar does. Display names and vecfield / tensor
    marks come from src/f_modules/menu.py, with bar.py's own names over them. A module in neither list gets no entry."""
    import importlib.util

    def load(name, rel):
        spec = importlib.util.spec_from_file_location(name, REPO_ROOT / rel)
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        return mod

    menu, bar = load("f_menu", "src/f_modules/menu.py"), load("f_bar", "src/f_menubar/bar.py")
    known = {mod: (display, list(kinds)) for _, items in menu.CATEGORIES for display, mod, kinds in items}
    name = lambda m: bar.NAMES.get(m) or bar.LAUNCH_NAMES.get(m) or known.get(m, (m, []))[0]
    sections = [[top, sec, mods.split()] for top, rows in bar.MENUS for sec, mods in rows]
    for (tab, sec), mods in bar.LAUNCH_ONLY.items():
        found = next((x for x in sections if x[0] == tab and x[1] == sec), None)
        if found:
            found[2] += mods.split()
        else:                                   # a section the bar does not have goes at the end of its menu
            last = max(i for i, x in enumerate(sections) if x[0] == tab)
            sections.insert(last + 1, [tab, sec, mods.split()])
    out = {}
    for si, (top, sec, mods) in enumerate(sections):
        if not sec.startswith("\u24c9 "):            # bar.py's rule: names sorted, except the tensor pipeline sections
            mods = sorted(mods, key=lambda m: name(m).lower())
        for i, m in enumerate(mods):
            out[m] = (top, name(m), known.get(m, (m, []))[1], si * 100 + i, sec)
    return out


def menu_entry(places, module):
    pl = places.get(module[2:])
    if not pl:
        return {"category": "Not in the menu", "section": "", "display": module[2:], "kinds": [], "order": 9999}
    return {"category": pl[0], "section": pl[4], "display": pl[1], "kinds": pl[2], "order": pl[3]}


def readme_descriptions():
    """{module (with f_): one-line description} from the README Patches table (the same table generate_launch.py
    reads). A leading status marker ("⚠ Paused." and the like) is dropped: it is for the repo, not the site."""
    out, on = {}, False
    for line in (REPO_ROOT / "README.md").read_text(encoding="utf-8").splitlines():
        if line.startswith("## "):
            on = line.strip() == "## Patches"
            continue
        m = re.match(r"\|\s*`(f_[a-z0-9_]+)`\s*\|\s*(.+?)\s*\|\s*$", line) if on else None
        if m:
            d = re.sub(r"^⚠ [A-Za-z ]+\.\s*", "", m.group(2)).replace("`", "")
            # clauses that report the repo's verification state ("seen live ...", "not yet confirmed") are dropped too
            d = re.sub(r"[;,] [^;,]*\b(seen live|confirmed|benched|documented)\b[^;]*$", "", d)
            out[m.group(1)] = d
    return out


def listed_modules(cells, entries):
    """Modules with no published ("seen") cell, so the site's Mirrors list can still show them, without a demo.
    The set is the README Patches table minus rows marked Paused."""
    places, descs = menu_places(), readme_descriptions()
    paused = {m.group(1) for m in re.finditer(r"^\|\s*`(f_\w+)`\s*\|\s*⚠ Paused", (REPO_ROOT / "README.md").read_text(encoding="utf-8"), re.M)}
    seen = {c["module"] for c in cells.values() if c.get("status") == "seen"}
    refs = {e["slug"] for e in entries if e["kind"] == "reference"}
    out = []
    for module in sorted(set(descs) - seen - paused):
        patcher = f"package/patchers/{module}.maxpat"
        if not (REPO_ROOT / patcher).exists():
            continue
        out.append({"module": module, "desc": descs[module], "patcher": patcher,
                    "reference": module if module in refs else None,
                    "menu": menu_entry(places, module)})
    return out


def load_cells(idx):
    """cells.json content: each cells/<id>.json plus a generated flat `bundle` and menu `place`."""
    places = menu_places()
    descs = readme_descriptions()
    cells = {}
    for jp in sorted(CELLS_DIR.glob("*.json")):
        c = json.loads(jp.read_text(encoding="utf-8"))
        if c.get("id") != jp.stem:
            raise SystemExit(f"{jp.name}: id must equal the file name")
        if c.get("status") not in CELL_STATUSES:
            raise SystemExit(f"{jp.name}: status must be one of {CELL_STATUSES}")
        stem = c["adapter"].rsplit(".", 1)[0]
        roots = [stem, *BASE_RUNTIME] + (["sources"] if c.get("inputs") else [])
        kinds = [(c.get("inputs") or {}).get("kind"), ((c.get("inputs") or {}).get("second") or {}).get("kind")]
        if "tensor" in kinds:
            roots.append("tf_tensormap_mirror")
        c["bundle"] = sorted(p.name for p in closure(roots, idx).values())
        inp = c.get("inputs")
        if inp and inp.get("kind") in ("image", "tensor"):    # the menu offers the drawn scenes after the cell's own
            inp["sources"] = list(inp["sources"]) + [s for s in scene_names() if s not in inp["sources"]]
        # Where the cell's sources live in the repo (the site links to them on GitHub): the Max patcher, and the
        # mirror file(s) the adapter imports directly from tests/modules/.
        mirrors = sorted(str(idx[n].relative_to(REPO_ROOT)) for n in imports_of(CELLS_DIR / c["adapter"])
                         if n in idx and idx[n].is_relative_to(REPO_ROOT / "tests" / "modules"))
        own = [m for m in mirrors if m.split("/")[2] == c["module"][2:]]  # not another module's mirror the adapter borrows
        mirrors = own or mirrors
        c["repo"] = {"patcher": f"package/patchers/{c['module']}.maxpat", "mirrors": mirrors}
        c["desc"] = descs.get(c["module"], "")
        c["menu"] = menu_entry(places, c["module"])
        cells[c["id"]] = c
    return cells


EMOJI = "🟢🟡⚪🔵🧰"
META_START = ("_", "**", "---", "|", "#", ">", "- ", "* ", "```", "<", "1.")


def strip_md(s):
    s = re.sub(r"\[([^\]]+)\]\([^)]*\)", r"\1", s)
    s = re.sub(r"[`*]", "", s)
    s = re.sub(r"(?<![A-Za-z0-9])_|(?<!\bf)_(?![A-Za-z0-9])", "", s)  # emphasis underscores only, keep f_cgl and f_
    return re.sub(r"\s+", " ", s).strip()


def without_header(text):
    """The note minus its header block, which a Markdown renderer would show as a rule and stray text."""
    return re.sub(r"\A---\n.*?\n---\n\n?", "", text, flags=re.S) if ideas_header.parse(text) else text


def public_note(text):
    """The copy the site renders: the header becomes one status line under the title."""
    header = ideas_header.parse(text)
    if not header:
        return text
    line = f"{ideas_header.EMOJI[header['status']]} **{header['status']}** (checked {header['checked']}). {header['summary']}"
    body = without_header(text)
    title = re.search(r"^# .*$", body, re.M)
    at = title.end() if title else 0
    return body[:at] + f"\n\n{line}\n" + body[at:]


def idea_map(entries):
    """The idea map as a page of the site: its marks link to the published notes."""
    subprocess.run([str(REPO_ROOT / "build" / "py.sh"), str(REPO_ROOT / "build" / "generate_idea_map.py")],
                   cwd=REPO_ROOT, check=True, stdout=subprocess.DEVNULL)
    text = (REPO_ROOT / "IDEA_MAP.html").read_text(encoding="utf-8")
    site = {"base": "/f/", "pages": sorted(f"{e['kind']}/{e['slug']}" for e in entries)}
    assert text.count("<script>") == 1
    return text.replace("<script>", f"<script>window.F_SITE={json.dumps(site)};</script><script>", 1)


def parse_note(path):
    text = path.read_text(encoding="utf-8")
    header = ideas_header.parse(text, path.name)
    text = without_header(text)
    lines = text.splitlines()
    title = path.stem
    for ln in lines:
        if ln.startswith("# "):
            title = strip_md(ln[2:])
            break
    # Status marker: first emoji status within the first 25 lines, else a "**Status:**" line.
    head = "\n".join(lines[:25])
    emoji = ""
    status_text = ""
    m = re.search(r"Status:\**\s*(.+?)(?:\n\n|$)", head, re.S)
    if m:
        raw = m.group(1)
        emoji = next((c for c in raw[:12] if c in EMOJI), "")
        status_text = strip_md(raw)[:240]
    # Summary: first plain paragraph after the title.
    summary = ""
    after_title = False
    for block in re.split(r"\n\s*\n", text):
        b = block.strip()
        if b.startswith("# "):
            after_title = True
            continue
        if not after_title or not b:
            continue
        if b.startswith(META_START) or len(b) < 40:
            continue
        summary = strip_md(b)
        break
    if len(summary) > 300:
        summary = summary[:297].rsplit(" ", 1)[0] + "..."
    if header:  # the header block is the note's only statement of its state
        emoji, status_text, summary = ideas_header.EMOJI[header["status"]], header["status"], header["summary"]
    return {"title": title, "summary": summary, "status_emoji": emoji, "status_text": status_text}


def build():
    entries = []
    for kind, src in SOURCES:
        for p in sorted(src.glob("*.md")):
            e = parse_note(p)
            e.update({"kind": kind, "slug": p.stem, "path": str(p.relative_to(REPO_ROOT))})
            if kind == "guides":
                order = list(GUIDES).index(p.stem) if p.stem in GUIDES else len(GUIDES)
                e.update({"order": order, "summary": GUIDES.get(p.stem, e["summary"]),
                          "section": GUIDE_SECTIONS.get(p.stem, "Development")})
            entries.append(e)
    return entries


def demo_list(entries):
    """The Max demo patches for the site's /f/demos page: the headings and rows of f_Launch's Lessons tab
    (src/f_demos/demos.py), only those whose patch exists. A module links its reference note if published."""
    import importlib.util
    spec = importlib.util.spec_from_file_location("f_demos", REPO_ROOT / "src" / "f_demos" / "demos.py")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    refs = {e["slug"] for e in entries if e["kind"] == "reference"}
    groups = []
    for column in mod.COLUMNS:
        for heading, intro, rows in column:
            demos = []
            for file, name, desc, modules in rows:
                rel = f"package/examples/f_demo_{file}.maxpat"
                if (REPO_ROOT / rel).exists():
                    demos.append({"file": file, "name": name, "desc": desc, "patcher": REPO_URL + rel,
                                  "modules": [{"name": f"f_{m}", "reference": f"f_{m}" if f"f_{m}" in refs else None}
                                              for m in modules.split()]})
            if demos:
                groups.append({"heading": heading, "intro": intro, "demos": demos})
    return groups


def dashboard_html(entries, cells, listed):
    """Regenerate DASHBOARD.html and return it with repo-relative links made site-safe."""
    subprocess.run([str(REPO_ROOT / "build" / "py.sh"), str(REPO_ROOT / "build" / "generate_dashboard.py")],
                   cwd=REPO_ROOT, check=True, stdout=subprocess.DEVNULL)
    text = (REPO_ROOT / "DASHBOARD.html").read_text(encoding="utf-8")
    known = {(e["kind"], e["slug"]) for e in entries}

    def fix(m):
        href, label = m.group(1), m.group(2)
        if re.match(r"(https?:|mailto:|#|/)", href):
            return m.group(0)
        path = href.split("#")[0]
        stem = Path(path).stem
        if path.startswith("ideas/") and ("ideas", stem) in known:
            return f'<a href="/f/ideas/{stem}.html">{label}</a>'
        if path.startswith("docs/f-reference/") and ("reference", stem) in known:
            return f'<a href="/f/reference/{stem}.html">{label}</a>'
        return f'<span class="nolink" title="{href}">{label}</span>'

    text = re.sub(r'<a href="([^"]*)">(.*?)</a>', fix, text, flags=re.S)
    return status_fragment(text, reference_pane(entries, cells, listed))


def reference_pane(entries, cells, listed):
    """A Reference tab for the status view: the reference notes the /f/ Mirrors list does not already link.
    The Mirrors list links a module's reference note when a seen cell names it (same rule as the site's
    f-cells loader: the cell's own `reference`, else its module); the rest, mostly the type contracts,
    architecture notes and Vsynth notes, would otherwise have no way in from /f/."""
    known = {e["slug"] for e in entries if e["kind"] == "reference"}
    linked = set()
    for c in cells.values():
        if c.get("status") == "seen":
            for x in (c.get("reference"), c.get("module")):
                if x in known:
                    linked.add(x)
                    break
    linked.update(x["reference"] for x in listed if x["reference"])
    rows = []
    for e in entries:
        if e["kind"] != "reference" or e["slug"] in linked:
            continue
        badge = html.escape(e.get("status_emoji") or "")
        rows.append(f'<tr><td><a href="/f/reference/{e["slug"]}.html">{html.escape(e["title"])}</a>'
                    f'<div class=mut>{html.escape(e["summary"])}</div></td><td class=num>{badge}</td></tr>')
    return ("<section class=pane id=reference><h2>Reference notes (%d) &mdash; not already linked from the module list</h2>"
            "<table><tbody>%s</tbody></table></section>" % (len(rows), "".join(rows)))


def status_fragment(text, reference=""):
    """The dashboard document reduced to what sits inside the site's page: from <header> to </main>."""
    a, b = text.index("<header>"), text.index("</main>") + len("</main>")
    frag = text[a:b]
    for old, new in (("<header>", "<div class=fs-head>"), ("</header>", "</div>"),
                     ("<nav>", "<div class=fs-tabs>"), ("</nav>", "</div>"),
                     ("<main>", "<div class=fs-main>"), ("</main>", "</div>"),
                     ("<h1>f_ dashboard</h1>", ""),
                     ("<button data-t=parked>Parked</button>", "<button data-t=parked>Parked</button><button data-t=reference>Reference</button>"),
                     ("Rerun <code>build/py.sh build/generate_dashboard.py</code> to refresh.",
                      "A snapshot, rebuilt each time the notebook is exported.")):
        assert old in frag, old
        frag = frag.replace(old, new)
    return frag[:-len("</div>")] + reference + "</div>"


def check():
    missing = [str(p) for p in (RUNTIME_DIR / f"{n}.py" for n in [*BASE_RUNTIME, "sources"]) if not p.exists()]
    idx = file_index()
    for jp in sorted(CELLS_DIR.glob("*.json")):
        c = json.loads(jp.read_text(encoding="utf-8"))
        stem = c["adapter"].rsplit(".", 1)[0]
        if stem not in idx:
            missing.append(f"{jp.name}: adapter {c['adapter']} not found")
    for kind, src in SOURCES:
        if not src.is_dir():
            missing.append(str(src))
    return missing


def main():
    missing = check()
    if missing:
        print("missing:", *missing, sep="\n  ")
        return 1
    if "--check" in sys.argv:
        print("ok")
        return 0
    entries = build()
    if OUT.exists():
        shutil.rmtree(OUT)
    (OUT / "mirror").mkdir(parents=True)
    for kind, src in SOURCES:
        (OUT / "notes" / kind).mkdir(parents=True)
        for p in sorted(src.glob("*.md")):
            text = public_note(p.read_text(encoding="utf-8"))
            if kind == "guides":
                text = link_to_repo(text, p)
            (OUT / "notes" / kind / p.name).write_text(text, encoding="utf-8")
    (OUT / "map.html").write_text(idea_map(entries), encoding="utf-8")
    idx = file_index()
    cells = load_cells(idx)
    names = sorted({n for c in cells.values() for n in c["bundle"]})
    for stem, p in idx.items():
        if p.name in names:
            shutil.copyfile(p, OUT / "mirror" / p.name)
    listed = listed_modules(cells, entries)
    (OUT / "listed.json").write_text(json.dumps(listed, indent=1) + "\n", encoding="utf-8")
    (OUT / "manifest.json").write_text(json.dumps(entries, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    (OUT / "demos.json").write_text(json.dumps(demo_list(entries), indent=1) + "\n", encoding="utf-8")
    (OUT / "status.html").write_text(dashboard_html(entries, cells, listed), encoding="utf-8")
    (OUT / "cells.json").write_text(json.dumps(cells, indent=1) + "\n", encoding="utf-8")
    nosum = [e["path"] for e in entries if not e["summary"]]
    print(f"{len(entries)} notes, {sum(1 for e in entries if e['status_emoji'])} with an emoji status, "
          f"{len(names)} bundle files, {len(cells)} cells -> {OUT.relative_to(REPO_ROOT)}")
    if nosum:
        print("no summary found:", *nosum, sep="\n  ")
    return 0


if __name__ == "__main__":
    sys.exit(main())
