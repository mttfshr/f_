"""test_attractor_script.py -- tier-1 check of package/javascript/f_attractor.js (T014) under Node with a Max-js shim, against the mirror. Offline only:
Max's Buffer, File and JitterMatrix, and what the GPU does with the mesh, are not covered.

Run:  tests/run.sh -q tests/modules/attractor/test_attractor_script.py
"""
import json
import os
import shutil
import subprocess
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "../../..")
node = shutil.which("node")
if node is None:
    print("SKIP: node not found; the f_attractor script check was not run")
    sys.exit(0)

with open(os.path.join(ROOT, "package/javascript/f_attractor_tables.json")) as f:
    tables = json.load(f)
NAMES = ("chua", "duffing", "lorenz")
failed = []


def check(ok, what):
    print(("ok   " if ok else "FAIL ") + what)
    if not ok:
        failed.append(what)


def script(ops):
    r = subprocess.run([node, os.path.join(HERE, "attractor_js_check.js")], input=json.dumps(dict(ops=ops)), capture_output=True, text=True, check=True)
    d = json.loads(r.stdout)
    assert not d["posts"], d["posts"]
    return d


def circle(n, hz=220., r=.3):
    a = 2 * np.pi * hz * np.arange(n) / 48000
    return (r * np.cos(a)).tolist(), (r * np.sin(a)).tolist()


W, H, LINES, HALF, LIGHT = 1280, 720, 800, 1.5, .04


def lines(frame):
    """Per line: its two ends in NDC and the color of its middle."""
    v = np.array(frame["v"]).reshape(LINES, 12, 3)
    c = np.array(frame["c"]).reshape(LINES, 12, 4)
    return v[:, 0, :2], v[:, 1, :2], c[:, 0, :3], v, c


left, right = circle(800)
d = script([["msg", "sr", 48000], ["bang"], ["audio", left, right], ["bang"]])
buf = d["buffers"]
tab, st = buf["i7_att_tab"], buf["i7_att_st"]
keys = ("number", "rate", "gain_l", "gain_r", "peak")
check(all(np.array_equal(tab[q], np.concatenate([tables[c][keys[q]] for c in NAMES])) for q in range(5))
      and all(np.array_equal(st[q], [row[q] for c in NAMES for row in tables[c]["settled"]]) for q in range(5))
      and len(buf["i7_att_pic"][0]) == 128 * 72, "the three buffers hold the tables as the gen~ reads them")
sent = {a[1]: a[2] for a in d["log"] if a[0] == 2}
check(all(sent.get(k) == "i7_" + k for k in ("att_tab", "att_st", "att_pic")) and abs(sent["aspect"] - W / H) < 1e-9, "the gen~ is told its buffers and the aspect")
check(len(d["frames"]) == 2 and not np.any(d["frames"][0]["c"]), "a frame with no sound draws nothing")

for k, scale in enumerate((1.083, 1.083, .833)):
    d = script([["msg", "sr", 48000], ["msg", "circuit", k], ["audio", left, right], ["bang"]])
    a, b, color, v, c = lines(d["frames"][0])
    t = (np.arange(LINES) + .5) * 799 / LINES
    lag = 48000 / 220 / 3
    sig = np.c_[left, right]
    at = lambda t: np.c_[[np.interp(t, np.arange(800), sig[:, i]) for i in (0, 1)]].T
    ndc = np.array([2 * scale * H / W, 2 * scale])
    inside = t - lag >= 0                               # earlier ones reach into the empty history
    err = max(np.abs(a - at(t) * ndc).max(), np.abs(b[inside] - at(t - lag)[inside] * ndc).max())
    length = np.linalg.norm((b - a) / ndc, axis=1) * scale * H
    carried = color[:, 2] * HALF * (length + 1)         # blue's tint is 1
    want = LIGHT * H * H / LINES
    check(err < 1e-6 and np.abs(carried / want - 1).max() < 1e-4, f"{NAMES[k]}: line ends within {err:.1e}, each line carries {carried.mean() / want:.4f} of its share")
    check(np.allclose(color / color[:, 2:], [.5, .75, 1], atol=1e-4) and not c[:, [2, 4, 5], :3].any(), f"{NAMES[k]}: the tint, and dark edges")
    wide = np.linalg.norm((v[:, 2, :2] - v[:, 1, :2]) * [W / 2, H / 2], axis=1)
    check(np.abs(wide[length > 1e-3] - HALF).max() < .01, f"{NAMES[k]}: {HALF} pixels to each side")

d = script([["msg", "sr", 48000], ["msg", "fade", 2], ["audio", *circle(1600)], ["bang"], ["bang"]])
kk = [a[3] for a in d["log"] if a[0] == 3]
taus = np.array([.55, .35, .2]) * 2
check(np.allclose(kk[:3], np.exp(-1600 / 48000 / taus)) and np.allclose(kk[3:], np.exp(-.017 / taus)),
      "what is left of the old light: by the samples that arrived, by the clock when none did")

bars = [(x // 16) % 2 for x in range(128 * 72)]
off = script([["bang"], ["picture", bars], ["bang"]])
on = script([["bang"], ["msg", "push", .5], ["picture", bars], ["bang"]])
check(not any(off["buffers"]["i7_att_pic"][0]) and on["buffers"]["i7_att_pic"][0] == bars, "the picture reaches its buffer only while Push is above 0")

d = script([["msg", "note", 69], ["msg", "size", 1.5], ["msg", "bypass", 1], ["msg", "gray", 1], ["msg", "chaos", .5], ["msg", "circuit", 7], ["msg", "hz", -3]])
check(d["log"] == [[2, "hz", 440], [2, "figsize", 1.5], [2, "bypass_gate", 1], [4, "param", "bypass_gate", 1], [4, "param", "gray", 1], [2, "chaos", .5], [2, "circuit", 2]],
      "controls are passed on; a pitch of 0 or less is not")

# every Param a codebox declares is one the script or the patch can name; the gen~'s are all sent by the script
import re
gen = open(os.path.join(ROOT, "src/f_attractor/codebox_circuit.gen")).read()
js = open(os.path.join(ROOT, "package/javascript/f_attractor.js")).read()
missing = [p for p in re.findall(r"^Param (\w+)", gen, re.M) if f'"{p}"' not in js]
check(not missing, f"every gen~ Param is sent by the script: missing {missing or 'none'}")

print(f"{len(failed)} failed" if failed else "all ok")
sys.exit(1 if failed else 0)
