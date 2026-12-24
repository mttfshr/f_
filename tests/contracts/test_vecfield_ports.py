"""
test_vecfield_ports.py -- every vecfield port says so, in its comment and in its type tag (docs/f-reference/f_vecfield_type.md).

The tag (`"type": "vec"` on an outlet or a mod inlet, `"in_type": "vec"` for the main inlet) draws the type dots and feeds
the reference pages, so a port described as a vecfield without it is shown as a plain texture. Read from the definitions,
which the drift test ties to the shipped patchers.

  - a port whose comment names a vecfield carries the tag. A comment that says "not a vecfield" (f_pendulum_field, outlet 1)
    does not name one
  - a port with the tag starts its comment with "vecfield:" and then says what the field holds. An inlet that takes a vecfield
    or something else (f_particles, inlet 1) follows the same rule and says both
Paused modules (.specify/paused/) are left out.

Run:  tests/run.sh -q tests/contracts/test_vecfield_ports.py
"""
import re
import sys

import paths as _paths
import build_patcher as bp

from harness import check, run

NAMES_ONE = re.compile(r"\bvec(?:tor)?[ -]?fields?\b", re.I)
DENIES_ONE = re.compile(r"\bnot an? (?:f_)?vec(?:tor)?[ -]?field\b", re.I)


def ports(defn):
    """[(name, type tag, comment)] of every outer port, counted from 0; a named (`tag`) texture has no port of its own."""
    out, k = [], 0
    if not defn.get("driving_inlet"):
        out.append(("inlet 0", defn.get("in_type"), defn.get("inlet_comment", "")))
        k = 1
    for m in defn.get("mod_inlets", []):
        if "tag" in m:
            out.append((f"named texture {m['tag']}", m.get("type"), m.get("label", "")))
            continue
        out.append((f"inlet {k}", m.get("type"), m.get("label", "")))
        k += 1
    return out + [(f"outlet {i}", o.get("type"), o.get("comment", "")) for i, o in enumerate(defn.get("outlets", []))]


def problems(defn):
    """What is wrong with the vecfield ports of one definition, as a list of strings."""
    out = []
    for where, tag, text in ports(defn):
        text = text or ""
        if tag == "vec":
            if not re.match(r"vecfield: \S", text):
                out.append(f'{where}: tagged vec, but its comment does not start "vecfield: ": {text!r}')
        elif NAMES_ONE.search(DENIES_ONE.sub("", text)):
            out.append(f"{where}: described as a vecfield without the vec tag: {text!r}")
    return out


def definitions():
    paused = {p.name for p in (_paths.REPO / ".specify" / "paused").iterdir() if p.is_dir()}
    for path in sorted((_paths.REPO / "src").glob("*/definition.py")):
        if path.parent.name not in paused:
            yield path.parent.name, bp.load_definition(str(path))


def test_every_vecfield_port_is_tagged_and_labeled():
    n = 0
    for name, defn in definitions():
        found = problems(defn)
        n += sum(tag == "vec" for _, tag, _ in ports(defn))
        for p in found:
            print(f"  {name} {p}")
        if found:
            check(f"{name}: vecfield ports", len(found), 0)
    check("at least 40 vecfield ports were read", 0 if n >= 40 else 1, 0)


def test_the_check_catches_each_mistake():
    def n(**kw):
        return len(problems(kw))
    check("untagged outlet", abs(n(outlets=[{"comment": "gradient (vecfield)"}]) - 1), 0)
    check("untagged mod inlet", abs(n(mod_inlets=[{"label": "a vector field"}]) - 1), 0)
    check("untagged main inlet", abs(n(inlet_comment="vecfield: the force") - 1), 0)
    check("tagged, bare label", abs(n(outlets=[{"type": "vec", "comment": "vecfield"}]) - 1), 0)
    check("tagged main inlet, no comment", abs(n(in_type="vec") - 1), 0)
    check("tagged as a tensor", abs(n(outlets=[{"type": "tensor", "comment": "vecfield: x"}]) - 1), 0)
    check("a denial is not a vecfield", n(outlets=[{"comment": "a modulation texture, not a vecfield"}]), 0)
    check("a denial does not hide a claim", abs(n(outlets=[{"comment": "not a vecfield here, a vecfield there"}]) - 1), 0)
    check("a correct port", n(outlets=[{"type": "vec", "comment": "vecfield: the flow"}]), 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
