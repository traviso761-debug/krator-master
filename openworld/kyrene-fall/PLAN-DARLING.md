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

## 4. Checks

`node openworld/kyrene-fall/tests/test-darling.js`: the committed plan is what the planner writes; nobody overlaps; nothing stands in a wreck;
homes on the steps stand on whole plate; every door off the steps is reached on foot from the road, and none is when the gates are shut. `godot/tests/kyrene_darling_test.gd`:
Godot's copy of the two wrecks' frames agrees with the planner's, and every piece is one the kit has.

After moving the end cap, dump its whole plates again and rerun the planner: `kf_sites.tscn -- --kf-site=kf-darling --kf-dump-steps`, then
`node openworld/kyrene-fall/tools/darling.js`.

## 5. Not done

- The walk check treats the tube's shell as solid. As drawn it is full of holes, and some are big enough to climb through; those want plating.
- The homes on the steps are not in the walk check. Only the great stair climbs; the steps' own side stairs are not drawn.
- The kit pieces have no colliders and no interiors, the lamps are off, and there are no people or goods. The stalls' scrap and the yard's
  heaps are shrunken wreck shapes with no mass behind them.
- The plan is its own generator on `core/rand` and `core/space`, not on `core/city`: two grids that collide between two wrecks is not a shape
  `core/city` lays out today.
- Next: colliders and the market hall's floor; signs in the Krator script; cranes worked; crops from `kits/crops`; then the sim on Skywatch's
  rules with the scrap chain.
