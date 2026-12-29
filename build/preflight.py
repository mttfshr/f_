#!/usr/bin/env python3
"""
preflight.py -- Part 1 of the module-preflight checklist as one command (.specify/preflight/, T011 skeleton).

    build/py.sh build/preflight.py f_name [--tests] [--json]

One module per run; more than one name is refused (the skill's one-module-at-a-time rule).  Static and
read-only: nothing here runs Max, a bench or a test, and nothing calls an LLM.

Report: one line per check,

    ok | RED | exempt | owed   <check>   <detail>   [source: <file or command the answer came from>]

  ok      the check ran and passed
  RED     the check ran and failed (fix it, or exempt it with a reason and a gate)
  exempt  a failure covered by an exemption with a reason and a gate (data, added in T013)
  owed    cannot be done here (a bench step, a live look); someone else owes it

Exit status: 0 no RED, 1 at least one RED, 2 usage error (no module, several, or an unknown module).

Checks (T012): patcher, drift, contracts, registration, readme, doc, helpfile, bypass, provenance, carryover, demo, console, livelook.  Each reuses the
library's own code and says so in `source`.  Exemptions-as-data (T013: tests/build/preflight_exemptions.json, a reason and a
gate per module and check) turn a RED into `exempt`; the existing code also carries its own exemptions (drift baseline, contracts NOT_APPLICABLE / KNOWN_ISSUES, launch
NOT_MODULES).  `--tests` (T014) adds the module's own tests plus the launch and menu tests, and prints bench files as
`owed`; the live-look `owed` lines (T022, check `livelook`) are always printed and never edit plan.md.
"""
import argparse
import contextlib
import hashlib
import io
import json
import re
import subprocess
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
PATCHERS_DIR = REPO_ROOT / "package" / "patchers"
HELP_DIR = REPO_ROOT / "package" / "help"
DOCS_DIR = REPO_ROOT / "docs" / "f-reference"
README = REPO_ROOT / "README.md"
EXEMPTIONS = REPO_ROOT / "tests" / "build" / "preflight_exemptions.json"
PACKAGE_DIR = REPO_ROOT / "package"
PROVENANCE = REPO_ROOT / "docs" / "provenance.md"
DOC_URL = "https://github.com/mttfshr/f_/blob/main/docs/f-reference/"
GATES = REPO_ROOT / ".specify" / "gates.md"
DEMOS = REPO_ROOT / ".specify" / "demos" / "status.md"
CONSOLE_RECORD = REPO_ROOT / "tests" / "records" / "console.json"
CONSOLE_KNOWN = REPO_ROOT / "tests" / "records" / "console_known.json"

for _d in ("build", "tests/lib", "tests/build", "tests/contracts"):   # appended: never shadow a build/ module
    if str(REPO_ROOT / _d) not in sys.path:
        sys.path.append(str(REPO_ROOT / _d))

STATUSES = ("ok", "RED", "exempt", "owed")


class Result:
    """One report line. `source` says which file or command the status came from (the Claims rule)."""

    def __init__(self, check, status, detail, source):
        if status not in STATUSES:
            raise ValueError(f"status {status!r} is not one of {STATUSES}")
        if not source:
            raise ValueError(f"check {check!r}: every line needs a source")
        self.check, self.status, self.detail, self.source = check, status, detail, source

    def as_dict(self):
        return {"check": self.check, "status": self.status, "detail": self.detail, "source": self.source}

    def line(self):
        detail = f"  {self.detail}" if self.detail else ""
        return f"{self.status:<6} {self.check:<12}{detail}  [source: {self.source}]"


def rel(path):
    try:
        return str(Path(path).relative_to(REPO_ROOT))
    except ValueError:
        return str(path)


def check_patcher(module, ctx):
    path = ctx["patchers_dir"] / f"{module}.maxpat"
    if path.exists():
        return [Result("patcher", "ok", "shipped patcher exists", rel(path))]
    return [Result("patcher", "RED", "no shipped patcher", rel(path))]


