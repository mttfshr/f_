"""Planning checks for f_frost, 2026-12-22, Claude, offline. Run: uv run --no-project --with numpy --with scipy --with pillow --with numba python3 checks.py [shape grid]"""
import sys, time
from frost_core import *
def shape():
    # one seed in the middle: farthest ice along the six arms, in pixels, at three frame shapes, true hex rows and square rows
    for asp in (16 / 9, 1, 9 / 16):
        gw, gh = grid(360, asp); m = Frost(gw, gh, start=0, seeds=0); j, i = gh // 2, gw // 2; m.s[j, i] = 1; m.run(900); x, y = centers(gw, gh); dx, dy = x - x[j, i], y - y[j, i]; ice = m.s >= 1
        r = np.hypot(dx, dy); an = np.degrees(np.arctan2(dy, dx)) % 360
        arm = [round(1080 * float(r[ice & (np.abs((an - a + 180) % 360 - 180) < 6)].max())) for a in range(0, 360, 60)]; off = [round(1080 * float(r[ice & (np.abs((an - a + 180) % 360 - 180) < 3)].max())) for a in range(30, 360, 60)]
        print(f"SHAPE {asp:.2f} grid {gw}x{gh}: arm length px at 1080 rows {arm}, between arms {off}; with square rows the 60 degree arms would be {round(arm[1] * np.hypot(.5, 1))} against {arm[0]}")
def tip(gw, gh, n=400, **k):
    m = Frost(gw, gh, start=0, seeds=0, **k); m.s[gh // 2, gw // 2] = 1; a = []
    for _ in range(4): m.run(n // 4); a.append(int(np.abs(np.nonzero(m.s[gh // 2] >= 1)[0] - gw // 2).max()))
    return a
def gridtest():
    for n, k in (("as is", {}), ("top up / 4", dict(top=.005))): print("TIP cells after 100..400 steps,", n, tip(700, 400, **k))
    # same picture and same seed points in frame units, grid doubled; coverage in time and pattern size on screen
    for name, c, kw, spf in (("180", 180, {}, 1), ("360 same steps", 360, {}, 1), ("360 twice the steps", 360, {}, 2), ("360 twice, top up/4", 360, dict(top=.005), 2), ("360 four times, top up/4", 360, dict(top=.005), 4), ("540 three times", 540, {}, 3)):
        gw, gh = grid(c, 16 / 9); m = Frost(gw, gh, start=0, seeds=0, **kw); r = np.random.default_rng(5)
        for x, y in r.random((36, 2)): m.s[int(y * gh), int(x * gw)] = 1
        cov = []
        for sec in range(1, 31): m.run(60 * spf); cov.append(float((m.s >= 1).mean()))
        ice = m.s >= 1; e = (ice[:, 1:] != ice[:, :-1]).mean() * gw; half = next((i + 1 for i, v in enumerate(cov) if v > cov[-1] / 2), 0)
        print(f"GRID {name:26} {gw}x{gh}: ice at 2,5,10,30 s {[round(100 * cov[i]) for i in (1, 4, 9, 29)]}%, half of final at {half} s, edges crossed per frame width {e:.0f}, per 100 cells {100 * e / gw:.1f}", flush=True)
def times():
    gw, gh = grid(360, 16 / 9); m = Frost(gw, gh); m.run(2); t = time.time(); m.run(100); print("ms per step offline", 10 * (time.time() - t))
for k in sys.argv[1:] or ["times", "shape", "gridtest"]: globals()[k]()
