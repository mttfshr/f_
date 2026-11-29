"""cores_count_mirror.py -- NumPy mirror of f_cores_count (spec .specify/f_cores_count/spec.md D3 to D7, tasks T011).

float32, stage for stage, as the planned pix chain will be:
  detect   the f_cores detector (tests/modules/cores/cores_mirror.py), plus + minus as one 0/1 float
  sums     each stage sums a k by k block per output texel into a ceil(h/k) by ceil(w/k) texture; reads past the
           edge are 0 (a SUM, never an average, so the count is an exact integer at any size)
  counter  1x1 stage: up / down from the net change against the previous count, rate = one-pole of abs(change)

Bug hooks for the mutation check: "avg" (average stages, rescaled at the end: an.mean's shape), "drop_edge" (the
partial block at an odd edge is dropped).
"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "cores"))
from cores_mirror import F32, detect  # noqa: E402

DT_MAX = 0.25                      # seconds; the f_lfo clamp (spec D6)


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


def alpha(dt, tau):
    dt = min(max(float(dt), 0.0), DT_MAX)
    return 1.0 if tau <= 0 else 1.0 - float(np.exp(-dt / tau))


def counter_step(prev, cnt, rate, dt, tau):
    """prev is None on the first frame after load or a size change: no pulse, the rate stays."""
    if prev is None:
        return 0.0, 0.0, rate
    up = 1.0 if cnt > prev else 0.0
    down = 1.0 if cnt < prev else 0.0
    a = alpha(dt, tau)
    return up, down, rate + a * (abs(cnt - prev) - rate)