def default_ctx():
    return {"patchers_dir": PATCHERS_DIR, "help_dir": HELP_DIR, "docs_dir": DOCS_DIR, "readme": README,
            "exemptions": EXEMPTIONS, "package_dir": PACKAGE_DIR, "provenance": PROVENANCE,
            "demos": DEMOS, "console_record": CONSOLE_RECORD, "console_known": CONSOLE_KNOWN,
            "src_dir": REPO_ROOT / "src", "repo_root": REPO_ROOT, "checks": None, "run_tests": None}


def names_module(line, module):
    """True if a library-wide validator's problem string names this module (with or without the f_ prefix).
    The validators take no module argument, so the report filters their text (T003, inferred)."""
    bare = module[2:] if module.startswith("f_") else module
    pat = r"(?<![A-Za-z0-9_])(?:f_)?" + re.escape(bare) + r"(?![A-Za-z0-9_])"
    return re.search(pat, line) is not None


def _problem_lines(text):
    return [ln.strip() for ln in str(text).splitlines() if ln.strip() and not ln.strip().startswith("checks failed")]


def check_patcher(module, ctx):
    path = ctx["patchers_dir"] / f"{module}.maxpat"
    if path.exists():
        return [Result("patcher", "ok", "shipped patcher exists", rel(path))]
    return [Result("patcher", "RED", "no shipped patcher", rel(path))]


def check_drift(module, ctx):
    import drift
    import test_drift
    src = "build/drift.py + tests/build/drift_baseline.json (test_drift.problems)"
    cur = test_drift._summary(drift.report(module))
    base = test_drift.load_baseline().get(module)
    probs = test_drift.problems(cur, base)
    if probs:
        return [Result("drift", "RED", "; ".join(probs), src)]
    if base is not None:
        why = base.get("reason") or f"baselined {base['status']} {base.get('counts', '')}".strip()
        return [Result("drift", "exempt", why, src)]
    return [Result("drift", "ok", "reproduces exactly from its definition", src)]


def check_contracts(module, ctx):
    import test_module_contracts as tmc
    src = "tests/contracts/test_module_contracts.py (_check_module)"
    if module in tmc.NOT_APPLICABLE:
        return [Result("contracts", "exempt", tmc.NOT_APPLICABLE[module], src + " NOT_APPLICABLE")]
    path = ctx["patchers_dir"] / f"{module}.maxpat"
    buf = io.StringIO()
    try:
        with contextlib.redirect_stdout(buf):             # _check_module prints XFAIL lines
            _, unexpected = tmc._check_module(path)
    except Exception as e:
        return [Result("contracts", "RED", f"could not analyze: {type(e).__name__}: {e}"[:200], src)]
    if unexpected:
        return [Result("contracts", "RED", "; ".join(unexpected), src)]
    known = [ln.strip() for ln in buf.getvalue().splitlines() if "XFAIL" in ln]
    if known:
        return [Result("contracts", "exempt", f"{len(known)} known issue(s) in KNOWN_ISSUES", src)]
    return [Result("contracts", "ok", "no undriven or unused params, port gaps or cross-wiring", src)]


def check_registration(module, ctx):
    import generate_launch as gl
    import generate_menu as gm
    src = "build/generate_launch.validate + build/generate_menu.validate, problems filtered to this module"
    if module in gl.NOT_MODULES:
        return [Result("registration", "exempt", "dependency, not a module (generate_launch.NOT_MODULES)", src)]
    problems = []
    for label, fn in (("launch", lambda: gl.validate(gl.parse_readme(ctx["readme"].read_text(encoding="utf-8")))),
                      ("menu", lambda: gm.validate(gm.load_menu(),
                                                   gl.parse_readme(ctx["readme"].read_text(encoding="utf-8"))))):
        try:
            fn()
        except Exception as e:
            problems += [f"{label}: {ln}" for ln in _problem_lines(e) if names_module(ln, module)]
    if problems:
        return [Result("registration", "RED", "; ".join(problems), src)]
    return [Result("registration", "ok", "in the README table and the menu, no problem names it", src)]


