# The Thunderdome: a working arena (Godot)

Job D of the asset-pack study (`HANDOFF-PACK-LESSONS-2026-12-16.md`, ideas 35-37): one arena that works as a place.
The owner chose the post-apoc kit's Thunderdome (`kits/post-apoc/src/56-arena.js`, building `arena`). It is a scene of its
own; putting it in a town is the owner's choice.

| File | What |
|---|---|
| `arena/arena_plan.gd` | `KArenaPlan`: plain data and pure functions. The kit's geometry (pit, cage, gates), the re-raked rows and the box (each from sight lines), every place and its sight line, the stairs, the walk graph, the eight cards, the stage sets and their spots, what holds a bout in, the roads of the sledges, of their hands and of the fallen, the timetable and the crowd's schedule |
| `arena/arena_gate.gd` | the ways in at the E and the W, drawn wide and high enough for every piece ("The gates", below): the gate rig's frame and its grate, and the pit wall's own gate before it |
| `thunderdome_arena.gd` / `.tscn` | the scene: the building from the post-apoc pack with its old stands cut out, the new stands, stairs, box and banners, the gates, the stage pieces on their sledges and their hands, the bouts on the combat engine, the attendants who drag the fallen off, the crowd on the shared pool |
| `krator/sim/town/ktown_walk.gd` | the shared walk graph (RECONCILE step 5, the recon-walk session's file, taken as it stood: on a merge take theirs) |
| `tests/arena/thunderdome_timetable_test.gd` | headless: the timetable, the floor's wait for whoever is still walking out, the stage swaps, every sledge's way in and out past everything else that stands, walks or lies there, the pit's edge round each set, the crowd's walk and the sight lines; `'--' --scene` also runs the scene's director for a session |
| `tests/arena/arena_cards_test.gd` | headless: the eight cards fought out on the combat engine, 24 of the scene's own bouts of each: every card comes out near its odds ("The odds", below), the bouts end, and nobody leaves the pit, not even one who breaks and runs; the terms they are fought on; that a winner walks out of the pit on his own feet, however he bled, before anyone comes in by the gates; that a bout called on time is over; that whoever and whatever passes a gate finds its grate drawn up; that every piece of every set goes through the gates, as they are drawn, without touching them; and that nothing of the building's lies on the sand. `-- --rest` leaves out the 24 bouts of each. Needs the git-ignored `data/characters/pieces/mpfb_male` |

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
fighters come from behind the screen through the E and W gates, whose grates go up for them), fight (on `kparty_combat.gd`,
until one side is down, 75 s at most), after (the crowd on its feet, whoever is still up walks out: until he is out of sight,
10 s at least), change (the fallen dragged off by attendants and the set struck, then the next card's hauled in: 140 s, or as
much longer as the last of the hands needs to be off the floor, up to 157 s over 60 bouts); after the third bout the house
empties (80 s) while the floor is struck, a short interval, and the next session. `--pace=k` scales every time, but nobody
walks the faster for it.

The cards are Voth's (`settlements/voth/src/78j-life-arena.js`): one even duel, seven mismatches, weighted. A bout the engine
cannot run (a missing rig) falls by Voth's roll, weighted by side strength to the 1.6.

The sets: a duel clears the floor; a beast hunt brings rocks, a felled tree and bones; a fight of many brings barricades; a
condemned man's bout brings stakes, a skull totem and braziers. Every piece stands between 7 and 10 m from the centre,
outside the 6 m fighting circle, clear of the gates' lanes, laid along the ring longest first into the free arcs, and is
hauled long side first through its gate on a sledge by its two hands (1.2 m/s; "The gates", below), who walk back out after a
set and walk in empty before a strike.

## Nobody appears or vanishes

Everyone who moves walks on the walk graph (`ktown_walk.gd`): the plaza's off-stage points, the E and W corridors (the crowd
along their north side past the portcullis, the fighters and hands down the middle, under its grate), the S tunnel, the ring
corridor, the podium flights and aisles a node a tread ("stair"), every row's walking line, the cross-aisles, the outer lane
behind the stands and the box's stair. The off-stage points are on the plaza behind solid screen beside the gate openings
(E and W) and to the sides of the tunnel's plaza (S), where no seat watching the pit can see a standing head (tested); people
start and end every walk there. The sledges come from a yard south of either gate, out of sight too, and the crowd keeps to the
north of it. The box's guests walk in by the W gate and up the box's own stair like everyone else. The fallen are dragged off
by pairs of attendants, round into the yard, until the last of them is out of sight; survivors walk off, and leave the show at
the end of their road, before the sledges come by there.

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
from the middle, less half a man's breadth or half a beast's length) or into a piece of the set. When the bout is over the gates are open
again. One who breaks runs to the wall. There, or after 8 s of running (two beasts can hem him in, so that he runs from each towards the
other), a man who fights men gives up, stands by, and walks out with the rest; one who fights beasts stands again.
On a clock much faster than the show's (`--pace`) those still on their road in when the gong goes are drawn into the pit.

