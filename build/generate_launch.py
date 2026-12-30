#!/opt/homebrew/bin/python3.13
"""
generate_launch.py -- generate package/extras/f_Launch.maxpat from the README Patches table and the menu bar's grouping.

f_Launch is the package homepatcher (package-info.json "homepatcher"): the Package Manager
"Launch" button and the Extras menu open it. One tab per menu of the bar (src/f_menubar/bar.py), with its
sections as headings, one row per module. Before them, a "Lessons" tab (src/f_demos/demos.py): the
name and description of each built demo patch in package/examples/, in two columns, under headings that each
carry a line saying what they are about.
Each module is a card: its picture and its name in the bar. A module with package/help/<name>.maxhelp
opens that helpfile on a click (ubutton -> "loadunique <name>.maxhelp" -> pcontrol); one without has a
gray name, because a click on a missing helpfile fails silently in Max. The hover text gives the patch
name, its vecfield / tensor ports and the README description. The picture is
package/media/thumbs/<name>_thumb.png (build/sync_thumbs.py), or a plain square.
Every tab starts with a "New patch" button (package/javascript/f_newpatch.js).

Source of truth: the README "## Patches" table for which modules exist and their descriptions, and
src/f_menubar/bar.py (MENUS, LAUNCH_ONLY) for the tabs, sections and order. Never hand-edit
f_Launch.maxpat -- edit those and regenerate.

Usage:
    build/py.sh build/generate_launch.py            # write package/extras/f_Launch.maxpat
    build/py.sh build/generate_launch.py --check    # exit 1 if the file is stale or a check fails

Checks (any failure aborts, nothing is written):
    - every Patches row parses; no duplicate module names; no empty group
    - README rows and package/patchers/*.maxpat match in both directions
    - every README module is in exactly one section of the bar data
    - every description is at most MAX_DESC characters
"""

import json
import re
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).parent.parent
README = REPO_ROOT / "README.md"
PATCHERS_DIR = REPO_ROOT / "package" / "patchers"
# pfft~ subpatches load by NAME from the same folder as their parent
# (pfft-spectral-processing skill: pfft~ cannot embed its subpatch inline) --
# dependencies, not modules: no README row, exempt from module checks.
NOT_MODULES = {"f_a_decorrelate_inner", "f_util_vary_row"}
PAUSED_DIR = REPO_ROOT / ".specify" / "paused"
HELP_DIR = REPO_ROOT / "package" / "help"
THUMB_DIR = REPO_ROOT / "package" / "media" / "thumbs"
OUT = REPO_ROOT / "package" / "extras" / "f_Launch.maxpat"

MAX_DESC = 110
DEMOS = REPO_ROOT / "src" / "f_demos" / "demos.py"
EXAMPLES_DIR = REPO_ROOT / "package" / "examples"
DEMO_TAB = "Lessons"
MAX_DEMO_NAME, MAX_DEMO_DESC, MAX_DEMO_INTRO = 28, 60, 90
DEMO_COL_W, DEMO_NAME_W, DEMO_ROW_H, DEMO_HEAD_H = 556, 170, 24, 54   # DEMO_HEAD_H: heading and intro line
# Lesson names: light blue on their own dark strip, because the window behind follows the reader's Max theme.
LINK, LINK_BG = [0.58, 0.82, 1.0, 1.0], [0.11, 0.13, 0.16, 1.0]
APP = {"major": 9, "minor": 1, "revision": 4, "architecture": "x64", "modernui": 1}
GRAY = [0.55, 0.55, 0.55, 1.0]

# Layout (pixels). One row of cards per section: the section name, then a picture with the module's name under it.
# The description is the hover text ("hint"). A section longer than COLS wraps onto a second row.
THUMB_SIZE, COL_W, COLS = 84, 112, 9
TOP, HEAD_H = 10, 34       # HEAD_H: the "New patch" button above the rows, repeated on every tab
LABEL_X, GRID_X = 12, 116
NAME_H, ROW_H = 18, 112
NEW_TEXT, NEW_SCRIPT = "New patch", "f_newpatch.js"
WIN_W, WIN_H_MAX = 1134, 740
SECTION_COLORS = {"\u2207": [0.0, 0.45, 0.7, 1.0], "\u24c9 ": [0.7, 0.42, 0.05, 1.0]}  # darker than the bar's: white window
TILE = [0.9, 0.9, 0.9, 1.0]        # the plain square where there is no picture


class LaunchError(Exception):
    pass


