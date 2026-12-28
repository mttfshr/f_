#!/bin/bash
# Run bench tests (tests/**/bench_*.py) against the live Max test bench.
# Needs Max running. tests/bench/bench.maxpat must be open (benchclient.reopen()
# opens it) for every file except the module-bench files, bench_modules and
# bench_fluid_module, which open tests/bench/bench_module.maxpat themselves
# (close Vsynth performance patches first). Math-only tests: tests/run.sh.
#
#   tests/bench.sh                 regression set (DEFAULT below), slow tests skipped
#   tests/bench.sh --changed       only the files whose inputs changed since their last green run
#   tests/bench.sh --slow          the same files, plus their @slow tests
#   tests/bench.sh --all           every bench_*.py, slow tests included
#   tests/bench.sh --list          print what would run, then exit (no Max needed)
#   tests/bench.sh tests/toolchain/bench_control.py   just the named files
#   tests/bench.sh -q tests/contracts/bench_modules.py   the contract bench, scoped by default to the modules
#                                  with uncommitted changes (a package/patchers/<m>.maxpat or src/<m>/ in `git status`);
#                                  nothing changed = nothing runs. Other scopes: BENCH_MODULES=f_a,f_b (named),
#                                  --all-modules (every module). A run with no file named (the regression set) and
#                                  --all always cover every module. A scoped run records only its modules as green.
#   BENCH_LOG=path                 write the log there instead of tests/logs/<timestamp>-bench.log
#   MAX_APP=/path/Max.app          the Max install (default /Applications/Max.app)
#
# Every run writes tests/logs/<timestamp>-bench.log (tests/_log.sh; `tests/logs/latest-bench` is the newest):
# full output plus a header with Max version, git SHA, dirty flag and flags. Before each file that uses
# the codebox bench, `tests/lib/benchclient.py health` probes it with a codebox whose answer is new each time and
# reopens it if the answer is a stale image (a wedged bench, or one opened from another checkout, returns stale
# frames with no error).
#
# Each run ends with a table of where the time went, per file: wall clock, reopens, jobs, time inside Max (in the
# log; only the wall clock on screen with -q). `python3 tests/lib/benchtimes.py report [RUN_ID]` prints it again.
#
# --changed (tests/lib/benchdeps.py): a file whose Python imports, data files and
# environment (Max and Vsynth versions) equal those of its last green run is
# skipped, with the reason printed; bench_modules runs only the modules whose
# patcher changed. Without --changed everything selected runs, and every file that
# passes is recorded, so a plain run seeds the record. Not covered: GPU driver,
# macOS, what else is open in Max, so run without --changed before a release.
#
# Slow tests (harness.slow) are marked where they live and listed by name in each
# file's output when skipped; at the moment: bench_fluid T021 (cost, ~45 s) and
# T022 (soak, ~190 s).
#
# Not in the regression set, on purpose: bench_perf.py (fps-based checks that
# can fail on a busy machine without a regression) and bench_fluid_probes.py
# (Phase 0 record of bench-verified facts, not a gate for shipped modules).
cd "$(dirname "$0")/.." || exit 1
. tests/_log.sh

# The regression set is every bench file declaring GROUP = "regression" (run order: ORDER); see
# `python3 tests/lib/benchdeps.py list --group regression`. Groups: regression | record | perf.

USER_BM="${BENCH_MODULES:-}"    # a caller-set module list for the contract bench
ALL=0; LIST=0; SLOW=0; CHANGED=0; QUIET=0; ALLMODS=0; FILES=()
for a in "$@"; do
  case "$a" in
    --all)     ALL=1; SLOW=1 ;;
    --slow)    SLOW=1 ;;
    --changed) CHANGED=1 ;;
    --all-modules) ALLMODS=1 ;;
    --list)    LIST=1 ;;
    -q|--quiet) QUIET=1; export TEST_QUIET=1 ;;   # one line per file; the full output still goes to the log
    *)         FILES+=("$a") ;;
  esac
