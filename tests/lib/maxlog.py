"""Read Max's own log for console lines, warnings included.

Max 9.2.2 writes one line per console message to Max.log as `[YYYY-MM-DD HH:MM:SS.ffffff level] [thread] text`, with
level info, warning or error, and starts a new file at each launch (older ones are Max.1.log to Max.5.log).  Observed
in the logs on this machine (Claude, offline, 2026-12-29); not documented in the userguide or refpages searched, so a
Max update could change it.  The [error] object does not see warnings.

A line carries no patcher name: attribute it by time, or by a marker posted to the console.  Known lines, each with a
reason and a gate, are in tests/records/console_known.json.  F_MAX_LOG_DIR points at another log folder.

Sources
- This machine's Max 9 logs; Max 9.2.2 docs/refpages/max-ref/{console,error,print}.maxref.xml (no mention of the file).
"""
import datetime
import json
import os
import re
from pathlib import Path

KNOWN_PATH = Path(__file__).resolve().parents[1] / "records" / "console_known.json"
PROBLEM_LEVELS = ("warning", "error", "critical")
_LINE = re.compile(r"\[(\d{4}-\d\d-\d\d \d\d:\d\d:\d\d\.\d+) (\w+)\] \[\d+\] ?(.*)")
_NAME = re.compile(r"Max(\.\d+)?\.log$")


def log_dir():
    return Path(os.environ.get("F_MAX_LOG_DIR") or
                Path.home() / "Library" / "Application Support" / "Cycling '74" / "Max 9" / "Logs")


def clean(text):
    """A log message as it is stored and compared: no home folder (the records are committed)."""
    return text.replace(str(Path.home()), "~").strip()


def read(since, until=None, directory=None):
    """[(epoch seconds, level, text)] between two times, oldest first, across rotated logs.  None if there is no log."""
    directory = Path(directory) if directory else log_dir()
    files = [p for p in directory.glob("Max*.log") if _NAME.match(p.name)] if directory.is_dir() else []
    if not files:
        return None
    out = []
    for path in files:
        if path.stat().st_mtime < since - 1:
            continue
        for line in path.read_text(encoding="utf-8", errors="replace").splitlines():
            m = _LINE.match(line)
            if not m:
                continue
            t = datetime.datetime.strptime(m[1], "%Y-%m-%d %H:%M:%S.%f").timestamp()
            if t >= since and (until is None or t <= until):
                out.append((t, m[2], clean(m[3])))
    return sorted(out, key=lambda x: x[0])


def after_marker(lines, marker):
    """(lines after the last one containing `marker`, True), or (all lines, False) if it is not there."""
    for i in range(len(lines) - 1, -1, -1):
        if marker in lines[i][2]:
            return lines[i + 1:], True
    return lines, False


def problems(lines):
    """{(level, text): count} of the warnings and errors, in first-seen order."""
    counts = {}
    for _, level, text in lines:
        if level in PROBLEM_LEVELS:
            counts[(level, text)] = counts.get((level, text), 0) + 1
    return counts


def load_known(path=KNOWN_PATH):
    path = Path(path)
    return json.loads(path.read_text())["lines"] if path.exists() else []


def known_entry(known, level, text, module=None):
    """The entry that covers this line, or None.  An entry limited to some modules needs `module` to be one of them."""
    for e in known:
        if e["level"] == level and re.search(e["pattern"], text) and (e["modules"] == "*" or module in e["modules"]):
            return e
    return None
