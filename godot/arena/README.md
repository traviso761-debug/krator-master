# The Thunderdome: a working arena (Godot)

Job D of the asset-pack study (`HANDOFF-PACK-LESSONS-2026-12-16.md`, ideas 35-37): one arena that works as a place.
The owner chose the post-apoc kit's Thunderdome (`kits/post-apoc/src/56-arena.js`, building `arena`). It is a scene of its
own; putting it in a town is the owner's choice.

| File | What |
|---|---|
| `arena/arena_plan.gd` | `KArenaPlan`: plain data and pure functions. The kit's geometry (pit, cage, gates), the re-raked rows and the box (each from sight lines), every place and its sight line, the stairs, the walk graph, the eight cards, the stage sets and their spots, the crews, the fallen and the attendants who fetch them, the timetable and the crowd's schedule |
| `thunderdome_arena.gd` / `.tscn` | the scene: the building from the post-apoc pack with its old stands cut out, the new stands, stairs, box and banners, the gate rigs, the stage pieces on their sledges and their hands, the bouts on the combat engine, the attendants who drag the fallen off, the crowd on the shared pool |
| `arena/arena_gate.gd` | a gate of the arena: the Cauldron's portcullis rig, built wide and high enough for every set piece, and its bars |
| `arena/arena_pit_gate.gd` | the gate in the pit's wall before it: the kit's cut out of the building's mesh, and one as high as the portcullis built in its place |
| `krator/combat/kbody_room.gd` | the room a man or a beast takes up, seen from above, and the way round it: what keeps the fighters out of one another |
| `krator/sim/town/ktown_walk.gd` | the shared walk graph (RECONCILE step 5, the recon-walk session's file, taken as it stood: on a merge take theirs) |
| `tests/arena/thunderdome_timetable_test.gd` | headless: the timetable, the stage swaps and the hands' steps, the crowd's walk and the sight lines; `'--' --scene` also runs the scene's director for a session |
| `tests/arena/solid_bodies_test.gd` | headless: whole bouts, in by the gates and out again, on foot or dragged: nobody stands, walks or lies in anybody else |
| `tests/arena/after_bout_test.gd` | headless: the end of a bout of every card, set up without fighting it, and with winners who fall on their way out: the fallen and those who fetch them go through nothing of the set, its hands or one another, at three paces |
| `tests/arena/bout_odds_test.gd` | headless: every card fought by the arena's own fighters: nobody leaves the pit and nobody runs; and the beast bout over and over, and who wins. `'--' --card=<key>` does it for any card and prints the count (`--bouts=<n>`, `--skill=<k>`), to set its odds by |

## Run

```
godot --path godot res://thunderdome_arena.tscn                         # keys 1-5: high, seat, floor, box, gate
godot --path godot res://thunderdome_arena.tscn -- --cam=seat --shots=shots/td --at=30,70,95
godot --path godot res://thunderdome_arena.tscn -- --cam=floor --perf=10 --perf-at=75
godot --headless --path godot --script res://tests/arena/thunderdome_timetable_test.gd
```

Every run takes a lane (`python tools/harness.py lock --lane auto ...`; shots and perf on `--lane rtx`).
The scene needs these git-ignored or LFS inputs in place: `data/kits/post-apoc.glb(.json)`, `data/props/{outlaws,world,ruins,trade}`,
`data/stations/voth_arcologies`, `data/vehicles` (the beasts' rigs), `data/characters` and the library sets the scene's own
pieces use (`metal.iron`, `metal.steel.brushed`, `wood.reclaimed`, `earth.floor.packed`, `cloth.velvet`, `cloth.canvas`).

## The show

One session: the house fills (75 s) while the first card's set is hauled in; then three bouts, each enter (14 s: the
fighters come from behind the screen through the E and W gates, whose bars rise for them), fight (on `kparty_combat.gd`,
until one side is down, 75 s at most), after (10 s: the crowd on its feet, the winners salute and walk out, attendants run in
for the fallen), change (140 s: the last of the fallen dragged off and the set struck, then the next card's hauled in); after the
third bout the house empties (80 s) while the floor is struck, a short interval, and the next session. `--pace=k` scales every
time, but not the blows of a fight.

The cards are Voth's (`settlements/voth/src/78j-life-arena.js`): one even duel, seven mismatches, weighted. A bout the engine
cannot run (a missing rig) falls by Voth's roll, weighted by side strength to the 1.6.

**A bout stays in the pit** (the owner, 2026-12-25). The fighters choose their ground in the fighting circle (`in_circle`,
`KCombatAI.bounds`): one with its edge at their back goes round their enemy, not out over it. So the fight is in every seat's
sight and clear of the set. A blow that throws a man can lay him out about 2 m past the edge, and he comes back in. The pit's
wall holds whoever is carried as far as that, men and beasts, standing or tumbling, every part of them (`held`,
`KRagdoll.bounds`). And nobody runs: one whose nerve breaks fights on, slower to strike and wider of the mark
(`KCombatStats.cornered`), until one side is all down. Before this somebody was in the wall or past it in about one bout in three.

**Nobody stands in anybody else** (the owner, 2026-12-25). Each takes up a room on the floor: a man half a metre across, a beast as
long and as wide as its rig is drawn, or as it lies once it has fallen (`KCombatCreature.room`). By those rooms they choose their
places, count their reach and go round one another, comrades and foes, and two who come to be in one another are parted, the lighter
giving way the more (`solid` on `krator/party/kparty_combat.gd`: only the arena sets it, and the other fights go by the fighters'
middles as before). Over a man who is down one steps; round a beast that is down one goes. Before this the condemned man stood in the
tiger for three quarters of their bout, and the swordsman in the beetle for a third of theirs.

Those of a side come in one behind the other, 0.8 m between them (`FILE_M`), and leave so: whoever will be off first goes first, and
the next when there is room behind (`_may_go`).

**The fallen go first, and then the set** (the owner, 2026-12-25). Both leave by the same two gates. They used to leave at once, and
after every bout but a duel, which has no set, somebody was dragged through its pieces, for 6 to 22 s. Now a pair of attendants sets
out for each of the fallen the moment the bout is over (`call_pair`), at a run, to the gate he lies nearer to. They wait beside its
bars while a winner is still to come out there, and then go in (`send_in`), the first of them to whoever lies farthest, so that none
has to pass another at its work. They take a man by the shoulders and a beast by the end nearer them, bring him round as they set off,
and are away with the nearest first and the next as close behind as they are long (`_file_off`). A winner who falls on his way out is
fetched the same way. The last is off the sand about 13 s into the change; the first of the set's hands steps onto it at 16 or 17. If
the fallen are later than that the hands hold back for them (`hold_back`), as long as the set can still be out in half a change.

A bout that has no winner after 75 s (`FIGHT_MAX_S`) is a draw: the fight is called off (`call_off`) and both sides walk out. It
is rare: none of the last 268 beast bouts came to it, nor any other. After every bout the survivors salute for 3 s and leave by
their own gates, each as soon as the last of their own blow is over.

**The beast bout's odds are set on its card** (one man, two beasts; the owner, 2026-12-24: he wins about one in four, the roll's
odds for it). At his own skill he won one bout in 20. In this card he fights at 1.33 times his skill (`skill`), and won 27 of 100.
Whatever changes how fighters stand moves it: before the two beasts were kept out of him, and out of each other, it took 1.45, at which
he now wins half. `bout_odds_test.gd` checks it, and fights any other card to set its odds by. Those come out as the fight engine has
them. (Put fighters on their marks for such a count as they come in, facing the way they walked: the test does)

The sets: a duel clears the floor; a beast hunt brings rocks, a felled tree and bones; a fight of many brings barricades; a
condemned man's bout brings stakes, a skull totem and braziers. Every piece stands between 7 and 10 m from the centre,
outside the 6 m fighting circle, clear of the gates' lanes, laid along the ring longest first into the free arcs, and is
hauled long side first through its gate on a sledge by its two hands (1.2 m/s), who walk back out after a set and walk in
empty before a strike. It lies on the sledge the way round it stands, so it is not turned about as it is set down (tested).

**The hands** walk every step of their way, no faster than a walk (1.43 m/s), and clear of their own piece and of those that
stand (tested). Each one's way is worked out with the set (`hand_ways`). On the road they pull the piece from 1.6 m in front
of it. On the sand their way parts from its own: it goes on out to its spot, and they stop on the pit's side of that, 4.4 m
from the middle, turn round there and walk home. To strike a set they come in by each gate one crew right behind the other, those
of the last piece to go first, so that none has to pass another and all are off the road before a piece is on it (`_ways_out`).
Each waits 2 m before the end its piece leaves by, or as near to that as is clear of the rest of the set, of the pieces that are
hauled by before its own, and of their hands (`_hold_at`), and pulls it off when it is due. So nobody goes through a piece, or
another crew, as a set is struck (tested).

**The props' colliders** are meshes in the packs, named `*-convcolonly`. Godot's import makes shapes of them, but the scene
reads its glbs at run time, where they are meshes like the rest and would be drawn as solid blocks. `_glb_scene` drops them,
from the set pieces, the beasts' cages and every other prop (tested). None is made into a body: nothing in the arena asks
the physics about a prop.

## Nobody appears or vanishes

Everyone who moves walks on the walk graph (`ktown_walk.gd`): the plaza's off-stage points, the E and W corridors (the crowd
along their north side, past the portcullis; the fighters, and whatever is hauled or dragged, down the middle, through it), the S
tunnel, the ring corridor, the podium flights and aisles a node a tread ("stair"), every row's walking line, the cross-aisles, the
outer lane behind the stands and the box's stair. The off-stage points are on the plaza behind solid screen beside the gate openings
(E and W) and to the sides of the tunnel's plaza (S), where no seat watching the pit can see a standing head (tested); people
start and end every walk there. The box's guests walk in by the W gate and up the box's own stair like everyone else. The
fallen are dragged off by pairs of attendants; survivors walk off. Both end on the other side of the opening from where people
come in by that gate, hidden as well (tested).

