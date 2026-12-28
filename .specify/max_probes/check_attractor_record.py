"""Judges the recording attractor_record.maxpat makes (f_attractor T016): T011's limits on sound that came out of Max, and each section against the offline mirror.
Run from the repo root:  uv run --no-project --with numpy --with numba python3 .specify/max_probes/check_attractor_record.py [folder]
                         ... --rehearse [--44100]   makes the recording with the mirror instead of Max, to check this judge itself
Limits (spec, tasks.md T011): a steady or doubled note within 50 cents; on a jump or switch the biggest second difference within 30 ms at most 1.5 times the settled one
and the peak within 100 ms at most 3 dB over the louder settled peak; no restarts; never over the ceiling; bypass silent. Against the mirror: level within 1 dB."""
import os
import sys
import wave

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, "../../tests/modules/attractor"))
import attractor_mirror as m
import build_attractor_record as b

SR, LEVEL = 48000, .5
dB = lambda v: 20 * np.log10(np.maximum(v, 1e-12))
ok = lambda x: "ok  " if x else "MISS"


def at_rate(sr):
    """The judge and the mirror at the recording's sample rate. Call before the mirror first runs: numba fixes these when it compiles."""
    global SR
    SR = m.SR = sr
    m.LOOK = int(round(.002 * sr))          # as the codebox does


def rehearse():
    """The mirror playing the plan: what the recording should look like."""
    T, ST = m.table_arrays()
    yy, xx = np.mgrid[:72, :128] / np.array([71., 127.])[:, None, None]
    bars = (np.sin(xx * 6 * np.pi) > 0).astype(float)
    s = m.Synth("chua", T, ST, settled=.15)
    out, count = [], 0
    for r in b.plan():
        state = {}
        times = [t for t, _ in r["events"]] + [r["secs"]]
        for i, (t, msgs) in enumerate(r["events"]):
            state.update(msgs)
            if not (r is b.plan()[0] and i == 0):
                count += 1
            n = int(round((times[i + 1] - t) * SR))
            o = s.play(np.full(n, state["chaos"]), state["hz"], circuit=m.NAMES[state["circuit"]], bright=state["bright"], level=LEVEL, push=state["push"], pic=bars)
            if state["bypass"]:
                k = min(n, 480)
                o[:k] *= np.linspace(1, 0, k)[:, None]
                o[k:] = 0
            out.append(np.c_[o, np.full(n, r["mark"] / 100), np.full(n, (count % 100) / 100)])
    return np.concatenate(out)


def load(path):
    w = wave.open(path, "rb")
    assert (w.getnchannels(), w.getsampwidth()) == (4, 3), (w.getnchannels(), w.getsampwidth())
    at_rate(w.getframerate())
    raw = np.frombuffer(w.readframes(w.getnframes()), np.uint8).reshape(-1, 3).astype(np.int32)
    v = raw[:, 0] | raw[:, 1] << 8 | raw[:, 2] << 16
    return ((v - ((v & 0x800000) << 1)) / 2 ** 23).reshape(-1, 4)


def note(x, hz):
    P = np.abs(np.fft.rfft((x - x.mean()) * np.blackman(len(x)), len(x) * 4)) ** 2
    fr = np.fft.rfftfreq(len(x) * 4, 1 / SR)
    q = np.flatnonzero((fr > .7 * hz) & (fr < 1.45 * hz))
    i = q[P[q].argmax()]
    a, c, d = np.log(P[i - 1:i + 2] + 1e-300)
    return 1200 * np.log2((fr[i] + .5 * (a - d) / (a - 2 * c + d) * fr[1]) / hz)


def bands(o, win=4800):
    ix = np.digitize(np.fft.rfftfreq(win, 1 / SR), 30 * 2 ** (np.arange(56) / 6))
    W = np.hanning(win)
    return np.mean([np.sqrt(np.bincount(ix, (np.abs(np.fft.rfft(o[i:i + win] * W[:, None], axis=0)) ** 2).sum(1), 57)[1:56]) for i in range(0, len(o) - win + 1, 960)], 0)


cosd = lambda a, c: 1 - a @ c / (np.linalg.norm(a) * np.linalg.norm(c) + 1e-30)


