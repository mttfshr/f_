"""Planning checks 4, f_frost, 2026-12-22, Claude, offline: the planned default (270 cells high) for five minutes, unconnected, on a still picture, and with no new seeds. Final core."""
from frost_core import *
def run(name, pic, **k):
    ice, ch = [], []
    for t, m, w in sim(pic, 300, 270, **k):
        n = round(t * 30); ice.append(float((m.s >= 1).mean()))
        if n % 1800 == 1784: prev = m.s >= 1
        if n % 1800 == 1799: ch.append(round(100 * float((prev != (m.s >= 1)).mean()), 2)); gap = round(100 * float((m.s[w < -.02] < 1).mean()))
    print(f"{name}: ice {100 * min(ice[300:]):.0f} to {100 * max(ice[300:]):.0f}%, last {100 * ice[-1]:.0f}%; cells changed in half a second, each minute {ch}%; gaps in the cold part at 5 min {gap}%; finite {np.isfinite(m.s).all()}", flush=True)
a = clip_frames()[75]
run("BARE 270", lambda t: spots(t, 16 / 9)); run("BARE 270, no new seeds", lambda t: spots(t, 16 / 9), seeds=0); run("STILL 270", lambda t: a)
