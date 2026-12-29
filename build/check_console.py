#!/usr/bin/env python3
"""Show the warnings and errors Max printed while you looked at something, from Max.log (tests/lib/maxlog.py).

    build/py.sh build/check_console.py --mark          before a look: remember the time
    build/py.sh build/check_console.py                 after it: lines since the mark (else the last 10 minutes)
    build/py.sh build/check_console.py --since 2h      or 90s, 10m, or a time today such as 09:30
    ... --all                                          list the known lines too

Exit status: 0 nothing unknown, 1 unknown lines, 2 no log or bad arguments.  Lines carry no patcher name, so whatever
was open in that time may have printed them.
"""
import argparse
import datetime
import re
import sys
import time
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[1]
sys.path.append(str(REPO_ROOT / "tests" / "lib"))
import maxlog   # noqa: E402

MARK = REPO_ROOT / "tests" / "logs" / "console_mark"


def parse_since(text, now):
    """Epoch seconds for `90s`, `10m`, `2h` ago, or `HH:MM` today.  ValueError otherwise."""
    m = re.fullmatch(r"(\d+)([smh])", text)
    if m:
        return now - int(m[1]) * {"s": 1, "m": 60, "h": 3600}[m[2]]
    t = datetime.datetime.strptime(text, "%H:%M").time()
    return datetime.datetime.combine(datetime.date.fromtimestamp(now), t).timestamp()


def main(argv=None, mark=MARK):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    g = ap.add_mutually_exclusive_group()
    g.add_argument("--mark", action="store_true")
    g.add_argument("--since")
    ap.add_argument("--all", action="store_true")
    args = ap.parse_args(argv)
    now = time.time()
    if args.mark:
        mark.parent.mkdir(parents=True, exist_ok=True)
        mark.write_text(str(now))
        print("marked: open what you want to look at, then run this again without --mark")
        return 0
    try:
        since = parse_since(args.since, now) if args.since else \
            float(mark.read_text()) if mark.exists() else now - 600
    except ValueError:
        ap.error(f"--since {args.since!r}: use 90s, 10m, 2h or HH:MM")
    lines = maxlog.read(since)
    if lines is None:
        print(f"no Max log in {maxlog.log_dir()}")
        return 2
    known = maxlog.load_known()
    unknown, accepted = [], []
    for (level, text), n in maxlog.problems(lines).items():
        e = maxlog.known_entry(known, level, text)
        (accepted if e else unknown).append((level, text, n, e))
    print(f"since {datetime.datetime.fromtimestamp(since):%Y-%m-%d %H:%M:%S}: {len(unknown)} unknown, "
          f"{len(accepted)} known distinct line(s)")
    for level, text, n, _ in unknown:
        print(f"  {level:<8} x{n:<4} {text}")
    if args.all:
        for level, text, n, e in accepted:
            print(f"  known    x{n:<4} {text}  ({e['gate']}: {e['reason']})")
    return 1 if unknown else 0


if __name__ == "__main__":
    sys.exit(main())
