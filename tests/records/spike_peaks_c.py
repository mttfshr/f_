#!/usr/bin/env python3
"""Candidate C of ideas/f_peaks_spike.md: peaks of distance-to-edge inside a thresholded region.

    uv run --no-project --with numpy python3 tests/records/spike_peaks_c.py

Offline NumPy. Reuses tests/records/spike_peaks.py (states, labelling, scoring, tie-rule peaks).
Detector C: mask = w > tau; d = erosion depth (repeated erosion, 8-neighbor = chessboard "d8", 4-neighbor =
city-block "d4"; the number of erosion passes = max d, i.e. the GPU pass count); optional blur of d (sigma);
then the half-open 3x3 maximum with prominence p (in distance units) on d, inside the mask only.
Reference: periodic 4-connected components of w > tau (the same level, so the question is only whether the
detector gives one peak per region). Per-step stability on E2 and D2 (last 150 steps).
Output: scratch/experiments/peaks_spike/summary_c.json
"""
import json, os, sys, time
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import spike_peaks as S  # noqa: E402

F32 = S.F32
TAUS = (0.5, 0.75)
VARIANTS = [(k, sg, p) for k in ("d8", "d4") for sg in (0.0, 1.0, 2.0) for p in (0.0, 0.5)]
CONFIGS = ("E2", "D2", "STIR", "D1", "LAB")


def depth(mask, kind):
    sh = S.sh
    nb = ((0, 1), (0, -1), (1, 0), (-1, 0)) + (((1, 1), (1, -1), (-1, 1), (-1, -1)) if kind == "d8" else ())
    cur, d, passes = mask.copy(), np.zeros(mask.shape, F32), 0
    while cur.any():
        d += cur
        keep = cur.copy()
        for dy, dx in nb:
            keep &= sh(cur, dy, dx)
        cur = keep
        passes += 1
    return d, passes


def detect_c(w, tau, kind, sigma, p):
    mask = w > F32(tau)
    d, passes = depth(mask, kind)
    g = S.blur(d, sigma) if sigma > 0 else d
    pk = S.peaks(g.astype(F32), p) & mask
    return pk, passes


def score_c(w, tau, pk, labs):
    lab = labs
    roots = np.unique(lab[lab >= 0])
    inside = pk & (lab >= 0)
    matched = len(np.unique(lab[inside]))
    return {"ref": int(len(roots)), "det": int(pk.sum()), "matched": int(matched),
            "missed": int(len(roots) - matched), "extra": int(inside.sum() - matched), "invented": 0}


def main():
    t0 = time.time()
    out = {"pool": {}, "stab": {}}
    states, steps = {}, {}
    for c in CONFIGS:
        states[c], steps[c] = S.run_ch(c)
    for c in ("E2", "D2"):
        pass
    print("== agreement: threshold tau, depth, optional blur, tie-rule peak (pooled over 5 states) ==")
    print(f"{'cfg':<5}{'tau':>5} {'variant':<14}{'ref':>5}{'det':>5}{'match':>6}{'miss':>5}{'extra':>6}  prec  rec   F1  passes(max)")
    for c in CONFIGS:
        fields = [S.w_of(s) for s in states[c].values()]
        for tau in TAUS:
            labs = [S.label(f > F32(tau)) for f in fields]
            for v in VARIANTS:
                tot, mp = None, 0
                for f, lb in zip(fields, labs):
                    pk, ps = detect_c(f, tau, *v)
                    mp = max(mp, ps)
                    r = score_c(f, tau, pk, lb)
                    tot = r if tot is None else {k: tot[k] + r[k] for k in r}
                p_, c_, f1 = S.pr(tot)
                tag = f"{v[0]} s{v[1]:g} p{v[2]:g}"
                out["pool"][f"{c}|{tau}|{tag}"] = {**tot, "prec": p_, "rec": c_, "f1": f1, "passes": mp}
                if tau == 0.75 or v[1] > 0:
                    print(f"{c:<5}{tau:>5} {tag:<14}{tot['ref']:>5}{tot['det']:>5}{tot['matched']:>6}{tot['missed']:>5}"
                          f"{tot['extra']:>6}  {p_:4.2f} {c_:4.2f} {f1:4.2f}  {mp}")
    print("\n== stability per step (last 150 steps), tau 0.75, reference = components of w > 0.75 ==")
    for c in ("E2", "D2", "STIR", "LAB"):
        fields = [S.w_of(s) for s in steps[c]]
        ref = np.array([S.n_comp(f, F32(0.75)) for f in fields])
        rc = np.diff(ref) != 0
        print(f" {c}: reference mean {ref.mean():.1f}, changes on {int(rc.sum())} of {len(ref) - 1} steps")
        for v in (("d8", 0.0, 0.0), ("d8", 2.0, 0.0), ("d4", 1.0, 0.0), ("d4", 2.0, 0.0)):
            cnt = np.array([int(detect_c(f, 0.75, *v)[0].sum()) for f in fields])
            ch = np.diff(cnt) != 0
            r = {"mean": float(cnt.mean()), "changed": int(ch.sum()), "while_ref_static": int((ch & ~rc).sum()),
                 "ref_changed": int(rc.sum())}
            out["stab"][f"{c}|{v}"] = r
            print(f"    {str(v):<20} mean count {r['mean']:6.1f}, changes {r['changed']:>3}, while the reference holds still "
                  f"{r['while_ref_static']:>3} ({100 * r['while_ref_static'] / (len(ref) - 1):.0f}%)")
    with open(os.path.join(S.OUT, "summary_c.json"), "w") as fh:
        json.dump(out, fh, indent=1)
    print(f"total {time.time() - t0:.0f} s")


if __name__ == "__main__":
    sys.exit(main())
