# settlements/theodiga: known issues

The pages are built by `kits/ancients` (`--target theodiga`, `--target theodiga-today`); their running notes are in
`kits/ancients/KNOWN_ISSUES.md`. Started by the 2026-12-07 sweep (`SWEEP-2026-12-07.md`).

- [ ] **The dam's plans disagree**: the generated `TH_ARC_PROGRAM` against the drawn dam. Open; it needs a redesign of the
  generated program, proposed as its own session (the arcologies session, `claude/asbuilt-arcologies-f98e9e`).
- [ ] **Theodiga today: the scrap houses' interiors were planned inside solid battered blocks**, the door leaf stood on the face:
  the XAK bundle was built without hollow walls. `kits/ancients/build.py` `th_xak()` asks `hollow=True` on the arcologies branch,
  not on `main` yet.
- [ ] **The plates' storeys are cut off for want of stairs** (`kits/ancients/KNOWN_ISSUES.md`, "As built"): Theodiga is on the plates.

## The Godot port (the Xanadu sphere; `claude/theodiga-port-ee8ddd`, 2026-12-08; `world/README.md`)

- [ ] **The crest terrace is cut, but nothing stands on it yet.** It is a floor at crest level beside the dam's east end
  (`xa_region_ground.gd` `TH_TERRACE_*`, xs01's agreement 2026-12-08). Gate Square, the Warden's House and the hostels still
  stand with the town on the east bench.
- [ ] **No way down from the bench yet**: the switchbacks, the cliff stair and the hoist to the crest are not built.
- [ ] **The salvage yards and silt fields on the gorge floor** are not laid. The town's salvage and silt heads stand on the
  bench's edge.
- [ ] **The town table's seat for Theodiga** (`towns.json` `s4zvgepuru`: x -104000, z -10000, seat -601.65) lies under the
  reservoir. The mount measures from the laid town's centre instead; the entry's owner (the sphere's towns table) should
  move its x, z and seat to the bench.
- [ ] **The town is about 2% short of the page's** on the 1:20 ground: 3,941 people against 4,019, the gate quarter the
  shortest (246 of 330) where the bench's gullies cross it. Every quarter is within 35% (`world/test-th-town-world.js`); the
  placement is re-searched (`lay_town.js --search-census`) whenever the sphere's ground or the crest terrace's ease changes.
- [ ] **Quitting while the town builds on its worker hangs the exit**: the build's RenderingServer calls wait on a main thread
  that has stopped. Found when the ground bake `godot/tools/theodiga_town_ground.gd` wrote its files and never exited, and the
  same thing happened when a test held the main thread. For now the mount does not auto-start in a headless run, and shots build
  the town at once (`mount_now`). Krator.exe quit within about 30 s of coming in range may still hang. The real fix is a build
  whose worker part makes no RenderingServer call, with the kit loads and materials done on the main thread.
  **It could also hide** in `ehighlands_open.gd`'s `_update_towns` (the same pattern) and in any WorkerThreadPool scene build.
- [ ] `godot/krator/xa_region_ground.gd` (xs01's file) still names the retired stand-in `godot/data/theodiga-dam` in a comment.
- Fixed here, and the same bug could be elsewhere (see the godot-worldbuilding pitfalls, section 35):
  - A town kit pack linked without its `.glb.json` drew 405 of 405 lots as massing boxes.
  - Variants missing from the pack fell to massing in `es_town` subclasses.
  - A test that held the main thread while a worker built the town deadlocked.
