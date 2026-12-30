# Darling, the scrap town and the hub of the basin (2026-12-22)

**The owner's rulings (2026-12-22):**
- "move suntube 1 and the terrace right next to Darling and make Darling into the scrap town".
- "Let's make it 2k; this will be the hub of the basin. There will be a ranger post here and it will use the abyss scrap kit, which can be
  extended with some yuni style buildings made of scrap. Place the terraces so it forms a more haphazard angle with the sun tube".
- The waypost assesses and taxes artifacts first, before any sale.

This replaces `openworld/PLAN-YUNI-SITES.md` section 5.2. What stays from there: the pin (px 1582,1341, 2,026 m, a flat basalt bench) and the
walls. The frontier Yuni houses give way to the salvage kit.

**Built:** the plan as records (`tools/darling.js` writes `godot/kyrene_fall/darling.json`; `darling-map.jpg` shows it) and its drawing
(`godot/kyrene_fall/kf_darling.gd`, site `kf-darling` in `kf_sites.tscn`), which places no building of its own.

## 1. The shape

The sun tube lies 8 degrees one way and the end cap's steps 25 degrees the other, so 33 degrees apart: the town is the wedge between them, wide
in the north and pinched in the south. It has **two grids**. Rows near the tube run with the tube, rows near the steps run with the steps, and
where they collide is the **main street**, crooked from the north gate to the breakers' yard.

| Part | Where | What |
|---|---|---|
| The great gate | the break in the tube | a rib gate with guns, plate wall to either side; Gate Street runs from it to the stair |
| The Scrap Market | where Gate Street crosses the main street | stalls round an open middle; the waypost, the town hall, a caravan hall and a granary face it |
| The market hall | inside the tube, both sides of the gate | 52 shops and stores down a 13 m way, both ends plated shut |
| The rows | both sides of the main street | homes in rows 26 m apart, yard fences between neighbours, lean-tos, an alley about every 64 m |
| **The ranger post** | inside the north gate | hall, two barracks (60 rangers), two watch towers, smithy, store, bounty board, its own wall |
| Caravan ground | the open corners inside the north wall | beasts and wagons; nothing is built there |
| The steps | the end cap | homes on the second to fourth steps, only where the plate is whole; fields above; the great stair; seven cisterns at the foot |
| The breakers' yard | outside the south gate | 26 heaps, four breaking sheds, six sorting yards, two shear-leg cranes |

**About 2,000 people**: 299 homes and 10 street shops with homes over them, the market hall's keepers, and the post. The planner fills every lot, then takes away the homes
furthest from a street until 2,000 are left, so the size is one number (`TARGET`).

## 2. The buildings

`kits/abyss-salvage`: eleven of its fourteen swamp pieces (the paddy ring, the dock and the canopy platform belong in a marsh) and seventeen new ones, **Yuni's shapes in
scrap** (`src/65y-yuni-scrap.js`, `ysc_*`): egg houses, catenary vaults, battered walls with rows of pipe for torons, and the hyperboloid that
is the Emir's sign, in Kyrene's rusted plate. **The pack is not in git.** Make it once, or the scene warns and draws no buildings:

```
python3 tools/kit_pack.py --export-glb abyss-salvage --variants 3
```

## 3. Living there

- **Water & Ancient Hulk Irrigation (updated 2026-12-29).** 439 mm of rain a year off the end cap's ~0.2 km2 plate (~145 m3/day caught at 60%, held in the seven foot cisterns' ~3,300 m3 reserve) is now supplemented on the upper End-Cap Hulk steps (`k = 8..11`) by **three salvaged, semi-functional Ancient atmospheric dew/rain condenser towers** (`kf_darling.gd::_irrigation`) with patched brass/rust collars, flooded catch-troughs, gravity downcomer pipes beside the Great Stair, and lateral open-top steel irrigation flumes feeding steps `4..9`.
- **Food (~60–67% grown on the Hulk, updated 2026-12-29).** Watered by the condenser flumes and flooded furrow rills, the End-Cap Hulk's retained soil beds (`kf_darling.gd::_fields`) grow real 3D `MultiMesh` crops (`grain`, `sweet-potato`, `bean`, `greens`) supplying **up to ~2/3 (~60–67%) of Darling's daily food** (`kf_darling_works.gd`, `kf_darling_sim.gd`), milled on querns and baked in town bakehouses. The remaining ~1/3 (`salted-fish`, `fruit`, `tea`, `salt`, supplemental `grain`) arrives by `bactrian-camel` (`Slot_Tack_YuniGuild`) `KBeast` caravans from Ostrukh-on-Water, Siphon-Breach, and Loom-Chasms Cradle in exchange for salvaged `scrap`, `iron`, `tools`, `pottery`, and `candles`.
- **Ranger HQ (`ysc_rangers_hall`, updated 2026-12-29).** Rebuilt in `kits/abyss-salvage/src/65y-yuni-scrap.js` as a multi-storey circular scrap bastion with a wide lower cylindrical drum, rusted-iron perimeter cantilevered walkway gallery and pipe railings, stepped upper drum with continuous clerestory window band, patched ribbed steel dome, cupola lantern, triple comms antenna masts, and flared front stair ramp.
- **Work.** Crews and Breakers' Yard sheds (`ysc_breakers_shed`, `ysc_sorting_yard`) strip Kyrene's hull plates (`salvage` -> `scrap`, `iron_scrap` -> `iron`); Main Street & Ranger Post smithies/workshops forge `tools`, throw `pottery`, and dip `candles`; the Scrap Market and Sun-Tube Market trade with caravans and the player (`KEY_B` `TradeWindow`). Artifacts go to the waypost first.

