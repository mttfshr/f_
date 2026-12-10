"""
midside_mirror.py -- NumPy mirror of the future f_midside module
(.specify/f_midside/spec.md). No codebox exists yet; this is the arithmetic the
Phase 1 author translates. Textures are float32 (H, W, 4) RGBA.

Gates (Claude's proposals, NOT confirmed by Matt; see tasks.md Decisions):
  G4  s_encoding "midgray" (default): S' = 0.5 + (A - B)/2;  "signed": S = (A - B)/2
  G5  encode M = (A + B)/2;  decode A' = M + (S' - 0.5), B' = M - (S' - 0.5)
      (signed: drop the 0.5)
  G6  decode outputs clamp to 0..1; encode outputs are not clamped
  G7  R, G, B each encoded on their own; alpha 1
  G9  an empty second inlet (None): encode B = A; decode S' = 0.5 (signed: 0)

Texture orientation of the inlets: encode takes (A, B), decode takes (M, S).
Bypass (G8) is a routing rule, not arithmetic: inlet 0 on outlet 0, inlet 1 on
outlet 1. Tested in test_midside.py as `bypass`.
"""
import numpy as np

F32 = np.float32
ENCODINGS = ("midgray", "signed")


def _zero(s_encoding):
    if s_encoding not in ENCODINGS:
        raise ValueError(f"s_encoding must be one of {ENCODINGS}, got {s_encoding!r}")
    return F32(0.5) if s_encoding == "midgray" else F32(0.0)


def _alpha1(t):
    t[..., 3] = F32(1.0)
    return t


def encode(A, B=None, s_encoding="midgray"):
    """Codebox (one pix, two outlets): out0 = M, out1 = S (G5). Not clamped (G6)."""
    zero = _zero(s_encoding)
    A = np.asarray(A, F32)
    B = A if B is None else np.asarray(B, F32)          # G9
    half = F32(0.5)
    M = (A + B) * half
    S = zero + (A - B) * half
    return _alpha1(M.astype(F32)), _alpha1(S.astype(F32))


def decode(M, S=None, s_encoding="midgray", clamp=True):
    """Codebox: out0 = A', out1 = B' (G5), clamped to 0..1 (G6)."""
    zero = _zero(s_encoding)
    M = np.asarray(M, F32)
    S = np.full_like(M, zero) if S is None else np.asarray(S, F32)   # G9
    d = S - zero
    A, B = M + d, M - d
    if clamp:
        A, B = np.clip(A, F32(0.0), F32(1.0)), np.clip(B, F32(0.0), F32(1.0))
    return _alpha1(A.astype(F32)), _alpha1(B.astype(F32))


def scale_s(S, k, s_encoding="midgray"):
    """An edit that keeps zero as zero: S scaled about its zero by k (what a
    mid-gray-preserving gain on S does)."""
    zero = _zero(s_encoding)
    return (zero + F32(k) * (np.asarray(S, F32) - zero)).astype(F32)
