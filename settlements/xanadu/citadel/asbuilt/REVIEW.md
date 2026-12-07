# Erewhon's citadel and the Pleasure Dome of the Bay, as built: review (2026-12-07)

A reading of `tools/asbuilt` run on `settlements/xanadu/dist/erewhon.html?interiors=1` (origin/main 9280ab8dd), adapter
`erewhon`: the nine citadel buildings on `kits/interiors/sets/xanadu-citadel.js` (`xa_cit_*`, kits/xanadu 78n) and the
Pleasure Dome of the Bay (78c/78d), rooms as 89y planned and furnished them. `FINDINGS.md` lists every finding;
`<unit>/NN-y<level>.png` are the sheets. This file sorts them into what is wrong in the build and what is the tool's
reading. Nothing was changed in the build.

The run: page ready in about 9 minutes; 10 buildings, 153 rooms, 3,660 pieces; 1.78 M triangles indexed; 531 findings.
The folders carry a set index (`palace.1` is the Sultan's Palace, `vizier.2` the Grand Vizier's house, and so on): the
adapter numbered them by place in all of Erewhon's sets, fixed since for the next run.

| building | rooms | pieces | doors not cut | unclaimed | height | other doors |
|---|---|---|---|---|---|---|
| The Pleasure Dome of the Bay | 21 | 755 | 0 | 59 | 14 | 28 into a wall, 14 onto unclaimed |
| The Sultan's Palace | 46 | 1071 | 74 | 45 | 45 | 7 onto unclaimed |
| The Grand Vizier's house | 13 | 404 | 22 | 0 | 13 | 1 |
| The Court Temple | 5 | 131 | 8 | 11 | 5 | 1 |
| The guard's barracks | 13 | 148 | 20 | 0 | 12 | 1 |
| The Master of Mines' house | 13 | 264 | 20 | 0 | 12 | 1 |
| The Treasurer's house | 13 | 312 | 20 | 0 | 12 | 1 |
| The Chancellor's house | 13 | 288 | 20 | 7 | 12 | 1 |
| The envoys' house | 13 | 262 | 20 | 0 | 12 | 1 |
| The palace kitchens | 3 | 25 | 4 | 3 | 3 | 1 |

No piece stands off its floor or outside its room, no two room records overlap, and every room the records furnish holds
pieces (only the palace's ramps and the houses' landings hold fewer than four, as they should).

## 1. The citadel's inner doorways are not cut (208 doors, every building but the Dome): the real fault

Every citadel building is drawn with its partition walls whole. The planner's doors between rooms are in the records
(and in core/walk), but the drawn wall at each one is solid: the ray from 0.6 m inside meets the wall 0.04 m short of the
record's door line. Only the doors the kit's own shells cut (the hall's doors onto the court, the palace's court doors:
the green dots on the sheets) are open. On the Grand Vizier's house (`vizier.2/00-y174_05.png`) that leaves the library,
the chancery, the stair lobby and so the whole upper storey without a way in that a walker can see; each officer's house
is the same plan (20 doors each), and the palace has 74 such doors across its four storeys.

The likely cause: 89y's hollow walls (69e/69e6, which cut walls "where the kit's doors and windows are") only cut the
kit's own openings, while the citadel sets' partitions are drawn by the citadel sessions' own builder (78n) from the
planned rooms without the planner's doors. Where to look: 78n's partition drawing, against `planDoors` in
`window._interiors`. A fix cuts a doorway (and a leaf, core/door) at every planned door between two rooms.

## 2. The Dome's rooms are rectangles inside L-shaped drawn rooms (59 unclaimed, 1134 m² the largest)

89y says it: each Dome room is "the largest rectangle of a room" (sets/xanadu.js), since the builder (78d) draws its own
walls. The sheet (`pleasure_dome/00-y171_3.png`) shows the cost: the arcaded hall round the font is a 40 x 53 m drawn
space whose record is only the square round the font (U8, 1,134 m² claimed by no room), the south-east bath court is 924
m² unclaimed (U14), and the music room's and kitchen's L-arms, the two rooms by the hospital (U2, U3: 112 m² each) and
the round pavilion (U1) are unclaimed too. Unclaimed space is never furnished and is not in the reachability audit.
The hall's record also stops at 178.8 where the dome is drawn to 211.3 (H5): 32 m of dome that no room claims (fine to
leave so, but a sheet of the dome's upper levels is all "unrecorded").

The Dome's 28 "into a wall" doors are its street doors meeting a second wall 0.28 m beyond the first: the builder draws
an inner and an outer wall face (the doubled lines on the sheet) and the street doors pass only the first. Worth a look
on the page; if the doors are walkable there (78d's own core/walk floor), the second face is a lining the door should
cut too.

## 3. Ground-storey ceilings drawn under the record's top (133 "shell inside"): minor

In every building most rooms have faces inside the record's height, 1.3 to 2.4 m under its top (the vizier's chancery:
the drawn ceiling at about 177.7 in a storey recorded from 174.05 to 180.2). That is the next storey's floor package
or the vault drawn thicker than the records allow; the four "shorter" findings in the palace are the same thing where the
ceiling probe hit it. Harmless to a walker; the furnisher may stand tall pieces (wardrobes, shelves) into it.
The Dome's "shell inside" faces at 176.16 in the rest rooms are mostly `kglass:lit` (lit glass, the clerestory) and are
not a fault.

## 4. The palace forecourt strips and the temple (45 + 11 unclaimed): look, probably leave

The palace's unclaimed space is mostly the strip outside its south front (U1-U7, the arcade or wall walk along the
forecourt, 4 to 86 m²) and small pockets; the temple's 11 are its upper drum, never recorded. Neither is a room anyone
is missing, unless the arcade is meant to be walked.

## What the tool may misread here

- Walls are the kit's instanced items, read per instance; door leaves (core/door) are left out, so a door with a leaf
  reads open. A doorway cut in the item mesh but not in its instance matrix would read shut; none was seen on the sheets.
- The page draws no interior shell separate from the outer one (0 interior-shell triangles), so a partition and an
  outer wall are told apart only by the record.
- "Unrecorded" levels are storeys the tool cut because the drawn height runs on; they hold no rooms by design.

## Order of work, if the citadel sessions take it up

1. Cut the planned doors in the citadel's partitions (section 1): it is the one fault a player would meet, and it seals
   rooms and storeys.
2. Give the Dome's L-shaped rooms their full outline (a polygon, not the largest rectangle), or record the hall's arcade
   and the bath court as rooms of their own (section 2), so they are furnished and audited.
3. Rerun `tools/asbuilt` (the command is in `tools/asbuilt/README.md`, adapter `erewhon`) and compare.
