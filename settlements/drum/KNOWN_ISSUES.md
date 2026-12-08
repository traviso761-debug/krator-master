# settlements/drum: known issues

Started by the 2026-12-07 sweep (`SWEEP-2026-12-07.md`), from the as-built runs on `claude/asbuilt-arcologies-f98e9e` and
`claude/asbuilt-checks-d324df` (neither on `main` yet).

- [ ] **The merged shell is drawn uncut at its planned doors** (the post-apoc host: `kits/post-apoc/KNOWN_ISSUES.md`). With the 91g
  cutter on the arcologies branch, 1,834 of 1,894 doors are cut and 60 kept for cause. The checks branch, before 91g, records
  1,406 of 1,466 planned doors uncut as expected failures; recount once both are in.
- [ ] **Terrain and city earth read as structure in the as-built probe** (plinths and terrace benches gave false shell and height
  findings): the checks branch's adapters index them as ground (a745d2ff3).
- [ ] **Interiors are behind a query switch**: a tool that opens the page without it reads 0 rooms.
- [ ] Torus's crown-ring slabs sat on their floor's plane (`settlements/torus/KNOWN_ISSUES.md`): check Drum's rings for the same.
