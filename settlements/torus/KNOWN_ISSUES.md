# settlements/torus: known issues

Started by the 2026-12-07 sweep (`SWEEP-2026-12-07.md`), from the as-built runs on `claude/asbuilt-arcologies-f98e9e` and
`claude/asbuilt-checks-d324df` (neither on `main` yet).

- [ ] **The Crown's lowest band: `crown_ring_0` and `crown_ring_1` slabs sat coplanar with or above the floor they cover**: the ring
  slabs were placed at the storey plane with no under-offset. Fixed on the arcologies branch (`UNDER_RING = 0.08` for
  `UNDER_RING_KINDS` in `8bf-torus-arcology-3d.js`; the probe now meets them at -0.08). Drum's and the other Vothic rings (Shim,
  Almua) may share the ring-slab pattern.
- [ ] **An unnamed mesh 1-2 m over the catwalk slabs**: 44 of 120 catwalks and 6 of 12 tie galleries meet a surface named `?<?`
  before the slab (itself at +0.10/+0.18). Open: the mesh has no name or tag, so it can't be traced to its builder (it breaks the
  core/tags rule). Look for other parts drawn without `name` or tags, and for `?<?` in other as-built reports.
- [ ] **Uncut doors**: 690 of 715 planned doors "no opening of the kit at it" (the post-apoc hook; `kits/post-apoc/KNOWN_ISSUES.md`),
  recorded as expected failures; the 91g cutter on the arcologies branch cuts the merged shell at its doors.
- [ ] **Interiors are behind a query switch**: a tool that opens the page without it reads 0 rooms.