def check_readme(module, ctx):
    import generate_launch as gl
    src = "README.md Patches table (generate_launch.parse_readme, MAX_DESC)"
    if module in gl.NOT_MODULES:
        return [Result("readme", "exempt", "dependency, not a module (generate_launch.NOT_MODULES)", src)]
    rows = {n: d for _, rs in gl.parse_readme(ctx["readme"].read_text(encoding="utf-8")) for n, d in rs}
    if module not in rows:
        return [Result("readme", "RED", "no row in the Patches table", src)]
    n = len(rows[module])
    if n > gl.MAX_DESC:
        return [Result("readme", "RED", f"description is {n} chars (limit {gl.MAX_DESC})", src)]
    return [Result("readme", "ok", f"row present, {n} chars (limit {gl.MAX_DESC})", src)]


# A doc with fewer words than this outside its title, ## Provenance and ## Sources is a stub.
STUB_WORDS = 100
_NAME = r"[A-Za-z_][A-Za-z0-9_]*"
_RANGE = re.compile(rf"`({_NAME})`\s*(?:\.\.\.|\.\.|…|-|–|—|to|through)\s*`({_NAME})`")


def doc_words(text):
    """Words of description: everything but the title and the ## Provenance and ## Sources sections."""
    body = re.sub(r"^## (?:Provenance|Sources)\b.*?(?=^## |\Z)", "", text, flags=re.M | re.S)
    return len(re.sub(r"^# .*$", "", body, flags=re.M).split())


def range_members(a, b, order):
    """The names a written range `a` ... `b` stands for.  gain1 - gain3 and ink1_h - ink3_h count up their
    one differing number; any other pair (phase_r_x ... phase_b_y) is the run from a to b in definition
    order, limited to names with the two ends' shared prefix."""
    pa, pb = re.split(r"(\d+)", a), re.split(r"(\d+)", b)
    if len(pa) == len(pb):
        diff = [i for i, (x, y) in enumerate(zip(pa, pb)) if x != y]
        if len(diff) == 1 and diff[0] % 2:
            i = diff[0]
            return ["".join(pa[:i] + [str(n).zfill(len(pa[i]))] + pa[i + 1:])
                    for n in range(int(pa[i]), int(pb[i]) + 1)]
    prefix = a[:next((i for i, (x, y) in enumerate(zip(a, b)) if x != y), min(len(a), len(b)))]
    if prefix and a in order and b in order:
        return [n for n in order[order.index(a):order.index(b) + 1] if n.startswith(prefix)]
    return []


def unmentioned_controls(params, text):
    """Names of the UI controls the doc never mentions.  A control counts as mentioned by its definition
    name anywhere, by its message name (route_name) at the start of a code span, by its panel label in the
    first column of a table, or inside a written range."""
    import build_patcher as bp
    controls = [p for p in params
                if p.get("type") not in ("bypass", "internal") and p.get("ui", True) is not False]
    in_range = set()
    for order in ([p["name"] for p in controls], [bp.route_token(p) for p in controls]):
        for a, b in _RANGE.findall(text):
            in_range.update(range_members(a, b, order))

    rows = re.findall(r"^\|([^|\n]*)\|", text, re.M)
    labels = {part.strip(" `*").lower() for cell in rows for part in re.split(r" / |,", cell)}

    def mentioned(p):
        name, token = p["name"], bp.route_token(p)
        return (name in in_range or token in in_range or (p.get("label") or "").lower() in labels - {""}
                or re.search(rf"(?<![A-Za-z0-9_]){re.escape(name)}(?![A-Za-z0-9_])", text) is not None
                or re.search(rf"`{re.escape(token)}(?![A-Za-z0-9_])", text) is not None)

    return [p["name"] for p in controls if not mentioned(p)]