**Goods are real** (`godot/krator/CARGO.md`): scrap needs its own goods, each with a density: plate, frame, wire, glass, sorted artifacts. The
yard's heaps are its store and are to be drawn from the kilograms in them.

**In the streets** (`tools/darling-dress.js`, drawn by `kf_dress.gd`): stalls round the market and down the market hall, goods by the doors, caravan
carts inside the north wall and handcarts by the works, lamp posts with pennant lines, and shade sails over Gate Street. A pile's record says
which good, the bed it lies on and the share of the bed that is full; the item catalogue turns that into kilograms. It needs these from LFS:
`godot/data/props/trade/*.glb`, `godot/data/vehicles/carts-sleds.glb`, and the `tex/` folders of the catalog, scyvoi, desert-nomads and tungang kits.

**On foot.** `kf_sites.tscn -- --kf-site=kf-darling --kf-walk` (or F): W A S D, Shift, Space, the mouse. The town is solid (`kf_collide.gd`): the
kit pieces are volumetric boxes that stand within 60 m of the walker, and the plate is two-sided. The tube is plated from inside to 5.5-9 m up both
sides of the market hall, a skirt closes the first step, and plank ways cross the holes on the stair's landings and past the homes on the steps.

## 4. Checks

`node openworld/kyrene-fall/tests/test-darling.js`: the committed plan is what the planner writes; nobody overlaps; nothing stands in a wreck;
homes on the steps stand on whole plate; every door off the steps is reached on foot from the road, and none is when the gates are shut. `godot/tests/kyrene_darling_test.gd`:
Godot's copy of the two wrecks' frames agrees with the planner's, and every piece is one the kit has.

The dressing stands clear of buildings, doors, and the middle of every street and lane, and no bed is more than full.
`godot/tests/kyrene_darling_walk_test.gd` (about 30 s): a person-sized capsule floods the town as drawn. Every door off the steps is reached; with the
three gates barred, only the breakers' yard is, which is outside the south wall. A walker then goes from the road up the stair to the
furthest home on the third step, and is stopped by the tube's side at sixteen places.

After moving the end cap, dump its whole plates again and rerun the planner: `kf_sites.tscn -- --kf-site=kf-darling --kf-dump-steps`, then
`node openworld/kyrene-fall/tools/darling.js`.

## 5. The rooms and the people

**Rooms** (`tools/darling-rooms.js` writes `godot/kyrene_fall/darling-rooms.json`; `kf_rooms.gd` draws them). The kit's own meshes are the rooms: each
kind of piece has its room's shape, floor, height and door, and the furniture is `kits/interiors`' sets laid inside it, four layouts a kind, 22
kinds, 384 rooms. A door is cut through the drawn wall and stands open; one that belongs to no room stays shut. Rooms within 40 m or so of the eye are
furnished, the rest are not drawn. Every layout carries its routes: the way from the door to each bed, seat and thing to use.

**People** (`tools/darling-people.js` writes `darling-people.json`; `kf_people.gd` walks and draws them). Each of the 1,995 has a record: name
(`core/names`, Yuni), age, home, job, and a day as (hour, stay, path). The stays are a place in a room, a spot in a yard, a beat between two
places, behind a shut door, or away in the wreck country (the salvors). Where a person is at an hour is a function of the record and the hour, so
nobody needs to be simulated to be found. The nearest 64 are drawn, as `KratorSimCrowd` figures.

- Paths run on the planner's metre grid, off its records and off what the scene itself found solid (`darling-ground.json`). After a change to the
  plan or to what stands in the town, in this order: `darling.js`, `darling-rooms.js`, `godot/tests/kyrene_people_test.gd -- --dump`, `darling-people.js`.
- The clock is `KGamePace`: 72 real minutes a day, so a person walks 257 m in a game hour and the far haulers knock off early to be home.
- `--kf-hour=19.5` and `--kf-room=<piece id>,...` set the hour and look inside. The lamps throw light once it is dark.
- Tests: `tests/test-darling-people.js` (the records), `godot/tests/kyrene_people_test.gd` (nobody in a wall, on nothing or in another's place at twelve
  hours of the day), `kyrene_rooms_test.gd` (the walker goes from the street into every kind of room, and a shut door stops it).

## 6. Embodied Open-World Simulation (2026-12-29)

- **Mounted on `se_basins_open.tscn` & `kf_sites.tscn`**: `godot/kyrene_fall/kf_darling_works.gd` and `godot/kyrene_fall/kf_darling_sim.gd` run Darling's full `KTown*` economy on `godot/krator/sim/registry.json` (`POLITY := "yuni"`), registered in `godot/tests/sim/town_audit.gd` (`--town=darling`, 10-day audit) and `godot/tests/sim/ktown_registry_test.gd`.
- **Embodied Yuni Crowd, Rooms & Caravans**: `DarlingSimCrowd` dresses 3D Yuni citizens (`peasant`, `trade`, `breacher`, `trooper`, `sentinel`, `geomancer`, `yuni_comms_ranger`, `yuni_outback_scout`, `yuni_field_medic`), seats them on `darling-rooms.json` furniture via `KSeats`, tracks `yuni_scrip` on `KMoney`, opens `TradeWindow` on `KEY_B`, and runs `bactrian-camel` (`Slot_Tack_YuniGuild`) `KBeast` caravans.
- **Remaining future polish**: dedicated basin sub-scrap grades (plate/frame/wire/sorted artifacts), Krator-script shop signs, and articulated shear-leg crane rigging.
