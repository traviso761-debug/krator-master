# Qiblai (the city), as built: review (2026-12-08)

`tools/asbuilt` (adapter `qiblai-city`, `--index-per-unit`) on `settlements/qiblai/dist/qiblai.html` (origin/main e28e98461):
every lot building's interior (targets/city/90u-qc-lot-interiors.js `QC_LIX`: each type planned once by the Qiblai kit and
cloned to its lots; the trigger builds every type and places every lot) and the walk-in rooms of 90t (`QC_IX.buildAll()`).
`FINDINGS.md` lists every finding; the sheets (3,049) are not committed. Nothing in the build was changed.

The run: page ready in 33 s, no page errors; 1,099 units, 6,726 rooms, every one furnished (69,150 pieces, none of the
rooms empty); 12,402 findings; 45 minutes on the arc lane.

Rerun 2026-12-08 on `claude/asbuilt-checks-2` 80d7744ac's tools/asbuilt (which reads closed door leaves by mesh: Dalab's
blocked doors were mostly leaves): the same doors, reach (6,576 of 6,726 from 1,055 entrances; 150 cut off in 44 groups)
and kinds of finding as below, 11,971 in all (106 of them the tool's new "sparse" check). What blocks the doors of section 1 is the kit's cut wall (`kit cut in chunk:*`) and the landmark's cube
(`qCubeW98`), never a leaf: section 1 is the build's. Section 0 is not settled by the rerun.

## 0. Read first: 196 lots read as unbuilt, by building type (not yet explained)

196 of the 1,099 lots carry nearly all of the "piece over a void" (7,221), "no ceiling" (1,221), "no floor" (360) and
"floor" (944) findings: their rooms, at every storey, see the terrain under them (the upper storeys' records 2.8 to 3.1 m
over it: `lot:1`, `lot:2`, bedrooms at 23.6 to 23.9 over ground at 20.8) and nothing over them within 80 m, the ground
storey's halls included. So in those lots no floor, partition or roof of the building is read at all.

It goes with the building type, not with the distance (these lots lie 408 to 812 m from the centre; the good ones 14 to 975
m): nine of the Qiblai kit's types (ids `3534608103`, `569057476`, `416174551`, `783859898`, `419268289`, `2042590156`,
`2596848579`, `184702290`, `3717156592`) appear almost only in them (3534608103: 1,008 findings in these lots, 13 in the
rest).

Two readings, not settled by this run:
- **the tool's**: these types' shells are drawn somewhere the Xanadu base does not read as walls. Its classify keeps the
  `chunk:` and `interior` groups and leaves out anything under a group named `qiblai-interiors` (taken as furniture) and
  any LOD copy. If `QC_LIX.place` draws these types' shells inside its own group, they were skipped.
- **the build's**: these types' exteriors are not drawn on their lots (a missing kit piece, a type whose shell is never
  built, or lots whose building is culled), so the interior stands on bare ground.

Check one lot of type 3534608103 in the page (its group's names and children after `QC_LIX.place`), then either widen the
adapter's classify (`classify` in qiblai-city.js) and rerun, or fix the type. Until then, read sections 1 to 3 as the
findings of the other 903 lots.

## 1. Shop doors that open into a wall, or are not cut (26 "into a wall", 26 "not opened")

- The house type's shop (`house.shop`, 17 doors: `lot:421`, `844`, `878`, `973` ...): its street doors (`>out#1`, `>out#2`)
  run into the kit's cut wall 0.2 to 0.28 m beyond their own line. The shop's second and third doors are placed on a
  wall the drawing does not have there.
- The same shop's `>out#1` is not cut in four lots (`lot:36`, `41`, `124` ...: the kit's cut wall 0.14 m off the door line),
  and a hall type (`1049476103.hall>out` and kin, 22 doors: `lot:54`, `106`, `125` ...) has its street door uncut on the line itself.
- The monastery's walk-in halls (`qb_ix_hall`, `gatehall`, `sanctum`, `assembly`, `hostel`, `vault`): one door each into
  a wall.

## 2. Houses that cannot be entered (150 rooms "cut off" in 44 groups)

Each group is one lot's house behind the door of section 1: the shop's street door uncut (`lot:36`: shop, store, cottage,
second store, 4 rooms), or the hall type's (`1049476103`: the hall and its bedrooms). Fix the doors and these open.

## 3. Ceilings and ways out

- 428 rooms have their drawn ceiling under the record's top, most by 0.67 m (the monastery's ranges, `qiblai:mon:0:
  w.range*`, dormitories, studies and stores at 37.56 against 38.23): a tall piece goes through it.
- 181 lots' street doors (`>out#1`) come out in enclosed space no room claims (halls 112, workshops 36, shrines 15),
  0.4 to 3.4 m up: the lot's yard or the building's own volume, not recorded as a room, or a step down.
- 949 "shell inside" and 894 "enclosed" findings: the kit's shells cutting the rooms and the yards no record claims;
  most of them in the lots of section 0.
