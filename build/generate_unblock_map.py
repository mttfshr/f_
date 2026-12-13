"""UNBLOCK_MAP.html: what holds what, from the `needs:` header of ideas/ notes.

Local only and gitignored. It quotes .specify/gates.md, so it is not part of the
notebook export. Run:  build/py.sh build/generate_unblock_map.py
"""
import html
import re
from collections import defaultdict

import ideas_header

ROOT = ideas_header.ROOT
OUT = ROOT / "UNBLOCK_MAP.html"

# kind of blocker -> label, color variable
KINDS = {"decide": ("Your decision", "--decide"),
         "work": ("Work or a test to do", "--work"),
         "wait": ("Parked until something happens", "--wait")}


def gate_rows():
    """ID -> (what it holds, what clears it)."""
    out = {}
    for line in (ROOT / ".specify" / "gates.md").read_text().splitlines():
        if re.match(r"\| [GP]-[a-z0-9-]+ \|", line):
            cells = [c.strip() for c in line.strip().strip("|").split("|")]
            out[cells[0]] = (cells[1], cells[-1])
    return out


def clip(text, n=220):
    text = re.sub(r"[`*]", "", text)
    return html.escape(text if len(text) <= n else text[:n].rsplit(" ", 1)[0] + " …")


def render():
    heads = {n.removesuffix(".md"): h for n, h in ideas_header.read_all().items()}
    gates = gate_rows()
    holds = defaultdict(list)
    for name, head in sorted(heads.items()):
        for need in head["needs"]:
            holds[need].append(name)

    def total(key, seen=()):
        below = set()
        for name in holds.get(key, []):
            if name not in seen:
                below |= {name} | total(name, (*seen, name))
        return below

    def note_link(name):
        return f'<a href="ideas/{name}.md">{name}</a>' if name in heads else html.escape(name)

    def note_card(name, via, seen):
        head = heads[name]
        others = [n for n in head["needs"] if n != via]
        also = f'<p class="also">also needs {", ".join(others)}</p>' if others else ""
        card = (f'<div class="card note"><h3>{note_link(name)} <small>{head["status"]}</small></h3>'
                f'<p>{clip(head["summary"])}</p>{also}</div>')
        return f'<li>{card}{children(name, (*seen, name))}</li>'

    def children(key, seen):
        items = [note_card(n, key, seen) for n in holds.get(key, []) if n not in seen]
        return f'<ul>{"".join(items)}</ul>' if items else ""

    def blocker(key):
        if key in gates:
            kind = "decide" if key.startswith("G-") else "wait"
            what, clears = gates[key]
            title = html.escape(key)
            body = f'<p>{clip(what)}</p><p class="clears"><b>Clears when:</b> {clip(clears)}</p>'
        else:
            kind, title = "work", note_link(key)
            body = f'<p>{clip(heads[key]["summary"]) if key in heads else ""}</p>'
        label, color = KINDS[kind]
        n = len(total(key))
        return (f'<section><div class="card blocker" style="--c:var({color})"><p class="kind">{label}</p>'
                f'<h2>{title}</h2><p class="count">holds {n} note{"s" * (n != 1)}</p>{body}</div>'
                f'{children(key, (key,))}</section>')

    # start from blockers that are not themselves waiting on something
    roots = [k for k in holds if not heads.get(k, {}).get("needs")]
    roots.sort(key=lambda k: (-len(total(k)), k))
    legend = "".join(f'<span style="--c:var({c})">{label}</span>' for label, c in KINDS.values())
    unused = len(set(gates) - set(holds))
    return f"""<!DOCTYPE html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>f_ unblock map</title><style>
:root{{color-scheme:light dark;--bg:#fcfcfb;--panel:#fff;--ink:#1a1a19;--ink2:#6b6a66;--line:#e4e3df;--work:#2a78d6;--decide:#eb6834;--wait:#1baf7a}}
@media(prefers-color-scheme:dark){{:root{{--bg:#1a1a19;--panel:#232322;--ink:#f2f1ed;--ink2:#a5a49e;--line:#383835;--work:#3987e5;--decide:#d95926;--wait:#199e70}}}}
*{{box-sizing:border-box}}body{{margin:0;padding:20px;background:var(--bg);color:var(--ink);font:13px/1.45 system-ui,sans-serif}}
h1{{font-size:15px;margin:0}}h2{{font-size:14px;margin:0}}h3{{font-size:13px;margin:0}}p{{margin:4px 0 0}}a{{color:inherit}}
small,.kind,.count,.also,.clears,footer,header p{{color:var(--ink2);font-weight:400;font-size:12px}}
.legend span{{display:inline-block;margin:8px 16px 0 0}}.legend span::before{{content:"";display:inline-block;width:10px;height:10px;border-radius:2px;background:var(--c);margin-right:6px}}
section,li{{display:flex;align-items:flex-start}}section{{margin-top:22px;overflow-x:auto}}
.card{{background:var(--panel);border:1px solid var(--line);border-radius:8px;padding:10px 12px;width:290px;flex:none;overflow-wrap:anywhere}}
.blocker{{border-left:5px solid var(--c)}}
ul{{list-style:none;margin:0;padding:0}}li{{position:relative;padding:0 0 8px 36px}}
li::before{{content:"";position:absolute;left:18px;top:20px;width:18px;border-top:2px solid var(--line)}}
li::after{{content:"";position:absolute;left:18px;top:0;bottom:0;border-left:2px solid var(--line)}}
li:first-child::after{{top:20px}}li:last-child::after{{bottom:auto;height:22px}}li:only-child::after{{display:none}}
section>ul>li:first-child::before{{left:0;width:36px}}
@media(max-width:700px){{section{{display:block}}section>ul{{margin-top:8px}}}}
</style></head><body><header><h1>What unblocks what</h1><p>Read left to right: a blocker, then what waits on it. Ordered by how many notes each holds.</p><div class="legend">{legend}</div></header>
{"".join(blocker(k) for k in roots)}
<footer><p>Only notes with a needs: line appear. {unused} rows in .specify/gates.md are named by no note.</p></footer></body></html>
"""


if __name__ == "__main__":
    OUT.write_text(render())
    print(f"wrote {OUT.name}")