**Every bout comes to its end.** A man strikes the shell beetle from 1.5 m or nearer; it strikes him from 1.6 m or farther. So it gave
ground as fast as he came on, and with few steps to the second neither ever struck. Now a fighter gives ground for a second in all between
two of its blows (`krator/combat/kcombat_ai.gd` `GIVE_S`), then strikes from where it stands, drawing back for the blow by 0.8 m at the
most (`kcombat_director.gd` `BACK_M`). That is the rule of every fight in the game. It tells where a man fights a beast, or two beasts whose
reaches do not meet; men who fight men do as they did (Esper's raid, eight lancers against twelve, five times over: the same blow for blow).

Fought out headless (2026-12-24; by men without their outfits, which are armour in a fight: "The odds"). The scene takes at most 0.05 s a
frame, so a full house (77 to 80 ms a frame, below) makes 20 steps to the fight's second.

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
  gate's men alone, as a band. Before beasts no man does: there is nobody to give up to. The beasts still break as a band.
- **The condemned man has nothing in his hands** (`dress`). His outfit names nothing for them, so in nine bouts of ten he held what the
  stranger he is drawn from had: a sickle, an oar, a sword and shield.
- **The arena's fighters have numbers of their own** (`_skills`, `_beast`); the wild beasts keep theirs. Two men at once are worth far more
  than twice one, so the champion has a better blade, a harness, and the nerve to stand when he is outnumbered. The lizard's scales turn the
  netters' points and it hits harder. So does the beetle: both its blows go for the legs, and the armed man wears greaves. No one tiger fits
  both its cards, so there are two: an old slow one for the condemned man alone, and a killer, thick of hide, for two men. The condemned
  man's fists had more skill in them than the armed man's blade, and have less now.
- **Neither tiger gives ground.** Its reach is the longer, and it would back off for its second (above) and turn to strike just as the man
  came within his own, so the length of a step settled who struck first: the condemned man beat one that did in 56 bouts of 120 at 60 steps
  and in 19 at 20.

| card | the W gate should win, in 100 | it won before | it wins now | now at 60, 30, 20 steps |
|---|---|---|---|---|
| duel | 50 | 68 | 54 | 58, 57, 46 |
| two against one | 65 | 100 | 66 | 66, 64, 68 |
| three against two | 71 | 98 | 69 | 69, 69, 68 |
| an unarmed man against the tiger | 9 | 20 | 9 | 11, 7, 11 |
| two netters against the lizard | 73 | 100 | 71 | 72, 72, 68 |
| one blade against the beetle | 36 | 100 | 40 | 42, 41, 35 |
| one man against two beasts | 25 | 44 | 30 | 29, 30, 31 |
| a blade and an unarmed man against the tiger | 41 | 100 | 43 | 42, 41, 46 |

The scene's own bouts, 160 of each card at each rate (8001 to 8480), fought on the code before this and on this; all but 7 of the 3,840
are fought to an end now. So many are good to 5 in 100 either way, and 160 to 8. A change to how anyone fights moves them all:
`arena_cards_test.gd` says when a card is far off, and `-- --bouts=200 --from=1001 --cards=hunt --fps=20` fights one as often as it takes to
set a number by. Set it at 60 steps and at 20, by other bouts at each (one bout starts from the same dice at both), and by the scene's own, as
that test does. An outfit is armour in a fight (`KCombatStats.configure_from_kchar`): on the code before, men without theirs beat the beetle
in 43 bouts of 100, and the men in the pit, who have theirs on, in all but 1 of 480.

## The winners walk out

When a bout ends, those who won it have their wounds bound there and then, man or beast (`thunderdome_arena.gd` `tend`). Three seconds later
whoever is still up, one who gave up too, leaves by his own gate at a walk (`_walk_out`: 1.9 m/s, a beast about 1.6; `go_to` alone would
have him run, his way being longer than 6 m, and until 2026-12-24 it did). Of two who go by one gate the nearer goes first, and the other as
soon as he will not walk into him.

The floor waits for them (`KArenaPlan` `leaving`). It is changed once the last of them is out of the house's sight, 11 to 21 s after the end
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

## The gates

Every piece of a set goes in and out by the E and the W gate and touches nothing of them, and so do its hands, whoever fights, the
fallen and those who drag them. Until 2026-12-24 a gate's opening was 1.5 m wide and 3.04 m high over a sill of 0.18 m. Twelve of the
fourteen pieces are wider than that on their sledges (1.52 to 2.76 m) and went through its piers, the boulder and the skull totem through
the lintel too, and everyone who walked through had his feet in the sill.

**Two openings stand in the way at either end**, one behind the other (`arena_gate.gd`; `arena_plan.gd` keeps their sizes):

- **The gate with the grate** is 3.2 m wide and 3.45 m high now, its sill flush with the paving. It is the Cauldron's rig
  (`hero_station_rig.gd`) with its frame and grate redrawn, the wheel (a smaller one), the gong and the lamps set to either side; the model
  itself is as it was. The gate stands a quarter of a metre south of the corridor's middle, so that the crowd still goes by on the north
  between it and the wall.
- **The pit wall's own**, before it, had room between its posts (3.74 m), but a lintel 2.4 m up, the cage's bottom ring over that, and its
  leaf hung half open in the way. Now the posts stand higher and carry a slim lintel, 3.45 m up, the ring is cut between them, and the leaf
  stands open along the corridor. (A deeper lintel would hide a fighter from the front rows beside it. As it is, 8 places of 812 miss his
  knees, not his chest, at one spot of 25.)

No piece comes nearer than 10 cm to a side of either, and the highest goes 10 cm under the lintel.

**The sledges go one at a time** (`arena_plan.gd`, "the haul"): out of the yard, straight through both openings till the tail is clear of the
wall, then round to the piece's spot, where it is turned to lie as it will stand; its hands go before it to the bend, and from there push.
On the way in the farthest spot comes first and on the way out the nearest, so that nothing is hauled past what stands. A set is in after 64
to 72 s, and out after 63 to 70 s, or up to 93 with four men lying there: they go first, each dragged by the gate nearer to him, while
the crews wait by their pieces. Whoever walks on the sand finds his way round what stands and lies there, and all of them keep clear of the
screen's edges, the light poles and the beasts' cages on the way to the yard. With nobody lying, no piece and nobody goes through anything
else (0.17 m at the most, a crew's hands at the edge of a moving piece). With men or a beast on the sand some brush each other, a crew or a
piece and a body by 0.4 m at the most (24 sets each with one, two, three and four of them).

**The grate** is in two leaves, the lower drawn up behind the upper and then the two together: raised in one piece it would stand between the
upper rows and the sand. It hangs 8 cm over the ground, and goes up 3.4 m, past the lintel's underside, for whoever is on his way through,
and down behind the last of them (`thunderdome_arena.gd` `_step_grates`). For a bout's fighters it is up until they are all in the pit, and
again from the bout's end until the house has lost sight of them; for the crew, their sledges and the attendants, while one who goes by
that gate is within 11 m of it. Through a fight both are down. The wheel beside a grate turns with it. The scene steps the rig, which must
not step itself: it would put the grate back where it hung.

The pieces' models carry collision boxes (`-convcolonly` nodes). They are for the editor's importer; read at run time they are drawn, and
until 2026-12-24 each of the fourteen kinds stood inside its own. `_glb_scene` drops them.

## Frame cost

With the house full (246: 240 spectators, the box's six) and on its feet after a bout, from the floor camera on the
RTX 5060: 77-80 ms a frame at p50, 560 draw calls, 2.4 M primitives. Nearly all of it is the crowd's own step
(`KratorSimCrowd.step_external_pool`, 50 ms a frame) for 246 figures cheering; the arena's binding of them costs 2 ms and
the plan and the fight 18 ms. Far meshes are built for every figure (12 m) and shared poses from 16 m; sharing from
10.5 m measured slower. The crowd module's cost for a full house is its owners' to cut (a follow-up), or the pool can be
made smaller (`pool_max`).
