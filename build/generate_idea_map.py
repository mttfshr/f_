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
from pathlib import Path

import generate_dashboard as dash
import ideas_header

ROOT = Path(__file__).resolve().parent.parent
root, out = ROOT / "ideas", ROOT / "IDEA_MAP.html"
lines = open(f"{root}/INDEX.md").read().split("\n")
short = {"Audio modules":"Audio","Vector field family":"Vector & tensor fields","Conformal / non-Euclidean geometry":"Geometry",
 "Discrete-item / textural placement family":"Placement & texture","Optics, lens, color":"Optics & color","GPU Gems research sweep":"GPU Gems",
 "Simulation & physics research":"Simulation","Build process, architecture & conventions":"Build & conventions","Analysis utilities":"Utilities",
 "Standalone research":"Standalone research","webgpgpu-inspired ideas":"webgpgpu-inspired & recent","Scratchpad & catch-all":"Catch-all"}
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
SECTION = {"Color": "Optics & color", "Geometry": "Geometry", "Vecfield": "Vector & tensor fields",
           "Discrete": "Placement & texture", "Routing": "Utilities", "Audio": "Audio"}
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
groups = collections.defaultdict(list)
for d in nodes.values(): groups[d["theme"]].append(d)
circles=[]
for th, g in sorted(groups.items(), key=lambda kv:-len(kv[1])):
    g.sort(key=lambda d:(-d["deg"],d["id"]))
    R = 17*math.sqrt(len(g))+22
    # spiral outward until the circle (plus label room) is free; wide aspect
    t=0
    while True:
        x,y = 5*t*math.cos(t*0.35)*1.55, 5*t*math.sin(t*0.35)
        if all(math.hypot(x-c["x"],y-c["y"]) > R+c["R"]+28 for c in circles): break
        t+=0.25
    circles.append({"theme":th,"x":round(x,1),"y":round(y,1),"R":round(R,1),"n":len(g)})
    for i,d in enumerate(g):
        a=i*2.39996; rr=17*math.sqrt(i)
        d["x"]=round(x+rr*math.cos(a),1); d["y"]=round(y+rr*math.sin(a),1)
data={"nodes":list(nodes.values()),"edges":sorted(edges),"themes":circles}
tpl=(ROOT / "build" / "idea_map.html").read_text()
open(out,"w").write(tpl.replace("/*DATA*/null", json.dumps(data).replace("</","<\\/")))
print(len(nodes),"notes",len(edges),"links; unindexed:",unindexed,"; missing:",missing)
print(collections.Counter(d["status"] for d in nodes.values()))
