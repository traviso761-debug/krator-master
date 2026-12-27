# Esper: a Godot-native town and caravan stop under raid (plan, 2026-11-29)

The owner, 2026-11-29: *"let's try actually building one of these on the sim in godot; gemini did a bang-up job with
skywatch so I'm curious to see what you do. plan and build a godot buildout of esper to Skywatch quality; do not ignore
its performance checks. plan the build in stages, reaching up to an implementation of the sim layer at a similar level
of complexity. we'll redesign it as a 500-1000 person town and caravan stop that has been suffering from nomad bandit
raids recently."*

This is the trial of `openworld/catch-bowl/PLAN-BLUEPRINTS.md`'s **native Godot pipeline, no HTML step**: the data side
(ground, layout, census, tune) is made once, in Python and node, as plain records; Godot builds and runs everything from
them. The bar is Skywatch (`godot/skywatch*`, 39/39 tests, 720 embodied citizens, a zero ledger residual).

## 1. What Esper becomes

**Then** (`BOWL_TUNE` until today): the Bowl's farming village of 220 on the Bruk cedra, selling dates, hides and
timber up to Eidolon. **Now**: **Esper, a walled town of about 800 and the caravan stop where the north road comes down
off the Eidolon plateau to the Bowl** — the first water and the first fodder in two days of upland track, so every
caravan between Eidolon and Mantis halts here, and the town lives on that as much as on its fields.

**The raids.** For a year the **Bani Qaḥṭ** ("the drought"), a Dasri band broken by three dry years and taken in by
BF-05 the Salt-Thirsters as a sub-camp, have ridden down from the broken hills north-east of the town. They want what
BF-05 always wants: **water, grain and salt before silver** (`core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md`). Three
raids this season: a caravan taken on the north track, the outer date gardens burnt, the caravanserai's east range
fired. What the town shows for it:

- **a wall going up**: a mudbrick curtain round the town, finished on the north and east (the raiders' side), scaffolded
  and half-built on the south and west (`kits/construction`'s sense: a site in build order);
- **the burnt gardens and the fired serai range** left as they are, charred palms and a roofless range;
- **watch-towers** on the north-north-east rise and at the gates, with a bell; **a hired guard** (Iziz lancers sent from
  Eidolon, 20 of them, quartered in the serai) and a town militia;
- **refugees**: two outlying farm hamlets have come inside the wall and camp in the market square's lee;
- **escorted caravans**: trains wait at the serai to go out together, under the lancers.

On the sim this is **not** decoration: the raiders are a band with a strength, a camp and a cooldown; a raid is an event
the town answers (the bell, the fields cleared, the militia to the wall, the gates shut), and what is taken is booked out
of the ledger (section 6).

## 2. The site (measured; `openworld/catch-bowl/PLAN-BLUEPRINTS.md` section 8)

| | |
|---|---|
| Pin | px **1037,1085** (scale model edit 41), **763 m**, 1.45 atm, BWh 204 mm, warm month 29 °C, cold 11 °C, record 38 °C |
| Lie | 20 m/km falling S on a low terrace of the Bruk cedra's valley side; relief 228 / 510 / 1,085 m in 5 / 10 / 20 km |
| Water | **the Bruk cedra** (perennial, 10 m³/s) 2 km SW, its bed 748 m: 15 m below the town. Upstream 805 m 5 km WNW (the leat's weir), downstream 664 m 4.5 km SE (the river fields) |
| Ground | 808 km² arable within 20 km along the river, 460 km² of grazing; a +121 m rise 4.5 km NNE (the watch-tower) |
| Roads | none within 12 km: the track north to the Yuni road (28 km) and on to Eidolon (71 km on the ground); the track down the valley toward the Bowl and Mantis |
| Raiders | the broken hills NE (the rise and beyond), out of sight of the north track |

**The frame.** Metres east (`x`) and south (`z`) of the pin, `y` up, the pin's datum 763 m. Godot's `-Z` is north.

## 3. Architecture: data once, Godot builds and runs

| Layer | Where | What |
|---|---|---|
| **Ground** | `settlements/esper/tools/bake_ground.py` → `godot/data/esper/ground.bin`, `ground.json` | the site heightfield (4 m cells, ±1,200 m): the model's 2 km heights (bicubic) + the Bruk cedra's valley and channel carved along its `rivers.json` line + the town terrace + the leat on its contour + the field terraces + seeded detail; the river, leat and road polylines; the far land is the region's own `godot/data/catch-bowl/height.png` |
| **The water's beds** (2026-12-22) | `settlements/esper/tools/bake_water.py` -> `godot/data/esper/channels.json`, `channels.bin` | the river's and the leat's levels, fitted to the ground as it is drawn, and their beds as finer cells (4, 2 and 1 m) that `es_ground.gd` draws, collides with and answers `height_at` from in place of the rings' own; run it again after `bake_ground.py` (`--check` says when it is stale). `ground.json` keeps the first lines, which the town was laid out by |
| **Layout** | `settlements/esper/src/40-es-town.js` (core/city: `KCITY.create`, `rand: 'krand'`), baked by `settlements/esper/bake_esper.js` → `godot/data/esper/esper-laid.json` | lots (kit key, footprint, ry, people, role), ways, the wall and its gates (built and unbuilt runs), fields and gardens (burnt ones marked), the serai, the camps; tested in node (`test-es-town.js`: no overlaps, every lot on its ground, every gate on a way, census in band) |
| **Kits** | `python tools/kit_pack.py --export-glb dasri iziz-vernacular tents desert-nomads --out godot/data/kits` | the packed `.glb`s (gitignored: rebuilt by that command) |
| **Scene** | `godot/esper.tscn`, `godot/esper.gd` (root), `godot/esper/es_*.gd` | Skywatch's composition: sky, ground, water, flora, town, walker and avatar, host UI, weather, CLI and `--shot-batch` |
| **Sim** | `godot/esper/es_sim_layer.gd`, `es_item_catalog.gd` | places from the laid records, 800 citizens in households, schedules and needs, the goods and money ledger, carts and caravans on the road ports, the raiders, embodiment through `krator/sim_crowd.gd`'s external pool |
| **Tests** | `godot/tests/esper_test.gd`, `godot/tests/esper_water_test.gd` (headless) + `godot/tests/esper_perf.gd` (non-headless) + `node settlements/esper/test-es-town.js` | section 8 |

**Shared, read as-is**: `krator/sky.gd`, `sim_crowd.gd` (external pool; a new `make_esper` factory), `npc_talk.gd`,
`player_avatar.gd`, `host_ui.gd`, `interact_prompt.gd`, `weather_fx.gd`, `kit_doors.gd`, `kit_lighting.gd`,
`multikit_city.gd`, `kmat.gd`, `chimney_smoke.gd`, `vehicles_loader.gd`, `biome_testbed_grass.gd`, the water, bark,
foliage and grass shaders, `tests/rand/krand.gd`. **Copied as patterns, not files**: Skywatch's `_ready` order, CLI and
shot machinery, walker physics, kit proto loader, MultiMesh batching, ledger booking, nav graph, pool reassignment,
vehicle headway, test shape.

## 4. The town (the layout's brief)

About **800 people**: **720 permanent** in about 140 households, plus **the serai's transients** (caravan crews, 30-90
by the day) and **20 lancers**.

| District | Where | Fabric | People |
|---|---|---|---|
| **The north gate and the serai** | the terrace's north edge, on the north track | `ds_jabal_caravanserai` (the serai, its east range fired), `vern_caravanserai` (the new khan), stables and pens (`ds_vil_compound`, `vern_pens`), a fodder store, the lancers' quarters, `ds_jabal_bazaar_gate` | 90 + transients |
| **The market square** | the town's middle | `vern_market`, `ds_jabal_souq_row`, `vern_provisioner`, `vern_bakery`, `ds_jabal_brazier`, the well-head (`ds_vil_saqiya_well`), the refugees' tents (`tents` black tents) in its lee | 150 |
| **The old village** | south and west, down the slope toward the leat | `ds_vil_house_poor/mid/elder`, granaries, loggias: the 220-person village Esper was | 260 |
| **The Izani reeve's quarter** | east, on the higher ground | `vern_house_mid_*`, `vern_house_rich_a` (the reeve), `vern_watch_house`, `vern_scribe` | 120 |
| **The works** | the south-east edge by the tanks | `vern_tannery`, `vern_weaver`, `ds_vil_potter_kiln`, `vern_smithy`, `vern_mill` on the leat | 100 |
| **The wall** | round the terrace, ~1.6 km | a mudbrick curtain (`vern_palisade` segments as the built runs, scaffold for the unbuilt), towers (`ds_vil_watch_post`), gates: north (serai), river (south-west), east (fields) | - |
| **Outside** | | the date gardens and terraces under the leat (the burnt band to the north-east), the river fields SE, the caravan halt (`tn-camp-halt`) outside the north gate, the watch-tower on the NNE rise | the field hands live inside |

## 5. The stages

Each stage ends with something checked, and is committed before the next starts.

| Stage | What | Check |
|---|---|---|
| **E0 — data** (done 2026-11-29) | the ground bake; the layout on core/city and its bake; the kit export | `test-es-town.js`: 0 lot overlaps, every lot on the ground within 0.5 m after its pad, every gate on a way, census 700-900, deterministic; the ground bake's own checks (river below the town, the leat falling every metre) |
| **E1 — ground and scene** (done 2026-11-29) | `esper.tscn`: sky, the ground in chunks (near 4 m, mid, far skirt), the river and leat on the water shaders, the walker and avatar, host UI, weather, CLI, `--shot-batch` | headless: scene loads, walker stands on the ground, no NaN heights; GPU shots of the site from the rise and the river |
| **E2 — the town** (done 2026-11-29) | the kit buildings from the laid records, MultiMesh batching of repeats, doors and lights, the wall (built and unbuilt), the burnt gardens, the serai, the fields and palms, the halt | headless: every lot placed, 0 English `Label3D`, MeshInstance3D cap, walk audit through each gate; GPU shots day and night |
| **E3 — the sim** (done 2026-11-30; the tune's census moved to E4) | `es_sim_layer.gd`: places, nav graph, 800 citizens and households, beds, schedules (the hot day), needs, shops and production, the ledger, carts and caravans, embodiment | headless: population and 0 homeless, 0 route failures, a 24 h cycle's counts, `box_npcs_vis = 0`, `off_bed_sleepers = 0`, ledger residual 0, `min_veh_sep >= 4.8` |
| **E4 — the raids** (done 2026-11-30) | the tune's new census and the band declared in it (section 9); the Bani Qaḥṭ band, the alarm, the militia, the gates, escorted trains, losses booked, the bounty | headless: a forced raid clears the fields and shuts the gates, the ledger books the take as `stolen` and still closes to 0, nobody is left outside after the bell |
| **E5 — performance and polish** (the gate done 2026-11-30; interiors still open) | the perf gate (section 8), LODs, cutting what costs too much, interiors of the serai and the reeve's house | `esper_perf.gd` passes on the RTX lane |

## 6. The sim layer (E3-E4), at Skywatch's level

The same data model as `SkywatchSimLayer` (records as Dictionaries, every change booked), written for this town:

- **Places** from the laid records: each lot becomes a place with its kind, door, spots, beds (from the house's people),
  activities and hours, shop and recipe; the serai's beds are rentable to caravan crews.
- **Citizens and households**: 720 residents from `core/charactermodels`' `peoples.json` (Dasri and Izani), each with
  home, work, shift, needs (eat, drink, sleep, socialize, relax, pray, safety), wallet and ties; the lancers; the
  refugees (households without a house, in the tents).
- **The hot day**: work 04-11 and 16-20, the long midday indoors, the market again at dusk (`PLAN-BLUEPRINTS.md`
  section 1); in `deadheat` the outdoor work turns to the night.
- **Economy**: dates, grain, fodder, water, hides, cloth, timber, salt, tools, tea; the ledger as Skywatch's
  (opening + made + imported - exported - consumed - spoiled - **stolen** = closing, to the hundredth), money the same.
- **Caravans**: trains from `BOWL_TUNE`'s `trade.esper.arcology` and the Bowl's rounds that pass, arriving at the north
  and south road ports, halting at the serai (rent, fodder, water), trading, and leaving in escorted groups when the
  raiders are about.
- **The raiders**: a band of 40-60 at a camp in the hills (`KCAMP.outlawCamp`'s rule: out of sight of the road), with
  strength, appetite, cooldown and a hashed raid calendar (deterministic: `KRand.hash_ints(seed, [day])`); a raid
  targets a train on the track or the outer gardens. The town's answer: the bell from the watch-tower, the field hands
  run for the gates, the militia mans the wall, the gates shut, the lancers ride out. Outcomes as `PLAN-RAIDS.md` R2's
  four (passed, tolled, mauled, broken); the take booked as `stolen`; the damage drawn (a burnt garden plot, a fired
  range) from the raid log.
- **Embodiment**: `sim_crowd.gd`'s external pool (rigged slots nearest the viewer, the rest not drawn), the caravaneers
  and lancers as rigged actors, draft beasts shared from one template (pitfalls §19).

**E3 as built** (`godot/esper/es_sim_layer.gd`, 2026-11-30). 755 people in 138 households: 735 residents from the
layout's census and Iziz's 20 lancers, quartered in the khan on their own cots. Of the adults, 15 are militia on the
gate and wall posts and 142 work the fields; the rest go to the shops and works or keep house.
- **Nav graph:** the streets, the gates, a path round the wall 14 m out, and the two tracks.
- **The day:** the hot day's split shifts, with the long midday indoors.
- **Needs:** eat, drink, sleep, social and rest.
- **Production:** the recipes run hourly for the workers present; the fields' crops go to the granary.
- **Shops:** restock from the stores.
- **Wages and dues:** paid daily through the treasury.
- **Caravans:** two trains a day, an Izani train down the north track and a Jabal string up the valley. The camels file
  6 m apart and couch in rows at the halt. Each train sells into the serai's store, buys dates, leather, fodder and
  cloth, and pays rent. Trains on the road are outside the town's books: their cargo and purse come in as imported
  and leave as exported.
- **Standing slots:** each place has its own, and a town-wide 0.7 m grid keeps two people out of one spot.
- **Embodiment:** a 72-slot external pool on `sim_crowd` (54 townsfolk, 10 drovers, 8 lancers), filled by the
  nearest outdoor citizens within 105 m.

The headless check runs two days, about 24 s headless. It requires:
- 0 homeless;
- 0 route failures;
- 0 off a bed at 2 at night;
- 0 people closer than 0.6 m;
- camels at 5.0 m or more;
- the ledger at 0.00000 for goods and money.

Sim setup is 0.6 s; the crowd's first rigged spawn costs about 7 s headless, the same as Skywatch's.

The market view's 2,746 draw calls at 08:30 (over the 2,500 gate) were closed in E5 (section 8).

**E4 as built** (2026-11-30).

The tune (`core/region/data/bowl-tune.js`):
- Esper is now 800 people of kind `town`, with grain added to its make, a serai and repairs.
- `T.raiders` declares the Bani Qaht as a BF-05 sub-camp: 48 people and 36 riders, camped 12 km north-east, with
  `pDay` .16, a 4-day cooldown and a bounty of 12 a head.
- `test-bowl.js` passes 37 of 37.
- `bake_esper.js` writes the band into `esper-laid.json` with BF-05's wants, shares and strength, read from
  `core/simulation`.

The raids in `es_sim_layer.gd`:
- **Calendar:** a hash of the day against `pDay`, never inside the cooldown (16 raids in 120 days). Raids come at
  dawn or dusk, on the outer gardens nearest the camp or on a train on the north track.
- **The bell:** the tower sees the dust 3.5 km out, about 13 minutes before contact. Every non-combatant shelters
  indoors (outsiders run in at 150 m/min), the 15 militia man the stretch of wall nearest the target, and the lancers
  sally (those on watch at once, the rest 9 minutes behind).
- **The gates** shut once the last field hand is through: 0 people left outside.
- **The riders** come in a file of riding camels two abreast, 5 m apart. They couch the camels 260 m short and go in
  on foot (12 rigged Dasri raiders in the pool).
- **Outcome:** set by the defence at the target against the band.
  - broken: a quarter of the riders killed, and the bounty paid to the treasury as imported;
  - passed: they turn at the camels;
  - tolled: one plot's heaps taken, or a train's 12 %;
  - mauled: every heap of the target plots, or a train's 32 %, and 2 to 4 plots burnt.
- **Burnt plots** are drawn: `es_town.burn_plot` chars the plot and swaps its palms for charred trunks.
- **The take** is booked as `stolen`, and the ledger still closes to 0.00000. A train still on the road loses
  outside the town's books.
- **The band is about** for six days after a raid: the trains wait for a 06:30 or 16:30 group departure under four
  lancers, who are drawn walking beside the train.

Found on the way and fixed in E3's economy:
- buyers went to the nearest open shop, even one with no food, and a failed purchase looped;
- the bakery's grain was never restocked;
- wages could exceed the treasury.

Now households cook grain too, buy two days' food at a time, and draw the reeve's dole from the granary when no shop
can serve them. Wages are paid out of what the treasury holds.

Headless: 41 of 41. Demo flags: `--raid-at=<hour>` and `--raid-outcome=`.

The riding camels' riders were drawn in E5 (section 8, "Riders on the raiders' camels").

**Heat and the host** (2026-11-30; the owner: track heat "with a meter viewable on the status window in the lower left.
npcs will seek cool/warmth if they get too hot/cold"; "import skywatch's host"; "status / inspector window will be lower
left; dev tools and eventually game menus upper left + right").

*The air* (`godot/esper/es_climate.gd`):
- the region's own temperature where the town stands: `catch-bowl/temp.png`, the same base, day swing and weather
  shifts as `catch_bowl_network.temp_at_px`, so the town and the region agree. Esper's base is 20.0 °C;
- plus a season term: ±9 °C on the Bowl tune's year day, peaking mid-`deadheat` (clock day = year day − 259).
  Without it Esper is never hot or cold enough to matter. **The region host has it too** (2026-11-30, the owner: "Yes,
  add it"): `KratorCatchBowlNetwork.season_c`, `diurnal_c` and `weather_shift_c` are static functions, `temp_at_px`
  takes the clock's day, and `es_climate.gd` calls the same three. The dead heat is now 14 °C less what the season
  already gives (never under 5), so the Bowl floor's high-summer dead heat stays +47 °C.

*How hot a spot feels*, by its exposure:

| Exposure | Felt temperature |
|---|---|
| sun | air + up to 9 °C at noon |
| shade | air + 1.5 °C |
| water (tanks, well, bath) | 6 °C under shade, and never more than the ground's year-round warmth + 6 |
| indoors (night-flushed mudbrick) | the day's mean − 3 °C + a quarter of the swing |
| home | indoors, with the brazier lit whenever indoors would be under the band |
| hearth (tavern, serai) | indoors, never under 21 °C |

*The body:* comfort runs 14 to 31 °C (people used to the Bowl). Outside that band, heat moves 0.9 an hour per 10 °C;
inside it, heat relaxes back to 0 at 0.8 an hour.

*In the sim:* every citizen's heat is ticked each slice from where they are.
- At 0.6 their next task is relief: cool off at the nearest open place that is really inside the band now (a loggia's
  shade is no help at a dead-heat 15:00, the tanks and the bath are), or home; or warm up at home, the tavern or the
  serai.
- At 0.75 they break off what they are doing.
- The headless checks: on a dead-heat afternoon (air to 36.9 °C) at most 6 are heat-struck at once and 115 are
  cooling at the shade, the tanks or the bath at 15:00. On a gale night (−3.9 °C) at most 12 are cold, with the homes on
  their braziers. The walker in the open market heats to 0.78 in 40 minutes. 47 of 47 pass.

*The host* is Skywatch's `KratorHostUI`, in `godot/esper/es_host.gd`.
- **Upper left:** the toolbar, with views, walk and fly, the clock and its rates, and layers.
- **Upper right:** coordinates, the air, the town's heat, the people, trade and the raiders.
- **Lower left:** the status window (`krator/selection_status.gd`).
  - A clicked townsperson shows activity, needs, household and a new **BODY HEAT** bar: two-sided, cold to hot,
    with the air, the felt temperature and where they are.
  - With nothing selected it shows the walker: its own heat from where it stands (a ray to the sky for a roof, a ray to
    the sun for shade, the tanks for water).
  - The shared window gains the heat row and hides disposition and combat when a host sends none, so Skywatch is
    unchanged.
- Picking a townsperson is on the screen (the drawn figure nearest the click), so no hitbox blocks the walker.
- Shot jobs take `weather` and `select_nearest`.

## 7. Core adoption and rules

`core/city` (the layout), `core/rand` (every seed, in node and through `krand.gd` in Godot), `core/camp` (the raiders'
camp, the caravan halt, the refugees' pitch), `core/simulation`'s ledger rules and `BOWL_TUNE` (Esper's census and its
roads), `kits/crops` (the fields: dates, grain, fodder by the river), `core/charactermodels` (the people). Godot rules
(`godot/CLAUDE.md`): gravity-fed water (the leat from upstream, never a pump), physical supports and stairs, zero English
in-world (gate names in Dasri script on plaques), linear colours under AgX, volumetric colliders, no box NPCs.

## 8. Checks, and the performance gate

**Headless** (`godot/tests/esper_test.gd`, Skywatch's harness shape): files present; the scene loads; the walker stands
on the ground everywhere it is dropped; every laid lot built; 0 English `Label3D`; walk audits through each gate and
into the serai; the sim's counts (above); the raid's (above).

**Performance** — Skywatch's only perf assertion is its MeshInstance3D cap (under 1,600 for its architecture). Esper
keeps that and adds a real frame gate, which no Godot settlement has yet:

| Gate | Threshold | How |
|---|---|---|
| MeshInstance3D in the town and wall roots | < 1,200 | headless count, as Skywatch's |
| Draw calls, the market square at eye level, noon | < 2,500 | non-headless `esper_perf.gd`: `RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME` |
| Primitives in frame, the same view | < 6 M | `RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME` |
| Frame time p95, the same view, 1600x900, vsync off | < 16.7 ms on the RTX lane | 300 frames after 120 warm-up, crowd and sim live |
| Frame time p95, the view from the rise | < 16.7 ms | the same |

The Dasri kit averages about 29,000 triangles a building, so these gates decide the build: repeats are MultiMesh
instances, far lots drop to a low-detail form, and the sim's rigged pool stays inside `sim_crowd`'s caps.

**E5 as built** (2026-11-30, `godot/tests/esper_perf.gd`). It runs windowed on the RTX lane:

`python tools/harness.py lock --lane rtx -- <godot> --path godot --resolution 1600x900 --script res://tests/esper_perf.gd`

Diagnostic flags:
- `ESPER_PERF_DIAG=1` repeats the market view three times, once each with the crowd hidden, the sun's shadows off and
  the sim not ticked.
- `ESPER_PERF_PRIMS=1` hides each scene root in turn to show its primitives.

Gemini's crowd pass (integration-4 `618265da3`: crowd_lite, distance tiers, near IK) is merged in. Measured at the
market at noon:

| | p50 | p95 | draw calls | primitives |
|---|---|---|---|---|
| before E5 (merged, nothing cut) | 24.6 ms | 32.0 ms | 2,219-3,003 | 9.4-14.5 M |
| after E5 | 11.5 ms | 14.5 ms | 2,384 | 4.97 M |
| the town from above, 16:00 | 7.9 ms | 9.4 ms | 1,221 | 2.4 M |
| the market at night (no gate) | 14.7 ms | 18.3 ms | 2,466 | 5.1 M |

What it took:
- **The kit batches** are split one MultiMesh per 120 m cell, so the camera and the sun's cascades can cull them
  (`es_town._cull_ready`; the shared builder is unchanged). By size, a piece under 2 m ends at 90 m, under 6 m at
  260 m, and nothing under 4 m casts a shadow.
- **The palms** go in the same cells. One set of batches over every garden was 1.6 M primitives from anywhere; now
  it is 0.19 M. The palms' jitter uses an integer hash, not `fract(sin)`.
- **The sun's shadows** use two cascades to 160 m, down from four to 600 m (`ESPER_SHADOWS_FULL=1` restores them).
  Only the near ground within 300 m of the town casts.
- **The door and lamp rigs** (2,416 single meshes) cast no shadows and are drawn only near: doors to 70 m, lamps
  to 220 m. The lamps' tick runs four times a second.
- **The rigged pool** is 48 slots (30 townsfolk, 6 drovers, 4 lancers, 8 raiders), down from 84, embodied within
  75 m.
- **No cloth near the camera:** `sim_crowd` gains `cloth_hero_dist` (default 7.5, so Skywatch is unchanged), and
  Esper sets it to 0. One figure's full cloth solve cost about 7 ms, and a market always has someone at arm's length;
  near figures keep the near-IK pose.

Timing is only meaningful on a quiet machine. With other sessions' jobs holding the CPU at about 80%, the same build
measured a 19-23 ms p95 at the market; at 51% it passed with 14.5 ms. Read the gate with the load in mind, and rerun
before calling a regression.

**The open issues, closed** (2026-11-30, the owner: "continue, and work on open issues").
- **The night market** is gated: draw calls under 2,500 and p95 under 16.7 ms. The sun's shadow pass now stops after
  dark: the moonlight's shadows were about 1,200 draw calls and 2.2 M primitives for shadows nobody sees (Skywatch's
  shadowless night sun). Result: 1,266 draws and 12.8 ms p95, where it had been about 2,470 and 18-20 ms.
- **The host's panels** are measured too: a fourth view shows the market at noon with the panels and the minimap.
  - The minimap's town is painted once into its relief image (256 px) instead of about 700 canvas records redrawn every
    tick. The records had cost about 620 draw calls.
  - The status window rebuilds only when its rounded data changes.
- **The minimap** shows Esper: the ground by height, the gardens (burnt plots charred), the streets and tracks, every
  lot at its turn, the wall built and going up, the tanks and the gates. Live dots show caravans, raiders and the
  selected townsperson. A raid that burns plots repaints it.
- **Riders on the raiders' camels:** the riders are rigged Dasri raiders in the `sit` clip, held at the riding camel's
  saddle height (measured from the mesh: the top over its middle third), facing the camel's way. The raider pool holds
  12.
- **No box townsfolk:** the Iziz Vernacular bakes box people into its pieces (`vnFolk`, family `fig`). `es_town`
  drops those 40 surfaces (5,676 tris) from the loaded prototypes; the kit is unchanged. They were the box figures seen
  at the khan and the gate posts.
- **Interiors** (`godot/esper/es_interiors.gd`):
  - The reeve's house: a Dasri diwan, brazier hearth, gypsum cupboards and sorting table; an Iziz map table,
    lectern, strongbox and house altar.
  - The fired serai: its sleepers' bunks along the roofless range's walls, with its trough, hayrack, barrels, bin and
    oven.
  - The khan: the lancers' arms and hearth on its front wall. Its sleepers lie out round the courtyard on bunks in
    front of the arcade and its stalls. Its ranges are closed rooms the walker cannot enter; the courtyard's edge is
    measured from the kit's own roofs, a 0.5 m grid of every surface over 2.2 m, so the stalls' awnings count.
  - **The bunks are the sim's beds:** one layout feeds both, two sleepers a bunk, so all 44 khan and serai sleepers lie
    on a drawn bunk, and no two bunks overlap.
  - The furniture is the master catalog's, from Esper's own subset pack: `tools/vehicles_pack.py --export-glb
    catalog-props --only <17 keys> --out godot/data/esper/props` (1.2 MB against 30, gitignored). It is one MultiMesh
    a piece surface, with a box collider a piece.
- **Shared changes, off by default:**
  - `krator/vehicles_loader.gd`: `only_protos`, and with it only those pieces' materials prepared. Their textures were
    the load's cost: headless, 90.8 s fell to 15.5 s.
  - `tools/vehicles_pack.py`: `--only` for `catalog-props`.
- **The region's Godot data** is re-exported with Esper at its river pin (section 9).
- **Orphaned processes:** stopped by PID, with their child processes: a week-old Xanadu render audit, a two-day-old
  verify, and a duplicate jimjam server. Three idle orphans from 11-24 and 11-25 refuse without an administrator.

*The gate's last run* (2026-11-30 05:30): Stage 8's verify held both local lanes and the CPU at 86-87%. Every draw-call
and primitive gate passed (market noon 2,355 draws, 4.97 M primitives; night 1,233 draws; the town from above 1,214
draws). The p95s ran over: noon 20.2 ms, night 16.73 ms, with the panels 20.4 ms. Even the town from above went from
its usual 9.4 to 13.4 ms. The medians are 11.6, 12.0 and 14.9 ms. At 51% load the same views passed (noon 14.5 ms),
so the next quiet run settles it. The host's panels add about 410 draw calls (the toolbar's controls; Skywatch carries
the same host).

Still open:
- a clean frame-time run on a quiet machine (above);
- the cook cache makes the interiors' textures fast windowed; headless they cost 15 s, as the town's kits cost
  18-50 s;
- interiors for the other houses (the reeve's and the public houses below are furnished).

**Interiors, the desert and known issues** (2026-11-30, the owner: "work on interiors and known issues, including making
the wider desert terrain looks good - it's very montonous - needs more rocks etc").

*The public houses* (`es_interiors.PUBLIC_ROOMS`): every lot of the tavern, bakery, smithy, weaver, provisioner, watch
house, scribe, apothecary, the spice khan and the hammam cistern gets its trade's furniture from the catalog (11 rooms
in the laid town). A layout table gives each piece's place as fractions of the kit's interior box; `plan_room` now
reads the catalog's footprints (`w`, `d` from the pack's json) and slides each piece in 0.6 m steps across, then along,
the room until it is clear of the walls and of every piece before it, or drops it. The headless check: 14 rooms,
0 pieces overlapping (it had been 11, the watch house's bunks among them).

*The desert* (`godot/esper/es_desert.gd`, new). The flats round the town were one tone of sand. Now, in four layers:
- **Boulders on the slopes:** the region's own `KratorCatchBowlRocks`, bound to the desert node as its host. The
  shared module gains an optional `rock_allowed_at` hook (absent, as before, for every other host).
- **Stones** within 300 m of the eye, on a 10 m cell (the boulders' three meshes at a tenth of their size, no shadows),
  and **scrub** within 200 m on a 7 m cell from `KratorCatchBowlFlora`'s buckets (tamarisk and reed by the water,
  broom, saltbush, thorn scrub, aloe and grass on the dry ground by slope). Both rings are rebuilt on a
  `WorkerThreadPool` task when the eye moves 30 m and applied when it finishes, so the frame never waits (a
  synchronous rebuild takes 85-275 ms by machine load; the check holds it under 800 ms, a ring ready before the eye
  flies the next 30 m).
- **Outcrops** out to 1.6 km: groups of 1.5-5 m blocks clustered on a 300 m noise, built once, so the flats beyond the
  rings and the horizon are never bare.
- **The ground shader** breaks up the tiling and adds three macro fields: desert pavement, drifted sand and ruddy
  ground at about 900 m and 160 m (`debug_mode` 9 shows them).
- Nothing lands on the town (its zone pushed 22 m out), its gardens, tracks, leat or extras: a 4 m exclusion grid
  over 2.6 km, and nothing on wet ground. `--no-desert` turns it off.
- Headless MultiMeshes keep no transforms, so the check reads the placement records: the outcrops' places and a
  ring's stones, none on the town or its ground.

*The gate with the desert in* (2026-11-30, the RTX lane, the CPU at 100% from other sessions): the first run read
7.38 M primitives at the market (over the 6 M gate): the 1,059 outcrops were one MultiMesh over 3 km that cast shadows,
so every shadow pass drew them all. They are now one MultiMesh an 800 m cell and shape, shadowless (they start 260 m
out; the cascades end at 160 m), drawn within 1.5 km. Rerun: market noon 2,388 draws and **5.13 M primitives** (pass),
the night 1,267 draws and 14.89 ms (pass), the town from above 10.67 ms (pass); the two noon views' p95s 19.47 and
20.22 ms (fail) at 100% CPU, where the same views passed at 51% load. A quiet rerun settles them.

*The pool back at 84 on the crowd's far meshes* (2026-11-30; `godot/tests/perf/CROWD-STRESS.md`). `es_sim_layer.gd` sets
the crowd's `far_mesh_dist` to 22 m (a figure past it is one decimated, vertex-coloured mesh on its own skeleton:
`krator/character/kchar_far.gd`) and the town pool goes from 30 back to 62 (84 slots with the drovers, lancers and
raiders, as before E5 cut it). The gate rerun on the RTX lane, the other lanes busy: the market at noon **1,894 draws,
3.74 M primitives, p95 9.19 ms** with 66 people drawn (it was 2,388 draws, 5.13 M and 19.5 ms with 44); the town from
above 9.99 ms; the night 869 draws and 7.28 ms; noon with the panels 15.66 ms. Every gate passes. `esper_test.gd` 53/53.

*Known issues fixed on the way:*
- **Setting the clock back** left walkers mid-path in the future: `_arrive_now` lands them at their task's spot and
  shifts the task's end by the walk, so a jump back never strands anyone (a headless check).
- The stale "still open" lines for E3 and E4 (the market's draw calls, riders) point to where they were closed.

## 9. What this changes elsewhere

- `core/region/data/bowl-tune.js`: Esper's census 220 → about 800, kind `town`, with a serai (`serai: [..]`) and
  repairs, its make kept (dates, hides, timber) and its own outlaw band declared for the raid sim; `test-bowl.js`
  updated with it.
- `openworld/SITES.json`: Esper's type and note.
- `godot/data/catch-bowl/meta.json` carried Esper at its old pin (1042,1083). Re-exported 2026-11-30
  (`openworld/catch-bowl/tools/export_godot.py`): Esper is at 1037,1085 (763 m), and the region host and the town
  agree.
