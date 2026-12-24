# The Thunderdome: a working arena (Godot)

Job D of the asset-pack study (`HANDOFF-PACK-LESSONS-2026-12-16.md`, ideas 35-37): one arena that works as a place.
The owner chose the post-apoc kit's Thunderdome (`kits/post-apoc/src/56-arena.js`, building `arena`). It is a scene of its
own; putting it in a town is the owner's choice.

| File | What |
|---|---|
| `arena/arena_plan.gd` | `KArenaPlan`: plain data and pure functions. The kit's geometry (pit, cage, gates), the re-raked rows and the box (each from sight lines), every place and its sight line, the stairs, the walk graph, the eight cards, the stage sets and their spots, the crews, the timetable and the crowd's schedule |
| `thunderdome_arena.gd` / `.tscn` | the scene: the building from the post-apoc pack with its old stands cut out, the new stands, stairs, box and banners, the gate rigs, the stage pieces on their sledges and their hands, the bouts on the combat engine, the attendants who drag the fallen off, the crowd on the shared pool |
| `arena/arena_gate.gd` | a gate of the arena: the Cauldron's portcullis rig, built wide and high enough for every set piece, and its bars |
| `arena/arena_pit_gate.gd` | the gate in the pit's wall before it: the kit's cut out of the building's mesh, and one as high as the portcullis built in its place |
| `arena/arena_ways.gd` | the crowd's ways in where the kit's walls stood in them: the doorways through the corridors' walls, the S tunnel and the S gate |
| `arena/arena_kit_work.gd` | what the last two share: triangles taken out of the building's mesh, moved or cut, and new boxes drawn in the kit's manner |
| `arena/arena_host.gd` | the toolbar: the shared one with its fly camera, and the arena's rows on it: who fights next, and whom to fight as |
| `arena/arena_hand.gd` | a fighter in hand: the camera over its shoulder, its walk, its blows and its guard |
| `krator/sim/town/ktown_walk.gd` | the shared walk graph (RECONCILE step 5, the recon-walk session's file, taken as it stood: on a merge take theirs) |
| `tests/arena/thunderdome_timetable_test.gd` | headless: the timetable, the stage swaps, the crowd's walk and the sight lines; `'--' --scene` also runs the scene's director for a session |
| `tests/arena/arena_host_test.gd` | headless: a card called at any point of the show; `'--' --scene` plays the scene by its keys and its mouse |

## Run

```
godot --path godot res://thunderdome_arena.tscn                         # with the toolbar, as from the gallery
godot --path godot res://thunderdome_arena.tscn -- --cam=seat --shots=shots/td --at=30,70,95
godot --path godot res://thunderdome_arena.tscn -- --cam=floor --perf=10 --perf-at=75
godot --headless --path godot --script res://tests/arena/thunderdome_timetable_test.gd
godot --headless --path godot --script res://tests/arena/arena_host_test.gd
godot --headless --fixed-fps 30 --path godot --script res://tests/arena/arena_host_test.gd -- --scene --part=pick
```

Every run takes a lane (`python tools/harness.py lock --lane auto ...`; shots and perf on `--lane rtx`).
The scene needs these git-ignored or LFS inputs in place: `data/kits/post-apoc.glb(.json)`, `data/props/{outlaws,world,ruins,trade}`,
`data/stations/voth_arcologies`, `data/vehicles` (the beasts' rigs), `data/characters` and the library sets the scene's own
pieces use (`metal.iron`, `metal.steel.brushed`, `wood.reclaimed`, `earth.floor.packed`, `cloth.velvet`, `cloth.canvas`).

## The toolbar

Opened from the gallery, or by its scene, the arena has the shared toolbar (`krator/host_ui.gd`) over the shared fly camera
(`krator/fly_camera.gd`). `mount_host` puts it there. The runs with `--shots` or `--perf`, and the timetable's test, have none.

- **The camera.** WASD, Q and E fly it, a drag turns it, the middle button carries it round what it looks at, the wheel takes it
  nearer. Keys 1 to 4 are its speeds. The five views (over the arena, a seat, the pit floor, the box, the W gate) are in the
  toolbar's list, and `,` and `.` step through them; the map (M) takes it anywhere.
- **The show.** Space stops it and lets it go on. K hides the spectators. The hour is the sky's only.
- **Who fights next.** "Next" has the lot, the eight cards and a match of one's own: up to three at each gate, the third a man (a
  third beast would walk in inside the second). To choose anybody in the gates' rows makes it one's own. It is for the next bout
  only, and nothing starts sooner or later for it (`KArenaPlan.call_card`, tested at 46 points of the show). It has its own set,
  unless another is already on its way in: then they meet in that one.
- **Bring them on** (N) runs the show at twelve times its pace, or what the machine can do, until the next bout's fighters come in.
  Nothing is skipped: the set is hauled and the crowd walks as ever, the crowd in longer strides.
- **Fight as** (J, or one of the buttons) takes a fighter in hand; between two bouts it books one of the next.

## A fighter in hand

Man or beast, over its shoulder. It comes in by its gate like the others with the camera behind it, and is the player's from the
gong until it falls or the winners walk out. Then, or at J, Escape or the x of its window, it is its own again, and the camera is
free where it stands. Shift+J goes on to the next who stands.

| Key | What |
|---|---|
| WASD, Shift | walk, as the camera looks; run |
| the mouse, its wheel | look round; the camera nearer or further |
| left, right button | a light blow, a heavy one: where the cross is, if it is on somebody in reach, or else at whoever is nearest before it |
| Q, C, F | parry; dodge; the guard up, and down |
| Tab | the pointer free for the toolbar, and back |

A blow on its way to it is a red ring closing on the cross. The engine lets a blow be parried in its last 0.08 to 0.22 s only, by
the fighter's skill: there the ring is gold, and Q works, and opens the other to a riposte. Pressed too soon it costs breath and
does not work again for a fifth of a second.

The bout stays the engine's (`krator/party/kparty_combat.gd`). It is given the orders a party's member walked by hand gets, and the
fighter has the skill, the breath and the wounds it had. Two things are different while it is in hand. It does not lose its nerve
and run, which is the player's to do. And as the engine knows nothing of the pit, `arena_hand.gd` keeps it off the pit's wall, off
the set and off the others. (The others are not held in the pit yet: see "Not right yet", below.)

The camera stays over the sand, out of the pieces of the set, and in the gate under the raised bars; who gets between it and the
fighter is not drawn as long as he is there.

**Tested** (`arena_host_test.gd`; its head says what each of its six parts plays, by the same keys and mouse the player has).

**Put right on the way.** A bout was ticked twice in every frame, by the scene and by its own director: blows landed in half their
time, and it went on in a pause. It is ticked once now. And a fighter who was only worn out counted as fallen: he was left standing
in the pit after his win, or dragged off.

## The show

One session: the house fills (75 s) while the first card's set is hauled in; then three bouts, each enter (14 s: the
fighters come from behind the screen through the E and W gates, whose bars rise for them), fight (on `kparty_combat.gd`,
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

**Nobody walks through a wall either.** The kit gives its stands no way in but over the sand: from the E and W corridors and from
the S tunnel to the ring corridor round the pit there is a wall, or the pit's own wall, in the way. So the ways are made, at load,
in the building's mesh (`arena_ways.gd`; the kit and its page are as they were):

- **E and W.** A doorway in the corridor's N wall, a step inside the portcullis (`DOORWAY`): 1.16 m wide, 2.3 m high, with a
  frame of the kit's timber. The crowd comes past the pier along the north side, through it, and is in the ring corridor at
  the foot of its flight. (The box's guests go round by the outer lane.)
- **S.** The tunnel's containers ran up to the pit's wall and shut the ring corridor off on both sides. The tunnel stands
  0.9 m further out now (`TUNNEL_OUT`), and people turn left and right between its end and the wall. The S gate in the pit's
  wall, which would let them onto the sand, is shut: the kit's leaf is hung square across it, and its mirror image beside it.
- **In the stands.** What was left of the kit's old stands and stood in a way is cleared. The box's back cloth is in two
  halves, open where its stair comes up. The first row walks midway between the podium's rail and its bench.

**Tested.** On the plan: every way in, from off stage to the seat, keeps clear of the building's walls, posts and tyres (0.27 m
to spare at the least, at the posts of the S gate). With `'--' --scene`: a body, trunk and legs, is taken down every
different way in, and meets nothing that the scene draws.

## The gates and their bars

The portcullis in the E and W gates is the Cauldron's rig (`drum_cauldron_arena_portcullis_rig`), made big enough here for the
set pieces (the owner's choice). The rig itself is 1.56 m clear between its piers and stays so in The Drum: `arena_gate.gd` cuts
the arena's two gates at load out of the rig's own parts (`PARTS`), the same stone, steel and iron at the same scale, longer
where the gate is wider or higher. The sizes are the plan's (`KArenaPlan`, from `GATEWAY` to `BARS_TOP`).

**What fits.** The gate is clear for 3.16 m between its piers, 3.06 m between the two stops on them, and 3.40 m under its lintel.
Everyone and everything that goes through it does so with room on every side (tested):

| | wide, high (m) | room a side, and over it (m) |
|---|---|---|
| a man; the tiger; the pit lizard; the shell beetle | 0.60, 2.00; 0.95, 1.84; 0.95, 1.39; 1.52, 1.48 | 0.77 or more, 1.40 or more |
| the boulder on its sledge, the widest and the highest of the fourteen pieces | 3.00, 3.31 | 0.03, 0.09 |
| the others | from 1.04 (the brazier) to 2.90 (the rockfall); up to 3.11 (the skull totem) | 0.08 or more, 0.29 or more |

A piece with its sledge is up to 5.7 m long. It is hauled straight on through the gate to 7.2 m from the pit's middle
(`TURN_R`) and comes round by degrees on its way from there to its spot: turned any sooner it swings its tail into the piers.
The pieces of a set follow one another at each gate as close as their lengths let them, 4 m apart (`piece_starts`, `FOLLOW_M`).
In, the one for the farthest spot goes first, and out the nearest, so none is hauled through another. The longest haul is over in
66 s of the 70 that half a change gives it.

**The bars** are in two leaves, one behind the other, that run in guides on the piers. Down, they close the gate from the floor
to the lintel. The lower one goes up on two cables, which run over sheaves to the windlass, whose wheel turns with them; 1.5 m
up it lifts the upper one off its stops and takes it along. Up, their points are level with the lintel's underside and both
leaves stand in a frame on top of it, in the open air over the corridor. The frame's top is at 5.45 m, under every seat's line to
the fighting circle (tested). One leaf as high as the gate would stand 6.8 m high there, in the way of the seats.

**When they move** (`KArenaPlan.step_bars`). They rise for whoever is on the road through the gate: fighters and beasts
coming in, survivors walking out, the hands with the set, the attendants with the fallen. They start up 3.2 s before the
first of them is between the piers, and are up in 2.3 s. They stay up if the next is no more than 6 s off, and over anyone
who falls there until the body has been dragged clear; then they come down in 1.7 s. While a bout is fought they are down,
and stop whoever runs at them (`barred`). These are the show's seconds: `--pace` scales them.

**The crowd** goes by on the north side, through the 0.69 m between the pier and the corridor's wall. The gong and the windlass
are both on the south pier, out of its way.

**The pit's own gates**, 2 m further in, are as high (the owner's choice). The kit's are 2.40 m under the lintel, and five of the
pieces are higher than that: the boulder, the stakes, the totem, the waterskin pole and, by a centimetre, the rock with the horns.
Behind each hung a chain-link leaf, half open, in the way of the beetle and of every sledge but the brazier's. So at load
`arena_pit_gate.gd` cuts the kit's posts, lintel and leaf, and the foot of the cage over them, out of the building's mesh, and
builds a gate of the same iron there: 3.58 m clear between its posts and 3.40 m under its lintel. Only this scene's building is
changed. The kit and its page are as they were. The S gate, which is the tunnel's, is as high as the kit has it, and is shut.

- The lintel stands over the cage's ring, where the seats look down through the mesh, so it goes up in steps (`PIT_STEPS`): on the
  pit's side a thin lip, with the cut mesh and its middle rib standing on it, and behind that, on the outer half of the posts, a
  girder, 3.68 m high at its top. No seat's line to the fighting circle passes through it (tested). As high as that on the pit's
  side too, it would be in the way of 56 of them.
- The cage's ring and the timber on the wall end in a collar on each post.
- The leaf is the kit's. It is turned back against the wall inside the pit (`PIT_LEAF`), S of the E gate and N of the W, on two
  hinges on the post, and hooked to the wall.

**The way out** goes by the middle of the pit's gate. Survivors, and the attendants with the fallen, come before it first, 9.4 m
from the pit's middle, and then go straight out (`way_out`); making for it from beside it they would cut the corner, through a post
or the leaf. The two who haul a piece out go ahead of it on a curve (`_hands_out`): straight ahead of a long one, as it swings
round from its spot, they went through the post.

**Not right yet: a fighter is not held in the pit.** One who breaks and runs in a bout, and is stopped by the bars, can still
get out through the pit's wall beside the gate. At the end they come back in through a pier to leave by the gate. The test counts
them (`strays`) and does not hold that against the piers; the bars it checks for them as for anyone.

**Tested** (`thunderdome_timetable_test.gd`). On the plan: the bars are up over every set and its hands and down in every bout
of two sessions, and right up for a runner, in and out, at three paces; the sledges keep clear of the piers and of one another,
and the crowd of the pier and the wall. With `'--' --scene`, off the gates as they are drawn, every frame at both of them: nobody
and nothing is between the piers while the bars are lower than its head, or brushes a pier, a post of the pit's gate or its lintel,
or goes through its leaf; nothing of the building stands in the road; and the bars are down while a bout is fought.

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

## Frame cost

With the house full (246: 240 spectators, the box's six) and on its feet after a bout, from the floor camera on the RTX 5060, a
frame took 77-80 ms at p50 (560 draw calls, 2.4 M primitives): 50 ms the crowd's own step (`KratorSimCrowd.step_external_pool`),
18 the plan and the fight, 2 the arena's binding of the crowd. **To be measured again there: most of the crowd's 50 ms is gone.**

It was one write. The clips are one library for every figure of a body, and `KCharFigure.play` set a clip's loop mode each time it
began it. Any write to a clip has every player that holds it build its tracks anew, so with each spectator who rose or sat, all the
others were built again. Now it is written only when it differs. In a cloud container, whose processor takes four times as long,
without drawing, 60 frames each:

| 246 spectators, the crowd's step in ms | before: p50, p95 | after: p50, p95 |
|---|---|---|
| a quiet house (a clip begun in every third frame) | 32, 89 | 4, 9 |
| a house on its feet (two in every frame) | 201, 312 | 10, 19 |

This is in the shared figure (`krator/character/kchar_figure.gd`), so every crowd in the project has it. `arena_host_test.gd` holds it.

What is left is mostly the fighters' own: clothes, skirts and poses at full detail, 9-15 ms each in that container. Far meshes are
built for every figure (12 m) and shared poses from 16 m; sharing from 10.5 m measured slower. A smaller pool (`pool_max`), or K, is
cheaper still.
