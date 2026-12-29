#!/usr/bin/env python3
"""
helpfile_fit.py -- is a module's panel cropped by its own frame, or by the bpatcher embed in its helpfile?

Moved out of tests/build/test_generate_menu.py (preflight T010) so the tf_ test and build/preflight.py share
one implementation.  Read-only; never writes.

    content_extent(path)    ((frame w, frame h), (right, bottom) of everything else shown in presentation)
    embed_size(module, help_path)   (w, h) of the one bpatcher embed of f_<module>.maxpat in the helpfile
    check(module)           dict of the two comparisons for a shipped module (see below)

Rules (from the 2026-10-13 incident, f_tf_glyph / hatch / aniso_blur):
  * content may poke FRAME_SLACK px past the frame;
  * a centered label counts as wide as its text, not its box: a 50 px label box over a 34 px number box in the last
    column hangs past the frame with nothing drawn there (f_tf_strain's Gain, 2026-12-28);
  * the helpfile's bpatcher must be at least as large as the frame.
"""
import json
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
PATCHERS_DIR = REPO_ROOT / "package" / "patchers"
HELP_DIR = REPO_ROOT / "package" / "help"

FRAME_SLACK = 1.5
CHAR_W = 0.6            # width of one character, as a share of the font size: an estimate, on the wide side


def right_edge(b):
    """The right edge of what a presented box draws (its box, or a centered label's text)."""
    x, _, w, _ = b["presentation_rect"]
    if b.get("maxclass") == "comment" and b.get("textjustification") == 1:
        return x + (w + min(w, CHAR_W * b.get("fontsize", 12.0) * len(b.get("text", "")))) / 2
    return x + w


def content_extent(path):
    """((frame w, frame h), (right edge, bottom edge) of everything else shown in presentation)."""
    boxes = [b["box"] for b in json.loads(Path(path).read_text())["patcher"]["boxes"]]
    frame = max((b for b in boxes if b.get("maxclass") == "panel" and b.get("presentation")),
                key=lambda b: b["presentation_rect"][2] * b["presentation_rect"][3])
    right = bottom = 0.0
    for b in boxes:
        # f_panel_graph.js draws below the closed frame on purpose: the bpatcher clips it until its bar is clicked
        if b is frame or b.get("filename") == "f_panel_graph.js" or not b.get("presentation") or not b.get("presentation_rect"):
            continue
        r = b["presentation_rect"]
        right, bottom = max(right, right_edge(b)), max(bottom, r[1] + r[3])
    return tuple(frame["presentation_rect"][2:]), (right, bottom)


def embeds(module, help_path):
    """patching_rect [x, y, w, h] of every bpatcher in the helpfile that embeds f_<module>.maxpat."""
    boxes = [b["box"] for b in json.loads(Path(help_path).read_text())["patcher"]["boxes"]]
    return [b["patching_rect"] for b in boxes
            if b.get("maxclass") == "bpatcher" and b.get("name") == f"f_{module}.maxpat"]


def content_fits(frame, extent, slack=FRAME_SLACK):
    """(right fits, bottom fits) for content_extent()'s two results."""
    (fw, fh), (right, bottom) = frame, extent
    return (right <= fw + slack, bottom <= fh + slack)


def embed_fits(frame, embed_wh):
    """(width ok, height ok): the embed is at least the frame size."""
    (fw, fh), (ew, eh) = frame, embed_wh
    return (ew >= fw, eh >= fh)


def check(module, patchers_dir=PATCHERS_DIR, help_dir=HELP_DIR):
    """Both comparisons for module (name without the f_ prefix).

    Returns {"has_helpfile": bool, "frame": (w, h), "content": (right, bottom), "content_fits": (bool, bool),
             "embeds": int, "embed": (w, h) or None, "embed_fits": (bool, bool) or None}.
    "embed" is the first embed; "embeds" is how many were found (the tf_ test requires exactly one).
    """
    patcher = Path(patchers_dir) / f"f_{module}.maxpat"
    help_path = Path(help_dir) / f"f_{module}.maxhelp"
    frame, extent = content_extent(patcher)
    out = {"has_helpfile": help_path.exists(), "frame": frame, "content": extent,
           "content_fits": content_fits(frame, extent), "embeds": 0, "embed": None, "embed_fits": None}
    if out["has_helpfile"]:
        found = embeds(module, help_path)
        out["embeds"] = len(found)
        if found:
            out["embed"] = tuple(found[0][2:])
            out["embed_fits"] = embed_fits(frame, out["embed"])
    return out
