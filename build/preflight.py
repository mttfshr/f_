#!/usr/bin/env python3
"""
preflight.py -- Part 1 of the module-preflight checklist as one command (.specify/preflight/, T011 skeleton).

    build/py.sh build/preflight.py f_name [--json]

One module per run; more than one name is refused (the skill's one-module-at-a-time rule).  Static and
read-only: nothing here runs Max, a bench or a test, and nothing calls an LLM.

Report: one line per check,

    ok | RED | exempt | owed   <check>   <detail>   [source: <file or command the answer came from>]

  ok      the check ran and passed
  RED     the check ran and failed (fix it, or exempt it with a reason and a gate)
  exempt  a failure covered by an exemption with a reason and a gate (data, added in T013)
  owed    cannot be done here (a bench step, a live look); someone else owes it

Exit status: 0 no RED, 1 at least one RED, 2 usage error (no module, several, or an unknown module).

SKELETON: the registry CHECKS holds only `patcher`, which proves the module is a shipped patcher.  T012 adds
drift, contracts, registration, README row, doc exists, helpfile fit and bypass; T013 adds exemptions.
"""
import argparse
import json
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
PATCHERS_DIR = REPO_ROOT / "package" / "patchers"

STATUSES = ("ok", "RED", "exempt", "owed")


class Result:
    """One report line. `source` says which file or command the status came from (the Claims rule)."""

    def __init__(self, check, status, detail, source):
        if status not in STATUSES:
            raise ValueError(f"status {status!r} is not one of {STATUSES}")
        if not source:
            raise ValueError(f"check {check!r}: every line needs a source")
        self.check, self.status, self.detail, self.source = check, status, detail, source

    def as_dict(self):
        return {"check": self.check, "status": self.status, "detail": self.detail, "source": self.source}

    def line(self):
        detail = f"  {self.detail}" if self.detail else ""
        return f"{self.status:<6} {self.check:<12}{detail}  [source: {self.source}]"


def rel(path):
    try:
        return str(Path(path).relative_to(REPO_ROOT))
    except ValueError:
        return str(path)


def check_patcher(module, ctx):
    path = ctx["patchers_dir"] / f"{module}.maxpat"
    if path.exists():
        return [Result("patcher", "ok", "shipped patcher exists", rel(path))]
    return [Result("patcher", "RED", "no shipped patcher", rel(path))]


# Each check is fn(module, ctx) -> [Result].  ctx carries paths so tests can point at synthetic trees.
CHECKS = [check_patcher]


def run_checks(module, ctx=None):
    ctx = ctx or {"patchers_dir": PATCHERS_DIR}
    results = []
    for fn in CHECKS:
        results.extend(fn(module, ctx))
    return results


def exit_code(results):
    return 1 if any(r.status == "RED" for r in results) else 0


def render_text(module, results):
    counts = {s: sum(r.status == s for r in results) for s in STATUSES}
    head = f"preflight {module}: " + ", ".join(f"{counts[s]} {s}" for s in STATUSES)
    return "\n".join([head] + [r.line() for r in results])


def render_json(module, results):
    return json.dumps({"module": module, "exit": exit_code(results), "results": [r.as_dict() for r in results]},
                      indent=2)


def main(argv, ctx=None):
    ap = argparse.ArgumentParser(prog="preflight.py", description="Part 1 readiness report for ONE f_ module.")
    ap.add_argument("modules", nargs="*", help="module name, e.g. f_halftone")
    ap.add_argument("--json", action="store_true", help="machine-readable report")
    args = ap.parse_args(argv)
    if len(args.modules) != 1:
        print("preflight takes exactly one module name (no batch mode, by design)", file=sys.stderr)
        return 2
    module = args.modules[0]
    if module.endswith(".maxpat"):
        module = module[:-len(".maxpat")]
    ctx = ctx or {"patchers_dir": PATCHERS_DIR}
    if not module.startswith("f_") or not (ctx["patchers_dir"] / f"{module}.maxpat").exists():
        print(f"unknown module {module!r}: expected a shipped f_ patcher in {rel(ctx['patchers_dir'])}",
              file=sys.stderr)
        return 2
    results = run_checks(module, ctx)
    print(render_json(module, results) if args.json else render_text(module, results))
    return exit_code(results)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
