#!/opt/homebrew/bin/python3.13
"""
generate_launch.py -- generate package/extras/f_Launch.maxpat from the README Patches table and the menu bar's grouping.

f_Launch is the package homepatcher (package-info.json "homepatcher"): the Package Manager
"Launch" button and the Extras menu open it. One tab per menu of the bar (src/f_menubar/bar.py), with its
sections as headings, one row per module.
A module with package/help/<name>.maxhelp gets a clickable name that opens that helpfile
(textbutton -> "loadunique <name>.maxhelp" -> pcontrol); a module without one gets plain gray
text, because a click on a missing helpfile fails silently in Max.
A row shows package/media/thumbs/<name>_thumb.png when it exists (build/sync_thumbs.py); where
there is also a helpfile, an invisible ubutton over the picture opens it like the name does.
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
APP = {"major": 9, "minor": 1, "revision": 4, "architecture": "x64", "modernui": 1}
GRAY = [0.55, 0.55, 0.55, 1.0]

# Layout (pixels). One-liners are at most 110 characters: about 720 px at 12 pt.
ROW_H, TOP = 68, 12
THUMB_X, THUMB_SIZE = 10, 64
HEAD_H = 34  # the "New patch" button above the rows, repeated on every tab
NEW_TEXT, NEW_SCRIPT = "New patch", "f_newpatch.js"
NAME_X, NAME_W = 84, 210
DESC_X, DESC_W = 304, 720
WIN_W, WIN_H_MAX = 1034, 700
SECTION_H = 30  # a section heading
SECTION_COLORS = {"\u2207": [0.0, 0.45, 0.7, 1.0], "T ": [0.7, 0.42, 0.05, 1.0]}  # darker than the bar's: white window
TEXT_DY = (THUMB_SIZE - 22) // 2  # center the one-line name and description on the picture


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


def launcher_tabs(groups):
    """[(tab, [(section, [(name, description), ...]), ...]), ...] as the menu bar groups the modules."""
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
    return [(tab, [(s, [(n, desc[n]) for n in names]) for s, names in secs]) for tab, secs in tabs]


def build_tab(sections):
    boxes = [{"box": {"id": "obj-1", "maxclass": "newobj", "numinlets": 1, "numoutlets": 1,
                      "outlettype": [""], "patching_rect": [420.0, 20.0, 60.0, 22.0], "text": "pcontrol"}}]
    lines = []
    n = 2
    top, i = TOP + HEAD_H, -1
    flat = [(title if k == 0 else None, row) for title, rows in sections for k, row in enumerate(rows)]
    for title, (name, desc) in flat:
        i += 1
        if title:
            head = {"id": f"obj-{n}", "maxclass": "comment", "numinlets": 1, "numoutlets": 0, "fontface": 1,
                    "fontsize": 14.0, "patching_rect": [440.0, 20.0 + 60 * i, 150.0, 22.0], "text": title,
                    "presentation": 1, "presentation_rect": [float(THUMB_X), float(top + 4), float(NAME_W), 22.0]}
            color = next((c for k, c in SECTION_COLORS.items() if title.startswith(k)), None)
            if color:
                head["textcolor"] = color
            boxes.append({"box": head})
            n += 1
            top += SECTION_H
        y = float(top)
        top += ROW_H
        clickable = (HELP_DIR / f"{name}.maxhelp").exists()
        py = 20.0 + 60 * i  # patching-view position (hidden: tabs open in presentation mode)
        if clickable:
            btn, msg = f"obj-{n}", f"obj-{n + 1}"
            boxes.append({"box": {"id": btn, "maxclass": "textbutton", "numinlets": 1, "numoutlets": 3,
                                  "outlettype": ["", "", "int"], "parameter_enable": 0, "fontsize": 12.0,
                                  "patching_rect": [20.0, py, 150.0, 22.0], "text": name,
                                  "presentation": 1, "presentation_rect": [float(NAME_X), y + TEXT_DY, float(NAME_W), 22.0]}})
            boxes.append({"box": {"id": msg, "maxclass": "message", "numinlets": 2, "numoutlets": 1,
                                  "outlettype": [""], "patching_rect": [20.0, py + 28, 230.0, 22.0],
                                  "text": f"loadunique {name}.maxhelp"}})
            lines.append({"patchline": {"source": [btn, 0], "destination": [msg, 0]}})
            lines.append({"patchline": {"source": [msg, 0], "destination": ["obj-1", 0]}})
            n += 2
        else:
            boxes.append({"box": {"id": f"obj-{n}", "maxclass": "comment", "numinlets": 1, "numoutlets": 0,
                                  "patching_rect": [20.0, py, 150.0, 20.0], "text": name, "textcolor": GRAY,
                                  "presentation": 1,
                                  "presentation_rect": [float(NAME_X), y + TEXT_DY + 2, float(NAME_W), 20.0]}})
            n += 1
        desc_box = {"id": f"obj-{n}", "maxclass": "comment", "numinlets": 1, "numoutlets": 0,
                    "patching_rect": [260.0, py, 150.0, 20.0], "text": display(desc),
                    "presentation": 1, "presentation_rect": [float(DESC_X), y + TEXT_DY + 2, float(DESC_W), 20.0]}
        if not clickable:
            desc_box["textcolor"] = GRAY
        boxes.append({"box": desc_box})
        n += 1
        thumb = f"{name}_thumb.png"
        if (THUMB_DIR / thumb).exists():
            rect = [float(THUMB_X), y, float(THUMB_SIZE), float(THUMB_SIZE)]
            boxes.append({"box": {"id": f"obj-{n}", "maxclass": "fpic", "numinlets": 1, "numoutlets": 1,
                                  "outlettype": ["jit_matrix"], "autofit": 1, "pic": thumb,
                                  "patching_rect": [800.0, py, 64.0, 64.0],
                                  "presentation": 1, "presentation_rect": rect}})
            n += 1
            if clickable:  # after the fpic in the list, so it sits in front and takes the click
                boxes.append({"box": {"id": f"obj-{n}", "maxclass": "ubutton", "numinlets": 1,
                                      "numoutlets": 4, "outlettype": ["bang", "bang", "", "int"],
                                      "parameter_enable": 0, "patching_rect": [880.0, py, 64.0, 64.0],
                                      "presentation": 1, "presentation_rect": rect}})
                lines.append({"patchline": {"source": [f"obj-{n}", 0], "destination": [msg, 0]}})
                n += 1
    # Header button -> "bang" -> js. Kept off NAME_X, which marks the per-row name boxes.
    btn, msg, js = (f"obj-{n + k}" for k in range(3))
    boxes.append({"box": {"id": btn, "maxclass": "textbutton", "numinlets": 1, "numoutlets": 3,
                          "outlettype": ["", "", "int"], "parameter_enable": 0, "fontsize": 12.0,
                          "patching_rect": [620.0, 20.0, 150.0, 22.0], "text": NEW_TEXT,
                          "presentation": 1, "presentation_rect": [float(DESC_X), float(TOP), 120.0, 24.0]}})
    boxes.append({"box": {"id": msg, "maxclass": "message", "numinlets": 2, "numoutlets": 1,
                          "outlettype": [""], "patching_rect": [620.0, 48.0, 40.0, 22.0], "text": "bang"}})
    boxes.append({"box": {"id": js, "maxclass": "newobj", "numinlets": 1, "numoutlets": 1,
                          "outlettype": [""], "patching_rect": [620.0, 76.0, 120.0, 22.0],
                          "text": f"js {NEW_SCRIPT}"}})
    lines.append({"patchline": {"source": [btn, 0], "destination": [msg, 0]}})
    lines.append({"patchline": {"source": [msg, 0], "destination": [js, 0]}})
    return boxes, lines


def build_patcher(tabs):
    height = min(max(sum(len(r) * ROW_H + SECTION_H for _, r in s) for _, s in tabs) + HEAD_H + 2 * TOP + 4,
                 WIN_H_MAX)
    root_boxes = []
    for i, (label, sections) in enumerate(tabs):
        boxes, lines = build_tab(sections)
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
    text = json.dumps(build_patcher(tabs), indent="\t", ensure_ascii=False) + "\n"
    rows = [(n, d) for _, g in groups for n, d in g]
    clickable = sum((HELP_DIR / f"{n}.maxhelp").exists() for n, _ in rows)
    summary = (f"{len(tabs)} tabs, {len(rows)} modules: {clickable} clickable, "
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
