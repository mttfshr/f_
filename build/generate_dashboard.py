#!/usr/bin/env python3
"""Generate DASHBOARD.html at the repo root: a read-only view over the records.

Derived entirely from files that already exist (nothing is stored here):
  .specify/plan.md          Owed to Matt
  .specify/gates.md         Waiting and Parked rows
  .specify/**/tasks.md      tick counts, unticked [MATT] tasks, stage by directory; recently touched ones head the page
  ideas/*.md                each note's header; else its own "_Status:" line (INDEX.md emoji as fallback)
  git log                   last-touched dates

DASHBOARD.html is gitignored; rerun this script to refresh it:
    build/py.sh build/generate_dashboard.py
Everything shown is what the docs say, not a verified status (CLAUDE.md, Claims).
"""
import fnmatch
import html
import importlib.util
import re
import subprocess
import sys
import tomllib
from datetime import date, datetime
from pathlib import Path

import ideas_header

ROOT = Path(__file__).resolve().parent.parent
SPEC = ROOT / ".specify"
OUT = ROOT / "DASHBOARD.html"

STATUS_ORDER = ["🟡", "⚪", "🔵", "🟢", "🧰", "⏸", "⚫", "?"]
STATUS_LABEL = {
    "🟡": "Specced or mid-build",
    "⚪": "Concept only",
    "🔵": "Research or analysis note",
    "🟢": "Built or shipped",
    "🧰": "Process or convention",
    "⏸": "On hold",
    "⚫": "Superseded or resolved",
    "?": "No status found",
}


# ---------- small helpers ----------

def git(*args):
    try:
        return subprocess.run(["git", *args], cwd=ROOT, capture_output=True,
                              text=True, check=False).stdout.strip()
    except OSError:
        return ""


def last_touched(*paths):
    rel = [str(p.relative_to(ROOT)) for p in paths if p.exists()]
    return git("log", "-1", "--format=%cs", "--", *rel) if rel else ""


def age_days(iso):
    try:
        return (date.today() - datetime.strptime(iso, "%Y-%m-%d").date()).days
    except ValueError:
        return None


def esc(s):
    return html.escape(s, quote=True)


def md(s):
    """Minimal inline markdown: escape, then `code` and **bold**."""
    s = esc(s)
    s = re.sub(r"`([^`]+)`", r"<code>\1</code>", s)
    s = re.sub(r"\*\*([^*]+)\*\*", r"<b>\1</b>", s)
    return s


def first_sentence(s, limit=230):
    s = " ".join(s.split())
    m = re.match(r"(.+?[.;])(\s|$)", s)
    out = m.group(1) if m and len(m.group(1)) >= 40 else s
    return out if len(out) <= limit else out[:limit].rsplit(" ", 1)[0] + " ..."


def link(path, text=None):
    rel = str(Path(path))
    return f'<a href="{esc(rel)}">{esc(text or rel)}</a>'


# ---------- plan.md ----------

def section(text, heading):
    m = re.search(rf"^## {re.escape(heading)}.*?\n(.*?)(?=^## |\Z)", text, re.S | re.M)
    return m.group(1) if m else ""


def parse_plan():
    text = (SPEC / "plan.md").read_text()
    owed = []
    for m in re.finditer(r"^- \*\*(.+?)\*\*:?\s*(.*)$", section(text, "Owed to Matt"), re.M):
        owed.append((m.group(1).rstrip(":"), m.group(2)))
    return owed


# ---------- gates.md ----------

def parse_gates():
    text = (SPEC / "gates.md").read_text()
    waiting, parked = [], []
    mode = None
    for line in text.splitlines():
        if line.startswith("## Waiting"):
            mode = "w"
        elif line.startswith("## Parked"):
            mode = "p"
        elif line.startswith("## "):
            mode = None
        if mode and line.startswith("|") and not line.startswith("| ID") \
                and not line.startswith("|--") and not line.startswith("|---"):
            cells = [c.strip() for c in line.strip().strip("|").split(" | ")]
            if mode == "w" and len(cells) >= 5:
                waiting.append(dict(id=cells[0], text=" | ".join(cells[1:-3]),
                                    decider=cells[-3], since=cells[-2], clears=cells[-1]))
            elif mode == "p" and len(cells) >= 4:
                gid = cells[0].split()[0]
                parked.append(dict(id=gid, text=" | ".join(cells[1:-2]),
                                   since=cells[-2], clears=cells[-1]))
    return waiting, parked


