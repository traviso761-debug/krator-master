# Known Issues (`kits/cascade`)

- **Broken ruin partitions are drawn with no door gap** (found 2026-12-07 by the Arckibuz session, not checked here):
  `src/56-av-interiors.js:175` takes `d = W.broken ? null : W.door`, which walls in every doorway in a broken partition. The
  kits/ancients fix (c3a23b153, `8zz-interiors.js`) keeps the stub's gap with no leaf, keeps stub rubble out of the door's
  half-width + 0.8 m, and clears scatter and salvage from planned doorways (`AIK.DOORWAY`). Count with
  `tools/asbuilt/asbuilt.py ... --no-snap`, then grep FINDINGS.md for `is not cut in the drawn wall`.

- Resolved during initial build (2026-11-24):
  - Non-overlapping `KDRAWN.grid` border patches around the `4 m` inner canal grid so coarse outer terrain triangles never bridge over the `-3.2 m` canal trenches.
  - Camera-independent `AV.ensureRecords('refurbished')` registers all 1,090 rooms across all 14 decks at boot while spawning Three.js interior geometry on demand (`X` storey cutaway or `C` vertical cross-section) to stay well within frame draw-call and triangle budgets.
