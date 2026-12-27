"""build/generate_menubar.py: the shipped f_menubar files are current, and the placement checks fire."""
import copy
import re
import sys
import types
from pathlib import Path

ROOT = Path(__file__).parents[2]
sys.path.insert(0, str(ROOT / "build"))
import generate_menubar as g      # noqa: E402
from harness import run             # noqa: E402


def _parts():
    bar, menu = g.load_bar(), g.menu_gen.load_menu()
    return bar, menu, g.descriptions(g.menu_gen.README.read_text())


def _mutant(bar, **changes):
    m = types.SimpleNamespace(**{k: copy.deepcopy(getattr(bar, k)) for k in ("MENUS", "NAMES", "PORTS", "WORDS")})
    for k, v in changes.items():
        setattr(m, k, v)
    return m


def _refused(bar, menu, desc, words):
    try:
        g.data_of(bar, menu, desc)
    except g.BarError as e:
        assert words in str(e), str(e)
        return
    raise AssertionError(f"accepted; expected: {words}")


def test_shipped_files_are_what_the_generator_writes():
    patcher_text, js_text = g.generate()
    assert g.OUT_PATCHER.read_text() == patcher_text
    assert g.OUT_JS.read_text() == js_text


def test_every_menu_module_is_placed_once():
    bar, menu, desc = _parts()
    data = g.data_of(bar, menu, desc)
    placed = [i["mod"] for m in data for s in m["sections"] for i in s["items"]]
    assert sorted(placed) == sorted(m for _, items in menu.CATEGORIES for _, m, _ in items)


def test_placement_mistakes_are_refused():
    bar, menu, desc = _parts()
    dropped = [(n, [(t, m.replace("vf_warp", "")) for t, m in s]) for n, s in bar.MENUS]
    _refused(_mutant(bar, MENUS=dropped), menu, desc, "vf_warp is in the f_modules menu but in no section")
    doubled = [(n, [(t, m + " vf_warp" if t == "Cells" else m) for t, m in s]) for n, s in bar.MENUS]
    _refused(_mutant(bar, MENUS=doubled), menu, desc, "vf_warp is placed twice")
    untagged = {t: m.replace("vf_warp", "") for t, m in bar.PORTS.items()}
    _refused(_mutant(bar, PORTS=untagged), menu, desc, "vf_warp is marked in f_modules but has no PORTS tag")


def test_script_and_generator_agree_on_the_row_sizes():
    js = g.OUT_JS.read_text()
    for name in ("RH", "HEAD", "FOOT", "RESULTS"):
        assert int(re.search(rf"\b{name} = (\d+)", js).group(1)) == getattr(g, name), name


if __name__ == "__main__":
    sys.exit(run(globals()))
