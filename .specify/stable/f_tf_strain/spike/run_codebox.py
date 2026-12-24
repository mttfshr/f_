"""Runs the shipped codebox text of f_tf_strain and f_tf_sharpen in NumPy (line-by-line translation) against their mirrors.
Catches wrong order, names and signs in the file itself. Not a GPU check: says nothing about compiling, reserved names or cost.
  PYTHONPATH=tests/lib:tests/modules/tf_strain:tests/modules/tf_sharpen uv run --no-project --with numpy python .specify/stable/f_tf_strain/spike/run_codebox.py
Sources: ours only."""
import re
from pathlib import Path
import numpy as np
import gpu_sim as g
import tf_strain_mirror as m
F = np.float32
R = Path(__file__).resolve().parents[4]


class V:
    def __init__(s, *c): s.c = c
    x, y, z, w = (property(lambda s, i=i: s.c[i]) for i in range(4))


def execute(path, ins, **params):
    h, w = ins[0].shape[:2]
    nx, ny, _, _ = g.grid(h, w)
    rd = lambda fn: lambda t, p: V(*np.moveaxis(fn(t, p.x, p.y), -1, 0))
    def mix(a, b, t):
        if isinstance(a, V) and isinstance(b, np.ndarray): b = V(*np.moveaxis(b, -1, 0))     # a bare inlet name is its pixel
        return V(*(mix(p, q, t) for p, q in zip(a.c, b.c))) if isinstance(a, V) else a * (F(1) - t) + b * t
    env = dict(vec=V, norm=V(nx, ny), mix=mix, sample=rd(lambda t, u, v: g.sample(t, u, v, oob="clamp")), nearest=rd(g.nearest),
               step=lambda e, x: np.where(np.asarray(x) >= e, F(1), F(0)), clamp=np.clip, max=np.maximum, min=np.minimum,
               abs=np.abs, sqrt=np.sqrt, range=range, **{f"in{i + 1}": t for i, t in enumerate(ins)})
    src, out, ind = re.sub(r"//.*", "", Path(path).read_text()), [], 0
    used = set()
    for st in re.findall(r"\s*for\s*\([^)]*\)\s*\{|[^;{}]+[;{]|\}", src):
        st = " ".join(st.split())
        if st == "}": ind -= 1; continue
        if p := re.match(r"Param (\w+)\((.*)\);", st):
            used.add(p[1]); st = f"{p[1]} = {float(params.get(p[1], p[2]))}"
        elif p := re.match(r"for \((\w+) = (-?\d+); \w+ <= (\d+); .*\{", st): st = f"for {p[1]} in range({p[2]}, {p[3]} + 1):"
        elif st.endswith("{"): st = "def " + st[:-1].strip() + ":"
        out.append("    " * ind + st.rstrip(";"))
        ind += st.endswith(":")
    assert set(params) <= used, set(params) - used
    exec("\n".join(out), env)
    return [np.stack([np.broadcast_to(c, (h, w)) for c in env[f"out{k}"].c], -1).astype(F) for k in range(1, 5) if f"out{k}" in env]


def show(name, outs, refs):
    e = max(float(np.abs(a - b).max() / max(1, np.abs(b).max())) for a, b in zip(outs, refs))
    print(f"{'ok ' if e < 2e-5 else 'BAD'} {name}: {e:.1e}")
    assert e < 2e-5


H, W = 90, 160
y, x = np.mgrid[0:H, 0:W].astype(F) / F(H)
tex = m.vecfield(.4 * np.sin(5 * x + 3 * y) + .1 * x, .4 * np.cos(4 * x - 6 * y))
S = R / "src/f_tf_strain"
wh = dict(width=W, height=H)
for size, src in ((.008, 1), (.03, 1), (.008, 0)):
    show(f"a size {size} connected {src}", execute(S / "codebox_a.gen", [tex, tex], size=size, src_vecfield=src, **wh),
         m.stage_a(tex, size, src))
t, f = m.stage_a(tex)
for avg in (0., .03, .08):
    show(f"bh {avg}", execute(S / "codebox_bh.gen", [t], average=avg, **wh), [m.stage_b(t, avg, 0)])
    show(f"bv {avg}", execute(S / "codebox_bv.gen", [t], average=avg, height=H), [m.stage_b(t, avg, 1)])
t = m.stage_b(t, .05, 0)
for kw in ({}, dict(axis=1), dict(floor_amt=0.), dict(gain=3.), dict(bypass_gate=1)):
    show(f"c {kw}", execute(S / "codebox_c.gen", [t, f], **kw), m.stage_c(t, f, **kw))

sh = execute(R / "src/f_tf_sharpen/codebox_sharpen.gen", [m.stage_c(t, f, gain=2.)[0]], sharpen=1.)[0]
show("sharpen 1 passes strong tensors through", [sh], [m.stage_c(t, f, gain=2.)[0]])
raw = m.stage_c(t, f, gain=2., floor_amt=0.)[0]
a, b, c = m.decode(raw)
for k in (.4, 3.):                                   # independent of the mirror: scale the gap, stop at coherence 1
    root = np.hypot(a - c, 2 * b)
    gg = np.minimum(k, np.maximum((a + c) / np.maximum(root, 1e-6), 1))
    iso = (1 - gg) * .5 * (a + c)
    ref = np.stack([a * gg + iso, b * gg * .5 + .5, c * gg + iso, np.ones_like(a)], -1)
    show(f"sharpen {k}", execute(R / "src/f_tf_sharpen/codebox_sharpen.gen", [raw], sharpen=k), [ref])
