"""test_pendulum_lfo_engine.py -- tier-1 check of the f_pendulum_lfo engine (tasks.md T010 to T017): runs pendulum_lfo_check.js under Node with a Max-js shim
and a fake clock, against golden.json (float64 values from tests/modules/pendulum_field/pf_mirror.py, written by gen_golden.py).

Covers: one float and one list per tick, the dt clamp and the accumulator, the integrator against the oracle, energy drift, the speed clamp, the four sources
and the map, the speed encoding, the window and bipolar, restart, theta and energy and the readback, enable and bypass, the display messages, bad messages,
and the twin pair (two engines). Offline only: Max's own js handling is not covered.

Run:  tests/run.sh -q tests/modules/f_pendulum_lfo/test_pendulum_lfo_engine.py
"""
import os
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
node = shutil.which("node")
if node is None:
    print("SKIP: node not found; the f_pendulum_lfo engine check was not run")
    sys.exit(0)
r = subprocess.run([node, os.path.join(HERE, "pendulum_lfo_check.js")], capture_output=True, text=True)
sys.stdout.write(r.stdout)
sys.stderr.write(r.stderr)
if r.returncode != 0 or "ok" not in r.stdout:
    print("FAIL: f_pendulum_lfo engine check")
    sys.exit(1)
print("PASS: f_pendulum_lfo engine check")
