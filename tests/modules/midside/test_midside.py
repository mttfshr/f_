"""
test_midside.py -- tier-1 NumPy mirror tests for the future f_midside module
(.specify/f_midside/spec.md; tasks.md T012). The module has no codebox yet; the
mirror (midside_mirror.py) is the arithmetic the Phase 1 author translates.

Ground truth is independent of the mirror: every expected value below is the
spec's closed form worked by hand, evaluated in float64 or stated as an exact
constant, never read from the mirror.

  - US1-1 round trip: decode(encode(A, B)) == (A, B), both encodings, on noise,
    a gradient and an A == B pair. Float32 tolerance ROUNDTRIP_TOL (set at the
    first run, recorded in the tasks.md Record).
  - US1-2: A == B gives S' exactly 0.5 (signed: 0) and M == A.
  - US1-3: A = 1, B = 0 gives M = 0.5, S' = 1.0 (signed 0.5); decoded, A' = 1 and
    B' = 0 exactly. The case the idea note's decode got wrong.
  - US2: S scaled about zero by 0, 1, 2: k = 0 gives A' = B' = M; k = 1 the input;
    k = 2 doubles the difference (checked where the clamp does not bite).
  - US3-1: a still pair (the same frame twice) gives S' = 0.5 everywhere.
  - G9: empty inlet 1: encode B = A (M = A, S' = 0.5); decode S' = 0.5 (A' = B' = M).
  - G6/FR-005: decode clamps to 0..1, encode does not.
  - G7: channels are independent; alpha is 1 on every output.
  - G8: bypass routing (inlet 0 on out0, inlet 1 on out1) as a pure rule.
  - Mutations: the idea note's wrong decode (factor 2), a flipped sign and a
    dropped 0.5 must each FAIL the round trip, so the tests can see those bugs.

Tolerances: exact identities (A == B, A = 1 / B = 0, k = 0, empty inlet, clamps,
channel independence, alpha) 0.0; the float32 round trip ROUNDTRIP_TOL below.

Run through tests/run.sh only (the system python3 has no numpy).
"""
import sys

import numpy as np

from harness import check, note, run  # noqa: E402
from midside_mirror import F32, ENCODINGS, encode, decode, scale_s  # noqa: E402

H, W = 32, 48
# The round trip is M + (S' - 0.5) with M = (A+B)/2 and S' = 0.5 + (A-B)/2 in float32:
# three roundings of values in 0..1.5, each within 2**-24 * 1.5, so well under 1e-6.
ROUNDTRIP_TOL = 1e-6


def rgba(rgb):
    t = np.empty((H, W, 4), F32)
    t[..., :3] = np.asarray(rgb, F32)
    t[..., 3] = F32(1.0)
    return t


def noise(seed):
    return rgba(np.random.default_rng(seed).random((H, W, 3)))


def gradient():
    x = np.linspace(0.0, 1.0, W, dtype=np.float64)[None, :, None]
    y = np.linspace(0.0, 1.0, H, dtype=np.float64)[:, None, None]
    return rgba(np.concatenate([x + 0 * y, y + 0 * x, 0.25 + 0.5 * (x + y) / 2], axis=2))


def flat(v):
    return rgba(np.full((H, W, 3), v))


def maxerr(a, b):
    return float(np.abs(np.asarray(a, np.float64) - np.asarray(b, np.float64)).max())


def rgb_err(a, b):
    return maxerr(a[..., :3], b[..., :3])


PAIRS = {
    "noise": (noise(1), noise(2)),
    "gradient_vs_noise": (gradient(), noise(3)),
    "equal": (noise(4), noise(4)),
    "gradient_vs_flip": (gradient(), gradient()[:, ::-1].copy()),
}


def test_roundtrip_both_encodings():
    worst = 0.0
    for enc in ENCODINGS:
        for name, (A, B) in PAIRS.items():
            M, S = encode(A, B, enc)
            A2, B2 = decode(M, S, enc)
            e = max(rgb_err(A2, A), rgb_err(B2, B))
            worst = max(worst, e)
            check(f"{enc} {name} round trip", e, ROUNDTRIP_TOL)
    note("worst round-trip error (float32)", f"{worst:.3e}")


