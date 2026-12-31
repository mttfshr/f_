""""arrange": a panel laid out by rows (.specify/ui_layout/review.md), applied after `overrides`, which it replaces
for position.

    patcher["arrange"] = {
        "menus":   ["mode"],                          # row under the title
        "rows":    [["a", "b"], ["c", None, "d"]],    # param names on a 37 px grid; None leaves a cell empty; a tuple
                                                      #   of names shares one cell (a script shows one at a time)
        "pair":    ["gain", "mix_pct"],               # default: whichever of these the module has; bottom right
        "buttons": ["reset"],                         # own row, bottom left (the button's varname without "_button")
        "inline":  ["share", "seed"],                 # number boxes on one line under the rows, label left of each
        "spread":  True,                              # dial rows share the panel width evenly
        "after_menus": [...], "below": [...],         # other presented boxes by varname, at their own size
        "glyphs":  {"gain": "gain_bar"},              # added to, or replacing, the module's glyph_strips
        "graph":   [2, 0, 3, 1],                      # col, row, columns, rows: the panel_graph, inline
        "min_width": 285,                             # for hand-placed boxes right of the columns, which are not counted
        "graph_top": True,                            # or: the panel_graph above the dials, full width
    }

Three dials over four columns, or two over
three, are spread evenly.  A row with a dial is a dial row; numbers never share the first dial row.  A row where one control has a glyph
must give all of them one.  Anything presented below the title bar and not named here is an error.
"""

PITCH = 37.0
LEFT = 6.0              # first column: room for a label wider than its control
TOP = 20.0
MENU_H = 20.0           # one line of menus: label to the left of each
PAIR = ("gain", "mix_pct")


def place_menus(cells, width, top, left):
    """[(control, label or None), ...] in a line, each label left of its control, wrapping.  Returns the height."""
    x, y = left, top
    for c, lab in cells:
        _, _, w, h = c["presentation_rect"]
        lw = len(lab["text"]) * 6.0 + 6.0 if lab else 0.0
        opts = c.get("saved_attribute_attributes", {}).get("valueof", {}).get("parameter_enum", [])
        want = max([70.0] + [len(str(o)) * 6.5 + 24.0 for o in opts])
        w = max(w, min(want, width - left - lw - 4.0))
        if x + lw + w > width - 2.0 and x > left:
            x, y = left, y + MENU_H
        if lab:
            lab.pop("hidden", None)                   # a title-bar menu's label was not shown there
            lab["presentation"] = 1
            lab["presentation_rect"] = [x, y - 1.0, lw, 18.0]
            lab["textjustification"] = 0
        c["presentation_rect"] = [x + lw, y + 1.0, w, h]
        x += lw + w + 8.0
    return y - top + MENU_H


