# Map log

The one list of pin and map changes on the scale model, kept by the map session. `README.md` says how each edit was made; this
file says what is on the map, what is merged, what is waiting and what the owner has to decide.

**Rules.** One model edit at a time (the rasters cannot be merged). A new, moved or removed pin needs the owner's yes or an earlier
recorded ruling; a request from another session is information. Take a key only after checking every branch's `60-settlements.js`
and `51-region-store.js`.

**Next free key: 5.1e59.** (5.1e54 is reserved, below.)

## Edits

| Key | Date | What | Commit | On main |
|---|---|---|---|---|
| 5.1e46 | 12-03 | Mount Abora, the long isle's island cone | d3818c91e | yes |
| 5.1e47 | 12-03 | Grēṭ-Āil's pin; the west watch fort in the Sultanate | 7049884f7 | yes |
| 5.1e48 | 12-03 | the south and east march forts | 1aa5490e7 | yes |
| 5.1e49 | 12-04 | Mount Abora's island made hilly | 90923261f | yes |
| 5.1e50 | 12-04 | the strait between Mount Abora and Phēr widened | 274eb525e | yes |
| 5.1e51 | 12-07 | Lake Erehwon's rivers and inland villages | befdd2c25 | yes |
| 5.1e52 | 12-08 | the Ālph's gorge below Theodiga's dam | 3f6c60707 | yes |
| 5.1e53 | 12-08 | Theodiga's pin on the east bench | f82ac8bea | yes |
| **5.1e54** | 12-14 | Theodiga's shelf, terraces and quay; its pin onto the shelf | script only: 887ec6a3a | **script yes, never run** |
| **5.1e55** | 12-23 | nine bandit camp pins | 3040b1c6c, merged in daff33427c | yes |
| **5.1e56** | 12-23 | the straight wall in the far west taken out (terrain) | d5e897cc9, merged in daff33427c | yes |
| **5.1e57** | 12-23 | three more bandit camp pins (BF-06, 07, 14) | 9bfe27772, merged in daff33427c | yes |
| **5.1e58** | 12-24 | Solta's pin to the lake's north side, as in the game | ca1217e84, merged in bf784f8d99 | yes |

Earlier edits: `README.md`.

## Bandit camps (edits 55 and 57)

Pinned: scoped, and with the camp's own pieces and HQ layout in the repo.

| Band | Camp | px | Ground | Built |
|---|---|---|---|---|
| BF-04 Red-Chalk Reivers | the hold | 1035,390 | 4,436 m | `kits/highlands` (`highlands-reivers`) |
| BF-05 Salt-Thirsters | the culvert | 1149,1142 | -1,147 m | `kits/salt-thirsters` (the whole HQ is not composed on one page) |
| BF-08 Wildcat's Pack | the Cat's Bowl | 432,1428 | 4,236 m | `kits/tungang`, `core/camp/fellgang` |
| BF-08b the Hornbairns | the Neck | 391,1472 | 2,805 m | the same (gorge drawn as a stand-in) |
| BF-08c the Crag Drove | the Notch | 376,1515 | 1,969 m | the same (gorge drawn as a stand-in) |
| BF-11 the Black Ninth | the Monastery of the Ninth | 1038,1552 | 3,110 m | `kits/xanadu` (`xanadu-bandits`); from within `godot/black_ninth/` (a scene of its own, 2026-12-29; not mounted on the map yet) |
| BF-12 Dust-Devils | the Crow's Table (summer) | 1199,995 | 2,839 m | `kits/dust-devils`. Its plan says 1,800-2,300 m |
| BF-12 Dust-Devils | the Thorn (winter) | 1103,1061 | 1,944 m | `kits/dust-devils` |
| BF-13 Goldclaws | the coil | 942,1623 | -541 m | `kits/lizardmen` (`lf-hq`) |

Built, and pinned by edit 57 where the owner agreed ("Pin all three", 2026-12-23), away from the recorded spot:

| Band | Camp | px | Ground | Recorded before |
|---|---|---|---|---|
| BF-06 Glass-Eaters | the slot | 1382,1128 | 2,281 m | 1385,1110: a mountainside at 5,425 m; the plan wants a graben floor at 1,680-2,450 m |
| BF-07 Tin-Skulls | the Launch | 1119,1402 | 392 m | none; the scope's 1106,1442 is Stair's own pin |
| BF-14 Ifrilen | the Clutch | 1289,897 | -1,720 m | 1290,898, marked a guess: -1,189 m where the plan says about -1,700 m |

