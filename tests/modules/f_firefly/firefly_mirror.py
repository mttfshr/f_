"""Mirror of package/javascript/f_firefly.js: the rule of .specify/stable/f_firefly/spike/nudge_guard.py (rungdt with rung's nudge),
in plain Python, taking the same ops as firefly_check.js. stats() is the spike's grouped measure."""
import math
import numpy as np

N, B, E = 8, 3.0, math.exp(3.0) - 1
ORDERS = {8: [5, 0, 1, 4, 2, 6, 3, 7], 12: [8, 11, 4, 7, 5, 0, 1, 9, 2, 10, 6, 3],
          16: [1, 12, 7, 10, 14, 4, 5, 8, 0, 9, 2, 13, 11, 6, 3, 15]}


def run(ops):
    """returns [(tick index, [clocks that fired])] for the ticks on which any did. `clocks` is only taken before `phases`."""
    global N
    N = 8
    S = dict(rate=1.0, spread=.5, coupling=.3, balance=1.0, bypass=0)
    p, debt = [0.0] * N, [0.0] * N
    t, last, kick, n, out = 1000000.0, None, 0.0, 0, []
    for op in ops:
        if op[0] == "msg":
            name, a = op[1], op[2:]
            if name == "clocks": N = a[0]; p, debt = [0.0] * N, [0.0] * N
            elif name == "phases": p, debt, last = list(a), [0.0] * N, None
            elif name == "nudge": kick = max(kick, a[0] if a else .1)
            elif name == "bypass":
                S["bypass"] = a[0]
                if a[0]: last, kick = None, 0.0
            else: S[name] = a[0]
            continue
        for _ in range(op[2] if len(op) > 2 else 1):
            t += op[1]; i_tick = n; n += 1
            if S["bypass"]: continue
            dt = 0.0 if last is None else min(max(t - last, 0), 250) / 1000
            last = t
            k = max(1, math.ceil(dt * 60 - 1e-9))
            freq = [S["rate"] * math.exp(.5 * S["spread"] * (-1 + 2 * ORDERS[N][i] / (N - 1))) for i in range(N)]
            fired = set()
            for s in range(k):
                step(p, debt, freq, dt / k, kick if s == 0 else 0.0, S["coupling"], S["balance"], fired)
            kick = 0.0
            if fired: out.append((i_tick, sorted(fired)))
    return out


def step(p, debt, freq, h, nudge, eps, bal, fired):
    N = len(p)                                                  # so a caller with 12 or 16 need not set the module's
    here, q = [False] * N, []
    for i in range(N):
        p[i] += freq[i] * h
        if nudge > 0 and p[i] < 1: p[i] = (math.exp(B * (math.log(1 + E * p[i]) / B + nudge)) - 1) / E
        if p[i] >= 1: here[i] = True; q.append(i)
    for i in q:                                                 # q grows while it is walked
        fired.add(i)
        for j in range(N):
            if here[j] or j == i: continue
            near = min((i - j) % N, (j - i) % N) == 1
            w = eps / 2 if near else -eps * bal / (N - 3)
            new = (math.exp(B * max(math.log(1 + E * p[j]) / B + w, 0.0)) - 1) / E
            if new < p[j]: new = max(new, p[j] - max(2.0 - debt[j], 0.0)); debt[j] += p[j] - new
            p[j] = new
            if p[j] >= 1: here[j] = True; q.append(j)
    everyone = len(q) == N
    for i in range(N):
        if here[i]:
            p[i] = min(max(p[i] - 1, 0.0), freq[i] * h) + (.1 * min(bal, 1.0) * ((5 * i) % N) / (N - 1) if everyone else 0.0)
            debt[i] = 0.0


def stats(frames, fps, t0, t1, rate=1.0, spread=.5, tol=.05):
    """as stats() of nudge_guard.py: neighbors and far clocks landing together, all eight, link changes per 10 s, longest silence in own periods"""
    T = [np.array([f / fps for f, c in frames if i in c and t0 < f / fps < t1]) for i in range(N)]
    f = [rate * math.exp(.5 * spread * (-1 + 2 * ORDERS[N][i] / (N - 1))) for i in range(N)]
    if min(len(x) for x in T) < 3: return dict(near=0.0, far=0.0, all=0.0, flips=0.0, long=99.0)

    def tog(i, j):
        k = np.searchsorted(T[j], T[i]); m = len(T[j]) - 1
        return np.minimum(np.abs(T[i] - T[j][np.clip(k, 0, m)]), np.abs(T[i] - T[j][np.clip(k - 1, 0, m)])) < tol

    near = [tog(i, (i + 1) % N) for i in range(N)]; flips = 0
    for s in near:
        m = (np.r_[s[:1], s[:-1]].astype(int) + s + np.r_[s[1:], s[-1:]]) >= 2
        flips += np.abs(np.diff(m.astype(int))).sum()
    return dict(near=float(np.mean([s.mean() for s in near])),
                far=float(np.mean([tog(i, (i + d) % N).mean() for i in range(N) for d in (3, 4)])),
                all=float(np.mean(np.all([tog(0, j) for j in range(1, N)], 0))),
                flips=float(flips / (t1 - t0) * 10),
                long=float(max(np.diff(np.r_[x, t1]).max() * v for x, v in zip(T, f))))
