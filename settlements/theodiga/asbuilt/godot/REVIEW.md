# Theodiga province: the Godot interiors, as built (2026-12-16)

The interiors db682d69e added (Misṭ-Gārḍan's works and grange on `viridian.glb`, the scrap houses on `xanadu-scrap.glb`),
read as drawn by `godot/tests/xa_asbuilt_probe.gd` (tools/asbuilt's checks in Godot: the HTML twins are retired, and no adapter
reads a Godot pack). 16 units, 43 rooms, 410 pieces. This folder's `FINDINGS.md` and `findings.json` hold the run's own report.

## The second read, after the fixes (2026-12-17)

| code | before | after | what it is |
|---|---|---|---|
| H ceiling | 15 | 0 | **fixed in the drawing.** The rooms were right: the Order's roof band (`xnFlatRoof`'s `xnBand`, a 0.75 m band and two white lines under the slab) was drawn as a solid box over the hollow body, too low for VAUTO to take for a storey, so it was every room's ceiling, 0.8 m under the record's, and the upper storeys stood 1.9 m. The Viridian builders now draw it through the Vernacular's `vnBand` (`vtRoof`, `89qv`): a ring round the room below. Elsewhere the roof is as it was |
| H floor | 4 | 4 | the firing hall's kiln sample (drawn at 1.5 m) and the scrap stairwells: as drawn |
| H other | 2 | 2 | the scrap drums (#2's dome, #3's stair): as drawn |
| R | 10 | 0 | **the probe's own gap:** the records keep their stairs (the pack house's, the still-room's and the grange's flights in `walk.strips`; the scrap houses' ladders as IX.walk's rungs, floors 0.4 m apart at no room's floor) and the probe linked rooms by doors only. It now links the rooms a flight lands in, and a ladder's rungs chained by rises under 0.6 m |
| U | 17 | 17 | the probe now skips a point inside a closed solid (an odd count of faces crossed both up and down): the steaming room fell from 48 to an 8 m2 sliver where its block meets the hall's wall. Left, by design: the withering shed's tray storeys (14, the gaps between its drawn racks), the still-room's Bitter Room (a locked store with no doorway, the plan's), and the grange's open drying shed inside its walled yard (48 m2) |
| D | 1 | 0 | the withering floor planned in five rooms, not four: four set a partition's end in its middle street door |
| F | 1 | 0 | `xa_scrap_mod_poor#1`'s bunk drum (2.4 x 1.8 m inside its round wall) had its door's swing over every place its 1 x 2.15 m pallet lay. When the drum's inscribed box places nothing, `XaFurnish` now asks `XaRooms.inscribed_box` for the box clear of the keepouts that takes the room's bed (with plan_room's 5 cm round it, 4 cm off the sheet-steel wall): the west wall's strip. The other drums, furnished already, are unchanged |
| P | 0 | 0 | |

The pack re-exported (`kit_pack.py --export-glb viridian`) and the set's rooms merged into `xanadu-rooms.json` (only
`qb_vt_wither` moved). The furnishing-floor ratchet lowers Viridian to 4 (sample) and 18 (all).

## The first read (2026-12-16)

| code | count | what it is |
|---|---|---|
| P | 0 | every piece the furnisher places stands in its room, over a drawn floor |
| H ceiling | 15 | **the works' and grange's records are taller than their drawn rooms**, by 0.8 to 1.2 m in every Viridian building except the withering shed. The rooms in `kits/interiors/sets/viridian.js` reach the roof's underside, but the builders draw a ceiling at the wall-plate. Ceiling lamps set from the record would hang in the slab. Fix: the set's `h` from the builder's wall height |
| H floor | 4 | one sample in five: a kiln in the firing hall (drawn at 1.5 m); the stairwells in two scrap houses' upper floors (2.7 m under the floor). As drawn, not a fault |
| H other | 2 | `xa_scrap_mod_poor#2`'s second tank rises 0.7 m over its record (its dome); `#3`'s living room's ceiling falls under its stair. As drawn |
| R | 10 | **an upper floor no recorded way reaches**: the pack house's and the still house's stores and study, the grange's dormitories, and the scrap houses' bedrooms and stores (#0, #3). None of these records has a stair (`elevated: []`), so the walk cannot climb. Either the stairs go into the records (as the Atitlan houses' do) or the drawn buildings are missing them; the next step is to look at each building's drawn stair |
| U | 17 | **space no room claims**: the withering shed's loft (14 small parts at 4.2 m: it is drawn three storeys, with rooms on one), a 48 m2 enclosed bay in the rolling-and-firing house, 16 m2 in the still house, and a 48 m2 bay in the grange |
| D | 1 | the withering shed's middle street door stands on the end of the store/workshop partition: the wall's own end takes its middle |
| F | 1 | **`xa_scrap_mod_poor#1`'s second drum (a 7 m2 bunk room) holds no piece**: the inscribed-box furnishing missed it |

Not yet: a budgets file, and the probe in the nightly list (PLAN-PROVINCE.md section 11, C8).
