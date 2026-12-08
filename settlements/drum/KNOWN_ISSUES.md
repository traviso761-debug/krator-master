# settlements/drum: known issues

Started by the 2026-12-07 sweep (`SWEEP-2026-12-07.md`), from the as-built runs on `claude/asbuilt-arcologies-f98e9e` and
`claude/asbuilt-checks-d324df`. The arcologies branch's fixes are on `main` since 98cfb3900 (sweep 2026-12-08).

- [ ] **The merged shell is drawn uncut at its planned doors** (the post-apoc host: `kits/post-apoc/KNOWN_ISSUES.md`). With the 91g
  cutter, 1,834 of 1,894 doors are cut and 60 kept for cause. The checks branch, before 91g, recorded 1,406 of 1,466 planned doors
  uncut as expected failures; recount.
- [ ] **The tank pods are partly fixed** (98cfb3900): `kits/post-apoc/src/40-dw-small.js` now puts the pod floor at the record's
  height; 153 pieces and 29 floor findings are still open. Other post-apoc small dwellings whose record y and drawn floor come
  from separate constants may show the same.
- [ ] **Terrain and city earth read as structure in the as-built probe** (plinths and terrace benches gave false shell and height
  findings): the adapters index them as ground (a745d2ff3).
- [ ] **Interiors are behind a query switch**: a tool that opens the page without it reads 0 rooms.
- [ ] Torus's crown-ring slabs sat on their floor's plane, and its catwalks 0.10-0.18 m over the plan
  (`settlements/torus/KNOWN_ISSUES.md`): check Drum's rings for the same.
- [ ] **A cloud verify of Drum died in `cloud_lane.push`** (2026-12-08; vast22 dropped): an exit 1 from the push, not the page
  (`tools/CLOUD-LANE.md`).