## The gates and their bars

The portcullis in the E and W gates is the Cauldron's rig (`drum_cauldron_arena_portcullis_rig`), made big enough here for the
set pieces (the owner's choice). The rig itself is 1.56 m clear between its piers and stays so in The Drum: `arena_gate.gd` cuts
the arena's two gates at load out of the rig's own parts (`PARTS`), the same stone, steel and iron at the same scale, longer
where the gate is wider or higher. The sizes are the plan's (`KArenaPlan`, from `GATEWAY` to `BARS_TOP`).

**What fits.** The gate is clear for 3.16 m between its piers, 3.06 m between the two stops on them, and 3.40 m under its lintel.
Everyone and everything that goes through it does so with room on every side (tested):

| | wide, high (m) | room a side, and over it (m) |
|---|---|---|
| a man; the tiger; the pit lizard; the shell beetle (as they are drawn) | 0.60, 2.00; 0.97, 1.70; 0.95, 1.38; 2.39, 1.21 | 0.33 or more, 1.40 or more |
| the boulder on its sledge, the widest and the highest of the fourteen pieces | 3.00, 3.29 | 0.03, 0.11 |
| the others | from 1.04 (the brazier) to 2.90 (the rockfall); up to 3.11 (the skull totem) | 0.08 or more, 0.29 or more |

A piece with its sledge is up to 5.7 m long. It is hauled straight on through the gate to 7.2 m from the pit's middle
(`TURN_R`) and comes round by degrees on its way from there to its spot: turned any sooner it swings its tail into the piers.
The pieces of a set follow one another at each gate as close as their lengths let them, 4 m apart (`piece_starts`, `FOLLOW_M`).
In, the one for the farthest spot goes first, and out the nearest, so none is hauled through another. The longest set is in or
out, and its hands off stage, in 68 s of the 70 that half a change gives it.

**The bars** are in two leaves, one behind the other, that run in guides on the piers. Down, they close the gate from the floor
to the lintel. The lower one goes up on two cables, which run over sheaves to the windlass, whose wheel turns with them; 1.5 m
up it lifts the upper one off its stops and takes it along. Up, their points are level with the lintel's underside and both
leaves stand in a frame on top of it, in the open air over the corridor. The frame's top is at 5.45 m, under every seat's line to
the fighting circle (tested). One leaf as high as the gate would stand 6.8 m high there, in the way of the seats.

**When they move** (`KArenaPlan.step_bars`). They rise for whoever is on the road through the gate: fighters and beasts
coming in, survivors walking out, the hands with the set, the attendants with the fallen. They start up 3.2 s before the
first of them is between the piers, and are up in 2.3 s. They stay up if the next is no more than 6 s off, and over anyone
who falls there until the body has been dragged clear; then they come down in 1.7 s. While a bout is fought they are down.
Wherever they are lower than a head they stop whoever comes to them (`barred`). These are the show's seconds: `--pace` scales them.

**The crowd** goes by on the north side, through the 0.69 m between the pier and the corridor's wall. The gong and the windlass
are both on the south pier, out of its way. It keeps to that side all the way from the opening, so it meets nothing that is hauled
down the middle (tested). It used to come in through the middle of the corridor's end, and people walked through the sledges there
as the house filled and emptied.

**The pit's own gates**, 2 m further in, are as high (the owner's choice). The kit's are 2.40 m under the lintel, and five of the
pieces are higher than that: the boulder, the stakes, the totem, the waterskin pole and, by a centimetre, the rock with the horns.
Behind each hung a chain-link leaf, half open, in the way of the beetle and of every sledge but the brazier's. So at load
`arena_pit_gate.gd` cuts the kit's posts, lintel and leaf, and the foot of the cage over them, out of the building's mesh, and
builds a gate of the same iron there: 3.58 m clear between its posts and 3.40 m under its lintel. Only this scene's building is
changed. The kit and its page are as they were, and so is the S gate, which is the tunnel's.

