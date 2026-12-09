# Torus (Voth's vassal city), as built: review (2026-12-07)

## Status after the fixes (2026-12-08, branch `claude/asbuilt-arcologies-f98e9e`)

Rerun of the same tool (338f400b1, adapter `torus`, `--no-png`, `--skip-units '_arcology$'`) on the page built with the fixes;
`FINDINGS.md` and `findings.json` here are that rerun.

| finding | before | after |
|---|---|---|
| reach: cut off | 701 | 108 |
| door: not opened | 363 | 22 |
| door: into a wall | 241 | 85 |
| piece over a void | 235 | 76 |
| height: floor / no floor | 114 / 30 | 65 / 0 |
| unfurnished: no record | 343 | 0 |

- **Sections 0 and 1, doors: fixed for most** (`kits/post-apoc/src/91g-door-cut.js`, as Drum). The 108 still cut off are mostly
  the buses (26), the wind sheds (20), the tank pods (19) and the shamans' domes (16).
- **Section 5, the Crown's lowest band and the Wheel's sector 3: fixed.** The Wheel's decks and the Crown's rings are drawn from
  the plan 0.08 m under it where 71c has no deck (`8bf-torus-arcology-3d.js`, `UNDER_RING`); no finding is left on a `wheel_*`
  or `crown_*` room (30 "no floor", 25 "floor" and 17 pieces before).
- **Section 5, the catwalks: still open.** 25 `barrel_catwalk` rooms (and 5 hoist landings, 4 tie galleries) read "drawn floor at
  112 (mesh in ?), the record's at 111 (+1 m)". The catwalk slab itself is now drawn 0.05 m over the plan (landings 0.07,
  was 0.18); the floor the tool finds is an unnamed mesh about 1 m over it, which nothing tags, so its builder is not known yet.
  The build checks the slabs against the plan (`KBUILDCHECK['slabs-drawn']['torus-arcology']`): 479 slabs checked, 0 off by
  more than 0.1 m, on the committed page. The as-built rerun above was taken before the landing, catwalk and tie-gallery
  offsets were trimmed to 0.05-0.07 m; the 1 m finding is the unnamed mesh, which the trim does not touch.
- **The named rooms (the owner's call): open**, untouched. Sections 3 and 4: open.

`tools/asbuilt` (adapter `torus`) on `settlements/torus/dist/torus.html?interiors=1` (origin/main dfee8f43c): the interiors sets
on the vernacular buildings; the arcology from its plan (`TORUS_STAGE4.arcology`, `src/34-torus-stage4-arcology.js`: a room
record per walkable slab, linked by shared edges and stairs, the plan's pieces on the slab under them, a unit per level
`arc_L1`..`arc_L5`, section 5); and the other stage-4 landmarks as units with no rooms (`TORUS_CUTAWAY_UNITS`).
`FINDINGS.md` lists every finding; `<unit>/NN-y<level>.png` are the sheets. Nothing in the build was changed.

The run: page ready in 36 s, no page errors; 432 units, 1,279 rooms (800 in 423 vernacular buildings, 479 arcology slabs),
4,906 pieces; 7.9 M triangles indexed; 8,821 findings; 20 minutes on the arc lane. The first run (9280ab8dd) skipped the
arcology: as one cutaway unit at 1 m and every 4.5 m it outran the harness's 25-minute stall watchdog. The vernacular's
counts below are the same in both runs.

## 0. Can a walker get in? (701 rooms cut off; 336 of 423 buildings sealed)

The reach check walks from every way out through the doors the probe found cut. **336 of the 423 vernacular buildings cannot
be entered at all**: every stilt cottage (46), silo (38), tank pod (27), tyre hut (23), wind and fuel shed (41) and shaman's
dome (17), and most farmhouses (38), bottle houses (34), box cottages (29) and bus homes (27). 701 rooms in all. (This run did not yet climb the interiors plan's stairs: an upper room of a building whose ground floor is
reached is counted cut off here too, so the 701 is high; the 336 sealed buildings, which turn on the ground doors, stand.) Section 1 is
the cause; the arcology's 479 slabs are all reached from the Foot Portals.

Torus is built from Drum's kit (the merged post-apocalyptic and south-west vernacular, `drum_pa_and_swa_merged`'s twin), and it
has Drum's faults at the same rate a building: read `settlements/drum/asbuilt/REVIEW.md` for the cause, checked there by ray.

## 1. One way out of most buildings is not cut (363 "not opened" + 241 "into a wall"): real

