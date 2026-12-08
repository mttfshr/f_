"""fields.py -- synthetic tensor fields for the f_engrave Phase 0 spike (tasks T007, T008; plan ADR-2).

Everything is in frame heights on a square frame, origin top left, arrays indexed [y, x]. A field is defined by the
angle of the LINE axis (along the structure) at any point, so a perturbed copy is the same function at shifted points.
`tensor()` returns the real f_tensor raw encoding (f_tensor_type.md outlet 0): R = Jxx, G = Jxy * 0.5 + 0.5, B = Jyy
of the GRADIENT axis, which is the line axis + 90 degrees. `decode()` is the f_tf_hatch stage E1 idiom.
"""
import numpy as np

F32 = np.float32
ENERGY = 0.5  # encoded trace
NAMES = ["F1_0", "F1_45", "F1_90", "F1_23", "F2_rings", "F3_bend", "F4_rays", "F5_wedge", "F5_saddle"]


def coords(n, shift=(0.0, 0.0)):
    c = (np.arange(n) + 0.5) / n
    x, y = np.meshgrid(c, c)
    return x - shift[0], y - shift[1]


def axis(name, x, y):
    """Angle of the line axis (radians, modulo pi) at the points (x, y)."""
    if name.startswith("F1_"):
        return np.full_like(x, np.radians(float(name[3:])))
    if name == "F2_rings":  # center off-frame-center so no texel sits on it
        return np.arctan2(y - 0.5003, x - 0.5007) + np.pi / 2
    if name == "F3_bend":
        return 0.35 * np.sin(2 * np.pi * x)
    phi = np.arctan2(y - 0.5003, x - 0.5007)
    if name == "F4_rays":
        return phi
    if name == "F5_wedge":  # index +1/2
        return phi / 2
    if name == "F5_saddle":  # index -1
        return -phi
    raise KeyError(name)


def tensor(name, n, shift=(0.0, 0.0)):
    """(n, n, 4) float32 raw tensor, coherence 1."""
    g = axis(name, *coords(n, shift)) + np.pi / 2
    t = np.ones((n, n, 4), F32)
    t[..., 0] = ENERGY * np.cos(g) ** 2
    t[..., 1] = ENERGY * np.cos(g) * np.sin(g) * 0.5 + 0.5
    t[..., 2] = ENERGY * np.sin(g) ** 2
    return t


def decode(t):
    """(line axis angle, coherence) from a raw tensor."""
    jxx, jxy, jyy = t[..., 0], (t[..., 1] - 0.5) * 2.0, t[..., 2]
    trace, diff = jxx + jyy, jxx - jyy
    root = np.sqrt(diff * diff + 4.0 * jxy * jxy)
    along = 0.5 * np.arctan2(2.0 * jxy, diff + 1e-7) + np.pi / 2
    return along, np.clip(root / np.maximum(trace, 1e-4), 0.0, 1.0)


def tone(kind, n, level=0.5):
    """Flat `level`, or a 0 to 1 ramp along x."""
    if kind == "flat":
        return np.full((n, n), level, F32)
    return coords(n)[0].astype(F32)
