import numpy as np
from scipy.spatial import Delaunay

def make_points(n, seed, kind="jitter", rot=0.0):
    """About n points in the unit square. jitter: relaxed random; tri: regular triangular."""
    rng = np.random.default_rng(seed)
    h = np.sqrt(2/(np.sqrt(3)*n))              # triangular spacing for n points per unit area
    ext = 0.25
    if kind == "tri":
        ys = np.arange(-ext, 1+ext, h*np.sqrt(3)/2)
        P = np.array([[x + (j % 2)*h/2, y] for j, y in enumerate(ys) for x in np.arange(-ext, 1+ext, h)])
        P += rng.normal(0, 1e-4*h, P.shape)
    else:
        m = int(n*(1+2*ext)**2)
        P = rng.random((m, 2))*(1+2*ext) - ext
        # a few rounds of pairwise push apart (relaxation), v8-friendly
        from scipy.spatial import cKDTree
        for it in range(12):
            t = cKDTree(P); pr = t.query_pairs(h, output_type="ndarray")
            d = P[pr[:, 1]] - P[pr[:, 0]]; L = np.linalg.norm(d, axis=1)[:, None]+1e-12
            push = 0.25*(h-L)*d/L
            np.add.at(P, pr[:, 0], -push); np.add.at(P, pr[:, 1], push)
    if rot:
        a = np.radians(rot); R = np.array([[np.cos(a), -np.sin(a)], [np.sin(a), np.cos(a)]])
        P = (P-0.5) @ R.T + 0.5
    P = P[np.all((P >= -1e-9) & (P <= 1+1e-9), axis=1)]
    return P, h

