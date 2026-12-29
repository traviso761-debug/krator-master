# The Thunderdome: a working arena (Godot)

Job D of the asset-pack study (`HANDOFF-PACK-LESSONS-2026-12-16.md`, ideas 35-37): one arena that works as a place.
The owner chose the post-apoc kit's Thunderdome (`kits/post-apoc/src/56-arena.js`, building `arena`). It is a scene of its
own; putting it in a town is the owner's choice.

| File | What |
|---|---|
| `arena/arena_plan.gd` | `KArenaPlan`: plain data and pure functions. The kit's geometry (pit, cage, gates), the re-raked rows and the box (each from sight lines), every place and its sight line, the stairs, the walk graph, the eight cards, the stage sets and their spots, what holds a bout in, the roads of the sledges, of their hands and of the fallen, the timetable and the crowd's schedule |
| `thunderdome_arena.gd` / `.tscn` | the scene: the building from the post-apoc pack with its old stands cut out, the new stands, stairs, box and banners, the gate rigs, the stage pieces on their sledges and their hands, the bouts on the combat engine, the attendants who drag the fallen off, the crowd on the shared pool |
| `arena/arena_gate.gd` | a gate of the arena: the Cauldron's portcullis rig, built wide and high enough for every set piece, and its bars |
| `arena/arena_pit_gate.gd` | the gate in the pit's wall before it: the kit's cut out of the building's mesh, and one as high as the portcullis built in its place |
| `arena/arena_ways.gd` | the crowd's ways in where the kit's walls stood in them: the doorways through the corridors' walls, the S tunnel and the S gate |
| `arena/arena_kit_work.gd` | what the last two share: triangles taken out of the building's mesh, moved or cut, and new boxes drawn in the kit's manner |
| `arena/arena_host.gd` | the toolbar: the shared one with its fly camera, and the arena's rows on it: who fights next, and whom to fight as |
| `arena/arena_hand.gd` | a fighter in hand: the camera over its shoulder, its walk, its blows and its guard |
| `krator/sim/town/ktown_walk.gd` | the shared walk graph (RECONCILE step 5, the recon-walk session's file, taken as it stood: on a merge take theirs) |
| `tests/arena/thunderdome_timetable_test.gd` | headless: the timetable, the floor's wait for whoever is still walking out, the stage swaps, every sledge's way in and out past everything else that stands, walks or lies there, the pit's edge round each set, the crowd's walk and the sight lines; `'--' --scene` also runs the scene's director for a session |
| `tests/arena/arena_host_test.gd` | headless: a card called at any point of the show; `'--' --scene` plays the scene by its keys and its mouse |
| `tests/arena/arena_cards_test.gd` | headless: the eight cards fought out on the combat engine, 24 of the scene's own bouts of each, 200 of one whose 24 fall past its band: every card comes out near its odds ("The odds", below), the bouts end, and nobody leaves the pit, not even one who breaks and runs; the terms they are fought on; that a winner walks out of the pit on his own feet, however he bled, before anyone comes in by the gates; that a bout called on time is over; that whoever and whatever passes a gate finds its bars drawn up; that every piece of every set goes through the gates, as they are drawn, without touching them; and that nothing of the building's lies on the sand. `-- --rest` leaves out the 24 bouts of each. Needs the git-ignored `data/characters/pieces/mpfb_male` |
| `tests/arena/thunderdome_bouts_test.gd` | headless: the rules that keep a bout in its pit and going, first with two beasts that need no model file, then with the arena's own cards by the scene's clock: one who backs off and gets no further off stands and strikes, one who runs turns at bay at the edge, nobody leaves the pit, thrown or on foot, nobody stands in the body of the beast he fights, both sides strike, and the ones left walk out by their gate; each rule with its fault made again |
| `tests/arena/arena_errors.gd` | what these ask at their end: did one of the arena's own scripts make a script error on the way? It stops only the function it is in, and every check may pass all the same |

## Run

```
godot --path godot res://thunderdome_arena.tscn                         # with the toolbar, as from the gallery
godot --path godot res://thunderdome_arena.tscn -- --cam=seat --shots=shots/td --at=30,70,95
godot --path godot res://thunderdome_arena.tscn -- --cam=floor --perf=10 --perf-at=75
godot --headless --path godot --script res://tests/arena/thunderdome_timetable_test.gd
godot --headless --path godot --script res://tests/arena/arena_host_test.gd
godot --headless --fixed-fps 30 --path godot --script res://tests/arena/arena_host_test.gd -- --scene --part=pick
godot --headless --path godot --script res://tests/arena/arena_cards_test.gd
godot --headless --path godot --script res://tests/arena/thunderdome_bouts_test.gd -- --cards=duel,noxii --bouts=1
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
  only (`KArenaPlan.call_card`, tested at 46 points of the show). It has its own set, unless another is already on its way in: then
  they meet in that one. Nothing starts sooner or later for it, but that its own set may take longer, or less long, to haul.
- **What is on, and for how long yet**, is said beside it. A change of the floor is as long as its set and its fallen need, and the
  seconds shown count that in (`KArenaPlan.left`, tested over two sessions).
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
and run, which is the player's to do. And `arena_hand.gd` keeps it off the others, whom one led by the engine walks round. The pit
holds it as it holds everyone ("The pit holds its fighters", below), its gates open or not, until it is let go. One who gives up is
not against the player any more: no blow goes at him, and he is not to be fought as.

The camera stays over the sand, out of the pieces of the set, and in the gate under the raised bars; who gets between it and the
fighter is not drawn as long as he is there.

**Tested** (`arena_host_test.gd`; its head says what each of its seven parts plays, by the same keys and mouse the player has).

**Put right on the way.** A bout was ticked twice in every frame, by the scene and by its own director: blows landed in half their
time, and it went on in a pause. The director's own clock is off now, in every fight of the game (`kparty_combat.gd` `setup`). And a
fighter who was only worn out counted as fallen: he was left standing in the pit after his win, or dragged off.

## The show

One session: the house fills (75 s) while the first card's set is hauled in; then three bouts, each enter (14 s: the
fighters come from behind the screen through the E and W gates, whose bars rise for them), fight (on `kparty_combat.gd`,
until one side is down, 75 s at most), after (the crowd on its feet; the winners salute, and whoever is still up walks out: until
he is out of sight, 10 s at least), change (the fallen dragged off by attendants and the set struck, then the next card's hauled
in: 140 s, or as much longer as the last of the hands needs to be off the floor; "The haul", below); after the third bout the house
empties (80 s at least) while the floor is struck, a short interval, and the next session. `--pace=k` scales every time, but
nobody walks out the faster for it.

The cards are Voth's (`settlements/voth/src/78j-life-arena.js`): one even duel, seven mismatches, weighted. A bout the engine
cannot run (a missing rig) falls by Voth's roll, weighted by side strength to the 1.6.

The sets: a duel clears the floor; a beast hunt brings rocks, a felled tree and bones; a fight of many brings barricades; a
condemned man's bout brings stakes, a skull totem and braziers. Every piece stands between 7 and 10 m from the centre,
outside the 6 m fighting circle, clear of the gates' lanes, laid along the ring longest first into the free arcs, and is
hauled long side first through its gate on a sledge by its two hands (1.2 m/s; "The haul", below), who walk back out after a
set and walk in empty before a strike.

## Nobody appears or vanishes

Everyone who moves walks on the walk graph (`ktown_walk.gd`): the plaza's off-stage points, the E and W corridors (the crowd
along their north side past the portcullis, the fighters and hands down the middle, under its bars), the S tunnel, the ring
corridor, the podium flights and aisles a node a tread ("stair"), every row's walking line, the cross-aisles, the outer lane
behind the stands and the box's stair. The off-stage points are on the plaza behind solid screen beside the gate openings
(E and W) and to the sides of the tunnel's plaza (S), where no seat watching the pit can see a standing head (tested); people
start and end every walk there. The sledges come from a yard south of either gate, out of sight too, and the crowd keeps to the
north of it. The box's guests walk in by the W gate and up the box's own stair like everyone else. The fallen are dragged off
by pairs of attendants, round into the yard, until the last of them is out of sight; survivors walk off, and leave the show at
the end of their road, before the sledges come by there.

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
Everyone and everything that goes through it does so with room on every side (tested). The paving there lies 6 cm higher than the
sand, and they are all up on it (`_ground`):

| | wide, high (m) | room a side, and over it (m) |
|---|---|---|
| a man; the tiger; the pit lizard; the shell beetle | 0.60, 2.00; 0.95, 1.84; 0.95, 1.39; 1.52, 1.48 | 0.77 or more, 1.34 or more |
| the boulder on its sledge, the widest and the highest of the fourteen pieces | 3.00, 3.29 | 0.03, 0.05 |
| the others | from 1.04 (the brazier) to 2.90 (the rockfall); up to 3.11 (the skull totem) | 0.08 or more, 0.23 or more |

A piece with its sledge is up to 5.7 m long, and goes straight through ("The haul", below).

The pieces' models carry collision boxes (`-convcolonly` nodes). They are for the editor's importer; read at run time they are drawn, and
until 2026-12-24 each of the fourteen kinds stood inside its own. `_glb_scene` drops them (tested).

**The bars** are in two leaves, one behind the other, that run in guides on the piers. Down, they close the gate from the floor
to the lintel. The lower one goes up on two cables, which run over sheaves to the windlass, whose wheel turns with them; 1.5 m
up it lifts the upper one off its stops and takes it along. Up, their points are level with the lintel's underside and both
leaves stand in a frame on top of it, in the open air over the corridor. The frame's top is at 5.45 m, under every seat's line to
the fighting circle (tested). One leaf as high as the gate would stand 6.8 m high there, in the way of the seats.

**When they move** (`KArenaPlan.step_bars`). They rise for whoever is on the road through the gate: fighters and beasts
coming in, survivors walking out, the hands with the set, the attendants with the fallen. They start up 3.2 s before the
first of them is between the piers, and are up in 2.3 s. They stay up if the next is no more than 6 s off, and over anyone
who falls there until the body has been dragged clear; then they come down in 1.7 s. While a bout is fought they are down, and nobody
gets as far as them ("The pit holds its fighters", below). These are the show's seconds: `--pace` scales them.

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

**The way out** goes by the middle of the pit's gate. Survivors come before it first, 9.4 m from the pit's middle, and then go
straight out (`way_out`); making for it from beside it they would cut the corner, through a post or the leaf.

**Tested** (`thunderdome_timetable_test.gd`). On the plan: the bars are up over every set, over the fallen and over those who haul
them, and down in every bout of two sessions, and right up for a fighter, in at a run and out at a walk, at three paces; and the crowd
keeps clear of the pier and the wall. With `'--' --scene`, off the gates as they are drawn, every frame at both of them: nobody
and nothing is between the piers while the bars are lower than its head, or brushes a pier, a post of the pit's gate or its lintel,
or goes through its leaf; nothing of the building stands in the road; and the bars are down while a bout is fought.

## The haul

Whatever stands on the sand is hauled there and off again, and whoever has fallen is dragged off, without going through anything or
anybody (`arena_plan.gd`, "the haul").

**The sledges go one at a time**: out of the yard, straight through both gates till the tail is clear of the pit's wall, then round to
the piece's spot, where it is turned to lie as it will stand. Its hands go before it to the bend, and from there push. On the way in the
farthest spot comes first and on the way out the nearest, so that nothing is hauled past what stands. Whoever walks on the sand finds
his way round what stands and lies there. All of them keep clear of the screen's edges, the light poles and the beasts' cages on the
way to the yard, and the crowd goes north of it.

**The fallen go first**, each dragged by the gate nearer to him, while the crews wait by their pieces. A pair of attendants comes for each
(`DRAG_PAIRS`, as many as can fall) and has him by the head or the feet: by the end that has him out with the shorter walk, but rather not
by one that lies against the wall, or where they would stand in another who fell beside him (`_on_others`). The rest of him follows them.
Where the pit's wall, a gatepost or a pier is in the way of that, it is put aside and goes along it (`_trail`): else a beast that lay beside
the gate went through the post.

**It takes its time.** The old set and the fallen are off in 41 to 89 s, and the new set is in 65 to 72 s later. So a floor change lasts
140 s at the least (`CHANGE_S`), 145 s as a rule and 158 s at the most (60 of them, with up to four lying; until 2026-12-25 it was always
140 s, and they went through each other). With all six lying the floor is off in 92 s at the most. The emptying of the house, which
strikes the last set, goes on past its 80 s if it must. `left()` counts the hauling in, and the toolbar shows it.

**Measured** over the same 12 changes of the scene's own (2026-12-25): how deep one goes into the other at the most, in metres, and in how
many of them more than 0.1 m:

| | before | now |
|---|---|---|
| two who walk there | 0.50 (one stands in the other), 12 | under 0.1, 0 |
| one who walks and a set piece | 1.46, 12 | under 0.1, 0 |
| one of the fallen and a set piece on its way | 1.68, 12 | under 0.1, 0 |
| one of the fallen and somebody else, on his feet or not | 0.72, 12 | under 0.1, 0 |

What still does not fit:

- Where three or more fell in one heap, those who come for one may stand in another (in 5 of 24 such heaps that were tried).
- With five or six on the sand it is crowded: in 18 such floors somebody on his way went up to 0.35 m into one of them, or into a crew.
- One who lies in a gate's mouth leaves no room beside him, and whoever comes in by that gate walks over him. In 96 bouts (12 of each
  card) nobody fell there.

**Tested** (`thunderdome_timetable_test.gd`): every kind of piece is hauled in, and out past none, two, three and six who lie there, past two
side by side and past one in a gate's mouth. Nobody and nothing goes through a piece or anybody on his feet, touches a gate, its leaf or the
wall, or jumps. By those who lie there a brush is let pass, 0.45 m at the most, and 0.15 m where two fell side by side. Hauls with a fault in
them are caught. In `arena_cards_test.gd`, whoever walks out after a bout keeps clear of the crews that come in.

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
place, flush with the floor. The four loose tyres the kit has lying on them are cut as well: until 2026-12-25 the upper half of
each lay on the sand, 6 to 7 m from the middle, and the fighters, the crews and their sledges went through it.

## The pit holds its fighters

A bout is fenced (`kparty_combat.gd` `fence`; `KArenaPlan.hold` and `edge_of`): nobody walks, runs or draws back past the pit wall (10.9 m
from the middle, less half a man's breadth, or a beast's longest way from its middle: nose, tail or flank, for it turns about) or into a
piece of the set. When the bout is over the gates are open again, and a beast goes through one by its width. One who breaks runs to the
place at the wall that is furthest from those he fights, by a way that passes none of them. There, or after 6 s of running, a man who fights
men gives up, stands by, and walks out with the rest; one who fights beasts turns at bay.
On a clock much faster than the show's (`--pace`) those still on their road in when the gong goes are drawn into the pit.

**Every bout comes to its end.** Where the one's reach begins only beyond the other's, the longer gave ground as fast as the shorter came
on, and with few steps to the second neither ever struck. Now a fighter who has given ground for 0.6 s and got no further off by it (0.2 m)
strikes from where it stands (`krator/combat/kcombat_ai.gd` `GIVE_S`, `GAIN_M`), drawing back for the blow by 0.8 m at the most
(`kcombat_director.gd` `BACK_M`). That is the rule of every fight in the game. How near one comes is counted from the beast's skin on the
side he comes from (`KCombatBestiary.BODY`), not from its middle.

Counted again on 28 December, on the fight as it is now ("The odds"): of 4,800 bouts, 600 of each card, none ran on past 75 s.

The first count, fought out headless (2026-12-24; by men without their outfits, which are armour in a fight: "The odds"). The scene takes
at most 0.05 s a frame, so a full house (77 to 80 ms a frame then: "Frame cost") makes 20 steps to the fight's second.

| | before | now |
|---|---|---|
| someone up went past the wall, 20 bouts of each card: at 60 steps a second; at 20 | 58 of 160; 88 of 160 | none; none |
| one blade against the beetle, not over in 75 s: at 60; at 30; at 20 | 0; 35; 18 of 40 | none; none; none |
| one man against two beasts, not over in 75 s: at 60; at 30; at 20 | 20 of 140; 7 of 10; 24 of 60 | 1 of 120; 2 of 50; 1 of 70 |
| an unarmed man against the tiger, not over in 75 s: at 60; at 30; at 20 | none; 8 of 10; 36 of 60 | none; none; none |

## The odds

Each card comes out within 5 in 100 of the odds the plan gives it (`arena_plan.gd` `odds`: what the fighters of a gate are worth, `STR`,
added up, to the power of 1.6; Voth's roll), and at 60, 30 and 20 steps to the second alike. `thunderdome_arena.gd` `call_out` puts a bout on
the engine on the arena's own terms:

- **All the dice of a bout are its own**, by its number and the show's. Every fight in the game starts from the same ones
  (`kcombat_director.gd`), and a fighter's go by his name: "tiger 1" did the same things in the same order each time it was let in.
- **The gates take turns at being called out first.** Of two who come within reach together, the one called out first strikes first.
- **Before men, a man of either gate gives up**, each for himself, when his heart falls under 25 (`kparty_combat.gd` `breaks`). It was the E
  gate's men alone, as a band. Before beasts no man does: there is nobody to give up to. The beasts of a gate still break as a band, those
  of the W gate too in a match of one's own, but not with a man among them.
- **The condemned man has nothing in his hands** (`dress`). His outfit names nothing for them, so in nine bouts of ten he held what the
  stranger he is drawn from had: a sickle, an oar, a sword and shield.
- **The arena's fighters have numbers of their own** (`_skills`, `_beast`); the wild beasts keep theirs. Two men at once are worth far more
  than twice one, so the champion has a better blade, a harness, and the nerve to stand when he is outnumbered. The lizard's scales turn the
  netters' points and it hits harder. So does the beetle: both its blows go for the legs, and the armed man wears greaves. No one tiger fits
  both its cards, so there are two: an old slow one for the condemned man alone, and a killer, thick of hide, for two men. The condemned
  man's fists had more skill in them than the armed man's blade, and have less now.
- **Neither tiger gives ground** (`give_s` 0). Its reach is the longer, and it would back off (above) and turn to strike just as the man
  came within his own, so the length of a step settled who struck first.
- **There are two lizards as well** (2026-12-28): the one let in on the champion beside the beetle hits a little harder than the one the
  netters hunt.

| card | the W gate should win, in 100 | it won before | it wins now | now at 60, 30, 20 steps |
|---|---|---|---|---|
| duel | 50 | 68 | 52 | 56, 50, 50 |
| two against one | 65 | 100 | 67 | 70, 64, 66 |
| three against two | 71 | 98 | 74 | 70, 78, 74 |
| an unarmed man against the tiger | 9 | 20 | 9 | 8, 12, 6 |
| two netters against the lizard | 73 | 100 | 74 | 70, 72, 80 |
| one blade against the beetle | 36 | 100 | 38 | 35, 40, 40 |
| one man against two beasts | 25 | 44 | 30 | 32, 28, 30 |
| a blade and an unarmed man against the tiger | 41 | 100 | 41 | 40, 38, 45 |

"Before" is the arena as it was on 24 December. The last two columns are counted on the fight as it is since 28 December, when four
sessions' work on it was joined: beasts as wide and as long as they are drawn, so that a man strikes from their flank and not from inside
them; one rule for what holds a fight in; a fighter who gives ground only while it gets him somewhere. That took six of the eight cards
off their odds (the beetle's the furthest: 14 in 100 for 36), and the numbers in `_skills` and `_beast` were set again. The table counts
200 bouts of each card at each rate, others than those the numbers were set by: 200 are good to 7 in 100 either way, 600 to 4.

A change to how anyone fights moves them all: `arena_cards_test.gd` says when a card is far off. It fights 24 bouts of each, and one whose
24 fall past its band on to 200 before it judges (bouts 1 to 24 of three against two all go to the W gate, and it wins 148 of the first
200). `-- --bouts=200 --from=1001 --cards=hunt --fps=20` fights one as often as it takes to set a number by. Set it at 60 steps and at 20,
by other bouts at each (one bout starts from the same dice at both). An outfit is armour in a fight (`KCombatStats.configure_from_kchar`):
on the code of 24 December men without theirs beat the beetle in 43 bouts of 100, and the men in the pit, who have theirs on, in all but 1
of 480.

## The winners walk out

When a bout ends, those who won it have their wounds bound there and then, man or beast (`thunderdome_arena.gd` `tend`). Three seconds later
whoever is still up, one who gave up too, leaves by his own gate at a walk (`_walk_out`: 1.9 m/s, a beast about 1.6; `go_to` alone would
have him run, his way being longer than 6 m, and until 2026-12-24 it did). Of two who go by one gate the nearer goes first, and the other as
soon as he will not walk into him.

The floor waits for them (`KArenaPlan` `leaving`). It is changed once the last of them is out of the house's sight, 10 to 23 s after the end
over 96 bouts. The crew and the attendants come into sight 2.4 s later, and go by him outside with 0.2 m between them at the least. With
the floor changed after 10 s whatever they did, the crew came in on one who was still walking out in 9 bouts of 28, once within half a metre
of him. After 45 s it is changed all the same, should something ever keep him.

**A bout called on time is over** (`_call_off`): the fighters let each other be and walk out. Until 2026-12-24 nobody told them. They fought
on, and those still up when the floor was changed stood in the pit until the next bout.

Left to bleed, the winners dropped: of 831 on their feet at the end (2026-12-24, 80 bouts of each card), 207 were down ten seconds later, 53
of the duel's 80 among them, all of them by bleeding and more than half within five seconds. An attendant could not walk in so soon, so
nobody is seen to bind the wounds. The fallen lie until their attendants come: in 1 bout of 96 one who came to had got up and the fight began
again, and the winner, turned back by it, stood in the pit until the next. In those 96 bouts 85 of 122 winners got away while that was so; now
all 122 do, and the same side wins each.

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
