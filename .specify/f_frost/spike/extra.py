"""Planning checks 3, f_frost, 2026-12-22, Claude, offline: what Vapor and Fill do to one crystal, and flicker on the melting rim. Writes vapor_fill.png."""
import os
from frost_core import *
from PIL import Image, ImageDraw
STILLS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../scratch/experiments/picture_materials/frost_plan")  # local, gitignored
def one(beta, gamma, high=150):
    gw, gh = grid(high, 1); m = Frost(gw, gh, start=0, seeds=0, beta=beta, gamma=gamma); m.s[gh // 2, gw // 2] = 1; n = 0; x, y = centers(gw, gh); r = np.hypot(x - .5, y - .5)
    while n < 4000 and r[m.s >= 1].max() < .46: m.run(10); n += 10
    ice = (m.s >= 1).astype(np.float32); R = r[ice > 0].max(); return np.clip((look(ice, gw, gh, 240, 240, "soft", H=240) - .5) * 1.6 + .5, 0, 1), n, 100 * float(ice[r < R].mean())
rows = []; txt = []
for g in (0., .0005, .0015, .005, .02):
    row = []
    for b in (.2, .3, .4, .45, .55, .7, .9): im, n, f = one(b, g); row.append(.7 * im); txt.append((len(row) - 1, len(rows), f"vapor {b} fill {g}")); print(f"ONE vapor {b} fill {g}: {n} steps to cross, {f:.0f}% ice inside its circle")
    rows.append(np.hstack(row))
im = Image.fromarray((255 * np.vstack(rows)).astype(np.uint8)); d = ImageDraw.Draw(im)
for c, r, s in txt: d.text((c * 240 + 4, r * 240 + 2), s, fill=255)
im.save(f"{STILLS}/vapor_fill.png")
# rim: cells that freeze and melt again within a second, per second, in the last 10 s of a 60 s run with nothing patched
for t, m, w in sim(lambda t: spots(t, 16 / 9), 60, 270):
    i = m.s >= 1
    if t < 50: last = np.full(i.shape, -9.); n = 0
    else: n += int((~i & pre & (t - last < 1)).sum()); last = np.where(i & ~pre, t, last)
    pre = i
print(f"RIM cells frozen for under a second: {n / 10:.0f} per second of {i.size}")
