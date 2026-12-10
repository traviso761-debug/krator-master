# settlements/strongbow: known issues

Started by the 2026-12-07 sweep (`SWEEP-2026-12-07.md`), from the as-built run on `claude/asbuilt-arcologies-f98e9e`. The branch's
fixes are on `main` since 98cfb3900 (sweep 2026-12-08).

- [x] **The ring buildings' doors stood on an uncut ring wall, and their floors had no underside** (from inside a room you saw up to
  the drum skin). Fixed: `sbRoomsRingCuts()` feeds `SB_CUTS.rings` to `sbRingWallParts`, and `poly()` draws a `SOFFIT = .12`
  underside; the build-time hook `floor-undersides` (8ax4) now asserts it on every verify. Any one-sided floor polygon in an
  interior drawer may show the same (`kits/interiors` floors, Ledge and Shelf's KCLIFF rooms). `const SOFFIT` must stay above the
  block that reads it (a TDZ ReferenceError at build when the N6 block went above it).
- [ ] **Still open** (2026-12-08): 46 gallery doors not opened, 48 doors into a wall, 3 ring doors; the T2 bridge door, spokes 6.0
  and 6.1, and the rim floors. The reach check reads 13,450, likely missing adapter links rather than real faults: not judged.
- [ ] **The town's scrap Xanadu houses**: if they place interiors, `hollow=True` on the XAK bundle does **not** open them (the
  2026-12-07 entry here was wrong): hollow mode only swaps battered blocks that match a shell of the def's interiors-set item, and
  the scrap houses' `xBatW` blocks match none. Theodiga cut the doors instead (`8ay1b-th-town-doors.js`, `kits/xanadu/KNOWN_ISSUES.md`).
