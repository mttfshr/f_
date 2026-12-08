"""cand_c_dist.py -- candidate C: lines at equal distance steps from one seed streamline (task T012).

The seed is the streamline through one off-center point; each later line is one pitch from the previous one, which for
a single seed is the distance field to the seed. The distance transform stands in for jump flooding (about
log2(512) = 9 passes with 9 reads each on the GPU, approximate). "retrace" is not built: tracing a new seed where the
drift gets large is the CPU streamline-placement family.
"""
import numpy as np
from scipy.ndimage import distance_transform_edt

from common import N, P, along, cover, run


def dist(point):
    def fn(name, shift):
        a = along(name, shift)
        curve = np.ones((N, N), bool)
        for way in (1.0, -1.0):
            x, y = point[0] * N, point[1] * N
            ang = a[int(y), int(x)]
            vx, vy = way * np.cos(ang), way * np.sin(ang)
            for _ in range(4 * N):
                if not (0 <= x < N and 0 <= y < N):
                    break
                curve[int(y), int(x)] = False
                ang = a[int(y), int(x)]
                sign = -1.0 if np.cos(ang) * vx + np.sin(ang) * vy < 0 else 1.0
                vx, vy = sign * np.cos(ang), sign * np.sin(ang)
                x, y = x + 0.5 * vx, y + 0.5 * vy
        return cover(np.cos(2 * np.pi * distance_transform_edt(curve) / (P * N)))

    return fn


if __name__ == "__main__":
    run("c_dist", [("seed_mid", dist((0.5, 0.7))), ("seed_off", dist((0.2, 0.3)))])
