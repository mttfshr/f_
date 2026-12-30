"""
cords.py -- tidy the cords of a built module's edit view, and undo it for code that reads the wiring.

route(patcher) runs when build_patcher.py writes a module:
  - every parameter message into a jit.gl.pix goes through `s #0_<param>` / `r #0_<param>` instead of a long cord;
  - its attrui sits beside the pix it writes, fed by the receive (an attrui reads its value from the object it is
    wired to, so it cannot sit before the send); one attrui per pix;
  - the pix nodes are stacked in one column, and the cords that are left are bent round it.

unroute(patcher) puts the direct cords back, so drift.py, capture and the contract tests see the wiring the builder
describes.  It does nothing to a patcher that was never routed.  Positions are not restored.

Both take and return the inner `patcher` dict, in place.
"""
import copy

from check_cords import path

COL, ATTR_W, RCV_W = 150.0, 140.0, 110.0      # one parameter column beside a pix
ROW, BARE_ROW = 110.0, 60.0                   # height of a pix with, and without, parameter columns
SEND_Y = 310.0
LEFT = 40.0


def _boxes(patcher):
    return {b["box"]["id"]: b["box"] for b in patcher["boxes"]}


def _is_pix(box):
    return box.get("text", "").startswith("jit.gl.pix")


def _param_name(box):
    """the parameter a box's messages write, or None if it is not a parameter source"""
    if box["maxclass"] == "attrui":
        return box.get("attr")
    words = box.get("text", "").split()
    if box["maxclass"] == "newobj" and words[:2] == ["prepend", "param"] and len(words) == 3:
        return words[2]
    if box["maxclass"] == "message" and words[:1] == ["param"] and len(words) == 3:
        return words[1]
    return None


def route(patcher):
    B = _boxes(patcher)
    lines = [ln["patchline"] for ln in patcher["lines"]]
    pix = sorted((i for i, b in B.items() if _is_pix(b)),
                 key=lambda i: (B[i]["patching_rect"][1], B[i]["patching_rect"][0]))

    def into_pix(ln):
        d, di = ln["destination"]
        return d in pix and di == 0 and _param_name(B[ln["source"][0]]) is not None

    targets = {}                                              # source box -> the pix it writes
    for ln in lines:
        if into_pix(ln):
            targets.setdefault(ln["source"][0], []).append(ln["destination"][0])
    if not targets:
        return patcher
    keep = [ln for ln in lines if not into_pix(ln)]

    def add(bid, box):
        B[bid] = dict(box, id=bid)
        patcher["boxes"].append({"box": B[bid]})
        return bid

    def obj(bid, text, x, y, w, nin, nout):
        box = {"maxclass": "newobj", "text": text, "numinlets": nin, "numoutlets": nout,
               "patching_rect": [x, y, w, 22.0]}
        if nout:
            box["outlettype"] = [""]
        return add(bid, box)

    # one send name for each (parameter, what feeds it): the builder's extra attruis of a multi-stage
    # parameter share their control, so they share a name
    groups = {}
    for src in targets:
        if B[src]["maxclass"] == "attrui":
            feeds = tuple(sorted(tuple(ln["source"]) for ln in keep if ln["destination"][0] == src))
        else:
            feeds = ((src, 0),)
        if feeds:
            groups.setdefault((_param_name(B[src]), feeds), []).append(src)
    name_of, used = {}, {}
    for (param, _), members in groups.items():
        used[param] = used.get(param, 0) + 1
        name = param if used[param] == 1 else f"{param}_{used[param]}"
        name_of.update({m: name for m in members})

    columns = {p: [s for s, ts in targets.items() if p in ts] for p in pix}
    x0 = LEFT + 20.0 + COL * max(len(v) for v in columns.values())

    # ---- make room: pix in one column to the right of the parameter columns ------
    old_bottom = max(B[p]["patching_rect"][1] for p in pix)
    panels = [b["patching_rect"][0] for b in B.values()
              if b["maxclass"] == "panel" and b["patching_rect"][2] > 100]
    service_x = min(panels) if panels else float("inf")
    y = B[pix[0]]["patching_rect"][1] + 70.0
    for p in pix:
        r = B[p]["patching_rect"]
        B[p]["patching_rect"] = [x0, y, r[2], r[3]]
        y += ROW if columns[p] else BARE_ROW
    dy = B[pix[-1]]["patching_rect"][1] - old_bottom
    right = max(x0 + B[p]["patching_rect"][2] for p in pix) + 16.0
    service_dx = max(0.0, right + 12.0 * len(lines) ** 0.5 + 120.0 - service_x)
    for i, b in B.items():
        r = list(b["patching_rect"])
        if i in pix:
            continue
        if r[0] >= service_x:
            r[0] += service_dx
        else:
            if r[1] > old_bottom:
                r[1] += dy
            if b["maxclass"] == "outlet":
                r[0] += x0 - 30.0
        b["patching_rect"] = r

    # ---- one send per name --------------------------------------------------------
    sent, n = set(), 0
    for src, name in name_of.items():
        is_attr = B[src]["maxclass"] == "attrui"
        feeds = [ln for ln in keep if ln["destination"][0] == src] if is_attr else []
        for ln in feeds:
            keep.remove(ln)
        if name in sent:
            continue
        sent.add(name)
        n += 1
        width = max(50.0, 6.0 * len(name) + 36.0)
        if is_attr:
            port_x = path({"source": feeds[0]["source"], "destination": [src, 0]}, B)[0][0]
            sid = obj(f"rt-s{n}", f"s #0_{name}", port_x - 9.5, SEND_Y, width, 1, 0)
            keep.extend({"source": list(ln["source"]), "destination": [sid, 0]} for ln in feeds)
        else:
            r = B[src]["patching_rect"]
            sid = obj(f"rt-s{n}", f"s #0_{name}", r[0], r[1] + r[3] + 12.0, width, 1, 0)
            keep.append({"source": [src, 0], "destination": [sid, 0]})

    # ---- beside each pix: receive -> attrui -> pix, on a shared run into inlet 0 -----
    moved, m = set(), 0
    for p in pix:
        py = B[p]["patching_rect"][1]
        for k, src in enumerate(columns[p]):
            is_attr = B[src]["maxclass"] == "attrui"
            x = LEFT + k * COL
            end = None
            if is_attr:
                if src not in moved:
                    moved.add(src)
                    end = src
                    B[src]["patching_rect"] = [x, py - 40.0, ATTR_W, 22.0]
                else:
                    m += 1
                    box = copy.deepcopy(B[src])
                    box.pop("varname", None)
                    end = add(f"rt-a{m}-{src}", box)
                    B[end]["patching_rect"] = [x, py - 40.0, ATTR_W, 22.0]
            if src in name_of:
                m += 1
                rid = obj(f"rt-r{m}", f"r #0_{name_of[src]}", x, py - 68.0, RCV_W, 0, 1)
                if end:
                    keep.append({"source": [rid, 0], "destination": [end, 0]})
                else:
                    end = rid
            ln = {"source": [end, 0], "destination": [p, 0]}
            (sx, _), (dx, ty) = path(ln, B)
            ln["midpoints"] = [sx, ty - 7.0, dx, ty - 7.0]
            keep.append(ln)

    _bend(B, keep, pix, right)
    patcher["lines"] = [{"patchline": ln} for ln in keep]
    return patcher


