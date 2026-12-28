"""Second round: depth-tested tents (bodies) and cones (round ends), against the best of round one. Same limits, scenes and widths."""
import numpy as np
from pathlib import Path
from PIL import Image
import joints as J
from joints import H, W, X, Y, PAD, SIDES


def tents(S, r, bits=None):
    """z = distance to the center line as flat faces give it: exact for bodies, a 24-sided cone for ends. Nearest z wins."""
    E = np.full((H, W, 4), -1e4, np.float32); Z = np.full((H, W), np.inf)
    def draw(s, z, m):
        z = z / r
        if bits: z = np.round(z * 2 ** bits) / 2 ** bits
        k = m & (z < Z); Z[k] = z[k]; E[k] = np.float32(s)
    for s in S:
        u, v, L = J.parts(s); draw(s, abs(v), (u >= 0) & (u <= L) & (abs(v) <= r))
    a = np.pi / SIDES
    for s in S:
        for i in (0, 2):
            x, y = X - s[i], Y - s[i + 1]
            z = np.hypot(x, y) * np.cos(np.arctan2(y, x) % (2 * a) - a) / np.cos(a); draw(s, z, z <= r)
    return E


two = lambda S, r: J.caps(S, r + PAD) + (J.caps(S, r - .5) if r > .5 else [])
M = {"two-layer+5": lambda S, r: J.gather(J.capture(two(S, r)), r, J.CROSS),
     "two-layer+9": lambda S, r: J.gather(J.capture(two(S, r)), r, J.NINE),
     "tent": lambda S, r: J.gather(tents(S, r + PAD), r, [(0, 0)]),
     "tent 12-bit": lambda S, r: J.gather(tents(S, r + PAD, 12), r, [(0, 0)])}
res, ims = {}, []
for k in range(3):
    for sc, S in J.scenes(k).items():
        for r in (.75, 1.5, 4, 10):
            true = J.cov(np.min([J.dist(np.broadcast_to(s, (H, W, 4))) for s in S], 0), r)
            for m, f in M.items():
                e = abs(f(S, r) - true); q = res.setdefault((m, sc, r), [0, 0, 0])
                q[0] = max(q[0], e.max()); q[1] += (e > .1).sum(); q[2] += (true > 0).sum()
for m in M:
    v = {q: a for q, a in res.items() if q[0] == m}
    w = max(a[0] for a in v.values()); q, p = max(((q, 100 * a[1] / a[2]) for q, a in v.items()), key=lambda t: t[1])
    print(f"{m:13} worst {w:.3f}  highest share {p:.3f}% ({q[1]}, r {q[2]})  {'PASS' if w <= .25 and p <= .1 else 'fail'}")