def test_equal_pair_is_the_identity_pair():
    A = noise(7)
    for enc, zero in (("midgray", 0.5), ("signed", 0.0)):
        M, S = encode(A, A.copy(), enc)
        check(f"{enc} S is exactly zero", maxerr(S[..., :3], zero), 0.0)
        check(f"{enc} M == A exactly", rgb_err(M, A), 0.0)


def test_one_and_zero_case():
    A, B = flat(1.0), flat(0.0)
    M, S = encode(A, B, "midgray")
    check("midgray M = 0.5", maxerr(M[..., :3], 0.5), 0.0)
    check("midgray S' = 1.0", maxerr(S[..., :3], 1.0), 0.0)
    A2, B2 = decode(M, S, "midgray")
    check("midgray A' = 1", maxerr(A2[..., :3], 1.0), 0.0)
    check("midgray B' = 0", maxerr(B2[..., :3], 0.0), 0.0)
    M, S = encode(A, B, "signed")
    check("signed M = 0.5", maxerr(M[..., :3], 0.5), 0.0)
    check("signed S = 0.5", maxerr(S[..., :3], 0.5), 0.0)
    A2, B2 = decode(M, S, "signed")
    check("signed A' = 1", maxerr(A2[..., :3], 1.0), 0.0)
    check("signed B' = 0", maxerr(B2[..., :3], 0.0), 0.0)


def test_closed_form_values():
    """Encode against the spec's formulas in float64, on a pair whose values are exact in binary."""
    A = rgba(np.array([0.25, 0.5, 0.75]))
    B = rgba(np.array([0.75, 0.5, 0.125]))
    M, S = encode(A, B, "midgray")
    check("M closed form", rgb_err(M, rgba(np.array([0.5, 0.5, 0.4375]))), 0.0)
    check("S' closed form", rgb_err(S, rgba(np.array([0.25, 0.5, 0.8125]))), 0.0)
    M, S = encode(A, B, "signed")
    check("signed S closed form", rgb_err(S, rgba(np.array([-0.25, 0.0, 0.3125]))), 0.0)


def test_s_scaled_about_zero():
    # a small difference so the clamp never bites at k = 2
    A = rgba(np.random.default_rng(11).random((H, W, 3)) * 0.2 + 0.4)
    B = rgba(np.random.default_rng(12).random((H, W, 3)) * 0.2 + 0.4)
    for enc in ENCODINGS:
        M, S = encode(A, B, enc)
        A0, B0 = decode(M, scale_s(S, 0.0, enc), enc)
        check(f"{enc} k=0: A' == M", rgb_err(A0, M), 0.0)
        check(f"{enc} k=0: B' == M", rgb_err(B0, M), 0.0)
        A1, B1 = decode(M, scale_s(S, 1.0, enc), enc)
        check(f"{enc} k=1: input back", max(rgb_err(A1, A), rgb_err(B1, B)), ROUNDTRIP_TOL)
        A2, B2 = decode(M, scale_s(S, 2.0, enc), enc)
        want = 2.0 * (A[..., :3].astype(np.float64) - B[..., :3].astype(np.float64))
        got = A2[..., :3].astype(np.float64) - B2[..., :3].astype(np.float64)
        check(f"{enc} k=2: difference doubles", float(np.abs(got - want).max()), 4 * ROUNDTRIP_TOL)


def test_still_pair():
    frame = noise(21)
    _, S = encode(frame, frame.copy(), "midgray")
    check("still pair S' == 0.5 everywhere", maxerr(S[..., :3], 0.5), 0.0)