def parse_readme(text):
    """Return [(heading, [(name, description), ...]), ...] from the Patches table."""
    if "## Patches" not in text:
        raise LaunchError('README has no "## Patches" section')
    section = text.split("## Patches", 1)[1].split("\n## ", 1)[0]
    groups = []
    for line in section.splitlines():
        m = re.match(r"^###\s+(.+?)\s*$", line)
        if m:
            groups.append((m.group(1), []))
            continue
        if not line.startswith("|"):
            continue
        if re.match(r"^\|\s*Patch\s*\|\s*Description\s*\|\s*$", line) or re.match(r"^\|[\s\-|:]+\|\s*$", line):
            continue
        m = re.match(r"^\|\s*`([^`]+)`\s*\|\s*(.+?)\s*\|\s*$", line)
        if not m:
            raise LaunchError(f"Patches table: cannot parse row: {line!r}")
        if not groups:
            raise LaunchError(f"Patches table: row before any ### heading: {line!r}")
        groups[-1][1].append((m.group(1), m.group(2)))
    return groups


def parked(listed):
    """Modules in .specify/paused/ that are not listed: they need no README row, menu entry or ref page."""
    return {p.name for p in PAUSED_DIR.glob("f_*") if p.is_dir()} - set(listed)


def validate(groups):
    problems = []
    names = [n for _, rows in groups for n, _ in rows]
    for n in sorted({x for x in names if names.count(x) > 1}):
        problems.append(f"duplicate row: {n}")
    for heading, rows in groups:
        if not rows:
            problems.append(f"empty group: {heading!r}")
    on_disk = {p.stem for p in PATCHERS_DIR.glob("*.maxpat")} - NOT_MODULES - parked(names)
    for n in sorted(set(names) - on_disk):
        problems.append(f"in README table but no package/patchers/{n}.maxpat")
    for n in sorted(on_disk - set(names)):
        problems.append(f"patcher {n}.maxpat has no README table row")
    for _, rows in groups:
        for n, d in rows:
            if len(d) > MAX_DESC:
                problems.append(f"{n}: description is {len(d)} chars (limit {MAX_DESC})")
    labels = [tab_label(h) for h, _ in groups]
    for lab in sorted({x for x in labels if labels.count(x) > 1}):
        problems.append(f"two groups give the same tab label: {lab!r}")
    if problems:
        raise LaunchError("\n  ".join(["checks failed:"] + problems))


def tab_label(heading):
    """README heading -> tab label: drop backticks and parentheticals."""
    label = re.sub(r"\([^)]*\)", "", heading.replace("`", ""))
    return re.sub(r"\s+", " ", label).strip()


def tab_box_text(label):
    return f'p "{label}"' if " " in label else f"p {label}"


def display(desc):
    return desc.replace("`", "")


def hint(name, desc, ports):
    return f"{name}{'  \u00b7  ' + ports if ports else ''}\n{display(desc)}"


def rows_of(sections):
    """[(section title or None on a wrapped row, [card, ...]), ...]"""
    return [(title if k == 0 else None, cards[k:k + COLS])
            for title, cards in sections for k in range(0, len(cards), COLS)]


def launcher_tabs(groups):
    """[(tab, [(section, [(module, description, shown name, ports), ...]), ...]), ...] as the bar groups them."""
    import generate_menubar as mb                  # here: it imports generate_menu, which imports this file
    desc = {n: d for _, rows in groups for n, d in rows}
    try:
        bar = mb.load_bar()
        data = mb.data_of(bar, mb.menu_gen.load_menu(), desc)
    except mb.BarError as e:
        raise LaunchError(str(e))
    tabs = [(m["name"], [(s["title"], ["f_" + i["mod"] for i in s["items"]]) for s in m["sections"]]) for m in data]
    for (tab, section), mods in bar.LAUNCH_ONLY.items():
        sections = dict(tabs)[tab]
        if section not in dict(sections):
            sections.append((section, []))
        dict(sections)[section].extend("f_" + m for m in mods.split())
    placed = [n for _, secs in tabs for _, names in secs for n in names]
    problems = [f"{n} is filed twice" for n in sorted({n for n in placed if placed.count(n) > 1})]
    problems += [f"{n} is in the README but in no section of bar.py" for n in sorted(set(desc) - set(placed))]
    problems += [f"{n} is in bar.py but has no README row" for n in sorted(set(placed) - set(desc))]
    if problems:
        raise LaunchError("\n  ".join(["checks failed:"] + problems))
    items = {"f_" + i["mod"]: (i["name"], i["ports"]) for m in data for s in m["sections"] for i in s["items"]}
    items.update({"f_" + m: (label, "") for m, label in bar.LAUNCH_NAMES.items()})
    return [(tab, [(s, [(n, desc[n], *items.get(n, (n, ""))) for n in names]) for s, names in secs])
            for tab, secs in tabs]


