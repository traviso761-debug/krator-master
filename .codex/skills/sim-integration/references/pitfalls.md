# Sim Integration Pitfalls (Longsong and Esper, 2026-12-11/12)

## 1. Clocks and the host
- **Day 0 forever**: `oidong.gd` stepped the people with day 0, so role weeks and feast days never came (H1). Tick
  with the sky's day.
- **One clock for two kinds of step**: people followed the sky's hour while the economy ran its own 0.5 sim-min a
  second (H2). Step people by the minute and call the hourly economy from that same step.
- **Midnight snap**: changing the day snapped everyone to their spot, 887 teleports (C1). Carry positions across.
- **Only the embodied moved**: 32 people near the eye walked and the rest kept their spot all day (C6a, 1244). Every
  citizen walks the graph; the embodied are only the drawn ones.
- **Straight lines through walls**: the embodied walked straight at the target and the nav map was fetched and not
  used. Walk the graph.

## 2. People, beds, meals, seats
- **Beds**: 699 beds for 1494 people, the rest counted "on mats" (C8). Turn bedless or lightly used rooms into bunks
  and stores (Longsong: 16 bedless cells, the paper-mill loft, three servants' homes) and cap homes at their beds.
- **Roles with no meal hour**: masters, keepers, servants, scholars and nine more roles never ate (C9, 928).
- **Eaten whether anyone is at table**: 12 tsampa an hour left the store with nobody eating (I3). Food leaves a store
  only when an eater takes it there.
- **Diners in the sit clip on the bare floor**: 640 diners on 120 spots. Seat them on the bake's seats (KSeats) and
  count C10.
- **Feet in the floor, or over it, on a seat that is not 48 cm high**: give the crowd's entry the seat's height too
  (`e["seat_h"]`, from `KSeats.frame` or `KSeats.height`) and erase it from everyone who does not sit.
- **A chair's clip where there is no chair**: Skywatch's readers, writers, weavers and drinkers and Skyroost's council sat
  half a metre up in the air. Whoever has no seat under them sits on the ground: `sit_floor`, or `sit_floor_talk`,
  `_drink`, `_read`, `_write`, `_weave`, `_doze` for `ual_sit_talk`, `sit_drink`, `read`, `write`, `weave`, `dozing`
  (`godot/krator/character/kchar_ground.gd`). Look at what is drawn there first: a cage's captive has only its floor, a
  cell's have a bench along the wall.
- **I3 timing**: a citizen's act is completed a step after they reach the place. Record `last_done = [act, place,
  clock]` and accept the use within 1.5 minutes.
- **Stacked people (C11)**:
  - the square's slot cap (400) overflowed: raise it (4000);
  - the ring of hand-over spots round a door overflowed at 64. Use rings: an arc of 8 at 1.3 m, 0.56 rad apart, then
    rings 1.1 m apart with 8 x (ring + 1) slots, up to 600;
  - name the stacked pairs in the audit (`_who_stacked`) so the cause is visible.
- **A spot to wait in is looked for where things are drawn, not on their paths** (Skywatch's porters, 2026-12-25): a cart
  is shoved aside where two meet and stands metres off its `path_pts`, and a walk of 20 seconds falls between two looks
  two minutes apart. The first spot that looked clear had carts through it 16 times a day. Note each journey when its
  `travel_start_min` changes, and each vehicle as it is drawn every 0.1 min (3 ms a look with `citizens` swapped for an
  empty array meanwhile).
- **A ring of people is open on the side they come in by**, and every walk that starts or ends there takes the same
  points (`_dock_via`): a task within the place, a route over the walk graph (it starts at the place's door, not where
  one sat), and the walk of the second of a pair to a load. That one was a straight line, through the dock's wall.
- **A walker's own side of the way ends with the walk**: people keep up to 0.6 m to a side of it so that they do not
  go in file. Dropped at once, it makes everyone hop as they arrive: it fades over the first and last 3 m
  (`WALK_EDGE_M`).
- **Who rests on the ground sits on it**: with a ground clip and `on_ground` in the pool's entry (the character skill's
  pitfalls). Skywatch's porters sat at a chair's height, in the foot of a stair.
- **A walk graph knows a stair by its two ends** (Skywatch, 2026-12-25): the straight line between them is in the
  steps, beside a stair that winds, or through a rail. The builder notes each stair and bridge as it builds it
  (`walkways`); `skywatch/sw_ways.gd` lays their lines into the graph's edges once, and says what is under one who
  walks there (`climbs`: the character skill's pitfalls). A walk up a winding stair is longer for it.
- **Look at every way of the graph in the lanes people walk in**, not along its line only: the floor and a body's room
  at every 25 cm, in the middle and 60 cm to either side. 15 of the 20 ways on Skywatch's mesa went through steps, a
  wall or over a hole, and some 500 walks a day waded up to 1.65 m deep through the Orrery's steps (`_crown` in
  `tests/skywatch_stairs_test.gd`).
- **A place's spots are not its door** (Skywatch, 2026-12-26): a walk that ended at the place's node and then went
  straight to the bed took people through walls and up through the air to a bunk or an upper floor (a leg of 362 of the
  15,522 walks of a day). `skywatch/sw_inside.gd` holds the ways indoors: nodes by storey, joined by the stairs that
  are drawn, laid into the same graph and marked `inside`, so that nobody outside is led through a house. A walk ends
  beside the bed; one who gets up sets off from there (`out_of`).
- **The bed is taken at setting off, not on arrival** (`_take_bed`): the way there depends on which one it is. It stays
  taken while its owner is on the way, or a second one is sent to it. Look at every bed's side too: six cells of the
  caravanserai were bricked shut by its own court stairs; a bed without a way is given out last.
- **Doors for a town's people**: a kit's doors (`KratorKitDoors`) open for the player only. `krator/kit_door_people.gd`
  opens them for whoever walks: the host gives it, ten times a second, where each drawn person is and where its path will
  have it 2 m on (`_open_doors` in `sw_sim_layer.gd`). Take the point from the path, not from the way one faces: a corner
  just before a door hides it. It touches only doors it opened itself; tell it (`let_go`) when the host moves them all.
- **A ladder is legs of the walk too**: `skywatch/sw_ladder.gd` puts two after a walk to an upper bunk (up the rungs, over
  the foot of the bed), and first in one from there. A leg with `ladder` has its own time (`long`) and gives place, heading
  and step; the figure gets `climbs = {"rungs", "q", ...}` (`kchar_climb.gd` sets the feet) and `hands_on`. The ladder's
  measures stand once, in `sw_beds.gd`, for the builder and the climber.
- **A guard post by water**: the walk graph's node stood on the stream's bed, 3 m down. Put posts on ground a ray has
  found dry, and check the way there for walls (`skywatch_indoor_walks_test.gd` lets no place off).
- **A kit's fault that only the town meets**: the Jimjam caravanserai's court stairs brick up the cells behind them.
  `settlements/jimjam/godot/72p-jj-serai-porch.js` cuts its porch piers for the Godot kit alone (no page changes) and marks
  the piece (`marks` in the kit's `.glb.json`), so routes are laid through only when the model has the doorways.
  The `.glb` is git-ignored: rebuild with `python3 tools/kit_pack.py --export-glb jimjam`.
- **Standing people must not be placed anew** (Skywatch, 2026-12-26): one who stands sways round its `spot` and a pair
  has two spots of its own (`dyad`), and each change of those set people over at once: 121 jumps of up to 3 m in 36
  minutes, and 12 m where two came back to a place and their last talk there was still on record. Now the one walks up to the other
  (`from`, `t0`, `t1`), who is left stands on where it is (`_centre_for` moves the spot, not the person), a walk ends
  where the sway begins (`stands_from`), and setting off ends the pair. Look a second apart in a test, not a minute:
  the audit's minute hides all but the longest.
- **Lanes are for streets**: indoors 60 cm to a side is in the wall or off the stair, so they are nought there.
- **Lanes meet at the corners** (`SkywatchWays.sides`): put out to the side of each leg by itself, a walker hops at
  every corner.
- **Who walks and is drawn is placed every frame** (`_walk_drawn`), the others ten times a second. A test that gives
  `_evaluate_all_poses` a time of its own sets `sim_minute` to it too: else its walkers are drawn where the town's
  clock has them.

## 3. Containers
- **Unit caps never checked**: Longsong's depots counted units against a cap nobody tested (refectory 712 of 600). A
  store's room is its drawn pieces' holding in kg and m3, checked at every put.
- **Guessed holdings**: a fill share of the catalog box at 1100 kg/m3 is a guess (Longsong and Esper both started
  so). Read `cargo_amounts.json`, then `BASE_CONTAINER_SPECS` by `cat_proto`; add hand rules for new pieces. Esper
  added generic sack 0.065 m3 / 60 kg, storage jar 0.05 / 60, hay rack 0.66 / 120, barrel rack 0.66 / 720; the bin
  (0.64 / 480) and larder (0.30 / 220) come from the specs. The audit's `I4 holding assumed` catches the rest.
- **Kit geometry that is a store**: the Dasri granary's clay bins and the silos' towers. Sacks laid there were hidden
  inside the bins, or under the silos' deck. Count the bins as bulk room for their goods (`KIT_BULK`, sized off a
  GPU shot), keep their compartment apart in `room_for`, and lay no sacks there.
- **Shots of stores**: building colliders are solid boxes, so a ray finds the roof, not an upper floor. Frame the
  camera from the kit's `lighting.interiorBox` and `habY0`, and shoot at noon.
- **Circular preloads**: `es_interiors.gd` and `es_goods.gd` preload each other. Use `load()` in one of them and read
  its constants with `get_script_constant_map()`.

## 4. Carriers
- **The hand-over from afar (I2)**: farmers took from a field's heap where they stood, 13 m off. Send them to the sacks
  (FETCH at the field).
- **Farm loads**: carry the crop in by the basket (10 kg) whenever one is picked and at the shift's end, not once at
  dusk.
- **Porters idle while shelves empty**: a porter with no job rechecks every 10 minutes. The plan opens as many 60 kg
  loads as fill the shelf, below 75% of its keep.
- **Keeps scaled to use**: a food shop keeps a day's custom (160 kg), a works four hours of its inputs, both capped at
  a third of the room. A keep of 40 kg emptied by noon.
- **Carts on steps**: drop stair edges from the carts' graph, and draw ramps where terraces join only by steps.
- **Carts through buildings**: a route through a midpoint crosses buildings (Longsong, still open). Route on the open
  ground's graph.
- **Caravans over their camels**: load to `cap_kg` and `cap_m3` and land only what the serai's containers take.
- **All the idle carts sent for one load** (Skywatch, 2026-12-27): two trips in three found nothing, and 19 carts stood at
  one dock. What a cart is on its way to fetch is spoken for, and so is the room where it brings it, the shelves that other
  goods on their way will take included.
- **Goods carted to and fro**: two stores that are each a source for the other's want pass a load between them all day.
  Leave what is gathered for a caravan in town, or for the porters.
- **Bays without an end**: a row of bays ran on through the river, and the porters after it. Give each depot a number of
  bays, all on dry, level ground and clear of the next, and send a cart only where one is free at both ends.
- **A caravan that trades in parts** lands only what it came to sell, never what it bought at the part before.

## 5. Money
- **A float treasury**: Longsong's treasury was a float outside any books. Put every coin on KMoney accounts and pay
  at each hand-over; `check()` gives the M1 residual.
- **Wages that empty the treasury**: pay `min(wage, (treasury - reserve) / workers)` with a reserve (60), and keep
  only a float (20) in each till, the rest paid as dues. The wage read 0.3 until the stores could hold the town's
  goods; it is 1.86-2.50 now.
- **Caravans' money**: open a road account when a caravan arrives and burn it when it leaves, so the town's books
  close.

## 6. The economy bounded stores expose (trace, do not guess)
Each of these hid behind unbounded stores and showed as hunger or empty shops on the first audit run:
- **The fields grew half what the town ate**: Esper's field yields rose (dates 4, grain 5 kg an hour).
- **People woke hungry before the shops opened**: a household errand stocks up (two days' food) while the shops are
  open.
- **An errand that buys nothing must not dole**: it goes home with nothing, and nobody counts it hungry.
- **The dole**: draw from any place holding food, nearest first with stores favoured; try a second place before
  counting someone hungry.
- **Split shifts halve a works**: `_work_window` gives early workers 3-9 and late 9-13, so only `posts / 2` work at a
  time. The bakery made at most 170 kg against 280 eaten; posts doubled to 8.
- **The governor's position must leave out field heaps**: counted, they held the gardens at the governor's floor
  while the stores stood empty.
- **The opening stock**: a large starting stock makes the governor run a works low for a day or two. Read
  `gov_k` before calling it a fault.
- **T1 needs stock**: the player's test purchase must buy whatever food the market has (dates first).

## 7. Tests and their data
- **Kit packs**: the town tests fail their massing, interiors, bunks, furnished rooms and seats checks in a worktree
  without `godot/data/kits/<kit>.glb` and its `.glb.json`. Hard-link both from a checkout that has them (Esper: dasri,
  iziz-vernacular, yuni, tents, desert-nomads).
- **The town test's numbers move**: porters taken from the adults cut the militia (Esper's share is now one in seven);
  farmers carrying baskets in moved the raid's take, so it is measured at the gate's shut.
- **Log noise**: LFS-pointer texture errors fill the headless logs; grep for PASS, FAIL, SCRIPT ERROR and Parse Error.
- **Probes**: put them in `godot/tests/_probe/` and delete them before committing.
- **A probe reads the scene before it has loaded**: a scene's sim can be null for hundreds of frames; wait for it
  (`if ms == null: return false`) or the probe errors every frame and fills the disk with its log.
- **A packed array in a Dictionary is a value**: `(d[k] as PackedInt32Array).append(x)` appends to a copy and `d[k]`
  stays empty. Read it, append, store it back. Longsong's walk-graph grid was empty this way: every walk went from
  node 0 in a straight line, and only the drawn pace showed it. Check a spatial grid with one lookup of a point on a node.
- **A fast walk hides a broken route**: at 72 m a minute a straight line through a wall finishes in two minutes. Audit
  walk lengths (how many walks end, their median) when moving a town to the drawn pace, not only the share.
- **A full house's crowd cost** (the Thunderdome, 2026-12-17): 246 `KratorSimCrowd` figures cost about 50 ms a frame in
  `step_external_pool` (CPU-bound; the arena's own binding 2 ms). LOD settings measured: mid 7, far 12, pose share 16 m
  (10.5 m was slower). Measure the pool's step apart from your own binding before tuning.

## 8. What a citizen does and holds
- **The crowd plays it, the sim names it** (2026-12-24): each frame the embodiment writes `e["doing"]` beside `world_pos` and `moving`,
  from the town's `DOING` table through `KratorSimCrowd.doing_of` (an act by its name; WORK by the person's role, the place's key or its
  kind), for somebody who has arrived and has no seat, and `{}` for everybody else. The clips and props are the activity's in
  `data/characters/activities.json`. Name the work done there (FARM, MINE, LOAD), not WORK, which has one set of tools for a
  whole people, whatever the place (the islanders': a war paddle).
- **A new act or workplace needs its line in `DOING`**, or people stand idle at it: `tests/character/town_doings_test.gd -- <town>` names
  what is missing. Set `will_do` to the table's values, so that no prop is read from disk while somebody is watching.
- **HAUL, CARRY, PORTER, DELIVER, FETCH_WATER, PATROL and HERD are all walks**: nobody who stands is given one (`WALKS` in
  `krator/sim_crowd.gd`), so there they stand idle with its props. At a stop name what is done there: LOAD, STORE, WATER, SENTRY.
- **A stop of a scripted crowd names an activity too** (2026-12-27; `KratorSimCrowd._wp`): any of activities.json, in either case, so
  `idle` and `market` are the table's IDLE and MARKET (a shopper's, an alias of BUY); IDLE lists every idle there is, and the crowd's
  idlers leave out the five that are a fighter's stance (`STANCES`). `observe`, `fire` and `monk` are words of the crowd's own
  (`ACT_POOLS`). A stop that names nothing leaves it to the spec's `role_act`. The clip and the props hold as long as the person stays.
- **A chair's clip is sat on the ground where the crowd knows of no seat** (`KCharGround.of_chair`: `read` is `sit_floor_read`): for the
  bench's height a stop or a `doing` says `"furniture": "bench"`. `tests/character/crowd_table_test.gd` goes through the whole table on open
  ground; an activity whose clips are all walks, or need a mount or an oar, goes in its `STANDS`.
- **Give out the bodies with `keep_bodies`**, not by rank: with the nearest first in slot 0, every body changes its person when somebody
  walks past.
- **Loads in walkers' hands**: `carry_props` and `e["carry"]` (Esper). A load keeps its hand whatever the person does: the activity's
  tool is in the other, and a clip that needs the loaded hand, or throws it over the head (`ARMS_UP`), is passed over: nobody drinks
  out of the basket.
- **A seed for each body.** It decides the clip, its timing, the hair and the colouring. Take it from the list's own length: `sd += 37`
  inside the lambda that made Esper's and Battered Port's specs added to the lambda's copy of `sd`, so a whole town had one seed and
  stretched in step.
- **Turn them to what they do it at** (2026-12-25, `krator/sim/town/ktown_facing.gd`): a heading drawn from the person's seed has a seller
  with their back to the stall. A new kind of place needs its line in `FACING` (what there is to look at, in the lot's frame, by the lot's key
  or the place's kind), or people look to its middle; the way itself is worked out once, in `_assign` (`c["face"]`). Whom they are with comes
  first in what is done together (talk, play, rest, meals), and at a market the buyer for the seller and the seller for the buyer. In the loop,
  a standing body goes to `facing.stand`, and `facing.turn` is called before `step_external_pool`: do not write `e["yaw"]` for it, or it jumps
  round, and never comes round to a player who talks to it.
- **A spot for each** (2026-12-25, `krator/sim/town/ktown_spots.gd`): `spots[seed % 6]` had up to 769 of Erewhon's people on six points of its square.
  Claim one in `_assign`, and send nobody to a place without room. Lay the spots by hand round what is drawn there: those of the work first, then
  rounds of three to five, who face one another by themselves. Check each in the scene (`tests/erewhon_test.gd`): a ray finds the floor, a body
  touches nothing, the player gets there on foot. A piece's foot is not its deck (the harbour quay's lies 0.28 m under it, the small quay's 1.15 m
  over): measure the drawn mesh.
- **Needs that fall in step** send the whole town to one place in one hour and leave it empty the next: start each person's at a number of their own,
  and let nobody miss company in their sleep.

## 9. Loj Twenny (2026-12-13)
- **Meters too slow for C9**: C9 counts a meal as `needs.eat` rising more than 0.2 in a minute, so the meter must climb
  20 points between meals. The JS meters ran on a slowed clock (`TIMESCALE` 6); taken as game-hour rates (eat 3 an hour,
  sleep filling 1) a pail 5.5 h after breakfast lifted it 0.10-0.15 and never counted. Set rates for the clock the town
  runs on (Loj Twenny: eat 4.5 an hour), and trace one person (`--trace=<id>`) before tuning anything else.
- **A runner named for a round that does not fit**: naming the household's errand runner (and blocking the others for
  two days) before testing that the round fits the free hours starved the west-siding homes (276 hungry meals). Name the
  runner only for a round that fits; else send the scarcer half alone.
- **The bag full before the cistern**: food bought up to the carry limit left 8 kg for water. Keep room for the water
  when the round goes on to the cistern.
- **Meetings eat meals**: a meeting over supper took a turn's supper; the walk home put them past it. Eat a missed meal
  at home on return (keyed on the last attempt, so an empty pantry does not loop), and leave the turn at work (and the
  turn about to go down) at work.
- **A commute longer than breakfast**: an n1 Fixer's walk to the shop is 90 minutes; the lead-time logic jumped the EAT
  block. Move breakfast earlier by each worker's own commute.
- **C6a's limit from the plan**: at the drawn pace the longest walk between two places (the vein to the hall, 498 m)
  is 156-171 game minutes. Compute the limit from the plan (`longest_walk()`), never a fixed 90.
- **Half a day judged whole**: the scene opens at noon, so day 0 has one meal; judge C7 and C9 on whole days only.
- **A census cut to fit the beds**: when berths run out, lay drawn beds (Tungang mat beds on the family's floor), never
  shrink the town (the owner, 2026-12-12).
- **`--path .` from PowerShell**: a background PowerShell job starts in the repo root; give Godot the project's absolute
  path. Machine rule (2026-12-12): start a headless run only with at most one other Godot job and 4 GB RAM free; GPU shots
  alone.
- **Vertex colours off at runtime**: `GLTFDocument.generate_scene` at runtime leaves `vertex_color_use_as_albedo` off even
  when the mesh carries COLOR_0, so a page exported with three's vertexColors draws in its bare textures (Loj Twenny's hut
  white, its steel light). Turn the flag on per material whose surfaces carry colours (linear: `vertex_color_is_srgb` false).
- **A test that returns early from `_process` loops**: an error before `quit()` ends `_process` and the next frame runs it
  again, forever (loj_twenny_unrest_test, 50 minutes of errors). Guard with a frame counter so the body runs once. Config
  dicts from a `const` are read-only: `duplicate(true)` before editing one in a test.
- **Overlaps cured by moving the vehicle**: Skywatch's headway pass threw any cart that came within 6 m of another to a free
  spot, every frame: 1,150 jumps in 50 minutes, up to 24 m, and it hid the layout faults under it (a caravan parked across
  the freight apron's only way in, two shops' bays on one spot, bays running down a hill). A vehicle's place is a pure
  function of its way and the time; traffic only makes it wait (its times are put later by what it waits). Judge nearness by
  the vehicles' shapes (their middle lines, the beast included), not by their centres: a point rule stopped carts a third of the time.
- **Carts that wait need rules for crossings**: with only "stop before what is near", carts that turn stop each other inside
  a crossing and a caravan's gap fills with carts that block it. Nobody enters a crossing that another crosses the other way
  or turns on, a caravan's road ahead counts as taken, a yard with one way in takes one vehicle at a time, and who is bound
  for it waits before the last crossing, not on it. Of two rules that let one go first, both must name the same one.
- **"The same task goes on" is not "it stands where it stood"**: a porter that had stood by the one it carried with took up
  the same work alone, and was back on its own spot 11 m off at once. Compare the place with the spot and walk if they differ.
- **Vehicles that turn on the spot**: Skywatch's carts and wagons followed their way's points and took each new heading at
  once, or eased it while they stood: 1,161 turns in a test's morning and afternoon, up to 180 degrees. Heading is not a thing to ease: build
  the whole way as a line that can be driven (`godot/skywatch/sw_tracks.gd`: arc, straight, arc out of and into a bay, rounded
  corners, a reverse at half pace where there is no room to turn) with position and heading per metre, and read the pose off it.
  Test heading change against metres driven. Turning takes room, so the layout has to give it: an aisle between bays, bays
  off the crossings, a cap on each closed-in yard.
- **A long row of bays runs off its road**: bays numbered on without end put carts beyond the last road node, and the way to
  them went straight through a rock arch, houses and a canal with no bridge. Check every leg of a way that is far longer than the road's
  node spacing, and every pose against the solid bodies and the tree trunks (trees have no collision body here).
- **A road in the way-finding graph is not a road on the ground**: Skywatch's north trail was three nodes with straight lines between
  them, so caravans drove 2 m deep through a stream and into the foot of a hill; and carts keeping 1.35 m to the right of the
  nodes' line went through a gate pier. Sweep the whole way of every vehicle, in its own lane and with the people who walk
  beside it, as a box against the solid bodies and the water, then lay the road (and its bridge) where the way is. Keep the clearing for a new road
  out of the mask that scattered trees are drawn against by lot, or every tree on the map moves. When a lane shifts, look at the
  waiting too: parked carts 10 cm short of the clearance the rules ask for stopped every wagon that passed.

## 10. What people stand on (Battered Port, Erewhon; 2026-12-25)
- **`height_at` is the bare ground**, and decks, plinths and streets lie over it; past a shore it is the bed. Seated by it, 3771 of
  the 6784 standing places of a day in Battered Port and 720 of 1869 in Erewhon were off by more than a hand's width, up to the
  chest and the waist. Take the height from `krator/sim/town/ktown_footing.gd` and set `exact_y`: within 48 m the crowd puts its own
  height under anybody without it. The check is `tests/character/town_footing_test.gd -- <town>`.
- **First ask whether the height is wrong or the place.** Erewhon's waterside places had their spots and their doors 2 m past the
  front of their lots, in the lake, where no height is right. `footing.stands(q)` tells. The nearest good place to a point in the
  water may be a moored boat: put a landing's people in a row on its deck.
- **Look at the town as it opens, too.** `--shot-batch` holds the clock there, and in Erewhon everybody then stands at a door. The
  first check looked only at people who had arrived somewhere: it passed, and the pictures still showed people in the lake.
- **A place that cannot be used must not use up the search.** With bad spots counted as tries, the 443 people at a market ran past
  its end and took its first spot together: count the pairs on one spot before and after (C11).
- **Headless, a MultiMesh keeps no instances.** Read the kit pieces from `town.city.protos["<kit>:<key>#<v>"].surfaces[i].arrays`,
  one for each lot of `_plan_lots()`. The mesh of a MeshInstance3D can be read back.
- **A face over the head is not always a wall's.** Eaves and awnings are one sheet, and some pieces have no back. Whether a point is
  in the stone is the winding number of the piece's triangles (the test), or the count of faces along a few level lines
  (`Solid.holds`).
- **A lake lies under every deck, a basin's water does not**: the kit's quays and villas carry basins of their own, metres over the
  sea.
- **The straight line from a door to the nearest street node goes through what stands between.** 2.3 in 100 walking steps of the port
  were inside a kiln, a wall or a basin, or on the harbour's bed. Find the ways on the town as it is built (`footing.way`), bake them
  (`godot/tools/bake_battered_port_legs.gd`), and test every one (`tests/battered_port_ways_test.gd`).
- **Every place people sleep in needs a doorstep, not only the houses**: 550 of the port's live on farms, quays and landings, whose
  standing places are out of doors, and rose from bed to walk out through the wall. Nobody is seen between bed and doorstep.
- **Check a baked way in the numbers the game reads back.** At the edge of a wall the last rounding decides: the bake passed ways that
  the test then failed. For the same reason count faces with care: where two solids stand flush a line meets only one of the two
  faces that lie at one place.
- **Look at more than one day.** The check's own day was clean while four days on somebody walked through a fish landing. A scratch
  copy of the test that first lets some days pass finds these.
- **A ride is part of the way.** The port's hoists joined the streets at a point under their platforms: riders came up through the
  planks and were carried through a rib of rock and a parapet that stood on the rails. Join a lift at the deck people can walk onto,
  give the ride the heights of its bed, and test it metre by metre like a street.
- **A check and its helper must read the drawn faces at the same spot.** 2 mm apart they differ by a whole riser at the edge of every
  step, and a check that lets nobody be off then fails by chance.
- **Think of everything that moves and everything that is solid.** The port's carters had a route code of their own that cut through
  yards and winding houses, and the sim's test saw it only on a day when a cart went there: send carts by the ways people walk, the
  carter in front, and check every such way. The footing knows only what the town was built of: keep the trees and rocks planted
  after it off the ways (`battered_port/bp_flora.gd`), and give it the collider of a model that is an open frame.

## 11. Carts that are drawn (Battered Port, 2026-12-27)
- **A cart is larger than its point.** Where their middle was well clear the port's carts cut into walls: with the tail as they were
  turned about, with the shafts as these were laid down. Walk the cart as it is drawn over every way, standing and turning too
  (`battered_port/bp_ships.gd` `walk_cart`, `cart_cuts`; the test and the bake both use them), and give the bake 10 cm to spare,
  measured level and off the ground: a stop with nothing to spare passes at one step length and fails at the next.
- **Water is not solid, and a wheel reaches lower than its hub.** `across` finds no basin, and the lines began at the hubs: a wheel stood
  in a granary's basin while every test passed, and a picture of that stop showed it. Look at the lower half of each rim too (`dry_at`).
- **Carts that stand count too.** The headway check looks only at those on their way, while carts stood in one another at the
  stores (13,300 times in the 43,000 moments of a day that were looked at). Plan a trip whole, with its waiting in the cart's own
  bay (`_cart_trip`).
- **Take the hands from the figure.** Between the fists is `_grip_t` on the hand bones in the clip that is played, not the wrist, and a
  man's are 10 cm higher than a woman's: read them each frame, and let the shafts end there.
- **Packed arrays are shared, also by `Array.duplicate()`.** Moving the vertices of one part of a model moved them in the pack's own
  mesh, and half of the cart was drawn a second time on its wheel. `duplicate()` the packed array itself, and check that the
  parts together are the model.
- **The bed is not the ground, nor is the ground level across**: seat each wheel by `floor_at` under its own rim (`KWheeled`'s "lean"),
  or it sinks into kerbs and hangs over the verge.
