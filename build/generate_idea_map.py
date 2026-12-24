#!/usr/bin/env python3
"""Generate IDEA_MAP.html at the repo root: a 2D map of the notes in ideas/.

A note's status, summary and tags come from its header where it has one, else
from ideas/INDEX.md; themes come from the INDEX.md sections.

A module's reference doc (docs/f-reference/f_<name>.md) joins its idea note in one
mark. With the spec in .specify/stable/ (or no open or paused spec folder) the
module is "settled": the reference replaces the note. Otherwise the note's status
stays and the mark gets a ring. A link is one note naming another's filename. The page template is
build/idea_map.html. IDEA_MAP.html is gitignored; rerun to refresh it:
    build/py.sh build/generate_idea_map.py
"""
import collections
import json
import math
import os
import re
import tomllib
from pathlib import Path

import generate_dashboard as dash
import ideas_header

ROOT = Path(__file__).resolve().parent.parent
root, out = ROOT / "ideas", ROOT / "IDEA_MAP.html"
lines = open(f"{root}/INDEX.md").read().split("\n")
short = {"Audio modules":"Audio","Vector field family":"Vector & tensor fields","Conformal / non-Euclidean geometry":"Geometry",
 "Discrete-item / textural placement family":"Placement & texture","Optics, lens, color":"Optics & color","GPU Gems research sweep":"GPU Gems",
 "Simulation & physics research":"Simulation","Build process, architecture & conventions":"Build & conventions","Analysis utilities":"Utilities",
 "Standalone research":"Standalone research","Scratchpad & catch-all":"Catch-all"}
ST = {"🟢":"built","🟡":"mid","⚪":"concept","🔵":"research","🧰":"process","⏸":"parked","⚫":"parked"}
entries, sec, cur = [], None, None
for l in lines + ["## end"]:
    if l.startswith("## ") or l.startswith("- ") or l.strip()=="---":
        if cur: entries.append(cur); cur=None
    if l.startswith("## "):
        h = re.sub(r"\s*\(.*\)\s*$","",l[3:]).strip(); sec = short.get(h,h)
    elif l.startswith("- ") and re.match(r"- \*\*\[",l): cur=[sec,l]
    elif cur and l.startswith("  "): cur[1]+=" "+l.strip()
nodes = {}
skip = ("Active right now","Notable cross-file relationships worth remembering","end")
for sec, t in entries:
    head = re.match(r"- \*\*(.*?)\*\*(.*)", t)
    if not head: continue
    names = re.findall(r"\]\(([^)]+)\)", head.group(1)); rest = head.group(2).strip()
    see = rest.startswith("— see")
    m = re.search("|".join(ST), rest[:40])
    status = ST[m.group()] if m else ("built" if rest.startswith("BUILT") else "none")
    gist = re.sub(r"^.*?—\s*","",rest, count=1) if "—" in rest else rest
    gist = re.sub(r"\[([^\]]+)\]\([^)]+\)", r"\1", gist).replace("**","").replace("`","")
    for n in names:
        if "/" in n: continue
        d = nodes.setdefault(n, {"id":n,"theme":None,"status":None,"gist":""})
        if not see and d["status"] is None: d["status"], d["gist"] = status, gist
        if sec not in skip and d["theme"] is None: d["theme"] = sec
files = [f for f in os.listdir(root) if f.endswith((".md",".py",".js")) and f!="INDEX.md"]
unindexed = [f for f in sorted(files) if f not in nodes]
for f in unindexed: nodes[f] = {"id":f,"theme":"Not in the index","status":"none","gist":"Not listed in INDEX.md."}
missing = [n for n in nodes if n not in files]
for n in missing: del nodes[n]
for d in nodes.values():
    d["theme"] = d["theme"] or "Vector & tensor fields"; d["status"] = d["status"] or "none"
