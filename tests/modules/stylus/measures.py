"""The measures of ideas/solver_sound_spike.py, shared by test_stylus.py and check_rec.py."""
import numpy as np

SR = 48000


def spectrum(x, sr=SR):
    w = np.blackman(len(x)) ** 2
    P = np.abs(np.fft.rfft(x * w, 1 << 19)) ** 2
    return np.arange(len(P)) * sr / (1 << 19), P


def lines(x, f0, sr=SR):
    """(60 Hz multiples, harmonics +-60, 120, 180 Hz), both in dB under the note; share of power on the harmonics."""
    f = np.arange((1 << 19) // 2 + 1) * sr / (1 << 19)
    P = np.abs(np.fft.rfft(x * np.hanning(len(x)), 1 << 19)) ** 2
    d = np.abs(f - f0 * np.maximum(np.rint(f / f0), 1))
    note = P[d <= 3].sum()
    m60 = 60 * np.maximum(np.rint(f / 60), 1)
    direct = P[(np.abs(f - m60) <= 2) & (d > 4)].sum()
    taken = np.zeros(len(f), bool)
    for h in range(1, 201):
        for off in (-180, -120, -60, 60, 120, 180):
            c = h * f0 + off
            if 0 < c < f0 * 200:
                a, b = np.searchsorted(f, [c - 2, c + 2]); taken[a:b] = True
    side = P[taken & (d > 4)].sum()
    db = lambda v: 10 * np.log10(v / note + 1e-30)
    return db(direct), db(side), note / P.sum()


def off_harmonic(x, f0, sr=SR):
    """Everything away from the note's harmonics, in dB under the whole."""
    f, P = spectrum(x, sr)
    d = np.abs(f - f0 * np.maximum(np.rint(f / f0), 1))
    return 10 * np.log10(P[d > 6].sum() / P.sum() + 1e-30)
