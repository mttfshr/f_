#!/usr/bin/env python3
"""
benchdeps.py -- which bench files need to run?  (tests/bench.sh --changed)

A bench file's result is a function of its inputs: the Python it imports
(derived from the imports, transitively), the data files it reads (DATA below),
and the environment (Max and Vsynth versions, which changed results on
2026-10-04). If all of those equal what they were at the file's last green run,
running it again tells you nothing new, so --changed skips it and says so.

State lives in tests/.state/bench_green.json (gitignored, local to a checkout;
BENCH_GREEN=path overrides it, which the tests use):
{"files": {"bench_fluid": {"inputs": <hash>, "env": "...", "slow": false,
"when": "...", "modules": {...}}}}. An entry is written only after a file passes
and removed when it fails, so a skipped file is always one that last passed.

bench_modules is tracked per module (each shipped patcher is independent): when
only patchers changed, only those modules run (bench.sh passes BENCH_MODULES).

    python3 tests/lib/benchdeps.py list [--group regression|record|perf]   bench files, in run order
    python3 tests/lib/benchdeps.py plan [--slow] FILE...        what to run; reasons on stderr
    python3 tests/lib/benchdeps.py snapshot FILE                inputs now, as JSON
    python3 tests/lib/benchdeps.py record FILE --snapshot PATH [--slow] [--modules a,b]
    python3 tests/lib/benchdeps.py forget FILE

A bench file with no DATA entry always runs and is never recorded; a glob in
DATA that matches nothing is an error (a rename must not silently drop coverage).
tests/toolchain/test_benchdeps.py checks both against the real repo.

Not covered, on purpose: GPU driver, macOS, what else is open in Max. Run
tests/bench.sh (no flag) for the full regression set.
"""
import ast
import hashlib
import json
import os
import re
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent   # tests/lib -> repo root (stdlib only: no paths.py import)
RECORD = Path(os.environ.get("BENCH_GREEN") or ROOT / "tests" / ".state" / "bench_green.json")

_MACHINERY = ["tests/bench/bench.js", "tests/bench/bench.maxpat",
              "tests/bench/bench_default.genjit", "tests/bench/codeboxes/*.gen"]
_MODULE_BENCH = ["tests/bench/bench_module.js", "tests/bench/bench_module.maxpat",
                 "tests/bench/bench_module_empty.maxpat", "package/javascript/*.js",
                 "tests/lib/harness.py"]   # caustic_runner-based cost benches reach benchclient but not harness
_FLUID_CODEBOXES = ["src/f_vf_fluid/codebox_*.gen"]
_CAUSTIC = ["src/f_caustic/codebox_*.gen", "package/code/f_caustic_sheets.jxs", "src/f_caustic/scatter_scene.py"]