# ---------- tasks.md ----------

TASK = re.compile(r"^- \[( |x|X)\] (?:\*\*)?([A-Z]\d+\w*)\b\*{0,2}(.*)$")


def parse_tasks(path):
    done = total = 0
    matt = []
    for line in path.read_text().splitlines():
        m = TASK.match(line)
        if not m:
            continue
        total += 1
        if m.group(1) != " ":
            done += 1
        elif "[MATT]" in line or re.search(r"\bMatt\b", line):
            matt.append((m.group(2), m.group(3).replace("[MATT]", "").strip()))
    return done, total, matt


def collect_workstreams(gates):
    all_gates = gates[0] + gates[1]
    rows = []
    for tasks in sorted(SPEC.rglob("tasks.md")):
        rel = tasks.parent.relative_to(SPEC)
        parts = rel.parts
        if parts[0] == "superseded":
            continue
        bucket = parts[0] if parts[0] in ("stable", "paused") else "active"
        name = parts[-1]
        done, total, matt = parse_tasks(tasks)
        body = tasks.read_text()
        spec_path = f".specify/{rel}/"
        linked = []
        for g in all_gates:
            if spec_path in g["text"] or spec_path in g["clears"] \
                    or re.search(rf"(?<![\w-]){re.escape(g['id'])}(?![\w-])", body):
                linked.append(g["id"])
        if bucket == "stable":
            stage = "stable"
        elif bucket == "paused":
            stage = "paused"
        elif total == 0:
            stage = "no tasks"
        elif done == 0:
            stage = "specced"
        elif done == total:
            stage = "finished, not in stable/"
        else:
            stage = "in progress"
        src = ROOT / "src" / name
        rows.append(dict(
            name=name, kind="module" if name.startswith("f_") and name != "f_modules_menu" else "workstream",
            stage=stage, done=done, total=total, matt=matt, gates=sorted(set(linked)),
            touched=last_touched(tasks.parent, src), path=f".specify/{rel}/tasks.md",
            built=src.exists(),
        ))
    return rows


def recent_work(ws, days=7):
    """Header cards: unfinished-or-unmoved records with a task list, touched in the last `days` days."""
    rows = [r for r in ws if r["stage"] not in ("stable", "paused", "no tasks")
            and r["touched"][:1].isdigit() and age_days(r["touched"]) <= days]
    return sorted(rows, key=lambda r: r["touched"], reverse=True)


# ---------- ideas ----------

EMOJI = "🟡⚪🔵🟢🧰⏸⚫"

# Keyword fallback for notes whose status line carries words but no emoji. First match wins.
KEYWORDS = [
    (r"superseded|resolved|closed", "⚫"),
    (r"on hold|paused|parked", "⏸"),
    (r"\bopen\b", "🔵"),
    (r"\bbuilt\b|shipped|\bdone\b", "🟢"),
    (r"planned|concept|\bidea\b|captured|not (yet )?(specced|built)", "⚪"),
]

# Stages of a same-named module that make a concept or mid-build note stale.
BUILT_STAGES = {"stable", "finished, not in stable/", "in progress"}


def index_emoji():
    out = {}
    idx = ROOT / "ideas" / "INDEX.md"
    if idx.exists():
        for m in re.finditer(r"\*\*\[([^\]]+\.md)\]\([^)]+\)\*\*\s*([" + EMOJI + "])", idx.read_text()):
            out[m.group(1)] = m.group(2)
    return out


