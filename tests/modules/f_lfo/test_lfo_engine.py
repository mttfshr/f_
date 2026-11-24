"""test_lfo_engine.py -- tier-1 check of the f_lfo engine (T010-T016): runs lfo_engine_check.js under Node with a Max-js shim and a fake clock.

Covers: one float per tick, dt clamp, Hz rate and freq_range, enable hold and resume, the six vs_lfo shapes against independent reference
formulas, the skewed triangle and stepped shapes, the depth / offset / phase window, bipolar, the five vs_lfo messages, period at 30 and 60 fps,
and phase drift over a simulated hour. Offline only: Max's own js handling is not covered.

Run:  tests/run.sh -q tests/modules/f_lfo/test_lfo_engine.py
"""
import os
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
node = shutil.which("node")
if node is None:
    print("SKIP: node not found; the f_lfo engine check was not run")
    sys.exit(0)
r = subprocess.run([node, os.path.join(HERE, "lfo_engine_check.js")], capture_output=True, text=True)
sys.stdout.write(r.stdout)
sys.stderr.write(r.stderr)
if r.returncode != 0 or "ok" not in r.stdout:
    print("FAIL: f_lfo engine check")
    sys.exit(1)
print("PASS: f_lfo engine check")
