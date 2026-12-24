"""
test_jam.py -- f_jam offline (tasks T002 to T005): the shipped script (package/javascript/f_jam.js, run in Node) and the NumPy
mirror of its picture chain.  Nothing here runs Max or the physics.

Run:  tests/run.sh -q tests/modules/jam/test_jam.py
"""
import functools
import json
import shutil
import subprocess
import sys
from pathlib import Path

import numpy as np

from harness import check, note, run, skip  # noqa: E402

import jam_mirror as m
from gpu_sim import F32, grid

SCRIPT = Path(__file__).with_name("run_script.js")
H, W = 270, 480


def bad(cond):
    return 0.0 if cond else 1.0


def node(mode, **q):
    if not shutil.which("node"):
        skip("node not installed")
    r = subprocess.run(["node", str(SCRIPT), mode, json.dumps(q)], capture_output=True, text=True)
    if r.returncode:
        raise AssertionError(r.stderr[-800:])
    return json.loads(r.stdout)


@functools.lru_cache(None)
def layout(n, fill=0.4, mix=1.4, aspect=16 / 9, seed=1):
    d = node("layout", n=n, fill=fill, mix=mix, aspect=aspect, seed=seed)
    for k, c in (("P", 3), ("R", 1), ("DP", 3), ("DS", 3), ("DC", 4)):
        d[k] = np.array(d[k]).reshape(n, c)
    d["R"] = d["R"][:, 0]
    return d


# ---- the script -------------------------------------------------------------------------------------------------

def test_layouts_do_not_overlap_and_stay_in_frame():
    worst_gap, worst_out, uncapped, cases = 0.0, 0.0, [], 0
    for n in (1, 2, 7, 200, 1000, 3000):
        for fill, mix in ((0.05, 1.0), (0.4, 1.4), (0.6, 3.0)):
            for asp in (16 / 9, 1.0, 9 / 16):
                d = layout(n, fill, mix, asp)
                p, r = d["P"], d["R"]
                gap = np.hypot(p[:, None, 0] - p[None, :, 0], p[:, None, 1] - p[None, :, 1]) - (r[:, None] + r[None, :])
                np.fill_diagonal(gap, 1)
                worst_gap = max(worst_gap, -gap.min())
                worst_out = max(worst_out, (np.abs(p[:, 0]) + r - 10 * asp).max(), (np.abs(p[:, 1]) + r - 10).max())
                cases += 1
                if not d["capped"] and n % 2 == 0:
                    uncapped.append(abs(np.pi * (r ** 2).sum() / (400 * asp) - fill))
    note("layouts tried", cases)
    check("deepest overlap, physics units", worst_gap, 1e-5)
    check("farthest outside the frame", worst_out, 1e-5)
    check("covered share against Fill, where not capped", max(uncapped), 1e-4)
    check("the defaults are not capped (0 = yes)", layout(1000)["capped"], 0)


def test_walls_touch_the_frame():
    for asp in (16 / 9, 9 / 16):
        floor, ceil, left, right = layout(1, aspect=asp)["walls"]
        err = max(abs(floor[1] + floor[3] + 10), abs(ceil[1] - ceil[3] - 10), abs(left[0] + left[2] + 10 * asp), abs(right[0] - right[2] - 10 * asp))
        check(f"inner faces on the frame edge, aspect {asp:.2f}", err, 1e-6)
        check("corners closed (0 = yes)", bad(floor[2] > 10 * asp + 5 and left[3] > 15), 0)