def status_text(lines):
    """The note's own status: a `_Status:` line, else a `## Status` heading (its text or next paragraph)."""
    for i, l in enumerate(lines[:200]):
        m = re.match(r"^#{1,3}\s*Status\b:?\s*(.*)$", l)
        if l.startswith("_Status:") or l.startswith("_Status ") or m:
            buf = [m.group(1)] if m and m.group(1).strip() else []
            for l2 in lines[i + (1 if m else 0):i + 9]:
                if not l2.strip():
                    if buf:
                        break
                    continue
                if m and l2.startswith("#"):
                    break
                buf.append(l2.strip())
            return re.sub(r"^Status:\s*", "", " ".join(buf).strip("_ "))
    return ""


def classify(status, title):
    emoji = next((c for c in status if c in EMOJI), None)
    if emoji:
        return emoji, "note"
    for text, src in ((status, "note words"), (title, "title words")):
        for pat, e in KEYWORDS:
            if text and re.search(pat, text, re.I):
                return e, src
    return None, ""


def collect_ideas(ws):
    fallback = index_emoji()
    stage_of = {r["name"]: r["stage"] for r in ws}
    rows = []
    for p in sorted((ROOT / "ideas").glob("*.md")):
        if p.name in ("INDEX.md",):
            continue
        lines = p.read_text().splitlines()
        title = next((l.lstrip("# ").strip() for l in lines if l.startswith("# ")), p.stem)
        head = ideas_header.parse(p.read_text(), p.name)
        if head:
            status, emoji, src = head["summary"], ideas_header.EMOJI[head["status"]], "header"
        else:
            status = status_text(lines)
            emoji, src = classify(status, title)
        if not emoji and p.name in fallback:
            emoji, src = fallback[p.name], "INDEX"
        if not emoji:
            emoji, src = "?", ""
        stage = stage_of.get(p.stem, "")
        stale = ((emoji == "⚪" and stage in BUILT_STAGES) or (emoji == "🟡" and stage == "stable")
                 or (emoji == "🟢" and stage == "paused"))
        rows.append(dict(file=p.name, title=title, status=status, emoji=emoji, src=src,
                         stage=stage, stale=stale, touched=last_touched(p)))
    return rows


# ---------- tags ----------
# Three layers, unioned: derived (menu category, kind marks, INDEX.md section), rules in
# .specify/dashboard_tags.toml, and `_Tags: a, b_` lines inside a note or tasks.md.

def slug(t):
    return re.sub(r"[^a-z0-9]+", "-", t.lower()).strip("-")


def load_rules():
    path = SPEC / "dashboard_tags.toml"
    if not path.exists():
        return {}
    return tomllib.loads(path.read_text()).get("tags", {})


def rule_tags(rules, name="", gate="", text=""):
    out = set()
    low = text.lower()
    for tag, r in rules.items():
        if name and any(fnmatch.fnmatchcase(name, pat) for pat in r.get("names", [])):
            out.add(tag)
        elif gate and any(fnmatch.fnmatchcase(gate, pat) for pat in r.get("gates", [])):
            out.add(tag)
        elif low and any(w.lower() in low for w in r.get("words", [])):
            out.add(tag)
    return out


def file_tags(path):
    try:
        head = path.read_text().splitlines()[:40]
    except OSError:
        return set()
    for l in head:
        m = re.match(r"^_?Tags:\s*(.+?)_?\s*$", l)
        if m:
            return {slug(t) for t in m.group(1).split(",") if slug(t)}
    return set()


def menu_tags():
    """module name -> tags from src/f_modules/menu.py: its category, and vecfield / tensor kinds."""
    out = {}
    path = ROOT / "src" / "f_modules" / "menu.py"
    try:
        spec = importlib.util.spec_from_file_location("f_menu_data", path)
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        for label, items in mod.CATEGORIES:
            cat = slug(re.sub(r"^[^\w]+", "", label))
            for _display, module, kinds in items:
                t = out.setdefault("f_" + module, set())
                if cat:
                    t.add(cat)
                t.update({"vec": "vecfield", "tensor": "tensor"}[k] for k in kinds)
    except Exception as e:  # the dashboard must not die over the menu file
        print(f"menu tags skipped: {e}", file=sys.stderr)
    return out


