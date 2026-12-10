# settlements/torus: known issues

Started by the 2026-12-07 sweep (`SWEEP-2026-12-07.md`), from the as-built runs on `claude/asbuilt-arcologies-f98e9e` and
`claude/asbuilt-checks-d324df`. The arcologies branch's fixes are on `main` since 98cfb3900 (sweep 2026-12-08).

- [x] **The Crown's lowest band: `crown_ring_0` and `crown_ring_1` slabs sat coplanar with or above the floor they cover**: the ring
  slabs were placed at the storey plane with no under-offset. Fixed (`UNDER_RING = 0.08` for `UNDER_RING_KINDS` in
  `8bf-torus-arcology-3d.js`; the probe now meets them at -0.08). Drum's and the other Vothic rings (Shim, Almua) may share the
  ring-slab pattern.
- [x] **Landings, catwalks and tie galleries 0.10-0.18 m over the plan, the portal avenue 0.16 m** (98cfb3900): the offsets are now
  +0.05 for catwalks and tie galleries and +0.07 for landings and `foot_portal_avenue`; the build-time hook `slabs-drawn`
  (`SLAB_TOL = 0.1`) reads 479 checked, 0 bad on a plain load. Any slab "lifted against z-fighting" with no plan tolerance (Drum's
  rings, Shim, Almua) may sit over its plan the same way.
- [ ] **An unnamed mesh about 1 m over the catwalk slabs** (still open 2026-12-08): 25 `barrel_catwalk`, 5 landings and 4 tie
  galleries read "drawn floor 112, record 111" from a surface named `?`. The trim above does not touch it. The mesh has no name or
  tag, so it can't be traced to its builder (it breaks the core/tags rule). Look for other parts drawn without `name` or tags, and
  for `?` meshes in other as-built reports.
- [ ] **Uncut doors**: 690 of 715 planned doors "no opening of the kit at it" (the post-apoc hook; `kits/post-apoc/KNOWN_ISSUES.md`),
  recorded as expected failures before the 91g cutter (now on `main`) cut the merged shell at its doors: recount.
- [ ] **Interiors are behind a query switch**: a tool that opens the page without it reads 0 rooms. Build-time checks are
  published on a plain load so the harness asserts them.
