# The Thunderdome: a working arena (Godot)

Job D of the asset-pack study (`HANDOFF-PACK-LESSONS-2026-12-16.md`, ideas 35-37): one arena that works as a place.
The owner chose the post-apoc kit's Thunderdome (`kits/post-apoc/src/56-arena.js`, building `arena`). It is a scene of its
own; putting it in a town is the owner's choice.

| File | What |
|---|---|
| `arena/arena_plan.gd` | `KArenaPlan`: plain data and pure functions. The kit's geometry (pit, cage, gates), the re-raked rows and the box (each from sight lines), every place and its sight line, the stairs, the walk graph, the eight cards, the stage sets and their spots, the crews, the timetable and the crowd's schedule |
| `thunderdome_arena.gd` / `.tscn` | the scene: the building from the post-apoc pack with its old stands cut out, the new stands, stairs, box and banners, the gate rigs, the stage pieces on their sledges and their hands, the bouts on the combat engine, the attendants who drag the fallen off, the crowd on the shared pool |
| `krator/sim/town/ktown_walk.gd` | the shared walk graph (RECONCILE step 5, the recon-walk session's file, taken as it stood: on a merge take theirs) |
| `tests/arena/thunderdome_timetable_test.gd` | headless: the timetable, the stage swaps, the crowd's walk and the sight lines; `'--' --scene` also runs the scene's director for a session |
| `tests/arena/arena_cards_test.gd` | headless: the two cards with the shell beetle fought out on the combat engine, 24 bouts of each with the scene's own marks and skills: neither side walks over the other. Needs the git-ignored `data/characters/pieces/mpfb_male` |

## Run

```
godot --path godot res://thunderdome_arena.tscn                         # keys 1-5: high, seat, floor, box, gate
godot --path godot res://thunderdome_arena.tscn -- --cam=seat --shots=shots/td --at=30,70,95
godot --path godot res://thunderdome_arena.tscn -- --cam=floor --perf=10 --perf-at=75
godot --headless --path godot --script res://tests/arena/thunderdome_timetable_test.gd
godot --headless --path godot --script res://tests/arena/arena_cards_test.gd
```

Every run takes a lane (`python tools/harness.py lock --lane auto ...`; shots and perf on `--lane rtx`).
The scene needs these git-ignored or LFS inputs in place: `data/kits/post-apoc.glb(.json)`, `data/props/{outlaws,world,ruins,trade}`,
`data/stations/voth_arcologies`, `data/vehicles` (the beasts' rigs), `data/characters` and the library sets the scene's own
pieces use (`metal.iron`, `metal.steel.brushed`, `wood.reclaimed`, `earth.floor.packed`, `cloth.velvet`, `cloth.canvas`).

## The show

One session: the house fills (75 s) while the first card's set is hauled in; then three bouts, each enter (14 s: the
fighters come from behind the screen through the E and W gates, the portcullis rigs work), fight (on `kparty_combat.gd`,
until one side is down, 75 s at most), after (10 s: the crowd on its feet, the winners salute and walk out), change (140 s:
the fallen dragged off by attendants and the set struck, then the next card's hauled in); after the third bout the house
empties (80 s) while the floor is struck, a short interval, and the next session. `--pace=k` scales every time.

The cards are Voth's (`settlements/voth/src/78j-life-arena.js`): one even duel, seven mismatches, weighted. A bout the engine
cannot run (a missing rig) falls by Voth's roll, weighted by side strength to the 1.6.

The sets: a duel clears the floor; a beast hunt brings rocks, a felled tree and bones; a fight of many brings barricades; a
condemned man's bout brings stakes, a skull totem and braziers. Every piece stands between 7 and 10 m from the centre,
outside the 6 m fighting circle, clear of the gates' lanes, laid along the ring longest first into the free arcs, and is
hauled long side first through its gate on a sledge by its two hands (1.2 m/s), who walk back out after a set and walk in
empty before a strike.

## Nobody appears or vanishes

Everyone who moves walks on the walk graph (`ktown_walk.gd`): the plaza's off-stage points, the E and W corridors (the crowd
along their north side past the portcullis, the fighters and hands down the middle through it), the S tunnel, the ring
corridor, the podium flights and aisles a node a tread ("stair"), every row's walking line, the cross-aisles, the outer lane
behind the stands and the box's stair. The off-stage points are on the plaza behind solid screen beside the gate openings
(E and W) and to the sides of the tunnel's plaza (S), where no seat watching the pit can see a standing head (tested); people
start and end every walk there. The box's guests walk in by the W gate and up the box's own stair like everyone else. The
fallen are dragged off by pairs of attendants; survivors walk off.

## The seats

The kit's own stands put their whole first tier under the cage's opaque bottom ring (decks 0.9-2.2 m behind 3.15 m): on
the kit as built, 180 of 288 sampled places see the floor by the build-quality session's check (`tools/check_sightlines.py`,
job A). The scene cuts them out of the kit's mesh (`_strip_stands`: every triangle between r 12.3 and 24.2 above the ground,
except the tunnel's, the E and W corridors' and the gate lamps; 16,713 triangles) and draws the plan's rows in their place,
in the kit's manner (plank treads, risers of painted sheet in the kit's five colours, plank benches, an iron frame).

