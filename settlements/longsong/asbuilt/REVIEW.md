# Longsong as built: the first run, read by hand (2026-12-07)

`tools/asbuilt/asbuilt.py --adapter longsong` on the page of `claude/longsong-drum-fill` at dbbcb8999 (the drum
branch, mid-change on 40c, 62, 99 and the monastery's nav), arc lane, 338 s. 25 units, 728 rooms, 70 sheets, 363
findings (`FINDINGS.md`; codes below are `<sheet> <code>`). Nothing here is fixed: this is the list.

Sorted into **faults** (the drawing and the records disagree in a way a player would see), **gaps in the records**
(drawn space or a way out that has no room record, where the drawing is probably right), and **the tool's reading**
(findings that are the probe's limits, kept so the next run can be compared).

## Faults

1. **The Hall of Pillars' "twig band" is a ceiling.** `white-palace/01-y35_5` H1-H12, H11: the band (`Longsong (the
   twig band)`) is drawn as a 1325 m² plane at y 38.4 across the whole base (x -92..92, z 10.7..17.9), 1.25 m under
   every room's ceiling (39.65). Seen from inside (arc, 2026-12-07): a grey plane cuts the pillars. It also closes the
   base stairs' way out (`00-y31` D1, D2: "under the twig band, 5.9 m up").
2. **The White Palace's L2 front range has a slab and a roof inside it.** `white-palace/04-y49` H5, H7, H8, H9, H10,
   H13, H14: in the Testimony, the Library, the Scriptorium and the Gallery a lime-render slab is drawn at y 49.8, 0.8 m
   over the record's floor (x -79.8..-42.2, z 21.2..29.8 and along the range), with the furniture sunk into it; the
   Testimony holds a terracotta-tile hip roof (97 m² of tile faces inside the room). H6 (`wp.k2.gallery`): painted
   ceiling at 51.1, 2 m under the record's top.
3. **The Assembly drum (the drum branch's work in flight).** `white-palace/02-y40` H2, H3; `04-y49` H1, H2; `06-y58`
   H1, H2: the drum's brick stands inside all three of its rooms (`wp.assembly` 3106 m², `.upper` 1821 m², `.top` 1785
   m² of brick faces inside the record's circle) and shows a brick ceiling 4.5-4.8 m under each record's top (44.2 under
   49, 53.2 under 57.65, 62.2 under 66.65): the storey bands are drawn as floors across the drum, or the drum's circle
   is smaller than the rooms'. Over the top room the cone is still an empty attic: `08-y67_05` U1 (436 m², x -12..12,
   z 68..92), `09-y71_55` U1 (216 m²), `10-y76_05` U1 (74 m²), all under lacquered timber. Re-run when the drum branch
   lands.
4. **The L1 front range's ceiling is 0.65 m low.** `white-palace/03-y44_5` H1, H6, H13, H15 (wardens, guests, tea
   hall, Hall of Welcome): a dressed-granite slab at y 48 (720 m² each over the wardens and the tea hall, H2, H12), the
   records' tops at 48.65.
5. **The Red Palace's roof rooms sit in the roof.** `red-palace/06-y67` H1-H4 (`lr.hours`, `lr.observatory`): a painted
   ceiling at 69.1 under a record top of 75.65 (-6.55 m) and over 2000 m² of paint, red-ochre limewash and brick inside
   each room; `05-y62_5` H1, H2 (`rw.k5.horns`, `rw.k5.upper-store`): 231 and 158 m² of granite at 66.5 inside them.
6. **Doors that open into walls.**
   - The front drums' stairs: `white-palace/02-y40` D1, D2 and `03-y44_5` D1, D2, D6, D9: the doors from the guards',
     the wardens', the guests' rooms and the Hall of Welcome to the east and west drums' stairs are not cut in the drawn
     wall (lime render, within 0.2 m of the door line).
   - Novices' room / arrival hall (`02-y40` D4, D5) and gallery / library (`04-y49` D5, D6): the door between them is
     not cut (brick; lacquered timber).
   - The cell corridors' end doors to the front range's stairs and the back stair: `03-y44_5` D3-D5, D8; `04-y49`
     D1-D4; `05-y53_5` D1-D4, D6-D8, D10; `06-y58` D2, D4: a wall 0.3-0.6 m beyond the door line at every storey (the
     stairs are not rooms; the wall stands where the stair would start). `03-y44_5` D7: the west study's door to the
     monks' west corridor, 0.98 m.
   - L4's cell corridors to "the east/west range's roof" (`06-y58` D1, D3): a wall 1.2 m beyond.
   - The Red Palace: the wings' stairs at every storey (`red-palace/01..05` D2/D3, D1/D2: red-ochre limewash 0.98 m
     beyond the door); the stair hall to the Red Palace's stair (`05-y62_5` D1, `07-y71_5` D1: 1.2 m);
     `01-y44_5` D1 (the front stair's door is not cut in the interiors' wall); `09-y82_74` D1 (the roof walk's door to
     the stair house is not cut).
   - The Vault's top (`red-palace/00-y40` D1-D7): every door round `rp.k0.deep-stair` (to the archivist, the catalogue,
     the east lobby, the Deep Stair down) is uncut in the Vault's chiselled stone. With O1 below this is one fault: the
     Deep Stair is drawn by the Vault (66), its doors by the Red Palace.
   - The wards: the barracks' armoury and drill-master doors to the court (`barracks/00-ym4_5` D2, D3) and the
     Geomancers' bath (`geomancers/00-ym4_5` D1) meet the court's own wall 1.1 m out; only the next door along has an
     opening.
7. **Two records for the Deep Stair.** `red-palace/00-y40` O1: `rp.k0.deep-stair` and `lv.deep-stair` share 422 m² of
   plan over 4 m of height.
8. **Pieces over no floor.** `white-palace/06-y58` P1, P2 (a bell tug and a bench in the L4 inner-east cell corridor,
   x 58, z 87-90); `red-palace/07-y71_5` P1 (a tapestry in the Chronicle Hall with nothing within 1.8 m under it);
   the printing house's bindery (`printing-house/01-ym3_3` P1-P3: lathe, larder, stool at x -125.5, z -139..-141, the
   bindery's way out D1 also comes out in unclaimed space there: the stairwell's hole); the upper-floor stair rooms of
   the paper mill, the granary, the caravanserai and the Geomancers (P1 on each: a store, pennants 3.7 m up, a lamp, a
   bale rack): pieces placed in the stair's opening.
9. **The Room of Slow Water is empty.** `hall-of-forms/00-ym4_5` F1: `ward.hall-of-forms.slow-water`, 173 m², furnished
   by its record, holds no piece.
10. **The Eastern Watch is 0.5 m taller than its room** (`eastern-watch/00-y68_86` H1: brick ceiling at 73.66, record
    top 73.16), and its roof encloses 4 unrecorded storeys above (`01..04`, U1-U4).
11. **The gatehouse's guard room has a low ceiling and the gate's towers are hollow.** `gatehouse/00-ym7_5` H1: glyph
    panels at -5.5, 2.45 m under the record's top; H2, H3: 308 and 286 m² of glyph panels and granite inside the west
    guard room and the stair; `04-y11_7` H1: 404 m² of glyph panels inside the gatehouse hall. Unclaimed volumes in
    both pylons from y 2.1 to 20.7 (`02-y2_1` U1, U2; `03-y6_9` U1, U2: 224 and 114 m² under granite; `04..06`).

## Gaps in the records (drawn space with no room)

- **The Debate Court's gallery.** `white-palace/03-y44_5` U5 (393 m², x -34..34, z 30..60, under lacquered timber 2.7
  m up and over it 1.8 m down) and `02-y40` U1, U2, U16: a covered gallery is drawn round the court at L0 and L1;
  doors already lead to it (`02-y40` D6, D7: the stairs to "the Debate Court"; `03-y44_5` D10: the Hall of Welcome to
  "the Debate Court's upper gallery"), but no record claims it.
- **In front of the base.** `white-palace/00-y31` U1 (413 m², x -41..18, z 4..10) and `01-y35_5` U1 (196 m²): enclosed
  under the White Palace's front, 14-20 m over the rock: a sealed void behind the front wall.
- **Behind the Red Palace's south kora.** `red-palace/00-y40` U2 (326 m²) and `01-y44_5` U2 (262 m²): a strip x -28..28,
  z 144..150, under the red palace's L2 shells.
- **The front range at L3** (`05-y53_5` D5, D9: the corridors' ways out to "the front range" come out under lacquered
  timber with no room), **the Red Vestibule and the Assembly** (`02-y40` D3; `red-palace/00-y40` D8: each other's way
  out comes out in unclaimed space under the drum's brick: the link between them is not a room).
- **Over the Red Palace's wings** (`red-palace/08-y76` U1, U2: 88 and 120 m² under lacquered timber and lime render,
  the wing roofs' attics).
- **The printing house's eaves** (`printing-house/00-ym7_5` U1-U4, `01-ym3_3` U1-U4: strips 6-9 m wide down both long
  sides, 58-332 m², under the wavy roof 6.9 m up): covered ground the press could use, or the roof overhangs too far.
- **The wards' gates** (`barracks` U1, `smithy` D1, `caravanserai` D1, `barracks` D1, `printing-house` D1): each gate's
  way out to the avenue comes out under its own awning or roof, 1.1 m up: a porch with no record. Small (4-6 m²).
- `hall-of-forms` U1-U6 over its roof (y 0, unrecorded): the drill hall's roof space.

## The tool's reading (not faults, or not yet known)

- **Built-in granite in the ward houses.** `barracks` H1, `smithy` H1, `carpenters` H1-H3, `geomancers` H1, `servants`
  H1, `infirmary` H1, H3, `dairy` H1: 57-201 m² of dressed granite inside the room 0.6-1.5 m over its floor, the same
  73.2 m² in five houses. The rooms' drawn floors and ceilings are right (e.g. the barracks kitchen: -4.48 / -0.65), so
  this is probably a hearth, a range or a plinth course 64 draws inside the outline; look at one before calling it a
  fault.
- **Window and door frames.** 78 of the 130 `shell inside` findings are under 15 m² of lacquered timber, paint and
  window glass at a room's wall line (the stairs and corridors of `wp.k0`-`k4` at z 93.8): the windows' reveals stand
  0.3 m into the room. The check's inset could grow to 0.5 m.
- **The Closed Ward's fields.** `closed-ward/00-y40` H1-H5: "The fields" and "The crops and the orchards" (40-90 m²)
  read inside the guest rooms, and the guest room's floor hit is a field at 40.3. Either the garden's beds run under
  the rooms or those meshes carry `arch`; the adapter takes them as architecture.
- **"The stair down" doors** in the upper floors of the ward houses (`paper-mill`, `granary-w`, `barracks`,
  `caravanserai`, `hostel`, `geomancers`, `servants`, `infirmary`: D1, 0.99-1 m): the door's ray meets the stairwell's
  far wall; the stair is not a room, so the tool cannot tell a blocked door from a stairwell.
- `white-palace/03-y44_5` U1-U4, U6-U9: 4-16 m² pockets round the drum's foot (x ±7..14, z 59..94) under the drum's
  tile, 21 m up: the gaps between the drum and the ranges.

## Next

The rerun is one command (`README.md`); compare `FINDINGS.md` by code after the drum branch lands. Tool limits and
the checks are in `tools/asbuilt/README.md`.
