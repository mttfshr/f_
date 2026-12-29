#!/opt/homebrew/bin/python3.13
"""
check_cords.py -- list the visible patch cords of a demo that cross each other, or run behind text or a panel,
and the f_ modules whose box is smaller than their panel (clipped).

    build/py.sh build/check_cords.py package/examples/f_demo_two_cords.maxpat [...]
    build/py.sh build/check_cords.py --summary package/examples/f_demo_*.maxpat     # counts only

A report, not a gate: it always exits 0. Some crossings cannot be avoided (two sources that each feed the same two
modules), so read the list and judge. How to fix what it finds: .specify/demos/list.md, "Tidy the cords".
Only cords that are not hidden, at the top level of the patch. A cord with no midpoints is treated as a straight line;
Max draws it as a curve, so a near miss can go either way. Port positions and text widths are estimates.
"""
import json
import sys
from pathlib import Path

PATCHERS = Path(__file__).resolve().parent.parent / "package" / "patchers"
EDGE, CHAR_W = 9.5, 6.0          # first and last port, in from the box's sides; one character at 12 points


def port(box, k, n):
    x, y, w, _ = box["patching_rect"]
    return x + (EDGE + k * (w - 2 * EDGE) / (n - 1) if n > 1 else EDGE)


def path(line, boxes):
    (a, o), (b, i) = line["source"], line["destination"]
    s, d = boxes[a], boxes[b]
    mid = line.get("midpoints", [])
    return [(port(s, o, s["numoutlets"]), s["patching_rect"][1] + s["patching_rect"][3]),
            *zip(mid[::2], mid[1::2]), (port(d, i, d["numinlets"]), d["patching_rect"][1])]


def segments(points):
    return list(zip(points, points[1:]))


def _side(p, q, r):
    return (q[0] - p[0]) * (r[1] - p[1]) - (q[1] - p[1]) * (r[0] - p[0])


def cross(s, t):
    (a, b), (c, d) = s, t
    return _side(a, b, c) * _side(a, b, d) < 0 and _side(c, d, a) * _side(c, d, b) < 0


def covers(rect, seg):
    """does the segment pass through the rectangle (2 pixels in from its sides)?"""
    x, y, w, h = rect
    x0, y0, x1, y1 = x + 2, y + 2, x + w - 2, y + h - 2
    if x1 <= x0 or y1 <= y0:
        return False
    if any(x0 < px < x1 and y0 < py < y1 for px, py in seg):
        return True
    return cross(seg, ((x0, y0), (x1, y1))) or cross(seg, ((x0, y1), (x1, y0)))


def extent(box):
    """a box's rectangle; for a one-line comment, only as wide as its text"""
    x, y, w, h = box["patching_rect"]
    if box["maxclass"] == "comment" and h < 40:
        w = min(w, 6 + CHAR_W * box.get("fontsize", 12.0) / 12 * len(box.get("text", "")))
    return x, y, w, h


def label(box):
    return box.get("text") or box.get("varname") or box["maxclass"]


def check(patcher):
    """(crossings, covered): crossings are pairs of cord names; covered are (cord name, box label)"""
    boxes = {b["box"]["id"]: b["box"] for b in patcher["boxes"]}
    cords = [ln["patchline"] for ln in patcher["lines"] if not ln["patchline"].get("hidden")]
    name = lambda c: f"{label(boxes[c['source'][0]])[:28]} -> {label(boxes[c['destination'][0]])[:28]}"
    paths = [segments(path(c, boxes)) for c in cords]
    crossings, covered = [], []
    for i, c in enumerate(cords):
        for j in range(i):
            if c["source"] != cords[j]["source"] and any(cross(s, t) for s in paths[i] for t in paths[j]):
                crossings.append((name(cords[j]), name(c)))
        for k, box in boxes.items():
            if k not in (c["source"][0], c["destination"][0]) and any(covers(extent(box), s) for s in paths[i]):
                covered.append((name(c), label(box)))
    return crossings, covered


def panel(name):
    """(width, height) of an f_ module's panel, read from its patcher; None for anything else (vs_ sizes are not known)"""
    f = PATCHERS / name
    if not name.startswith("f_") or not f.exists():
        return None
    r = [b["box"]["presentation_rect"] for b in json.loads(f.read_text(encoding="utf-8"))["patcher"]["boxes"]
         if b["box"]["maxclass"] == "panel" and b["box"].get("presentation") and "presentation_rect" in b["box"]]
    return (max(x + w for x, _, w, _ in r), max(y + h for _, y, _, h in r)) if r else None


def clipped(patcher):
    """(module, box size, panel size) for each visible f_ module shown smaller than its panel; 1 pixel is let go"""
    out, right = [], patcher.get("rect", [0, 0, 1e9, 0])[2]
    for b in (b["box"] for b in patcher["boxes"]):
        size = panel(b.get("name", "")) if b["maxclass"] == "bpatcher" else None
        x, _, w, h = b["patching_rect"]
        if size and x < right and (size[0] > w + 1 or size[1] > h + 1):
            out.append((b["name"].removesuffix(".maxpat"), (w, h), size))
    return out


def main(argv):
    files = [a for a in argv if not a.startswith("--")]
    if not files:
        print(__doc__)
        return 0
    for f in files:
        patcher = json.loads(Path(f).read_text(encoding="utf-8"))["patcher"]
        crossings, covered = check(patcher)
        cut = clipped(patcher)
        print(f"{Path(f).stem}: {len(crossings)} crossing, {len(covered)} behind text or a panel, {len(cut)} clipped")
        if "--summary" not in argv:
            for a, b in crossings:
                print(f"    cross:   {a}   x   {b}")
            for c, b in covered:
                print(f"    behind:  {c}   under   {b[:60]}")
            for n, have, need in cut:
                print(f"    clipped: {n}   box {have[0]:g} x {have[1]:g}, panel {need[0]:g} x {need[1]:g}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