def load_demos():
    ns = {}
    exec(compile(DEMOS.read_text(encoding="utf-8"), str(DEMOS), "exec"), ns)
    return ns["COLUMNS"]


def built_demos(columns, modules):
    """Check the demo data; return the columns holding only the demos whose patch exists."""
    rows = [d for col in columns for _, _, demos in col for d in demos]
    files = [f for f, *_ in rows]
    on_disk = {p.stem.removeprefix("f_demo_") for p in EXAMPLES_DIR.glob("f_demo_*.maxpat")}
    problems = [f"demo {f} is listed twice" for f in sorted({x for x in files if files.count(x) > 1})]
    problems += [f"package/examples/f_demo_{f}.maxpat is not in demos.py" for f in sorted(on_disk - set(files))]
    problems += [f"heading {head!r}: intro line empty or over {MAX_DEMO_INTRO} characters"
                 for col in columns for head, intro, _ in col if not 0 < len(intro) <= MAX_DEMO_INTRO]
    for f, name, desc, mods in rows:
        if len(name) > MAX_DEMO_NAME or len(desc) > MAX_DEMO_DESC:
            problems.append(f"demo {f}: name over {MAX_DEMO_NAME} or description over {MAX_DEMO_DESC} characters")
        problems += [f"demo {f}: no module f_{m}" for m in mods.split() if "f_" + m not in modules]
    if problems:
        raise LaunchError("\n  ".join(["checks failed:"] + problems))
    cols = [[(head, intro, [d for d in demos if d[0] in on_disk]) for head, intro, demos in col] for col in columns]
    return [[section for section in col if section[2]] for col in cols]


def demo_height(columns):
    return TOP + HEAD_H + max((sum(DEMO_HEAD_H + DEMO_ROW_H * len(d) for _, _, d in col) for col in columns), default=0)


def build_demo_tab(columns):
    boxes = [{"box": {"id": "obj-1", "maxclass": "newobj", "numinlets": 1, "numoutlets": 1,
                      "outlettype": [""], "patching_rect": [420.0, 20.0, 60.0, 22.0], "text": "pcontrol"}}]
    lines = []

    def add(box):
        box["id"] = f"obj-{len(boxes) + 1}"
        boxes.append({"box": box})
        return box["id"]

    def comment(text, rect, py, **extra):
        return add({"maxclass": "comment", "numinlets": 1, "numoutlets": 0, "fontsize": 12.0, "text": text,
                    "patching_rect": [rect[0], py, rect[2], rect[3]], "presentation": 1,
                    "presentation_rect": rect, **extra})

    py = 120.0
    for c, col in enumerate(columns):
        x, y = float(LABEL_X + DEMO_COL_W * c), float(TOP + HEAD_H)
        for head, intro, demos in col:
            comment(head, [x, y + 8, 300.0, 22.0], py, fontface=1, fontsize=13.0)
            comment(intro, [x, y + 29, float(DEMO_COL_W - 10), 20.0], py + 30, fontface=2)
            y += DEMO_HEAD_H
            py += 60
            for file, name, desc, mods in demos:
                tip = f"f_demo_{file}\n" + ", ".join("f_" + m for m in mods.split())
                comment(name, [x, y, float(DEMO_NAME_W - 8), 21.0], py, textcolor=LINK, bgcolor=LINK_BG, hint=tip,
                        varname=f"demo_{file}")
                comment(desc, [x + DEMO_NAME_W, y, float(DEMO_COL_W - DEMO_NAME_W - 10), 20.0], py, hint=tip)
                btn = add({"maxclass": "ubutton", "numinlets": 1, "numoutlets": 4,
                           "outlettype": ["bang", "bang", "", "int"], "parameter_enable": 0, "hint": tip,
                           "varname": f"rundemo_{file}", "patching_rect": [700.0, py, 40.0, 22.0],
                           "presentation": 1, "presentation_rect": [x, y, float(DEMO_COL_W - 10), 22.0]})
                msg = add({"maxclass": "message", "numinlets": 2, "numoutlets": 1, "outlettype": [""],
                           "patching_rect": [760.0, py, 200.0, 22.0], "text": f"loadunique f_demo_{file}.maxpat"})
                lines.append({"patchline": {"source": [btn, 0], "destination": [msg, 0]}})
                lines.append({"patchline": {"source": [msg, 0], "destination": ["obj-1", 0]}})
                y += DEMO_ROW_H
                py += 30
    new_boxes, new_lines = new_patch_button(len(boxes) + 1)
    return boxes + new_boxes, lines + new_lines