Each row is as high as its sight lines need (`make_rows`), as a stadium's are: a seated eye sees a fighter's knees at the
near edge of the 6 m fighting circle over the cage's bottom ring (3.2 m at r 10.83), the eyes of the row in front by a
C-value of 0.09 m, and the floor's middle clear of the cage's hoop (an iron band at 5.7-5.86 m round its ribs) for a short
eye and a tall one. That gives a podium (Rome's, about 4 m, its face the first row's riser) with a flight up it in the ring
corridor for each quadrant, five rows (decks 4.0-6.37 m), a cross-aisle where the hoop's line falls, and four rows above it
(8.2-10.2 m, under the screen's 10.5 m top). The upper tier is steep, 37 degrees (a theatre's upper cavea; a modern stand's
limit is 34): its aisles have handrails. By the build-quality check every sampled seat now sees (324 of 324 on the fighting
circle, 318 of 324 on the whole floor), and every box chair.

**The box** stands on the north axis midway between the gates (Rome's pulvinar), nearer the floor than any seat in the
stands: one row of six upholstered chairs at its front, behind a low padded parapet (0.6 m) with a purple velvet drape over
it, the deck as high as needs be (`box_deck`, 4.2 m) for every chair, the end ones too, to see the sand itself at every
sample of the fighting circle over the cage's ring and over its own parapet (tested); a purple canopy and back cloth; its
own stair down behind it to the outer lane. Purple (`BOX_COLOUR`) is used nowhere else in the arena.

## The cage and the sand

The pack brings the cage's chain-link (the kit's `TEX.chain`, alpha diamonds drawn on a canvas in the page) without its
texture, so it drew as solid sheet and hid the stands. The scene finds the chain family's surfaces by the pack's own
surface families (`city.protos`, `fam == "chain"`) and draws them with `arena/chainlink.gdshader`: the diamonds cut out in
world metres, double-sided, the wires antialiased near and at their true density far off (an ordered screen dither), so
the cage is see-through from the floor, the seats and the box, and a fine screen from far off. The kit's pit discs come
out of the pack a dark green ground; they are cut with the stands and the scene lays the kit's sand (0xd8c088) in their
place, flush with the floor.

## Not mended: the pit does not hold its fighters

Nothing in a bout stops a fighter at the pit wall (10.9 m from the middle). Fought out headless at 60 steps a second, ten bouts of each card
(2026-12-24), someone still up went past it in 29 of 80, most of them one who broke and ran, to about 18 m. It was so before the fight's
clock was put right that day (26 of 80).

**Bouts that never finish.** A man strikes the shell beetle from 1.5 m or nearer; it strikes him from 1.6 m or farther. So it gives ground
and he follows, both at a walk. At 36 steps a second and more one of them soon gets a blow in. At 30 and fewer they can go on so, never
striking, until the 75 s are up and they are 110 m away: 35 of 40 bouts of one blade against the beetle were still open then at 30 steps a
second, 18 of 40 at 20. The scene takes at most 0.05 s a frame, so frames of 77 to 80 ms (a full house on its feet, below) make 20 steps to
the fight's second. What wants changing is how a fighter steps back (`krator/combat/kcombat_ai.gd`, `TOO_CLOSE`), which every fight in the
game shares.

## Frame cost

With the house full (246: 240 spectators, the box's six) and on its feet after a bout, from the floor camera on the
RTX 5060: 77-80 ms a frame at p50, 560 draw calls, 2.4 M primitives. Nearly all of it is the crowd's own step
(`KratorSimCrowd.step_external_pool`, 50 ms a frame) for 246 figures cheering; the arena's binding of them costs 2 ms and
the plan and the fight 18 ms. Far meshes are built for every figure (12 m) and shared poses from 16 m; sharing from
10.5 m measured slower. The crowd module's cost for a full house is its owners' to cut (a follow-up), or the pool can be
made smaller (`pool_max`).
