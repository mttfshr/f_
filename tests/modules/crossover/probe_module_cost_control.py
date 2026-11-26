"""probe_module_cost_control.py -- control for bench_crossover_module_cost.py: the same module-bench frame period for
one-pix modules (f_dynamics, f_vf_resonate) at 1080p, to see what the bench reads for a cheap module. A record.
Run:  tests/bench.sh tests/modules/crossover/probe_module_cost_control.py"""
GROUP = "record"
ORDER = 168
import statistics, sys
import paths as _paths
sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "caustic"))
import numpy as np
import caustic_runner as cr

def main():
    cr.ensure_bench()
    src = np.random.default_rng(1).random((1080, 1920, 4)).astype(np.float32)
    src[..., 3] = 1.0
    for mod, n_out, params in (("f_dynamics.maxpat", 3, [["mode", 0]]), ("f_dynamics.maxpat", 3, [["mode", 0], ["bypass_gate", 1]])):
        s = [cr.period_ms([src], params, mod, n_out=n_out) for _ in range(3)]
        print(f"  1080p {mod} {params}: median {statistics.median(s):7.2f} ms samples {[round(v, 2) for v in s]}", flush=True)

if __name__ == "__main__":
    sys.exit(main())