def test_forces_follow_the_field():
    asp = 16 / 9
    d = node("drive", field="sink", aspect=asp, n=2000)
    p, f = np.array(d["P"]).reshape(-1, 3), np.array(d["F"]).reshape(-1, 3)
    u, v = (p[:, 0] / (10 * asp) + 1) / 2, (1 - p[:, 1] / 10) / 2
    # the lookup holds the edge texel's value past the last texel center
    uu, vv = np.clip(u, 0.5 / 128, 1 - 0.5 / 128), np.clip(v, 0.5 / 72, 1 - 0.5 / 72)
    want = np.stack([30 * asp * (0.75 - uu), -30 * (0.25 - vv), 0 * u], 1)      # sink right of center and near the top
    check("force against the exact field", np.abs(f - want).max(), 2e-5)
    up = p[:, 1] < 4.5
    check("discs below the sink pushed away from it", (f[up, 1] <= 0).sum(), 0)
    note("ms per frame, 2,000 discs, Node", round(d["ms"], 3))


def test_black_field_gives_no_push():
    for alpha in (0, 1):
        d = node("drive", field="black", aspect=16 / 9, n=500, alpha=alpha)
        check(f"force with nothing connected, alpha {alpha}", np.abs(d["F"]).max(), 0)


def test_message_flow():
    d = node("drive", field="sink", aspect=16 / 9, n=500)
    check("messages sent before the frame size is known", d["before_dim"], 0)
    check("walls", abs(d["walls"] - 4), 0)
    check("scale goes out before position (0 = yes)", bad(d["order"].index(1) < d["order"].index(0)), 0)
    check("a size change of the same shape restarts", d["same_shape"], 0)
    check("sizes sent once more after a restart, off 1", abs(d["sizes_again"] - 1), 0)
    check("force sent before any field arrives", d["no_field_force"], 0)
    check("drawing matrices sent (0 = yes)", bad(d["color"]), 0)
    check("Count set to the same value restarts", d["same_count"], 0)
    check("positions from before a Count change are used", d["late_frame"], 0)
    check("old matrices freed (0 = yes)", bad(d["freed"] == 6), 0)
    g = d["gravity"][2:]
    check("gravity turn after a long pause, degrees", np.degrees(np.arctan2(g[0], -g[1])), 2.001)


# ---- the center map ---------------------------------------------------------------------------------------------

def clumped(n):
    """The layout squeezed toward one corner: a pack with a large empty region."""
    c = layout(n, fill=0.4)["DC"].copy()
    c[:, :3] *= 0.45
    return c


def brute(discs, h, w):
    nx, ny, _, _ = grid(h, w)
    best, who = np.full((h, w), 1e9), np.zeros((h, w), int)
    for i, (cx, cy, r, _) in enumerate(discs):
        d = np.hypot((nx - cx) * w / h, ny - cy) - r
        t = d < best
        best, who = np.where(t, d, best), np.where(t, i, who)
    return best, who


def test_center_map_against_brute_force():
    """Limits set before the first run: at most 0.1 percent of pixels off by over half a pixel, none by over 2."""
    nx, ny, _, _ = grid(H, W)
    for name, discs in (("1 disc", layout(1)["DC"]), ("200 spread", layout(200)["DC"]), ("1000 spread", layout(1000)["DC"]), ("1000 clumped", clumped(1000))):
        discs = np.asarray(discs, F32)
        best, _ = brute(discs, H, W)
        got = m.edge_dist(m.solve(m.capture(discs, H, W)), nx, ny, W / H)
        over = (got - best) * H
        check(f"{name}: pixels off by over half a pixel, share", (over > 0.5).mean(), 1e-3)
        check(f"{name}: worst, pixels", over.max(), 2.0)


def test_inside_a_disc_is_that_disc():
    discs = np.asarray(layout(1000)["DC"], F32)
    best, who = brute(discs, H, W)
    _, cmap = m.comp(m.solve(m.capture(discs, H, W)))
    t = best < 0
    check("center error inside discs", np.abs(cmap[t][:, :2] - discs[who[t]][:, :2]).max(), 0)
    check("radius error inside discs", np.abs(cmap[t][:, 2] - discs[who[t]][:, 2]).max(), 0)
    check("A is 1", np.abs(cmap[..., 3] - 1).max(), 0)