- The lintel stands over the cage's ring, where the seats look down through the mesh, so it goes up in steps (`PIT_STEPS`): on the
  pit's side a thin lip, with the cut mesh and its middle rib standing on it, and behind that, on the outer half of the posts, a
  girder, 3.68 m high at its top. No seat's line to the fighting circle passes through it (tested). As high as that on the pit's
  side too, it would be in the way of 56 of them.
- The cage's ring and the timber on the wall end in a collar on each post.
- The leaf is the kit's. It is turned back against the wall inside the pit (`PIT_LEAF`), S of the E gate and N of the W, on two
  hinges on the post, and hooked to the wall.

**In and out at once.** After a bout some leave by a gate while others come in by it. Whoever leaves has the middle of the corridor,
and then goes round the light pole to one side of the plaza (`road_out`). Whoever comes in to fetch something, the attendants and the
hands, comes from the other side, and keeps to that side of the corridor, one behind the other (`road_in`, `SIDE`).

**The way out** goes by the middle of the pit's gate. Survivors, and the attendants with the fallen, come before it first, 9.4 m
from the pit's middle, and then go straight out (`way_out`); making for it from beside it they would cut the corner, through a
post or the leaf. A long beast comes before it farther in (the tiger is 4.8 m with its tail: at 8.4 m), so that it has come
round before its head is between the posts. The two who haul a piece out make for the middle of the gate from where they took
hold of it (`hand_ways`), not straight ahead of it: before a long one, as it swings round from its spot, they went through the
post.

