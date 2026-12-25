"""
test_vecfield_ports.py -- every vecfield port says so, in its comment and in its type tag (docs/f-reference/f_vecfield_type.md).

The tag (`"type": "vec"` on an outlet or a mod inlet, `"in_type": "vec"` for the main inlet) draws the type dots and feeds
the reference pages, so a port described as a vecfield without it is shown as a plain texture. Read from the definitions,
which the drift test ties to the shipped patchers.

  - a port whose comment names a vecfield carries the tag. A comment that says "not a vecfield" (f_pendulum_field, outlet 1)
    does not name one
  - a port with the tag starts its comment with "vecfield:" and then says what the field holds. An inlet that takes a vecfield
    or something else (f_particles, inlet 1) follows the same rule and says both
  - every port with the tag has a line in UNITS below, saying how it handles a frame that is not square. A port without one
    fails, so a new vecfield module, or a paused one that comes back, cannot skip the question
The units check cannot tell whether the arithmetic is right: it makes someone answer, and the wide-frame test a "converts"
line names does the measuring.
Paused modules (.specify/paused/) are left out.

Run:  tests/run.sh -q tests/contracts/test_vecfield_ports.py
"""
import re
import sys

import paths as _paths
import build_patcher as bp

from harness import check, note, run

NAMES_ONE = re.compile(r"\bvec(?:tor)?[ -]?fields?\b", re.I)
DENIES_ONE = re.compile(r"\bnot an? (?:f_)?vec(?:tor)?[ -]?field\b", re.I)


# How each port handles width / height. A vecfield's x is a fraction of the frame width and its y of the height, so a direction, slope,
# length or turn on screen needs x divided by width / height on the way out, or multiplied by it on the way in.
#   converts  it does that; the text is the test that measures it on a wide frame, "<folder in tests/modules>/<file>:<function>"
#   frame     already in frame fractions, nothing to convert; the text says why
#   passes    the vector goes through as it came
#   open      it works out something on screen without converting, so it is off on a wide frame; the text says what. Printed on every run
# From reading the code (Claude, 2026-12-24).
UNITS = {
    ("f_branch", "outlet 2"): ("converts", "branch/test_branch.py:test_the_flow_keeps_its_direction_on_a_wide_frame"),
    ("f_caustic", "inlet 1"): ("frame", "added to a 0 to 1 position in f_caustic_sheets.jxs"),
    ("f_cgl", "outlet 1"): ("frame", "the complex field itself, not a direction on screen"),
    ("f_chladni", "outlet 1"): ("converts", "chladni/test_chladni.py:test_vecfield_crosses_the_lines_squarely_on_a_wide_frame"),
    ("f_crack", "outlet 1"): ("frame", "the script draws the pull in shares of the frame's width and height"),
    ("f_crack", "outlet 2"): ("converts", "crack/test_crack.py:test_flow_and_flash_picture"),
    ("f_engrave", "inlet 1"): ("converts", "engrave/test_engrave.py:test_vecfield_steers_the_lines_where_it_has_strength"),
    ("f_faraday", "outlet 1"): ("converts", "faraday/test_faraday.py:test_outlets"),
    ("f_gs", "outlet 1"): ("converts", "gs/test_gs.py:test_US4_gradient_encode"),
    ("f_jam", "inlet 1"): ("converts", "jam/test_jam.py:test_forces_follow_the_field"),
    ("f_particles", "inlet 1"): ("converts", "particles/test_particles.py:test_a_vecfield_is_in_frame_fractions_on_a_wide_frame"),
    ("f_quasi", "outlet 1"): ("converts", "quasi/test_quasi.py:test_vecfield_x_is_a_fraction_of_the_frame_width"),
    ("f_rain", "outlet 2"): ("converts", "rain/test_rain.py:test_motion"),
    ("f_rain", "outlet 4"): ("converts", "rain/test_rain.py:test_rain_alone_and_lens_field"),
    ("f_rt", "outlet 1"): ("converts", "rt/test_rt.py:test_velocity_outlet_encoding"),
    ("f_sandpile", "inlet 3"): ("converts", "sandpile/test_sandpile.py:test_maps"),
    ("f_singularities", "inlet 0"): ("frame", "counts turns around a point; stretching x changes no count"),
    ("f_soap", "inlet 1"): ("converts", "soap/test_soap.py:test_field_inlet"),
    ("f_soap", "outlet 2"): ("converts", "soap/test_soap.py:test_look"),
    ("f_tf_axisflow", "inlet 1"): ("converts", "tf_axisflow/test_tf_axisflow.py:test_reference_keeps_its_direction_on_a_wide_frame"),
    ("f_tf_axisflow", "outlet 0"): ("converts", "tf_axisflow/test_tf_axisflow.py:test_aspect_preserves_pixel_direction"),
    ("f_tf_strain", "inlet 0"): ("converts", "tf_strain/test_tf_strain.py:test_turning_is_not_strain_at_any_frame_shape"),
    ("f_vf_advect", "inlet 1"): ("frame", "added to a 0 to 1 coordinate"),
    ("f_vf_advect", "outlet 2"): ("converts", "vf_advect/test_vf_advect.py:test_gradient_outlet_pushes_evenly_on_a_wide_frame"),
    ("f_vf_ch", "inlet 1"): ("frame", "added to a 0 to 1 coordinate"),
    ("f_vf_ch", "inlet 2"): ("frame", "added to a 0 to 1 coordinate"),
    ("f_vf_ch", "outlet 1"): ("passes", "a blend of the two inlets"),
    ("f_vf_erode", "inlet 2"): ("converts", "vf_erode/test_vf_erode.py:test_field_pushes_evenly_on_a_wide_frame"),
    ("f_vf_fieldmap", "outlet 0"): ("converts", "vf_fieldmap/test_vf_fieldmap.py:test_round_bump_gives_round_field"),
    ("f_vf_flow", "outlet 0"): ("converts", "vf_flow/test_vf_flow.py:test_direction_is_the_same_on_screen_on_any_frame"),
    ("f_vf_fluid", "inlet 0"): ("frame", "added to a velocity that is itself in frame fractions"),
    ("f_vf_fluid", "outlet 0"): ("frame", "the solver moves 0 to 1 coordinates by it"),
    ("f_vf_glow", "inlet 1"): ("frame", "added to a 0 to 1 coordinate"),
    ("f_vf_lbm", "outlet 0"): ("converts", "vf_lbm/test_vf_lbm.py:test_uniform_flow_is_a_fixed_point_empty_mask"),
    ("f_vf_lk", "outlet 0"): ("frame", "solves for the motion in 0 to 1 coordinates"),
    ("f_vf_potential", "inlet 1"): ("converts", "vf_potential/test_vf_potential.py:test_the_same_push_on_screen_counts_the_same_in_any_direction_on_a_wide_frame"),
    ("f_vf_prism", "inlet 1"): ("converts", "vf_prism/test_vf_prism.py:test_spread_turns_and_feather_runs_across_on_a_wide_frame"),
    ("f_vf_prism", "outlet 2"): ("converts", "vf_prism/test_vf_prism.py:test_spread_turns_and_feather_runs_across_on_a_wide_frame"),
    ("f_vf_repulse", "outlet 0"): ("frame", "points along the 0 to 1 offsets it samples"),
    ("f_vf_resonate", "inlet 1"): ("frame", "added to a 0 to 1 coordinate"),
    ("f_vf_seeds", "inlet 1"): ("converts", "vf_seeds/test_vf_seeds_render.py:test_a_mark_points_along_the_vector_on_a_wide_frame"),
    ("f_vf_split", "inlet 0"): ("passes", "shows R and G as they are"),
    ("f_vf_stamp", "inlet 1"): ("passes", "masked by the stamp"),
    ("f_vf_stamp", "outlet 1"): ("converts", "vf_stamp/test_vf_stamp.py:test_push_is_even_on_a_wide_frame"),
    ("f_vf_streak", "inlet 1"): ("frame", "added to a 0 to 1 coordinate"),
    ("f_vf_vortex", "outlet 0"): ("frame", "made in 0 to 1 coordinates: it is oval on a wide frame, and its vectors fit the oval"),
    ("f_vf_vortex_multi", "outlet 0"): ("frame", "made in 0 to 1 coordinates, as f_vf_vortex"),
    ("f_vf_vorticity", "inlet 0"): ("converts", "vf_vorticity/test_vf_vorticity.py:test_a_stretched_flow_without_swirl_gets_no_push_on_a_wide_frame"),
    ("f_vf_vorticity", "outlet 0"): ("converts", "vf_vorticity/test_vf_vorticity.py:test_a_round_swirl_on_a_wide_frame_is_pushed_along_its_own_turn"),
    ("f_vf_warp", "inlet 1"): ("frame", "added to a 0 to 1 coordinate"),
    ("f_wave_field", "outlet 1"): ("converts", "wave_field/test_wave_field.py:test_vecfield_crosses_the_waves_squarely_on_a_wide_frame"),
}
KINDS = ("converts", "frame", "passes", "open")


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