def check_doc(module, ctx):
    import generate_launch as gl
    import build_patcher as bp
    path = ctx["docs_dir"] / f"{module}.md"
    definition = ctx["src_dir"] / module / "definition.py"
    src = f"{rel(path)} against {rel(definition)}"
    if module in gl.NOT_MODULES:
        return [Result("doc", "exempt", "dependency, not a module (generate_launch.NOT_MODULES)", rel(path))]
    if (ctx["repo_root"] / ".specify" / "paused" / module).is_dir():
        return [Result("doc", "exempt", "paused module, doc not judged", f".specify/paused/{module}")]
    if not path.exists():
        return [Result("doc", "RED", "no docs/f-reference doc", rel(path))]
    text = path.read_text(encoding="utf-8")
    problems = []
    words = doc_words(text)
    if words < STUB_WORDS:
        problems.append(f"stub: {words} words of description (need {STUB_WORDS})")
    if definition.exists():
        try:
            params = bp.load_definition(definition).get("params", [])
        except Exception as e:
            return [Result("doc", "RED", f"cannot read definition: {type(e).__name__}: {e}"[:200], src)]
        missing = unmentioned_controls(params, text)
        if missing:
            problems.append(f"{len(missing)} control(s) never mentioned: {', '.join(missing)}")
    if problems:
        return [Result("doc", "RED", "; ".join(problems), src)]
    return [Result("doc", "ok", "not a stub, every UI control mentioned", src)]


def check_helpfile(module, ctx):
    import generate_launch as gl
    import helpfile_fit
    help_path = ctx["help_dir"] / f"{module}.maxhelp"
    src = f"build/helpfile_fit.py on {rel(ctx['patchers_dir'] / (module + '.maxpat'))} and {rel(help_path)}"
    if module in gl.NOT_MODULES:
        return [Result("helpfile", "exempt", "dependency, not a module (generate_launch.NOT_MODULES)", src)]
    if not help_path.exists():
        return [Result("helpfile", "RED", "no helpfile", rel(help_path))]
    try:
        r = helpfile_fit.check(module[2:], ctx["patchers_dir"], ctx["help_dir"])
    except Exception as e:
        return [Result("helpfile", "RED", f"cannot measure: {type(e).__name__}: {e}"[:200], src)]
    (fw, fh), (cr, cb) = r["frame"], r["content"]
    if r["embeds"] != 1:
        return [Result("helpfile", "RED", f"{r['embeds']} embeds of {module}.maxpat in its helpfile (need 1)", src)]
    ew, eh = r["embed"]
    out = []
    if not all(r["embed_fits"]):
        out.append(Result("helpfile", "RED",
                          f"helpfile embed {ew:.0f}x{eh:.0f} is smaller than the frame {fw:.0f}x{fh:.0f}: cropped", src))
    else:
        out.append(Result("helpfile", "ok", f"embed {ew:.0f}x{eh:.0f} covers the frame {fw:.0f}x{fh:.0f}", src))
    if not all(r["content_fits"]):
        # PG5 / T001: past-the-frame content is unexplained and not yet enforceable; someone has to look.
        out.append(Result("content-fit", "owed",
                          f"content reaches {cr:.1f}x{cb:.1f} past the {fw:.0f}x{fh:.0f} frame (more than "
                          f"{helpfile_fit.FRAME_SLACK} px): look in Max, not enforced yet (preflight tasks T001)", src))
    else:
        out.append(Result("content-fit", "ok", f"content to {cr:.1f}x{cb:.1f} fits the frame", src))
    return out


