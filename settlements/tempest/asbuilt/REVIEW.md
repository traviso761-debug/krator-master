# The House of the Tempest (the Order of the Violet Storm), as built: review (2026-12-07)

`tools/asbuilt` (adapter `tempest`, on `xanadu.base.js`) on `settlements/tempest/dist/tempest.html` (origin/main 9280ab8dd): the
interiors set `xanadu-tempest` (src/80v-tp-interiors.js), planned and furnished by Xanadu's interiors, its two wards as the units
(`tempest_outer`, `tempest_inner`). The walls are the meshes of the group `The House of the Tempest`. `FINDINGS.md` lists every
finding; `<ward>/NN-y<level>.png` are the sheets. Nothing in the build was changed.

The run: page ready in 9 s, no page errors; 2 wards, 172 rooms, 1,650 pieces (9.6 a room); 485,000 triangles indexed; 551
findings. The wards repeat a building north and south (`e.stable` and its twin); the tool numbers the twin (`e.stable~2`). Read
under one id, the twins gave 384 false "piece outside its room" in the first run.

## 1. The ranges' back doors open into a slot behind them (90 "into a wall"): real

In the outer ward's ranges (west 24, east 20, north 13, south 12) and the inner ward's buildings (the infirmary 6, the larder 5,
the kitchens 4, the refectory 4), one way out (`>out#1` to `>out#3`) leads through the room's back wall into a slot 0.7 to
1.2 m wide (58 of 90 at 0.73 m) between the range and a parallel wall of the house. Rays from the door point run clear along
the slot and meet a wall on both sides across it; checked on the page at the stable, the kitchen, the larder, the armouries, the
refectory, the south guard, the apothecary and the infirmary. A walker steps into a dead end. Either the planner's
second street door belongs on the courtyard side, or the slot is a service passage that needs a way out at its ends (and a
record).

## 2. The `utse` building (the outer ward's house with a war room, studies and a bedroom)

- **Two inner doors not cut**: the study to the war room (0.26 and 0.44 m off the door line) and the bedroom to the second study
  (0.49 m); the second study's door to the bedroom meets a wall 0.61 m beyond.
- **Seven pieces over nothing**: in the antechamber (the treaty strongbox's plinth), the hall (a fire) and the bedroom (a
  stool, art, a chest, a candelabra, the kang), nothing drawn within 0.7 m under them: an upper floor shorter than the room.
- **The guard's way out** comes out under a roof in space no room claims (1.3 m up): a porch, probably.

## 3. Minor

- **92 "shorter"**: the ranges' records run 0.8 to 1.1 m above the drawn ceilings (the bowyers' workshop and the smithy: the
  ceiling at 522.89, the record's top 523.7).
- **61 "shell inside"**: the ranges' roof frames and the house's own walls inside the records (989 m² in the bowyers' workshop:
  the range's roof, whose ceiling is under the record's top).
- **297 unclaimed**: the slots behind the ranges (section 1), the gate passage (276 m²) and the voids between ranges.
