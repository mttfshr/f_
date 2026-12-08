"""cand_a_lic.py -- candidate A: line integral convolution over a fixed seed, then a threshold (task T010).

Two seeds: fixed horizontal stripes at the pitch ("stripes", the literal reading of the task) and fixed noise
band-passed around the pitch ("noise"). The average runs `length` pitches along the axis; the result is thresholded
at its local mean. Stateless.
"""
import numpy as np
from scipy.ndimage import gaussian_filter, map_coordinates

import fields as f
from common import N, P, along, cover, run

LENGTH = 4.0  # pitches
STEPS = 48


def _seed(kind):
    if kind == "stripes":
        return np.cos(2 * np.pi * f.coords(N)[1] / P)
    white = np.random.default_rng(1).standard_normal((N, N))
    fr = np.hypot(np.fft.fftfreq(N)[:, None], np.fft.fftfreq(N)[None, :]) * N
    return np.real(np.fft.ifft2(np.fft.fft2(white) * np.exp(-((fr - 1 / P) / (0.2 / P)) ** 2)))


def lic(kind):
    seed = _seed(kind)

    def fn(name, shift):
        a = along(name, shift)
        y, x = np.mgrid[0:N, 0:N].astype(float)
        total = seed.copy()
        ds = LENGTH * P * N / STEPS
        for way in (1.0, -1.0):
            px, py, vx, vy = x.copy(), y.copy(), way * np.cos(a), way * np.sin(a)
            for _ in range(STEPS // 2):
                px, py = px + vx * ds, py + vy * ds
                ang = a[np.clip(py.round().astype(int), 0, N - 1), np.clip(px.round().astype(int), 0, N - 1)]
                cx, cy = np.cos(ang), np.sin(ang)
                sign = np.where(cx * vx + cy * vy < 0, -1.0, 1.0)
                vx, vy = cx * sign, cy * sign
                total += map_coordinates(seed, [py, px], order=1, mode="reflect")
        return cover(total - gaussian_filter(total, P * N))

    return fn


if __name__ == "__main__":
    run("a_lic", [("stripes", lic("stripes")), ("noise", lic("noise"))])
