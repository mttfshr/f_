"""
test_launch.py -- offline checks of build/generate_launch.py and the committed
package/extras/f_Launch.maxpat (the package homepatcher). No Max needed.

Two layers, like the rest of tests/:
  1. the committed file against the README and the package: up to date, valid structure,
     every module listed exactly once, a name is clickable iff its helpfile exists, and each
     button is wired button -> "loadunique <name>.maxhelp" -> pcontrol
  2. mutation checks that the generator's validation really does reject a too-long
     description, a duplicate row, a README row with no patcher, an unparseable row, ...

Run:  tests/run.sh tests/build/test_launch.py
If test 1 fails with "stale": edit the README, then regenerate
  build/py.sh build/generate_launch.py
"""
import paths as _paths
import copy
import json
import os
import sys

from harness import check, run

ROOT = str(_paths.REPO)
import generate_launch as gl      # noqa: E402


def _groups():
    return gl.parse_readme(gl.README.read_text(encoding="utf-8"))


def _committed():
    return json.loads(gl.OUT.read_text(encoding="utf-8"))["patcher"]


def _raises(fn, *args):
    try:
        fn(*args)
    except gl.LaunchError:
        return 1
    return 0


def _scope_problems(scope):
    ids = [b["box"]["id"] for b in scope["boxes"]]
    idset = set(ids)
    dup = [x for x in idset if ids.count(x) > 1]
    dangling = [e for ln in scope.get("lines", [])
                for e in (ln["patchline"]["source"][0], ln["patchline"]["destination"][0]) if e not in idset]
    return len(dup) + len(dangling)


def _tabs(d):
    return [b["box"] for b in d["boxes"]]


def _name_boxes(tab):
    """The name under each card."""
    return [b["box"] for b in tab["patcher"]["boxes"] if b["box"].get("varname", "").startswith("card_")]


def _module(box):
    return box["varname"].split("_", 1)[1]


def test_committed_file_is_current():
    text, _ = gl.generate()
    on_disk = gl.OUT.read_text(encoding="utf-8") if gl.OUT.exists() else ""
    check("f_Launch.maxpat differs from a fresh generate (stale if 1)", 0 if on_disk == text else 1, 0)


def test_structure():
    d = _committed()
    tabs = gl.launcher_tabs(_groups())
    check("root patcher hidden from tabs (showrootpatcherontab)", d.get("showrootpatcherontab"), 0)
    check("tab count: Lessons plus the bar's menus", len(_tabs(d)), len(tabs) + 1)
    check("every tab patcher has showontab 1", sum(t["patcher"].get("showontab") != 1 for t in _tabs(d)), 0)
    check("root scope: duplicate ids + dangling lines", _scope_problems(d), 0)
    check("tab scopes: duplicate ids + dangling lines", sum(_scope_problems(t["patcher"]) for t in _tabs(d)), 0)
    check("tab labels not matching the bar's menus (1 = mismatch)",
          0 if [t["text"] for t in _tabs(d)] == [gl.tab_box_text(n) for n in [gl.DEMO_TAB] + [n for n, _ in tabs]] else 1, 0)
    for t, (label, sections) in zip(_tabs(d)[1:], tabs):
        heads = [b["box"]["text"] for b in t["patcher"]["boxes"] if b["box"].get("fontface") == 1]
        check(f"{label}: section headings differ (1 = mismatch)", 0 if heads == [s for s, _ in sections] else 1, 0)


def test_a_module_the_bar_does_not_file_is_refused():
    groups = _groups() + [("Extra", [("f_not_filed", "A README row bar.py knows nothing of")])]
    check("unfiled README module is rejected", _raises(gl.launcher_tabs, groups), 1)


def test_every_module_listed_exactly_once():
    d = _committed()
    listed = [_module(b) for t in _tabs(d) for b in _name_boxes(t)]
    want = {n for _, rows in _groups() for n, _ in rows}
    check("modules listed but not in the README, or in the README but not listed", len(set(listed) ^ want), 0)
    check("module names listed more than once", len(listed) - len(set(listed)), 0)
    # pfft~ inner subpatches are dependencies (gl.NOT_MODULES convention),
    # not modules -- exempt like generate_launch.validate does.
    on_disk = {p.stem for p in gl.PATCHERS_DIR.glob("*.maxpat")} - gl.NOT_MODULES - gl.parked(listed)
    check("modules listed but not in package/patchers, or the reverse", len(set(listed) ^ on_disk), 0)