def unit_problems(live, units, has_test):
    """What is wrong with a units table, given the tagged ports [(module, port)] and has_test("folder/file.py:function")."""
    out = [f"{m} {w}: no line in UNITS (does it convert for width / height?)" for m, w in live if (m, w) not in units]
    for (m, w), (kind, text) in units.items():
        if (m, w) not in live:
            out.append(f"{m} {w}: in UNITS, but not a tagged port")
        if kind not in KINDS:
            out.append(f"{m} {w}: {kind!r} is not one of {KINDS}")
        elif kind == "converts" and not has_test(text):
            out.append(f"{m} {w}: no such wide-frame test: {text!r}")
        elif not text.strip():
            out.append(f"{m} {w}: no reason given")
    return out


def has_test(where):
    file, _, name = where.partition(":")
    path = _paths.REPO / "tests" / "modules" / file
    return bool(re.fullmatch(r"test_\w+", name)) and path.is_file() and f"\ndef {name}(" in path.read_text()


def test_every_vecfield_port_states_its_units():
    live = [(name, w) for name, defn in definitions() for w, tag, _ in ports(defn) if tag == "vec"]
    found = unit_problems(live, UNITS, has_test)
    for p in found:
        print(f"  {p}")
    for (m, w), (kind, text) in UNITS.items():
        if kind == "open":
            note(f"open: {m} {w}", text)
    check("vecfield ports without a sound line in UNITS", len(found), 0)


def test_the_units_check_catches_each_mistake():
    port, there = ("f_x", "outlet 0"), "vf_flow/test_vf_flow.py:test_direction_is_the_same_on_screen_on_any_frame"

    def n(units, live=(port,)):
        return len(unit_problems(list(live), units, has_test))
    check("a port with no line", abs(n({}) - 1), 0)
    check("a line with no port", abs(n({port: ("converts", there)}, live=()) - 1), 0)
    check("an unknown kind", abs(n({port: ("fine", "yes")}) - 1), 0)
    check("no reason", abs(n({port: ("frame", " ")}) - 1), 0)
    check("a test that does not exist", abs(n({port: ("converts", there + "s")}) - 1), 0)
    check("a file that does not exist", abs(n({port: ("converts", "vf_flow/none.py:test_x")}) - 1), 0)
    check("no test named", abs(n({port: ("converts", "")}) - 1), 0)
    check("a sound line", n({port: ("converts", there)}), 0)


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
