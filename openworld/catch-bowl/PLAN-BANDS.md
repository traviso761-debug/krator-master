# The Bowl's bands on the move: camps that strike, march, pitch and live off the land (plan, 2026-11-30)

The owner, 2026-11-30: *"work on building the camps and having them move around the map, collect resources, and take
down/setup camp in an embodied fashion, where the tent and other camp furniture is packed up and hauled to a new place
realistically."*

The four Dasri bands of `BOWL_TUNE.nomads` (`core/region/data/bowl-tune.js`; `PLAN-BLUEPRINTS.md` section 3): the Bani
Ghubar, Sabkha, Rakhm and Thalj, 58-67 people each, black goat-hair tents in the Tents kit's `desert` dress, a herd of 14
head a person, camels bred for the Train. Their round: **home in the cool months, out in the hot ones**, with a trip to
Jabal's market before the salt season. Today they are census rows and a valley economy: nothing draws them and nothing
moves them. This plan makes them bands on the region's ground, at 1:1, that the player can walk up to and watch.

## 1. Where they live

**The region host** (`godot/catch_bowl.tscn`, `godot/krator/catch_bowl.gd`): the Catch-Bowl at 1:1 on the scale model's
heights, walkable, with its sky, weather, rocks, flora and grass streamed round the camera. The bands are a module bound
to it as the rocks and flora are (`godot/krator/catch_bowl_bands.gd`, off by default for every other host): every band is
always somewhere on the map (a dot on the minimap, a dust plume on the march), and the one near the camera is embodied.

## 2. The pipeline: the year baked in node, replayed in Godot

As Esper and Solta: the data is made once in node from `core/camp` and `core/region`, and Godot replays it.

| Layer | Where | What |
|---|---|---|
| **Tracks** | `openworld/catch-bowl/tools/bake_band_tracks.py` → `godot/data/catch-bowl/band-tracks.json` | each band's ways between its range sites (winter ground, summer pasture, Jabal's market pitch), least-cost on the model's heights (`site_survey.route`), smoothed, with their heights; the camp sites themselves moved onto the gentlest cells within 2 km of water |
| **The year** | `openworld/catch-bowl/tools/bake_bands.js` (core/rand, core/space, core/camp, core/region) → `godot/data/catch-bowl/bands.json` | per band: the census (`KCAMP.census`), the tent program (`KCAMP.tentProgram`, desert dress), the camp at each site (`KCAMP.pitch`: every tent, pen and hearth as a record with a stable id), the beasts (`KCAMP.bandBeasts`/`packCap`: how many camels the tents' loads need), and **the op log for a year**: grazing moves within a range when the pasture round a camp is eaten down, the season's strikes, marches and pitches, the market trip; every op with its day and minute |
| **Godot** | `godot/krator/catch_bowl_bands.gd` and `godot/krator/bands/*.gd` | the band clock (a band's state at any minute is a pure function of the log, as `KCAMP.at`), the far view (dots, dust), the embodied camp near the camera |

## 3. What "embodied" means, piece by piece

- **A tent's life** has stages, each drawn: *pitched* (the kit's tent), *struck* (the roof cloth down and folded, the
  poles in a bundle, the guy ropes coiled: a folded-cloth roll and a pole bundle on the ground where it stood), *loaded*
  (the roll and the poles on a pack camel), *carried*, *unloaded* and *pitched* again. Striking is done in the kit's
  build order run backwards (the roof off first, the poles last), as `KCITY.constructMesh` reveals a building; pitching
  runs it forwards. The family that owns the tent does the work: the people walk to it, work at it, and lead its camel.
- **The furniture** goes with it: each household's goods (rugs, the loom, the water skins, the quern, the cooking pots,
  the chests) are a load that is packed into saddlebags beside the tent and slung on a camel; the hearth stones are left.
- **The camels** are the `desert-nomads` kit's `camel-pack` (bags and a rolled tent), one for every 150-180 kg of load,
  couched to be loaded and rising to go. The caravan goes in files of camels head to tail, a herder at each file's head,
  the herd of goats and sheep driven behind with dogs, at the slowest beast's pace (`KCAMP.pace`).