# Data inputs per bench file, globs relative to the repo root. Python imports are
# derived, so they are not listed here. Every tests/**/bench_*.py needs an entry.
DATA = {
    "bench_control": _MACHINERY,
    "bench_selftest": _MACHINERY,
    "bench_fft": _MACHINERY,
    "bench_temporal": _MACHINERY,
    "bench_perf": _MACHINERY,
    "bench_ca": _MACHINERY + ["src/f_ca/codebox_*.gen", "tests/modules/ca/ca_mirror.py"],
    "bench_rivalry": _MACHINERY + ["src/f_rivalry/codebox_*.gen", "tests/modules/rivalry/rivalry_mirror.py"],
    "bench_gradmix": _MACHINERY + ["src/f_rivalry/codebox_gm_*.gen", "src/f_rivalry/gen_dft.py", "tests/modules/gradmix/gradmix_mirror.py", "tests/modules/rivalry/rivalry_mirror.py"],
    "bench_freq": _MACHINERY + ["src/f_rivalry/codebox_fq_*.gen", "src/f_rivalry/codebox_gm_dft_*.gen", "src/f_rivalry/codebox_step.gen", "src/f_rivalry/codebox_seed.gen", "tests/modules/gradmix/freq_mirror.py", "tests/modules/gradmix/gradmix_mirror.py", "tests/modules/rivalry/rivalry_mirror.py"],
    "bench_fn": _MACHINERY + ["src/f_fn/codebox_*.gen", "tests/modules/fn/fn_mirror.py", "tests/modules/ca/ca_mirror.py"],
    "bench_rulerow": _MACHINERY + ["src/f_rulerow/codebox_*.gen", "tests/modules/rulerow/rulerow_mirror.py"],
    "bench_sandpile": _MACHINERY + ["src/f_sandpile/codebox_*.gen", "tests/modules/sandpile/sandpile_mirror.py"],
    "bench_mobius": _MACHINERY + ["src/f_mobius/codebox_*.gen", "tests/modules/mobius/mobius_mirror.py"],
    "bench_splitscreen": _MACHINERY + ["src/f_splitscreen/codebox_*.gen", "tests/modules/splitscreen/splitscreen_mirror.py"],
    "bench_stylus": _MACHINERY + ["src/f_stylus/codebox_ring.gen", "src/f_stylus/codebox_show.gen", "tests/modules/stylus/stylus_mirror.py"],
    "bench_stylus_module": _MODULE_BENCH + ["package/patchers/f_stylus.maxpat", "package/javascript/f_stylus.js", "tests/modules/stylus/stylus_mirror.py"],
    "bench_faraday_module": _MODULE_BENCH + ["package/patchers/f_faraday.maxpat", "src/f_faraday/codebox_*.gen", "tests/modules/faraday/faraday_mirror.py"],
    "bench_faraday": _MACHINERY + ["src/f_faraday/codebox_*.gen", "tests/modules/faraday/faraday_mirror.py"],
    "bench_soap_module": _MODULE_BENCH + ["package/patchers/f_soap.maxpat", "package/javascript/f_soap.js", "src/f_soap/codebox_*.gen", "tests/modules/soap/soap_mirror.py"],
    "bench_soap": _MACHINERY + ["src/f_soap/codebox_*.gen", "tests/modules/soap/*_mirror.py", "tests/modules/soap/test_soap.py", "tests/modules/soap/run_script.js", "package/javascript/f_soap.js"],
    "bench_fluid": _MACHINERY + _FLUID_CODEBOXES,
    "bench_fluid_probes": _MACHINERY + _FLUID_CODEBOXES,
    "bench_engrave": _MACHINERY + ["src/f_engrave/codebox_*.gen", "tests/modules/engrave/engrave_mirror.py"],
    "bench_ks": _MACHINERY + ["src/f_ks/codebox_*.gen"],
    "bench_singularities": _MACHINERY + ["src/f_singularities/codebox_*.gen", "tests/modules/singularities/singularities_mirror.py"],
    "bench_singularities_cost": _MACHINERY + ["src/f_singularities/codebox_*.gen"],
    "bench_singularities_count": _MACHINERY + ["src/f_singularities/codebox_*.gen", "tests/modules/singularities/singularities_count_mirror.py", "tests/modules/singularities/singularities_mirror.py"],
    "bench_singularities_count_cost": _MACHINERY + ["src/f_singularities/codebox_*.gen"],
    "bench_singularities_count_cost_amp": _MACHINERY + ["src/f_singularities/codebox_*.gen"],
    "bench_particles_spike": _MACHINERY + ["tests/records/codebox_particles_spike.gen", "tests/records/particles_mirror.py"],
    "bench_rd_stepper_spike": _MACHINERY + ["tests/records/codebox_rd_stepper.gen", "ideas/f_rd_stepper_spike.py"],
    "bench_particles_composite": _MACHINERY + ["src/f_particles/codebox_composite.gen"],
    "bench_timemap": _MODULE_BENCH + ["package/patchers/f_timemap.maxpat", "package/code/f_timemap_read.jxs", "package/javascript/f_timemap_ring.js", "src/f_timemap/codebox_*.gen"],
    "bench_timemap_cost": _MODULE_BENCH + ["package/patchers/f_timemap.maxpat", "package/code/f_timemap_read.jxs", "package/javascript/f_timemap_ring.js", "src/f_timemap/codebox_*.gen"] + ["tests/modules/timemap/bench_timemap.py"],
    "bench_particles_module": _MODULE_BENCH + ["package/patchers/f_particles.maxpat", "src/f_particles/codebox_*.gen", "package/code/f_particles_points.jxs", "package/media/f_particles_seed512.jxf"],
    "bench_particles_update": _MACHINERY + ["src/f_particles/codebox_update.gen", "tests/modules/particles/particles_mirror.py", "build/generate_particle_seed.py"],
    "bench_particles_scatter": _MACHINERY + ["package/code/f_particles_points.jxs", "tests/records/particles_scene.py", "tests/records/particles_splat_mirror.py", "tests/modules/caustic/caustic_runner.py"],
    "bench_cgl": _MACHINERY + ["src/f_cgl/codebox_*.gen"],
    "bench_gs": _MACHINERY + ["src/f_gs/codebox_*.gen"],
    "bench_gs_cost": _MACHINERY + ["src/f_gs/codebox_*.gen"],
    "bench_pendulum_field": _MACHINERY + ["src/f_pendulum_field/codebox_*.gen"],
    "bench_pendulum_field_cost": _MACHINERY + ["src/f_pendulum_field/codebox_*.gen"],
    "bench_pendulum_field_module": _MODULE_BENCH + ["package/patchers/f_pendulum_field.maxpat", "src/f_pendulum_field/codebox_*.gen"],
    "bench_pendulum_field_module_cost": _MACHINERY + _MODULE_BENCH + ["package/patchers/f_pendulum_field.maxpat"],
    "bench_gs_module": _MODULE_BENCH + ["package/patchers/f_gs.maxpat", "src/f_gs/codebox_*.gen"],
    "bench_cgl_cost": _MACHINERY + ["src/f_cgl/codebox_*.gen"],
    "bench_vf_advect": _MACHINERY + ["src/f_vf_advect/codebox_advect.gen"],
    "bench_vf_vorticity": _MACHINERY + ["src/f_vf_vorticity/definition.py"],
    "bench_vf_warp": _MACHINERY + ["src/f_vf_warp/definition.py", "tests/modules/vf_warp/vf_warp_mirror.py"],
    "bench_vf_prism": _MACHINERY + ["src/f_vf_prism/codebox_v17.gen"],
    "bench_vf_potential": _MACHINERY + ["src/f_vf_potential/codebox_potential.gen"],
    "bench_chladni": _MACHINERY + ["src/f_chladni/definition.py"],
    "bench_vf_ch": _MACHINERY + ["src/f_vf_ch/codebox_*.gen"],
    "bench_vf_ch_module": _MODULE_BENCH + ["package/patchers/f_vf_ch.maxpat", "src/f_vf_ch/codebox_*.gen"],
    "bench_ks_module": _MODULE_BENCH + ["package/patchers/f_ks.maxpat", "src/f_ks/codebox_*.gen"],
    "bench_cgl_module": _MODULE_BENCH + ["package/patchers/f_cgl.maxpat", "src/f_cgl/codebox_*.gen"],
    "bench_wave_field": _MACHINERY + ["src/f_wave_field/codebox_*.gen"],
    "bench_wave_field_module": _MODULE_BENCH + ["package/patchers/f_wave_field.maxpat", "src/f_wave_field/codebox_*.gen"],
    "bench_separate": _MACHINERY + ["src/f_separate/codebox_*.gen"],
    "bench_separate_module": _MODULE_BENCH + ["package/patchers/f_separate.maxpat", "src/f_separate/codebox_*.gen"],
    "bench_halftone": _MACHINERY + ["src/f_halftone/codebox_*.gen"],
    "bench_halftone_module": _MODULE_BENCH + ["package/patchers/f_halftone.maxpat", "src/f_halftone/codebox_*.gen"],
    "bench_vf_stamp": _MACHINERY + ["src/f_vf_stamp/codebox_*.gen"],
    "bench_vf_stamp_module": _MODULE_BENCH + ["package/patchers/f_vf_stamp.maxpat", "src/f_vf_stamp/codebox_*.gen"],
    "bench_blend": _MACHINERY + ["src/f_blend/codebox_*.gen", "tests/modules/blend/blend_mirror.py"],
    "bench_convolve": _MACHINERY + ["src/f_convolve/codebox_*.gen", "src/f_convolve/gen_dft.py", "tests/modules/convolve/convolve_mirror.py"],
    "bench_phasemag": _MACHINERY + ["src/f_phasemag/codebox_*.gen", "src/f_phasemag/gen_dft.py", "tests/modules/phasemag/phasemag_mirror.py", "tests/modules/convolve/convolve_mirror.py"],
    "bench_blend_module_cost": _MACHINERY + _MODULE_BENCH + ["package/patchers/f_blend.maxpat"],
    "bench_convolve_module_cost": _MACHINERY + _MODULE_BENCH + ["package/patchers/f_convolve.maxpat"],
    "bench_phasemag_module_cost": _MACHINERY + _MODULE_BENCH + ["package/patchers/f_phasemag.maxpat"],
    "bench_blur": _MACHINERY + ["src/f_blur/codebox_*.gen"],
    "bench_blur_module": _MODULE_BENCH + ["package/patchers/f_blur.maxpat", "package/javascript/f_blur.js", "src/f_blur/codebox_*.gen", "tests/modules/blur/blur_mirror.py"],
    "bench_blur_chain_cost": _MACHINERY + _MODULE_BENCH + ["src/f_blur/codebox_*.gen"],
    "bench_crossover": _MACHINERY + ["src/f_crossover/codebox_*.gen", "src/f_crossover/stages.py"],
    "bench_crossover_module_cost": _MACHINERY + _MODULE_BENCH + ["package/patchers/f_crossover.maxpat"],
    "bench_crossover_cost": _MACHINERY + ["src/f_crossover/codebox_*.gen", "src/f_crossover/stages.py"],
    "bench_dynamics": _MACHINERY + ["src/f_dynamics/codebox_*.gen"],
    "bench_dynamics_cost": _MACHINERY + ["src/f_dynamics/codebox_*.gen"],
    "bench_vf_resonate": _MACHINERY + ["src/f_vf_resonate/codebox_*.gen"],
    "bench_vf_resonate_cost": _MACHINERY + ["src/f_vf_resonate/codebox_*.gen"],
    "bench_bitfield": _MACHINERY + ["src/f_bitfield/codebox_*.gen", "package/javascript/f_bitfield_*",
                                    "tests/modules/bitfield/formula.js"],
    "bench_substitution": _MACHINERY + ["src/f_substitution/codebox_*.gen"],
    "bench_wavetable": _MACHINERY + ["src/f_wavetable/codebox_*.gen"],
    "bench_wavetable_cost": _MACHINERY + ["src/f_wavetable/codebox_*.gen"],
    "bench_firefly_module": _MODULE_BENCH + ["package/patchers/f_firefly.maxpat", "package/javascript/f_firefly*.js"],
    "bench_lfo_module": _MODULE_BENCH + ["package/patchers/f_lfo.maxpat"],
    "bench_pendulum_lfo_module": _MODULE_BENCH + ["package/patchers/f_pendulum_lfo.maxpat", "package/javascript/f_pendulum_lfo.js"],
    "bench_quasi": _MACHINERY + ["src/f_quasi/codebox_*.gen"],
    "bench_rain": _MACHINERY + ["src/f_rain/codebox_*.gen", "tests/modules/rain/rain_mirror.py", "tests/modules/rain/test_rain.py", "tests/modules/rain/run_script.js", "package/javascript/f_rain.js"],
    "bench_rain_module": _MODULE_BENCH + ["package/patchers/f_rain.maxpat", "package/javascript/f_rain.js", "tests/modules/rain/*.py", "tests/modules/rain/run_script.js"],
    "bench_jam": _MACHINERY + ["src/f_jam/codebox_*.gen", "tests/modules/jam/jam_mirror.py", "tests/modules/jam/run_script.js", "package/javascript/f_jam.js"],
    "bench_crack": _MACHINERY + ["src/f_crack/codebox_*.gen", "tests/modules/crack/crack_mirror.py", "tests/modules/crack/run_script.js", "package/javascript/f_crack.js", "package/javascript/f_lines.js"],
    "bench_crack_module": _MODULE_BENCH + ["package/patchers/f_crack.maxpat", "package/javascript/f_crack.js", "package/javascript/f_lines.js", "tests/modules/crack/*.py"],
    "bench_branch": _MACHINERY + ["src/f_branch/codebox_*.gen", "tests/modules/branch/branch_mirror.py", "tests/modules/crack/crack_mirror.py", "tests/modules/branch/run_script.js", "package/javascript/f_branch.js", "package/javascript/f_lines.js"],
    "bench_tracer": _MACHINERY + ["src/f_tf_tracer/codebox_*.gen", "tests/modules/tf_tracer/tracer_mirror.py", "tests/modules/tf_tracer/bench_tracer.py"],
    "bench_tracer_module": _MODULE_BENCH + ["package/patchers/f_tf_tracer.maxpat", "package/javascript/f_tf_tracer.js", "tests/modules/tf_tracer/bench_tracer_module.py"],
    "bench_meander": _MACHINERY + ["src/f_meander/codebox_*.gen", "tests/modules/meander/*.py", "tests/modules/meander/run_script.js", "tests/modules/crack/crack_mirror.py", "package/javascript/f_meander.js", "package/javascript/f_lines.js"],
    "bench_branch_module_cost": _MODULE_BENCH + ["package/patchers/f_branch.maxpat", "package/javascript/f_branch.js", "package/javascript/f_lines.js", "tests/modules/branch/bench_branch_module.py"],
    "bench_branch_module": _MODULE_BENCH + ["package/patchers/f_branch.maxpat", "package/javascript/f_branch.js", "package/javascript/f_lines.js", "tests/modules/branch/*.py", "tests/modules/branch/run_script.js", "tests/modules/crack/crack_mirror.py"],
    "bench_meander_module": _MODULE_BENCH + ["package/patchers/f_meander.maxpat", "package/javascript/f_meander.js", "package/javascript/f_lines.js", "tests/modules/meander/bench_meander_module.py"],
    "bench_slip": _MACHINERY + ["src/f_slip/codebox_*.gen", "tests/modules/slip/slip_mirror.py"],
    "bench_slip_module": _MODULE_BENCH + ["package/patchers/f_slip.maxpat", "package/javascript/f_slip.js", "tests/modules/slip/*.py", "tests/modules/slip/run_script.js"],
    "bench_jam_module": _MODULE_BENCH + ["package/patchers/f_jam.maxpat"],
    "bench_vf_seeds": _MACHINERY + ["src/f_vf_seeds/codebox_seeds_merge.gen", "tests/modules/vf_seeds/vf_seeds_mirror.py"],
    "bench_vf_seeds_module": _MODULE_BENCH + ["package/patchers/f_vf_seeds.maxpat"],
    "bench_sirds_module": _MODULE_BENCH + ["package/patchers/f_sirds.maxpat"],
    "bench_sirds_module_cost": _MODULE_BENCH + ["package/patchers/f_sirds.maxpat"],
    "bench_rt": _MACHINERY + ["src/f_rt/codebox_*.gen", "tests/modules/rt/rt_mirror.py", "tests/modules/fluid/fluid_mirror.py"],
    "bench_talbot": _MACHINERY + ["src/f_talbot/codebox_*.gen", "tests/modules/talbot/talbot_mirror.py"],
    "bench_nematic_module": _MODULE_BENCH + ["package/patchers/f_nematic.maxpat", "src/f_nematic/codebox_*.gen"],
    "bench_nematic_cost": _MACHINERY + ["src/f_nematic/codebox_*.gen"],
    "bench_nematic": _MACHINERY + ["src/f_nematic/codebox_*.gen", "tests/modules/nematic/nematic_mirror.py"],
    "bench_poincare": _MACHINERY + ["src/f_poincare/codebox_*.gen"],
    "bench_poincare_module": _MODULE_BENCH + ["package/patchers/f_poincare.maxpat", "src/f_poincare/codebox_*.gen"],
    "bench_cmap": _MACHINERY + ["src/f_cmap/codebox_*.gen"],
    "bench_attractor": _MACHINERY + ["src/f_attractor/codebox_*.gen", "tests/modules/attractor/attractor_mirror.py"],
    "bench_attractor_module": _MODULE_BENCH + ["package/patchers/f_attractor.maxpat", "package/javascript/f_attractor.js", "package/javascript/f_attractor_tables.json", "src/f_attractor/codebox_*.gen"],
    "bench_wc": _MACHINERY + ["src/f_wc/codebox_*.gen"],
    "bench_wc_look": _MODULE_BENCH + ["package/patchers/f_wc.maxpat", "src/f_wc/codebox_*.gen"],
    "bench_vf_lbm": _MACHINERY + ["src/f_vf_lbm/codebox_*.gen"],
    "bench_vf_erode_cost": _MACHINERY + ["src/f_vf_erode/codebox_*.gen"],
    "bench_boundmode_probes": _MACHINERY,
    "bench_defects_spike": _MACHINERY,
    "bench_vf_erode": _MACHINERY + ["src/f_vf_erode/codebox_*.gen", "tests/modules/vf_erode/vf_erode_mirror.py"],
    "bench_vf_erode_module": _MODULE_BENCH + ["package/patchers/f_vf_erode.maxpat", "src/f_vf_erode/codebox_*.gen"],
    "bench_vf_lbm_module": _MODULE_BENCH + ["package/patchers/f_vf_lbm.maxpat", "src/f_vf_lbm/codebox_*.gen"],
    "bench_mirror_findings_probes": _MACHINERY + ["src/f_stereo/codebox_v1.gen", "src/f_luma_processor/codebox_luma_processor.gen", "src/f_chladni/definition.py"],
    "bench_modules": _MODULE_BENCH,            # plus one patcher per module, see PER_MODULE
    "bench_two_copies": _MODULE_BENCH + ["package/patchers/f_vf_vortex.maxpat", "package/patchers/f_weave.maxpat"],
    "bench_fluid_module": _MODULE_BENCH + ["package/patchers/f_vf_fluid.maxpat"] + _FLUID_CODEBOXES,
    "bench_caustic_codebox": _MACHINERY + _CAUSTIC,
    "bench_caustic_sheets": _MODULE_BENCH + _CAUSTIC + ["tests/bench/caustic_sheets_standalone.maxpat"],
    "bench_tf_tensormap": _MACHINERY + ["src/f_tf_tensormap/codebox_*.gen"],
    "bench_vf_repulse_cost": _MACHINERY + ["src/f_vf_repulse/definition.py"],
    "bench_vf_encode_limit": _MACHINERY + ["src/f_vf_repulse/definition.py", "src/f_vf_vortex_multi/definition.py", "src/f_vf_fieldmap/definition.py", "src/f_vf_lk/codebox_*.gen"],
    "bench_tf_axisflow": _MACHINERY + ["src/f_tf_axisflow/codebox_*.gen"],
    "bench_tf_smooth": _MACHINERY + ["src/f_tf_smooth/codebox_*.gen"],
    "bench_tf_glyph": _MACHINERY + ["src/f_tf_glyph/codebox_*.gen"],
    "bench_tf_sharpen": _MACHINERY + ["src/f_tf_sharpen/codebox_sharpen.gen"],
    "bench_tf_aniso_blur": _MACHINERY + ["src/f_tf_aniso_blur/codebox_aniso.gen"],
    "bench_tf_hatch": _MACHINERY + ["src/f_tf_hatch/codebox_*.gen"],
    "bench_tf_hatch_lines": _MACHINERY + ["src/f_tf_hatch/codebox_*.gen"],
    "bench_tf_strain": _MACHINERY + ["src/f_tf_strain/codebox_*.gen"],
    "bench_tf_author": _MACHINERY + ["src/f_tf_author/codebox_*.gen"],
    "bench_tf_blend": _MACHINERY + ["src/f_tf_blend/codebox_*.gen"],
    "bench_stipple": _MACHINERY + ["src/f_stipple/codebox_*.gen", "tests/modules/stipple/codebox_before_follow.gen"],
}
PER_MODULE = {"bench_modules"}                 # also tracked per patcher in package/patchers/


