"""pendulum_lfo_mirror.py -- NumPy-free Python mirror of the f_pendulum_lfo engine (package/javascript/f_pendulum_lfo.js), float64.

Mirrors the integrator (RK4, DT 0.02, the equations of f_pendulum_field), the accumulator (floor(acc + 1e-9), 64 steps a tick at most),
the speed clamp, the shared 2 pi reduction, the four sources, the map and the window. Not mirrored: Max messages, the display, the textures.
Checked against golden.json (float64 values from pf_mirror) by test_pendulum_lfo_mirror.py. Sources: the engine file's own header and tasks.md T010 to T017.
"""
import math

DT, MAX_STEPS, W_MAX, W_REF, RED = 0.02, 64, 60.0, 4.0, 1000.0
TWO_PI = 2.0 * math.pi
DEG = 180.0 / math.pi


def accel(t1, t2, w1, w2):
    s1, c1, s2, c2 = math.sin(t1), math.cos(t1), math.sin(t2), math.cos(t2)
    sd, cd = s1 * c2 - c1 * s2, c1 * c2 + s1 * s2
    r1, r2, det = -w2 * w2 * sd - 2 * s1, w1 * w1 * sd - s2, 2 - cd * cd
    return (r1 - cd * r2) / det, (2 * r2 - cd * r1) / det


def _deriv(s):
    a = accel(*s)
    return (s[2], s[3], a[0], a[1])


def _axpy(s, h, k):
    return tuple(s[i] + h * k[i] for i in range(4))


def rk4(s, dt=DT):
    h = dt / 2
    k1 = _deriv(s)
    k2 = _deriv(_axpy(s, h, k1))
    k3 = _deriv(_axpy(s, h, k2))
    k4 = _deriv(_axpy(s, dt, k3))
    d = dt / 6
    return tuple(s[i] + d * (k1[i] + 2 * k2[i] + 2 * k3[i] + k4[i]) for i in range(4))


def energy_to_theta(e):
    """Both arms at one angle for a start energy e in 0..1: acos(1 - 2e), in radians."""
    return math.acos(1.0 - 2.0 * max(0.0, min(1.0, e)))


def tanh(x):
    return 1.0 if x > 20 else -1.0 if x < -20 else math.tanh(x)


class Engine:
    def __init__(self, theta1, theta2):
        self.y = (theta1, theta2, 0.0, 0.0)
        self.acc = 0.0
        self.steps = 0

    def tick(self, dt_s, speed):
        """Advance by dt_s seconds at `speed` steps a second (what one `tick` does after the dt clamp)."""
        self.acc += dt_s * speed
        n = min(int(math.floor(self.acc + 1e-9)), MAX_STEPS)
        for _ in range(n):
            y = rk4(self.y)
            self.y = (y[0], y[1], max(-W_MAX, min(W_MAX, y[2])), max(-W_MAX, min(W_MAX, y[3])))
        self.steps += n
        self.acc -= math.floor(self.acc + 1e-9)
        if abs(self.y[0]) > RED or abs(self.y[1]) > RED:
            k = round(self.y[0] / TWO_PI) * TWO_PI
            self.y = (self.y[0] - k, self.y[1] - k, self.y[2], self.y[3])
        return n

    def sources(self, wrapped=False):
        t1, t2, w1, w2 = self.y
        if wrapped:
            a, b = (t1 / TWO_PI) % 1.0, (t2 / TWO_PI) % 1.0
        else:
            a, b = 0.5 + 0.5 * math.sin(t1), 0.5 + 0.5 * math.sin(t2)
        return (a, b, 0.5 + 0.5 * tanh(w1 / W_REF), 0.5 + 0.5 * tanh(w2 / W_REF))

    def out(self, wrapped=False, depth=1.0, offset=0.5, bipolar=False):
        """The four windowed values, as outlet 2 of the module sends them."""
        r = []
        for v in self.sources(wrapped):
            w = max(0.0, min(1.0, offset + depth * (v - 0.5)))
            r.append(2 * w - 1 if bipolar else w)
        return tuple(r)
