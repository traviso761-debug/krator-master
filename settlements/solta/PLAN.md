# Solta: the Train of Jabal's salt works on the sabkha, native Godot (plan, 2026-11-30)

The owner, 2026-11-30: *"plan and build the solta saltworks to a similar level of detail"* (as Esper,
`settlements/esper/PLAN.md`). The blueprint is `openworld/catch-bowl/PLAN-BLUEPRINTS.md` section 5; the census, the
works and the trade are `core/region/data/bowl-tune.js`'s (`s0zgu7u6yb`, 400 people, `kind: 'works'`, `well` 60,000 l a
day, `pans` 900 t of salt and 400 t of gypsum a year; `trade.solta.jabal` and `trade.solta.arcology`).

The same pipeline as Esper, **data once, Godot builds and runs**: the ground baked in Python, the layout on `core/city`
baked in node, Godot building and running everything from those records. Esper's Godot modules are made site-aware
(a data folder and a pin read from the data, every default Esper's own, so Esper is unchanged) and Solta runs on them;
what Solta adds is its own: the pans, the brine lake, the crust, the works' sim.

## 1. What Solta is

The Bowl's only salt. **The Train of Jabal**, the Dasri's salt-caravan company, works the pans on the sabkha and the
rock salt in the rise, and sells to all comers; the Izani houses who once had Solta's salt resent it (`T.rivals`).
Nothing grows here: the food comes back on the salt road from Jabal.

- **The pans** on the sabkha by the pin: brine lifted from the sabkha's own groundwater by saqiyas into a chain of
  concentrating ponds, then let down into the crystallising pans, raked, heaped into ricks on the causeway and carried
  to the sheds. The water never runs uphill: the wells lift it, the pans step down.
- **The works yard** 2 km north on the only firm ground, a low rise (-1,071 to -1,093 m): the halite sheds and the
  salt warehouse, the gypsum kilns, the Train's barracks for the seasonal rakers, the cistern and its paved apron, the
  workers' houses, and the factor's **qasr with its burj**, the only defence on ground that offers none (0 of 24
  bearings enclosed).
- **The quarry face** in the rock salt on the rise 4 km east of the yard, and the cart track to it.
- **The loading yard** on Yuni's highway, 2 km south of the yard: the Train's carriers load for Jabal (east, bearing 90)
  and for the arcology (west, bearing 270).
- **The raiders**: BF-05 the Salt-Thirsters' sub-camp, "the salt-pan debtors who know the shifts", in the broken ground
  south and south-west, out of sight of the highway.

## 2. The site (measured: `openworld/catch-bowl/tools/site_survey.py`, 2026-11-30)

| | |
|---|---|
| Pin | px **1169,1150**, **-1,115 m**, sabkha. 1.84 atm, BSh 659 mm, warm month 38 °C, cold 19 °C, record 46 °C |
| The yard | px **1169,1149**, -1,093 m, 2 km N: the rise's south shoulder, not sabkha. The rise tops at -1,071 m (px 1172,1149) |
| The sabkha | a strip along the pin's row (px 1165-1170, -1,102 to -1,115 m) and a basin south of it (rows 1151-1153, to -1,150 m) |
| The brine | the salt lake, water level **-1,158 m**, from px 1166,1148 west and north: 6-7 km NW of the pin |
| The road | Yuni's highway to Mantis (`yuni.mantis`) runs **E-W along py 1150**, bending SW at px 1162 |
| The rock salt | the rise's east end, px 1171-1172, 1149: about 4 km E of the yard |
| The raiders' ground | the broken ground S and SW, rising to -990 m by py 1155 (10 km S) |

**The frame.** Metres east (`x`) and south (`z`) of **the works yard, px 1169,1149**, `y` up; the pin is at (0, +2,000).
Godot's `-Z` is north. The yard, not the pin, is the origin because the yard is where the people live and where the
camera starts; the near grid reaches the pans and the loading yard from it.

## 3. Architecture

| Layer | Where | What |
|---|---|---|
| **Ground** | `settlements/solta/tools/bake_ground.py` → `godot/data/solta/ground.json`, `near.bin`, `mid.bin`, `near_crust.bin`, `mid_crust.bin` | near 4 m ±2,400 m (the yard, the pans, the loading yard), mid 32 m ±9,600 m (the quarry, the lake's shore, the raiders' ground); the model's heights bicubic, the sabkha flattened to its own dead-level skin, the yard's rise kept, seeded relief off the flats; the crust grid (0-255) the ground shader lays `salt_crust` by; the lake's shore polygon at -1,158 m; the highway and the tracks |
| **Layout** | `settlements/solta/src/40-so-works.js` (core/city, `KCITY.create`, `rand: 'krand'`), baked by `bake_solta.js` → `godot/data/solta/solta-laid.json` | the yard's lots (kit key, footprint, ry, people, role), its ways, the cistern apron; the pans (concentrators, crystallisers, bunds, the brine canal, the wells, the ricks, the causeway, the sheds); the loading yard; the quarry; the census; tested in node (`test-so-works.js`) |
| **Kits** | `python tools/kit_pack.py --export-glb dasri ... --out godot/data/kits` | Esper's packed `.glb`s: the Dasri kit has the salt shed (`ds_vil_salt_shed`), the salt warehouse, the kilns, the qasr, the burj, the cistern; nothing new to pack |
| **Hero rig** | `godot/data/catch_bowl/dasri_saqiya_salt_rake_rig.glb` (integration-4) | the brine saqiyas working the wells |
| **Scene** | `godot/solta.tscn`, `godot/solta.gd` (extends `esper.gd`), `godot/solta/so_*.gd` | Esper's composition with Solta's site: the sky at Solta's pin and pressure, the ground (Esper's module on Solta's data), the kit buildings (Esper's town module), the pans, the lake, the host |
| **Sim** | `godot/solta/so_sim_layer.gd` (S3) | the works' people and their shifts, the pans' season, the ledger, the carriers at the loading yard |
| **Tests** | `godot/tests/solta_test.gd` (headless), `godot/tests/solta_perf.gd` (windowed, RTX lane), `node settlements/solta/test-so-works.js` | section 7 |

