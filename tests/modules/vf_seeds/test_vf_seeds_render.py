"""Tier-1 checks of the f_vf_seeds search and render mirrors against closed forms.

Run:  tests/run.sh tests/modules/vf_seeds/test_vf_seeds_render.py
"""
import sys
import tempfile
from pathlib import Path

import numpy as np

import codebox_np
import paths

from harness import check, run  # noqa: E402
import vf_seeds_mirror as m  # noqa: E402

N = 64
D = np.log2(8 * 2) / 9  # density for 8 cells across: 2 ** (d * 9 - 1) == 8


def ok(label, cond):
    check(label, 0.0 if cond else 1.0, 0.5)


def _flat(r, g, b):
    t = np.ones((N, N, 4), np.float32)
    t[..., 0], t[..., 1], t[..., 2] = r, g, b
    return t


def _xy():
    c = (np.arange(N, dtype=np.float32) + 0.5) / N
    return np.meshgrid(c, c)


def test_regular_grid_picks_the_own_cell_then_a_neighbor():
    x, y = _xy()
    c1, c2, pri = m.search_stage(_flat(0.5, 0.5, 0.5), m.SALTS_A, density=D, jitter=0.0)
    check("rank 1 x", np.abs(c1[..., 0] - (np.floor(x * 8) + 0.5) / 8).max(), 1e-5)
    check("rank 1 y", np.abs(c1[..., 1] - (np.floor(y * 8) + 0.5) / 8).max(), 1e-5)
    ok("rank 2 is farther", (pri[..., 1] >= pri[..., 0]).all())
    check("offsets", np.abs(c1[..., 2] - (x - c1[..., 0])).max(), 1e-6)


def test_inactive_half_returns_the_sentinel():
    pri = m.search_stage(_flat(0.5, 0.5, 0.5), m.SALTS_B, active_blend=0.0)[2]
    ok("sentinel", (pri[..., :2] == 5.0).all())


def _field(h, w, kind):
    """A vortex with no falloff to speak of, or coarse noise: smooth fields that once broke the marks into rectangles."""
    x, y, _, _ = m.g.grid(h, w)
    f = np.ones((h, w, 4), np.float32)
    if kind == "vortex":
        dx, dy = x - 0.5, y - 0.5
        s = 0.5 * np.exp(-2 * np.sqrt(dx * dx + dy * dy)) / np.maximum(np.sqrt(dx * dx + dy * dy), 1e-4)
        f[..., 0], f[..., 1] = 0.5 - 0.5 * s * dx, 0.5 - 0.5 * s * dy
    else:
        v = np.random.default_rng(1).random((9, 9, 2))
        i, j = (x * 7.999).astype(int), (y * 7.999).astype(int)
        fx, fy = (x * 7.999 - i)[..., None], (y * 7.999 - j)[..., None]
        f[..., :2] = (v[j, i] * (1 - fx) + v[j, i + 1] * fx) * (1 - fy) + (v[j + 1, i] * (1 - fx) + v[j + 1, i + 1] * fx) * fy
    return f


def test_nine_cells_are_enough():
    """The winner of the 3x3 search is the winner of a 7x7 one. Where it is not, the edge of the search window shows as a
    rectangle (before 2026-12-25: 92% of pixels on the vortex at field_priority 0.5)."""
    for h, w in ((180, 180), (180, 320)):
        for kind in ("vortex", "noise"):
            field = _field(h, w, kind)
            for fp in (0.5, 1.0):
                for gain in (1.5, -1.5):
                    near, far = (m.search_stage(field, m.SALTS_A, field_priority=fp, field_gain=gain, reach=r)[0] for r in (1, 3))
                    check(f"{kind} {w}x{h} pri {fp} gain {gain}: share of pixels", (near != far).any(-1).mean(), 0.005)


def test_field_priority_still_moves_the_cells():
    field = _field(180, 320, "noise")
    off, on = (m.search_stage(field, m.SALTS_A, density=0.3, field_priority=fp, field_gain=1.5)[0] for fp in (0.0, 0.5))
    ok("over a tenth of the pixels change seed", (off != on).any(-1).mean() > 0.1)


def test_nearest_seed_is_nearest_on_screen():
    """field_priority 0 on a 2:1 frame: rank 1 is the seed closest in pixels."""
    h, w = 90, 180
    c1, c2, _ = m.search_stage(np.full((h, w, 4), 0.5, np.float32), m.SALTS_A)
    px = lambda c: (c[..., 2] * w) ** 2 + (c[..., 3] * h) ** 2
    ok("rank 1 no farther than rank 2", (px(c1) <= px(c2) * 1.0001).all())


