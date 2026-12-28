"""Line-renderer spike, goal 1: which way of drawing segments into an "endpoints as color" capture gives clean joints?
Offline mirror (NumPy). Each covered pixel keeps the endpoints of the LAST shape drawn over it, as an unblended capture does.
The codebox step turns those endpoints into a distance and a soft edge. Truth = the nearest of all segments.
Limits set before the first run: no pixel off by > 0.25; at most 0.1% of line pixels off by > 0.1.
Run: uv run --no-project --with numpy --with pillow python3 scratch/lines/joints.py
"""
import numpy as np
from pathlib import Path
from PIL import Image
W, H = 480, 270
X, Y = np.meshgrid(np.arange(W) + .5, np.arange(H) + .5)
PAD = 1.0          # soft edge reaches 0.5 px past the radius
SIDES = 24         # the circle shape is a polygon, as jit.gl.gridshape draws it


def parts(s):
    ax, ay, bx, by = s
    dx, dy = bx - ax, by - ay
    L = max(np.hypot(dx, dy), 1e-6)
    u = ((X - ax) * dx + (Y - ay) * dy) / L
    v = (-(X - ax) * dy + (Y - ay) * dx) / L
    return u, v, L


def dist(E, x=X, y=Y):
    ax, ay, bx, by = np.moveaxis(E, -1, 0)
    dx, dy = bx - ax, by - ay
    t = np.clip(((x - ax) * dx + (y - ay) * dy) / np.maximum(dx * dx + dy * dy, 1e-12), 0, 1)
    return np.hypot(x - ax - t * dx, y - ay - t * dy)


def cov(d, r): return np.clip(.5 - (d - r), 0, 1)


def ngon(cx, cy, r):
    x, y = X - cx, Y - cy
    a = np.pi / SIDES
    th = (np.arctan2(y, x)) % (2 * a) - a
    return np.hypot(x, y) * np.cos(th) <= r * np.cos(a)


def box(s, r, ext):
    u, v, L = parts(s)
    return (u >= -ext) & (u <= L + ext) & (abs(v) <= r)


def rects(S, r): return [(s, box(s, r, r)) for s in S]                      # square-ended rectangles
def caps(S, r):                                                            # all bodies, then all round ends (two draws)
    return [(s, box(s, r, 0)) for s in S] + [(s, ngon(*s[i:i + 2], r)) for s in S for i in (0, 2)]


def capture(shapes):
    E = np.full((H, W, 4), -1e4, np.float32)
    for s, m in shapes: E[m] = np.float32(s)
    return E


def gather(E, r, offs):
    d = np.full((H, W), 1e9)
    P = np.pad(E, ((1, 1), (1, 1), (0, 0)), mode="edge")
    for i, j in offs: d = np.minimum(d, dist(P[1 + j:H + 1 + j, 1 + i:W + 1 + i]))
    return cov(d, r)


CROSS = [(0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)]
NINE = [(i, j) for i in (-1, 0, 1) for j in (-1, 0, 1)]
METHODS = {
    "rect":            lambda S, r: gather(capture(rects(S, r + PAD)), r, [(0, 0)]),
    "rect+9":          lambda S, r: gather(capture(rects(S, r + PAD)), r, NINE),
    "round":           lambda S, r: gather(capture(caps(S, r + PAD)), r, [(0, 0)]),
    "round+5":         lambda S, r: gather(capture(caps(S, r + PAD)), r, CROSS),
    "round+9":         lambda S, r: gather(capture(caps(S, r + PAD)), r, NINE),
    "two-layer":       lambda S, r: gather(capture(caps(S, r + PAD) + (caps(S, r - .5) if r > .5 else [])), r, [(0, 0)]),
    "two-layer+5":     lambda S, r: gather(capture(caps(S, r + PAD) + (caps(S, r - .5) if r > .5 else [])), r, CROSS),
}


def poly(P, closed=False):
    P = np.asarray(P, float)
    Q = np.roll(P, -1, 0) if closed else P[1:]
    return np.hstack([P if closed else P[:-1], Q])


def scenes(k):
    a = .37 * k
    c, s = np.cos(.05 * k), np.sin(.05 * k)
    def mv(P): P = np.asarray(P, float) - [240, 135]; return P @ [[c, s], [-s, c]] + [240 + a, 135 + .61 * a]
    zig = [(40 + 40 * i, 90 if i % 2 else 180) for i in range(11)]
    sharp = [(60, 60), (400, 75), (60, 90), (400, 130), (80, 210), (400, 215)]
    t = np.linspace(0, 2 * np.pi, 220, endpoint=False)
    rad = 80 + 25 * np.sin(7 * t)
    loop = np.c_[240 + 1.5 * rad * np.cos(t), 135 + rad * np.sin(t)]
    cross = np.vstack([poly(mv([(60, 50), (420, 220)])), poly(mv([(60, 220), (420, 50)])), poly(mv([(240, 30), (243, 240)]))])
    return {"zigzag": poly(mv(zig)), "sharp": poly(mv(sharp)), "crossing": cross, "loop": poly(mv(loop), True)}


if __name__ == "__main__":
    out = Path(__file__).parent
    res = {}
    for k in range(6):
        for sc, S in scenes(k).items():
            for r in (.75, 1.5, 4, 10):
                true = cov(np.min([dist(np.broadcast_to(s, (H, W, 4))) for s in S], 0), r)
                n = (true > 0).sum()
                for m, f in METHODS.items():
                    e = abs(f(S, r) - true)
                    q = res.setdefault((m, sc, r), [0, 0, 0])
                    q[0] = max(q[0], e.max()); q[1] += (e > .1).sum(); q[2] += n
    print("worst error / % of line pixels off by > 0.1   (6 frames each)")
    print(f"{'':13}" + "".join(f"{sc + ' ' + str(r):>17}" for sc in ("zigzag", "sharp", "crossing", "loop") for r in (1.5, 10)))
    for m in METHODS:
        print(f"{m:13}" + "".join(f"{res[m, sc, r][0]:>9.2f}/{100 * res[m, sc, r][1] / res[m, sc, r][2]:6.3f}%" for sc in ("zigzag", "sharp", "crossing", "loop") for r in (1.5, 10)))
    print("\nover all scenes and widths")
    for m in METHODS:
        v = [res[q] for q in res if q[0] == m]
        w, p = max(a[0] for a in v), max(100 * a[1] / a[2] for a in v)
        print(f"{m:13} worst {w:.2f}  highest share {p:.3f}%  {'PASS' if w <= .25 and p <= .1 else 'fail'}")
    # picture: rows = scenes' joints at radius 10, columns = methods, enlarged
    S = scenes(1); crops = {"zigzag": (185, 60), "sharp": (355, 50), "crossing": (210, 100), "loop": (330, 95)}
    rows = []
    for sc, (x, y) in crops.items():
        true = cov(np.min([dist(np.broadcast_to(s, (H, W, 4))) for s in S[sc]], 0), 10)
        ims = [true] + [METHODS[m](S[sc], 10) for m in ("rect", "round", "round+5", "two-layer", "two-layer+5")]
        rows.append(np.hstack([np.pad(np.kron(i[y:y + 60, x:x + 60], np.ones((4, 4))), 3, constant_values=.5) for i in ims]))
    Image.fromarray((np.vstack(rows) * 255).astype(np.uint8)).save(out / "joints.png")