def bypass_kind(patcher):
    """'native' (an attrui bound to @bypass), 'param' (bypass_gate present, no native attrui), or 'none'.
    Read from the shipped patcher, which is what actually runs."""
    boxes = [b["box"] for b in patcher["patcher"]["boxes"]]
    if any(b.get("maxclass") == "attrui" and b.get("attr") == "bypass" for b in boxes):
        return "native"
    return "param" if "bypass_gate" in json.dumps(patcher) else "none"


def check_bypass(module, ctx):
    path = ctx["patchers_dir"] / f"{module}.maxpat"
    src = f"{rel(path)} (bypass control; convention in gates row G-bypass-native)"
    try:
        kind = bypass_kind(json.loads(path.read_text()))
    except Exception as e:
        return [Result("bypass", "RED", f"cannot read patcher: {type(e).__name__}: {e}"[:200], src)]
    if kind == "param":
        return [Result("bypass", "ok", "bypass drives a bypass_gate Param", src)]
    if kind == "none":
        return [Result("bypass", "ok", "no bypass control (nothing to convert)", src)]
    return [Result("bypass", "RED", "native @bypass: convert to bypass_mode \"param\" or exempt with gate G-bypass-native", src)]


def md_section(text, title):
    m = re.search(rf"^## {title}[ \t]*$(.*?)(?=^## |\Z)", text, re.M | re.S)
    return m.group(1).strip() if m else ""


def source_items(section):
    """One string per source line in a `## Sources` section, wrapped lines joined."""
    items = []
    for line in section.splitlines():
        if not line.strip():
            continue
        if items and line[0] in " \t" and not re.match(r"\s*(?:[-*]|\d+\.) ", line):
            items[-1] += " " + line.strip()
        else:
            items.append(re.sub(r"^\s*(?:[-*]|\d+\.) ", "", line).strip())
    return items


def check_carryover(module, ctx):
    """Every source in the spec and the idea notes it names reaches the reference doc's ## Provenance."""
    import generate_launch as gl
    src = 'spec and idea-note ## Sources against the reference doc ## Provenance'
    if module in gl.NOT_MODULES:
        return [Result("carryover", "exempt", "dependency, not a module (generate_launch.NOT_MODULES)", src)]
    root = ctx["repo_root"]
    read = lambda p: p.read_text(encoding="utf-8") if p.exists() else ""     # noqa: E731
    specs = [read(root / ".specify" / d / module / "spec.md") for d in ("", "stable", "paused")]
    body = md_section(read(ctx["docs_dir"] / f"{module}.md"), "Provenance")
    sections = [md_section(t, "Sources") for t in specs if t]
    notes = sorted(set(re.findall(r"ideas/[\w./-]+?\.md", "\n".join(sections) + body)))
    missing_notes = [n for n in notes if not (root / n).exists()]
    sections += [md_section(read(root / n), "Sources") for n in notes]
    links, unlinked = set(), []
    for item in (i for s in sections for i in source_items(s)):
        if re.search(r"Took:\s*nothing", item, re.I):
            continue
        found = [u.rstrip(".,;:/") for u in re.findall(r"https?://[^\s)\]>\"'`]+", item)]
        links.update(found)
        if not found and not re.search(r"ideas/[\w./-]+\.md|none consulted", item, re.I):
            unlinked.append(item)
    missing = sorted(u for u in links if u not in body) + [f"{n} (named, not found)" for n in missing_notes]
    out = []
    if missing:
        out.append(Result("carryover", "RED", "recorded but not in ## Provenance: " + ", ".join(missing), src))
    if unlinked:
        out.append(Result("carryover", "owed", f"{len(unlinked)} source(s) without a link, confirm by eye: "
                          + " | ".join(i[:80] for i in unlinked), src))
    if not out:
        seen = f"{len(links)} linked source(s) carried over" if any(sections) else "no ## Sources recorded upstream"
        out.append(Result("carryover", "ok", seen, src))
    return out