def index_sections():
    """ideas note filename -> slug of the ideas/INDEX.md section that lists it (themes; the index is hand-kept)."""
    out, sec = {}, None
    idx = ROOT / "ideas" / "INDEX.md"
    if not idx.exists():
        return out
    for l in idx.read_text().splitlines():
        if l.startswith("## "):
            sec = None if l.startswith(("## Active", "## Notable")) else "index-" + slug(re.sub(r"\(.*?\)", "", l[3:]))
        elif sec:
            for f in re.findall(r"\*\*\[([^\]]+\.md)\]", l):
                out.setdefault(f, sec)
    return out


def assign_tags(ws, ideas, gates, owed, rules):
    menu = menu_tags()
    sections = index_sections()
    by_name = {}
    for r in ws:
        t = set(menu.get(r["name"], set())) | rule_tags(rules, name=r["name"], text=r["name"])
        t |= file_tags(ROOT / r["path"])
        r["tags"] = t
        by_name[r["name"]] = t
    for i in ideas:
        stem = i["file"][:-3]
        t = rule_tags(rules, name=stem, text=" ".join((i["title"], i["status"], stem)))
        t |= by_name.get(stem, set()) | file_tags(ROOT / "ideas" / i["file"])
        head = ideas_header.parse((ROOT / "ideas" / i["file"]).read_text(), i["file"])
        t |= set(head["tags"]) if head else set()
        if i["file"] in sections:
            t.add(sections[i["file"]])
        i["tags"] = t
    for g in gates[0] + gates[1]:
        g["tags"] = rule_tags(rules, gate=g["id"], text=g["id"] + " " + g["text"])
    return [(t, rest, rule_tags(rules, text=t + " " + rest)) for t, rest in owed]


# ---------- rendering ----------

CSS = """
:root{color-scheme:light dark;--bg:#fafaf8;--fg:#1c1c1a;--mut:#6b6b66;--line:#dcdcd6;--card:#fff;--acc:#2f5fb3;--warn:#b4570a;--ok:#2d7a46}
@media(prefers-color-scheme:dark){:root{--bg:#161614;--fg:#e8e8e3;--mut:#9a9a92;--line:#33332f;--card:#1e1e1b;--acc:#7aa2e8;--warn:#e0953f;--ok:#6cc08a}}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--fg);font:14px/1.45 -apple-system,system-ui,sans-serif}
header{padding:20px 28px 0}h1{margin:0;font-size:20px}.sub{color:var(--mut);font-size:12px;margin-top:2px}
nav{display:flex;gap:4px;padding:14px 28px 0;border-bottom:1px solid var(--line);align-items:center}
nav button{background:none;border:0;border-bottom:2px solid transparent;color:var(--mut);padding:8px 12px;font:inherit;cursor:pointer}
nav button.on{color:var(--fg);border-color:var(--acc)}nav input{margin-left:auto;margin-bottom:6px;padding:5px 9px;border:1px solid var(--line);border-radius:6px;background:var(--card);color:var(--fg);font:inherit;width:220px}
main{padding:18px 28px 60px;max-width:1180px}.pane{display:none}.pane.on{display:block}
h2{font-size:13px;text-transform:uppercase;letter-spacing:.05em;color:var(--mut);margin:26px 0 8px}
table{width:100%;border-collapse:collapse}th,td{text-align:left;padding:7px 8px;border-bottom:1px solid var(--line);vertical-align:top}
th{font-size:12px;color:var(--mut);font-weight:500}tr.hide{display:none}
code{font:12px ui-monospace,Menlo,monospace;background:color-mix(in srgb,var(--fg) 8%,transparent);padding:1px 4px;border-radius:3px}
a{color:var(--acc);text-decoration:none}a:hover{text-decoration:underline}
.pill{display:inline-block;font-size:11px;padding:1px 7px;border-radius:9px;border:1px solid var(--line);color:var(--mut);white-space:nowrap}
.pill.warn{color:var(--warn);border-color:var(--warn)}.pill.ok{color:var(--ok);border-color:var(--ok)}
.bar{display:inline-block;width:70px;height:6px;background:var(--line);border-radius:3px;vertical-align:middle;margin-right:6px}
.bar i{display:block;height:100%;background:var(--acc);border-radius:3px}
details summary{cursor:pointer;color:var(--mut);font-size:12px}details p,details ul{margin:6px 0 2px}
.focus{display:grid;grid-template-columns:repeat(auto-fill,minmax(260px,1fr));gap:8px;margin-top:10px}
.focus div{background:var(--card);border:1px solid var(--line);border-radius:8px;padding:9px 11px;font-size:13px}
.mut{color:var(--mut)}.num{white-space:nowrap}
#tagbar{padding:10px 28px;border-bottom:1px solid var(--line);display:flex;flex-wrap:wrap;gap:5px;align-items:center}
.tag{display:inline-block;font-size:11px;padding:1px 7px;border-radius:9px;background:color-mix(in srgb,var(--acc) 10%,transparent);color:var(--acc);cursor:pointer;margin:2px 3px 0 0;user-select:none}
.tag i{font-style:normal;opacity:.6;margin-left:3px}.tag.on{background:var(--acc);color:var(--bg)}
.tags{display:block;margin-top:3px}#tagclear{font-size:11px;color:var(--mut);cursor:pointer;margin-left:6px}
"""

