# kits/hullfall: Hullfall, the Station crater's scrap village (W9)

A Dasri scrap village in the crater a 600 m piece of the Station dug three centuries ago: hull plates lean off the crater wall
and the village works in their shade (`PLAN.md`; lore `lore/PLAN-DASRI-SPLIT.md` 4a).

```
python3 tools/build.py kits/hullfall                       # dist/hullfall.html (+ its texture pack beside it)
python3 kits/hullfall/verify.py kits/hullfall/dist/hullfall.html --assert [--interiors]
node kits/hullfall/tests/test-hlf.js                       # the record: the Tooth's audit, the overhangs, the village, the yard
python3 tools/textures/pack.py kits/hullfall               # after a change to materials.json
```

| Fragment | Tag | What |
|---|---|---|
| `26k-kit.js`, `39j-hlf-ix.js` | data | the kit, its palette (with the keys the Tin-Skulls toolkit asks for), the furniture chain, the tag culture `hullfall` (in `core/tags/52-core-tags-vocab.js` since 2026-12-14) |
| `30-hlf-record.js` | G data | `HLFIX`: the Station, the Tooth, the crater, the overhangs, the audit, the trade, the pieces, the village, the yard |
| `kits/tin-skulls/src/40-ts-kit.js` | draw | read in place (`TS_IN_PLACE` in `build.py`) |
| `40-hlf-kit.js` | draw | the overhang (cliff and plate), the sheet roof, the torn frame, the domes' shell |
| `45-hlf-pieces.js` | draw | the ten pieces `hlf-<id>` |
| `88v-hlf-wall.js` | draw | `hlf-wall`: three overhangs and their homes as the village lays them |
| `89-rows.js`, `91z-hlf-world.js` | data | the sheet's rows; core/ruins watches the wreck |

Rules the kit keeps: every opening closed (`HLFIX.openings`); every planned door cut and counted (`KDOORCUT.hullfall`); every lot
under a plate clears it (`HLFIX.underFits`); the Tooth's tonnes all placed (`HLFIX.audit`); the yard by its racks and its bed.
