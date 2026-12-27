#!/opt/homebrew/bin/python3.13
"""
sync_thumbs.py -- copy the notebook thumbnails into package/media/thumbs for f_Launch.

Source: the mattfisher.io repo (its scripts/render-f-thumbs.mjs renders one frame per notebook
cell, from the Python mirror, not from Max). The package cannot depend on that repo, so the
copies are committed here, downscaled to SIZE px (2x the size f_Launch shows them) and renamed
f_<module>_thumb.png so they cannot collide with other files on Max's search path.

Usage:
    build/py.sh build/sync_thumbs.py [source_dir]     # needs macOS `sips`
then  build/py.sh build/generate_launch.py
"""
import subprocess
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).parent.parent
SOURCE = REPO_ROOT.parent / "mattfisher.io" / "docs" / "public" / "f-notebook" / "thumbs"
OUT = REPO_ROOT / "package" / "media" / "thumbs"
PATCHERS = REPO_ROOT / "package" / "patchers"
ALIASES = {"fluid": "vf_fluid", "cores": "singularities"}  # cell id -> module name, less f_
SIZE = 128


def main(argv):
    source = Path(argv[0]) if argv else SOURCE
    pngs = sorted(source.glob("*.png"))
    if not pngs:
        print(f"ERROR: no PNGs in {source}", file=sys.stderr)
        return 1
    OUT.mkdir(parents=True, exist_ok=True)
    written, skipped = set(), []
    for png in pngs:
        module = "f_" + ALIASES.get(png.stem, png.stem)
        if not (PATCHERS / f"{module}.maxpat").exists():
            skipped.append(png.name)
            continue
        dest = OUT / f"{module}_thumb.png"
        subprocess.run(["sips", "-Z", str(SIZE), str(png), "--out", str(dest)], check=True,
                       stdout=subprocess.DEVNULL)
        written.add(dest)
    for old in set(OUT.glob("*_thumb.png")) - written:   # keep one the site lacks while its module exists
        if not (PATCHERS / f"{old.name.removesuffix('_thumb.png')}.maxpat").exists():
            old.unlink()
    print(f"{len(written)} thumbnails in {OUT.relative_to(REPO_ROOT)}"
          + (f"; no patcher for: {', '.join(skipped)}" if skipped else ""))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