class MissingInputs(Exception):
    pass


# ----------------------------------------------------------------- hashing

def _sha(path):
    return hashlib.sha256(Path(path).read_bytes()).digest()


def _local_modules(root):
    names = {}
    for p in sorted((root / "tests").rglob("*.py")):
        if not (set(p.relative_to(root / "tests").parts) & _SKIP_DIRS):
            names.setdefault(p.stem, p)
    for p in (root / "build").glob("*.py"):
        names.setdefault(p.stem, p)
    return names


_SKIP_DIRS = {"jobs", "logs", ".state", "__pycache__", "templates"}
GROUPS = ("regression", "record", "perf")


def bench_paths(root=ROOT):
    """Every tests/**/bench_*.py (stems are unique repo-wide), sorted by path."""
    return sorted(p for p in (root / "tests").rglob("bench_*.py")
                  if not (set(p.relative_to(root / "tests").parts) & _SKIP_DIRS))


def bench_meta(path):
    """(GROUP, ORDER) declared at module level in a bench file; (None, 100) when undeclared."""
    text = Path(path).read_text()
    g = re.search(r'^GROUP\s*=\s*"(\w+)"', text, re.M)
    o = re.search(r"^ORDER\s*=\s*(\d+)", text, re.M)
    return (g.group(1) if g else None, int(o.group(1)) if o else 100)