- **The march** follows the baked track: 15-25 km a day, a dry camp at dusk where no water is near (a few tents only,
  the rest of the loads left on the ground under guard), a full pitch at the new ground.
- **Living off the land**, while camped: the herd grazes outward from the camp by day and is penned at night; the pasture
  round the camp is eaten down by the tune's 1.4 kg a head a day against what the ground grows (the region's grazing
  field), and when it is spent within an hour's walk the band moves a few kilometres to fresh grass (`KCAMP.nextSite`).
  Water: the women and children fetch it in skins on donkeys from the source to the camp, morning and evening. Fuel:
  dung and brush gathered on the walk. Milk, meat and wool are the herd's offtake; the books close as `KCAMP.books`.

## 4. Stages

| Stage | What | Check |
|---|---|---|
| **B0 — data** | the tracks; the year's op log; the camps' layouts at every site; the loads and camels | node: every camp passes `KCAMP.check` (no overlap, all on the ground); every band at the market before day 300 and home by day 90; the loads fit the camels; the same year twice |
| **B1 — the pitched camp on the region** | `catch_bowl_bands.gd`: the four camps drawn where the clock puts them (tents, pens, hearths), far dots and dust on the march | headless: each band at its log's site on day 30; tents on the ground; no English `Label3D` |
| **B2 — strike, load, march, unload, pitch** | the tent stages, the loads, the pack camels in files, the herd, the people working and leading (`sim_crowd` figures) | headless: a forced strike at dawn ends with every tent's load on a camel and nothing left on the ground but the hearths; a forced pitch ends with every tent standing; GPU shots of each stage |
| **B3 — living off the land** | grazing and the pasture eaten down, the grazing moves, water and fuel fetched, the books | headless: a band moves to fresh grass when its pasture is spent; the books close to 0 |
| **B4 — performance** | the region's own gate with a band embodied near the camera | draw calls and frame time inside the region host's budget |

## 5. Core adoption

`core/camp` (census, program, pitch, beasts, world, books), `core/region` (the tune), `core/rand` (seeds), the Tents and
desert-nomads kits (packed `.glb`s), `krator/multikit_city.gd` (the kit pieces, with its build progress for the tent
stages), `krator/sim_crowd.gd` (the people), the region host's own modules. No English `Label3D`; no box people; integer
hashes only.

## 6. Progress

**B0 done** (2026-11-30): `bake_band_tracks.py` (the legs on `site_survey.route`: up 78, 68, 43 and 70 km; the grazing
ranges, five camps round each base), `bake_bands.js` (census, program, pitch at all 39 camps, the loads and 53 pack
camels a band, the year as one op log), `tests/test-bands.js` 14/14.

**B1-B2 built** (2026-11-30): `godot/krator/catch_bowl_bands.gd` on the region host (`--nobands` leaves it out; the kits
load the first time a band comes within 3.5 km, so the region starts as before), `godot/krator/bands/band_loads.gd`
(the cloth rolls and pole bundles, the camels at each tent, the caravan in three files, the halt's ring, the herd at one
head in five out by day and penned by night), `godot/krator/bands/band_people.gd` (the shared crowd's external pool, 24
Dasri: households carrying between tent and camels at a strike, leaders at the files' heads, riders seated, herders).
`godot/tests/catchbowl/bands_test.gd` 14/14 headless on a stub host. **Stand-ins until the props land**
(`PROPS-NEEDED.md` 1-17): the cloth roll and poles are primitives, the camels and herd are static kit meshes, the riders
use the chair `sit` clip, the carriers `walk_carry`.

GPU shots on the region host (the RTX lane, 2026-11-30): the camp the day before, the strike at 06:30 and 07:40, the
caravan on the march, the pitch at the summer pasture, the summer camp at noon from above and at eye level. The region's
trees stood inside the camps: every camp ground (39) is now a cleared disc the flora skips (`catch_bowl_flora.gd`
`clear_discs`, absent for every other host); `catch_bowl_test.gd` still passes.

Still to do: B3 (the pasture eaten down drawn, water and fuel fetched, the books), B4 (the region's gate with a band near).
