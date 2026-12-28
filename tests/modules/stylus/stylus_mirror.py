"""stylus_mirror.py -- f_stylus offline: the two picture passes (ring, show), the script's waves, and the gen~ player one
sample at a time. The reference the codeboxes (T010, T011) are written from. Offline only; nothing here has run in Max.

Claude's choices, not reviewed: Width 0..1 moves the right circle by (.08, .06) x Width in shares of the frame height;
show draws the right circle dimmer; the player takes `level` as a plain gain and `glide` as a time constant in ms.
"""
import math
import os
import sys

import numpy as np

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../lib"))
import gpu_sim

PTS, VERS, SLOTS = 1024, 10, 16
LEN = [max(8192 >> v, 512) for v in range(VERS)]
OFF = [sum(LEN[:v]) for v in range(VERS)]
TOTAL = sum(LEN)
SR = 48000
LUMA = (0.2126, 0.7152, 0.0722)
SHIFT = (0.08, 0.06)
VERSION_FADE_MS, SMOOTH_MS = 5.0, 10.0


def centers(cx, cy, width, aspect):
    return [(cx, cy), (cx + SHIFT[0] * width / aspect, cy + SHIFT[1] * width)]


def ring(picture, cx=0.5, cy=0.5, radius=0.2, width=0.5, aspect=None):
    """picture (h, w, 4) RGBA float32 -> (2, PTS, 3): brightness, unused, row. Off the edge, the edge value is held."""
    h, w = picture.shape[:2]
    aspect = aspect or w / h
    th = 2 * np.pi * (np.arange(PTS) + 0.5) / PTS
    out = np.zeros((2, PTS, 3), np.float32)
    for row, (x, y) in enumerate(centers(cx, cy, width, aspect)):
        col = gpu_sim.sample(picture, x + radius * np.cos(th) / aspect, y + radius * np.sin(th), oob=("clamp", "clamp"))
        out[row, :, 0] = col[..., :3] @ np.asarray(LUMA, np.float32)
        out[row, :, 2] = row
    return out


def strip(rows, flipped=False):
    """ring()'s output as the Jitter matrix the script reads: (2, PTS, 4) float32, planes A R G B."""
    out = np.ones((2, PTS, 4), np.float32)
    out[..., 1:] = rows[::-1] if flipped else rows
    return out


def show(picture, cx=0.5, cy=0.5, radius=0.2, width=0.5, bypass=0):
    """The picture with the circles on it: white in a dark edge, the right one dimmer."""
    if bypass:
        return picture.copy()
    h, w = picture.shape[:2]
    aspect = w / h
    u, v = np.meshgrid((np.arange(w) + 0.5) / w, (np.arange(h) + 0.5) / h)
    out = picture.copy()
    for (x, y), level in list(zip(centers(cx, cy, width, aspect), (1.0, 0.6)))[::-1]:
        d = np.abs(np.hypot((u - x) * aspect, v - y) - radius) * h          # pixels from the circle
        out[d < 2.5, :3] = 0.0
        out[d < 1.0, :3] = level
    return out


