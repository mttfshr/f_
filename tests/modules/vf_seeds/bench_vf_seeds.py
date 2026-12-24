"""
bench_vf_seeds.py -- f_vf_seeds with and without a center map on inlet 4 (.specify/stable/f_jam/tasks.md T016).

    merge    codebox_seeds_merge.gen against the mirror: no map, and a map that covers part of the frame.  Codebox bench.
    search, render   on a square and a 16:9 frame against the mirror, with a field that varies (vector x is a fraction of
             the frame's width). Search runs at Jitter 0: with jitter the sine hash rounds differently on the GPU.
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


def wavy(h, w):
    x, y, _, _ = m.g.grid(h, w)
    f = np.ones((h, w, 4), F32)
    f[..., 0], f[..., 1], f[..., 2] = 0.5 + 0.3 * np.sin(5 * x), 0.5 + 0.3 * np.cos(4 * y), 0.5
    return f


def share_off(a, b, tol):
    return float((np.abs(a - b).max(-1) > tol).mean())


def test_search_matches_mirror_on_both_frame_shapes():
    text = (_paths.REPO / "src" / "f_vf_seeds" / "codebox_seeds_search.gen").read_text()
    kw = dict(density=0.5, jitter=0.0, field_priority=1.0, field_gain=1.0)
    for h, w in ((160, 160), (H, W)):
        field = wavy(h, w)
        for name, s in (("a", m.SALTS_A), ("b", m.SALTS_B)):
            code = text.format(salt1=s[0], salt2=s[1], salt3=s[2], salt4=s[3])
            out, r = bc.run_pass(code, [field], params={**kw, "active_blend": 1.0, "sentinel": 5.0, "width": float(w), "height": float(h)},
                                 all_outputs=True, timeout_ms=30000)
            assert r["status"] == "ok" and out is not None, f"{r['status']} {r['errors']}"
            for i, want in enumerate(m.search_stage(field, s, **kw)):
                # out2 is a priority: the field is read with sample() at jumpy places, which differs by up to 0.009 from the
                # mirror's exact blend (measured 2026-12-24); without the aspect it is off by up to 0.45 at 16:9.
                # out0 / out1 are which cell won: near ties can swap (0.7% of pixels seen), so out2 is the check that counts.
                check(f"search {name} {w}x{h}: out{i}, share of pixels off", share_off(out[i], want, 1e-2 if i == 2 else 2e-3), 0.005 if i == 2 else 0.02)


def test_render_matches_mirror_on_both_frame_shapes():
    code = (_paths.REPO / "src" / "f_vf_seeds" / "codebox_seeds_render.gen").read_text()
    for h, w in ((160, 160), (H, W)):
        flat = np.full((h, w, 4), 0.5, F32)
        coord = m.merge_stage(*m.search_stage(flat, m.SALTS_A), *m.search_stage(flat, m.SALTS_B))[0]
        x, y, _, _ = m.g.grid(h, w)
        shape = np.ones((h, w, 4), F32)
        shape[..., 0], shape[..., 1], shape[..., 2] = x, y, 0.5
        none, field = np.zeros((h, w, 4), F32), wavy(h, w)
        out, r = bc.run_pass(code, [coord, shape, field, none, none], timeout_ms=30000, params={
            "strength": 1.0, "mag_weight": 0.0, "size": 0.2, "stretch": 1.0, "phase": 0.0, "size_mod": 0.0, "stretch_mod": 0.0,
            "src_shape": 1.0, "src_mod": 0.0, "color_mode": 0.0, "src_color_drive": 0.0, "width": float(w), "height": float(h)})
        assert r["status"] == "ok" and out is not None, f"{r['status']} {r['errors']}"
        want = m.render_stage(coord, shape, field, size=0.2, stretch=1.0)
        want = want[0] if isinstance(want, (tuple, list)) else want
        check(f"render {w}x{h}: share of pixels off", share_off(out, want, 0.02), 0.005)


def test_without_a_map_the_search_is_untouched():
    compare("black fallback, flag 0", np.zeros((H, W, 4), F32), 0, None)
    compare("black fallback, flag still 1 (it lags at load)", np.zeros((H, W, 4), F32), 1, None)
    compare("a map on the inlet but flag 0", centers(), 0, None)


def test_with_a_map():
    compare("map", centers(), 1, centers())
    compare("map, bypassed", centers(), 1, centers(), bypass=1)


if __name__ == "__main__":
    sys.exit(run(globals()))