**Not right yet: as a set is brought in, its crews do not make way for one another.** One that walks home goes through a sledge it meets
on the sand (0.3 s in the average set, 1.2 s at the worst), and through the hands of another (1.6 s).

**Tested** (`thunderdome_timetable_test.gd`; for the fighters among themselves, `solid_bodies_test.gd`; for the end of a bout,
`after_bout_test.gd`). On the plan: the bars
are up over every set and its hands and down in every bout of two sessions, and right up for a runner, in and out, at three
paces; the sledges keep clear of the piers and of one another, and the crowd of the pier, the wall, the sledges and their hands. With `'--' --scene`, off
the gates as they are drawn, every frame at both of them: nobody and nothing is between the piers while the bars are lower than
its head, or brushes a pier, a post of the pit's gate or its lintel, or goes through its leaf; nothing of the building stands in
the road; and while a bout is fought the bars are down, and nobody in it is in the pit's wall, past it or in its gates.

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

With the house full (246: 240 spectators, the box's six) and on its feet after a bout, from the floor camera on the
RTX 5060: 77-80 ms a frame at p50, 560 draw calls, 2.4 M primitives. Nearly all of it is the crowd's own step
(`KratorSimCrowd.step_external_pool`, 50 ms a frame) for 246 figures cheering; the arena's binding of them costs 2 ms and
the plan and the fight 18 ms. Far meshes are built for every figure (12 m) and shared poses from 16 m; sharing from
10.5 m measured slower. The crowd module's cost for a full house is its owners' to cut (a follow-up), or the pool can be
made smaller (`pool_max`).
