# Theodiga province: the Godot interiors, as built (2026-12-16)

The interiors db682d69e added (Misṭ-Gārḍan's works and grange on `viridian.glb`, the scrap houses on `xanadu-scrap.glb`),
read as drawn by `godot/tests/xa_asbuilt_probe.gd` (tools/asbuilt's checks in Godot: the HTML twins are retired, and no adapter
reads a Godot pack). 16 units, 43 rooms, 410 pieces. This folder's `FINDINGS.md` and `findings.json` hold the run's own report.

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