def select(group=None, root=ROOT):
    """Repo-relative paths of the bench files in a GROUP (None = all), in (ORDER, path) order."""
    rows = []
    for p in bench_paths(root):
        g, o = bench_meta(p)
        if group is None or g == group:
            rows.append((o, str(p.relative_to(root)), ))
    return [r for _, r in sorted(rows)]


def python_deps(stem, root=ROOT):
    """Transitive local imports of tests/<stem>.py (tests/ and build/), as paths."""
    local = _local_modules(root)
    if stem not in local:
        raise MissingInputs(f"no tests/**/{stem}.py")
    seen, todo = {}, [stem]
    while todo:
        cur = todo.pop()
        if cur in seen or cur not in local:
            continue
        seen[cur] = local[cur]
        for node in ast.walk(ast.parse(local[cur].read_text())):
            if isinstance(node, ast.Import):
                todo += [a.name.split(".")[0] for a in node.names]
            elif isinstance(node, ast.ImportFrom) and node.module:
                todo.append(node.module.split(".")[0])
    return sorted(seen.values())


def input_files(stem, root=ROOT, data=DATA):
    files = set(python_deps(stem, root))
    for pattern in data[stem]:
        hits = [p for p in root.glob(pattern) if p.is_file()]
        if not hits:
            raise MissingInputs(f"{stem}: input glob {pattern!r} matches nothing (renamed or moved?)")
        files.update(hits)
    return sorted(files)