def test_clickable_iff_helpfile_and_wired():
    d = _committed()
    wrong_kind = unwired = 0
    for t in _tabs(d):
        boxes = {b["box"]["id"]: b["box"] for b in t["patcher"]["boxes"]}
        out = {}
        for ln in t["patcher"]["lines"]:
            pl = ln["patchline"]
            out.setdefault(pl["source"][0], []).append(pl["destination"][0])
        opens = {b["varname"].split("_", 1)[1]: b for b in boxes.values()
                 if b.get("varname", "").startswith("open_")}
        for nb in _name_boxes(t):
            name = _module(nb)
            has_help = (gl.HELP_DIR / f"{name}.maxhelp").exists()
            if (name in opens) != has_help:
                wrong_kind += 1
                continue
            if has_help:
                msgs = [boxes[x] for x in out.get(opens[name]["id"], [])]
                ok = (len(msgs) == 1 and msgs[0]["text"] == f"loadunique {name}.maxhelp"
                      and any(boxes[y]["text"] == "pcontrol" for y in out.get(msgs[0]["id"], [])))
                unwired += 0 if ok else 1
    check("names whose clickable/grayed state disagrees with helpfile existence", wrong_kind, 0)
    check("buttons not wired button -> loadunique <name>.maxhelp -> pcontrol", unwired, 0)


def test_thumbnails_and_hover_text():
    shown, silent, overlap = [], 0, 0
    for t in _tabs(_committed()):
        boxes = [b["box"] for b in t["patcher"]["boxes"]]
        shown += [b["pic"].removesuffix("_thumb.png") for b in boxes if b["maxclass"] == "fpic"]
        silent += sum(not b.get("hint") for b in boxes
                      if b["maxclass"] in ("fpic", "ubutton") or b.get("varname", "").startswith("card_"))
        cards = [b["presentation_rect"] for b in boxes if b["maxclass"] in ("fpic", "panel")]
        overlap += sum(a[0] < c[0] + c[2] and c[0] < a[0] + a[2] and a[1] < c[1] + c[3] and c[1] < a[1] + a[3]
                       for i, a in enumerate(cards) for c in cards[i + 1:])
        overlap += sum(c[0] + c[2] > gl.WIN_W for c in cards)
    have = {p.name.removesuffix("_thumb.png") for p in gl.THUMB_DIR.glob("*_thumb.png")}
    check("thumbnails on disk but not shown, or the reverse", len(set(shown) ^ have), 0)
    check("cards without hover text", silent, 0)
    check("pictures that overlap or run off the window", overlap, 0)


def test_new_patch_button_on_every_tab():
    bad = 0
    for t in _tabs(_committed()):
        boxes = {b["box"]["id"]: b["box"] for b in t["patcher"]["boxes"]}
        out = {ln["patchline"]["source"][0]: ln["patchline"]["destination"][0] for ln in t["patcher"]["lines"]}
        btns = [i for i, b in boxes.items() if b["maxclass"] == "textbutton" and b["text"] == gl.NEW_TEXT]
        ok = len(btns) == 1 and boxes.get(out.get(out.get(btns[0])), {}).get("text") == f"js {gl.NEW_SCRIPT}"
        bad += 0 if ok else 1
    check("tabs without a wired New patch button", bad, 0)
    check("new-patch script missing (1 = missing)",
          0 if (gl.REPO_ROOT / "package" / "javascript" / gl.NEW_SCRIPT).exists() else 1, 0)


def test_demos_tab():
    boxes = {b["box"]["id"]: b["box"] for b in _tabs(_committed())[0]["patcher"]["boxes"]}
    out = {ln["patchline"]["source"][0]: ln["patchline"]["destination"][0]
           for ln in _tabs(_committed())[0]["patcher"]["lines"]}
    opens = {b["varname"].removeprefix("rundemo_"): i for i, b in boxes.items()
             if b.get("varname", "").startswith("rundemo_")}
    on_disk = {p.stem.removeprefix("f_demo_") for p in gl.EXAMPLES_DIR.glob("f_demo_*.maxpat")}
    check("demo patches and demo rows differ", len(set(opens) ^ on_disk), 0)
    check("demo rows not wired to loadunique f_demo_<file>.maxpat",
          sum(boxes[out[i]]["text"] != f"loadunique f_demo_{f}.maxpat" for f, i in opens.items()), 0)
    sections = [s for col in gl.load_demos() for s in col]
    texts = [b["text"] for b in boxes.values() if b["maxclass"] == "comment"]
    check("headings not followed by their intro line",
          sum(texts[texts.index(head) + 1] != intro for head, intro, _ in sections), 0)
    check("demos on the tab out of the order in demos.py (1 = mismatch)",
          0 if list(opens) == [d[0] for _, _, demos in sections for d in demos if d[0] in on_disk] else 1, 0)


