"""
bench_vf_seeds.py -- f_vf_seeds with and without a center map on inlet 4 (.specify/stable/f_jam/tasks.md T016).

    merge    codebox_seeds_merge.gen against the mirror: no map, and a map that covers part of the frame.  Codebox bench.
The live module with a map is bench_vf_seeds_module.py.

Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh -q tests/modules/vf_seeds/bench_vf_seeds.py
"""
GROUP = "regression"
ORDER = 188

import sys

import numpy as np

import benchclient as bc
import paths as _paths
import vf_seeds_mirror as m
from gpu_sim import F32
from harness import check, run

CODE = (_paths.REPO / "src" / "f_vf_seeds" / "codebox_seeds_merge.gen").read_text()
# The bench feeds six inputs and drops a seventh without a word, so half B's two priorities ride in in3's z, w and the map
# takes in6.  Only those reads differ from the shipped file.
for old, new, n in (("sample(in6,vec(norm.x,norm.y)).x", "sample(in3,vec(norm.x,norm.y)).z", 1),
                    ("sample(in6,vec(norm.x,norm.y)).y", "sample(in3,vec(norm.x,norm.y)).w", 1), ("in7", "in6", 4)):
    assert CODE.count(old) == n, (old, CODE.count(old))
    CODE = CODE.replace(old, new)
H, W = 90, 160


def searched():
    field = np.full((H, W, 4), 0.5, F32)
    return [*m.search_stage(field, m.SALTS_A), *m.search_stage(field, m.SALTS_B)]


def centers():
    """16 items in a grid, radii differing, none in the top quarter."""
    x, y, _, _ = m.g.grid(H, W)
    c = np.ones((H, W, 4), F32)
    c[..., 0], c[..., 1] = (np.floor(x * 4) + 0.5) / 4, (np.floor(y * 4) + 0.5) / 4
    c[..., 2] = np.where(y < 0.25, 0, 0.05 + 0.1 * x)
    return c


def compare(label, map_tex, flag, mirror_map, bypass=0):
    ins = searched()
    pri = ins[2].copy()
    pri[..., 2:] = ins[5][..., :2]
    out, r = bc.run_pass(CODE, [ins[0], ins[1], pri, ins[3], ins[4], map_tex], params={"bypass_gate": bypass, "src_centers": flag}, all_outputs=True, timeout_ms=30000)
    assert r["status"] == "ok" and out is not None, f"{r['status']} {r['errors']}"
    want = m.merge_stage(*ins, bypass=bypass, centers=mirror_map)
    for i, w in enumerate(want):
        check(f"{label}: out{i}, relative to the largest value", np.abs(out[i] - w).max() / max(np.abs(w).max(), 1), 1e-6)


def test_without_a_map_the_search_is_untouched():
    compare("black fallback, flag 0", np.zeros((H, W, 4), F32), 0, None)
    compare("black fallback, flag still 1 (it lags at load)", np.zeros((H, W, 4), F32), 1, None)
    compare("a map on the inlet but flag 0", centers(), 0, None)


def test_with_a_map():
    compare("map", centers(), 1, centers())
    compare("map, bypassed", centers(), 1, centers(), bypass=1)


if __name__ == "__main__":
    sys.exit(run(globals()))