class Net:
    def __init__(self, n=3000, seed=1, kind="jitter", rot=0.0, ks=0.03, smax=0.12, ec=0.08,
                 weib=6.0, tip=1.0, picture=None, load="shrink", stren_dark=0.55, stren_bright=1.6):
        P, h = make_points(n, seed, kind, rot)
        self.h, self.X0, self.X = h, P.copy(), P.copy()
        tri = Delaunay(P).simplices
        # drop hull slivers
        e = np.stack([np.linalg.norm(P[tri[:, i]]-P[tri[:, (i+1) % 3]], axis=1) for i in range(3)], 1)
        tri = tri[e.max(1) < 2.2*h]
        self.tri = tri
        E = {}
        for t, (a, b, c) in enumerate(tri):
            for u, v in ((a, b), (b, c), (c, a)):
                E.setdefault((min(u, v), max(u, v)), []).append(t)
        self.edges = np.array(list(E.keys()))
        self.ET = np.array([(v[0], v[1] if len(v) > 1 else -1) for v in E.values()])
        self.i, self.j = self.edges[:, 0], self.edges[:, 1]
        self.N, self.M = len(P), len(self.edges)
        self.L0 = np.linalg.norm(P[self.i]-P[self.j], axis=1)
        rng = np.random.default_rng(seed+100)
        self.rng = rng
        self.rand_str = ec*rng.weibull(weib, self.M)
        self.pmult = np.ones(self.M)
        self.mid = 0.5*(P[self.i]+P[self.j])
        self.sd, self.sb = stren_dark, stren_bright
        if picture is not None:
            self.set_picture(picture)
        te = [[] for _ in range(len(tri))]
        for e, (t0, t1) in enumerate(self.ET):
            te[t0].append(e)
            if t1 >= 0: te[t1].append(e)
        self.TE = np.array(te)
        self.tip = tip
        self.alive = np.ones(self.M, bool)
        self.age = np.zeros(self.M, int)
        self.ks, self.smax, self.load = ks, smax, load
        self.pinned = np.zeros(self.N, bool)
        edge_band = 0.8*h
        if load == "shrink":       # no substrate: edge points held
            self.pinned = np.any((P < edge_band) | (P > 1-edge_band), axis=1)
        if load == "pull":         # left and right edges pulled apart
            self.pinned = (P[:, 0] < edge_band) | (P[:, 0] > 1-edge_band)
        self.deg = np.bincount(np.r_[self.i, self.j], minlength=self.N)
        self.s = 0.0
        self.V = np.zeros_like(P)
        self.iters = 0
        self.log = []

    def set_picture(self, picture):
        v = picture(self.mid[:, 0], self.mid[:, 1])
        self.pmult = self.sd + (self.sb-self.sd)*v

    def rest(self):
        return self.L0*(1-self.s) if self.load != "pull" else self.L0

    def apply_load(self):
        if self.load == "pull":
            p = self.pinned
            self.X[p, 0] = self.X0[p, 0] + (self.X0[p, 0]-0.5)*2*self.s
            self.X[p, 1] = self.X0[p, 1]

    def relax(self, tol=2e-3, maxit=600, beta=0.85):
        """Damped Jacobi with momentum: each point moves toward force balance."""
        R = self.rest(); a = self.alive
        i, j, R = self.i[a], self.j[a], R[a]
        N = self.N
        diag = np.bincount(i, minlength=N) + np.bincount(j, minlength=N) + self.ks
        diag = np.maximum(diag, 1.0)*0.75
        free = ~self.pinned
        self.apply_load()
        for it in range(1, maxit+1):
            d = self.X[j]-self.X[i]
            L = np.sqrt(d[:, 0]**2+d[:, 1]**2)+1e-12
            f = d*((L-R)/L)[:, None]
            F = self.ks*(self.X0-self.X)
            for k in (0, 1):
                F[:, k] += np.bincount(i, f[:, k], N) - np.bincount(j, f[:, k], N)
            step = F/diag[:, None]
            self.V = beta*self.V + step
            self.V[~free] = 0
            self.X += self.V
            if it > 3 and np.abs(self.V).max() < tol*self.h:
                break
        self.iters += it
        return it

    def ratio(self):
        d = self.X[self.j]-self.X[self.i]
        L = np.linalg.norm(d, axis=1); R = self.rest()
        eps = (L-R)/R
        stren = self.rand_str*self.pmult
        if self.tip != 1.0:      # crack-tip rule: a link in a triangle with one broken link is weaker
            nb = (~self.alive[self.TE]).sum(1)
            t = np.zeros(self.M, bool)
            t[self.TE[nb == 1].ravel()] = True
            stren = np.where(t, stren*self.tip, stren)
        r = eps/(stren+1e-9)
        r[~self.alive] = -1
        return r

    def break_worst(self, batch):
        r = self.ratio()
        over = np.flatnonzero(r > 1)
        if len(over) == 0:
            return 0
        over = over[np.argsort(-r[over])][:batch]
        # at most one break per point per batch, so a batch cannot shatter one spot
        used = set(); out = []
        for e in over:
            u, v = self.i[e], self.j[e]
            if u in used or v in used:
                continue
            used.add(u); used.add(v); out.append(e)
        self.alive[out] = False
        self.age[out] = 0
        return len(out)

    def run(self, batch=4, ds=None, verbose=False):
        ds = ds or self.smax/60
        breaks = steps = 0
        it0 = self.iters
        while True:
            self.relax()
            n = self.break_worst(batch)
            if n:
                breaks += n; steps += 1
                self.log.append((self.s, breaks, self.iters))
                if breaks > 0.6*self.M:
                    break
                if self.hook: self.hook(self, breaks)
            elif self.s < self.smax-1e-12:
                self.s = min(self.smax, self.s+ds)
            else:
                break
        self.stats = dict(breaks=breaks, steps=steps, iters=self.iters-it0,
                          it_per_break=(self.iters-it0)/max(breaks, 1), share=1-self.alive.mean())
        return self.stats
    hook = None

