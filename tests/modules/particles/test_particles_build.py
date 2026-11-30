"""
test_particles_build.py -- structural checks of the BUILT f_particles patcher (package/patchers/f_particles.maxpat), offline, no Max (tasks T024).
Written 2026-11-29 (Claude, offline). The raw layer (src/f_particles/raw_ui.json, from particles_scene.py) addresses builder-assigned ids; this pins them
(comp obj-5, update obj-50, pass obj-51, the route box obj-4 and the `reset` outlet), checks every raw cord resolves, the feedback and seed cords land on the right
inlets, and the codeboxes' Params are the ones the wiring drives. It does NOT show the module works: that is T030 to T033.
"""
import json
import re
import sys

import paths as _paths
from harness import check, run

REPO = _paths.REPO
sys.path.insert(0, str(REPO / "src" / "f_particles"))
import particles_scene as ps  # noqa: E402

P = json.loads((REPO / "package" / "patchers" / "f_particles.maxpat").read_text())["patcher"]
BOXES = {b["box"]["id"]: b["box"] for b in P["boxes"]}
LINES = [l["patchline"] for l in P["lines"]]


def test_stage_ids_are_the_ones_the_raw_layer_assumes():
    for oid, name in ((ps.COMP, "particles_comp"), (ps.UPDATE, "particles_update"), (ps.PASS, "particles_pass")):
        check(f"{oid} is the {name} pix", float(name in BOXES[oid].get("text", "")), 1.0)
    check("the composite is the primary pix with three inlets and three outlets", float(BOXES[ps.COMP]["numinlets"] == 3 and BOXES[ps.COMP]["numoutlets"] == 3), 1.0)


def test_reset_outlet_is_the_route_token_index():
    toks = BOXES[ps.ROUTE]["text"].split()[1:]
    check("the route box is obj-4 and has a `reset` token", float("reset" in toks), 1.0)
    check("the raw layer's RESET_ROUTE_OUTLET is that token's index", float(toks.index("reset") == ps.RESET_ROUTE_OUTLET), 1.0)


def test_every_cord_resolves():
    bad = [(l["source"][0], l["destination"][0]) for l in LINES if l["source"][0] not in BOXES or l["destination"][0] not in BOXES]
    check("cords whose source or destination box is missing", float(len(bad)), 0.0)


def test_feedback_seed_capture_and_field_land_on_the_right_inlets():
    want = {(ps.PASS, 0, ps.UPDATE, 1): "pass -> update, the previous state",
            ("obj-raw-24", 0, ps.UPDATE, 2): "seed texture -> update inlet 3",
            ("obj-raw-6", 0, ps.COMP, 1): "capture -> comp inlet 2"}
    have = {(l["source"][0], l["source"][1], l["destination"][0], l["destination"][1]) for l in LINES}
    for k, why in want.items():
        check(why, float(k in have), 1.0)
    check("update -> pass (the feedback loop's first half)", float(any(l["source"][0] == ps.UPDATE and l["destination"][0] == ps.PASS for l in LINES)), 1.0)
    check("update -> the state adapter slab", float((ps.UPDATE, 0, "obj-raw-1", 0) in have), 1.0)
    fed = {l["destination"][1] for l in LINES if l["destination"][0] == ps.COMP and l["source"][0] not in ("obj-raw-6",)}
    check("the comp's third inlet (the field guard) is fed", float(2 in fed), 1.0)


def test_codebox_params_are_driven():
    """Every Param of the update codebox is either a control, an internal driven by wiring, or sent at load."""
    code = (REPO / "src" / "f_particles" / "codebox_update.gen").read_text()
    params = set(re.findall(r"^Param (\w+)\(", code, re.M))
    sent = set()
    for b in BOXES.values():
        m = re.match(r"param (\w+) ", b.get("text", "")) or re.match(r"prepend param (\w+)", b.get("text", ""))
        if m:
            sent.add(m.group(1))
    route = set(BOXES[ps.ROUTE]["text"].split()[1:])
    # fw and fh come from the render-size broadcast (`prepend param fw|fh`)
    sent |= {"fw", "fh"} if any("prepend param fw" in b.get("text", "") for b in BOXES.values()) else set()
    undriven = sorted(params - sent - route)
    check(f"update codebox Params with no source of messages {undriven}", float(len(undriven)), 0.0)


def test_the_capture_follows_the_render_size():
    """Matt, 2026-11-29: a fixed square capture stretched the dots at 16:9. The render-size broadcast now sets the capture node's size, the shader's resx and resy, and the
    composite's capw and caph (all of them driven by `prepend param` boxes from `unpack i i`)."""
    have = {(l["source"][0], l["source"][1], l["destination"][0], l["destination"][1]) for l in LINES}
    check("`dim $1 $2` reaches the capture node", float(("obj-raw-62", 0, "obj-raw-6", 0) in have), 1.0)
    check("resx and resy reach the shader", float(("obj-raw-64", 0, "obj-raw-7", 0) in have and ("obj-raw-65", 0, "obj-raw-7", 0) in have), 1.0)
    check("capw and caph reach the composite", float(("obj-raw-66", 0, ps.COMP, 0) in have and ("obj-raw-67", 0, ps.COMP, 0) in have), 1.0)
    into_node = sorted(l["source"][0] for l in LINES if l["destination"][0] == "obj-raw-6" and l["destination"][1] == 0)
    check("only the render-size broadcast sets the capture node (an init dim after it left the capture square and drew no particles, 2026-11-29)", float(into_node == ["obj-raw-62"]), 1.0)
    comp = (REPO / "src" / "f_particles" / "codebox_composite.gen").read_text()
    check("the composite declares capw and caph", float("Param capw(" in comp and "Param caph(" in comp), 1.0)
    shader = (REPO / "package" / "code" / "f_particles_points.jxs").read_text()
    check("the shader takes resx and resy (no square res)", float('name="resx"' in shader and 'name="resy"' in shader and 'name="res"' not in shader), 1.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
