#!/opt/homebrew/bin/python3.13
"""
generate_refpages.py -- generate package/docs/<module>.maxref.xml, the pages Max's documentation
window shows for each module. One page per README "## Patches" row.

Where each part comes from:
    one-line summary      README Patches table
    description           "## What it does" or "## Concept" in docs/f-reference/<module>.md (else the summary)
    discussion            "## How it works", "## Notes and limits", "## References" in the same doc
    inlets and outlets    the built patcher, left to right
    messages              src/<module>/definition.py params that the patcher's `route` accepts

A module with no doc or no definition still gets a page from whatever exists. Never hand-edit
the XML: edit the source and regenerate. Max reads new pages only after a restart.

Format notes (seen in Max 9, 2026-12-20): the window shows a message's description but not its
digest, so meaning, range and default all go in the description.

Usage:
    build/py.sh build/generate_refpages.py            # write package/docs/*.maxref.xml
    build/py.sh build/generate_refpages.py --check    # exit 1 if any page is stale, missing or extra
"""

import json
import re
import runpy
import sys
from pathlib import Path
from xml.sax.saxutils import escape, quoteattr

sys.path.insert(0, str(Path(__file__).parent))
import generate_launch as gl  # noqa: E402

REPO_ROOT = gl.REPO_ROOT
OUT_DIR = REPO_ROOT / "package" / "docs"
REF_DIR = REPO_ROOT / "docs" / "f-reference"
SRC_DIR = REPO_ROOT / "src"

DISCUSSION = ("How it works", "Notes and limits", "References")
ARG_TYPES = {"float": "float", "int": "int", "menu": "int", "text_button": "int", "header_toggle": "int"}


def sections(text):
    """{"## " heading: body} for a markdown file."""
    out, head = {}, None
    for line in text.splitlines():
        if line.startswith("## "):
            head = line[3:].strip()
            out[head] = []
        elif head is not None:
            out[head].append(line)
    return {k: "\n".join(v).strip() for k, v in out.items()}


def plain(line):
    """Markdown inline markup -> plain text."""
    line = re.sub(r"!\[[^\]]*\]\([^)]*\)", "", line)
    line = re.sub(r"\[([^\]]+)\]\([^)]*\)", r"\1", line)
    line = re.sub(r"<(https?://[^>]+)>", r"\1", line)
    # backtick spans keep their contents untouched; emphasis is stripped only outside them
    parts = line.split("`")
    for i in range(0, len(parts), 2):
        parts[i] = parts[i].replace("**", "")
        parts[i] = re.sub(r"(?<!\w)([*_])(?=\S)(.+?)(?<=\S)\1(?!\w)", r"\2", parts[i])
    return "".join(parts)


INTERNAL = re.compile(r"(?:\.specify|ideas|tests|src|build|docs)/|\btasks\.md\b|\bT\d{3}\b|\bskill\b|\(this file\)")


def scrub(text):
    """Drop pointers into the repo, which mean nothing inside Max: first the parts of a
    parenthesis that hold one, then any sentence still holding one. A sentence with a web
    address is kept, so no outside source loses its credit."""
    text = text.replace("(this file)", "")

    def paren(m):
        keep = [part for part in m.group(1).split("; ") if not INTERNAL.search(part)]
        return f" ({'; '.join(keep)})" if keep else ""

    text = re.sub(r"\s?\(([^()]*(?:\(\)[^()]*)*)\)",
                  lambda m: paren(m) if INTERNAL.search(m.group(1)) else m.group(0), text)
    sentences = re.split(r"(?<=[.!?])\s+(?=[A-Z0-9\"])", text)
    return " ".join(x for x in sentences if "http" in x or not INTERNAL.search(x)).strip()


def markup(md):
    """A markdown section -> escaped text with <br/> breaks, the markup refpages take."""
    blocks, para = [], []

    def flush():
        if para:
            text = scrub(plain(" ".join(para)))
            if text:
                blocks.append(escape(text))
            para.clear()

    rows = []

    def flush_rows():
        kept = []
        for mark, text in rows:
            if mark is not None:  # None marks a code line, which is kept as written
                text = scrub(text)
                if not text:
                    continue
            kept.append(escape(f"{mark} {text}" if mark else text))
        if kept:
            blocks.append("<br/>".join(kept))
        rows.clear()

    fence = False
    for line in md.splitlines():
        s = line.strip()
        if s.startswith("```"):
            flush()
            fence = not fence
            continue
        if fence:
            rows.append((None, line.rstrip()))
            continue
        if s.startswith("|"):
            flush()
            if not re.match(r"^\|[\s\-|:]+\|$", s):
                cells = [plain(c.strip()).replace("\\|", "|") for c in re.split(r"(?<!\\)\|", s.strip("|"))]
                rows.append(("", " | ".join(cells)))
            continue
        item = re.match(r"^([-*]|\d+\.)\s+(.*)$", s)
        if item:
            flush()
            mark = "•" if item.group(1) in "-*" else item.group(1)
            rows.append((mark, plain(item.group(2))))
        elif not s:
            flush()
            flush_rows()
        elif s.startswith("#"):
            flush()
            flush_rows()
            blocks.append(f"<b>{escape(plain(s.lstrip('# ')))}</b>")
        elif rows and line.startswith((" ", "\t")):
            rows[-1] = (rows[-1][0], f"{rows[-1][1]} {plain(s)}")  # a wrapped list item
        else:
            flush_rows()
            para.append(s)
    flush()
    flush_rows()
    return "<br/><br/>".join(blocks)


