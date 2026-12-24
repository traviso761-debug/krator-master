# W5, the Winda Riba oasis ("Wadi Winda", working name): a Dasri oasis village in Iziz land, native Godot (plan, 2026-12-21)

Session 3 of the owner's Greater Xanadu wave (`openworld/xanadu-sphere/PLAN-GX-SETTLEMENTS.md`); the owner chose to build it
on 2026-12-21. The pin is `sq11desertw5`, px **1172,1042**, recorded "Dasri village (to be named)". **The name is not
ruled**: "Wadi Winda" is the draft's (`core/simulation/PROPOSAL-JABAL-EAST-NOMADS.md` question 9) and is used here as a
working name only; the folder and ids say `wadi-winda` / `ww` and change with the name. No sim layer in this pass.

## 1. What it is

The owner, 2026-11-15 (`openworld/TRADE-SCOPE.md` section 13): **W5 stays a Dasri oasis village in Iziz land**, not one of
the mixed Izani-Dasri villages (W4, W6, W7, W8). Its people are Bowl Dasri (`lore/PLAN-DASRI-SPLIT.md`), tolerated by the
Empire. The draft proposal's reading (not ruled): an autonomous safe-conduct oasis that waters the Imperial patrol camels
and the caravans, with a winter camp ring of the bands round it.

## 2. The site (`TRADE-SCOPE.md` section 13; rerun by the ground bake)

465 m, BSh, 423 mm, +22 C mean, on the **Winda Riba** (11 m3/s), 50 and 235 km2-eq of farmland and grazing within 10 km,
in the Empire of Iziz; north of the Bowl's rim, 190 km from Locus. **The frame**: metres east and south of the village's
well-head on the river terrace the bake picks (the flattest dry ground within 2 km of the river, above its flood); the
pin's offset in `ground.json`.

## 3. The village (`core/hamlet`, the `dasri` row, `farming` focus)

About **450 settled**: `KHAMLET.village` with `KHAMLET.CULTURES.dasri` (`core/hamlet/ext/24-hamlet-dasri.js`), as Mantis's
Resinmonger Estates: the elder's house (`ds_vil_house_elder`), poor and middling houses (`ds_vil_house_poor/mid`,
compounds), the call tower, a souq row and the cookhouse, the granaries, **saqiya wells** lifting from the river terrace
into the date gardens and fields, a shade loggia, a watch post. Fields and date gardens on the terrace between the village
and the river, a leat from a weir upstream (Esper's leat rule: it runs downhill every metre). The bands' winter pitch a
`core/camp` halt line outside the village (drawn from the `desert-nomads` / `tents` packs, empty of a band in this pass).

## 4. The Godot build

| Layer | Where |
|---|---|
| Ground | `settlements/wadi-winda/tools/bake_ground.py` -> `godot/data/wadi-winda/` (near 4 m +-2,400 m, mid 32 m +-9,600 m): the model bicubic, the river and its terrace, the fields' terraces, the leat |
| Layout | `src/40-ww-village.js` on `KHAMLET.village` (`rand` on `core/rand`, `core/space`), baked by `bake_ww.js` -> `wadi-winda-laid.json`; `test-ww.js` |
| Kits | the `dasri` subset pack |
| Scene | `godot/wadi_winda.tscn`, `godot/wadi_winda.gd` (extends `esper.gd`) |
| Test | `godot/tests/wadi_winda_test.gd`: data present; every lot a Dasri piece; census 400-500; no lot in the river or below its flood line; the leat downhill; no Label3D |
| Shots | one batch: the oasis from the river, the village at eye level, the saqiyas and gardens, dusk |

## 5. Open

- **The name** (to be ruled by the owner; the working name stands until then).
