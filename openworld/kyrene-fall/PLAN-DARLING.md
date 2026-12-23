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

- **Water.** 439 mm of rain a year. The end cap's plate, about 0.2 km2, sheds some 145 m3 a day on average if 60% is caught; 2,000 people at 50 l
  each take 100 m3. The seven cisterns hold about 3,300 m3, or **33 days without rain**. A longer dry season needs more tanks or the
  Siphon-Breach springs, 15 km off. There is nothing spare for watering the fields.
- **Food.** The fields, up to about 12 ha, feed 60 to 100. The rest is herds, farms outside and the caravans, paid for in scrap. A hub of
  2,000 here lives on trade, and a closed road starves it.
- **Work.** Crews go out along the trail and come back with loads; the yard breaks them; smiths, wire-drawers and plate-cutters work the main
  street; the market hall sells to caravans. Artifacts go to the waypost first.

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

## 5. Not done

- No interiors (the doors are drawn shut and collide), no people, and the lamps glow but cast no light.
- The stalls, goods and carts are set dressing: each pile is a real amount of a real good, but no sim owns it yet. The yard's big heaps are
  still wreck shapes with no mass behind them.
- The basin's own goods (plate, frame, wire, sorted artifacts) do not exist yet; the piles use the catalogue's nearest ones.
- The walker is this scene's own (`kf_walk.gd`): the shared one needs a streamed region. When Darling goes on the open-world map it takes
  `KratorWorldWalk` and this file goes.
- The frame rate has not been measured on a real graphics card.
- The plan is its own generator on `core/rand` and `core/space`, not on `core/city`: two grids that collide between two wrecks is not a shape
  `core/city` lays out today.
- Next: interiors; signs in the Krator script; cranes worked; crops from `kits/crops`; then the sim on Skywatch's
  rules with the scrap chain.
