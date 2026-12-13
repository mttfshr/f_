#!/usr/bin/env python3
"""Rewrite the ideas/INDEX.md entries of notes that have a header.

Notes without a header keep their hand-written entries, so themes can be
migrated one at a time. A headed note's entry is replaced in its theme section
and in "Active right now", and appended to its theme section if it has none.
    build/py.sh build/generate_ideas_index.py [--check]
"""
import re
import sys

import ideas_header as ih

INDEX = ih.ROOT / "ideas" / "INDEX.md"
ENTRY = re.compile(r"- \*\*\[([^\]]+)\]\([^)]+\)\*\*")


def line(name, head):
    return f"- **[{name}]({name})** {ih.EMOJI[head['status']]} — {head['summary']}"


def sections(text):
    """[heading line or None, body lines] pairs."""
    out = [[None, []]]
    for l in text.split("\n"):
        if l.startswith("## "):
            out.append([l, []])
        else:
            out[-1][1].append(l)
    return out


def render(text, heads):
    secs = sections(text)
    for name, head in heads.items():
        if not any(h and h[3:].startswith(ih.THEMES[head["theme"]]) for h, _ in secs):
            raise ih.HeaderError(f"{name}: INDEX.md has no section for theme {head['theme']}")
    for heading, body in secs:
        if not heading:
            continue
        title = heading[3:]
        mine = {n for n, h in heads.items() if title.startswith(ih.THEMES[h["theme"]])}
        replace = set(heads) if title.startswith("Active") else mine
        new, seen, skipping = [], set(), False
        for l in body:
            if skipping and l.startswith("  "):
                continue
            skipping = False
            m = ENTRY.match(l)
            if m and m[1] in replace:
                new.append(line(m[1], heads[m[1]]))
                seen.add(m[1])
                skipping = True
            else:
                new.append(l)
        missing = sorted(mine - seen)
        if missing:
            last = max((i for i, l in enumerate(new) if l.strip() and l.strip() != "---"), default=-1)
            new[last + 1:last + 1] = [line(n, heads[n]) for n in missing]
        body[:] = new
    return "\n".join(l for h, b in secs for l in ([h] if h else []) + b)


def main():
    old = INDEX.read_text()
    new = render(old, ih.read_all())
    if "--check" in sys.argv:
        print("up to date" if new == old else "ideas/INDEX.md is stale")
        return int(new != old)
    INDEX.write_text(new)
    print("ideas/INDEX.md " + ("unchanged" if new == old else "updated"))
    return 0


if __name__ == "__main__":
    sys.exit(main())