def test_empty_second_inlet():
    A = noise(31)
    M, S = encode(A, None, "midgray")
    check("encode empty B: M == A", rgb_err(M, A), 0.0)
    check("encode empty B: S' == 0.5", maxerr(S[..., :3], 0.5), 0.0)
    M, S = encode(A, None, "signed")
    check("encode empty B signed: S == 0", maxerr(S[..., :3], 0.0), 0.0)
    for enc in ENCODINGS:
        A2, B2 = decode(A, None, enc)
        check(f"decode empty S ({enc}): A' == M", rgb_err(A2, A), 0.0)
        check(f"decode empty S ({enc}): B' == M", rgb_err(B2, A), 0.0)


def test_clamp_rules():
    # decode: M = 0.5, S' edited far out: both outputs stay in 0..1
    M = flat(0.5)
    A2, B2 = decode(M, flat(2.0), "midgray")   # S' = 2: d = 1.5, unclamped A' = 2, B' = -1
    check("decode clamps A' high", maxerr(A2[..., :3], 1.0), 0.0)
    check("decode clamps B' low", maxerr(B2[..., :3], 0.0), 0.0)
    # encode: unclamped for out-of-range input (A = 1.5, B = -0.5): M = 0.5, S' = 1.5
    M, S = encode(flat(1.5), flat(-0.5), "midgray")
    check("encode M not clamped (0.5)", maxerr(M[..., :3], 0.5), 0.0)
    check("encode S' not clamped (1.5)", maxerr(S[..., :3], 1.5), 0.0)
    # the unclamped decode would leave 0..1 here (so the clamp is what is tested, not luck)
    Au, _ = decode(M, S, "midgray", clamp=False)
    check("unclamped decode leaves 0..1 (A' = 1.5)", maxerr(Au[..., :3], 1.5), 0.0)


def test_channels_independent_and_alpha():
    A, B = noise(41), noise(42)
    M, S = encode(A, B)
    B_edit = B.copy()
    B_edit[..., 1] = F32(1.0) - B_edit[..., 1]       # change green only
    M2, S2 = encode(A, B_edit)
    check("red M unchanged by a green edit", float(np.abs(M2[..., 0] - M[..., 0]).max()), 0.0)
    check("blue S unchanged by a green edit", float(np.abs(S2[..., 2] - S[..., 2]).max()), 0.0)
    for enc in ENCODINGS:
        for t in (*encode(A, B, enc), *decode(M, S, enc)):
            check(f"alpha is 1 ({enc})", float(np.abs(t[..., 3] - 1.0).max()), 0.0)
            assert t.dtype == np.float32 and t.shape == (H, W, 4)


def bypass(in0, in1):
    """G8: bypass puts inlet 0 on outlet 0 and inlet 1 on outlet 1 (routing rule, no arithmetic)."""
    return in0, in1


def test_bypass_routing():
    A, B = noise(51), noise(52)
    o0, o1 = bypass(A, B)
    check("bypass out0 is inlet 0", rgb_err(o0, A), 0.0)
    check("bypass out1 is inlet 1", rgb_err(o1, B), 0.0)


def _roundtrip_err(dec):
    worst = 0.0
    for enc in ENCODINGS:
        for A, B in PAIRS.values():
            M, S = encode(A, B, enc)
            zero = 0.5 if enc == "midgray" else 0.0
            A2, B2 = dec(M, S, zero)
            worst = max(worst, rgb_err(A2, A), rgb_err(B2, B))
    return worst


def test_mutations_are_detected():
    """A wrong decode must fail the round trip, so these tests can see the bugs."""
    mutants = {
        "note_factor_2": lambda M, S, z: (M + 2 * (S - z), M - 2 * (S - z)),
        "sign_flip": lambda M, S, z: (M - (S - z), M + (S - z)),
        "no_zero_offset": lambda M, S, z: (M + S, M - S),
    }
    # the real decode, written the same way, must pass
    check("real decode passes", _roundtrip_err(lambda M, S, z: (M + (S - z), M - (S - z))), ROUNDTRIP_TOL)
    for name, dec in mutants.items():
        e = _roundtrip_err(dec)
        note(f"mutation '{name}' worst error", f"{e:.3e}")
        if not e > 1e-3:
            raise AssertionError(f"mutation not detected: {name} (error {e:.3e})")


if __name__ == "__main__":
    sys.exit(run(globals()))
