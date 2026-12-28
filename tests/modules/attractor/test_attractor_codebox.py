"""test_attractor_codebox.py -- tier-1 check of f_attractor's gen~ codebox (T013) outside Max: circuit_check.js against attractor_mirror.py, sample by sample.
Covers the code's arithmetic and branches. Not covered: how gen~ compiles it, its cost, and buffer~ itself.

Run:  tests/run.sh -q tests/modules/attractor/test_attractor_codebox.py

LIMITS, written before the first run (2026-12-27): with the same tables, the two pairs of outlets differ from the mirror by at most 1e-9 over 0.2 s from the same start,
and after a circuit switch and a restart; with the tables held in 32 bits, as a buffer~ holds them, the level is within .5 dB over 1 s. No variable is named for a GenExpr
constant or operator.

CHANGED AFTER THE FIRST RUN: Duffing at .9, alone of the 36 settings, passed 1e-9 (agreeing to 1e-13 for the first .07 s). Its drive is a cosine, which node and numba
round differently in the last place, and chaos grows that. A setting may now differ by up to 100 times what the mirror differs from itself when its start is nudged by
one part in 10^13 (10^15 rounded away in one case); the other settings still meet 1e-9. It grew from 1e-15, an ulp, by about
doubling every few hundredths of a second.
"""
import os
import sys

try:
    import numba  # noqa: F401
except ImportError:
    if os.environ.get("F_ATTRACTOR_REEXEC"):
        raise
    os.environ["F_ATTRACTOR_REEXEC"] = "1"
    os.execvp("uv", ["uv", "run", "--no-project", "--with", "numpy", "--with", "numba", "python3", os.path.abspath(__file__)])

import json
import re
import shutil
import subprocess
import tempfile

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import attractor_mirror as m

node = shutil.which("node")
if node is None:
    print("SKIP: node not found; the f_attractor codebox check was not run")
    sys.exit(0)

T, ST = m.table_arrays()
tab = [np.concatenate([T[k, q] for k in range(3)]).tolist() for q in range(5)]
st = [ST[:, :, q].ravel().tolist() for q in range(5)]
yy, xx = np.mgrid[:72, :128] / np.array([71., 127.])[:, None, None]
bars = (np.sin(xx * 6 * np.pi) > 0).astype(float)
failed = []


def check(ok, what):
    print(("ok   " if ok else "FAIL ") + what)
    if not ok:
        failed.append(what)


def codebox(ops, float32=False):
    with tempfile.TemporaryDirectory() as tmp:
        job, out = os.path.join(tmp, "job.json"), os.path.join(tmp, "out.bin")
        with open(job, "w") as f:
            json.dump(dict(float32=float32, tab=tab, st=st, pic=bars.ravel().tolist(), ops=ops), f)
        subprocess.run([node, os.path.join(HERE, "circuit_check.js"), job, out], check=True)
        return np.fromfile(out).reshape(-1, 5)


def both(c, d, segments, bright=0., push=0., nudge=0.):
    """segments: (samples, dial, hz, circuit, poke of x or None). The same through the codebox and the mirror."""
    k = m.NAMES.index(c)
    ops = [["param", "circuit", k], ["param", "chaos", d], ["param", "bright", bright], ["param", "level", .5], ["param", "push_amt", push]]
    s = m.Synth(c, T, ST, settled=d)
    s.s[0] *= 1 + nudge
    want = []
    for n, dial, hz, circ, poke in segments:
        ops += [["param", "chaos", dial], ["param", "hz", hz], ["param", "circuit", m.NAMES.index(circ)]]
        if poke is not None:
            ops.append(["history", "vx", poke])
            s.s[0] = float(poke)
        ops.append(["run", n])
        o, f = s.play(np.full(n, dial), hz, circuit=circ, bright=bright, level=.5, push=push, pic=bars, both=True)
        want.append(np.c_[o, f])
    return codebox(ops), np.concatenate(want), s.restarts