# ---- geometry of the cracks ----
def dual_segments(net, X=None, alive=None):
    """For broken interior links: the dual edge, as (vertex id a, vertex id b, link id), plus vertex positions.
    Vertices are triangle centroids; a border link ends at its own midpoint."""
    X = net.X if X is None else X
    alive = net.alive if alive is None else alive
    cen = X[net.tri].mean(1)
    br = np.flatnonzero(~alive)
    V = cen; extra = []; A = []; B = []
    nt = len(cen)
    for e in br:
        t0, t1 = net.ET[e]
        if t1 < 0:
            extra.append(0.5*(X[net.i[e]]+X[net.j[e]])); t1 = nt+len(extra)-1
        A.append(t0); B.append(t1)
    if extra:
        V = np.vstack([cen, extra])
    return V, np.array(A, int), np.array(B, int), br

def components(nv, A, B):
    from scipy.sparse import coo_matrix
    from scipy.sparse.csgraph import connected_components
    G = coo_matrix((np.ones(len(A)), (A, B)), shape=(nv, nv))
    return connected_components(G, directed=False)[1]

def measures(net, picture=None, refX=None):
    # lengths and directions in the rest frame, so openings do not bias them
    V, A, B, br = dual_segments(net, X=net.X0)
    if len(br) == 0:
        return dict(hist=np.zeros(12), maxmean=0, conn=0, length=0, ratio=0, chord=0)
    d = V[B]-V[A]; L = np.linalg.norm(d, axis=1)
    mid = 0.5*(V[A]+V[B])
    inner = np.all((mid > 0.05) & (mid < 0.95), axis=1)
    ang = np.degrees(np.arctan2(d[:, 1], d[:, 0])) % 180
    hist = np.histogram(ang[inner], bins=12, range=(0, 180), weights=L[inner])[0]
    lab = components(len(V), A, B)
    cnt = np.bincount(lab[A], minlength=lab.max()+1)
    conn = L[cnt[lab[A]] >= 5].sum()/L.sum()
    out = dict(hist=hist, maxmean=hist.max()/(hist.mean()+1e-12), conn=conn, length=L.sum(), ratio=None)
    # path direction over longer chords: midpoint pairs 3 to 5 spacings apart within one component
    from scipy.spatial import cKDTree
    t = cKDTree(mid); pr = t.query_pairs(5*net.h, output_type="ndarray")
    if len(pr):
        dd = mid[pr[:, 1]]-mid[pr[:, 0]]; l = np.linalg.norm(dd, axis=1)
        ok = (l > 3*net.h) & (lab[A[pr[:, 0]]] == lab[A[pr[:, 1]]]) & inner[pr[:, 0]] & inner[pr[:, 1]]
        a2 = np.degrees(np.arctan2(dd[ok, 1], dd[ok, 0])) % 180
        ch = np.histogram(a2, bins=12, range=(0, 180))[0]
        out["chord"] = ch.max()/(ch.mean()+1e-12)
    else:
        out["chord"] = 0
    if picture is not None:
        dark = picture(mid[:, 0], mid[:, 1]) < 0.5
        g = (np.arange(400)+0.5)/400
        gx, gy = np.meshgrid(g, g)
        adark = (picture(gx, gy) < 0.5).mean()
        dd_ = L[dark].sum()/adark; bb = L[~dark].sum()/(1-adark)
        out["ratio"] = dd_/max(bb, 1e-9)
    return out

def cells(net):
    """Pieces of the net cut off by cracks: components of the surviving links."""
    lab = components(net.N, net.i[net.alive], net.j[net.alive])
    c = np.bincount(lab)
    return int((c >= 4).sum()), float(np.median(c[c >= 4])) if (c >= 4).any() else 0

# ---- drawing ----
from PIL import Image, ImageDraw, ImageFont
def chains(A, B):
    adj = {}
    for k, (a, b) in enumerate(zip(A, B)):
        adj.setdefault(a, []).append((b, k)); adj.setdefault(b, []).append((a, k))
    used = np.zeros(len(A), bool); out = []
    def walk(start):
        for nb, k in adj[start]:
            if used[k]: continue
            path = [start]; keys = []
            cur = start; nxt = nb; kk = k
            while True:
                used[kk] = True; path.append(nxt); keys.append(kk); cur = nxt
                if len(adj[cur]) != 2: break
                c = [(n, q) for n, q in adj[cur] if not used[q]]
                if not c: break
                nxt, kk = c[0]
            out.append((path, keys))
    for v in adj:
        if len(adj[v]) != 2: walk(v)
    for v in adj: walk(v)
    return out