def input_hash(stem, root=ROOT, data=DATA):
    h = hashlib.sha256()
    for p in input_files(stem, root, data):
        h.update(p.relative_to(root).as_posix().encode() + b"\0" + _sha(p))
    return h.hexdigest()


def definition_archetype(root, name):
    """The archetype tests/lib/modulebench.py reads from src/<name>/definition.py (None if there is
    none). The module bench's checks depend on it, but it lives in a definition, not the patcher,
    so it has to be part of the module's hash or changing it would never trigger a rerun."""
    d = Path(root) / "src" / name / "definition.py"
    if d.exists():
        m = re.search(r'"archetype"\s*:\s*"(\w+)"', d.read_text())
        if m:
            return m.group(1)
    return None


def module_hashes(root=ROOT):
    out = {}
    for p in sorted((root / "package" / "patchers").glob("f_*.maxpat")):
        h = hashlib.sha256(p.read_bytes())
        arch = definition_archetype(root, p.stem)
        if arch:                         # no definition, or none read: the plain patcher hash
            h.update(f"\0archetype={arch}".encode())
        out[p.stem] = h.hexdigest()
    return out


def detect_env():
    """'Max 9.2.0; Vsynth 1.7.0' ('unknown' for whatever cannot be read)."""
    def sh(*cmd):
        try:
            return subprocess.run(cmd, capture_output=True, text=True, timeout=10).stdout.strip()
        except Exception:
            return ""
    max_app = os.environ.get("MAX_APP", "/Applications/Max.app")
    max_v = sh("defaults", "read", max_app + "/Contents/Info", "CFBundleShortVersionString")
    vs = "unknown"
    try:
        vs = json.load(open(os.path.expanduser(
            "~/Documents/Max 9/Packages/Vsynth/package-info.json"))).get("version", "unknown")
    except Exception:
        pass
    return f"Max {max_v.split(' ')[0] or 'unknown'}; Vsynth {vs}"


