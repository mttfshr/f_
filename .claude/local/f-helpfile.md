
- Copying a helpfile as a template: delete every `linecount` on its comment boxes. Max narrows a box until the
  text fills that many lines (f_splitscreen, seen 2026-12-19). A long unbroken web address then runs past the
  left panel, so keep the right column clear of it (x 438 worked).
- The reference doc also feeds the Max reference page (`build/generate_refpages.py`): `## What it does` or
  `## Concept`, `## How it works`, `## Notes and limits` and `## References` are what the page shows. Write
  them so they read without file paths or task IDs, which the generator removes. Regenerate after editing.
