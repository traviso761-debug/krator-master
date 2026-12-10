# The highlander frontier page, as built: review (2026-12-10)

`tools/asbuilt` (adapter `highlands-frontier`: the Xanadu base with `classify: 'generic'`) on
`kits/highlands/dist/highlands-frontier.html`: the homesteads and civic buildings the frontier page draws (`HLFR_MOD`,
PLAN-FRONTIER.md HF2-HF3) and the rooms `targets/frontier/94f-hlfr-furnish.js` furnishes (`KratorInteriors.sets.instantiate`,
`furnishRoom`). A tower's storeys are joined by its ladder: 94f lists each pair in `window.__ASB_STAIRS` (only the as-built
init script defines it), and the ladders are drawn as their own kit item, `hlf_box_ladder`, marked `probeSkip` (a fixture,
not a wall). `FINDINGS.md` lists every finding; the sheets are not committed.

The run (SwiftShader, 61 s): 155 rooms in 57 units, every room reached from 70 entrances. Gated counts (budget in
`tools/asbuilt/budgets.json`): every door kind 0, height:floor 0, piece:over a void 0, reach 0, sparse 0, unfurnished 1.

## What stays, and why

- **Unfurnished (1).** A 6.5 m² byre-stable in a middle dvor: the catalog has no stable piece that fits it. Kept as the
  budget; a stall piece in the catalog would clear it.
- **Unclaimed volume (52, not gated).** The annexes and yard dress drawn as solid masses with a roof over them: reed
  sheds (17), turf banks and turf-roofed sheds (11), wood stores and log piles (16), salvage sheds (7), one shingle eave.
  They are outbuildings with no rooms planned; when an annex gets rooms (a banya, a byre) it gets a record too.
- **Doors whose way out lies under an eave (11, not gated).** The burdei's street door sits under its turf hip, which
  comes down to 0.7 m over the step between the turf banks: a dugout's sunk entry, as meant. The rest come out under a
  lean-to's or wing's roof beside the door.
- **Architecture in a room (3).** A dvor wing's shingle eave dips 0.67 m² into the room at 2 m, and two poplar posts
  stand inside a byre and a waystation room (an annex placed against the wall). Small; left for the next pass.

Fixed on the way (the first two runs): ceilings under pitched roofs, hip ends risen from the wall tops, felt doors rolled
up, bars stood beside the door, a clear apron before every outer door, the burdei's ceiling at its wall top, the veranda
deck at the floor's height and clipped to the stretch no wing stands before, the towers' ladders linked and kept out of
the walls, the annexes' black door boxes replaced by plank doors.
