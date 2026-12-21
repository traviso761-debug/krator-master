# Town solids in a fight (`ktown_solids.gd`, 2026-12-18)

Fighters (party members and foes) in a town do not pass through its houses or walls.

- `KTownSolids` is built from a town's records: plan lots on their kit pieces' footprints, wall runs, modular-house
  footprints (`KModBuilder.footprint`) and furniture records (rugs left out). `segment_hit(a, b)` is the line check;
  arrows are to call it each flight step.
- `KPartyCombat.use_solids(S)`: `KNav.bake` cuts the solids from each side's nav mesh (the nav key includes `S.rev`, so a
  changed list rebakes); a goal inside a solid moves outside; the straight-line fallback goes round corners or stops
  short (`_clear_legs`); `_keep_out()` runs each frame after `_ease_apart`.
- `KPartyMember.step` and `KFightBody.step` call `solids.step_out(was, now)`: a step never ends inside (slid or held).
- Wired: `esper/es_town.gd fight_solids()` (from the same records as its colliders; gate passages open, landing stages
  and `tn-camp` walkable; `_more_solids(S)` for furniture and modular houses), handed to the fight by `es_fight._open`,
  so every `es_town` town (Esper, Battered Port, Erewhon, the isles) has it.
- Not wired: the Xanadu sphere's road fights (`xsphere/xs_party.gd`, which must apply the party's frame offset to the
  solids), and the party modes of Girder, Mav's Refuge and the Party Yard; no town feeds furniture or modular houses yet.
- Test: `tests/town_solids_fight_test.gd` (headless, 17 checks, with a negative run: solids off gives 550 and 33
  fighter-frames inside). It needs the git-ignored character pieces, the clip packs (LFS) and the kit packs: without them
  no fighter gets a figure or a strike. `esper_fight_test`'s "clock runs at real time" check is stale (the fight clock's
  cap is `KGamePace`'s 20 since e93897886).
