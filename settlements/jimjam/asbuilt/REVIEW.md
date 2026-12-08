# Jimjam (the city's palace, temples, landmarks and sample houses), as built: review (2026-12-07)

`tools/asbuilt` (adapter `jimjam`, `--index-per-unit`) on `settlements/jimjam/dist/jimjam.html` (origin/main e28e98461): the
rooms targets/city/90-jj-interiors.js furnishes (`ROOM()` through `KratorInteriors.furnishRoom`), the storeys joined by the
stairs it registers in core/walk (`KWALK.strip`, tag `stair`). 12 units: nine landmarks (`lm.*`) and three sample houses
(`lot.*`). `FINDINGS.md` lists every finding; the sheets (47) are not committed. Nothing in the build was changed.

The run (rerun 2026-12-08 on `claude/asbuilt-checks-2` 80d7744ac's tools/asbuilt, which reads closed door leaves by mesh, to check this review against Dalab's leaf fault): page ready in 139 s, no page errors; 35 rooms, every one furnished (5 to 17 pieces); 303 findings (the first run's 277 and 26 of the tool's new "sparse" check: studies, bedrooms, the library, halls, below their kind's density). The doors and the reach are as the first run had them: what blocks each door below is one of the kit's wall boxes (`jj_box_brickYellow`, `jj_box_cream`, `jj_box_brickDeep`, `jj_box_marble`, `jj_box_brick`), never a leaf, so section 1 is the build's.

## 1. Doors that do not open, and the rooms behind them (7 rooms cut off)

- **The Court of the Sun** (`lm.court_sun`): the door between the civil and the criminal bench is not cut (a wall 0.5 m from
  the record's door line, both sides), and the civil bench's street door runs into mesh 0.17 m beyond its wall. Neither
  bench can be reached.
- **The School of the Eye** (`lm.school_eye`): the lecture hall's street door is not cut (0.3 m off the line) and the
  dormitory's runs into mesh 0.7 m out; the scriptorium is reached only through them, so all three rooms are cut off.
- **The poor house** (`lot.17513`): the hearth's street door is not cut (0.3 m off): the house cannot be entered.
- **The caravanserai's taproom** (`lm.caravanserai_cut`): its street door is not cut (0.31 m off); the taproom is still
  reached from its other rooms.

The 0.3 m offsets look like the record's door line standing on the wall's centre while the opening is cut in a wall drawn
0.3 m away (or not at all): check 90-jj-interiors' door placement against the landmark's drawn walls.

## 2. Floors drawn over the records: the pieces sunk (25 "floor", 67 "over a void")

Every storey of the palace (+0.45 to +0.81 m: the treasury and vestibule at 15.11 against 14.3, the darbar and council
20.45 against 20, the zenana and oracle 26.45 against 26), the Temple of the Sun (+0.5), both rich and middle houses (+0.5 to
+0.8) and the others: the drawn floor stands over the record's, so each piece placed at the record's floor is in the slab,
with no floor under it (67 pieces, all eight landmarks with rooms over the slab). The same slabs are the "shell inside"
findings (32: up to 4,582 m² of faces in the temple's undercroft). Set the rooms' `y` to the drawn floor (or the drawing
to the record).

## 3. Ceilings: under the records, or none (6 "shorter", 8 "no ceiling", 18 "taller")

- The Temple of the Sun's archive and undercroft (2.37 m under the record's top), its antechamber and sanctuary (3.5 and
  4.1 m), the Raja's Eye's rotunda and vault (2.85 m): the drawn ceiling is far below the record's; a tall piece goes
  through it.
- Nothing is drawn over the School of the Eye's three rooms, the caravanserai's bales and gallery beds, the Whitepass
  compound's barter hall and study (its floor at y -23.6: a sunk compound with no roof drawn) or the rich house's bedroom.
  Open to the sky, if meant; else the roof is missing.
- The chapterhouse's archives and cells are 5.2 m under their drawn ceiling, the palace's rooms 0.75 to 1.2 m: harmless.

## 4. Ways out onto enclosed space (4 "onto unclaimed")

The palace's vestibule street door (4.35 m up), the caravanserai's gallery beds (1.83 m) and the rich house's diwan and
bedroom (3.6 and 3.9 m) come out in enclosed space no room claims: the house's or landmark's own volume, which the plan
leaves out (a courtyard or a hall not recorded), or a drop.

## 5. Unclaimed volume (103 "enclosed")

The landmarks' halls and courts the interiors do not plan: expected where a landmark has more inside than its few rooms.
