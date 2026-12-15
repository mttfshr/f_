#!/usr/bin/env python3
"""
axis_coverage.py -- read the placement table in ideas/axis_placements.md and print how
the modules spread over the axes: marginals, cross-tabs, and the empty cells.

    build/py.sh build/axis_coverage.py            # everything
    build/py.sh build/axis_coverage.py stage state # one cross-tab

Placements are Claude's judgments from module descriptions (see the note); nothing here
is measured.  Read-only: it edits no file.
"""
import collections
import re
import sys
from pathlib import Path

NOTE = Path(__file__).resolve().parent.parent / "ideas" / "axis_placements.md"
COLS = ["module", "family", "source", "stage", "state", "coupling", "dial", "driver", "rep"]


def load(path=NOTE):
    rows = []
    for line in Path(path).read_text(encoding="utf-8").splitlines():
        m = re.match(r"^\| `(f_[a-z0-9_]+)` \|(.*)\|\s*$", line)
        if m:
            cells = [m.group(1)] + [c.strip() for c in m.group(2).split("|")]
            if len(cells) == len(COLS):
                rows.append(dict(zip(COLS, cells)))
    return rows


def marginal(rows, axis):
    return collections.Counter(r[axis] for r in rows)


def crosstab(rows, a, b):
    c = collections.Counter((r[a], r[b]) for r in rows)
    ra = sorted({r[a] for r in rows})
    rb = sorted({r[b] for r in rows})
    lines = [f"{a} x {b}", f"{'':10}" + "".join(f"{y:>7}" for y in rb)]
    for x in ra:
        lines.append(f"{x:10}" + "".join(f"{c[(x, y)]:>7}" for y in rb))
    empty = [(x, y) for x in ra for y in rb if c[(x, y)] == 0]
    lines.append("empty: " + (", ".join(f"{x}/{y}" for x, y in empty) or "none"))
    return "\n".join(lines)


def main(argv):
    rows = load()
    if not rows:
        print("no placement rows found in", NOTE)
        return 2
    print(f"{len(rows)} modules placed")
    if len(argv) == 2:
        print(crosstab(rows, argv[0], argv[1]))
        return 0
    for axis in COLS[2:]:
        print(axis, dict(sorted(marginal(rows, axis).items())))
    for a, b in (("stage", "source"), ("stage", "state"), ("stage", "driver"), ("source", "state"),
                 ("state", "coupling"), ("dial", "stage"), ("rep", "stage")):
        print()
        print(crosstab(rows, a, b))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
