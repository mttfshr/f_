"""tests/lib/maxlog.py and build/check_console.py against a made-up log folder."""
import datetime
import os
import tempfile
from pathlib import Path

import paths as _paths  # noqa: F401
import check_console
import maxlog
from harness import run

T0 = datetime.datetime(2026, 1, 2, 10, 0, 0).timestamp()


def line(seconds, level, text):
    stamp = datetime.datetime.fromtimestamp(T0 + seconds).strftime("%Y-%m-%d %H:%M:%S.%f")
    return f"[{stamp} {level}] [123] {text}\n"


def folder():
    d = Path(tempfile.mkdtemp())
    (d / "Max.1.log").write_text(line(0, "warning", "older launch"))
    (d / "Max.log").write_text(line(10, "info", "f_bench load a") + line(11, "warning", "w")
                               + line(12, "warning", "w") + line(13, "error", f"{Path.home()}/x missing")
                               + "not a log line\n")
    (d / "MaxPlugLib.log").write_text(line(11, "error", "plug"))
    for p in d.iterdir():
        os.utime(p, (T0 + 20, T0 + 20))
    return d


def test_read_spans_rotated_logs_in_order_and_hides_the_home_folder():
    lines = maxlog.read(T0, directory=folder())
    assert [t for _, _, t in lines] == ["older launch", "f_bench load a", "w", "w", "~/x missing"]
    assert [t for _, _, t in maxlog.read(T0 + 11, T0 + 12, folder())] == ["w", "w"]
    assert maxlog.read(T0, directory=tempfile.mkdtemp()) is None


def test_after_marker_and_problem_counts():
    lines = maxlog.read(T0, directory=folder())
    after, marked = maxlog.after_marker(lines, "f_bench load a")
    assert marked and maxlog.problems(after) == {("warning", "w"): 2, ("error", "~/x missing"): 1}
    assert maxlog.after_marker(lines, "f_bench load b") == (lines, False)


def test_known_entry_respects_level_and_module():
    known = [{"pattern": "^w$", "level": "warning", "modules": ["f_a"]}]
    assert maxlog.known_entry(known, "warning", "w", "f_a")
    assert not maxlog.known_entry(known, "warning", "w", "f_b")
    assert not maxlog.known_entry(known, "warning", "w")
    assert not maxlog.known_entry(known, "error", "w", "f_a")


def test_check_console_exit_status():
    now = T0 + 100
    assert check_console.parse_since("90s", now) == now - 90
    assert check_console.parse_since("10:00", now) == T0
    mark = Path(tempfile.mkdtemp()) / "mark"
    old = os.environ.get("F_MAX_LOG_DIR")
    os.environ["F_MAX_LOG_DIR"] = str(folder())
    try:
        mark.write_text(str(T0))
        assert check_console.main([], mark) == 1
        mark.write_text(str(T0 + 15))
        assert check_console.main([], mark) == 0
    finally:
        os.environ.pop("F_MAX_LOG_DIR")
        if old is not None:
            os.environ["F_MAX_LOG_DIR"] = old


if __name__ == "__main__":
    import sys
    sys.exit(run(globals()))
