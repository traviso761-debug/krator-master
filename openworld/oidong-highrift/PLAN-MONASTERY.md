# Longsong in the Godot-native valley: the monastery, its people, its props and its vault

The owner, 2026-12-01: "let's render the monastery itself, give it some polish and implement the nice props gemini made. we can
also do some fun stuff like stick real extraplanar entities in with the procrastinator now. we should first render the
monastery itself, making sure its layout is coherent and fully navigable and readable as a monastery, while simultaneously
planning for it to accommodate the sim layer, embodied implementation".

This is that plan. Step M1 is built; M2 to M6 are the order of the rest.

## What already exists (nothing below is re-designed)

- **The monastery** is `settlements/longsong` (its page; `BLUEPRINT.md`, `PLAN.md`, `ROOMS.md`): a walled lower ward 400 m
  square, a granite rock 40 m high, the White Palace on it (5 storeys round its court), the Red Palace over that (9), the
  Debate Court, the Assembly drum, the roof's Hall of Hours, and the Vault under the rock: the Deep Stair down to the
  Warden's gate, the open and closed vaults, the Long Stair to the Procrastinator's hall 62 m down.
- **Its Godot case** is `godot/data/world-oidong-highrift/places/sq80bzd7ep-monastery` (`openworld/oidong-highrift/tools/
  godot_case.py`): 213 MB of glb, 113,000 placed pieces, 700 rooms with their shells, doors and furniture, and
  `interiors.json` (every room's box and doors, the rooms' light, 25 named views). The streamed world (`walk.tscn`) seats it
  on the web region's land.
- **Its people's world** is `src/40d-ls-sim.js` (LSS: a walk graph of 8,416 nodes and 15,926 links, rooms as nodes joined by
  their doors and stairs; the places from `LS.PLACES`; 20 roles and their schedules; 1,494 people) on `core/simulation`,
  tested headless by `tests/test-sim.js`. **Its people's faces and clothes** are `people-kchar.json` (one record a person) and
  the `historians` people of `godot/data/characters/peoples.json` (26 tiers: novice, monk, elder, keeper, warden, cham...).

## M1 (built, 2026-12-01): the monastery in the valley, navigable

- **The site** (`tools/bake_valley.py`, station `longsong`, `monastery`): the case's own terrain laid into the valley's
  ground, turned as the case is seated, its north edge at the meadow's height (lift 14 m) and its south edge 20 m over it, a
  260 m apron; the valley's ground kept 1.5 m under the case's inside its box. `ground.json` `monastery` carries the seat.
- **The house** (`godot/oidong/ov_monastery.gd`, called by `godot/oidong.gd` `_setup_monastery`): the case built and seated;
  its terrain opened over the Deep Stair and the White Palace's base; its ground repainted (meadow, granite by slope, paving
  only where the plan paves: the page painted the whole square a swept court's pale); **every door open** (the case draws
  each door closed, a wooden leaf the collision made a wall: 819 doors, the leaf's triangles in each opening taken out);
  the valley's ground collision let down inside the box (its 32 m and 160 m heightmaps stood up through the ward's
  terraces); the rooms' own light (`krator/kinteriors_light.gd`) on their indoor layer, out of the sun; the case's trimesh
  collision (`KratorWorldStream.collide_case`). The walker is a person's width (0.30 m radius) in the valley.
- **Navigability, as the test walks it** (`godot/tests/oidong_test.gd` `_check_monastery`): a real `CharacterBody3D` with
  `move_and_slide` and the scene's own step-up, following the monastery's own walk graph (exported by
  `settlements/longsong/tools/export-godot-sim.js` to `godot/data/oidong-valley/longsong/monastery-sim.json`) square
  through each door (a door node is walked as two points 0.8 m either side of its opening, from `interiors.json`), from the
  ward's Great Gate: up the avenue and the Great Stair into the hall of pillars, to the highest room, to a room of the
  ward, down the Deep Stair into the vault, and to a sample of one room in twelve on every storey.
