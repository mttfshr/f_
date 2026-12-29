# Panel layout pass

The list, with item numbers, is `review.md` (2026-12-28). Matt: all panels are in scope, menus go under the title
and above the dials; start with the builder, per-module moves wait.

## Builder (offline by Claude, 2026-12-28; not looked at in Max)

- [x] T001 One toggle and button look: `build/skin.py`, run by the builder and the hand-written build scripts (D1-D4)
- [x] T002 Several title-bar toggles (C3)
- [x] T003 `menu_row` key; no module uses it yet (M)
- [x] T004 `panel_graph` `rect` key, inline graph; no module uses it yet (E)
- [ ] T005 Matt looks in Max: `scratch/ui_layout/look_builder.maxpat`

## Waiting

- [ ] T006 Audio modules' Bypass is still a text button, not the round toggle (D5): the change also touches its wiring
- [ ] T007 `f_masonry` and `f_texrouter` did not get the skin: they do not reproduce from their definitions
- [ ] T008 Per-module moves (B, C, M, E), when Matt says
- [ ] T009 Open for Matt: range selectors stay by their dials (M5), `blend` Mix stays a dial (B7), renames (F)
- [ ] T010 Glyph rows: a row with one glyph has them all (Matt, 2026-12-28; `review.md` R, 15 modules)
