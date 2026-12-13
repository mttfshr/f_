"""The header block at the top of an ideas/ note: read and validate it.

Format and field meanings are in the f-idea-note skill. Used by
generate_ideas_index.py, generate_idea_map.py and generate_dashboard.py.
"""
import re
import tomllib
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

EMOJI = {"concept": "⚪", "research": "🔵", "building": "🟡", "built": "🟢",
         "parked": "⏸", "superseded": "⚫", "process": "🧰"}
# theme key -> how the ideas/INDEX.md section heading begins
THEMES = {"audio": "Audio modules", "vector-field": "Vector field family", "geometry": "Conformal",
          "placement": "Discrete-item", "optics": "Optics", "gpu-gems": "GPU Gems",
          "simulation": "Simulation", "build": "Build process", "utilities": "Analysis utilities",
          "standalone": "Standalone research", "catch-all": "Scratchpad"}

# Optional `axes:` values (ideas/axes_of_investigation.md), in the order the map lays them out.
AXES = {"source": ["authored", "derived", "emergent"],
        "stage": ["matter", "light", "camera", "medium", "display", "percept",
                  "signal-generate", "signal-analyze", "signal-color", "signal-warp", "signal-filter", "signal-time", "signal-marks", "signal-mix", "signal-control"],
        "form": ["field", "object"]}
# "signal-*": beside the chain (makes or reworks a picture without modeling anything upstream), split by what it does to the signal.
# NOT_APPLICABLE: every axis the line gives no value for does not apply, as opposed to undecided.
NOT_APPLICABLE = "n/a"
AXIS_VALUES = {v for values in AXES.values() for v in values} | {NOT_APPLICABLE}


def bad_need(name):
    """True if a `needs:` value names no gate row, idea note or module."""
    if re.fullmatch(r"[GP]-[a-z0-9-]+", name):
        gates = ROOT / ".specify" / "gates.md"
        return not re.search(rf"^\| {re.escape(name)} \|", gates.read_text(), re.M)
    return not ((ROOT / "ideas" / f"{name}.md").exists() or (ROOT / "src" / name).is_dir())


class HeaderError(ValueError):
    pass


def known_tags():
    path = ROOT / ".specify" / "dashboard_tags.toml"
    return set(tomllib.loads(path.read_text()).get("tags", {})) if path.exists() else set()


def parse(text, name="note"):
    """The header as a dict (tags as a list), or None if the note has none."""
    if not text.startswith("---\n"):
        return None
    m = re.match(r"---\n(.*?)\n---\n", text, re.S)
    if not m:
        raise HeaderError(f"{name}: header is not closed")
    head = {}
    for line in m[1].splitlines():
        key, sep, value = line.partition(":")
        if not sep or key not in ("theme", "status", "checked", "summary", "tags", "axes", "needs") or key in head:
            raise HeaderError(f"{name}: bad or repeated header line: {line!r}")
        head[key] = value.strip()
    for key in ("theme", "status", "checked", "summary"):
        if not head.get(key):
            raise HeaderError(f"{name}: missing {key}")
    if head["theme"] not in THEMES:
        raise HeaderError(f"{name}: unknown theme {head['theme']!r}")
    if head["status"] not in EMOJI:
        raise HeaderError(f"{name}: unknown status {head['status']!r}")
    try:
        date.fromisoformat(head["checked"])
    except ValueError:
        raise HeaderError(f"{name}: checked is not a date") from None
    head["tags"] = [t.strip() for t in head.get("tags", "").split(",") if t.strip()]
    unknown = set(head["tags"]) - known_tags()
    if unknown:
        raise HeaderError(f"{name}: tags not in dashboard_tags.toml: {', '.join(sorted(unknown))}")
    head["axes"] = [a.strip() for a in head.get("axes", "").split(",") if a.strip()]
    unknown = set(head["axes"]) - AXIS_VALUES
    if unknown:
        raise HeaderError(f"{name}: unknown axis values: {', '.join(sorted(unknown))}")
    head["needs"] = [n.strip() for n in head.get("needs", "").split(",") if n.strip()]
    unknown = [n for n in head["needs"] if bad_need(n)]
    if unknown:
        raise HeaderError(f"{name}: needs names no gate row, note or module: {', '.join(unknown)}")
    return head


def read_all(folder=ROOT / "ideas"):
    out = {}
    for p in sorted(folder.glob("*.md")):
        head = parse(p.read_text(), p.name)
        if head:
            out[p.name] = head
    return out