def check_provenance(module, ctx):
    """Confirms what was recorded arrived (docs/provenance.md, "Recording sources"); judges no content."""
    import generate_launch as gl
    src = 'docs/provenance.md "Recording sources"'
    if module in gl.NOT_MODULES:
        return [Result("provenance", "exempt", "dependency, not a module (generate_launch.NOT_MODULES)", src)]
    read = lambda p: p.read_text(encoding="utf-8") if p.exists() else ""     # noqa: E731
    problems = []
    doc = read(ctx["docs_dir"] / f"{module}.md")
    m = re.search(r"^## Provenance[ \t]*$(.*?)(?=^## |\Z)", doc, re.M | re.S)
    body = m.group(1).strip() if m else ""
    if not body:
        problems.append("reference doc has no ## Provenance section")
    helpfile = read(ctx["help_dir"] / f"{module}.maxhelp").replace("\\/", "/")
    if f"{DOC_URL}{module}.md" not in helpfile:
        problems.append("helpfile does not link the reference doc by web address")
    code = "".join(read(p) for p in sorted((ctx["src_dir"] / module).glob("*.gen")))
    index = read(ctx["package_dir"] / "license.md")
    for name in sorted(set(re.findall(r"licenses/([\w.-]+\.txt)", body + code))):
        if not (ctx["package_dir"] / "licenses" / name).exists():
            problems.append(f"licenses/{name} is named but missing")
        elif f"licenses/{name}" not in index:
            problems.append(f"licenses/{name} is not listed in package/license.md")
    if not re.search(rf"^\| `{re.escape(module)}` \|", read(ctx["provenance"]), re.M):
        problems.append("no row in the level table in docs/provenance.md")
    if problems:
        return [Result("provenance", "RED", "; ".join(problems), src)]
    return [Result("provenance", "ok", "section, helpfile link, notices and level row present", src)]


def demo_rows(path):
    """(demo, stage, modules) for each row of the demo status table."""
    rows = []
    for line in path.read_text().splitlines() if path.exists() else []:
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if len(cells) >= 5 and cells[0].startswith("demo_"):
            rows.append((cells[0], cells[1], re.findall(r"f_\w+", cells[4])))
    return rows


def check_demo(module, ctx):
    """A built demo patch lists the module. Coverage as CLAUDE.md "Demos": not demo_sampleplatter or an f_example_*
    patch. `owed`, not RED: a missing demo is shown without blocking close-out."""
    src = ".specify/demos/status.md (Modules column)"
    import generate_launch
    if module == "f_modules" or module in generate_launch.NOT_MODULES:
        return [Result("demo", "exempt", "needs no demo (CLAUDE.md, Demos)", src)]
    if (ctx["repo_root"] / ".specify" / "paused" / module).is_dir():
        return [Result("demo", "exempt", "paused module", src)]
    rows = [(d, st) for d, st, mods in demo_rows(ctx["demos"])
            if module in mods and d != "demo_sampleplatter" and not d.startswith(("demo_example", "f_example"))]
    built = [f"{d} ({st})" for d, st in rows if st != "unbuilt"]
    if built:
        return [Result("demo", "ok", "shown in " + ", ".join(built), src)]
    detail = f"only unbuilt stubs: {', '.join(d for d, _ in rows)}" if rows else "no demo row lists it"
    return [Result("demo", "owed", detail, src)]