def judge(a, ref):
    misses = 0
    mark = np.rint(a[:, 2] * 100).astype(int)
    count = np.rint(a[:, 3] * 100).astype(int)
    changes = np.flatnonzero(np.diff(count) != 0) + 1
    ref_mark = np.rint(ref[:, 2] * 100).astype(int)

    def say(good, text):
        nonlocal misses
        misses += not good
        print(f"  {ok(good)} {text}")

    pushed = {}
    for r in b.plan():
        i = np.flatnonzero(mark == r["mark"])
        if not len(i):
            say(False, f"{r['name']}: not in the recording")
            continue
        lo, hi = i[0], i[-1] + 1
        first = r["events"][0][1]
        x = a[lo:hi, :2]
        body = x[SR // 2:-SR // 10]
        want = ref[ref_mark == r["mark"], :2][SR // 2:-SR // 10]
        at = [c for c in changes if lo + SR // 4 < c < hi - SR // 10]
        if len(r["events"]) == 1:
            level = dB(np.sqrt((body ** 2).mean())) - dB(np.sqrt((want ** 2).mean()))
            chaos = first["chaos"]
            text = f"{r['name']}: level {level:+.2f} dB against the mirror, peak {np.abs(x).max():.3f}"
            good = abs(level) <= (1. if chaos < .5 else 3.) and np.abs(x).max() <= LEVEL * m.CAP
            if chaos < .5 and first["circuit"] < 3:
                c = note(body[:, 0], first["hz"])
                good &= abs(c) <= 50
                text += f", {c:+.0f} cents"
            say(good, text)
            if 20 <= r["mark"] <= 25:
                pushed[r["mark"]] = bands(body)
        elif r["name"] == "bypass":
            quiet = a[lo + int(1.1 * SR):lo + int(1.9 * SR), :2]
            say(np.abs(quiet).max() < 1e-4 and np.abs(a[hi - SR // 2:hi - SR // 10, :2]).max() > .01, f"bypass: peak while bypassed {np.abs(quiet).max():.5f}")
        elif r["name"] == "Bright up":
            say(np.abs(x).max() <= LEVEL * m.CAP, f"Bright up: peak {np.abs(x).max():.3f}")
        else:
            edges, peaks = [], []
            marks = [lo] + at + [hi - SR // 10]
            for before, c, after in zip(marks[:-2], marks[1:-1], marks[2:]):
                left, right = a[max(before + int(.2 * SR), c - SR // 2):c - 300, :2], a[c + int(.25 * SR):min(after - 300, c + SR), :2]
                near = a[c - 130:c + 1440, :2]
                settled = max(np.abs(np.diff(left, 2, axis=0)).max(), np.abs(np.diff(right, 2, axis=0)).max())
                edges.append(np.abs(np.diff(near, 2, axis=0)).max() / settled)
                peaks.append(dB(np.abs(a[c - 130:c + SR // 10, :2]).max() / max(np.abs(left).max(), np.abs(right).max())))
            want_n = len(r["events"]) - 1
            say(len(at) == want_n and max(edges) <= 1.5 and max(peaks) <= 3, f"{r['name']}: {len(at)} of {want_n} changes, edge at most {max(edges):.2f} times, extra level at most {max(peaks):+.1f} dB")
    for k, c in enumerate(m.NAMES):
        if 20 + k in pushed and 23 + k in pushed:
            got = cosd(pushed[23 + k], pushed[20 + k])
            w = lambda n: bands(ref[ref_mark == n, :2][SR // 2:-SR // 10])
            exp = cosd(w(23 + k), w(20 + k))
            say(got > .3 * exp, f"{c}: the push changes the sound by {got:.4f} (mirror {exp:.4f})")
    return misses


if __name__ == "__main__":
    args = [x for x in sys.argv[1:] if not x.startswith("--")]
    folder = args[0] if args else os.path.join(HERE, "../../tests/modules/attractor/record")
    if "--rehearse" in sys.argv:
        if "--44100" in sys.argv:
            at_rate(44100)
        a = ref = rehearse()
        print("REHEARSAL: the mirror's own sound, not Max's")
    else:
        log = os.path.join(folder, "attractor_record.txt")
        print(open(log).read() if os.path.exists(log) else "no log")
        a = load(os.path.join(folder, "attractor_record.wav"))
        ref = rehearse()
    n = judge(a, ref)
    print(f"{n} missed" if n else "all ok")