def smooth(pts, w, rounds=3):
    """Average interior points once, then corner-cut; ends (junctions) stay."""
    p = np.array(pts); w = np.array(w)
    if len(p) > 2:
        q = p.copy(); q[1:-1] = 0.25*p[:-2]+0.5*p[1:-1]+0.25*p[2:]; p = q
    for _ in range(rounds):
        if len(p) < 3: break
        a = 0.75*p[:-1]+0.25*p[1:]; b = 0.25*p[:-1]+0.75*p[1:]
        wa = 0.75*w[:-1]+0.25*w[1:]; wb = 0.25*w[:-1]+0.75*w[1:]
        p = np.vstack([p[:1], np.stack([a, b], 1).reshape(-1, 2), p[-1:]])
        w = np.r_[w[:1], np.stack([wa, wb], 1).reshape(-1), w[-1:]]
    return p, w

def render_cracks(net, size=480, bg=None, width=1.0, X=None, alive=None, s=None):
    ss = 2; S = size*ss
    X = net.X if X is None else X
    alive = net.alive if alive is None else alive
    img = Image.new("L", (S, S), 232) if bg is None else bg.resize((S, S)).copy()
    d = ImageDraw.Draw(img)
    V, A, B, br = dual_segments(net, X, alive)
    if len(br):
        R = (net.rest() if s is None else net.L0*(1-s))[br]
        op = np.linalg.norm(X[net.i[br]]-X[net.j[br]], axis=1)-R     # gap opening
        op = np.clip(op/(0.35*net.h), 0, 1)
        px = net.h*S
        wk = width*px*(0.10+0.35*op)
        vw = {}
        for k in range(len(br)):
            for v in (A[k], B[k]):
                vw.setdefault(v, []).append(wk[k])
        for path, keys in chains(A, B):
            w = [np.mean(vw[v]) if 0 < n < len(path)-1 else (wk[keys[0 if n == 0 else -1]] if len(vw[v]) > 1 else 0.3*wk[keys[0 if n == 0 else -1]])
                 for n, v in enumerate(path)]
            p, w = smooth(V[path]*S, w)
            for a in range(len(p)-1):
                ww = max(1.0, 0.5*(w[a]+w[a+1]))
                d.line([tuple(p[a]), tuple(p[a+1])], fill=25, width=int(round(ww)))
                r = ww/2
                d.ellipse([p[a+1][0]-r, p[a+1][1]-r, p[a+1][0]+r, p[a+1][1]+r], fill=25)
    return img.resize((size, size), Image.LANCZOS)

def render_links(net, size=480, X=None):
    ss = 2; S = size*ss
    X = net.X if X is None else X
    img = Image.new("L", (S, S), 232); d = ImageDraw.Draw(img)
    for e in np.flatnonzero(net.alive):
        d.line([tuple(X[net.i[e]]*S), tuple(X[net.j[e]]*S)], fill=60, width=ss)
    return img.resize((size, size), Image.LANCZOS)

def font(sz=15):
    try: return ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", sz)
    except Exception: return ImageFont.load_default()

def sheet(items, cols, path, size=480):
    rows = (len(items)+cols-1)//cols
    W = Image.new("L", (cols*(size+8), rows*(size+28)), 255); d = ImageDraw.Draw(W)
    for k, (label, im) in enumerate(items):
        x, y = (k % cols)*(size+8), (k//cols)*(size+28)
        d.text((x+4, y+5), label, fill=0, font=font())
        W.paste(im.resize((size, size), Image.LANCZOS), (x, y+28))
    W.save(path)

def two_tone(x, y):
    """Test picture: a dark disc, a dark slanted band; everything else bright."""
    disc = (x-0.32)**2+(y-0.34)**2 < 0.22**2
    band = np.abs((x-0.68)*0.94+(y-0.62)*0.34) < 0.11
    return np.where(disc | band, 0.0, 1.0)
