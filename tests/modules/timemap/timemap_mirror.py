"""NumPy mirror of f_timemap's frame store and per-pixel read (package/javascript/f_timemap_ring.js,
package/code/f_timemap_read.jxs).  Delays are in frames back from the newest."""
import numpy as np

N = 121


class Ring:
    def __init__(self):
        self.slots, self.count, self.frozen, self.shape = [None] * N, 0, False, None

    def push(self, frame):
        if not self.frozen:
            if frame.shape != self.shape:
                self.shape, self.count, self.slots = frame.shape, 0, [None] * N
            self.slots[self.count % N] = frame.copy()
            self.count += 1
        return (self.count + N - 1) % N, min(self.count, N)

    def reset(self):
        self.count = 0


def read(ring, m, depth=60.0, offset=0.0, interp=True):
    """m: map in 0..1, shape (h, w); returns (h, w, c)."""
    head, written = (ring.count + N - 1) % N, min(ring.count, N)
    if written == 0:
        return np.zeros(ring.shape)
    d = np.clip(offset + np.clip(m, 0, 1) * depth, 0, written - 1)
    stack = np.stack([s if s is not None else np.full(ring.shape, np.nan) for s in ring.slots])
    yy, xx = np.indices(m.shape)

    def slot(k):
        return stack[np.mod(head - k.astype(int), N), yy, xx]

    if not interp:
        return slot(np.floor(d + 0.5))
    a, b, t = slot(np.floor(d)), slot(np.ceil(d)), (d - np.floor(d))[..., None]
    return a * (1 - t) + b * t
