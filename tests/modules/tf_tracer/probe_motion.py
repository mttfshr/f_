"""T005: can change in the tensor field separate a moving person from a still room and from camera noise (spec D9)?
A record, not a test.

Run, made frames:   uv run --no-project --with numpy --with scipy python3 tests/modules/tf_tracer/probe_motion.py
Run, a recording:   ... probe_motion.py --video scratch/tracer/webcam_room.mkv --empty 0,6 --walk 9,18 --still 20,25
The times are seconds into the recording: nobody in view, walking about, standing still. Made frames need scipy only
for the recording's person mask."""
import argparse
import subprocess
import sys
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE.parent / "tf_tensormap"), str(HERE.parents[1] / "lib")]
import gpu_sim as g  # noqa: E402
import tf_tensormap_mirror as tt  # noqa: E402

W, H, GW, GH, FPS = 1280, 720, 192, 108, 30
STRENGTH, RADIUS, THR = 100.0, 3, 0.5      # f_tf_tensormap defaults; the Drift scratch patch's Threshold
COH = 0.15                                 # drift.js: least directionality that can give birth
HOLD = 0.85 ** 2                           # drift.js holds 0.85 a read at 60 reads a second

# Limits, fixed before the first run (Matt's go on T005, 2026-12-30).
EMPTY_MAX = 0.02      # empty room: mean "has changed" over cells above Threshold
SHARE_MIN = 0.70      # walking: share of the birth weight at Motion 1 that lands on the person
OUTLINE_MIN = 0.50    # walking: share of the person's outline cells marked (changed > 0.5)
STILL_AFTER = 2.0     # seconds standing still before the person's cells must be back to EMPTY_MAX
REACH = 2             # cells: "on the person" includes this margin (smoothing spreads an edge)


# ---- field -------------------------------------------------------------------------------------------------------------
def box(a, r, axis):
    n = 2 * r + 1
    pad = [(0, 0), (0, 0)]
    pad[axis] = (r + 1, r)
    c = np.cumsum(np.pad(a, pad, mode="edge"), axis=axis, dtype=np.float64)
    return ((c.take(range(n, c.shape[axis]), axis) - c.take(range(0, c.shape[axis] - n), axis)) / n).astype(np.float32)


def tensor(lum):
    """(Jxx, Jyy, Jxy) at the render size, strength applied: stages a to c of tf_tensormap_mirror, without its loops."""
    p = np.pad(lum, 1, mode="edge")
    gx = (p[:-2, 2:] + 2 * p[1:-1, 2:] + p[2:, 2:]) - (p[:-2, :-2] + 2 * p[1:-1, :-2] + p[2:, :-2])
    gy = (p[2:, :-2] + 2 * p[2:, 1:-1] + p[2:, 2:]) - (p[:-2, :-2] + 2 * p[:-2, 1:-1] + p[:-2, 2:])
    return [box(box(t, RADIUS, 1), RADIUS, 0) * STRENGTH for t in (gx * gx, gy * gy, gx * gy)]


def taps():
    """Pixel indices of the 4 x 4 nearest taps per cell, as codebox_drift_grid.gen samples them."""
    ys, xs = np.mgrid[0:H, 0:W]
    index = np.zeros((H, W, 4), np.float32)
    index[..., 0], index[..., 1] = xs, ys
    nx, ny, _, _ = g.grid(GH, GW)
    ix, iy = [], []
    for j in range(4):
        for i in range(4):
            s = g.nearest(index, nx + np.float32(((i + 0.47) / 4 - 0.5) / GW), ny + np.float32(((j + 0.47) / 4 - 0.5) / GH))
            ix.append(s[..., 0].astype(int))
            iy.append(s[..., 1].astype(int))
    return np.array(iy), np.array(ix)


def check_tensor():
    """The fast field against the mirror, away from the frame's edge (the mirror's edge rule is the shader's)."""
    rng = np.random.default_rng(1)
    src = g.texture(90, 160)
    src[..., :3] = rng.random((90, 160, 1), dtype=np.float32)
    o0, _ = tt.stage_c(tt.stage_b(tt.stage_b(tt.stage_a(src), RADIUS, 0), RADIUS, 1), strength=np.float32(STRENGTH))
    jxx, jyy, jxy = tensor(tt._luma601(src))
    m = slice(6, -6)
    want = (o0[..., 0], o0[..., 2], (o0[..., 1] - 0.5) * 2)
    return max(float(np.abs(a[m, m] - b[m, m]).max() / np.abs(b[m, m]).max()) for a, b in zip((jxx, jyy, jxy), want))


def grids(frames):
    """frames: luminance images. Returns field (n, 3, GH, GW) and brightness (n, GH, GW) on the grid."""
    iy, ix = taps()
    field, lum = [], []
    for f in frames:
        field.append([t[iy, ix].mean(0) for t in tensor(f)])
        lum.append(f[iy, ix].mean(0))
    return np.array(field, np.float32), np.array(lum, np.float32)


