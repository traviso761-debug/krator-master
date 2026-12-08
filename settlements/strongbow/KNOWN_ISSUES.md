# settlements/strongbow: known issues

Started by the 2026-12-07 sweep (`SWEEP-2026-12-07.md`), from the as-built run on `claude/asbuilt-arcologies-f98e9e` (not on
`main` yet).

- [ ] **The ring buildings' doors stood on an uncut ring wall, and their floors had no underside** (from inside a room you saw up to
  the drum skin). Fixed on the arcologies branch: `sbRoomsRingCuts()` feeds `SB_CUTS.rings` to `sbRingWallParts`, and `poly()`
  draws a `SOFFIT = .12` underside. Any one-sided floor polygon in an interior drawer may show the same (`kits/interiors` floors,
  Ledge and Shelf's KCLIFF rooms).
- [ ] **Still open**: the gallery doors blocked 0.3-0.5 m past the door line, the T2 bridge door, spokes 6.0 and 6.1, and the rim
  floors.
- [ ] **The town's scrap Xanadu houses** come through the XAK bundle: if they place interiors, the bundle needs `hollow=True`
  (Theodiga today's houses were planned inside solid blocks without it: `kits/xanadu/KNOWN_ISSUES.md`).