def snapshot(stem, root=ROOT, data=DATA, env=None):
    snap = {"inputs": input_hash(stem, root, data), "env": env or detect_env()}
    if stem in PER_MODULE:
        snap["modules"] = module_hashes(root)
    return snap


# ----------------------------------------------------------------- record

def load_record(path=None):
    try:
        rec = json.loads(Path(path or RECORD).read_text())
        return rec["files"] if isinstance(rec.get("files"), dict) else {}
    except Exception:
        return {}                                   # missing or corrupt: nothing is known green


def save_record(files, path=None):
    path = Path(path or RECORD)
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(".tmp")
    tmp.write_text(json.dumps({"files": files}, indent=1, sort_keys=True) + "\n")
    tmp.replace(path)


def decide(stem, rec, snap, slow):
    """-> ('run', modules_or_None, reason) | ('skip', None, reason). Pure."""
    if rec is None:
        return "run", None, "no green run on record"
    if rec.get("env") != snap["env"]:
        return "run", None, f"environment changed ({rec.get('env')} -> {snap['env']})"
    if rec.get("inputs") != snap["inputs"]:
        return "run", None, "its inputs changed"
    if slow and not rec.get("slow"):
        return "run", None, "last green run skipped the slow tests"
    if "modules" in snap:
        known = rec.get("modules")
        if known is None:
            return "run", None, "no per-module record"
        todo = sorted(m for m, h in snap["modules"].items() if known.get(m) != h)
        if todo:
            return "run", todo, f"{len(todo)} module patcher(s) changed or new: {', '.join(todo)}"
    return "skip", None, f"unchanged since green on {rec.get('env')} ({rec.get('when', '?')})"


