#!/opt/homebrew/bin/python3.13
"""
export_notebook.py -- export the public "open notebook" content for the mattfisher.io /f/ section.

Public by intent (Matt, 2026-11-29): ideas/*.md and docs/f-reference/*.md. Nothing else is read
(not HANDOFF.md, .specify/, gates.md, the README Demos table).

Writes to build/notebook_out/ (gitignored; regenerate any time):
    manifest.json       one entry per note: kind, slug, path, title, summary, status_emoji, status_text
    notes/ideas/*.md    copies of the notes
    notes/reference/*.md
    mirror/*.py         flat, importable bundle for Pyodide: cgl_mirror, gpu_sim, dft_mirror, paths
    cells.json          cell id -> mirror module, default params, slider ranges, frame function names
    dashboard.html      the DASHBOARD.html review view (build/generate_dashboard.py, regenerated here), with
                        repo-relative links rewritten: public notes link into /f/, other paths become plain text

The site copies this directory at site build time (mattfisher.io: scripts/sync-f-notebook.mjs).

Usage:
    build/py.sh build/export_notebook.py            # write build/notebook_out/
    build/py.sh build/export_notebook.py --check    # exit 1 if a mirror file or cell source is missing
"""

import json
import re
import shutil
import subprocess
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).parent.parent
OUT = REPO_ROOT / "build" / "notebook_out"

SOURCES = [
    ("ideas", REPO_ROOT / "ideas"),
    ("reference", REPO_ROOT / "docs" / "f-reference"),
]

# Flat bundle: the four files cgl_mirror needs. paths.py is imported by dft_mirror and only uses
# pathlib, so it works as is.
MIRROR_FILES = [
    REPO_ROOT / "tests" / "modules" / "cgl" / "cgl_mirror.py",
    REPO_ROOT / "tests" / "lib" / "gpu_sim.py",
    REPO_ROOT / "tests" / "lib" / "dft_mirror.py",
    REPO_ROOT / "tests" / "lib" / "paths.py",
]

CELLS = {
    "cgl": {
        "title": "f_cgl: complex Ginzburg-Landau (NumPy mirror)",
        "module": "cgl_mirror",
        "kind": "cgl",
        "size": 256,
        "note": "ideas/f_cgl",
        "params": {
            "c1": {"default": 2.0, "min": -3.0, "max": 3.0, "step": 0.05},
            "eps": {"default": -1.0, "min": -3.0, "max": 1.0, "step": 0.05},
            "rate": {"default": 0.1, "min": 0.01, "max": 0.3, "step": 0.01},
        },
        "fixed": {"L": 200.0},
    },
}

EMOJI = "🟢🟡⚪🔵🧰"
META_START = ("_", "**", "---", "|", "#", ">", "- ", "* ", "```", "<", "1.")


def strip_md(s):
    s = re.sub(r"\[([^\]]+)\]\([^)]*\)", r"\1", s)
    s = re.sub(r"[`*]", "", s)
    s = re.sub(r"(?<![A-Za-z0-9])_|_(?![A-Za-z0-9])", "", s)  # emphasis underscores only, keep f_cgl
    return re.sub(r"\s+", " ", s).strip()


def parse_note(path):
    text = path.read_text(encoding="utf-8")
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
    return {"title": title, "summary": summary, "status_emoji": emoji, "status_text": status_text}


def build():
    entries = []
    for kind, src in SOURCES:
        for p in sorted(src.glob("*.md")):
            e = parse_note(p)
            e.update({"kind": kind, "slug": p.stem, "path": str(p.relative_to(REPO_ROOT))})
            entries.append(e)
    return entries


def dashboard_html(entries):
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

    return re.sub(r'<a href="([^"]*)">(.*?)</a>', fix, text, flags=re.S)


def check():
    missing = [str(p) for p in MIRROR_FILES if not p.exists()]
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
            shutil.copyfile(p, OUT / "notes" / kind / p.name)
    for p in MIRROR_FILES:
        shutil.copyfile(p, OUT / "mirror" / p.name)
    (OUT / "manifest.json").write_text(json.dumps(entries, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    (OUT / "dashboard.html").write_text(dashboard_html(entries), encoding="utf-8")
    (OUT / "cells.json").write_text(json.dumps(CELLS, indent=1) + "\n", encoding="utf-8")
    nosum = [e["path"] for e in entries if not e["summary"]]
    print(f"{len(entries)} notes, {sum(1 for e in entries if e['status_emoji'])} with an emoji status, "
          f"{len(MIRROR_FILES)} mirror files -> {OUT.relative_to(REPO_ROOT)}")
    if nosum:
        print("no summary found:", *nosum, sep="\n  ")
    return 0


if __name__ == "__main__":
    sys.exit(main())