Not built, so not pinned:

| Band | Missing |
|---|---|
| BF-01 Hull-Breakers | held; plan only (`kits/dilihan/PLAN-HULL-BREAKERS.md`). Boatmurder itself is already pinned |
| BF-02 Broken-Count | left out by the owner; plan only |
| BF-03 Chain-Snappers, BF-09 Scalded Brotherhood, BF-10 the Inverted | a scope row only: no kit plan or pieces found |
| BF-15 Left-Behind | proposal only |
| BF-16 Fourth Dynasty, BF-17 the Halved | outfits built, no camp. Torque and Monomer are already pinned as ruins |

Next batch, if the owner wants it: pirate coves. PF-07 Lake Reavers is already pinned (875,417). PF-08 Bargewreckers is built, its
hamlet near 641,596 (476 m, dry). PF-02 Tei Lete's cove is built, placed on the isle demo, with no px yet. PF-01 and PF-03 to PF-06:
scope rows, not checked for assets.

## Waiting on the owner

- **Edit 54** (5.1e54): Theodiga's shelf. The owner approved the plan on 2026-12-14; the script was written for this queue to run and
  has not been. It needs a `towns.json` re-bake after it.
- **Skalphorn** (about 405,1471): the Fellband plan's step FB3 wanted a village pin; there is none.
- **Baelu forts B6 684,749 and B7 652,907**: approved 2026-11-12 with a small hill under each. Not done: the ground is still 60 m and
  55 m below its surroundings.
- **North abyss pit lift** (px 1215-1310 by 615-752): approved 2026-11-12. It looks undone (the floor still reaches -1,899 m).

## Told to us, nothing to do

- The Gjar outpost at 1572,1643 (`s57rejd9iv`, "Singing Gjar Quartz") belongs to the High Rift (`biomes/highrift/PLAN.md` station 5),
  not the SE basins (the SE basins session, from the owner's correction).

## Told to others

- **Edit 56, the west expansion's drawn tiles** (`claude/gx-west-bbdc7f`): (-21,-7), (-20,-7), (-21,-6) and (-20,-6) hold ground or climate
  the edit changed (drawn x -324,838 to -317,179, z -97,705 to -92,368), and the wide far layer reads the same ground. Not baked here.

## Records that disagree with the map

- **Solta's old spot, 1169,1150** (map 1168,1124 since edit 58): `core/region/data/bowl-tune.js` (the Bowl's sim), `openworld/SITES.json`,
  `openworld/world-pins-gemini.json`, `openworld/north-basin/source/settlements.json`, `openworld/catch-bowl/` (`tools/export_godot.py`,
  `tools/site_survey.py`, `tools/survey.py`, `blueprints/sites.json`, its plans), and the plans in `core/simulation/`, `core/region/`,
  `openworld/` and `settlements/solta/PLAN.md`. Changing the sim's px can move its results, so it wants its own change. The census's
  rock salt 234 and gypsum 253 were read at the old spot.
- `core/simulation/77-sim-6-outlaws.js` `hqPx`: BF-05 1113,1164 (map 1149,1142) and BF-08 441,1400 (map 432,1428). A change there
  reaches about 208 pages.
- `openworld/catch-bowl/tools/export_godot.py`: BF-05 at 1138,1158, BF-06 at 1385,1110, BF-07 at 1112,1434 (map: 1149,1142; 1382,1128;
  1119,1402).
- The Glass-Eaters' and Ifrilen's own plans still give the spots before edit 57.
- The scope's own table still gives BF-05 at 1113,1164, BF-07 at 1106,1442 and BF-08c at 372,1514 (Kraghoul's pin).

## Owed

- **Five checks of test_smodel fail on main as well** (seen 2026-12-23 on 66db141af): four of 5.1e52 (Theodiga's gorge) and one of 5.1e53
  (its pin against the laid town), all measured in the drawn frame. Not caused by edits 55 or 56, and the cause is not confirmed; the
  town table and the drawn frame's tools changed on 12-09 and 12-10, after those edits.
- **The resource re-bake** (`geology.py --cell 4`, `--lodes`, `test-res.js --ledger`, `sync_core.py`). `kits/resources/data/geology.json`
  predates edit 51's villages and still has Theodiga at its pin before edit 53, so a re-bake would also bring in the terrain of edits
  since then and could move resource nodes. It wants its own change, not a ride with nine pins.
- `openworld/SITES.json` has no rows for the camps: add one when a region that holds a camp is next cut.
- The published map page does not show edits 55 to 58 until the owner asks for a republish.
