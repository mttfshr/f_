"""tracer_mirror.py -- NumPy mirror of f_tf_tracer's script math (plan P-1 to P-4): a coarse grid of the raw tensor, its
singularities, and the lines. Positions are frame heights, y down; x runs 0 to the aspect."""
import numpy as np

STEP, MAXLEN, HIT, MARGIN, NEAR, CLEAR = 0.004, 4.0, 0.008, 0.05, 0.025, 0.12
COH_FLOOR = 0.05


class Grid:
    """raw: H x W x 4 raw tensor (f_tensor_type outlet 0). Cell means on a grid `long` cells on the long side."""

    def __init__(self, raw, long):
        h, w = raw.shape[:2]
        self.asp = w / h
        self.gw = long if w >= h else max(2, round(long * w / h))
        self.gh = long if h > w else max(2, round(long * h / w))
        ys = np.linspace(0, h, self.gh + 1).round().astype(int)
        xs = np.linspace(0, w, self.gw + 1).round().astype(int)
        a = np.add.reduceat(np.add.reduceat(raw.astype(float), ys[:-1], 0), xs[:-1], 1)
        a /= (np.diff(ys)[:, None] * np.diff(xs)[None, :])[..., None]
        r, gr, b = a[..., 0], a[..., 1], a[..., 2]
        self.tr = r + b
        self.valid = self.tr > 1e-6
        self.m = np.where(self.valid, (b - r) - 4j * (gr - 0.5), 0)      # angle = twice the marks' angle
        self.mr, self.mi, self.t = self.m.real.tolist(), self.m.imag.tolist(), self.tr.tolist()

    def sample(self, x, y):
        """Blended m and trace; past the outer cell centers the edge cells carry on (clamped)."""
        u = min(max(x / self.asp * self.gw - 0.5, 0.0), self.gw - 1.0)
        v = min(max(y * self.gh - 0.5, 0.0), self.gh - 1.0)
        i, j = min(int(u), self.gw - 2), min(int(v), self.gh - 2)
        a, b = u - i, v - j
        w00, w10, w01, w11 = (1 - a) * (1 - b), a * (1 - b), (1 - a) * b, a * b

        def at(f):
            return f[j][i] * w00 + f[j][i + 1] * w10 + f[j + 1][i] * w01 + f[j + 1][i + 1] * w11
        return at(self.mr), at(self.mi), at(self.t)

    def singularities(self):
        """[(x, y, s)]: s = +1 for a Loop (m turns once), -1 for a Delta, +2 a Whorl, -2 a Cross."""
        a = np.angle(self.m)
        c = [a[:-1, :-1], a[:-1, 1:], a[1:, 1:], a[1:, :-1]]
        w = sum((c[(k + 1) % 4] - c[k] + np.pi) % (2 * np.pi) - np.pi for k in range(4))
        w = np.rint(w / (2 * np.pi)).astype(int)
        ok = self.valid[:-1, :-1] & self.valid[:-1, 1:] & self.valid[1:, 1:] & self.valid[1:, :-1]
        out = []
        for j, i in zip(*np.nonzero((w != 0) & ok)):
            z = [self.m[j, i], self.m[j, i + 1], self.m[j + 1, i], self.m[j + 1, i + 1]]
            a_, b_ = 0.5, 0.5
            for _ in range(8):                                   # Newton for the zero of the blended m
                f = z[0] * (1 - a_) * (1 - b_) + z[1] * a_ * (1 - b_) + z[2] * (1 - a_) * b_ + z[3] * a_ * b_
                da = (z[1] - z[0]) * (1 - b_) + (z[3] - z[2]) * b_
                db = (z[2] - z[0]) * (1 - a_) + (z[3] - z[1]) * a_
                det = da.real * db.imag - da.imag * db.real
                if abs(det) < 1e-12:
                    break
                a_ -= (f.real * db.imag - f.imag * db.real) / det
                b_ -= (da.real * f.imag - da.imag * f.real) / det
                a_, b_ = min(max(a_, 0.0), 1.0), min(max(b_, 0.0), 1.0)
            out.append(((i + 0.5 + a_) / self.gw * self.asp, (j + 0.5 + b_) / self.gh, int(np.sign(w[j, i]))))
        return self.merge(out)

    def merge(self, found):
        """Two half turns of one sign closer than 3 cells are one whole turn."""
        out, used = [], set()
        for k, (x, y, s) in enumerate(found):
            if k in used:
                continue
            for n in range(k + 1, len(found)):
                q = found[n]
                if n not in used and q[2] == s and np.hypot(x - q[0], y - q[1]) < 3 / self.gh:
                    used.add(n)
                    x, y, s = (x + q[0]) / 2, (y + q[1]) / 2, 2 * s
                    break
            out.append((x, y, s))
        return out

    def exits(self, p, n=72):
        """Bearings around singularity p at which the line points straight out."""
        if p[2] == 2:                                            # a Whorl has no special lines
            return [np.pi / 4 + k * np.pi / 2 for k in range(4)]
        r = (3 if abs(p[2]) == 2 else 1.5) / self.gh
        g = []
        for k in range(n + 1):
            phi = 2 * np.pi * k / n
            mr, mi, _ = self.sample(p[0] + r * np.cos(phi), p[1] + r * np.sin(phi))
            g.append((np.arctan2(mi, mr) - 2 * phi + np.pi) % (2 * np.pi) - np.pi)
        out = []
        for k in range(n):
            a, b = g[k], g[k + 1]
            if (a < 0) != (b < 0) and abs(a - b) < np.pi:
                out.append(2 * np.pi * (k + a / (a - b)) / n)
        return out