def read_patcher(name):
    """(inlet comments, outlet comments, route tokens) of the built patcher, ports left to right."""
    boxes = [b["box"] for b in
             json.loads((gl.PATCHERS_DIR / f"{name}.maxpat").read_text(encoding="utf-8"))["patcher"]["boxes"]]

    def ports(cls):
        found = sorted((b for b in boxes if b["maxclass"] == cls), key=lambda b: b["patching_rect"][0])
        return [b.get("comment", "") for b in found]

    tokens = {t for b in boxes if b.get("text", "").startswith("route ") for t in b["text"].split()[1:]}
    return ports("inlet"), ports("outlet"), tokens


def params(name):
    path = SRC_DIR / name / "definition.py"
    return runpy.run_path(str(path))["patcher"]["params"] if path.exists() else []


def num(x):
    return f"{x:g}" if isinstance(x, (int, float)) else str(x)


def describe(p):
    """One message's description: meaning, then values and default."""
    bits = []
    hint = scrub((p.get("hint") or p.get("label") or "").strip())
    if hint:
        bits.append(hint.rstrip(".") + ".")
    options = p.get("options")
    if p["type"] == "menu" and options:
        bits.append("Values: " + ", ".join(f"{i} {o}" for i, o in enumerate(options)) + ".")
    elif "min" in p and "max" in p:
        bits.append(f"Range {num(p['min'])} to {num(p['max'])}.")
    if isinstance(p.get("default"), (int, float)) and p["type"] in ARG_TYPES:
        bits.append(f"Default {num(p['default'])}.")
    return " ".join(bits)


def methods(name, tokens):
    out = []
    for p in params(name):
        if p["type"] in ("internal", "bypass"):
            continue
        message = p.get("route_name", p["name"])
        if message not in tokens:
            continue
        out.append((message, ARG_TYPES.get(p["type"]), describe(p)))
    if "bypass" in tokens:
        out.append(("bypass", "int", "1 bypasses the module, 0 processes."))
    return out


def port_xml(tag, comments):
    lines = [f"\t<{tag}list>"]
    for i, comment in enumerate(comments):
        text = escape(comment or f"{tag} {i}")
        lines.append(f'\t\t<{tag} id="{i}" type="">\n\t\t\t<digest>{text}</digest>\n'
                     f"\t\t\t<description>{text}</description>\n\t\t</{tag}>")
    lines.append(f"\t</{tag}list>")
    return "\n".join(lines)


def page(name, summary, group):
    doc = REF_DIR / f"{name}.md"
    md = sections(doc.read_text(encoding="utf-8")) if doc.exists() else {}
    inlets, outlets, tokens = read_patcher(name)
    digest = escape(gl.display(summary))
    description = markup(md.get("What it does") or md.get("Concept", "")) or digest
    discussion = "<br/><br/>".join(f"<b>{h}</b><br/><br/>{markup(md[h])}" for h in DISCUSSION if md.get(h))
    out = ['<?xml version="1.0" encoding="utf-8" standalone="yes"?>',
           '<?xml-stylesheet href="./_c74_ref.xsl" type="text/xsl"?>',
           f"<!-- Generated by build/generate_refpages.py. Do not edit. -->",
           f'<c74object name="{name}" module="f_" category={quoteattr(group)}>',
           f"\t<digest>{digest}</digest>",
           f"\t<description>{description}</description>",
           "\t<metadatalist>",
           '\t\t<metadata name="author">Matt Fisher</metadata>',
           '\t\t<metadata name="tag">f_</metadata>',
           f'\t\t<metadata name="tag">{escape(group)}</metadata>',
           "\t</metadatalist>",
           port_xml("inlet", inlets),
           port_xml("outlet", outlets)]
    found = methods(name, tokens)
    if found:
        out.append("\t<methodlist>")
        for message, kind, text in found:
            arg = f'<arg name="value" type="{kind}" optional="0" />' if kind else ""
            out.append(f"\t\t<method name={quoteattr(message)}>\n\t\t\t<arglist>{arg}</arglist>\n"
                       f"\t\t\t<digest>{escape(text)}</digest>\n"
                       f"\t\t\t<description>{escape(text)}</description>\n\t\t</method>")
        out.append("\t</methodlist>")
    if discussion:
        out.append(f"\t<discussion>{discussion}</discussion>")
    out.append("</c74object>")
    return "\n".join(out) + "\n"


def generate():
    """Return {file name: text}. Raises gl.LaunchError if the README table fails its checks."""
    groups = gl.parse_readme(gl.README.read_text(encoding="utf-8"))
    gl.validate(groups)
    return {f"{name}.maxref.xml": page(name, desc, gl.tab_label(heading))
            for heading, rows in groups for name, desc in rows}


def stale(pages):
    """File names that are missing, differ, or have no README row."""
    on_disk = {p.name: p.read_text(encoding="utf-8") for p in OUT_DIR.glob("*.maxref.xml")}
    return sorted(n for n in set(pages) | set(on_disk) if pages.get(n) != on_disk.get(n))


def main(argv):
    try:
        pages = generate()
    except gl.LaunchError as e:
        print(f"ERROR: {e}", file=sys.stderr)
        return 1
    changed = stale(pages)
    if "--check" in argv:
        if changed:
            print(f"STALE: {len(changed)} page(s), e.g. {', '.join(changed[:5])}; "
                  "run build/py.sh build/generate_refpages.py")
            return 1
        print(f"up to date: {len(pages)} pages")
        return 0
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    for name in changed:
        if name in pages:
            (OUT_DIR / name).write_text(pages[name], encoding="utf-8")
        else:
            (OUT_DIR / name).unlink()
    print(f"{len(pages)} pages, {len(changed)} written or removed in {OUT_DIR.relative_to(REPO_ROOT)}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
