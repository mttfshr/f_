"""Long run: cracking with a fixed iteration budget per frame, plus healing."""
import json, numpy as np, core as C
from multiprocessing import Pool
from PIL import Image, ImageDraw
from main import MAIN

FRAMES, ITERS, BATCH, LIFE, CREEP = 1200, 10, 8, 250, 0.02
EVERY = 8

def moving(phase):
    def f(x, y):           # a dark disc going round the frame
        cx, cy = 0.5+0.25*np.cos(2*np.pi*phase), 0.5+0.25*np.sin(2*np.pi*phase)
        return np.where((x-cx)**2+(y-cy)**2 < 0.24**2, 0.0, 1.0)
    return f

def job(a):
    name, mode, n = a
    net = C.Net(n=n, seed=1, picture=moving(0) if mode == "heal_moving" else None, **MAIN)
    R = net.L0.copy(); net.rest = lambda: R
    life = LIFE*net.rng.uniform(0.6, 1.4, net.M)
    shares, sets, frames, breaks_t, heal_t = [], [], [], [], []
    conns = []
    for fr in range(FRAMES):
        s = net.smax*min(1.0, fr/150)          # dry over the first 150 frames, then hold
        target = net.L0*(1-s)
        heal = np.zeros(0, int)
        if mode == "wet" and fr > 150:     # a wet band sweeps down, 400 frames per pass
            y = ((fr-150)/400 % 1.0)*1.3-0.15
            wet = np.abs(net.mid[:, 1]-y) < 0.1
            heal = np.flatnonzero(wet & ~net.alive)
            new = np.flatnonzero(wet)
            net.alive[new] = True
            net.rand_str[heal] = 0.08*net.rng.weibull(12.0, len(heal))
            R[new] = np.linalg.norm(net.X[net.i[new]]-net.X[net.j[new]], axis=1)
        elif mode not in ("noheal", "wet"):
            heal = np.flatnonzero(~net.alive & (net.age > life))
            if len(heal):
                net.alive[heal] = True
                net.rand_str[heal] = 0.08*net.rng.weibull(12.0, len(heal))
                if mode != "naive":            # the gap fills: rest length starts at the present length
                    R[heal] = np.linalg.norm(net.X[net.i[heal]]-net.X[net.j[heal]], axis=1)
                else:
                    R[heal] = target[heal]
        R += (CREEP if fr > 150 else 1.0)*(target-R) if mode != "naive" else (target-R)
        if mode == "heal_moving" and fr % 10 == 0:
            net.set_picture(moving(max(0, fr-200)/600))
        net.relax(tol=0, maxit=ITERS)
        nb = net.break_worst(BATCH)
        net.age[~net.alive] += 1
        shares.append(float(1-net.alive.mean())); breaks_t.append(nb); heal_t.append(len(heal))
        if fr % EVERY == 0:
            sets.append(~net.alive.copy())
            frames.append(C.render_cracks(net, size=360, s=s))
            if fr >= FRAMES*2//3 and fr % 80 == 0:
                conns.append(round(float(C.measures(net)["conn"]), 3))
    third = [k for k in range(len(sets)) if k*EVERY >= FRAMES*2//3]
    jac = lambda a, b: 1-(a & b).sum()/max((a | b).sum(), 1)
    succ = [jac(sets[p], sets[q]) for p, q in zip(third[:-1], third[1:])]
    tail = shares[FRAMES*2//3:]
    res = dict(name=name, N=net.N, end_to_end=float(jac(sets[third[0]], sets[third[-1]])),
               successive=float(np.mean(succ)), share_min=min(tail), share_max=max(tail),
               conn=float(C.measures(net)["conn"]), conn_tail=conns, heals_per_frame=float(np.mean(heal_t[FRAMES*2//3:])),
               breaks_per_frame=float(np.mean(breaks_t[FRAMES*2//3:])), shares=shares[::20])
    return res, frames

def plot(R, path):
    W, H = 900, 300
    im = Image.new("RGB", (W+60, H+40), "white"); d = ImageDraw.Draw(im)
    top = max(max(r["shares"]) for r, _ in R)*1.15
    for v in np.arange(0, top, 0.05):
        y = H - v/top*H + 10; d.line([(40, y), (40+W, y)], fill=(220, 220, 220)); d.text((5, y-6), f"{v:.2f}", fill="black", font=C.font(12))
    cols = [(31, 119, 180), (214, 39, 40), (44, 160, 44), (120, 80, 180), (0, 0, 0), (255, 140, 0), (0, 160, 170)]
    for k, (r, _) in enumerate(R):
        pts = [(40+i*20/FRAMES*W, H-v/top*H+10) for i, v in enumerate(r["shares"])]
        d.line(pts, fill=cols[k], width=2); d.text((60, 14+16*k), r["name"], fill=cols[k], font=C.font(13))
    d.text((300, H+18), f"frame 0 to {FRAMES}: broken share of links", fill="black", font=C.font(13))
    im.save(path)

if __name__ == "__main__":
    J = [("heal", "heal", 3000), ("heal_moving_picture", "heal_moving", 3000), ("heal_1000", "heal", 1000),
         ("naive_heal", "naive", 3000), ("no_heal", "noheal", 3000), ("wet_band", "wet", 3000),
         ("wet_band_1000", "wet", 1000)]
    with Pool(7) as p: R = p.map(job, J)
    for r, _ in R: print({k: v for k, v in r.items() if k != "shares"})
    json.dump([r for r, _ in R], open("long_metrics.json", "w"), indent=1)
    plot(R, "long_share.png")
    picks = [0, 100, 200, 400, 600, 800, 1000, 1192]
    C.sheet([(f"{r['name']} frame {f}", fr[f//EVERY]) for r, fr in R for f in picks], len(picks), "long_strip.png", size=270)
    for r, fr in [R[0], R[1], R[3], R[5]]:
        fr[0].save(f"long_{r['name']}.gif", save_all=True, append_images=fr[1:], duration=80, loop=0)