def waves(x):
    """The script's ten versions of one channel's 1024 brightnesses, by numpy: the check on f_stylus.js."""
    spec = np.fft.rfft(np.asarray(x, np.float64))
    out = np.zeros(TOTAL)
    for v in range(VERS):
        top = min(PTS // 2 - 1, (PTS // 2) >> v)
        z = np.zeros(LEN[v] // 2 + 1, complex)
        z[1:top + 1] = spec[1:top + 1]
        out[OFF[v]:OFF[v] + LEN[v]] = np.fft.irfft(z, LEN[v]) * LEN[v] * 2 / PTS
    return out


def version(hz, sr=SR):
    return int(min(max(math.ceil(math.log2(512 * hz / (0.45 * sr))), 0), VERS - 1))


def ceiling(x):
    """Straight to half scale, then bending, never past 0.9."""
    a = abs(x)
    if a <= 0.5:
        return x
    return math.copysign(0.5 + 0.4 * math.tanh((a - 0.5) / 0.4), x)


class Player:
    """The gen~ codebox. buffer: (2, SLOTS * TOTAL) float32, written from outside between run() calls.

    When the pitch crosses into another version, the old version carries on at its old pitch while it fades out: at the
    new pitch it would alias, and step further than either wave does."""

    def __init__(self, sr=SR, hz=98.0, level=0.25, glide=0.0, fade_ms=17.0, bypass=0):
        self.sr, self.hz, self.level, self.glide, self.fade_ms, self.bypass = sr, hz, level, glide, fade_ms, bypass
        self.buffer = np.zeros((2, SLOTS * TOTAL), np.float32)
        self.slot = self.cur = self.old = 0
        self.xf = self.vx = 1.0
        self.va = self.vb = version(hz, sr)
        self.lf = math.log2(hz)
        self.phase = self.was_phase = 0.0
        self.was_f = self.last_f = hz
        self.gain, self.gate = level, 0.0 if bypass else 1.0

    def reading(self):
        """The slots the next samples can touch."""
        return {self.cur} if self.xf >= 1 else {self.cur, self.old}

    def run(self, n):
        out = np.zeros((n, 2))
        left, right = memoryview(self.buffer[0]), memoryview(self.buffer[1])
        sr = self.sr
        k_smooth = 1 - math.exp(-1 / (SMOOTH_MS * 0.001 * sr))
        k_glide = 1 - math.exp(-1 / (self.glide * 0.001 * sr)) if self.glide > 0 else 1.0
        step_fade = 1000 / (max(self.fade_ms, 1) * sr)
        step_version = 1000 / (VERSION_FADE_MS * sr)
        target, gate_to = math.log2(self.hz), 0.0 if self.bypass else 1.0
        cur, old, xf, va, vb, vx, lf, phase = self.cur, self.old, self.xf, self.va, self.vb, self.vx, self.lf, self.phase
        gain, gate = self.gain, self.gate
        was_phase, was_f, last_f = self.was_phase, self.was_f, self.last_f

        def read(data, slot, v, phase):
            size = LEN[v]
            base = slot * TOTAL + OFF[v]
            pos = phase * size
            i = int(pos)
            u = pos - i
            a, b = data[base + (i - 1) % size], data[base + i % size]
            c, d = data[base + (i + 1) % size], data[base + (i + 2) % size]
            return b + 0.5 * u * (c - a + u * (2 * a - 5 * b + 4 * c - d + u * (3 * (b - c) + d - a)))

        def blend(data, slot):
            new = read(data, slot, vb, phase)
            if vx >= 1:
                return new
            was = read(data, slot, va, was_phase)
            return was + (new - was) * vx

        for s in range(n):
            if xf >= 1 and self.slot != cur:
                old, cur, xf = cur, self.slot, 0.0
            xf = min(1.0, xf + step_fade)
            lf += (target - lf) * k_glide
            f = 2.0 ** lf
            v = version(f, sr)
            if v != vb and vx >= 1:
                va, vb, vx, was_phase, was_f = vb, v, 0.0, phase, last_f
            phase = (phase + f / sr) % 1.0
            was_phase = (was_phase + was_f / sr) % 1.0
            last_f = f
            vx = min(1.0, vx + step_version)
            gain += (self.level - gain) * k_smooth
            gate += (gate_to - gate) * k_smooth
            for ch, data in enumerate((left, right)):
                y = blend(data, cur)
                if xf < 1:
                    was = blend(data, old)
                    y = was + (y - was) * xf
                out[s, ch] = ceiling(y * gain) * gate
        self.cur, self.old, self.xf, self.va, self.vb, self.vx, self.lf, self.phase = cur, old, xf, va, vb, vx, lf, phase
        self.gain, self.gate = gain, gate
        self.was_phase, self.was_f, self.last_f = was_phase, was_f, last_f
        return out
