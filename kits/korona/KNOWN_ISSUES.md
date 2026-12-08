# kits/korona: known issues

- None in geometry, grounding, or materials: all 20 `ASSET` definitions (`40` variants) build with `0` errors, `0` NaNs, `min_y = 0.00 m`, and 100% packed library textures.
- `tools/kit_pack.py` and `core/tags/52-core-tags-vocab.js` registration are owned by the integration wave.
- The Silkhead chapterhouse (`extra/61-sh-chapter.js`, the chapters page): the porter's lodge (core/hall's record: 3 x 3 m inside the
  street wall at the gate) overlaps the gate's east pylon and the wall, and its roof shows over the wall; the record's, as on every
  engine's chapter. The palisade's stakes skip it.
- The chapter's own drum roof (`drumRoof`) stops the Order's cone at the lantern's ring: `KHALL.drawChapter`'s default lantern stands
  at 0.62 of the cone's height, inside the cone on a drum this wide (r 10.4 m), so it never shows; reported to core/hall, not fixed
  there (every chapter page would move).
- The chapter's walls are solid blocks (the drawer's): no window is cut through, the framing and frames are proud of the face; the
  press house and the expedition yard are drawn shapes, not catalog pieces (only the Order's pieces are placed with `F.furn`).
- Not placed in a town (C5): Silkhead has no city page yet.
- `tools/check_core_use.py` fails the kit: MISSING core/tags (TODO.md, "Open after the 2026-12-04 collected merge"; still red in
  the 2026-12-07 runs; a note named `biomes/korona`, the check names this kit). Take the module, or baseline it as
  `kits/beast-riders` is. Run the check over the other station kits built before the rule (throne, korona) at the same time.
