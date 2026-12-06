"""singularities_count_mirror.py -- NumPy mirror of the count chain of f_singularities (count stages of f_singularities, merged 2026-11-29; spec .specify/stable/f_singularities/count/spec.md D3 to D7).

float32, stage for stage, as the planned pix chain will be:
  detect   the f_singularities detector (tests/modules/singularities/singularities_mirror.py), plus + minus as one 0/1 float
  sums     each stage sums a k by k block per output texel into a ceil(h/k) by ceil(w/k) texture; reads past the
           edge are 0 (a SUM, never an average, so the count is an exact integer at any size)
  counter  (singularities_count.js) up / down from the net change against the previous count, rate = abs(change), unsmoothed

Bug hooks for the mutation check: "avg" (average stages, rescaled at the end: an.mean's shape), "drop_edge" (the
partial block at an odd edge is dropped).
"""
import numpy as np

from singularities_mirror import F32, detect  # noqa: E402

def stage_sizes(h, w, k):
    """Texture sizes after each sum stage, ending at (1, 1)."""
    out = []
    while (h, w) != (1, 1):
        h, w = -(-h // k), -(-w // k)
        out.append((h, w))
    return out


def block_sum(a, k, bug=None):
    h, w = a.shape
    oh, ow = -(-h // k), -(-w // k)
    pad = np.zeros((oh * k, ow * k), F32)
    pad[:h, :w] = a
    if bug == "drop_edge":
        if h % k:
            pad[(oh - 1) * k:, :] = 0
        if w % k:
            pad[:, (ow - 1) * k:] = 0
    return pad.reshape(oh, k, ow, k).sum(axis=(1, 3), dtype=F32)


def total_marks(tex):
    plus, minus = detect(tex)
    return plus.astype(F32) + minus.astype(F32)


def reduce_count(marks, k=8, bug=None):
    a = marks.astype(F32)
    n0 = a.size
    for _ in stage_sizes(*a.shape, k):
        if bug == "avg":
            a = block_sum(a, k) / F32(k * k)
        else:
            a = block_sum(a, k, bug)
    c = a.reshape(())
    return float(c * F32(n0)) if bug == "avg" else float(c)


def count(tex, k=8, bug=None):
    return reduce_count(total_marks(tex), k, bug)


def ancestor_mean_model(a):
    """The shape of jit.fx.an.mean as read in its source 2026-11-29 (not run): each stage halves one axis to
    floor(n/2 + 0.5) texels, each the average of texel x and x+1; the past-the-edge read is ASSUMED to clamp."""
    a = a.astype(F32)
    while a.shape[1] > 1:
        b = np.concatenate([a[:, 1:], a[:, -1:]], axis=1)
        a = ((a + b) * F32(0.5))[:, ::2]
    while a.shape[0] > 1:
        b = np.concatenate([a[1:], a[-1:]], axis=0)
        a = ((a + b) * F32(0.5))[::2]
    return float(a.reshape(()))


def counter_step(prev, cnt):
    """(up, down, change). prev is None on the first frame after load or a reset: no bang, change 0. change is the
    unsmoothed abs(count change); smoothing is left to the patch (Matt, 2026-11-29)."""
    if prev is None:
        return 0.0, 0.0, 0.0
    d = cnt - prev
    return (1.0 if d > 0.5 else 0.0), (1.0 if d < -0.5 else 0.0), abs(d)


def bang_sequence(counts, times_ms, gap_ms):
    """The js's bang rules over a sequence: per frame (up, down) after the debounce (a bang is dropped if the same kind fired
    less than gap_ms ago; a dropped change is not queued)."""
    prev, last_up, last_down, out = None, None, None, []
    for c, t in zip(counts, times_ms):
        up, down, _ = counter_step(prev, float(c))
        prev = float(c)
        if up and last_up is not None and t - last_up < gap_ms:
            up = 0.0
        if down and last_down is not None and t - last_down < gap_ms:
            down = 0.0
        if up:
            last_up = t
        if down:
            last_down = t
        out.append((up, down))
    return out
