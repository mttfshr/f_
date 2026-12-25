# Tasks: f_luma_processor

_Written 2026-12-25 (Claude, offline). The module predates the spec folders and never had one; it went straight into stable on Matt's go. Reference: `docs/f-reference/f_luma_processor.md`._

- [x] T001 Built and in use since before 2026-07-10 (git); status "Working" per its reference doc, not looked at again for this move.
- [x] T002 Offline mirror and tests: `tests/modules/luma_processor/`. Hue tie-break fixed 2026-10-20 (`d48e4806`): grays and yellows had landed at a wrong hue. No bench file.
- [x] T003 2026-12-25: provenance section, parameter ranges in the doc, web link in the helpfile, helpfile box enlarged so the module is not cropped. Preflight 0 RED.

Open, holding nothing: native bypass (`G-bypass-native`); Matt's look at the helpfile.

- [ ] T004 Panel strip only (read from the patcher's cords 2026-12-25, Claude, offline; not seen in Max): the `mid_high` box is wired to inlet 2 of `luma_rslider.js` (falloff) instead of inlet 1, and the Falloff dial is not wired to the strip. Typing or sending the high end moves the picture but not the strip's handle, and changes the drawn shoulders instead. The shader gets the right values. Left as is for now (Matt, 2026-12-25).
