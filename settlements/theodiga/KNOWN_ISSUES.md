# settlements/theodiga: known issues

The pages are built by `kits/ancients` (`--target theodiga`, `--target theodiga-today`); their running notes are in
`kits/ancients/KNOWN_ISSUES.md`. Started by the 2026-12-07 sweep (`SWEEP-2026-12-07.md`); updated by the 2026-12-08 sweep from
6f5265dbc (`claude/quizzical-heisenberg-e025de`, on `main`; review: `asbuilt/REVIEW.md`, "Status after the fixes").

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
- [x] **The dam's plans disagreed** (the generated `TH_ARC_PROGRAM` against the drawn dam): the dam is on one plan now
  (`theodiga_blueprint.py`, "THE DAM'S ONE PLAN": the sheets, `TH_ARC_PROGRAM` (`--export`) and buildDam's skips read it;
  `8zz0-th-arc-shell.js` draws the storeys' shells). `43-th-arc-program.js` is generated: don't hand-edit it.
- [x] **Theodiga today: the scrap houses' interiors were planned inside solid battered blocks**, the door leaf on the face. The
  12-07 fix (`hollow=True` in `th_xak()`) changed no finding and was reverted: hollow mode does not cover the scrap houses' `xBatW`.
  Fixed by door cuts on the flattened prototypes (`8ay1b-th-town-doors.js`, called in `8ay1-th-town.js` `proto()`).
- [ ] **The plates' storeys are cut off for want of stairs** (`kits/ancients/KNOWN_ISSUES.md`, "As built"), and the `ancients`
  as-built adapter has no stair links: every upper storey reads "cut off" (1,556 on the dam, 2,189 in the town). A tool gap
  (`tools/asbuilt/README.md`).
- [ ] **"Shell inside" on the arc gallery** (772): the probe insets the room's bbox, not its polygon, and the adapter classes the
  interiors pass's partitions (`aiPartW`) as arch. Expected until the probe is fixed (`tools/asbuilt/README.md`).
- [ ] **370 opened town doors come out under the kit's `vDoorLeaf` or `xPaint`**, 0.7-0.9 m above the probe point: not looked at on
  the page; the leaf or panel may hang in front of the new opening.
- [ ] **The Long Gallery** (a thin 454 m arc) shows no floor or ceiling at its 4 sample points each, and has no door of its own.

Constraints met fixing the dam (keep them in step when the plan changes):
- Storey h equal to the pitch puts the next slab's underside inside the room ("shorter" or "shell inside"): clear = pitch - 0.3.
- The inner crest blocks ran into the Dome's deck (THEODOME deck 420 m, 3.5 m thick, r 124): crest A stops at 416.5 (blueprint:58).
- buildDam's `notch()` test uses fbm: block -7 stands although the comments said the Notch took -13..-7; `fin_head_z0` counts it.
- The Stair of Descent's flights and block (41-th-descent.js: x >= 294.4, foot 40 m down) hit the gallery's east units and +13B:
  `STAIR_X`.
- A Vestry shrunk to clear a stair lost a pallet and failed the interiors audit (`dam/dome store: pallet 3 < 4`): keep a room's
  area when moving it.
- Ruin dressing scatters onto every FACE surface, the crest deck included (`mossOnSurface`, `vinesFromLedge`, `vinesOnRing` at
  H+12 with 60 m vines), so it lands in inhabited rooms; things that sat on the old solid blocks float once they are hollow (the
  light-tunnel slots `boxD`, which KRUINS catches; the cultural domes at H+12).
- Remove dressing without moving the stream: mark `KIT.items[name].length` before the call, filter after, decrement `tcur()`
  (77-dam.js).