def _bend(B, cords, pix, right):
    """textures and draw bangs into a pix go down the left margin; pix cords that skip a row or run
    upward go round the right of the column"""
    left_lane = right_lane = 0
    for ln in cords:
        (s, _), (d, _) = ln["source"], ln["destination"]
        if s.startswith("rt-") or d.startswith("rt-") or "midpoints" in ln or _param_name(B[s]) is not None:
            continue
        points = path(ln, B)
        (sx, sy), (dx, dy) = points[0], points[-1]
        if d in pix and s not in pix:
            x = 28.0 - 5.0 * (left_lane % 5)
            left_lane += 1
            ln["midpoints"] = [sx, sy + 6.0, x, sy + 6.0, x, dy - 6.0, dx, dy - 6.0]
        elif s in pix and (dy < sy or dy - sy > ROW):
            x = right + 12.0 * right_lane
            step = 6.0 + 3.0 * (right_lane % 3)
            right_lane += 1
            ln["midpoints"] = [sx, sy + step, x, sy + step, x, dy - step, dx, dy - step]


def unroute(patcher):
    B = _boxes(patcher)
    lines = [ln["patchline"] for ln in patcher.get("lines", [])]

    def named(prefix):
        out = {}
        for i, b in B.items():
            words = b.get("text", "").split()
            if b["maxclass"] == "newobj" and len(words) == 2 and words[0] == prefix and words[1].startswith("#0_"):
                out.setdefault(words[1], []).append(i)
        return out

    sends, receives = named("s"), named("r")
    drop, gone, added = set(), [], []
    for name, rids in receives.items():
        sids = sends.get(name, [])
        out = [ln for ln in lines if ln["source"][0] in rids]
        if not sids or not all(B[ln["destination"][0]]["maxclass"] == "attrui" or _is_pix(B[ln["destination"][0]])
                               for ln in out):
            continue
        feeds = [ln for ln in lines if ln["destination"][0] in sids]
        attruis = [ln["destination"][0] for ln in out if B[ln["destination"][0]]["maxclass"] == "attrui"]
        originals = [a for a in attruis if not a.startswith("rt-")]
        direct = [ln["destination"] for ln in out if _is_pix(B[ln["destination"][0]])]
        drop.update(sids, rids)
        gone += out + feeds
        for a in originals:
            added += [{"source": list(f["source"]), "destination": [a, 0]} for f in feeds]
        added += [{"source": list(f["source"]), "destination": list(d)} for f in feeds for d in direct]
        for a in attruis:
            if a in originals:
                continue
            parent = a.split("-", 2)[-1]                       # rt-a<n>-<original id>
            parent = parent if parent in originals else originals[0]
            for ln in lines:
                if ln["source"][0] == a:
                    gone.append(ln)
                    added.append({"source": [parent, ln["source"][1]], "destination": list(ln["destination"])})
            drop.add(a)
    if not drop:
        return patcher
    # cords of an original attrui into its pix carried bend points too
    kept = [ln for ln in lines if not any(ln is g for g in gone)]
    for ln in kept:
        if B[ln["source"][0]]["maxclass"] == "attrui":
            ln.pop("midpoints", None)
    patcher["boxes"] = [b for b in patcher["boxes"] if b["box"]["id"] not in drop]
    patcher["lines"] = [{"patchline": ln} for ln in kept + added]
    return patcher