def new_patch_button(n):
    """Header button -> "bang" -> js; ids obj-n to obj-(n+2)."""
    btn, msg, js = (f"obj-{n + k}" for k in range(3))
    boxes = [
        {"box": {"id": btn, "maxclass": "textbutton", "numinlets": 1, "numoutlets": 3,
                 "outlettype": ["", "", "int"], "parameter_enable": 0, "fontsize": 12.0,
                 "patching_rect": [620.0, 20.0, 150.0, 22.0], "text": NEW_TEXT,
                 "presentation": 1, "presentation_rect": [float(LABEL_X), float(TOP), 120.0, 24.0]}},
        {"box": {"id": msg, "maxclass": "message", "numinlets": 2, "numoutlets": 1,
                 "outlettype": [""], "patching_rect": [620.0, 48.0, 40.0, 22.0], "text": "bang"}},
        {"box": {"id": js, "maxclass": "newobj", "numinlets": 1, "numoutlets": 1,
                 "outlettype": [""], "patching_rect": [620.0, 76.0, 120.0, 22.0],
                 "text": f"js {NEW_SCRIPT}"}},
    ]
    lines = [{"patchline": {"source": [btn, 0], "destination": [msg, 0]}},
             {"patchline": {"source": [msg, 0], "destination": [js, 0]}}]
    return boxes, lines


def build_tab(sections):
    boxes = [{"box": {"id": "obj-1", "maxclass": "newobj", "numinlets": 1, "numoutlets": 1,
                      "outlettype": [""], "patching_rect": [420.0, 20.0, 60.0, 22.0], "text": "pcontrol"}}]
    lines = []
    n = 2

    def add(box):
        nonlocal n
        box["id"] = f"obj-{n}"
        n += 1
        boxes.append({"box": box})
        return box["id"]

    py = 60.0                              # patching-view position (hidden: tabs open in presentation mode)
    for r, (title, cards) in enumerate(rows_of(sections)):
        y = float(TOP + HEAD_H + ROW_H * r)
        if title:
            head = {"maxclass": "comment", "numinlets": 1, "numoutlets": 0, "fontface": 1, "fontsize": 13.0,
                    "patching_rect": [20.0, py, 100.0, 22.0], "text": title, "presentation": 1,
                    "presentation_rect": [float(LABEL_X), y + THUMB_SIZE / 2 - 11, float(GRID_X - LABEL_X), 22.0]}
            color = next((c for k, c in SECTION_COLORS.items() if title.startswith(k)), None)
            if color:
                head["textcolor"] = color
            add(head)
        for c, (name, desc, label, ports) in enumerate(cards):
            x = float(GRID_X + COL_W * c)
            px = 140.0 + 130 * c
            clickable = (HELP_DIR / f"{name}.maxhelp").exists()
            tip = hint(name, desc, ports)
            picture = [x + (COL_W - THUMB_SIZE) / 2, y, float(THUMB_SIZE), float(THUMB_SIZE)]
            thumb = f"{name}_thumb.png"
            if (THUMB_DIR / thumb).exists():
                add({"maxclass": "fpic", "numinlets": 1, "numoutlets": 1, "outlettype": ["jit_matrix"],
                     "autofit": 1, "pic": thumb, "hint": tip, "patching_rect": [px, py, 64.0, 64.0],
                     "presentation": 1, "presentation_rect": picture})
            else:
                add({"maxclass": "panel", "numinlets": 1, "numoutlets": 0, "mode": 0, "bgcolor": TILE, "hint": tip,
                     "patching_rect": [px, py, 64.0, 64.0], "presentation": 1, "presentation_rect": picture})
            text = {"maxclass": "comment", "numinlets": 1, "numoutlets": 0, "fontsize": 11.0, "hint": tip,
                    "textjustification": 1, "text": label, "varname": f"card_{name}",
                    "patching_rect": [px, py + 70, 120.0, 20.0], "presentation": 1,
                    "presentation_rect": [x, y + THUMB_SIZE + 2, float(COL_W), float(NAME_H)]}
            if not clickable:
                text["textcolor"] = GRAY
            add(text)
            if clickable:      # last, so it sits in front of the picture and the name and takes the click
                btn = add({"maxclass": "ubutton", "numinlets": 1, "numoutlets": 4,
                           "outlettype": ["bang", "bang", "", "int"], "parameter_enable": 0, "hint": tip,
                           "varname": f"open_{name}", "patching_rect": [px, py + 94, 64.0, 24.0], "presentation": 1,
                           "presentation_rect": [x, y, float(COL_W), float(THUMB_SIZE + 2 + NAME_H)]})
                msg = add({"maxclass": "message", "numinlets": 2, "numoutlets": 1, "outlettype": [""],
                           "patching_rect": [px, py + 122, 125.0, 22.0], "text": f"loadunique {name}.maxhelp"})
                lines.append({"patchline": {"source": [btn, 0], "destination": [msg, 0]}})
                lines.append({"patchline": {"source": [msg, 0], "destination": ["obj-1", 0]}})
        py += 170
    new_boxes, new_lines = new_patch_button(n)
    return boxes + new_boxes, lines + new_lines