JS = """
const tabs=[...document.querySelectorAll('nav button')],panes=[...document.querySelectorAll('.pane')];
function show(id){tabs.forEach(b=>b.classList.toggle('on',b.dataset.t===id));panes.forEach(p=>p.classList.toggle('on',p.id===id));history.replaceState(null,'','#'+id)}
tabs.forEach(b=>b.onclick=()=>show(b.dataset.t));show((location.hash||'#needs').slice(1));
const active=new Set(),rows=[...document.querySelectorAll('tbody tr')];
function apply(){const q=document.getElementById('q').value.toLowerCase();
rows.forEach(r=>{const t=(r.dataset.tags||'').split(' ').filter(Boolean);
const ok=[...active].every(a=>t.includes(a))&&(!q||r.textContent.toLowerCase().includes(q));r.classList.toggle('hide',!ok)});
document.querySelectorAll('.tag').forEach(c=>c.classList.toggle('on',active.has(c.dataset.tag)));
document.getElementById('tagclear').style.display=active.size?'inline':'none'}
document.getElementById('q').oninput=apply;
document.addEventListener('click',e=>{const c=e.target.closest('.tag');if(c){const t=c.dataset.tag;active.has(t)?active.delete(t):active.add(t);apply()}
if(e.target.id==='tagclear'){active.clear();apply()}});apply();
"""


def age_pill(since):
    d = age_days(since)
    if d is None:
        return esc(since or "")
    cls = "warn" if d > 30 else ""
    return f'<span class="num">{esc(since)} <span class="pill {cls}">{d} d</span></span>'


def tag_attr(tags):
    return f' data-tags="{esc(" ".join(sorted(tags)))}"'


def chips(tags):
    if not tags:
        return ""
    return '<span class=tags>' + "".join(f"<a class=tag data-tag='{esc(t)}'>{esc(t)}</a>" for t in sorted(tags)) + "</span>"


