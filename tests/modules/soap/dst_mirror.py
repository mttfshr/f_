"""
dst_mirror.py -- exact answers (float64 matrices) for src/f_soap/codebox_dst_*.gen.

State is (H, W, 4), R = u, G = v. Texel index = wavenumber m; the sine's m = length is dropped (gen_dst.py says why).
Self-check against SciPy (bench.sh has no SciPy, so it is separate):
    uv run --no-project --with numpy --with scipy python3 tests/modules/soap/dst_mirror.py
"""
import numpy as np


def matrices(n):
    """(S, C): rows m = 0..n-1, columns cells. S row 0 is all zero (a sine has no constant term)."""
    m, x = np.arange(n)[:, None], np.arange(n)[None, :]
    ang = np.pi * (2 * x + 1) * m / (2 * n)
    amp = np.full((n, 1), np.sqrt(2 / n))
    s = amp * np.sin(ang)
    amp[0] = np.sqrt(1 / n)
    return s, amp * np.cos(ang)


def stage(key, st, size=None):
    """fx, fy, iy or ix on a (H, W, 4) state. size, along the transform's axis: wavenumbers kept (fx, fy) or cells made (iy, ix); default the same as st."""
    h, w = st.shape[:2]
    u, v = st[..., 0].astype(np.float64), st[..., 1].astype(np.float64)
    n = w if key[1] == "x" else h
    size = size or n
    s, c = matrices(size if key[0] == "i" else n)
    s, c = (s[:n].T, c[:n].T) if key[0] == "i" else (s[:size], c[:size])
    out = np.zeros((h, size, 4) if key[1] == "x" else (size, w, 4))
    if key[1] == "x":
        out[..., 0], out[..., 1] = u @ s.T, v @ c.T
    else:
        out[..., 0], out[..., 1] = c @ u, s @ v
    return out


def keepable(st):
    """The state without the one pattern per axis that has no texel (sine, m = length)."""
    h, w = st.shape[:2]
    ax, ay = (-1.0) ** np.arange(w) / np.sqrt(w), (-1.0) ** np.arange(h) / np.sqrt(h)
    out = st.astype(np.float64).copy()
    out[..., 0] -= (out[..., 0] @ ax)[:, None] * ax
    out[..., 1] -= ay[:, None] * (ay @ out[..., 1])[None, :]
    return out


def _check_scipy():
    from scipy import fft
    r = np.random.default_rng(0)
    for h, w in ((144, 256), (256, 144)):
        st = np.zeros((h, w, 4))
        st[..., :2] = r.standard_normal((h, w, 2))
        a, b = stage("fx", st), stage("fy", st)
        shift = lambda q, ax: np.roll(np.where(np.arange(q.shape[ax]).reshape([-1 if k == ax else 1 for k in range(2)]) == q.shape[ax] - 1, 0, q), 1, ax)
        errs = [np.abs(a[..., 0] - shift(fft.dst(st[..., 0], 2, axis=1, norm="ortho"), 1)).max(),
                np.abs(a[..., 1] - fft.dct(st[..., 1], 2, axis=1, norm="ortho")).max(),
                np.abs(b[..., 0] - fft.dct(st[..., 0], 2, axis=0, norm="ortho")).max(),
                np.abs(b[..., 1] - shift(fft.dst(st[..., 1], 2, axis=0, norm="ortho"), 0)).max()]
        k = keepable(st)
        back = stage("ix", stage("iy", stage("fy", stage("fx", k))))
        errs.append(np.abs(back - k).max())
        print(f"{w} x {h}: against SciPy {max(errs[:4]):.1e}, there and back {errs[4]:.1e}")
        assert max(errs) < 1e-10


if __name__ == "__main__":
    _check_scipy()
