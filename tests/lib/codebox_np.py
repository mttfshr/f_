"""codebox_np.py -- runs a codebox file's own text in NumPy, by line-by-line translation, to compare with a mirror offline.
Catches wrong order, names and signs in the shipped file. It says nothing about compiling, reserved names or cost: that is
the bench's job. Handles what f_ codeboxes of plain math use (functions, Params, counted for loops); extend it as needed.
From .specify/stable/f_tf_strain/spike/run_codebox.py. Sources: ours only."""
import re
from pathlib import Path

import numpy as np

import gpu_sim as g

F = np.float32


class V:
    def __init__(s, *c): s.c = c
    x, y, z, w = (property(lambda s, i=i: s.c[i]) for i in range(4))
    r, g, b, a = x, y, z, w

    def _each(s, o, fn): return V(*(fn(p, q) for p, q in zip(s.c, o.c if isinstance(o, V) else [o] * len(s.c))))
    def __add__(s, o): return s._each(o, lambda p, q: p + q)
    def __mul__(s, o): return s._each(o, lambda p, q: p * q)
    def __truediv__(s, o): return s._each(o, lambda p, q: p / q)


def _switch(cond, a, b):
    if isinstance(a, V):
        return V(*(np.where(cond, p, q).astype(F) for p, q in zip(a.c, b.c)))
    return np.where(cond, a, b).astype(F)


def _mix(a, b, k):
    if isinstance(a, V):
        return V(*(_mix(p, q, k) for p, q in zip(a.c, b.c)))
    return a * (F(1) - k) + b * k


def _smoothstep(e0, e1, x):
    k = np.clip((x - e0) / np.maximum(e1 - e0, F(1e-6)), F(0), F(1))
    return k * k * (F(3) - F(2) * k)


def translate(text):
    """GenExpr source -> (Python source with Params left as {name} lookups in `params`, {Param: default})."""
    out, ind, defaults = [], 0, {}
    for st in re.findall(r"\s*for\s*\([^)]*\)\s*\{|[^;{}]+[;{]|\}", re.sub(r"//.*", "", text)):
        st = " ".join(st.split())
        if st == "}":
            ind -= 1
            continue
        if p := re.match(r"Param (\w+)\((.*)\);", st):
            defaults[p[1]] = float(p[2])
            st = f"{p[1]} = F(params['{p[1]}'])"
        elif p := re.match(r"for \((\w+) = (-?\d+); \w+ <= (\d+); .*\{", st):
            st = f"for {p[1]} in range({p[2]}, {p[3]} + 1):"
        elif st.endswith("{"):
            st = "def " + st[:-1].strip() + ":"
        out.append("    " * ind + st.rstrip(";"))
        ind += st.endswith(":")
    return "\n".join(out), defaults


def execute(path, ins, size=None, **params):
    """Outputs of the codebox at `path`, float32. `ins`: textures for inlets 1.., None for a bang; size (h, w) if all are None."""
    h, w = size or next(t for t in ins if t is not None).shape[:2]
    nx, ny, _, _ = g.grid(h, w)
    read = lambda fn: lambda t, p, boundmode="clamp": V(*np.moveaxis(fn(t, p.x, p.y), -1, 0))
    env = dict(F=F, vec=V, norm=V(nx, ny), mix=_mix, smoothstep=_smoothstep, fract=lambda a: a - np.floor(a), atan2=np.arctan2, twopi=F(2 * np.pi), halfpi=F(np.pi / 2), pi=F(np.pi),
               exp=np.exp, pow=np.power, switch=_switch,
               sample=read(lambda t, u, v: g.sample(t, u, v, oob="clamp")), nearest=read(g.nearest),
               step=lambda e, x: np.where(np.asarray(x) >= e, F(1), F(0)), clamp=np.clip, max=np.maximum, min=np.minimum,
               abs=np.abs, sqrt=np.sqrt, sin=np.sin, cos=np.cos, floor=np.floor, range=range,
               **{f"in{i + 1}": t for i, t in enumerate(ins)})
    src, defaults = translate(Path(path).read_text())
    assert set(params) <= set(defaults), set(params) - set(defaults)
    env["params"] = {**defaults, **params}
    exec(src, env)
    return [np.stack([np.broadcast_to(c, (h, w)) for c in env[f"out{k}"].c], -1).astype(F) for k in range(1, 5) if f"out{k}" in env]