- **The audit** that found what the walk needed (a capsule swept along every link of the graph): before M1's fixes 2,973
  links blocked; the ground's collision (554) and the closed doors (about 950) were real; most of the rest are the graph's
  own straight links grazing jambs and furniture, which a sliding walker passes and a steered one does not meet.

### What the walk graph is, and is not

The page's graph is a SIM topology: its people are drawn along its straight links and never collide. Its door links run
diagonally from a doorway to a point 0.4 m off a corridor's wall; its ward is a 4 m grid whose diagonals pass through fences,
corners and tree trunks (the case's trees are solid). An embodied walker cannot follow it as lines. M3 says how it is used.

## M2: polish (the look of the house in the valley)

- Shots from every storey at morning, noon and lamp-light; the rooms' light judged against the walk scene's (here the rooms
  have no pool of live lamps round the eye: `walk.gd`'s `KratorLampPool` pool; port it: the halls read dim at noon).
- The case's grass: the valley's sward is kept out of the whole box (the case brings its own trees, not its turf); the
  grounds' meadow parts want the sward back, off the paving and the buildings' footprints (`interiors.json` boxes).
- The case's water (the leat, the Mirror, the rice pools, the reservoir) is the case's; check it sits on the lifted site.
- The approach: the valley's road from the hamlets to the Great Gate (`hamlets.json` lanes), the chortens on it.

## M3: the sim layer and its embodiment (the design; the code is M3's)

Follow Esper's (`godot/esper/es_sim_layer.gd`, after Skywatch's): a plain-data sim, embodied by `KratorSimCrowd` with
`external_sim_driven = true` and `step_external_pool`.

- **The world**: `monastery-sim.json` is the declaration, made by the page's own code, never re-decided in Godot: the graph,
  the rooms, the places, the roles, the schedules, and the beds. A GDScript port of `40d`'s schedule stepping (who goes where at
  which bell) runs on it; `core/simulation`'s rules are the vocabulary (`SCHEMA.md`). The headless twin check: the same day
  stepped in node (`tests/test-sim.js`) and in Godot gives the same occupancy by room at every bell.
- **Two levels of route.** Room to room on the graph (Dijkstra over `nodes`/`edges`, its door nodes walked as portals, as the
  test does). Inside a room, and on the ward's open ground, a **navmesh** baked from the case's own collision (Godot's
  `NavigationServer3D`, the agent 0.30 m, step 0.42 m, slope 45 degrees), in tiles, once, saved beside the case (it does not
  exist yet: the first job of M3, and its test is that every room's floor and the graph's every node lie on one connected
  mesh). The navmesh gives the steering and the avoidance (the trees, the furniture, each other); the graph gives the plan.
- **The beds**: the bake lays 651 beds (294 common beds, 283 sickbeds, 59 bunks, 14 court beds); the page counts 1,494 people.
  The rule (`painting-to-3d-world` 5ad: no one sleeps off a bed) holds only if the residents fit: 600 monks, 160 novices, 40
  elders, 12 keepers, 8 masters, 100 wardens, 120 servants, 50 scholars, 80 artisans (1,170) need beds; the pilgrims,
  festgoers, traders and the caravan (244) lodge in the hostel and the camp. **Owed: about 520 more beds**, from the page
  (the dormitories' furnishing in `src/87-ls-interiors.js`: the cells and dormitories are furnished at one bed a room where
  the plan sleeps several), not invented in Godot. Until then the sim sleeps the rest in their rooms on mats and says so.
- **Embodiment by level of detail.** Only people within ~120 m of the eye, and on the eye's storey or the one over or under
  it, are bodies (`KratorSimCrowd` specs `{people: "historians", tier, body, seed}`, their tier from the role: monk, novice,
  elder, keeper, warden, servant...; their face and clothes from `people-kchar.json` by id); the rest are the sim's alone.
  A clock jump re-spawns (`flush_spawns`). Every body is a real character (no box NPCs), walks the navmesh, and opens no door
  (the doors stand open, M1).