def record_green(files, stem, snap, slow, modules_run=None, when=None):
    """Return the updated record dict after `stem` passed."""
    files = dict(files)
    old = files.get(stem) or {}
    entry = {"inputs": snap["inputs"], "env": snap["env"], "slow": bool(slow),
             "when": when or time.strftime("%Y-%m-%d %H:%M")}
    if "modules" in snap:
        fresh = (old.get("inputs") == snap["inputs"] and old.get("env") == snap["env"]
                 and old.get("modules") is not None)
        if modules_run is not None and fresh:       # partial run: keep the other modules' entries
            kept = {m: h for m, h in old["modules"].items() if m in snap["modules"]}
            kept.update({m: snap["modules"][m] for m in modules_run if m in snap["modules"]})
            entry["modules"] = kept
        elif modules_run is not None:               # base changed since: only what ran is known green
            entry["modules"] = {m: snap["modules"][m] for m in modules_run if m in snap["modules"]}
        else:
            entry["modules"] = dict(snap["modules"])
    files[stem] = entry
    return files


# ----------------------------------------------------------------- cli

def _stem(arg):
    return Path(arg).stem


def cmd_plan(args):
    slow = "--slow" in args
    names = [a for a in args if not a.startswith("--")]
    files = load_record()
    env = detect_env()
    out = []
    for arg in names:
        stem = _stem(arg)
        if stem not in DATA:
            print(f"run  {arg}: no dependency entry in tests/lib/benchdeps.py", file=sys.stderr)
            out.append((arg, None))
            continue
        action, mods, why = decide(stem, files.get(stem), snapshot(stem, env=env), slow)
        print(f"{action:4s} {arg}: {why}", file=sys.stderr)
        if action == "run":
            out.append((arg, mods))
    for arg, mods in out:
        print(f"{arg}\t{','.join(mods) if mods else '-'}")
    return 0