def build_patcher(tabs, demos):
    height = min(max([len(rows_of(s)) * ROW_H + HEAD_H + 2 * TOP for _, s in tabs] + [demo_height(demos) + TOP]),
                 WIN_H_MAX)
    root_boxes = []
    pages = [(DEMO_TAB, build_demo_tab(demos))] + [(label, build_tab(sections)) for label, sections in tabs]
    for i, (label, (boxes, lines)) in enumerate(pages):
        var = "tab_" + re.sub(r"[^a-z0-9]+", "_", label.lower()).strip("_")
        inner = {"fileversion": 1, "appversion": APP, "classnamespace": "box",
                 "rect": [0.0, 26.0, float(WIN_W), float(height)], "openinpresentation": 1,
                 "gridsize": [15.0, 15.0], "enablevscroll": 1, "enablehscroll": 0, "showontab": 1,
                 "boxes": boxes, "lines": lines}
        root_boxes.append({"box": {"id": f"obj-{i + 1}", "maxclass": "newobj", "numinlets": 0, "numoutlets": 0,
                                   "patching_rect": [30.0 + 190 * i, 40.0, 170.0, 22.0],
                                   "text": tab_box_text(label), "varname": var, "patcher": inner}})
    return {"patcher": {"fileversion": 1, "appversion": APP, "classnamespace": "box",
                        "rect": [100.0, 100.0, float(WIN_W), float(height + 26)], "gridsize": [15.0, 15.0],
                        "showrootpatcherontab": 0, "showontab": 0, "boxes": root_boxes, "lines": []}}


def generate():
    """Return (file text, summary string). Raises LaunchError if any check fails."""
    groups = parse_readme(README.read_text(encoding="utf-8"))
    validate(groups)
    tabs = launcher_tabs(groups)
    demos = built_demos(load_demos(), {n for _, g in groups for n, _ in g})
    text = json.dumps(build_patcher(tabs, demos), indent="\t", ensure_ascii=False) + "\n"
    rows = [(n, d) for _, g in groups for n, d in g]
    clickable = sum((HELP_DIR / f"{n}.maxhelp").exists() for n, _ in rows)
    built = sum(len(d) for col in demos for _, _, d in col)
    summary = (f"{len(tabs) + 1} tabs, {built} demos, {len(rows)} modules: {clickable} clickable, "
               f"{len(rows) - clickable} grayed (no helpfile), {sum('⚠' in d for _, d in rows)} marked ⚠")
    return text, summary


def main(argv):
    try:
        text, summary = generate()
    except LaunchError as e:
        print(f"ERROR: {e}", file=sys.stderr)
        return 1
    if "--check" in argv:
        if not OUT.exists():
            print(f"STALE: {OUT.relative_to(REPO_ROOT)} does not exist; run build/py.sh build/generate_launch.py")
            return 1
        if OUT.read_text(encoding="utf-8") != text:
            print(f"STALE: {OUT.relative_to(REPO_ROOT)} differs from the README or bar.py; run build/py.sh build/generate_launch.py")
            return 1
        print(f"up to date: {summary}")
        return 0
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(text, encoding="utf-8")
    print(f"wrote {OUT.relative_to(REPO_ROOT)}: {summary}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
