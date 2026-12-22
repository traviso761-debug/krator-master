# Darling, the scrap town: the rebuild plan (2026-12-22, a proposal)

**The owner's ruling (2026-12-22):** "move suntube 1 and the terrace right next to Darling and make Darling into the scrap town. we can make a
plan to rebuild darling around that". It replaces the layout scoped in `openworld/PLAN-YUNI-SITES.md` section 5.2; no layout had been built.
What stays from there: the pin (px 1582,1341, 2,026 m, a flat basalt bench), the frontier Yuni houses, and that the town is walled.
*Proposed* marks what waits on the owner.

**A massing at true scale stands** (`godot/kyrene_fall/kf_darling.gd`, site `kf-darling` in `kf_sites.tscn`). It settles sizes and places,
not the finish.

## 1. The idea

Two pieces of Kyrene came down side by side, and the town is what grew in the gap.

- **The sun tube is the west wall.** 1.1 km long and 68 m through, it rolled crosswise and broke its back. **The break is the gate.**
- **The end cap is the east side.** It lies on its back, thirteen farm steps 27 m deep and 9.5 m high, nearly level, ribs standing behind.
- **Hull plate on posts** closes the north and south ends, 6 to 9 m high.

**Could both land here?** Yes, in the re-entry model: about 583 km short of the wreck and 11 km off the line, let go 54 to 62 km up.

## 2. The town

| District | Where | What |
|---|---|---|
| The Gate | the break in the tube | the only way in from the road side |
| Gate Street | the gate to the foot of the steps, 12 m wide | shops, the larger houses near it |
| Scrap Market | the middle of Gate Street | stalls under hull sheets, the waypost and the granary facing each other |
| The rows | three streets along the tube | most of the houses, back to back, one lot in ten a scrap yard |
| The Tube | inside the west wall, both sides of the gate | the covered market and the caravans' halls |
| The Steps | the lowest three house steps | poor houses, a stair up the middle |
| The fields | the nine steps above | crops, up to about 12 ha |
| The breakers' yard | outside the south wall | heaps, two shear-leg cranes, pieces half cut up |

**Houses:** 226 in the massing (196 poor, 26 middle, 2 rich, 2 civic) from `yuni-frontier.json`, with a hull-plate shade or fence at three in four.

**People, *proposed*: about 1,200**, up from the 700 (950 in one table) of the sites plan: 224 homes at 5.5 each. At 700, about 130
homes would do and the rows would thin out.

## 3. Living there

- **Water.** 439 mm of rain a year. The end cap's plate, about 0.2 km2, sheds some 145 m3 a day on average if 60% is caught: enough for 1,200
  people at 50 l each (60 m3), with 85 m3 left for beasts and seedbeds, but not for irrigating the fields. Rain is seasonal, so the cisterns set
  the limit, not the roof: each 30 dry days for the people alone need 1,800 m3 of tank. The Siphon-Breach springs, 15 km off, are the reserve.
- **Food.** The fields feed roughly 60 to 100. The rest is herds, farms outside and the caravans, paid for in scrap. Darling cannot feed itself.
- **Work.** Crews go out along the trail and come back with loads; the yard breaks them; smiths, wire-drawers and plate-cutters work the
  rows; the Tube sells to caravans. Artifacts go to the waypost first (*proposed:* it assays and taxes them).

**Goods are real** (`godot/krator/CARGO.md`): scrap needs its own goods, each with a density: plate, frame, wire, glass, sorted artifacts. The
yard's heaps are its store and are drawn from the kilograms in them; a cart carries what its bed carries. A house-sized piece is several
trips, so crews camp by it.

## 4. Steps

1. **D0 the massing:** done.
2. **D1 the layout as records:** lots, streets, walls and doors with stable ids on `core/city`, checked for overlap, frontage and slope. The
   massing's lots are drawn straight from code, and are not records.
3. **D2 the finish:** hull-plate roofs and patched walls on the houses, dry-stone footings, paved Gate Street, signs in the Krator script,
   thickness on the plate, colliders.
4. **D3 the Tube:** its floor cleared, stalls and halls as rooms, light through the holes.
5. **D4 the yard and the Steps:** the cranes worked, real stairs, cisterns sized to section 3, crops from `kits/crops` by the site's climate.
6. **D5 the people:** the sim on Skywatch's rules, with the scrap chain and the caravans.

**Checks, each with a negative:** every door reaches the gate on foot; no lot overlaps another or the wreckage; no store holds more than its
drawn containers; the cisterns last the dry season.

## 5. Known faults of the massing

- The rows are loose and the ground between them is bare sand, so it reads as huts on a beach until D1 and D2.
- The lots are not checked for overlap, and no walk test has been run in the town.
- Inside the tube the huts are stand-ins, and the yard's heaps are shrunken wreck shapes with no mass behind them.

## 6. For the owner

1. **Size:** about 1,200 (*proposed*), or hold Darling at 700?
2. **Who takes the artifacts:** the waypost first, or open sale in the Tube?
