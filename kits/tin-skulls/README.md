# kits/tin-skulls: the Tin-Skulls' camp kit (BF-07)

The Tin-Skulls (`core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md` BF-07, boss "Unit Zero-Nine") rivet Stalker scrap-plates to
their heads and smear themselves in machine-wax, sure Hub 01's machines take them for machines. Their HQ is a body segment of
a Launch arcology that came down in the Catch, broken along a 6 km trail beside a spring its crater opened, far off the
caravan trail; what brought it down is an open mystery, and the wreck is a semi-open secret the band has always kept from
looters. Plan and decisions: `PLAN.md` (section 0 is the as-built state); design doc
https://claude.ai/artifact/2bRZ1JaGtgm2NsJqmLGfkh.

```
python3 tools/build.py kits/tin-skulls                       # dist/tin-skulls.html
python3 kits/tin-skulls/verify.py kits/tin-skulls/dist/tin-skulls.html --assert [--interiors]
node kits/tin-skulls/tests/test-tsmod.js                     # the shanty record
node kits/tin-skulls/tests/test-tsfix.js                     # the wreck, the pieces, the HQ programme, the sub-camps
python3 tools/asbuilt/asbuilt.py kits/tin-skulls/dist/tin-skulls.html --adapter tin-skulls --out kits/tin-skulls/asbuilt --no-snap --no-png --assert tools/asbuilt/budgets.json
```

## What is in it

- **Shanties** (`TSMOD`, 88p, on `core/modhouse`; drawn by 88r): five frames (lean-to, panel shack, dugout under a vault,
  rib tent, wing-shade under a wreck slab), three ranks (unit, senior, prime), three sites (`wreck`, `rim` for the Catch
  sub-camps, `basin` for the SE basin's, where hull salvage is scarce), standing or shattered. Every doorway carries a leaf
  (hide, plank, Stalker plate, an Ancient hatch); every vent a cover. Defs `ts-<site>-<rank>`; `o.frame`, `o.state`, `o.v`.
- **The wreck** (`TSFIX`, 88q; drawn by 88s): `tsw-segment` (the HQ: the body on its side, the storey slabs on edge as bays,
  rooms either side of the gangway), `tsw-crater` (the oblique gouge round the spring, the nose with the bridge
  driven into it), `tsw-crumple`, `tsw-terrace`, `tsw-engines` (the skirt and bells upended at the field's far end), `tsw-overhang` (a shed hull panel come down as a vault, 13 shanties in its shade). All are
  ruins watched by `core/ruins`.
- **The crash** (`TSCRASH`, 88u): the Launch's every part placed once: it came in nose first from orbit at a slant, so the
  bridge lies in the nose in the gouge at 0 km and the engines end the field at 5.9 km, the terraces short of the gouge; its shed hull panels, the overhangs among them; `TSFIX.TRAIL` is set from it. `FIELD-PLAN.svg` is the
  plan (`node tools/field_plan.js`); PLAN.md section 0a has the assumptions.
- **The band's pieces** (`tsf-*`): the gate, the crater cistern (holds 242 t: the CARGO rule), the Plate Shop, the Oil
  Chapel in a bell's throat, the Listening Mast, the yard cages, the Declaration Post (at the engines, 6 km from the water),
  the picket line, a sand bed.
- **The HQ programme** (`TSFIX.hq()`): `KCAMP.outlawHQ` (core/camp 52, the shared contract `core/camp/PLAN-OUTLAW-HQ.md`)
  on the shell form, one slot a bay; the drawn rooms take its kinds.
- **Sub-camps** (`TSCAMP.subCamp`, 88t): `KCAMP.outlawCamp` with the `tinskull` row and two to four sand beds by the road.

Global names: `TSMOD`, `TSFIX`, `TSCAMP`, `TSK` (what the page drew, for verify), `tsHQrec()`.