# ---- made frames -------------------------------------------------------------------------------------------------------
def background(rng):
    small = rng.random((H // 16 + 1, W // 16 + 1))
    yy, xx = np.arange(H) / 16, np.arange(W) / 16
    soft = np.array([np.interp(xx, np.arange(small.shape[1]), r) for r in small])
    soft = np.array([np.interp(yy, np.arange(small.shape[0]), c) for c in soft.T]).T
    b = 0.35 + 0.2 * soft
    b[80:330, 120:380] = 0.75                                     # a window
    b[200:720, 900:960] = 0.15                                    # a door frame
    b[420:440, 0:600] = 0.7                                       # a shelf
    for x in range(1020, 1260, 24):
        b[60:380, x:x + 10] = 0.65                                # stripes
    return b.astype(np.float32)


def person(cx):
    """Mask and brightness of a standing figure centred at x = cx pixels."""
    ys, xs = np.mgrid[0:H, 0:W]
    x = xs - cx
    head = x * x + (ys - 190) ** 2 < 62 ** 2
    torso = (x / 115.0) ** 2 + ((ys - 390) / 150.0) ** 2 < 1
    legs = (np.abs(np.abs(x) - 45) < 30) & (ys > 480) & (ys < 700)
    look = 0.62 + 0.06 * np.sin(x / 9.0) * np.sin(ys / 13.0)
    return head | torso | legs, look.astype(np.float32)


def made_x(t):
    """Seconds -> the figure's centre: empty 0-3, walks in and across 3-9, stands 9-13, walks out 13-16."""
    speed = 0.25 * H                                              # pixels a second
    if t < 3:
        return None
    return -130 + speed * (min(t, 9) - 3) + (speed * (t - 13) if t > 13 else 0)


def made_frames(noise, masks):
    rng = np.random.default_rng(0)
    back = background(rng)
    for k in range(16 * FPS):
        f, x = back.copy(), made_x(k / FPS)
        mask = np.zeros((H, W), bool)
        if x is not None:
            mask, look = person(x)
            f[mask] = look[mask]
        masks.append(mask)
        yield np.clip(f + rng.normal(0, noise / 255, f.shape), 0, 1).astype(np.float32)


# ---- a recording -------------------------------------------------------------------------------------------------------
def video_frames(path):
    cmd = ["ffmpeg", "-v", "error", "-i", path, "-vf", f"fps={FPS},scale={W}:{H}", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"]
    p = subprocess.Popen(cmd, stdout=subprocess.PIPE)
    while len(buf := p.stdout.read(W * H * 3)) == W * H * 3:
        rgb = np.frombuffer(buf, np.uint8).reshape(H, W, 3).astype(np.float32) / 255
        yield tt._luma601(rgb)
    if p.wait():
        raise SystemExit(f"ffmpeg failed on {path}")


def video_masks(lum, empty):
    """The person on the grid: cells that differ from the empty room's median brightness, largest piece."""
    from scipy import ndimage
    bg = np.median(lum[empty], axis=0)
    out = []
    for f in lum:
        m = ndimage.binary_closing(ndimage.binary_opening(np.abs(f - bg) > 0.07), iterations=3)
        lab, n = ndimage.label(m)
        if n:
            m = ndimage.binary_fill_holes(lab == 1 + np.argmax(ndimage.sum(m, lab, range(1, n + 1))))
        out.append(m)
    return np.array(out)


# ---- measures ----------------------------------------------------------------------------------------------------------
def norm(v):
    return np.sqrt(v[0] ** 2 + v[1] ** 2 + 2 * v[2] ** 2)


def field_change(field, relative, tau):
    """One number per cell and frame: how far the field is from its last read or from its running average."""
    mean, out = field[0].copy(), []
    a = 1 - np.exp(-1 / (FPS * tau)) if tau else 1.0
    for k, x in enumerate(field):
        d = norm(x - mean)
        out.append(d / (norm(x) + norm(mean) + THR ** 2) if relative else np.sqrt(d))
        mean += (x - mean) * a
    return np.array(out, np.float32)


def changed(d, lo, width):
    held, out = np.zeros(d.shape[1:], np.float32), []
    for f in d:
        held = np.maximum(held * HOLD, np.clip((f - lo) / width, 0, 1))
        out.append(held)
    return np.array(out, np.float32)


def grow(m, r):
    for _ in range(r):
        p = np.pad(m, 1)
        m = p[1:-1, 1:-1] | p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:]
    return m


def span(t):
    return slice(int(round(t[0] * FPS)), int(round(t[1] * FPS)))


def score(c, edge, masks, empty, walk, still):
    """The three numbers against the limits. c, edge, masks: (n, GH, GW)."""
    e = c[span(empty)][edge[span(empty)]]
    on = total = hit = outline = 0.0
    for k in range(len(c))[span(walk)]:
        near = grow(masks[k], REACH)
        rim = near & grow(~masks[k], REACH) & edge[k]
        w = c[k] * edge[k]
        on += w[near].sum()
        total += w.sum()
        hit += (c[k][rim] > 0.5).sum()
        outline += rim.sum()
    cells = [c[k][grow(masks[k], REACH) & edge[k]] for k in range(len(c))[span((still[0] + STILL_AFTER, still[1]))]]
    return (float(e.mean()), float(on / max(total, 1e-9)), float(hit / max(outline, 1)), float(np.concatenate(cells).mean()))


def passes(s):
    return s[0] <= EMPTY_MAX and s[1] >= SHARE_MIN and s[2] >= OUTLINE_MIN and s[3] <= EMPTY_MAX


def settings():
    """(measure name, settings) -> the raw change and the (lo, width) to try."""
    for relative in (False, True):
        for tau in (0, 0.25, 0.5, 1.0):
            name = ("average" if tau else "last read") + (", relative" if relative else ", absolute")
            lows = (0.05, 0.1, 0.15, 0.2, 0.3, 0.4) if relative else (0.1, 0.2, 0.3, 0.45, 0.6, 0.8)
            yield name, tau, relative, [(lo, k * lo) for lo in lows for k in (0.5, 1.0, 2.0)]


def run(label, field, lum, masks, empty, walk, still):
    # drift.js's birth rule: strong enough, and one clear direction
    trace = field[:, 0] + field[:, 1]
    coh = np.hypot(field[:, 0] - field[:, 1], 2 * field[:, 2]) / np.maximum(trace, 1e-6)
    edge = (np.sqrt(np.maximum(trace, 0)) > THR) & (coh > COH)
    print(f"\n{label}: {len(field)} frames, {edge.mean():.1%} of cells above Threshold")
    d = np.abs(np.diff(lum, axis=0, prepend=lum[:1]))
    s = score(changed(d, 0.02, 0.06), edge, masks, (max(empty[0], 0.5), empty[1]), walk, still)
    rows = {("control: camera brightness", "lo 0.02, width 0.06"): s}
    for name, tau, relative, tries in settings():
        d = field_change(field, relative, tau)
        for lo, width in tries:
            rows[(name, f"tau {tau}, lo {lo:g}, width {width:g}")] = score(
                changed(d, lo, width), edge, masks, (max(empty[0], 0.5), empty[1]), walk, still)
    return rows


def margin(s):
    """How well a setting meets the limits: the worst of the four as a ratio, 1 or less passes."""
    return max(s[0] / EMPTY_MAX, SHARE_MIN / max(s[1], 1e-9), OUTLINE_MIN / max(s[2], 1e-9), s[3] / EMPTY_MAX)


def report(results, limited):
    """results: {label: rows}. A setting passes only if it passes on every label in `limited`; others are a record."""
    first = next(iter(results.values()))
    print("\ncolumns: empty room (<= .02), share on person (>= .70), outline marked (>= .50), standing still (<= .02)")
    for name in dict.fromkeys(k[0] for k in first):
        keys = [k for k in first if k[0] == name]
        best = min(keys, key=lambda k: max(margin(results[x][k]) for x in limited))
        n = sum(all(passes(results[x][k]) for x in limited) for k in keys)
        print(f"\n{name}: {n} of {len(keys)} settings pass; nearest: {best[1]}")
        for label, r in results.items():
            s = r[best]
            print(f"  {label:<28} {s[0]:.3f}  {s[1]:.2f}  {s[2]:.2f}  {s[3]:.3f}  {('PASS' if passes(s) else 'fail') if label in limited else '(record)'}")


def pair(text):
    return tuple(float(v) for v in text.split(","))


if __name__ == "__main__":
    a = argparse.ArgumentParser()
    a.add_argument("--video")
    a.add_argument("--empty", type=pair)
    a.add_argument("--walk", type=pair)
    a.add_argument("--still", type=pair)
    a = a.parse_args()
    print(f"fast field against tf_tensormap_mirror: worst difference {check_tensor():.1e} of the largest value")
    # The made frames at noise 2 and, when given, the recording carry the limits. Noise 6 is a record.
    results, limited = {}, ["made, noise 2/255"]
    for noise in (2, 6):
        full = []
        field, lum = grids(made_frames(noise, full))
        iy, ix = taps()
        masks = np.array([m[iy, ix].mean(0) > 0.5 for m in full])
        label = f"made, noise {noise}/255"
        results[label] = run(label, field, lum, masks, (0, 3), (3.5, 9), (9, 13))
    if a.video:
        field, lum = grids(video_frames(a.video))
        masks = video_masks(lum, span(a.empty))
        results["recording"] = run("recording", field, lum, masks, a.empty, a.walk, a.still)
        limited.append("recording")
    report(results, limited)