done
if [ "$SLOW" -eq 1 ]; then export BENCH_SLOW=1; fi
EXPLICIT=${#FILES[@]}           # files named on the command line
if [ ${#FILES[@]} -eq 0 ]; then
  if [ "$ALL" -eq 1 ]; then
    GROUP_ARGS=()
  else
    GROUP_ARGS=(--group regression)
  fi
  while IFS= read -r f; do [ -n "$f" ] && FILES+=("$f"); done < <(python3 tests/lib/benchdeps.py list "${GROUP_ARGS[@]}")
fi

# --changed: keep only what needs to run; MODS[i] is a comma list of modules for
# FILES[i] (bench_modules only), or "-".
MODS=()
if [ "$CHANGED" -eq 1 ]; then
  PLAN_ARGS=(); if [ "$SLOW" -eq 1 ]; then PLAN_ARGS+=(--slow); fi
  PLAN_ERR=$(mktemp "${TMPDIR:-/tmp}/benchplan.XXXXXX")
  PLAN=$(python3 tests/lib/benchdeps.py plan "${PLAN_ARGS[@]}" "${FILES[@]}" 2>"$PLAN_ERR") || { cat "$PLAN_ERR" >&2; rm -f "$PLAN_ERR"; exit 3; }
  if [ "$QUIET" -eq 1 ]; then
    n=$(grep -c '^skip ' "$PLAN_ERR"); [ "$n" -gt 0 ] && echo "skipped $n unchanged bench files (green on record)"
    grep -v '^skip ' "$PLAN_ERR" >&2
  else
    cat "$PLAN_ERR" >&2
  fi
  rm -f "$PLAN_ERR"
  FILES=()
  while IFS=$'\t' read -r f m; do
    if [ -n "$f" ]; then FILES+=("$f"); MODS+=("$m"); fi
  done <<< "$PLAN"
  if [ ${#FILES[@]} -eq 0 ]; then
    echo "nothing to run: every selected bench file is unchanged since its last green run" \
         "(tests/bench.sh without --changed runs everything)"
    exit 0
  fi
fi
# The contract bench named on the command line is scoped, unless the caller asked for every module: the modules
# in BENCH_MODULES, else the ones with uncommitted changes (benchdeps.py dirty-modules). MODS[i] carries the scope to
# the run and to the green record (a scoped run must not mark the other modules tested).
if [ "$CHANGED" -eq 0 ] && [ "$EXPLICIT" -gt 0 ]; then
  KEEP=(); KEEPM=()
  for idx in "${!FILES[@]}"; do
    f="${FILES[$idx]}"; m="-"
    case "$f" in
      */bench_modules.py|bench_modules.py)
        if [ "$ALLMODS" -eq 1 ] || [ "$USER_BM" = "all" ]; then m="-"
        elif [ -n "$USER_BM" ]; then m="$USER_BM"
        else
          m=$(python3 tests/lib/benchdeps.py dirty-modules)
          if [ -z "$m" ]; then
            echo "$f: no module has uncommitted changes, nothing to run (--all-modules runs every module, BENCH_MODULES=f_name one)"
            continue
          fi
          echo "$f: scoped to the modules with uncommitted changes: $m (--all-modules runs every module)"
        fi ;;
    esac
    KEEP+=("$f"); KEEPM+=("$m")
  done
  FILES=("${KEEP[@]}"); MODS=("${KEEPM[@]}")
  if [ ${#FILES[@]} -eq 0 ]; then exit 0; fi
fi
if [ "$LIST" -eq 1 ]; then printf '%s\n' "${FILES[@]}"; exit 0; fi

# The codebox bench (bench.maxpat) must be open for every file except the two
# module-bench files, which open their own bench; with only those selected there
# is nothing to require.
needs_codebox() {
  case "$1" in
    */bench_modules.py|*/bench_two_copies.py|*/bench_fluid_module.py|*/bench_caustic_sheets.py|*/bench_jam_module.py|*/bench_slip_module.py|*/bench_firefly_module.py|*/bench_vf_seeds_module.py|*/bench_sirds_module.py|*/bench_sirds_module_cost.py|*/bench_crossover_module_cost.py|*/probe_module_cost_control.py|bench_modules.py|bench_fluid_module.py|bench_caustic_sheets.py|bench_crossover_module_cost.py) return 1 ;;
  esac
  return 0
}
NEEDS_CODEBOX=0
for f in "${FILES[@]}"; do
  if needs_codebox "$f"; then NEEDS_CODEBOX=1; fi
done

PY=(uv run --no-project --with numpy python3)
if [ "$NEEDS_CODEBOX" -eq 1 ] && \
   ! "${PY[@]}" -c "import sys; import benchclient; sys.exit(0 if benchclient.ping() else 1)"; then
  echo "bench not reachable -- open Max and tests/bench/bench.maxpat (no /pong on UDP 7472)"
  exit 2
fi
# full output (incl. tracebacks) always kept, even if the caller filters it
mkdir -p tests/jobs
log_open bench "${*:-none}"          # sets LOG; first line = Max version, git SHA, dirty flag, flags
if [ "$QUIET" -eq 1 ]; then export TEST_FULL_LOG="$LOG"; fi    # quiet on screen, complete in the log
status=0
i=0
run_start=$(python3 tests/lib/benchtimes.py now)
for f in "${FILES[@]}"; do
  mods="${MODS[$i]:-}"; i=$((i + 1))
  [ "$mods" = "-" ] && mods=""
  # inputs as they are NOW, so an edit made during the run is never recorded as tested
  snap=$(mktemp "${TMPDIR:-/tmp}/benchsnap.XXXXXX")
  python3 tests/lib/benchdeps.py snapshot "$f" > "$snap" 2>/dev/null
  if [ "$QUIET" -eq 1 ]; then echo "=== $f${mods:+ (modules: $mods)}" >> "$LOG"
  else echo "=== $f${mods:+ (modules: $mods)}" | tee -a "$LOG"; fi
  if [ -n "$mods" ]; then export BENCH_MODULES="$mods"; else unset BENCH_MODULES; fi
  file_start=$(python3 tests/lib/benchtimes.py now)
  if needs_codebox "$f"; then          # a wedged or foreign bench returns stale images with no error: probe, reopen if needed
    hout=$("${PY[@]}" tests/lib/benchclient.py health 2>&1); hrc=$?
    [ -n "$hout" ] && { echo "$hout"; echo "$hout" >> "$LOG"; }
    if [ "$hrc" -ne 0 ]; then
      echo "bench unhealthy before $f: not run" | tee -a "$LOG"
      status=1; python3 tests/lib/benchdeps.py forget "$f"; rm -f "$snap"; continue
    fi
  fi
  "${PY[@]}" "$f" 2>&1 | tee -a "$LOG"
  rc="${PIPESTATUS[0]}"
  python3 tests/lib/benchtimes.py file "$f" "$file_start"
  if [ "$rc" -eq 0 ]; then
    REC_ARGS=(--snapshot "$snap")
    if [ "$SLOW" -eq 1 ]; then REC_ARGS+=(--slow); fi
    if [ -n "$mods" ]; then REC_ARGS+=(--modules "$mods"); fi
    python3 tests/lib/benchdeps.py record "$f" "${REC_ARGS[@]}"
  else
    status=1
    python3 tests/lib/benchdeps.py forget "$f"
  fi
  rm -f "$snap"
done
unset BENCH_MODULES
# where the time went (tests/lib/benchtimes.py), in the log; on screen unless -q
times=$(python3 tests/lib/benchtimes.py report "$TEST_RUN_ID"; echo "run wall clock: $(echo "$(python3 tests/lib/benchtimes.py now) - $run_start" | bc) s")
echo "$times" >> "$LOG"
if [ "$QUIET" -eq 1 ]; then echo "$times" | tail -1; else echo "$times"; fi
# An all-green run leaves nothing in flight and nothing to debug: shrink tests/jobs/ (job dirs hold ~4 MB captures each, ~1 GB at the
# in-run cap). A failed run keeps them. benchclient.JOBS_KEEP_AFTER_RUN says how many stay.
if [ "$status" -eq 0 ]; then
  pruned=$("${PY[@]}" -c "import sys; import benchclient as b; print(b.prune_jobs_after_run())" 2>/dev/null)
  if [ -n "$pruned" ] && [ "$pruned" != "0" ]; then echo "bench: pruned $pruned job dirs from tests/jobs/ (all green)"; fi
fi
if [ "$QUIET" -eq 1 ]; then
  if [ "$status" -eq 0 ]; then echo "bench: all selected files passed"; else echo "bench: FAILED (full log: $LOG)"; fi
fi
exit $status