def test_flood_handles_no_discs():
    s = m.solve(np.zeros((90, 160, 4), F32))
    pic, cmap = m.comp(s)
    check("discs in an empty frame", pic[..., :3].max(), 0)
    check("finite", bad(np.isfinite(cmap).all()), 0)


def test_disc_picture():
    for h, w in ((H, W), (W, H)):
        d = np.array([[0.5, 0.5, 0.2, 0.0]], F32)
        s = m.solve(m.capture(d, h, w))
        pic, _ = m.comp(s, shade=0.0)
        area = pic[..., 0].sum() / h ** 2
        check(f"{w} x {h}: area against pi r^2, relative", abs(area / (np.pi * 0.04) - 1), 2e-3)
        ys, xs = np.nonzero(pic[..., 0] > 0.5)
        check("round: width minus height, pixels", abs(np.ptp(xs) - np.ptp(ys)), 1)
    check("Shade 0 is white", abs(pic[h // 2, w // 2, 0] - 1), 1e-6)
    check("Shade 1, shade value 0, is 0.35", abs(m.comp(s, 1.0)[0][h // 2, w // 2, 0] - 0.35), 1e-6)
    pic, cmap = m.comp(s, bypass=1.0)
    check("bypass is black on both", max(pic[..., :3].max(), cmap[..., :3].max()), 0)


# ---- density ----------------------------------------------------------------------------------------------------

def hexpack(r, asp):
    out = []
    for j in range(-1, int(1 / (r * 3 ** 0.5)) + 3):
        for i in range(-1, int(asp / (2 * r)) + 3):
            out.append([(2 * r * i + (j % 2) * r) / asp, j * r * 3 ** 0.5, r, 0.5])
    return np.array(out, F32)


def test_density_levels():
    full = m.density(m.solve(m.capture(hexpack(0.0165, W / H), 540, 960)), 0.05)
    note("full pack: lowest, highest", (round(float(full.min()), 3), round(float(full.max()), 3)))
    check("full hexagonal pack against 0.9069", np.abs(full - 0.9069).max(), 0.03)
    check("empty frame", m.density(np.zeros((H, W, 4), F32), 0.05).max(), 0)


def test_density_average_is_the_covered_share():
    for name, discs in (("spread", layout(1000)["DC"]), ("clumped", clumped(1000))):
        discs = np.asarray(discs, F32)
        s = m.solve(m.capture(discs, 540, 960))
        true = np.pi * (discs[:, 2] ** 2).sum() / (960 / 540)
        means = [float(m.density(s, sp).mean()) for sp in (0.03, 0.05, m.SPREAD_MAX)]
        check(f"{name}: average against the discs' area", abs(means[1] - true), 5e-3)
        check(f"{name}: average across the Spread range", max(means) - min(means), 1e-5)


def test_density_shows_the_clump_not_the_discs():
    s = m.solve(m.capture(clumped(1000), 540, 960))
    a = m.density(s, 0.05, 270, 480)
    check("dark far from the clump", a[200:, 300:].max(), 0.01)
    inner = a[30:90, 50:160]
    note("inside the clump: lowest, highest", (round(float(inner.min()), 3), round(float(inner.max()), 3)))
    check("bright in the clump (0 = yes)", bad(inner.min() > 0.25), 0)
    pack = m.density(m.solve(m.capture(hexpack(0.0165, W / H), 540, 960)), 0.03)
    check("ripple from single discs at the lowest Spread", float(np.ptp(pack[20:-20, 20:-20])), 0.03)


def test_blur_reach_covers_every_shape():
    for asp in (16 / 9, 1.0, 9 / 16):
        for axis in (0, 1):
            sig = m.SPREAD_MAX * min(asp, 1) * m.DENS / (asp if axis == 1 else 1)
            check(f"aspect {asp:.2f} axis {axis}: 3 sigma, texels", 3 * sig, m.BLUR_R)


if __name__ == "__main__":
    sys.exit(run(globals()))
