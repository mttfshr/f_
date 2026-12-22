import json, numpy as np, core as C
from multiprocessing import Pool
MAIN = dict(load="none", ks=0.05, weib=12.0, tip=0.5, ec=0.08, smax=0.10)
CONF = {
  "bonded":        MAIN,
  "bonded_notip":  dict(MAIN, tip=1.0),
  "bonded_tri":    dict(MAIN, kind="tri"),
  "free_shrink":   dict(MAIN, load="shrink", ks=0.0),
  "free_pull":     dict(MAIN, load="pull", ks=0.0, smax=0.10),
}
def job(a):
    name, tag, kw = a
    pic = C.two_tone if tag.startswith("picture") else None
    net = C.Net(picture=pic, **kw)
    frames = []
    st = net.run(batch=2)
    m = C.measures(net, picture=pic)
    r = dict(name=name, tag=tag, N=net.N, M=net.M, **{k: float(v) for k, v in st.items()},
             maxmean=float(m["maxmean"]), conn=float(m["conn"]), chord=float(m["chord"]),
             ratio=None if m["ratio"] is None else float(m["ratio"]), length=float(m["length"]),
             hist=[float(x) for x in m["hist"]], cells=C.cells(net))
    return r, C.render_cracks(net), C.render_links(net)
if __name__ == "__main__":
    J = []
    for name, kw in CONF.items():
        for tag, ex in [("base", dict(seed=1)), ("rot30", dict(seed=1, rot=30)), ("reseed", dict(seed=2)),
                        ("picture", dict(seed=1))]:
            J.append((name, tag, dict(kw, n=3000, **ex)))
        J.append((name, "base1000", dict(kw, n=1000, seed=1)))
        J.append((name, "picture1000", dict(kw, n=1000, seed=1)))
    with Pool(8) as p: R = p.map(job, J)
    res = {(r["name"], r["tag"]): (r, a, b) for r, a, b in R}
    json.dump([r for r, _, _ in R], open("metrics.json", "w"), indent=1)
    for name in CONF:
        h0 = np.array(res[name, "base"][0]["hist"])
        h1 = np.array(res[name, "rot30"][0]["hist"])
        corr = np.corrcoef(h0, np.roll(h1, -2))[0, 1]
        an = h0.max()/h0.mean()
        print(f"== {name}: anisotropy {an:.2f} shifted-corr {corr:.2f} follows={an>1.25 and corr>0.7}")
        for tag in ["base", "rot30", "reseed", "picture", "base1000", "picture1000"]:
            r = res[name, tag][0]
            print(f"  {tag:11s} N {r['N']} M {r['M']} share {r['share']:.3f} mm {r['maxmean']:.2f} chord {r['chord']:.2f} conn {r['conn']:.2f} ratio {r['ratio'] and round(r['ratio'],2)} breaks {r['breaks']:.0f} iters {r['iters']:.0f} it/br {r['it_per_break']:.1f} cells {r['cells']}")
    def lab(n, t, extra=""):
        r = res[n, t][0]
        return f"{n} {t} N={r['N']} conn {r['conn']:.2f} mm {r['maxmean']:.2f}" + (f" dark/bright {r['ratio']:.1f}" if r['ratio'] else "")
    C.sheet([(lab(n, t), res[n, t][1]) for n in CONF for t in ["base", "rot30", "reseed"]], 3, "sheet_rotation.png")
    C.sheet([(lab(n, t), res[n, t][1]) for n in ["bonded", "free_shrink", "free_pull", "bonded_tri"] for t in ["picture", "picture1000", "base1000"]], 3, "sheet_picture_size.png")
    C.sheet([(f"{n}: {k}", res[n, t][i]) for n, t in [("bonded", "base"), ("bonded", "picture"), ("free_shrink", "base")] for i, k in [(1, "smoothed dual-edge cracks"), (2, "links only")]], 2, "sheet_render_compare.png", size=640)