def render(owed, gates, ws, ideas):
    waiting, parked = gates
    commit = git("rev-parse", "--short", "HEAD")
    dirty = " + uncommitted changes" if git("status", "--porcelain") else ""
    now = datetime.now().strftime("%Y-%m-%d %H:%M")
    mods = [r for r in ws if r["kind"] == "module" and r["stage"] != "paused"]
    flows = [r for r in ws if r["kind"] == "workstream"]
    paused = [r for r in ws if r["stage"] == "paused"]
    h = []
    h.append(f"<!doctype html><meta charset=utf-8><title>f_ dashboard</title><style>{CSS}</style>")
    h.append(f"<header><h1>f_ dashboard</h1><div class=sub>Generated {now} at {esc(commit)}{dirty}. "
             "Derived from the repo's own records; shows what the docs say, not a verified status. "
             "Rerun <code>build/py.sh build/generate_dashboard.py</code> to refresh.</div>")
    h.append('<div class=focus>' + "".join(
        f"<div><b>{esc(r['name'])}</b><div class=mut>{r['done']} of {r['total']} tasks, touched {esc(r['touched'])}"
        f"{'<br>finished, not yet moved to stable' if r['stage'] == 'finished, not in stable/' else ''}</div></div>"
        for r in recent_work(ws)) + "</div></header>")
    from collections import Counter
    count = Counter()
    for item in [*waiting, *parked, *ws, *ideas, *[{"tags": o[2]} for o in owed]]:
        count.update(item.get("tags", ()))
    bar = "".join(f"<a class=tag data-tag='{esc(t)}'>{esc(t)}<i>{n}</i></a>"
                  for t, n in sorted(count.items(), key=lambda kv: (-kv[1], kv[0])))
    h.append('<nav><button data-t=needs>Needs Matt</button><button data-t=modules>Modules</button>'
             '<button data-t=work>Workstreams</button><button data-t=ideas>Ideas</button>'
             '<button data-t=parked>Parked</button><input id=q placeholder="Filter rows..."></nav>'
             f'<div id=tagbar>{bar}<a id=tagclear style="display:none">clear tags</a></div><main>')

    # Needs Matt
    h.append("<section class=pane id=needs>")
    h.append(f"<h2>Waiting gates ({len(waiting)}) &mdash; a decision is needed</h2><table><thead><tr>"
             "<th>Gate</th><th>Question</th><th>Decider</th><th>Since</th><th>Clears when</th></tr></thead><tbody>")
    for g in sorted(waiting, key=lambda g: g["since"]):
        h.append(f"<tr{tag_attr(g['tags'])}><td><code>{esc(g['id'])}</code>{chips(g['tags'])}</td><td>{md(first_sentence(g['text']))}"
                 f"<details><summary>full row</summary><p>{md(g['text'])}</p></details></td>"
                 f"<td>{esc(g['decider'])}</td><td>{age_pill(g['since'])}</td><td>{md(g['clears'])}</td></tr>")
    h.append("</tbody></table>")
    with_matt = [r for r in ws if r["matt"] and r["stage"] != "paused"]
    h.append(f"<h2>Unticked [MATT] tasks ({sum(len(r['matt']) for r in with_matt)} in {len(with_matt)} records)</h2>"
             "<table><thead><tr><th>Record</th><th>Open</th><th>Tasks</th></tr></thead><tbody>")
    for r in sorted(with_matt, key=lambda r: r["touched"], reverse=True):
        items = "".join(f"<li><code>{esc(t)}</code> {md(first_sentence(x, 170))}</li>" for t, x in r["matt"])
        h.append(f"<tr{tag_attr(r['tags'])}><td>{link(r['path'], r['name'])}<div class=mut>{esc(r['stage'])}, touched {esc(r['touched'])}</div></td>"
                 f"<td class=num>{len(r['matt'])}</td><td><details><summary>{esc(r['matt'][0][0])}"
                 f"{' and ' + str(len(r['matt']) - 1) + ' more' if len(r['matt']) > 1 else ''}</summary><ul>{items}</ul></details></td></tr>")
    h.append("</tbody></table>")
    h.append(f"<h2>Owed to Matt, per plan.md ({len(owed)})</h2><table><tbody>")
    for t, rest, otags in owed:
        h.append(f"<tr{tag_attr(otags)}><td><b>{esc(t)}</b>{chips(otags)}</td><td>{md(first_sentence(rest, 260))}"
                 f"<details><summary>full item</summary><p>{md(rest)}</p></details></td></tr>")
    h.append("</tbody></table></section>")

    def ws_table(rows, pane, title, show_built=True):
        order = {"in progress": 0, "finished, not in stable/": 1, "specced": 2, "no tasks": 3, "stable": 4, "paused": 5}
        out = [f"<section class=pane id={pane}><h2>{title} ({len(rows)})</h2><table><thead><tr><th>Name</th><th>Stage</th>"
               "<th>Tasks</th><th>Matt</th><th>Gates</th><th>Touched</th></tr></thead><tbody>"]
        for r in sorted(rows, key=lambda r: (order.get(r["stage"], 9), (-int(r["touched"].replace("-", "")) if r["touched"] else 0))):
            pct = int(100 * r["done"] / r["total"]) if r["total"] else 0
            cls = "ok" if r["stage"] == "stable" else ("warn" if r["stage"] == "finished, not in stable/" else "")
            gl = " ".join(f"<code>{esc(g)}</code>" for g in r["gates"])
            out.append(f"<tr{tag_attr(r['tags'])}><td>{link(r['path'], r['name'])}{chips(r['tags'])}</td><td><span class='pill {cls}'>{esc(r['stage'])}</span></td>"
                       f"<td class=num><span class=bar><i style='width:{pct}%'></i></span>{r['done']}/{r['total']}</td>"
                       f"<td class=num>{len(r['matt']) or ''}</td><td>{gl}</td><td class=num>{esc(r['touched'])}</td></tr>")
        out.append("</tbody></table></section>")
        return "".join(out)

    h.append(ws_table(mods, "modules", "Modules"))
    h.append(ws_table(flows, "work", "Workstreams (spikes, infrastructure, packaging)"))

    # Ideas
    h.append("<section class=pane id=ideas>")
    for st in STATUS_ORDER:
        group = [i for i in ideas if i["emoji"] == st]
        if not group:
            continue
        h.append(f"<h2>{st} {STATUS_LABEL[st]} ({len(group)})</h2><table><thead><tr><th>Note</th><th>Status line, from the note</th>"
                 "<th>Same-named module</th><th>Touched</th></tr></thead><tbody>")
        for i in sorted(group, key=lambda i: i["touched"], reverse=True):
            cls = {"stable": "ok"}.get(i["stage"], "")
            pr = f"<span class='pill {cls}'>{esc(i['stage'])}</span>" if i["stage"] else ""
            if i["stale"]:
                pr += " <span class='pill warn' title='the note and the same-named module disagree on how far along it is; check the note'>check note</span>"
            note = f"<span class=mut>({esc(i['src'])} says {i['emoji']})</span> " if i["src"] in ("INDEX", "title words", "note words") else ""
            h.append(f"<tr{tag_attr(i['tags'])}><td>{link('ideas/' + i['file'], i['file'])}<div class=mut>{esc(i['title'][:90])}</div>{chips(i['tags'])}</td>"
                     f"<td>{note}{md(first_sentence(i['status'], 260)) if i['status'] else ''}</td>"
                     f"<td>{pr}</td><td class=num>{esc(i['touched'])}</td></tr>")
        h.append("</tbody></table>")
    h.append("</section>")

    # Parked
    h.append(f"<section class=pane id=parked><h2>Parked gates ({len(parked)}) &mdash; a tripwire reopens each</h2><table><thead><tr>"
             "<th>Gate</th><th>What and why</th><th>Since</th><th>Reopens when</th></tr></thead><tbody>")
    for g in parked:
        h.append(f"<tr{tag_attr(g['tags'])}><td><code>{esc(g['id'])}</code>{chips(g['tags'])}</td><td>{md(first_sentence(g['text']))}"
                 f"<details><summary>full row</summary><p>{md(g['text'])}</p></details></td>"
                 f"<td>{age_pill(g['since'])}</td><td>{md(g['clears'])}</td></tr>")
    h.append("</tbody></table>")
    h.append(f"<h2>Paused modules ({len(paused)}) &mdash; excluded from planning</h2><table><tbody>")
    for r in paused:
        h.append(f"<tr{tag_attr(r['tags'])}><td>{link(r['path'], r['name'])}</td><td>{r['done']}/{r['total']} tasks</td><td>{esc(r['touched'])}</td></tr>")
    h.append("</tbody></table></section>")

    h.append(f"</main><script>{JS}</script>")
    return "\n".join(h)


def main():
    owed = parse_plan()
    gates = parse_gates()
    ws = collect_workstreams(gates)
    ideas = collect_ideas(ws)
    owed = assign_tags(ws, ideas, gates, owed, load_rules())
    OUT.write_text(render(owed, gates, ws, ideas))
    print(f"wrote {OUT.relative_to(ROOT)}: {len(gates[0])} waiting, {len(gates[1])} parked, "
          f"{len(ws)} task records, {len(ideas)} ideas, {len(owed)} owed items")


if __name__ == "__main__":
    sys.exit(main())