**Shared, made site-aware (each default Esper's own, so Esper builds byte for byte the same):**
- `godot/esper/es_ground.gd`: the data folder a variable; the far land's pin from `ground.json`'s `px`; the river and
  the leat drawn only when the ground has them.
- `godot/esper/es_town.gd`: the data folder and the laid file a variable; the wall, gardens and tanks built only when
  the laid records have them.
- `godot/esper.gd`: the site's pin, pressure and data folder in overridable functions.

## 4. The works (the layout's brief)

**400 people** (the tune's): 150 seasonal rakers, 220 in the works' households, 30 in the qasr.

| Part | Where | Fabric | People |
|---|---|---|---|
| **The qasr** | the rise's crown, NE of the yard | `ds_vil_oasis_qasr` (the factor, his clerks, the Train's guard), `ds_vil_watch_post` (the burj, the bell) | 30 |
| **The barracks** | the yard's west side, toward the pans | `ds_jabal_caravanserai` as the rakers' court (bunks round it in the season, Esper's khan rule), `ds_vil_shade_loggia` | 150, days 300-90 |
| **The sheds and the store** | the yard's south side, on the track to the pans | `ds_jabal_salt_warehouse` x2 (halite and gypsum), `ds_vil_granary` (the food that comes back) | - |
| **The kilns** | the yard's east side, downwind | `ds_vil_potter_kiln` x3 as gypsum kilns (plaster of the Bowl), the fuel stacks | 12 working |
| **The cistern** | the yard's middle | `ds_jabal_hammam_cistern` and a paved apron of about 0.1 km² that feeds it (the tune's 60,000 l a day at 659 mm) | 3 |
| **The houses** | round the cistern | `ds_vil_house_poor`, `ds_vil_house_mid`, `ds_vil_house_elder`, `ds_vil_compound` (the carters' beasts) | 220 |
| **The pans** | the sabkha W and NW of the pin, 1.5-2.5 km SW of the yard | **native**: 4 concentrators (each about 140 x 90 m) and 24 crystallisers (36 x 22 m) in four rows, earth bunds 1.4 m wide, the brine canal, 3 brine wells with saqiyas (`ds_vil_saqiya_well` and the rake rig), `ds_vil_salt_shed` x2 at the causeway's head, the ricks (white heaps on the causeway) | the rakers |
| **The loading yard** | on Yuni's highway, 2 km S of the yard | `ds_vil_compound` (the carriers' pens), a rick of baled salt, the scale | 4 |
| **The quarry** | the rise's east end, 4 km E | a cut face in the rock salt, its spoil, a shed | 18 (the quarrymen live in the yard) |

## 5. The stages

| Stage | What | Check |
|---|---|---|
| **S0 — data** | the ground bake (the sabkha, the rise, the lake's shore, the crust); the layout on core/city and the pans; its bake | `test-so-works.js`: 0 lot overlaps, every lot on firm ground (crust under 0.3), every pan on the sabkha and stepping down in the brine's order, the census 380-420, deterministic; the bake's checks (the yard not sabkha, the pans' ground under -1,100 m, the lake below every pan) |
| **S1 — ground and works** | `solta.tscn`: the sky, the ground with the crust, the lake, the kit buildings, the pans as native geometry (bunds, brine surfaces by concentration, salt in the crystallisers, the ricks), the wells' saqiyas, the walker, the host, CLI and `--shot-batch` | headless: every lot placed, every pan built, the walker stands on the ground, 0 English `Label3D`; GPU shots of the yard, the pans and the loading yard |
| **S2 — the season and the crust** | the pans by the calendar (filling in the cool months, crusting, raked, dry in the dead heat), `core/hazard`'s crust (a walker on a crystallising pan's crust breaks through; on the bunds it does not), the desert round the works (Esper's module) | headless: a pan's state by the day; the walker breaks through on the pans, not on the bunds |
| **S3 — the sim** | `so_sim_layer.gd`: the works' households, the rakers arriving and leaving with the season, the shifts (raking 04-10 in the hot floor), the kilns, the quarry carts, the cistern, the ledger (salt and gypsum made, stored, carried out; food carried in), the carriers at the loading yard, embodiment through `sim_crowd` | headless: 400 in season, 250 out of it, 0 homeless, 0 off-bed sleepers, 0 route failures, the ledger at 0.00000, carriers 4.8 m apart |
| **S4 — the raids** | BF-05's sub-camp declared in the tune (`T.raiders`, of Solta), raids on the ricks and the loading yard, the burj's bell, the guard, the take booked as stolen | headless: a forced raid, the books closed |
| **S5 — performance** | `solta_perf.gd` on the RTX lane: Esper's gates (draw calls < 2,500, primitives < 6 M, p95 < 16.7 ms) at the yard, over the pans and at night | the gate passes |

## 6. Core adoption and rules

`core/city` (the yard's lots and ways), `core/rand` (every seed, `KRand` in Godot), `core/region` (the tune: census,
works, trade, raiders), `core/simulation` (BF-05's template), the region's Godot modules (`catch_bowl_rocks`,
`catch_bowl_flora`, `catch_bowl_network`'s season), `krator/sim_crowd.gd`, `krator/host_ui.gd`. The pans are drawn in
Godot from records (`[G data]` in node); no English `Label3D`; no box NPCs; integer hashes only.

## 7. Checks

As each stage's row above; every test has a negative where one can be had (a lot moved onto the crust fails the yard
check; a pan stepping up fails the brine's order).

## 8. Progress

**S0 done** (2026-11-30). The ground bake (`tools/bake_ground.py`, Esper's helpers imported) lays **the pans as
earthworks**, so they are ground, not layout (a change from section 3's first draft): 3 brine wells on the field's north
edge, 4 concentrators (268 x 130 m), the feed canal, 32 crystallisers (133 x 52 m) in four rows either side of the
causeway, every floor below its feeder (c1 -1,104.77 m down to -1,110.06 m), no pond cutting or filling more than 2.2 m,
all on the crust. The yard on core/city holds 417: 220 in 46 houses, 30 in the qasr, 150 seasonal in two barracks courts
and three loggias, and the trades. `test-so-works.js`: 18/18.

**S1 done** (2026-11-30). `godot/solta.tscn` (`solta.gd` extends `esper.gd`): Esper's ground, town and host modules on
Solta's data, every shared change defaulting to Esper's own (Esper's test still 53/53):
- `es_ground.gd`: the data folder, the far land's pin from `ground.json`, the river and leat only where present, the
  crust grids (`crust_at`) carried in the ground mesh's vertex alpha (Esper's stays 1.0);
- `es_ground.gdshader`: the salt crust layer with its polygon ridges (an integer-hash Voronoi edge), damp patches and
  anti-tiling, all behind the crust weight (zero on Esper);
- `es_town.gd`: the data folder and laid file; only the kits the lots name are loaded; the wall, gardens and tanks
  skipped when the laid records have none;
- `es_host.gd`: the map's frame, title and heights, the POIs and a `_paint_site` hook; `es_desert.gd`: no stone on
  the crust, no scrub on dense crust, the pans' field excluded.
- `godot/solta/so_works.gd`: the bunds (117 banks, a shared bank drawn once), the brine in six sheets by concentration
  (grey-green to pink), the crystallisers by state (23 flooded, 5 crusted, 4 raked into windrows), 16 ricks, the Dasri
  saqiya rig on the 3 brine wells, the salt lake at -1,158 m, the quarry's benches, the loading yard's apron and bales;
- `solta_test.gd`: 24/24 headless (the walker out along the causeway); GPU shots at noon on the RTX lane.

Shots at 09:30 on day 30 read as dusk: early morning is dim on this calendar, so the views are at noon and after.

Next: S2 (the season on the pans, the crust hazard), S3 (the sim), S4 (the raids), S5 (the perf gate).