def cmd_snapshot(args):
    stem = _stem(args[0])
    if stem not in DATA:
        return 0                                     # nothing to snapshot; record() will no-op
    json.dump(snapshot(stem), sys.stdout)
    return 0


def _opt(args, name):
    return args[args.index(name) + 1] if name in args else None


def cmd_record(args):
    stem = _stem(args[0])
    snap_path = _opt(args, "--snapshot")
    if stem not in DATA or not snap_path or not Path(snap_path).read_text().strip():
        return 0
    snap = json.loads(Path(snap_path).read_text())
    mods = _opt(args, "--modules")
    mods = [m for m in mods.split(",") if m and m != "-"] if mods else None
    save_record(record_green(load_record(), stem, snap, "--slow" in args, mods))
    return 0


def cmd_forget(args):
    files = load_record()
    if files.pop(_stem(args[0]), None) is not None:
        save_record(files)
    return 0


def cmd_list(args):
    group = args[args.index("--group") + 1] if "--group" in args else None
    if group is not None and group not in GROUPS:
        print(f"benchdeps: unknown group {group!r} (one of {', '.join(GROUPS)})", file=sys.stderr)
        return 2
    print("\n".join(select(group)))
    return 0


def dirty_modules(root=ROOT):
    """Modules with uncommitted changes: a shipped patcher (package/patchers/<name>.maxpat) or anything under
    src/<name>/, per `git status` (untracked files included). The contract bench's default scope."""
    import subprocess
    out = subprocess.run(["git", "status", "--porcelain", "-uall"], cwd=root, capture_output=True, text=True).stdout
    names = set()
    for line in out.splitlines():
        path = line[3:].split(" -> ")[-1].strip().strip('"')
        parts = path.split("/")
        if len(parts) == 3 and parts[:2] == ["package", "patchers"] and parts[2].endswith(".maxpat"):
            names.add(parts[2][:-len(".maxpat")])
        elif len(parts) >= 3 and parts[0] == "src":
            names.add(parts[1])
    return sorted(n for n in names if (Path(root) / "package" / "patchers" / f"{n}.maxpat").exists())


def cmd_dirty_modules(args):
    print(",".join(dirty_modules()))
    return 0


def main(argv):
    cmds = {"dirty-modules": cmd_dirty_modules, "list": cmd_list, "plan": cmd_plan, "snapshot": cmd_snapshot, "record": cmd_record, "forget": cmd_forget}
    if not argv or argv[0] not in cmds:
        print(__doc__)
        return 2
    try:
        return cmds[argv[0]](argv[1:])
    except MissingInputs as e:
        print(f"benchdeps: {e}", file=sys.stderr)
        return 3


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
