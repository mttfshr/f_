"""
benchtimes.py -- where a bench run's time goes. benchclient records each job and each bench reopen, tests/bench.sh each
file, as one JSON line in tests/.state/job_times.jsonl (gitignored). Like checkhist, it records only when a runner set
TEST_RUN_ID, and it never raises: timing must not fail or change a run. Stdlib only.

    python3 tests/lib/benchtimes.py report [RUN_ID]   per file: wall clock, reopens, jobs, time inside Max (newest run)
    python3 tests/lib/benchtimes.py now               seconds since the epoch, with decimals (bench.sh)
    python3 tests/lib/benchtimes.py file PATH START   record a bench file that began at START and ends now
"""
import json
import os
import sys
import time
from pathlib import Path

DEFAULT = Path(__file__).resolve().parent.parent / ".state" / "job_times.jsonl"


def path():
    return Path(os.environ.get("TEST_TIMES_FILE") or DEFAULT)


def record(kind, file=None, **fields):
    run = os.environ.get("TEST_RUN_ID")
    if not run:
        return
    try:
        if file is None:
            file = sys.argv[0]
        row = {"run": run, "kind": kind, "file": os.path.basename(file), **fields}
        p = path()
        p.parent.mkdir(parents=True, exist_ok=True)
        with open(p, "a") as f:
            f.write(json.dumps(row) + "\n")
    except Exception:
        pass


def load(p=None):
    rows = []
    try:
        with open(p or path()) as f:
            for line in f:
                try:
                    rows.append(json.loads(line))
                except ValueError:
                    pass
    except OSError:
        pass
    return rows


def summarize(rows):
    """{file: totals} in order of first appearance. A file named `benchclient.py` is bench.sh's health probe."""
    out = {}
    for r in rows:
        t = out.setdefault(r["file"], {"wall": 0.0, "reopens": 0, "reopen_s": 0.0, "jobs": 0, "job_s": 0.0,
                                       "max_s": 0.0, "mb": 0.0})
        if r["kind"] == "file":
            t["wall"] += r["s"]
        elif r["kind"] == "reopen":
            t["reopens"] += 1
            t["reopen_s"] += r["s"]
        elif r["kind"] == "job":
            t["jobs"] += 1
            t["job_s"] += r["s"]
            t["max_s"] += (r.get("max_ms") or 0) / 1000.0
            t["mb"] += r.get("mb") or 0
    return out


def report(run=None, p=None):
    rows = load(p)
    if not rows:
        return "no timings recorded yet"
    run = run or rows[-1]["run"]
    totals = summarize([r for r in rows if r["run"] == run])
    head = f"{'file':34s} {'wall s':>8s} {'reopens':>7s} {'reopen s':>8s} {'jobs':>5s} {'job s':>7s} {'in Max s':>8s} {'MB':>7s}"
    lines = [f"run {run}", head]
    cols = ("wall", "reopens", "reopen_s", "jobs", "job_s", "max_s", "mb")
    fmt = "{:34s} {wall:8.1f} {reopens:7d} {reopen_s:8.1f} {jobs:5d} {job_s:7.1f} {max_s:8.1f} {mb:7.0f}"
    for name, t in totals.items():
        lines.append(fmt.format(name[:34], **t))
    lines.append(fmt.format("total", **{c: sum(t[c] for t in totals.values()) for c in cols}))
    return "\n".join(lines)


def main(argv):
    cmd = argv[0] if argv else ""
    if cmd == "now":
        print(f"{time.time():.3f}")
    elif cmd == "file" and len(argv) == 3:
        record("file", file=argv[1], s=round(time.time() - float(argv[2]), 3))
    elif cmd == "report":
        print(report(argv[1] if len(argv) > 1 else None))
    else:
        print("usage: benchtimes.py now | file PATH START | report [RUN_ID]")
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
