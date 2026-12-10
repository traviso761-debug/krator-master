# kits/marr — Known Issues & Deferred Work

- **City Assembly (`settlements/marr`):** Per owner instructions, only the kit (`kits/marr` + `kits/iziz-vernacular/src/73d-vern-docks.js`) is built in this pass; the full 20,000-soul city target (`settlements/marr`) is deferred to the city build pass.
- **Hollow Interiors (`kits/interiors/sets/marr.js`):** Buildings use `vnBody` so they are ready for hollow interiors when a `marr` interior furnishing set is added; on the kit sheet `VERN.interiors` is `false` so all exteriors render solid with room-card backed glazing.
- **The Order's chapterhouse (`mar_hall_chapter`, `dist/marr-halls.html`):** shown on its own page only; it is not placed in the city (`targets/city`) until core/hall's C5 (PLAN-CHAPTERHOUSES.md section 4). The ranges' hipped roofs meet as the drawer sets them (each range its own hip, the hips crossing at the corners) rather than as one mitred roof; the street-front iron gallery's little tile roof tucks under the ranges' eaves. Marr has no catalog culture, so the chapter's strongbox is Iziz's (`iziz_vassal_strongbox`); the desks and the radio console are the Order's (Oidong). The citrus in the court's urns are plain spheres (no flora socket on the sheet).
- **The halls target and the plain kit build each rewrite `build-inputs.json` with only their own record** (the halls target,
  19055fc12, does not share the record): whichever runs last leaves the other UNRECORDED (found by the 2026-12-07 integration
  round). The halls page was also missing from `page-packs.json`, so the build refused; that part is fixed (`page_pack.py
  record-drawn`, be1e6c0e0 on the integration line). The record clash is open, the halls target's owner's to fix. Check every
  kit given a `--target` or `--halls` page that round (kits/xanadu `--halls`/`--temples`, kits/highlands `--halls`,
  kits/iziz-vernacular `--halls`, kits/talia `--target keepwell`): its record must survive the plain build.
- **The governor's palace's storeys (2026-12-08, the as-built review, `palace/asbuilt/REVIEW.md`):** `maHollowTidy` (69n) no
  longer guesses storeys for a body whose item plans them: it took the plan's levels and drew no whole-block decks (they put
  the upper floor 1.19 m high and the ground ceilings 2.08 m low). The palace publishes `KBUILDCHECK['storey-y'].marr` (every
  slab, pavilion disc and roof ceiling within 0.35 m of the plan): 31 checked, 0 bad. The audience hall rises through both
  storeys (ceiling 10.98), and its record says so (the owner, "records say double": `kits/interiors/sets/marr.js`).
- **Fixed 2026-12-08 (554ca2a6d): the sim and Ring Sea bundle went into `dist/marr.html` twice.** Every target ran the post-pass
  over `dist/`, so `--target=halls` inserted the bundle a second time (7.76 MB against 6.95 MB) and the two targets' records
  disagreed. `build.py` (line 98) now skips a page whose bundle header is already there; the integration round carries an
  identical guard. Any `build.py` whose post-pass loops over `dist/` files for every target can do the same (grep `for _fname in`
  and `_h.replace(` in build.py files).
