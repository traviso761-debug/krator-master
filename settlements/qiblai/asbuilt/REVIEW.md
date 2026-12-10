# Qiblai (the city), as built: review (2026-12-10)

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

## 0. Settled (2026-12-10, the towns session): the 196 "unbuilt" lots were the tool's

The city's chunk groups are hidden away from the camera, as Opal Ford's are, and the probe skipped hidden meshes: in the
lots far from the load camera no floor, partition or roof was read. The adapter now reads them (indexHidden: true in
	ools/asbuilt/adapters/qiblai-city.js, passed through xanadu.base.js). The rerun (26 s to ready, 23 min on the arc lane,
SVG sheets only): 2,020 findings (11,971 before). Gone: every "piece over a void" (7,221), "no ceiling" (1,221) and "no floor"
(360); "floor" 944 to 231, "enclosed" 894 to 306. Nothing in the build was changed.

With those lots' walls now read, reach is 6,554 of 6,726 rooms from 1,050 entrances (172 cut off in 49 groups, 150 in 44
before), doors "into a wall" 28 and "not opened" 29 (26 and 26 before), ways out "onto unclaimed" 247 (181): the faults of
sections 1 and 2 in the lots the first runs could not see. Section 1 and 2 below are the first runs' reading, still true in
kind; the counts are the rerun's.

## 1. Shop doors that open into a wall, or are not cut (28 "into a wall", 29 "not opened"; 26 and 26 before)

- The house type's shop (`house.shop`, 17 doors: `lot:421`, `844`, `878`, `973` ...): its street doors (`>out#1`, `>out#2`)
  run into the kit's cut wall 0.2 to 0.28 m beyond their own line. The shop's second and third doors are placed on a
  wall the drawing does not have there.
- The same shop's `>out#1` is not cut in four lots (`lot:36`, `41`, `124` ...: the kit's cut wall 0.14 m off the door line),
  and a hall type (`1049476103.hall>out` and kin, 22 doors: `lot:54`, `106`, `125` ...) has its street door uncut on the line itself.
- The monastery's walk-in halls (`qb_ix_hall`, `gatehall`, `sanctum`, `assembly`, `hostel`, `vault`): one door each into
  a wall.

## 2. Houses that cannot be entered (172 rooms "cut off" in 49 groups; 150 in 44 before)

Each group is one lot's house behind the door of section 1: the shop's street door uncut (`lot:36`: shop, store, cottage,
second store, 4 rooms), or the hall type's (`1049476103`: the hall and its bedrooms). Fix the doors and these open.

## 3. Ceilings and ways out

- 428 rooms have their drawn ceiling under the record's top, most by 0.67 m (the monastery's ranges, `qiblai:mon:0:
  w.range*`, dormitories, studies and stores at 37.56 against 38.23): a tall piece goes through it.
- 181 lots' street doors (`>out#1`) come out in enclosed space no room claims (halls 112, workshops 36, shrines 15),
  0.4 to 3.4 m up: the lot's yard or the building's own volume, not recorded as a room, or a step down.
- 949 "shell inside" and 894 "enclosed" findings: the kit's shells cutting the rooms and the yards no record claims;
  most of them in the lots of section 0.