src = open(os.path.join(HERE, "../../../src/f_attractor/codebox_circuit.gen")).read()
code = re.sub(r"//[^\n]*", "", src)
names = set(re.findall(r"^\s*(\w+) = ", code, re.M)) | set(re.findall(r"^(?:Param|History|Data) (\w+)", code, re.M))
reserved = {"e", "pi", "phi", "twopi", "halfpi", "sqrt2", "gate", "fold", "noise", "mix", "step", "scale", "phasor", "delta", "change", "latch", "history",
            "set", "on", "reset", "in", "out", "t", "mod", "wrap", "clamp", "sample", "peek", "poke", "selector", "switch"}
check(not names & reserved, f"no variable is named for a constant or operator: {sorted(names & reserved) or 'none'}")

for c in m.NAMES:
    worst, grown = 0., []
    for d in (.15, .42, .6, .9):
        for bright, push in ((0., 0.), (.7, 0.), (0., 1.)):
            run = [(9600, d, 220., c, None)]
            got, want, _ = both(c, d, run, bright, push)
            e = np.abs(got[:, :4] - want).max()
            if e > 1e-9:
                itself = np.abs(both(c, d, run, bright, push, nudge=1e-13)[1] - want).max()
                grown.append(f"dial {d}, Bright {bright}, push {push:.0f}: {e:.1e} (mirror against itself nudged {itself:.1e})")
                if e <= 100 * itself:
                    continue
            worst = max(worst, e)
    check(worst <= 1e-9 and want.std() > .01, f"{c}: 12 settings, 0.2 s each, worst difference {worst:.1e}" + ("; grown by chaos: " + "; ".join(grown) if grown else ""))
    other = m.NAMES[(m.NAMES.index(c) + 1) % 3]
    segs = [(2400, .15, 220., c, None), (2400, .5, 330., c, None), (4800, .5, 330., other, None), (2400, .2, 330., other, None)]
    got, want, _ = both(c, .15, segs, .3)
    check(np.abs(got[:, :4] - want).max() <= 1e-9, f"{c}: dial jump, pitch jump and a switch to {other}, worst difference {np.abs(got[:, :4] - want).max():.1e}")
    for poke in ("nan", 1e6):
        got, want, restarts = both(c, .2, [(2400, .2, 220., c, None), (4800, .2, 220., c, poke)])
        check(np.abs(got[:, :4] - want).max() <= 1e-9 and got[-1, 4] == restarts == 1 and np.isfinite(got).all(),
              f"{c}: x set to {poke}: {got[-1, 4]:.0f} restart, worst difference {np.abs(got[:, :4] - want).max():.1e}")
    ops = [["param", "circuit", m.NAMES.index(c)], ["param", "level", .5], ["run", 48000]]
    a, b = codebox(ops), codebox(ops, float32=True)
    dB = 20 * np.log10(np.sqrt((b[4800:, :2] ** 2).mean()) / np.sqrt((a[4800:, :2] ** 2).mean()))
    check(abs(dB) <= .5, f"{c}: tables in 32 bits, level {dB:+.2f} dB")

ops = [["param", "level", .5], ["run", 4800], ["param", "bypass_gate", 1], ["run", 4800]]
o = codebox(ops)
check(np.abs(o[4800 + 481:, :2]).max() == 0 and np.abs(o[4800 + 481:, 2:4]).max() > .01, "bypass: the outlets are silent within 10 ms, the circuit runs on")

# gen~ does not hold a whole number past 32 bits: 8000000000 restarted Duffing on every sample in Max (2026-12-27), which this check in node cannot see
for name in sorted(n for n in os.listdir(os.path.join(HERE, "../../../src/f_attractor")) if n.endswith(".gen")):
    text = re.sub(r"//[^\n]*", "", open(os.path.join(HERE, "../../../src/f_attractor", name)).read())
    big = [v for v in re.findall(r"(?<![\w.])\d+(?![\w.])", text) if int(v) >= 2 ** 31]
    check(not big, f"{name}: {big or 'no whole number past 32 bits'}")

print(f"{len(failed)} failed" if failed else "all ok")
sys.exit(1 if failed else 0)