def arrange(boxes, keys, spec, defn):
    by_id = {w["box"]["id"]: w["box"] for w in boxes}
    params = {p["name"]: p for p in defn["params"]}
    named = {b.get("varname"): b for b in by_id.values() if b.get("varname")}

    def ctl(n):
        key = f"{n}.ctl"
        if (key not in keys or keys[key] not in by_id) and n in named:
            return named[n]
        if key not in keys or keys[key] not in by_id:
            raise ValueError(f"arrange: {n!r} is not a control of this module")
        return by_id[keys[key]]

    # glyphs the module already has, then the additions
    glyphs = {}
    for w in list(boxes):
        b = w["box"]
        if b.get("filename") == "f_dial_glyphs.js":
            a = b["jsarguments"]
            glyphs.update({a[i]: a[i + 1] for i in range(0, len(a), 6)})
            boxes.remove(w)
    glyphs.update(spec.get("glyphs", {}))

    rows = [list(r) for r in spec["rows"]]
    pair = spec.get("pair", [n for n in PAIR if n in params and f"{n}.ctl" in keys])
    buttons = spec.get("buttons", [])
    menus = spec.get("menus", [])

    def made_label(n, text):                      # for a control that has none
        like = next((by_id[v] for k, v in keys.items() if k.endswith(".label") and v in by_id),
                    {"maxclass": "comment", "fontname": "Ableton Sans Light", "fontsize": 10.0, "numinlets": 1,
                     "numoutlets": 0, "patching_rect": [400.0, 660.0, 50.0, 18.0], "presentation": 1})
        lab = dict(like, id=f"obj-menulabel-{n}", text=text, varname=f"lbl_{n}")
        lab.pop("hidden", None)
        boxes.append({"box": lab})
        by_id[lab["id"]] = named[lab["varname"]] = lab
        return lab

    for n, text in spec.get("labels", {}).items():
        if by_id.get(keys.get(f"{n}.label")) is None and f"lbl_{n}" not in named:
            made_label(n, text)

    def label_of(n):
        return by_id.get(keys.get(f"{n}.label")) or named.get(f"lbl_{n}")
    is_dial = lambda n: ctl(n)["maxclass"] == "live.dial"

    ncols = max([spec.get("cols", 4)] + [len(r) for r in rows])
    if pair:                                  # it shares the last row when that is a number row with room
        last = rows[-1] if rows else []
        room = bool(last) and not any(n and is_dial(n) for n in last)
        used = [i for i, n in enumerate(last) if n]
        if room and used and max(used) >= ncols - len(pair):
            if len(last) + len(pair) <= 5:
                ncols = max(ncols, len(last) + len(pair))
            else:
                room = False
        if not room:
            last = []
            rows.append(last)
        last += [None] * (ncols - len(last))
        for i, n in enumerate(pair):
            last[ncols - len(pair) + i] = n
    pitch = float(spec.get("pitch", PITCH))         # wider columns for a module with long labels
    width = max(ncols * pitch + 5.0, float(spec.get("min_width", 0.0)))
    # ---- room in the title bar for the title and the on/off toggles
    toggles = sorted((b for b in by_id.values() if b.get("maxclass") == "live.text" and b.get("presentation")
                      and b["presentation_rect"][1] < TOP - 1.0 and b.get("varname") in params
                      and b.get("varname") not in spec.get("title", []) and b.get("varname") not in menus),
                     key=lambda b: b["presentation_rect"][0])
    for n in spec.get("title", []):
        c = ctl(n)
        stem = str(c.get("text", n)).replace(" off", "").replace(" on", "")
        c["presentation_rect"] = [width - 26.0, 3.0, max(34.0, len(stem) * 5.2 + 12.0), 16.0]
        toggles.append(c)
    title = next((by_id[keys[k]] for k in ("title",) if k in keys and keys[k] in by_id), None)
    if title:                                     # the title clears bypass, and any toggles
        tx, ty, tw, th = title["presentation_rect"]      # the title is centered in its box
        half = len(title.get("text", "")) * 3.4 + 2.0    # a long one must not start left of the panel
        if tx + tw / 2.0 < half:
            tx = half - tw / 2.0
            title["presentation_rect"] = [tx, ty, tw, th]
        need = (tx + tw / 2.0 + len(title.get("text", "")) * 4.5
                + sum(t["presentation_rect"][2] + 3.0 for t in toggles) + 30.0)
        if not toggles:                               # a module built narrow stays narrow
            was = max((b["presentation_rect"][2] for b in by_id.values()
                       if b.get("maxclass") == "panel" and b.get("presentation")), default=need)
            need = min(need, was)
        width = max(width, need)

    y = TOP
    # ---- menu row
    cells = []
    for n in menus:
        lab = label_of(n) or made_label(n, params[n].get("label", n.title()))      # a title-bar menu had none
        cells.append((ctl(n), lab))
    if cells:
        y += place_menus(cells, width, y, LEFT)

    def stack(names, y):                          # other presented things (a pad, a text field), at their own size
        for n in names:
            b = named[n]
            _, _, w, h = b["presentation_rect"]
            b["presentation_rect"] = [LEFT, y, min(w, width - 2 * LEFT), h]
            y += h + 4.0
        return y

    y = stack(spec.get("after_menus", []), y)

    # ---- a graph above the dials, the panel's width, drawn at its own height (no scaling)
    if spec.get("graph_top"):
        g = named["graph"]
        gh, gw = float(defn["panel_graph"]["height"]), width - 2 * LEFT
        g["jsarguments"] = [g["jsarguments"][0], 0.0, gh, gw, "inline"]
        g["presentation_rect"] = [LEFT, y, gw, gh]
        y += gh + 4.0

    # ---- control rows
    tops, heights, strips, placed = [], [], [], set(menus)
    moved = set()                                 # range selectors, moved with their control
    for r, row in enumerate(rows):
        slots = [(col, n) for col, cell in enumerate(row) for n in (cell if isinstance(cell, tuple) else (cell,)) if n]
        names = [n for _, n in slots]
        filled = sum(1 for cell in row if cell)
        dial = any(is_dial(n) for n in names)
        glyphed = any(n in glyphs for n in names)
        missing = [n for n in names if n not in glyphs]
        if glyphed and missing:
            raise ValueError(f"arrange: row {r + 1} has glyphs but none for {missing}")
        cells = []
        beside = "graph" in spec and spec["graph"][1] <= r < spec["graph"][1] + spec["graph"][3]
        spread = (dial and ((ncols, filled) in ((4, 3), (3, 2), (3, 1)) or spec.get("spread"))
                  and all(row[:filled]) and not beside)                         # n dials share the width of n + 1 columns
        for col, n in slots:
            placed.add(n)
            c, lab = ctl(n), label_of(n)
            ox, oy, w, h = c["presentation_rect"]
            cx = LEFT + col * pitch
            if n in pair:                             # the pair sits against the right edge
                cx += width - (ncols * pitch + 5.0)
            if spread:
                cx = LEFT + max((ncols - 1) * pitch + 34.0, width - 2 * LEFT) * (col + 0.5) / filled - 13.5
            top = y + 18.0 if dial else y + (28.0 if glyphed else 18.0)
            if c["maxclass"] == "live.dial":          # sizes follow the widget, not what an override gave another one
                w, h = 27.0, 43.0
            elif c["maxclass"] == "live.numbox":
                w, h = 34.0, 15.0
            c["presentation_rect"] = [cx, top, w, h]
            if lab:
                lab["presentation_rect"] = [cx - 11.5, y, 50.0, 18.0]
                lab["textjustification"] = 1         # every label over a control is centered on it
                lab.pop("hidden", None)          # a title-bar menu's label was hidden there
            menu = by_id.get(keys.get(f"{n}.range_menu"))
            if menu:                                  # a range selector stays with its control
                moved.add(menu["id"])
                text = lab["text"] if lab else ""       # "Name ▼" on the name's line, as Vsynth sets it
                half = len(text) * 2.5
                mid = cx + 13.5 - 5.0                   # name and arrow together, centered over the control
                if lab:
                    lab["presentation_rect"] = [mid - 25.0, y, 50.0, 18.0]
                menu["presentation_rect"] = [mid + half, y, 15.0, 15.0]     # clear of the glyph row
            if glyphed:
                p = params.get(n)
                if p is None or "min" not in p:       # a hand-made control: its range is in what Max saved
                    vo = c["saved_attribute_attributes"]["valueof"]
                    p = {"min": vo.get("parameter_mmin", 0.0), "max": vo.get("parameter_mmax", 1.0)}
                cells += [n, glyphs[n], p["min"], p["max"], cx + (-0.5 if dial else 3.0), 0.0]
        gy = y + (61.0 if dial else 15.0)
        if cells:
            strips.append({"box": {"id": "obj-glyphs-%d" % len(strips), "maxclass": "jsui", "filename": "f_dial_glyphs.js",
                                   "jsarguments": cells, "numinlets": 1, "numoutlets": 0, "border": 0,
                                   "varname": "glyphs_%d" % len(strips),
                                   "patching_rect": [400.0, 700.0 + len(strips) * 20.0, width, 12.0],
                                   "presentation": 1, "presentation_rect": [0.0, gy, width, 12.0]}})
        h = (75.0 if glyphed else 62.0) if dial else (46.0 if glyphed else 37.0)
        tops.append(y)
        heights.append(h)
        y += h

    # ---- number boxes on one line, each with its label to the left (as a menu has)
    x = LEFT
    for n in spec.get("inline", []):
        c, lab = ctl(n), label_of(n)
        lw = len(lab["text"]) * 6.0 + 6.0
        lab["presentation_rect"] = [x, y - 1.0, lw, 18.0]
        lab["textjustification"] = 0
        c["presentation_rect"] = [x + lw, y + 1.0, 34.0, 15.0]
        x += lw + 34.0 + 8.0
        placed.add(n)
    if spec.get("inline"):
        y += MENU_H

    # ---- buttons, in a row of their own at the bottom left (never beside a control)
    for col, n in enumerate(buttons):
        b = named.get(f"{n}_button")
        if b is None:
            raise ValueError(f"arrange: no button {n!r}")
        bx, by_, bw, bh = b["presentation_rect"]
        near = [named[f"lbl_{n}"]] if f"lbl_{n}" in named else [c for c in by_id.values() if c.get("maxclass") == "comment" and c.get("presentation")
                and abs(c["presentation_rect"][0] + c["presentation_rect"][2] / 2 - bx - bw / 2) < 20
                and 0 <= by_ - c["presentation_rect"][1] < 30]
        new = [LEFT + col * pitch + 5.0, y + 18.0, bw, bh]
        for o in by_id.values():                      # the face and outline drawn under a ubutton
            if o is not b and o.get("presentation_rect") == b["presentation_rect"]:
                o["presentation_rect"] = list(new)
        b["presentation_rect"] = new
        if near:
            near[-1]["presentation_rect"] = [new[0] + bw / 2 - 25.0, y, 50.0, 18.0]
            near[-1]["textjustification"] = 1
        placed.add(f"{n}_button")
    if buttons:
        y += 46.0

    y = stack(spec.get("below", []), y)

    info = [b for b in by_id.values() if b.get("presentation") and str(b.get("varname", "")).endswith("_info")]
    for b in info:                                    # a module's status line goes under everything
        b["presentation_rect"] = [LEFT, y, width - LEFT - 4.0, 18.0]
        y += 18.0
    height = y + 4.0
    g = named.get("graph")
    if g is not None and "graph" not in spec and not spec.get("graph_top"):         # a collapsible graph hangs under the panel
        gh = float(defn["panel_graph"]["height"])
        height = y + 4.0 + 12.0                       # its closed bar
        g["jsarguments"] = [g["jsarguments"][0], height, height + gh, width]
        g["presentation_rect"] = [0.0, height - 12.0, width, 12.0 + gh]
    if "graph" in spec:
        col, row, nc, nr = spec["graph"]
        g = named["graph"]
        a = g["jsarguments"]                          # kind, closed, open, width[, "inline"]
        gw = float(spec.get("graph_width", a[3]))      # the drawing's own width, which sets its shape
        g["jsarguments"] = [a[0], 0.0, float(defn["panel_graph"]["height"]), gw, "inline"]
        gsize = spec.get("graph_size", [nc * pitch - 3.0, sum(heights[row:row + nr]) - 6.0])
        g["presentation_rect"] = [LEFT + col * pitch, tops[row] + 2.0] + [float(v) for v in gsize]
        width = max(width, LEFT + col * pitch + gsize[0] + 5.0)

    # ---- the frame and the title bar follow the new width
    panels = [b for b in by_id.values() if b.get("maxclass") == "panel" and b.get("presentation")]
    frame = max(panels, key=lambda b: b["presentation_rect"][2] * b["presentation_rect"][3])
    fx, fy, fw, fh = frame["presentation_rect"]
    frame["presentation_rect"] = [fx, fy, width, height]
    shift = width - fw
    for b in by_id.values():
        r = b.get("presentation_rect")
        if b.get("presentation") and r and b is not frame and r[1] < TOP - 1.0 and r[0] > fw / 2.0:
            b["presentation_rect"] = [r[0] + shift, r[1], r[2], r[3]]

    for b in by_id.values():                          # nothing may be left behind
        r = b.get("presentation_rect")
        if (b.get("presentation") and r and not b.get("hidden") and r[1] >= TOP - 1.0 and
                b.get("maxclass") in ("live.dial", "live.numbox", "live.menu", "live.text", "button", "ubutton")):
            if b.get("varname") not in placed and b["id"] not in moved and b.get("varname") not in spec.get("title", []):
                raise ValueError(f"arrange: {b.get('varname')!r} is on the panel but not arranged")
    right = width - 26.0                          # the toggles end left of bypass
    for t in reversed(toggles):
        _, ty, tw, th = t["presentation_rect"]
        t["presentation_rect"] = [right - tw, ty, tw, th]
        right -= tw + 3.0
    boxes.extend(strips)
