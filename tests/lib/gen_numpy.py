"""
gen_numpy.py -- runs a codebox's text in NumPy, so the shipped .gen file itself can be held to its mirror before it goes on the bench.

It knows only what simple codeboxes use: functions, Params, assignments, `for` with a counter up to a number or a name, nearest(inN, ...), sample() with
boundmode="clamp" (exact bilinear, which a GPU is not when it minifies), and the operators below; anything else is an error here.  nearest() follows the
skill's rules (nearest texel, wrapping past the borders unless boundmode="clamp").  float32.  It does not find what only Max's
compiler finds (statement budgets, reserved names, inlet counts): the bench is still what says a codebox works.
"""
import re

import numpy as np

import gpu_sim

F = np.float32


class Vec(np.ndarray):
    """components first: (4, h, w)"""
    x, y, z, w = (property(lambda s, k=k: np.asarray(s[k])) for k in range(4))


def _vec(*c):
    v = np.stack(np.broadcast_arrays(*[np.asarray(v, F) for v in c]))
    return (v if v.ndim == 3 else v.reshape(-1, 1, 1)).view(Vec)


def _nearest(tex, at, boundmode="wrap"):
    h, w = tex.shape[:2]
    if boundmode == "clamp":
        return np.moveaxis(tex[np.clip(np.floor(at[1] * h), 0, h - 1).astype(int), np.clip(np.floor(at[0] * w), 0, w - 1).astype(int)], -1, 0).view(Vec)
    if boundmode != "wrap": raise ValueError("boundmode " + boundmode)
    return np.moveaxis(tex[np.floor((np.asarray(at[1]) % 1) * h).astype(int) % h, np.floor((np.asarray(at[0]) % 1) * w).astype(int) % w], -1, 0).view(Vec)


def _sample(tex, at, boundmode=None):
    if boundmode != "clamp": raise ValueError('sample() is only known here with boundmode="clamp"')
    return np.moveaxis(gpu_sim.sample(tex, at[0], at[1], oob="clamp"), -1, 0).view(Vec)


OPS = dict(vec=_vec, nearest=_nearest, sample=_sample, pi=F(np.pi), switch=np.where, sqrt=np.sqrt, floor=np.floor, abs=np.abs, log=lambda v: np.log(np.asarray(v, F)), exp=np.exp, sin=np.sin, cos=np.cos, pow=np.power, dot=lambda a, b: np.asarray((a * b).sum(0)), max=np.maximum, min=np.minimum, mod=np.mod,
           clamp=lambda v, a, b: np.minimum(np.maximum(v, a), b), mix=lambda a, b, k: a + (b - a) * k)


def python(code):
    """The codebox as Python text, and its Params with their defaults"""
    code = re.sub(r"//[^\n]*", "", code)
    stored = [n for n in re.findall(r"\b([A-Za-z_]\w*)\.[xyzwrgba]\b", code) if n not in ("norm", "dim")]
    if stored: raise ValueError(f"component of a stored variable (black in Max): {stored}")
    if re.search(r"-\s*\(", re.sub(r"[\w.)]\s*-\s*\(", "", code)): raise ValueError("unary minus before a parenthesis")
    params, out, depth, args, used = {}, [], 0, None, set()
    for line in code.split("\n"):
        line = line.strip()
        if not line: continue
        pad = "    " * depth
        if args is not None: used |= set(re.findall(r"\b[A-Za-z_]\w*", line)) - args
        if line == "}":
            depth -= 1
            if depth == 0: args = None
        elif m := re.fullmatch(r"Param (\w+)\((.*)\);", line): params[m[1]] = float(m[2])
        elif m := re.fullmatch(r"for \((\w+) = (\d+); \1 < (\w+); \1 \+= 1\) \{", line): out.append(f"{pad}for {m[1]} in range({m[2]}, int({m[3]})):"); depth += 1
        elif m := re.fullmatch(r"(\w+)\(([\w, ]*)\) \{", line): out.append(f"{pad}def {m[1]}({m[2]}):"); depth += 1; args = set(re.findall(r"\w+", m[2]))
        elif line.endswith(";") and line.count(";") == 1: out.append(pad + line[:-1])
        else: raise ValueError("not understood: " + line)
    if used & set(params): raise ValueError(f"Param read inside a function (invisible there in Max): {used & set(params)}")
    return "\n".join(out), params


def run_gen(code, w, h, *inputs, **params):
    """out1, out2, ... as h x w x 4.  inputs: h x w x 4 textures of any size, for in1, in2, ..."""
    text, known = python(code)
    if set(params) - set(known): raise ValueError(f"no such Param: {set(params) - set(known)}")
    y, x = np.mgrid[:h, :w]
    env = dict(OPS, __builtins__={"range": range, "int": int}, norm=_vec((x + F(.5)) / F(w), (y + F(.5)) / F(h)), dim=_vec(w, h), twopi=F(2 * np.pi), **{k: F(v) for k, v in {**known, **params}.items()})
    env.update({f"in{i + 1}": np.asarray(t, F) for i, t in enumerate(inputs)})
    exec(text, env)
    outs = [env[f"out{k}"] for k in range(1, 10) if f"out{k}" in env]
    return [np.moveaxis(np.broadcast_to(o, (4, h, w)), 0, -1) for o in outs]