def check_console(module, ctx):
    """Warnings and errors Max printed when the contract bench last loaded it, against the known lines.  Nothing
    here runs Max, so a missing record, one made from a different patcher, or one without warnings is `owed`."""
    import maxlog
    record = ctx["console_record"]
    src = f"{rel(record)} (written by {LIBRARY_BENCH_PATH}); known lines: {rel(ctx['console_known'])}"
    entry = (json.loads(record.read_text()) if record.exists() else {}).get(module)
    path = ctx["patchers_dir"] / f"{module}.maxpat"
    if entry is None:
        return [Result("console", "owed", "no record: run the module contract bench", src)]
    if entry["patcher_sha"] != hashlib.sha1(path.read_bytes()).hexdigest():
        return [Result("console", "owed", f"record of {entry['date']} is for an older patcher: rerun the bench", src)]
    known = maxlog.load_known(ctx["console_known"])
    seen = [(line["level"], line["text"]) for line in entry.get("lines", [])]
    seen += [("error", e) for e in entry["errors"]]
    unknown = sorted({f"{lv}: {t}" for lv, t in seen if not maxlog.known_entry(known, lv, t, module)})
    if unknown:
        return [Result("console", "RED", f"{len(unknown)} unknown line(s) on load: {'; '.join(unknown)[:200]}", src)]
    if "lines" not in entry:
        return [Result("console", "owed", f"record of {entry['date']} has no warnings: rerun the bench", src)]
    gates = sorted({maxlog.known_entry(known, lv, t, module)["gate"] for lv, t in seen})
    tail = f"; {len(set(seen))} known (gate {', '.join(gates)})" if seen else ""
    return [Result("console", "ok", f"no unknown warnings or errors on load ({entry['date']}){tail}", src)]


def check_livelook(module, ctx):
    """Part 2b (T022): the looks only Matt can take, in Max. Always `owed`: nothing here can see whether he has.
    The lines are for pasting into plan.md "Owed to Matt"; this tool never edits plan.md."""
    src = "spec.md section C (2b); gates.md P-console"
    out = [Result("livelook", "owed", f"open {module} in Max: defaults give something sensible", src)]
    if (ctx["help_dir"] / f"{module}.maxhelp").exists():
        out.append(Result("livelook", "owed",
                          f"open the {module} helpfile in Max: nothing clipped, no console lines (warnings included) beyond the known ones (build/check_console.py)", src))
    return out


LIBRARY_BENCH_PATH = "tests/contracts/bench_modules.py"

# Each check is fn(module, ctx) -> [Result].  ctx carries paths so tests can point at synthetic trees.
CHECKS = [check_patcher, check_drift, check_contracts, check_registration, check_readme, check_doc,
          check_helpfile, check_bypass, check_provenance, check_carryover, check_demo, check_console, check_livelook]


CHECK_NAMES = ("patcher", "drift", "contracts", "registration", "readme", "doc", "helpfile", "content-fit", "bypass", "provenance", "carryover", "demo", "console", "livelook")


def load_exemptions(path):
    """{module: {check: {"reason", "gate"}}}; a missing file means no exemptions."""
    path = Path(path)
    return json.loads(path.read_text())["modules"] if path.exists() else {}


def gate_ids(path=GATES):
    """IDs of the rows in gates.md (first column, e.g. G-bypass-native, P-console)."""
    return set(re.findall(r"^\|\s*([GP]-[A-Za-z0-9_-]+)\s*\|", Path(path).read_text(encoding="utf-8"), re.M))


def apply_exemptions(module, results, exemptions):
    """RED -> exempt where the module has an exemption for that check. Other statuses are untouched."""
    mine = exemptions.get(module, {})
    out = []
    for r in results:
        e = mine.get(r.check)
        if r.status == "RED" and e:
            r = Result(r.check, "exempt", f"{e['reason']} (gate {e['gate']}; was: {r.detail})",
                       f"{rel(EXEMPTIONS)}; {r.source}")
        out.append(r)
    return out


def run_checks(module, ctx=None, exempt=True):
    ctx = {**default_ctx(), **(ctx or {})}
    results = []
    for fn in ctx["checks"] or CHECKS:
        results.extend(fn(module, ctx))
    if exempt:
        results = apply_exemptions(module, results, load_exemptions(ctx["exemptions"]))
    return results


LIBRARY_TESTS = ("tests/build/test_launch.py", "tests/build/test_generate_menu.py")
LIBRARY_BENCH = LIBRARY_BENCH_PATH


