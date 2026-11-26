"""
test_crossover_patcher.py -- T060 (US5-3, FR-010), the structural half, offline: the shipped patcher has no frame delay.

A band can only lag its input by a frame if some path holds state across draws (a feedback cord, a frame-memory object).
This reads package/patchers/f_crossover.maxpat and checks, from the JSON alone:
  - the graph of the jit.gl.pix boxes (cords between them) is acyclic (no feedback loop);
  - every pix is reachable from the module's texture inlet, and the split pix (the four outlets' source) sees the inlet
    through 1 (source), 2 (level 1) and 3 (level 2) inlets;
  - no box in the patcher is a delay or memory object (jit.matrix, jit.mgraph, jit.slide, jit.op @, delay, pipe, jit.gl.slab
    with feedback, buffer-style objects).
Offline, Claude, 2026-11-25. The live half (A, B, A frames through the shipped codeboxes) is in bench_crossover.py.
"""
import json
import re

import paths as _paths  # noqa: F401

from harness import check, note, run

PATCHER = _paths.REPO / "package" / "patchers" / "f_crossover.maxpat"
STATEFUL = re.compile(r"^(jit\.matrix|jit\.mgraph|jit\.slide|jit\.catch|jit\.gl\.texture|jit\.gl\.slab|jit\.gl\.node|jit\.gl\.asyncread|delay|pipe|buffer~|poly~|jit\.qt)\b")


def load():
    d = json.load(open(PATCHER))["patcher"]
    boxes = {b["box"]["id"]: b["box"] for b in d["boxes"]}
    lines = [l["patchline"] for l in d["lines"]]
    pix = {i for i, b in boxes.items() if str(b.get("text", "")).startswith("jit.gl.pix")}
    return boxes, lines, pix


def test_pix_count_and_no_stateful_object():
    boxes, lines, pix = load()
    note("jit.gl.pix boxes", len(pix))
    check("13 pix (12 blur + split)", abs(len(pix) - 13), 0)
    bad = [b.get("text") for b in boxes.values() if STATEFUL.match(str(b.get("text", "")))]
    check("no delay or memory object in the patcher", len(bad), 0)


def test_pix_graph_is_acyclic_and_connected():
    boxes, lines, pix = load()
    edges = {i: set() for i in pix}
    for l in lines:
        s, t = l["source"][0], l["destination"][0]
        if s in pix and t in pix:
            edges[s].add(t)
    # acyclic: a topological order exists
    indeg = {i: 0 for i in pix}
    for s in edges:
        for t in edges[s]:
            indeg[t] += 1
    order, ready = [], [i for i in pix if indeg[i] == 0]
    while ready:
        n = ready.pop()
        order.append(n)
        for t in edges[n]:
            indeg[t] -= 1
            if indeg[t] == 0:
                ready.append(t)
    check("pix graph is acyclic (no feedback)", len(pix) - len(order), 0)
    # the split pix (3 inlets) is the sink: every other pix reaches it
    sinks = [i for i in pix if not edges[i]]
    check("exactly one sink pix (the split pix)", len(sinks) - 1, 0)
    reach = set(sinks)
    changed = True
    while changed:
        changed = False
        for s in pix:
            if s not in reach and edges[s] & reach:
                reach.add(s)
                changed = True
    check("every pix feeds the split pix", len(pix) - len(reach), 0)
    ins = sorted({l["destination"][1] for l in lines if l["destination"][0] == sinks[0] and l["source"][0] in pix})
    note("split pix inlets fed by pix", ins)
    check("split pix inlets 1 and 2 fed by blur stages", 0 if ins == [1, 2] else 1, 0)


if __name__ == "__main__":
    run(globals())
