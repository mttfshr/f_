"""One look for every toggle and button (.specify/ui_layout/, Matt 2026-12-28).

apply_skin(boxes) restyles presented boxes in place. build_patcher.py runs it on every
build; the hand-written build scripts call it themselves. Bypass keeps its own look.

On/off toggle     live.text, fixed name, lit amber when on
Named choice      the same face, never lit: the text says which one is on
Momentary button  24 px round face (Max `button`, or a panel under a `ubutton`)
"""

AMBER   = [0.95, 0.65, 0.30, 1.0]      # the glyph ink (f_dial_glyphs.js)
FACE    = [0.2, 0.2, 0.2, 1.0]
EDGE    = [0.55, 0.55, 0.55, 1.0]
TEXT    = [0.8, 0.8, 0.8, 1.0]
ON_TEXT = [0.0, 0.0, 0.0, 1.0]
TOGGLE_H = 16.0
BUTTON_D = 24.0


def toggle_name(options):
    """The fixed name of an on/off pair ("Heal off" / "Heal on" -> "Heal"), else None."""
    if not options or len(options) != 2:
        return None
    off, on = (str(o) for o in options)
    if off.lower().endswith(" off") and on.lower().endswith(" on") and off[:-4] == on[:-3]:
        return off[:-4]
    return None


def _colors(b, **colors):
    saved = b.get("saved_attribute_attributes", {})
    for key, value in colors.items():
        b[key] = list(value)
        saved.pop(key, None)                 # a theme binding would win over the color


def _resize(b, h, w=None):
    x, y, ow, oh = b["presentation_rect"]
    w = ow if w is None else w
    b["presentation_rect"] = [x + (ow - w) / 2.0, y + (oh - h) / 2.0, w, h]


def _live_text(b):
    options = b.get("saved_attribute_attributes", {}).get("valueof", {}).get("parameter_enum")
    name = toggle_name(options)
    if name is None and options and [str(o).lower() for o in options] == ["off", "on"]:
        text = str(b.get("text", ""))             # a name already given stays
        name = text if text.lower() not in ("", "off", "on") else str(b.get("varname", "on")).replace("_", " ").title()
    momentary = b.get("mode", 1) == 0
    lit = not momentary and (name is not None or not options or len(set(map(str, options))) == 1)
    if name is not None:
        b["text"] = b["texton"] = name
    _resize(b, TOGGLE_H)
    _colors(b, activebgcolor=FACE, activetextcolor=TEXT,
            activebgoncolor=AMBER if lit else FACE, activetextoncolor=ON_TEXT if lit else TEXT)


CLEAR = [0.0, 0.0, 0.0, 0.0]


def apply_skin(boxes):
    """boxes: the patcher's `boxes` list of {"box": {...}}."""
    shown = [w["box"] for w in boxes if w["box"].get("presentation") and "presentation_rect" in w["box"]]
    # a ubutton and the panels drawing its face share one rect; take them before anything moves
    faces = {tuple(b["presentation_rect"]) for b in shown if b["maxclass"] == "ubutton"}
    controls = [b["presentation_rect"] for b in shown if b["maxclass"] in ("live.dial", "live.numbox")]
    for b in shown:
        kind = b["maxclass"]
        if kind == "comment":                    # a label over a control is centered on it
            x, y, w, h = b["presentation_rect"]
            if h <= 18.0 and any(0 < c[1] - y <= 32 and abs(c[0] + c[2] / 2 - x - w / 2) <= 5 for c in controls):
                b["textjustification"] = 1
            continue
        if str(b.get("varname", "")) == "bypass":
            continue
        if tuple(b["presentation_rect"]) in faces and kind in ("panel", "ubutton"):
            _resize(b, BUTTON_D, BUTTON_D)
            if kind == "ubutton":
                b["hltcolor"] = AMBER[:3] + [0.6]
            else:
                b["rounded"] = int(BUTTON_D)
                if b.get("background"):
                    b["bgcolor"] = list(FACE)
                    b["bordercolor"] = list(EDGE)
        elif kind == "button":
            _resize(b, BUTTON_D, BUTTON_D)
            _colors(b, bgcolor=FACE, outlinecolor=EDGE, blinkcolor=AMBER)
        elif kind == "live.menu" and b["presentation_rect"][2] <= 18.0:
            # a range selector, as Vsynth draws one: only the arrow, no box and no text
            _colors(b, activebgcolor=CLEAR, bordercolor=CLEAR, focusbordercolor=CLEAR, textcolor=CLEAR, tricolor=TEXT)
            _resize(b, 15.0, 15.0)
        elif kind == "live.text":
            _live_text(b)
        elif kind == "textbutton":
            _colors(b, bgcolor=FACE, textcolor=TEXT, bgoncolor=AMBER, textoncolor=ON_TEXT)
        elif kind == "live.toggle":
            _colors(b, activebgoncolor=AMBER)
