# Strongbow today, as built: review (2026-12-07)

## Status after the fixes (2026-12-08, branch `claude/asbuilt-arcologies-f98e9e`)

Rerun of the same tool (338f400b1, adapter `strongbow`, `--no-png`) on the page built with the fixes; `FINDINGS.md` and
`findings.json` here are that rerun.

| finding | before | after |
|---|---|---|
| height: taller | 10,814 | 593 |
| height: no ceiling | 1,280 | 174 |
| door: not opened | 210 | 63 |
| door: into a wall | 54 | 54 |
| reach: cut off | (not run) | 13,450 |

- **Section 2, ceilings: fixed for most.** Every room floor is drawn with an underside 0.12 m under it (`8ax4-sb-rooms.js`), so the
  storey below has a ceiling. The build checks it (`KBUILDCHECK['floor-undersides'].strongbow`).
- **Section 1, the ring doors: fixed.** The terrace ring buildings' doors are cut in the ring wall (`sbRoomsRingCuts` →
  `SB_CUTS.rings` → `targets/strongbow/8aw2`); 3 ring doors remain "not opened".
- **Section 1, the gallery doors: open.** 46 "not opened" and 48 "into a wall" on the east and west galleries' rooms (blocked
  0.3-0.5 m past the door line). The T2 bridge door, spokes 6.0/6.1 and the rim floors (2 "into a wall"): open.
- **Reach, 13,450 cut off:** the reach check is new in this tool; it finds nearly every room cut off, which reads as the adapter
  giving it no links between the rooms' storeys, not as the page. Not judged here.
- Sections 3 and 4: open.

`tools/asbuilt` (adapter `strongbow`) on `kits/ancients/dist/strongbow-today.html` (origin/main 9280ab8dd): the arcology's
interiors, `sbRoomsPlan()` (`settlements/strongbow/src/33-sb-rooms.js`, drawn by `8ax4-sb-rooms.js` in buckets the trigger
builds all at once and pins shown). The town's interiors (`sbTownDraw`) were not read. The records place no furniture, so
nothing here checks pieces. `FINDINGS.md` lists every finding; the sheets are SVG only (`<unit>/NN-y<level>.svg`: 40 units,
181 storeys). Nothing in the build was changed. The run predates the reach check (R).

The run: page ready in 6 s, no page errors; 40 units, 13,794 rooms; 1.55 M triangles indexed (1.29 M of them the rooms' own
floors, walls and stairs); 24,229 findings, of which 10,814 "taller" and 10,639 unclaimed (sections 2 and 3). Two hours on
the arc lane.

## 1. Doors (210 "not opened", 54 "into a wall", 7 others): real

- **The towers' ring rooms' ways out** (T1 to T5: 30 each, 150): the door out of each ring room meets the drawn wall 0.01 m
  from the door line. The walls are drawn as the blocks the walker meets (8ax4: "the walls as the blocks the walker meets"),
  and at these doors no gap was left. If core/walk takes the same blocks, the rings are sealed.
- **The galleries** (gal.e.0-2, gal.w.0-2: 46 not opened, 49 into a wall): doors from the bays' rooms to their corridor meet
  a wall 0.3-0.5 m past the door line, or are not cut.
- **The spokes**: a few rooms' doors to their corridor (`sb.sp.3.0` L5: 0.34 m into a wall, one not cut).
- **Two hatches** (`sb.sp.4.1`, `sb.sp.3.1` neck, down): the hatch runs into the barred block (a locked door, by design?).
- **The bridge door** from T2 into gal.e.0's L4 hall comes out on no room, both ways.
- **Three galleries' street doors** come out in enclosed space 18 m under a roof.

## 2. The rooms have no ceilings (10,814 "taller", 1,280 "no ceiling")

Each room's floor is one polygon facing up (8ax4 line 38: `f.y + .03`), and nothing is drawn under the storey above. Seen
from inside, the next storey's floor is culled, and the eye sees up to the drum's skin (26 to 68 m over the spokes' rooms;
nothing at all in 1,280 rooms of the Order's tower and the galleries). Either draw the floors' undersides (a double-sided
slab or a soffit) or accept rooms open to the skin. This also makes the "taller" count useless here until it is fixed.

## 3. Volume no room claims (10,639 parts, 1.3 M m² across the planes)

574 parts over 500 m²: the towers' drums (T1-T5: about 5,000-7,300 m² a storey round the ring rooms, "beside no room"), the
Order's tower and the nock (about 7,000 m²), the foot's back stores and homes. These are the towers' cores and halls, inside
the skins, at storeys where the plan has only the ring. Read the sheets of one tower (`sb.T4/`) before deciding whether
they are halls the plan is missing or voids by design.

## 4. Smaller

- **96 "floor"**: the rim's rooms (82) stand 0.5-1 m under the drawn floor; `sb.sp.5.0` L5 (7) under a 0.55-0.99 m rise.
- **17 "no floor"**: the spokes 6.0 and 6.1's corridor and core at every storey: nothing drawn within 5.4 m under them.
- **232 overlaps**: the foot's back stores' hall against its bays' end rooms (4.38 m² each); the planner's rooms meeting.
- **671 "shell inside"** and **209 "shorter"**: the arcology's own slabs inside the galleries' and rim's records.
