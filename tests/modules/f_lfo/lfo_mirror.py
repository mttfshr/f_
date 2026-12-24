"""lfo_mirror.py -- f_lfo's engine (package/javascript/f_lfo.js) in Python, function for function: one float per tick, and the display's curve.

test_lfo_mirror.py holds it to the shipped script under Node.  The script's clock is a time step here, and its clock-made seed an argument.
"""
import math

SHAPES = ["Sine", "Triangle", "Pulse", "Wobble", "Drunk"]
RANGE = {"freq": (0, math.inf), "pw": (0, 100), "steps": (0, 64), "depth": (0, 1), "offset": (0, 1), "curve": (-1, 1), "shape": (-1, 1),
         "ripple": (0, 1), "ripple_rate": (.05, 20), "cycles": (1, 64), "waveform": (0, 4)}
ROUND, NPTS, DT_MAX = .5, 128, 250


def clamp(v, a, b):
    return max(a, min(b, v))


def ease(x):
    return .5 - .5 * math.cos(math.pi * x)


class Engine:
    def __init__(self, seed=1):
        self.S = dict(waveform=0, freq=1., freq_range=0, pw=50., steps=0, depth=1., offset=.5, curve=0., shape=0., ripple=0., ripple_rate=4.,
                      cycles=1, phase=0., bipolar=0)
        self.acc = self.rp = self.seg = 0.
        self.s = (int(seed) * 2654435761) % 2 ** 32 or 1
        for _ in range(3):
            self.rnd()
        self.wa, self.wb = self.rnd(), self.rnd()
        self.len = .5 + self.rnd()

    def rnd(self):
        self.s = (self.s * 1664525 + 1013904223) % 2 ** 32
        return self.s / 2 ** 32

    def set(self, name, v):
        if name in RANGE:
            v = clamp(v, *RANGE[name])
        if name in ("waveform", "steps", "cycles"):
            v = math.floor(v + .5)
        self.S[name] = v % 1 if name == "phase" else v

    def rate(self):
        return clamp(self.S["freq"], 0, 10 if self.S["freq_range"] else 1)

    def irregular(self):
        return self.S["waveform"] >= 3

    def drunk(self, x):
        r = x + .35 * (2 * self.rnd() - 1)
        r = -r if r < 0 else r
        return clamp(2 - r if r > 1 else r, 0, 1)

    def wave(self, p):
        """The plain shape at p in 0 to 1"""
        w, d = self.S["waveform"], self.S["pw"] / 100
        if w == 0:
            x = ((1 + d) / 2 + p) % 1
            return ease(x / d) if x < d else .5 + .5 * math.cos(math.pi * (x - d) / (1 - d))
        if w == 1:
            return p / d if p < d else (1 - p) / (1 - d)
        if w == 2:
            return 1. if p < d else 0.
        return self.wa + (self.wb - self.wa) * ease(p)

    def stepped(self, p):
        N = self.S["steps"]
        j = math.floor(p * N)
        f, g, a = p * N - j, ROUND / 2, self.wave(j / N)
        if f < g:
            b = self.wave((j - 1) % N / N)
            return b + (a - b) * ease(.5 + f / ROUND)
        if f > 1 - g:
            b = self.wave((j + 1) % N / N)
            return a + (b - a) * ease((f - (1 - g)) / ROUND)
        return a

    def shaped(self, p):
        v = self.stepped(p) if self.S["steps"] > 0 else self.wave(p)
        v = v ** 4 ** self.S["curve"]
        x = 2 * v - 1
        return .5 + .5 * math.copysign(abs(x) ** 4 ** -self.S["shape"], x)

    def out(self, p, ripple):
        """The value at p with the ripple's clock at `ripple`, after the window"""
        v = self.shaped(p) + .25 * self.S["ripple"] * math.sin(2 * math.pi * ripple)
        v = clamp(self.S["offset"] + self.S["depth"] * (v - .5), 0, 1)
        return 2 * v - 1 if self.S["bipolar"] else v

    def where(self):
        """The marker's place across the display"""
        return self.seg / self.len if self.irregular() else self.acc

    def value(self):
        p = self.where()
        return self.out(p if self.irregular() else (p * self.S["cycles"] + self.S["phase"]) % 1, self.rp)

    def tick(self, ms):
        dt, f, c = clamp(ms, 0, DT_MAX) / 1000, self.rate(), self.S["cycles"]
        self.acc = (self.acc + dt * f) % 1
        self.rp = (self.rp + dt * self.S["ripple_rate"]) % 1
        if self.irregular():                                    # a new point after each glide, and glides of 0.5 to 1.5 times the usual length
            self.seg += dt * f * c
            for _ in range(64):
                if self.seg < self.len:
                    break
                self.seg -= self.len
                self.wa = self.wb
                self.wb = self.drunk(self.wa) if self.S["waveform"] == 4 else self.rnd()
                self.len = .5 + self.rnd()
        return self.value()

    def restart(self):
        self.acc = self.rp = self.seg = 0.

    def curve(self):
        """What the display draws: one period, or for Wobble and Drunk the glide in progress"""
        f, odd, c, got = self.rate(), self.irregular(), self.S["cycles"], []
        span = 0 if f <= 0 else self.len / (f * c) if odd else 1 / f
        for i in range(NPTS):
            x = min(i / (NPTS - 1), 1 - 1e-9)
            got.append(self.out(x if odd else (x * c + self.S["phase"]) % 1, self.rp + (x - self.where()) * span * self.S["ripple_rate"]))
        return got
