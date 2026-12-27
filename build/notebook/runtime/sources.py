"""sources.py -- built-in synthetic inputs for notebook cells. Float32 (n, n, 4) textures indexed [y, x].

Kinds and names: see .specify/notebook/contract.md section 3. Static sources are cached per size;
"moving" ones depend on the frame counter t.
"""
import numpy as np

import scenes

F32 = np.float32
KINDS = {
    "image": ["bars", "rings", "noise", "moving", "gradient"],
    "vecfield": ["swirl", "shear", "uniform", "curlnoise", "moving"],
    "scalar": ["blobs", "ramp", "noise"],
    "tensor": ["rings", "noise"],
}
# the drawn scenes are pictures too, so every cell that takes a picture (or a tensor made from one) offers them
KINDS["image"] += list(scenes.SCENES)
KINDS["tensor"] += list(scenes.SCENES)
_cache = {}


def _xy(n):
    c = (np.arange(n, dtype=F32) + F32(0.5)) / F32(n)
    return np.meshgrid(c, c, indexing="xy")  # x varies along axis 1, y along axis 0


def _tex(r, g, b, a=1.0):
    n = r.shape[0]
    out = np.empty((n, n, 4), F32)
    out[..., 0], out[..., 1], out[..., 2], out[..., 3] = r, g, b, a
    return out


def _smooth_noise(n, seed, cells=8):
    """Periodic value noise in 0..1, float32 (n, n)."""
    rng = np.random.RandomState(seed)
    lat = rng.rand(cells, cells).astype(F32)
    x, y = _xy(n)
    fx, fy = x * cells, y * cells
    x0, y0 = np.floor(fx).astype(int), np.floor(fy).astype(int)
    tx, ty = fx - x0, fy - y0
    tx, ty = tx * tx * (3 - 2 * tx), ty * ty * (3 - 2 * ty)
    a = lat[y0 % cells, x0 % cells]
    b = lat[y0 % cells, (x0 + 1) % cells]
    c = lat[(y0 + 1) % cells, x0 % cells]
    d = lat[(y0 + 1) % cells, (x0 + 1) % cells]
    return ((a * (1 - tx) + b * tx) * (1 - ty) + (c * (1 - tx) + d * tx) * ty).astype(F32)


def _image(name, n, t):
    x, y = _xy(n)
    if name in scenes.SCENES:
        rgb = np.clip(scenes.SCENES[name](x, y, t), 0, 1).astype(F32)
        return _tex(rgb[..., 0], rgb[..., 1], rgb[..., 2])
    if name == "bars":
        cols = np.array([[1, 1, 1], [1, 1, 0], [0, 1, 1], [0, 1, 0], [1, 0, 1], [1, 0, 0], [0, 0, 1]], F32)
        k = np.minimum((x * 7).astype(int), 6)
        top = cols[k]
        ramp = np.repeat(y[..., None] * 0 + x[..., None], 3, axis=2)
        chk = (((x * 16).astype(int) + (y * 16).astype(int)) % 2).astype(F32)[..., None] * np.ones(3, F32)
        out = np.where((y < 0.55)[..., None], top, np.where((y < 0.78)[..., None], ramp, chk))
        return _tex(out[..., 0], out[..., 1], out[..., 2])
    if name == "rings":
        r = np.sqrt((x - 0.5) ** 2 + (y - 0.5) ** 2)
        v = 0.5 + 0.5 * np.cos(r * 2 * np.pi * 9)
        ang = np.arctan2(y - 0.5, x - 0.5) / (2 * np.pi)
        return _tex(v, 0.5 + 0.5 * np.cos(2 * np.pi * (ang * 3 + r)), 1.0 - r)
    if name == "noise":
        return _tex(_smooth_noise(n, 1), _smooth_noise(n, 2), _smooth_noise(n, 3))
    if name == "gradient":
        return _tex(x, y, 1.0 - 0.5 * (x + y) / 2)
    if name == "moving":
        a = 2 * np.pi * t / 240.0
        dx, dy = 0.5 + 0.28 * np.cos(a), 0.5 + 0.28 * np.sin(a)
        disc = np.clip((0.09 - np.sqrt((x - dx) ** 2 + (y - dy) ** 2)) / 0.01, 0, 1)
        bx = (t / 400.0) % 1.0
        bar = (np.abs(((x - bx + 0.5) % 1.0) - 0.5) < 0.03).astype(F32) * (np.abs(y - 0.5) < 0.3)
        base = 0.08 + 0.05 * _smooth_noise(n, 5)
        return _tex(np.maximum(base, disc), np.maximum(base, 0.8 * disc + 0.6 * bar), np.maximum(base, 0.4 * disc + bar))
    raise KeyError("image source " + name)


def _vec(vx, vy):
    return _tex(np.clip(vx * 0.5 + 0.5, 0, 1), np.clip(vy * 0.5 + 0.5, 0, 1), np.full_like(vx, 0.5))


def _swirl(n, cx, cy):
    x, y = _xy(n)
    dx, dy = x - cx, y - cy
    r2 = dx * dx + dy * dy + 0.01
    s = 0.12 / r2 * np.exp(-r2 * 6)
    return _vec(np.clip(-dy * s, -1, 1), np.clip(dx * s, -1, 1))


def _vecfield(name, n, t):
    x, y = _xy(n)
    if name == "swirl":
        return _swirl(n, 0.5, 0.5)
    if name == "moving":
        a = 2 * np.pi * t / 300.0
        return _swirl(n, 0.5 + 0.25 * np.cos(a), 0.5 + 0.25 * np.sin(a))
    if name == "shear":
        return _vec(0.4 * np.sin(2 * np.pi * y), np.zeros_like(x))
    if name == "uniform":
        return _vec(np.full_like(x, 0.25), np.zeros_like(x))
    if name == "curlnoise":
        p = _smooth_noise(n, 7, 6)  # stream function; v = (dp/dy, -dp/dx), divergence-free
        gy, gx = np.gradient(p, 1.0 / n)
        s = 0.08
        return _vec(np.clip(gy * s, -1, 1), np.clip(-gx * s, -1, 1))
    raise KeyError("vecfield source " + name)


def _scalar(name, n, t):
    x, y = _xy(n)
    if name == "ramp":
        v = x
    elif name == "noise":
        v = _smooth_noise(n, 4)
    elif name == "blobs":
        v = np.zeros_like(x)
        for cx, cy, r in [(0.3, 0.35, 0.18), (0.68, 0.6, 0.22), (0.45, 0.8, 0.12)]:
            v = np.maximum(v, np.exp(-((x - cx) ** 2 + (y - cy) ** 2) / (2 * (r / 2) ** 2)))
    else:
        raise KeyError("scalar source " + name)
    return _tex(v, v, v)


def _tensor(name, n, t):
    import importlib
    tm = importlib.import_module("tf_tensormap_mirror")  # runs the tested mirror; bundled only for kind tensor
    img = _image(name, n, t)
    a = tm.stage_a(img)
    b = tm.stage_b(tm.stage_b(a, 3, 0), 3, 1)
    return tm.stage_c(b)[0]


def get(kind, name, n, t=0):
    """The source texture for frame t. Static sources are cached; the caller must not modify it."""
    moving = name == "moving" or name in scenes.ANIMATED
    key = (kind, name, n)
    if not moving and key in _cache:
        return _cache[key]
    fn = {"image": _image, "vecfield": _vecfield, "scalar": _scalar, "tensor": _tensor}[kind]
    out = np.ascontiguousarray(fn(name, n, t), dtype=F32)
    if not moving:
        _cache[key] = out
    return out
