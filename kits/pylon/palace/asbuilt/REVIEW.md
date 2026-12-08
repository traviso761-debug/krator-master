# Pylon's governor's palace (`pyl_governor_palace`), as built: review (2026-12-08, after the fixes)

`tools/asbuilt` (adapter `vassal-palace`, the tool as on `claude/asbuilt-checks-2`) on `kits/pylon/dist/pylon.html`, rebuilt on
`claude/iziz-palaces-asbuilt-83a1b1` (from origin/main 8d0f8b7eb): Pylon's palace as the page plans and furnishes it, on the
shared vassal palace blueprint (`settlements/iziz/VASSAL-KITS.md` section 3). The page also stands an Iziz Vernacular palace
beside it (the mixed street): its findings are the Vernacular's, word for word (`kits/iziz-vernacular/palace/asbuilt/REVIEW.md`).
`FINDINGS.md` lists every finding; `<unit>/NN-y<level>.svg` are the sheets.

The run: Pylon's palace 33 rooms (the two stairs now recorded as stair rooms); 129,774 triangles on the page; 46 findings,
31 of them Pylon's (37 before the fixes on the same tool): no reach finding, no unfurnished room, no planned door uncut.

## What was fixed (2026-12-08)

- **The gallery was shut in** (`gallery > dome-gallery` not cut), and **the loggia and the vestibule did not meet**: the block
  and the loggia were each one two-storey hollow body, and 69e's flush cannot cut two openings stacked on one face. With the
  rooms on they are four bodies, one per storey each (`74p`).
- **The governor's antechamber's and the robing room's ways out** led onto the stair: the set (`kits/interiors/sets/pylon.js`)
  sent any door to a stair room `'street'`. A door to the stair is now a door to that room, and the stairs (`pstair`,
  `pstair-up`) are stair rooms with a full `stairwell` fixture.
- **The bath held no piece**: the culture's families (iziz, post-apoc, scrap, generic) have no tub, toilet or basin. It is
  furnished as the vassal court's bath impluvium (`iz_vassal_court`) until the catalogue gives the Iziz a bath.

## Left for the owner

- **The stair landing's way out** (`landing > out#1`) comes out under the block's cornice, 0.5 m out at 11.2, read by the tool
  as enclosed space: by design (a door onto the roof walk).
- **The bath's furnishing** is the court's pool kind: say if the Iziz should have bath pieces of their own (a catalogue gap).

## Smaller (unchanged)

- 26 unclaimed pockets on Pylon's palace: the drum towers' cylinders (`pyCyl`), hollow and claimed by no room, the roofs and the
  towers' tops. If the towers' bases are rooms, the plan is missing them.
- "Shell inside" in the stair room (the plan's own stair).
- K1 on this page (`tools/asbuilt/doors_expected.json`, 39 uncut) is the post-apoc set's, not the palace's.