def heading(grid, x, y, hx, hy):
    mr, mi, _ = grid.sample(x, y)
    t = 0.5 * np.arctan2(mi, mr)
    ux, uy = np.cos(t), np.sin(t)
    return (-ux, -uy) if ux * hx + uy * hy < 0 else (ux, uy)


def march(grid, sing, x, y, hx, hy, own=-1):
    """One way from (x, y). -> (points, index of the singularity it ended on or -1, closed)"""
    pts, x0, y0 = [(x, y)], x, y
    for n in range(1, int(MAXLEN / STEP)):
        ax, ay = heading(grid, x, y, hx, hy)
        hx, hy = heading(grid, x + 0.5 * STEP * ax, y + 0.5 * STEP * ay, ax, ay)
        x, y = x + STEP * hx, y + STEP * hy
        pts.append((x, y))
        if x < -MARGIN or y < -MARGIN or x > grid.asp + MARGIN or y > 1 + MARGIN:
            break
        near = 9.0
        for j, s in enumerate(sing):
            d = abs(x - s[0]) + abs(y - s[1])
            near = min(near, d)
            if d < 2 * HIT and (j != own or n > 10) and np.hypot(x - s[0], y - s[1]) < HIT:
                pts.append((s[0], s[1]))
                return pts, j, False
        mr, mi, tr = grid.sample(x, y)
        if near > CLEAR and (tr <= 1e-6 or np.hypot(mr, mi) < COH_FLOOR * tr):
            break                                                # no field to follow here
        if n > 20 and np.hypot(x - x0, y - y0) < STEP:
            return pts, -1, True
    return pts, -1, False


def from_exit(grid, sing, i, phi):
    x, y = sing[i][0], sing[i][1]
    hx, hy = np.cos(phi), np.sin(phi)
    pts, to, _ = march(grid, sing, x + STEP * hx, y + STEP * hy, hx, hy, own=i)
    return np.array([(x, y)] + pts), to


def through(grid, sing, x, y):
    mr, mi, _ = grid.sample(x, y)
    t = 0.5 * np.arctan2(mi, mr)
    fwd, _, closed = march(grid, sing, x, y, np.cos(t), np.sin(t))
    back = [] if closed else march(grid, sing, x, y, -np.cos(t), -np.sin(t))[0][1:]
    return np.array(back[::-1] + fwd)


def lengths(path):
    return np.concatenate([[0], np.cumsum(np.hypot(*np.diff(path, axis=0).T))])


def dots(path, phase, n=4):
    """n dots down and back; phase is a fraction of the round trip."""
    d = lengths(path)
    u = ((phase + np.arange(n) / n) % 1) * 2 * d[-1]
    u = np.where(u < d[-1], u, 2 * d[-1] - u)
    return np.stack([np.interp(u, d, path[:, 0]), np.interp(u, d, path[:, 1])], 1)


# ---- the module's codeboxes (Drift and Beads alike): src/f_tf_tracer/codebox_*.gen ------------------------------------
def field(tensor, gw, gh):
    """codebox_field: a render-size raw tensor (H, W, 4) averaged onto gh x gw by 4 x 4 nearest reads."""
    import gpu_sim as g
    fh, fw = tensor.shape[:2]
    nx, ny, _, _ = g.grid(gh, gw)
    acc = np.zeros((gh, gw, 3), np.float32)
    for j in range(4):
        for i in range(4):
            u = (np.floor((nx + np.float32(((i + 0.47) / 4 - 0.5) / gw)) * np.float32(fw)) + 0.5) / np.float32(fw)
            v = (np.floor((ny + np.float32(((j + 0.47) / 4 - 0.5) / gh)) * np.float32(fh)) + 0.5) / np.float32(fh)
            acc += g.nearest(tensor, u, v)[..., :3]
    return np.concatenate([acc / 16, np.ones((gh, gw, 1), np.float32)], -1).astype(np.float32)


def dots_out(capture, bypass=0):
    """codebox_dots."""
    v = np.clip(capture[..., 0], 0, 1) * (0 if bypass else 1)
    return np.stack([v, v, v, np.ones_like(v)], -1).astype(np.float32)


def map_out(capture, bypass=0):
    """codebox_map: the capture as it is; bypassed, the empty value everywhere."""
    if bypass:
        return np.broadcast_to(np.array([-1, -1, 0.0001, 1], np.float32), capture.shape).copy()
    return capture.astype(np.float32)


def over(capture, picture, bypass=0):
    """codebox_over, the picture at the capture's size."""
    if bypass:
        return picture.astype(np.float32)
    v = np.clip(capture[..., 0], 0, 1)[..., None]
    return np.concatenate([picture[..., :3] * (1 - v) + v, np.ones_like(v)], -1).astype(np.float32)
