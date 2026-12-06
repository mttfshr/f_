#!/usr/bin/env python3
"""spike_defects_swim.py -- f_singularities T032, offline half: in the f_nematic mirror, do the module's PLUS marks move more than its
MINUS marks? (An active nematic's +1/2 defects self-propel; its -1/2 defects mostly do not.)

    uv run --no-project --with numpy python3 tests/records/spike_defects_swim.py

Offline, CPU, float64 mirror (not the GPU module). Settings: solver 128 x 128, scale 64 (dx 0.5), uniform quench noise seed 3, gamma 0.1,
gradient scheme "fd", dt 0.2, containment each step; 400 steps to settle, then 40 samples per case. Marks come from the SHIPPED convention
(singularities_mirror.detect on the packed outlet). Each mark is matched to its mutual nearest neighbor of the same sign one interval
later (periodic, within 6 cells); the mean displacement over the interval is the speed. Cases: zeta 2 with 1 and 2 steps, zeta 1 with 2 steps.
Longer intervals (5 to 25 steps) were tried first and are NOT usable: matching falls to 4 to 40 percent and says nothing.
Result 2026-11-28 (Claude offline): PLUS about 7 to 8 cells per time unit against MINUS about 3 at zeta 2; 4.8 against 2.2 at zeta 1.
"""
import sys
sys.path.insert(0, "/Users/matt/Github/f_/tests/modules/nematic"); sys.path.insert(0, "/Users/matt/Github/f_/tests/modules/singularities"); sys.path.insert(0, "/Users/matt/Github/f_/tests/lib")
import numpy as np
import nematic_mirror as nm
import singularities_mirror as dm
F32 = np.float32
N = 128
def marks(q):
    packed = nm.encode_outlets(q)[1].astype(F32)
    p, m = dm.detect(packed)
    return np.argwhere(p), np.argwhere(m)
def pd(a, b):
    d = a[:, None, :] - b[None, :, :]
    d = (d + N // 2) % N - N // 2
    return np.sqrt((d ** 2).sum(-1))
def displacement(a, b, maxr=6.0):
    """Mutual nearest neighbors within maxr: returns their periodic distances."""
    if len(a) == 0 or len(b) == 0:
        return np.array([])
    D = pd(a, b)
    ia, ib = D.argmin(1), D.argmin(0)
    out = [D[i, ia[i]] for i in range(len(a)) if ib[ia[i]] == i and D[i, ia[i]] <= maxr]
    return np.array(out)
for zeta, scale, nstep in ((2.0, 64.0, 1), (2.0, 64.0, 2), (1.0, 64.0, 2)):
    sim = nm.Nematic(N, dx=scale / N)
    q = nm.seed_noise(N, 3, shape="uniform")
    dt = nm.dt_eff(0.2, zeta, 0.0)
    for _ in range(400):
        q, _u = sim.step_C(q, dt, zeta, 0.0, "fd"); q = nm.contain(q)
    resP, resM, rateP, rateM = [], [], [], []
    for rep in range(40):
        p0, m0 = marks(q)
        for _ in range(nstep):
            q, _u = sim.step_C(q, dt, zeta, 0.0, "fd"); q = nm.contain(q)
        p1, m1 = marks(q)
        dp, dmn = displacement(p0, p1), displacement(m0, m1)
        resP.append(dp); resM.append(dmn)
        rateP.append(len(dp) / max(len(p0), 1)); rateM.append(len(dmn) / max(len(m0), 1))
    P, M = np.concatenate(resP), np.concatenate(resM)
    print(f"zeta {zeta}, interval {nstep} steps = {nstep*dt:.1f} time units: "
          f"PLUS mean move {P.mean():.2f} cells (median {np.median(P):.2f}, n {len(P)}, matched {np.mean(rateP):.0%}); "
          f"speed PLUS {P.mean()/(nstep*dt):.1f} vs MINUS {M.mean()/(nstep*dt):.1f} cells per time unit; "
          f"MINUS mean move {M.mean():.2f} cells (median {np.median(M):.2f}, n {len(M)}, matched {np.mean(rateM):.0%})")