- **The checks** (5ad): no box NPC drawn, no sleeper off a bed, no body inside a wall (a capsule test at each body), every
  room the schedule sends people to reachable on the navmesh, the room occupancy equal to the sim's.

## M4: the props (Gemini's, 2026-11 waves)

- **The hero stations** (`krator/hero_station_rig.gd`; `WORLD_STATION_PLACEMENTS["longsong"]` gives their places in the
  case's own frame): the Hall of Hours' clocks (`godot/data/oidong/longsong_hall_of_hours_clocks.glb`), the woodblock press
  (`longsong_woodblock_press.glb`), the great prayer wheel. Placed through the monastery's frame (`ov_monastery.gd`
  `to_world`), their pivots animated by the scene's clock, each one's colliders checked against the walk.
- **The trailside set pieces** (`krator/trailside_setpieces.gd`, `xanadu_oidong_trailside_kit.glb`): the Quiet Vault stele at
  the Warden's gate, the granite triad and mani wall on the approach.
- **The hand props** (`hist_*`: the cham dagger and drum, the woodblock, the ink brayer, the sutra bundle, the hourglass, the
  courtyard broom...; `xan_hand_mani_wheel`, `oidong_butter_tea_bowl`): carried by the bodies of M3 by their tier's holds
  (`peoples.json`), and laid as still props where the schedule's work is done (the printing house, the cham court).
- The catalog's Longsong furniture is already in the case (baked); nothing to add there.

## M5: the Procrastinator and its sealed things

The vault's register (`LS.SEALED`, `src/40-ls-plan.js`; drawn by the page in `src/66-ls-vault.js`) has eight seals round the
hall's wall, held by the wheel's field at a ten-thousandth of our time. **Real extraplanar entities** from `kits/extraplanar`
(in Godot, `godot/data/vehicles/extraplanar.glb`, static prototypes through `krator/vehicles_loader.gd`) take the seals whose
register fits them; held still is what a ten-thousandth of our time looks like, so their static poses are right:

| Seal | The register | Drawn as |
|---|---|---|
| LS-001 | The Hungry Hour: a tall shape of many arms, caught mid-lunge, a hand an arm's length from the lattice (HELD) | `xp_stilter` (11.5 m, its whips: the "many arms"), leaning to the lattice |
| LS-002 | The Bell That Rings Backward (SLOWED) | a bronze bell, its clapper a hair off the lip (native) |
| LS-003 | The Unfinished Fire (SLOWED) | a flame frozen mid-lick (native, emissive, no flicker) |
| LS-004 | The Moth of Many Eyes (HELD) | the kit's drifting void with eyes (a phenomenon record), wings of dust |
| LS-005 | The Falling Drop (STILL) | a drop of water in the air over a basin |
| LS-006 | The Second Sun (HELD) | `xp_sunhead` (9.6 m: the hall is 34 m high, 26 m in radius) |
| LS-007 | The Smiling Door (HELD) | the kit's door standing alone (a portal record, state shut) |
| LS-008 | (left blank) (UNWRITTEN) | an empty seal: the lattice and nothing behind it |

The Procrastinator itself (wheel 7.2 m in radius, 19 m high, one turn in three minutes) is drawn by the page and is in the
case; in Godot it turns (its drum's surface as a pivot, `P.PROCRASTINATOR.turn`), its keepers at their bell (M3). The seals'
lattices are colliders: no walker enters a seal. If the owner wants them moving (a hair a year, as SLOWED says), the kit's
hunters are rigged in the page's kit only: rigging them in Godot is a paid Meshy job (ask first).

## M6: the record

`openworld/oidong-highrift/KNOWN_ISSUES.md` carries what is not done. The test (`oidong_test.gd`) grows with each step.
