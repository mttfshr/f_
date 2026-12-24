"""vary_mirror.py -- the variation in f_util_vary's engine (package/javascript/f_util_vary.js) in Python: rolls, groups, wobble, slew and the
value each row sends.  Left out: the panel, the stored table and the messages passed through.

test_vary_mirror.py holds it to the shipped script under Node.
"""
import math


def fnv(s):
    h = 2166136261
    for c in s:
        h = (h ^ ord(c)) * 16777619 % 2 ** 32
    return h or 1


def clamp(v, a, b):
    return max(a, min(b, v))


class Stream:
    def __init__(self, name):
        self.s = fnv(name)
        for _ in range(3):
            self.next()

    def next(self):
        self.s = (self.s * 1664525 + 1013904223) % 2 ** 32
        return self.s / 2 ** 32

    def both(self):
        return self.next() * 2 - 1


class Row:
    def __init__(self, outlet, param, lo=None, hi=None, amount=10, chance=100, wobble=0, group="-", trim=0, mode="u", sign="bi"):
        self.id, self.param, self.lo, self.hi, self.amount, self.chance = "%d|%s" % (outlet, param), param, lo, hi, amount, chance
        self.wobble, self.group, self.trim, self.mode, self.sign = wobble, group, trim, mode, sign
        self.off = self.tgt = self.wk = 0.


class Vary:
    def __init__(self, rows, seed=1, corr=None):
        """corr: how far each group's rows share a draw, by group name"""
        self.rows, self.corr, self.base = rows, dict(corr or {}), {}
        self.amount = self.chance = self.wobble = 1
        self.slew = 0
        self.reseed(seed)

    def reseed(self, seed):
        self.groups = {g: Stream("%d|g|%s" % (seed, g)) for g in self.corr}
        for r in self.rows:
            r.draw, r.gate, r.walk = (Stream("%d|%s%s" % (seed, k, r.id)) for k in ("", "gate|", "wob|"))
            r.off = r.tgt = r.wk = 0.
        self.roll()

    def value(self, r):
        b = self.base[r.param]
        span = (r.hi - r.lo) if r.lo is not None and r.hi is not None else abs(b) or 1
        v = b + r.trim / 100 * span + r.off * self.amount * r.amount / 100 * span + self.wobble * r.wobble / 100 * r.wk * span
        return clamp(v, -math.inf if r.lo is None else r.lo, math.inf if r.hi is None else r.hi)

    def roll(self):
        shared = {g: s.both() for g, s in self.groups.items()}
        for r in self.rows:
            c = self.corr.get(r.group, 0)
            d = c * shared.get(r.group, 0) + (1 - c) * r.draw.both()
            if r.gate.next() >= clamp(r.chance * self.chance / 100, 0, 1):
                continue
            if r.mode == "d":                                   # drunk: a step from the last draw, turned back at the ends
                lo, hi = (0 if r.sign == "up" else -1), (0 if r.sign == "down" else 1)
                v = r.tgt + .3 * d
                r.tgt = clamp(2 * hi - v if v > hi else 2 * lo - v if v < lo else v, lo, hi)
            else:
                r.tgt = abs(d) if r.sign == "up" else -abs(d) if r.sign == "down" else d
        if self.slew <= 0:
            for r in self.rows:
                r.off = r.tgt

    def tick(self, ms):
        f = 1 - math.exp(-ms / self.slew) if self.slew > 0 else 1
        for r in self.rows:
            r.off += (r.tgt - r.off) * f
            if r.wobble > 0 and self.wobble > 0:
                r.wk = clamp(r.wk * .97 + r.walk.both() * .08, -1, 1)