HEADED = {"building": "mid", "superseded": "parked"}
rules = dash.load_rules()
for n, d in nodes.items():
    text = (root / n).read_text(errors="ignore")
    head = ideas_header.parse(text, n) if n.endswith(".md") else None
    if head:
        d["status"], d["gist"] = HEADED.get(head["status"], head["status"]), head["summary"]
    stem = n.rsplit(".", 1)[0]
    words = " ".join((d["gist"], stem))
    d["tags"] = sorted(dash.rule_tags(rules, name=stem, text=words) | set(head["tags"] if head else ()))
# ---- reference docs
SECTION = {"Color": "Optics & color", "Print": "Optics & color", "Space": "Geometry", "Vecfield": "Vector & tensor fields",
           "Tensor": "Vector & tensor fields", "Solvers": "Placement & texture", "Cells": "Placement & texture",
           "Patterns": "Placement & texture", "Discrete": "Placement & texture", "Adapters": "Utilities",
           "Utility": "Utilities", "Audio": "Audio"}
listed, heading = {}, None
for line in (ROOT / "docs/f-reference/module-inventory.md").read_text().splitlines():
    if line.startswith("## "):
        heading = next((v for k, v in SECTION.items() if line[3:].startswith(k)), None)
    elif heading and (m := re.match(r"\| `(f_\w+)`", line)):
        listed[m[1]] = heading
spec = ROOT / ".specify"
refs = {}
for p in sorted((ROOT / "docs/f-reference").glob("f_*.md")):
    stem = p.stem
    if stem == "f_modules" or stem.endswith("_type"):
        continue
    refs[stem] = text = p.read_text()
    n = stem + ".md"
    open_spec = (spec / "paused" / stem).is_dir() or (spec / stem).is_dir()
    settled = (spec / "stable" / stem).is_dir() or not open_spec
    d = nodes.get(n)
    if d is None:
        theme = listed.get(stem) or ("Vector & tensor fields" if stem.startswith(("f_vf_", "f_tf_"))
                                     else "Audio" if stem.startswith("f_a_")
                                     else "Utilities")
        d = nodes[n] = {"id": n, "theme": theme, "gist": "", "note": False, "tags": [],
                        "status": "parked" if (spec / "paused" / stem).is_dir() else "mid"}
    d["ref"] = f"docs/f-reference/{p.name}"
    if settled:
        d["status"] = "settled"
    body = re.split(r"^## What it does\s*$", text, maxsplit=1, flags=re.M)
    paras = [q.strip() for q in re.split(r"\n\s*\n", body[-1]) if q.strip() and not q.lstrip().startswith(("#", "|", "-", "_", "```", "**Type"))]
    if paras and (settled or not d["gist"]):
        d["gist"] = re.sub(r"\*\*|`", "", " ".join(paras[0].split()))
    d["tags"] = sorted(set(d["tags"]) | dash.rule_tags(rules, name=stem, text=stem))
edges = set()
for n in nodes:
    txt = open(f"{root}/{n}", errors="ignore").read() if (root / n).exists() else ""
    ref = refs.get(n[:-3], "")
    named = set(re.findall(r"`(f_\w+)`", ref))
    for o in nodes:
        if o!=n and re.search(r"(?<![\w.-])"+re.escape(o)+r"(?!\w)", txt + ref) or o!=n and o[:-3] in named: edges.add(tuple(sorted((n,o))))
deg = collections.Counter(x for e in edges for x in e)
for d in nodes.values(): d["deg"]=deg[d["id"]]; d["r"]=round(5+1.1*math.sqrt(deg[d["id"]]),1)
# ---- axes: a note's header wins over .specify/axis_placements.toml
placed = tomllib.loads((ROOT / ".specify" / "axis_placements.toml").read_text())
for n, d in nodes.items():
    path = root / n
    head = ideas_header.parse(path.read_text(), n) if n.endswith(".md") and path.exists() else None
    d["axes"] = (head or {}).get("axes") or placed.get(n.rsplit(".", 1)[0], [])
    bad = set(d["axes"]) - ideas_header.AXIS_VALUES
    if bad:
        raise ideas_header.HeaderError(f"{n}: unknown axis values: {sorted(bad)}")