| type | buildings | not opened | into a wall |
|---|---|---|---|
| dw-stilt | 46 | 46 (the only door) | |
| dw-bus | 27 | 54 | |
| dw-box | 29 | 29 | 29 |
| dw-silo | 38 | | 38 (the only door) |
| dw-bottle | 34 | | 34 |
| dw-tire | 23 | | 23 (the only door) |
| farmhouse | 38 | 76 | 76 |
| mess | 12 | 24 | |
| gen-fuel, gen-wind | 41 | 41 (the only door) | |
| lg-stack, warehouse, cages | 20 | 55 | |
| dw-tank, shaman, lg-twinsilo, granary | 55 | 38 | 41 |

## 2. Upper storeys and floors

As at Drum: the twin silos' upper rooms stand 1.1 m over their drawn floor (68 pieces over nothing); the tank pods' floors
are missing under the record (116 pieces; possibly the pod's curved bottom culled from inside); the shamans' domes stand on the
terrain the run did not index (34 pieces: the tool's reading).

## 3. Smaller

- 10 cages' antechambers hold no piece.
- 121 "taller" and 78 "shorter": record heights 1 to 2 m off the drawn ceilings.
- 28 ways out "onto unclaimed": street doors under porches.
- 402 "shell inside": posts and roof frames.

## 4. The landmarks (no rooms)

The cider hall (38 unclaimed), the board hall (35), the emissary's house (33) and the ordinators' hall (21) have no room
records. They need interior plans before this tool can say more.

## 5. The arcology (the Forest Ring), from its plan

479 slabs on 5 levels: 49 on L1 (the Foot, y 44), 102 on L2, 97 on L3 (the Wheel, y 294.8-300), 151 on L4, 80 on L5 (the
Crown, y 600-664). The levels' planes are only the slabs' heights, with 2 m samples (`cell`, `onlyLevels`).

**Connected.** Every slab is reached from the seven open Foot Portals: the portal avenues meet the foot vaults, the four
hoists' switchback stairs climb from landing to landing up to the Crown, the catwalks meet the hoist landings, the sky-bridges
join the y-300 concourse to the Wheel, and the cellar stairs join the cider tube cellars to the Wheel's deck. (Whether every stair end lands on a slab was
not read out of the page in this run.) The plan's own level tags are loose (the hoists' tie galleries at y 111 and 240 are tagged level 3, the
switchback landings between y 44 and 111 level 1), which only moves slabs between sheets.

**Drawn against the plan: real.**
- **The Crown's lowest band is not drawn**: no floor within 5.6 m under 22 of `crown_ring_0`'s wedges (y 600) and 8 of
  `crown_ring_1`'s (y 632), and 14 + 11 of `crown_ring_1` and `_2` stand off their drawn floor. 15 of the Crown's planters, cold frames
  and shrine lanterns stand over nothing. The Crown, where the plan puts 600 people, is walked on air.
- **The barrel catwalks** (25) and four hoist tie galleries: the drawn floor 1 m over the plan (112 against 111). A walker on
  the plan's height is a metre under the deck.
- **The Wheel's sector 3**: its deck (`wheel_main_deck`, drawn by the Wheel's own mesh, not 8bf) is missing under the crate and
  the barrel the plan stands there.
- **144 overlaps**: the catwalks, hoist landings and tie galleries drawn over each other at the same height (8bf lifts them
  0.10-0.18 m apart to hide the z-fighting); one slab plan claims the space twice. Harmless to a walker.

**Furnished: thin, and not where the plan says.** 96 pieces on 479 slabs. The lived decks: a foot vault wedge (64-286 m,
about 9,000 m²) holds a barrel or pallet and a table or bunk on one wedge in three (15 of 21 empty); a Wheel sector (160 m
deep) holds a crate and a barrel; a cider cellar a keg (the Cider Hall's sector none); a waystation one bunk or tool rack (one
none); each Crown ring a planter on one wedge in four (17 of 22 empty in each). The plan names rooms it never lays as slabs:
the crates and barrels are for the `inner_tether_deck` and `outer_tether_deck` (the 44 tether-winch platforms the fragment's
header promises), and the tables and bunks for the `foot_arcade_flats`, but they stand on the Wheel's main deck and in the
foot vaults. The keys fit their rooms (kegs in the cider cellar, bunks and tool racks at the riggers' waystations, planters and
cold frames on the orchard terraces, a shrine lantern on the wild-ring shrine), but a town of thousands on these decks has a
hundred pieces: the arcology needs its rooms planned (the tether decks, the flats, the Wheel town's houses) before it can be
furnished.

**Volume.** About 730,000 m² of enclosed space across the planes claims no slab: the barrel's hollow under each deck (open
below, 99 m to the next floor), the space between the barrel's walls and the catwalks, and the Wheel's ring between its
decks. By design for an atrium; the sheets show it level by level.

Not checked: the gates (the Foot Portals, the sky-bridge gates, the breach bulkheads) stand in the middle of their slabs, so
the door check does not apply to them; the plan opens the seven portals and the four bridge gates and locks the ruined ones.