def test_shipped_search_matches_the_mirror():
    text = (paths.REPO / "src" / "f_vf_seeds" / "codebox_seeds_search.gen").read_text()
    kw = dict(density=0.5, jitter=0.5, field_priority=0.5, field_gain=1.5)
    field = _field(90, 160, "noise")
    with tempfile.TemporaryDirectory() as tmp:
        path = Path(tmp) / "search.gen"
        path.write_text(text.format(salt1=m.SALTS_A[0], salt2=m.SALTS_A[1], salt3=m.SALTS_A[2], salt4=m.SALTS_A[3]))
        got = codebox_np.execute(path, [field], width=160.0, height=90.0, **kw)
    for i, want in enumerate(m.search_stage(field, m.SALTS_A, **kw)):
        inner = (slice(18, -18), slice(32, -32))    # away from the border: codebox_np clamps sample(), the GPU wraps
        check(f"out{i}: share of pixels off", (np.abs(got[i] - want).max(-1)[inner] > 1e-2).mean(), 0.001)


def test_marks_are_squares_of_half_width_size():
    x, y = _xy()
    c1 = m.search_stage(_flat(0.5, 0.5, 0.5), m.SALTS_A, density=D, jitter=0.0)[0]
    out = m.render_stage(c1, _flat(1, 1, 1), _flat(1.0, 0.5, 0.5), size=0.03)
    want = (np.abs(c1[..., 2]) <= 0.03) & (np.abs(c1[..., 3]) <= 0.03)
    ok("mask", np.array_equal(out[..., 3] > 0.5, want))
    ok("no shape, nothing", m.render_stage(c1, _flat(1, 1, 1), _flat(1, 0.5, 0.5), src_shape=0.0).max() == 0)


def test_a_mark_points_along_the_vector_on_a_wide_frame():
    """A bar along a vector at 45 degrees on a 2:1 screen: the farthest pixels of the mark lie at 45 degrees in pixels."""
    h, w = 64, 128
    y, x = np.mgrid[0:h, 0:w].astype(np.float32) + 0.5
    x, y = x / w, y / h
    c = np.stack([np.full_like(x, 0.5), np.full_like(x, 0.5), x - 0.5, y - 0.5], -1)
    out = m.render_stage(c, _flat(1, 1, 1), _flat(0.5 + 0.2 / 2, 0.7, 0.5), size=0.1, stretch=2.0)[..., 3] > 0.5
    px, py = ((x - 0.5) * w)[out], ((y - 0.5) * h)[out]
    angle = 0.5 * np.arctan2(2 * (px * py).mean(), (px * px).mean() - (py * py).mean())
    check("mark angle, degrees off 45", abs(np.degrees(angle) - 45), 1.0)


def test_color_drive_replaces_the_shape_color():
    c1 = m.search_stage(_flat(0.5, 0.5, 0.5), m.SALTS_A, density=D, jitter=0.0)[0]
    out = m.render_stage(c1, _flat(1, 1, 1), _flat(1, 0.5, 0.5), drive=_flat(1, 0, 0), color_mode=1.0, size=0.03)
    inside = out[..., 3] > 0.5
    ok("red marks", (out[inside, 0] == 1).all() and (out[inside, 1] == 0).all())


def _two_items():
    """A center map with two items: left half (0.25, 0.5) radius 0.2, right half (0.75, 0.5) radius 0.1; no item in row 0."""
    x, _ = _xy()
    t = _flat(0, 0.5, 0)
    t[..., 0], t[..., 2] = np.where(x < 0.5, 0.25, 0.75), np.where(x < 0.5, 0.2, 0.1)
    t[0, :, 2] = 0
    return t


def _searched():
    a, b = (m.search_stage(_flat(0.5, 0.5, 0.5), s, density=D) for s in (m.SALTS_A, m.SALTS_B))
    return (*a, *b)


def test_center_map_places_marks_at_its_own_radius():
    x, y = _xy()
    c = _two_items()
    o1, o2, o3 = m.merge_stage(*_searched(), centers=c)
    own = m.merge_stage(*_searched())
    ok("row without an item keeps the search", all(np.array_equal(a[0], b[0]) for a, b in zip((o1, o2, o3), own)))
    ok("seed coord is the center", np.array_equal(o3[1:, :, :2], c[1:, :, :2]))
    field = _flat(1.0, 0.5, 0.5)
    r1 = m.render_stage(o1, _flat(1, 1, 1), field)                # default Size 0.2
    r2 = m.render_stage(o2, _flat(1, 1, 1), field, size=0.5, stretch=1.0, mag_weight=1.0, phase=1.0)
    want = (np.abs(x - c[..., 0]) <= c[..., 2]) & (np.abs(y - 0.5) <= c[..., 2])
    ok("marks as wide as the items", np.array_equal(r1[1:, :, 3] > 0.5, want[1:]))
    ok("rank 2 draws nothing at the largest marks", r2[1:].max() == 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