def module_test_dir(module, tests_root=None):
    """tests/modules/<name>/ for f_<name> (a few dirs keep the f_ prefix, e.g. f_lfo); None if there is none."""
    root = Path(tests_root) if tests_root else REPO_ROOT / "tests" / "modules"
    for name in (module[2:], module):
        if (root / name).is_dir():
            return root / name
    return None


def tests_for(module, tests_root=None):
    """([test files], [bench files]) as repo-relative paths: the module's test_*.py and bench_*.py, then the
    library-wide launch and menu tests (and the module contract bench, owed)."""
    d = module_test_dir(module, tests_root)
    tests = sorted(rel(p) for p in d.glob("test_*.py")) if d else []
    bench = sorted(rel(p) for p in d.glob("bench_*.py")) if d else []
    return tests + list(LIBRARY_TESTS), bench + [LIBRARY_BENCH]


def run_test_files(files):
    """Run tests/run.sh -q on files. Returns (exit code, output). The only place preflight starts a process."""
    p = subprocess.run([str(REPO_ROOT / "tests" / "run.sh"), "-q", *files], cwd=REPO_ROOT,
                       capture_output=True, text=True)
    return p.returncode, p.stdout + p.stderr


def check_tests(module, ctx):
    """Opt-in (--tests). Runs the module's tests and the launch and menu tests; bench files are never run."""
    files, bench = tests_for(module, ctx.get("tests_root"))
    runner = ctx.get("run_tests") or run_test_files
    cmd = "tests/run.sh -q " + " ".join(files)
    code, output = runner(files)
    log = re.search(r"\(log: ([^)]+)\)|full log: ([^)\s]+)", output)
    where = f"{cmd}" + (f" (log {next(g for g in log.groups() if g)})" if log else "")
    if code == 0:
        out = [Result("tests", "ok", f"{len(files)} test file(s) passed", where)]
    else:
        tail = " | ".join(ln.strip() for ln in output.strip().splitlines()[-3:])
        out = [Result("tests", "RED", f"exit {code}: {tail}"[:300], where)]
    for b in bench:
        out.append(Result("bench", "owed", f"{b} not run (needs Max in the foreground; ask Matt first)",
                          "CLAUDE.md session rules: no bench runs without asking"))
    return out


def exit_code(results):
    return 1 if any(r.status == "RED" for r in results) else 0


def render_text(module, results):
    counts = {s: sum(r.status == s for r in results) for s in STATUSES}
    head = f"preflight {module}: " + ", ".join(f"{counts[s]} {s}" for s in STATUSES)
    return "\n".join([head] + [r.line() for r in results])


def render_json(module, results):
    return json.dumps({"module": module, "exit": exit_code(results), "results": [r.as_dict() for r in results]},
                      indent=2)


def main(argv, ctx=None):
    ap = argparse.ArgumentParser(prog="preflight.py", description="Part 1 readiness report for ONE f_ module.")
    ap.add_argument("modules", nargs="*", help="module name, e.g. f_halftone")
    ap.add_argument("--tests", action="store_true",
                    help="also run the module's tests and the launch and menu tests; list bench files as owed")
    ap.add_argument("--json", action="store_true", help="machine-readable report")
    args = ap.parse_args(argv)
    if len(args.modules) != 1:
        print("preflight takes exactly one module name (no batch mode, by design)", file=sys.stderr)
        return 2
    module = args.modules[0]
    if module.endswith(".maxpat"):
        module = module[:-len(".maxpat")]
    ctx = {**default_ctx(), **(ctx or {})}
    if not module.startswith("f_") or not (ctx["patchers_dir"] / f"{module}.maxpat").exists():
        print(f"unknown module {module!r}: expected a shipped f_ patcher in {rel(ctx['patchers_dir'])}",
              file=sys.stderr)
        return 2
    results = run_checks(module, ctx)
    if args.tests:
        results += check_tests(module, ctx)
    print(render_json(module, results) if args.json else render_text(module, results))
    return exit_code(results)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