def test_validation_rejects_bad_readmes():
    good = _groups()
    check("real README passes validate()", 0 if not _raises(gl.validate, good) else 1, 0)

    long_desc = copy.deepcopy(good)
    long_desc[0][1][0] = (long_desc[0][1][0][0], "x" * (gl.MAX_DESC + 1))
    check("description over the limit is rejected", _raises(gl.validate, long_desc), 1)

    dup = copy.deepcopy(good)
    dup[0][1].append(dup[0][1][0])
    check("duplicate row is rejected", _raises(gl.validate, dup), 1)

    ghost = copy.deepcopy(good)
    ghost[0][1].append(("f_no_such_patcher", "A row with no patcher behind it"))
    check("README row with no patcher is rejected", _raises(gl.validate, ghost), 1)

    dropped = copy.deepcopy(good)
    dropped[0][1].pop(0)
    check("patcher with no README row is rejected", _raises(gl.validate, dropped), 1)

    empty = copy.deepcopy(good) + [("Empty group", [])]
    check("empty group is rejected", _raises(gl.validate, empty), 1)

    same_label = copy.deepcopy(good) + [("Generators (again)", [good[0][1][0]])]
    check("two headings with one tab label are rejected", _raises(gl.validate, same_label), 1)


def test_parse_rejects_malformed_table():
    bad_row = "## Patches\n\n### G\n\n| Patch | Description |\n|---|---|\n| f_x | missing backticks |\n"
    check("row without backticked name is rejected", _raises(gl.parse_readme, bad_row), 1)
    orphan = "## Patches\n\n| `f_x` | row before any heading |\n"
    check("row before any ### heading is rejected", _raises(gl.parse_readme, orphan), 1)
    check("README without a Patches section is rejected", _raises(gl.parse_readme, "# nothing here\n"), 1)


def _menu_categories():
    """Shipped f_modules.maxpat -> {category label: [module names]} in menu order.
    That patcher is what users see; since build_cleanup T021 it is generated by
    build/generate_menu.py from src/f_modules/menu.py."""
    fm = json.loads((gl.PATCHERS_DIR / "f_modules.maxpat").read_text(encoding="utf-8"))["patcher"]
    cats, cur = {}, None
    for b in fm["boxes"]:
        bx = b["box"]
        if bx.get("maxclass") == "comment" and bx.get("text") != "f_":
            cur = bx["text"]
        elif bx.get("maxclass") == "live.menu":
            v = bx.get("saved_attribute_attributes", {}).get("valueof", {})
            if v.get("parameter_longname", "").endswith("_file"):
                cats[cur] = ["f_" + x for x in v["parameter_enum"]]
    cats.pop("Recipes", None)   # the last dropdown places rows of modules; it is not a README group (2026-10-22)
    return cats


def test_categories_match_f_modules_menu():
    cats = _menu_categories()
    groups = _groups()
    headings = [h for h, _ in groups]
    readme = {n: h for h, rows in groups for n, _ in rows}
    check("f_modules menu categories parsed (0 = found)", 0 if cats else 1, 0)
    check("menu modules filed under a different README heading than their menu category",
          sum(1 for c, L in cats.items() for n in L if readme.get(n) != c), 0)
    check("README headings not in menu order (1 = mismatch)",
          0 if headings[:len(cats)] == list(cats) else 1, 0)
    allowed = set(cats) | {h for h in headings if h.startswith("Audio")}
    check("README headings that are neither a menu category nor Audio",
          len([h for h in headings if h not in allowed]), 0)


def test_tab_labels():
    check("backticks and parenthetical not stripped (1 = wrong)",
          0 if gl.tab_label("Audio (`gen~`)") == "Audio" else 1, 0)
    check("plain heading changed (1 = wrong)", 0 if gl.tab_label("Scope") == "Scope" else 1, 0)
    check("glyph heading altered (1 = wrong)",
          0 if gl.tab_label("∇ Generators") == "∇ Generators" else 1, 0)
    check("label with spaces not given the quoted box text (1 = wrong)",
          0 if gl.tab_box_text(gl.tab_label("Color / Tone")) == 'p "Color / Tone"' else 1, 0)
    check("glyph label not quoted (1 = wrong)",
          0 if gl.tab_box_text(gl.tab_label("∇ Processors")) == 'p "∇ Processors"' else 1, 0)
    check("label without spaces wrongly quoted (1 = wrong)",
          0 if gl.tab_box_text("Audio") == "p Audio" else 1, 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