def radius(n):
    return max(55, 17*math.sqrt(n)+22)


def fill(label, g, x, y):
    """One circle at (x, y): its members in a spiral, most linked first."""
    pos = {}
    for i, d in enumerate(sorted(g, key=lambda d: (-d["deg"], d["id"]))):
        a, rr = i*2.39996, 17*math.sqrt(i)
        pos[d["id"]] = [round(x+rr*math.cos(a), 1), round(y+rr*math.sin(a), 1)]
    return {"theme": label, "x": round(x, 1), "y": round(y, 1), "R": round(radius(len(g)), 1), "n": len(g)}, pos


def packed(groups):
    """Themes: no order, so pack outward from the largest."""
    circles, pos = [], {}
    for label, g in sorted(groups.items(), key=lambda kv: -len(kv[1])):
        R, t = radius(len(g)), 0
        while True:
            x, y = 5*t*math.cos(t*0.35)*1.55, 5*t*math.sin(t*0.35)
            if all(math.hypot(x-c["x"], y-c["y"]) > R+c["R"]+28 for c in circles):
                break
            t += 0.25
        circle, p = fill(label, g, x, y)
        circles.append(circle)
        pos.update(p)
    return {"circles": circles, "pos": pos}


def ordered(values):
    """An axis: left to right in its order, two values between them, empty ones kept."""
    groups = collections.defaultdict(list, {(v,): [] for v in values})
    for d in nodes.values():
        groups[tuple(v for v in values if v in d["axes"])].append(d)
    empty = groups.pop((), [])
    na = [d for d in empty if ideas_header.NOT_APPLICABLE in d["axes"]]
    unplaced = [d for d in empty if ideas_header.NOT_APPLICABLE not in d["axes"]]
    row = sorted(groups, key=lambda k: (sum(map(values.index, k))/len(k), len(k)))
    circles, pos, y = [], {}, 0
    # hyphenated values are subgroups beside an axis's main line, and get a row of their own
    lines = [[k for k in row if not any("-" in v for v in k)], [k for k in row if any("-" in v for v in k)]]
    widths = [sum(2*radius(len(groups[k]))+40 for k in line)-40 for line in lines if line]
    x = max(widths)+40
    for line in filter(None, lines):
        tall = max(radius(len(groups[k])) for k in line)
        left = (x-40 - sum(2*radius(len(groups[k]))+40 for k in line)+40)/2
        for key in line:
            R = radius(len(groups[key]))
            circle, p = fill(" + ".join(key), groups[key], left+R, y+tall)
            circles.append(circle)
            pos.update(p)
            left += 2*R+40
        y += 2*tall+50
    below = [(label, g) for label, g in (("not applicable", na), ("unplaced", unplaced)) if g]
    y += 10
    left = (x-40)/2 - sum(radius(len(g))+20 for _, g in below)
    for label, g in below:
        R = radius(len(g))
        circle, p = fill(label, g, left+R, y+R)
        circles.append(circle)
        pos.update(p)
        left += 2*R+40
    return {"circles": circles, "pos": pos}


groups = collections.defaultdict(list)
for d in nodes.values():
    groups[d["theme"]].append(d)
layouts = {"theme": packed(groups)}
layouts.update({axis: ordered(values) for axis, values in ideas_header.AXES.items()})
for n, d in nodes.items():
    d["x"], d["y"] = layouts["theme"]["pos"][n]
data={"nodes":list(nodes.values()),"edges":sorted(edges),"layouts":layouts}
tpl=(ROOT / "build" / "idea_map.html").read_text()
open(out,"w").write(tpl.replace("/*DATA*/null", json.dumps(data).replace("</","<\\/")))
print(len(nodes),"notes",len(edges),"links; unindexed:",unindexed,"; missing:",missing)
print(collections.Counter(d["status"] for d in nodes.values()))
