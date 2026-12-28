"""Writes package/javascript/f_attractor_tables.json, which f_attractor.js reads: the numbers f_attractor's gen~ holds in Data, for all three circuits (tasks.md T009; plan P-3).
Measured offline by tests/modules/attractor/attractor_mirror.py, measure(). A second run gives the same file.

Per circuit, over the dial (401 places): number (the circuit's own number), rate (cycles per unit of circuit time), gain_l, gain_r, peak (the settled
peak; the limiter's ceiling is 1.15 times it). settled (41 places): x, y, z, DC left, DC right, to start a circuit from.

Run from the repo root (about a minute):
  PYTHONDONTWRITEBYTECODE=1 uv run --no-project --with numpy --with numba python3 src/f_attractor/tables.py
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "../../tests/modules/attractor"))
import attractor_mirror as m

KEYS = ("number", "rate", "gain_l", "gain_r", "peak")


def build():
    T, ST = m.measure()
    r = lambda v: float(f"{v:.8g}")
    return {c: dict({key: [r(v) for v in T[k, q]] for q, key in enumerate(KEYS)}, settled=[[r(v) for v in row] for row in ST[k]])
            for k, c in enumerate(m.NAMES)}


def text(tables):
    return json.dumps(tables, separators=(",", ":"), sort_keys=True) + "\n"


if __name__ == "__main__":
    with open(m.TABLES_PATH, "w") as f:
        f.write(text(build()))
    print("wrote", os.path.normpath(m.TABLES_PATH))
