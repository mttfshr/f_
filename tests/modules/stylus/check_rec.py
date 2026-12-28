"""check_rec.py -- T008's limits on the player recorded in Max by build_rec.py's patch (T013): at least 90% of the power on
the note's harmonics, frame-rate buzz 40 dB under the note, and a still picture holds one tone (everything off the harmonics
60 dB down, a figure chosen here, and no change of level). The first half second of each file is left out.

Run:  uv run --no-project --with numpy python3 tests/modules/stylus/check_rec.py [folder]
"""
import os
import struct
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from measures import lines, off_harmonic

NOTE = 98.0
failed = []


def load(path):
    """(frames, channels) float and the sample rate, from a WAV of float32 or 16-, 24- or 32-bit integers."""
    d = open(path, "rb").read()
    assert d[:4] == b"RIFF" and d[8:12] == b"WAVE", path + " is not a WAV file"
    at, fmt, data = 12, None, None
    while at + 8 <= len(d):
        name, size = d[at:at + 4], struct.unpack("<I", d[at + 4:at + 8])[0]
        if name == b"fmt ": fmt = d[at + 8:at + 8 + size]
        if name == b"data": data = d[at + 8:at + 8 + size]
        at += 8 + size + size % 2
    kind, channels, sr = struct.unpack("<HHI", fmt[:8])
    bits = struct.unpack("<H", fmt[14:16])[0]
    if kind == 0xFFFE: kind = struct.unpack("<H", fmt[24:26])[0]
    if kind == 3: x = np.frombuffer(data, "<f4" if bits == 32 else "<f8").astype(float)
    elif bits == 24:
        b = np.frombuffer(data[:len(data) // 3 * 3], np.uint8).reshape(-1, 3).astype(np.int32)
        x = ((b[:, 0] << 8 | b[:, 1] << 16 | b[:, 2] << 24) >> 8) / 2.0 ** 23
    else: x = np.frombuffer(data, f"<i{bits // 8}") / 2.0 ** (bits - 1)
    return x[:len(x) // channels * channels].reshape(-1, channels), sr


def check(ok, what):
    print(("ok   " if ok else "FAIL ") + what)
    if not ok: failed.append(what)


def judge(folder):
    for name in ("moving", "frozen"):
        x, sr = load(os.path.join(folder, f"stylus_{name}.wav"))
        x = x[sr // 2:]
        secs, top = len(x) / sr, np.abs(x).max()
        check(secs > 4 and 0.02 < top <= 0.9, f"{name}: {secs:.1f} s at {sr} Hz, peak {top:.3f}")
        for ch, side in enumerate(("left", "right")):
            y = x[:, ch] - x[:, ch].mean()
            direct, beside, share = lines(y, NOTE, sr)
            check(share >= 0.90 and direct <= -40 and beside <= -40,
                  f"{name}, {side}: {100 * share:.1f}% on the note (90), 60 Hz {direct:.0f} dB and beside the harmonics {beside:.0f} dB (-40)")
        if name == "frozen":
            y = x[:, 0] - x[:, 0].mean()
            off = off_harmonic(y, NOTE, sr)
            a, b = np.array_split(y, 2)
            drift = 20 * np.log10(np.sqrt(np.mean(b ** 2)) / np.sqrt(np.mean(a ** 2)))
            check(off <= -60 and abs(drift) < 0.1, f"frozen: {off:.0f} dB off the harmonics (-60), level change {drift:+.2f} dB")
        check(not np.array_equal(x[:, 0], x[:, 1]), f"{name}: left and right differ")


if __name__ == "__main__":
    judge(sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "../../../scratch/stylus"))
    print(f"{len(failed)} failed" if failed else "all passed")
    sys.exit(1 if failed else 0)
