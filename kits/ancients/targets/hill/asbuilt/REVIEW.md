# The Hill Arcology (Stair), as built: review (2026-12-08)

`tools/asbuilt` (new adapter `hill`, `--index-per-unit`) on `kits/ancients/dist/hill.html` (origin/main e28e98461, which
holds the Hill's rooms from 61ceefed4, the latest version of the target): the rooms `HILLROOMS.plan` lays behind the
dwelling fronts (targets/hill/8ay0) as `8ay1` draws them, at both sites: the intact Hill (decay 0) and the ruin (decay 1).
Run on `claude/asbuilt-checks-2` 5ce62efcb's tools/asbuilt with the adapter added. `FINDINGS.md` lists every finding; the
sheets (218) are not committed. Nothing in the build was changed.

How the adapter reads the Hill (tools/asbuilt/adapters/hill.js):
- a room is a sector of its level's slot (s0..s1 along the contour, r0..r1 out from the axis) at its record's floor and
  clearance; each bay's inner street is a room too; neighbouring bays' streets on a level are linked (the cross walls are
  cut for the street);
- the doors are where 8ay1 cuts them: the front room and the first deep band onto the street, each deeper band into the
  band in front, and the front room's facade door onto the gallery (the middle opening; a shop's open front), which is the
  way out. The plan's own access graph (terraces, stairs, climbs, the cores, seals and jams) is not used: the gallery is the
  outside. Destroyed rooms are left out;
- the pieces are the drawing's probe points (every kit box laid), each at the deck's height under it (`HILLROOMS.floorY`);
  the rooms' banks (`hrBox` ...) and the terraces' planting (`leafCard`, `vine`, `moss`) are never walls.

The run: page ready in 5 s, no page errors (`dist/ancients.tex.ancients.js` pulled from LFS first; the first run, without
it, was void); 22 units (ten levels each, a site at a time); 8,616 records: 3,589 rooms and 1,267 streets in the intact
Hill, 2,592 standing rooms and 1,168 streets in the ruin; 209,900 pieces; 13,743 findings; 246 s (on 5ce62efcb's tools/asbuilt).

## 1. Rooms laid where the Hill has no deck (about 137 rooms; 1,901 pieces over a void)

The plan lays rooms in places where the kit draws no plate: their pieces stand over nothing, and the probe finds the floor
3 to 4.6 m under the record or none within 5.5 m, and the ceiling 8 to 54 m over it. Nearly all in the intact Hill:
- `stair.L014.B02d3`, `L015.B02d` (the floor 4.5 m down, nothing over it for 30 to 35 m), and bay 2 again at `L060`, `L061`
  (`B03d`, `B03d2`: floors 3.1 to 4.6 m under the records) and `L069`: a shaft or well runs up through bay 2 to 3 that the
  plan does not see (the antechamber's hall, `THALL`, at the foot; a core's drum higher up);
- the summit's levels: `L100.B12d2` (78 pieces), `B12d3`, `L101.B11d3` (no floor), `L102.B07d2` (no floor): the top
  plates thin out under the summit city and the rooms run past them;
- `L027.B09f` (ceiling 54 m up), `L039.B15d`, `L050.B08d2`; in the ruin, `L097.B12d` (60 pieces).
The plan reads the deck as `hillAwnY` from the kit's pure functions, which do not know where the kit cut the plates
(wells, the hall, the cores' drums, the summit's edge). The rooms need the same mask the drawing uses (`site.lost` takes the
ruin's holes; nothing takes the intact Hill's openings).

## 2. Ways in: 108 rooms cut off (102 in the ruin), 56 doors blocked

Reach: 8,508 of 8,616 records from 2,117 facade doors. The blocked doors:
- 32 "not opened" and 24 "into a wall": the kit's own props (`hiProp`, 25) and rubble (`rubble`, 11) across the doorway,
  the plaza stairs (`plyStair`, 4) running through a street door, and unnamed deck mesh (16);
- 40 doors onto no room (38 in the ruin): a room's door to a street the ruin has taken (`st.gone`) or not laid;
- the ruin's cut-off rooms are deep bands whose way to the street runs through one of these.
The intact Hill's six cut off are `L108.B11d3` and `d4` (behind a blocked door between bands) and kin at the summit.

## 3. The kit's stairs through the streets, and overlaps

- The plaza stairs (`plyStair`) pass through the inner street of bay 8 at levels 9 and 33, and bay 2 at level 54, in
  both sites: the stair's soffit is the street's ceiling there, 0.64 to 1.6 m under the record's top.
- 25 overlaps: a deep room's record reaches 0.3 to 0.5 m into the front room of the level above (`L020.B10d` and
  `L021.B12f`, 26.6 m²; `L101.B12d` and `L102.B08f`, 10.8 m²; levels 20 to 21 and 100 to 102): the clearance `h` is taken
  at the room's lowest soffit point, but the level above's front room sits lower than that soffit at its back.
- Four ruin streets have nothing over them (`L036.B03`, `L066.B06`, `L067.B10`, `L072.B05`): the plate above is gone; open, as
  the ruin means.

## 4. Read with care

- **"shell inside" (3,672) is the deck, not a fault.** The first run's 8,546 counted every room's own walls (probe.js inset a
  room on its bounding box; `claude/asbuilt-checks-2` 5ce62efcb insets on the outline, and this run takes it). What is left
  is unnamed deck and soffit mesh (382 k m² of the faces; the kit's rubble, plaza stairs and props about 9 k m² each): a
  room is read as a flat band from its record's floor to its top, but the Hill's deck falls a metre and more from a deep
  room's front to its back (`hillAwnY`'s droop and wave), so the deck and the soffit cross the band. Only the props, rubble
  and stairs among them are worth a look.
- **Sparse (2,526).** The fittings are kit boxes, about one per 10 to 21 m² against the catalog targets of 7 to 12: the
  Hill has no catalog furniture yet (ROOMS.md, "Open").
- **"enclosed" (5,034) and 241 ways out onto unclaimed space:** the gallery (the open, double-height street under the plates
  above, which no record claims) and the space between the rooms and the dwelling front. Expected: the plan does not
  record the gallery.
