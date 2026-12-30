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
- **I3 timing**: a citizen's act is completed a step after they reach the place. Record `last_done = [act, place,
  clock]` and accept the use within 1.5 minutes.
- **Stacked people (C11)**:
  - the square's slot cap (400) overflowed: raise it (4000);
  - the ring of hand-over spots round a door overflowed at 64. Use rings: an arc of 8 at 1.3 m, 0.56 rad apart, then
    rings 1.1 m apart with 8 x (ring + 1) slots, up to 600;
  - name the stacked pairs in the audit (`_who_stacked`) so the cause is visible.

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

## 8. Open
- Loads in walkers' hands: `krator/sim_crowd.gd` sets a figure's held prop once, when the figure is made; the sack and
  basket props exist in `data/characters/pieces/props/` (`basket`, `car_corded_burlap_bale_sack`).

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

## 10. The RECONCILE steps and the town audits (2026-12-17, steps 4-6 and the open issues)
- **Stubbed data reads as a result**: a worktree whose `godot/data` files are LFS pointers (or were swapped to pointers by
  another session) still runs some towns, on wrong ground: step 6's Skywatch I2 read 4 on stubbed data and 6 on the real.
  Longsong's and Battered Port's sims do not start at all. Before any before/after audit, `git lfs pull --include=
  "godot/data/oidong-valley/**,godot/data/battered-port/**"` (and the town's own folder), and run before and after on the
  same data. Bug elsewhere: every audit run in a fresh worktree.
- **Routed walks expose what a snap hid** (Girder, step 5): with people snapped to their beds, beds dealt across a whole
  region put 1,452 people 900-1,800 walk-metres from work, and a timer that swapped a worker between two spots meant a
  long haul never arrived. When a town moves to `ktown_walk`, re-check the bed deal by walk distance and every timer that
  re-targets a walker mid-way (turn only on arrival). Where else: Pinnacle Rock (runs Girder's code, routed walks off
  until its graph is checked), Mav's Refuge.
- **A lift in the route search**: a lift costs less than its height in walk-metres, so A* with a height heuristic never
  takes it; `ktown_walk`'s `h_flat` option drops the height from the heuristic. Cost a ride as half the cage's round trip
  (the wait) plus the climb at the drawn cage's speed.
- **The walking share by what for**: report it by act (Battered Port's and Esper's adapters print "walking by what for")
  before tuning anything. Battered Port's 18.5% was a third walks to company (each citizen climbing to a venue every 5.5
  hours); company kept at a household meal or evening and at a shift (`SOCIAL_KEPT` 0.3) took it to 11.2%. Making a far
  visit longer only moved it to 17.3% and kept workers off their posts (C7). Esper's is the commute (WORK 6.4%, of
  which 5.0% leaves home after packing the meal, and the walk home is its RELAX 3.0%): jobs already go to the nearest
  field by the lanes, but the fields are outside the walls. Packing the meal from 10 minutes' walk (`PACK_OVER_MIN`, as
  `REST_AT_WORK_MIN`; was 25) took 16.2% to 15.0%, still a hair over: what is left is the walk out to the fields, a
  design question (field huts, or a limit that credits it), not a bug. The adapter prints "walks to work, from".
- **A hand-over through a store that holds nothing**: two carriers passing a good through a store that is empty at the
  moment is still a hand-over through it. The runner's `_through_store` asks only that a store stand within reach of
  both, and an adapter's `holders` reports a place with containers even when its stock is empty (I2 counted one).
- **Carts parked on one point** (C11): six carts stopping at the same door stand stacked. Give each cart its own stand
  off the door (Battered Port's `CART_STANDS`, applied to the boarding and the drop leg).
- **The sim's lot height is not the drawn one**: Erewhon's laid lots carry the ground under the lot's middle; the town
  draws each building on its footing (`_foot_y`), up to 2.8 m apart on a slope, so store pieces seated by the sim stood
  under a teahouse's floor. Take the y from the town's `_plan_lots`, as the drawing does. Where else: any town whose sim
  reads `laid.lots` and whose drawing re-foots them (the Esper family).
- **Store pieces in the furnishing's room**: XaFurnish furnishes a walkable building (XaRooms) by its plan's rooms, not
  the kit's interior box, which runs over courts and into walls. Lay store pieces in the ground floor's open room that
  holds most of the furniture, off its flights and door swings (`er_goods.gd` `_plan_room_box`).
- **Drawing store pieces**: a MultiMesh spread over a town is culled by its middle's distance (`visibility_range_end` 60):
  Battered Port's pieces were invisible in every shot. Group per piece and 48 m cell. Seat an outdoor piece on
  `height_at` (quay barrels were 2 m under the deck). The headless renderer keeps no MultiMesh transforms (every
  instance reads the origin): probe them in a non-headless run. Judge placement only from GPU shots with the eye inside
  the room (`tests/sim/store_pieces_shots.gd`, which also prints each lot's room data); two Erewhon buildings misplace
  their own furniture (the citadel treasurer's floats, teahouse 17's is under its floor), not only the store pieces.
- **Two sessions on one task**: a sub-session started for Girder's walk duplicated the parent's in-flight edits and
  stopped one of its queued jobs. Brief a sub-session with what the parent is doing itself, and keep one writer per file.

## 11. Step 7: towns onto the shared chain, book and act table (2026-12-17 to 12-21)
- **Shorter shared act times raise the walking share**: on `KGamePace.ACT_MIN` people leave a venue sooner, so they
  walk more (Skywatch 14.4% went to 15.2%). Keep them where they are for the next round of company, rest or
  reflection (a venue-stay rule) and stop the ping-pong near bedtime (home before bedtime, stay in if home): a town's
  own rule, never an override of a shared minute.
- **A store meal eases thirst**: more meals mean fewer drink acts, and C9 counts acts. A night worker fed from the
  store went a day without a drink; Skywatch gives a cup on waking. Read C9 by act before tuning the meal.
- **Straight-line distance lies on a coast or a cliff**: Valapo's porter walked 1.3 km round an inlet for a load 400 m
  off; Loj's claim weighed the line, not the walk. Post and claim by the route's minutes (Kautoa: `COMMUTE_ROUTE_M`
  900 m by the streets; Loj passes `door_of` walk minutes). Pinnacle's walkers climb its mesa straight until its path
  graph is checked (walking 41%).
- **A ring of standing spots runs past the audit's reach**: one row of six slots let a crowded shop's queue reach 13 m
  (an I2 hand-over over 12 m); three rows of six fixed it (Erewhon).
- **Missing kit packs read as sim faults**: Loj without its furniture pack laid no children's mats (143 people, not
  166); Erewhon without `xanadu.glb` failed beds and furnishing; Kautoa needs `islanders.glb` and `ringsea.glb`. Before
  any before/after audit, pull the town's LFS data and link the git-ignored packs from a full checkout, and take the
  baseline on the same data.
- **Exports in the I3 check**: a hull casting off leaves `holders()` in the minute it is booked exported, so anyone
  eating that good then reads "used remote". Until the runner allows for the exported delta (7c item 20), read I3's
  lines before calling a town's goods broken.
- **GDScript and shells**: a Dictionary's `has` is not a Callable (wrap it in a method); PowerShell 5.1 `>` writes
  UTF-16 (use `cmd /c "git show ... > file"` for byte copies); checking base files out over uncommitted work is
  refused: commit first, then `git checkout <base> -- files` for the before-run and `git checkout HEAD -- files` back.
- **The lanes**: with eight sessions the arc queue held runs 30-60 minutes. Chain the baseline, the edit swap and the
  after-run in one lane hold, and use `--lane auto` for headless runs. A queued `bash` resolves to WSL's on this
  machine (no Linux installed): queue PowerShell jobs.
- **Merging the 7b branches**: every town appended its entry after the same 7a paragraph of RECONCILE.md, so each
  merge clashes there; keep both sides. Town files do not overlap.
- **Upkeep drawn from every store is goods used where nobody is** (I3, Girder 16 -> 3, Pinnacle 110 -> 42): owe
  tool wear, feed, clothes and ale to the town and pay them only from a workshop store with a worker within 30 m.
  Hand out a household's beds together near its members' workplaces (`KTownPlaces.bed_take_near`), not in list
  order, or walking climbs.
- **A missing kit pack or LFS placeholder looks like a failing test**: Pinnacle's lamp windows read `windows=0`
  without the Beast Riders pack (`godot/data/kits/*.glb`, git-ignored), and `oidong_test`'s kit-materials check fails
  on pointer textures. Print the count a check depends on, and run the base code in the same checkout before
  calling a failure new.
- **`KTownRota.sched_of` assumes a 7-day week**: Longsong's roles with weeks of other lengths keep the host's own
  `_sched_act`. Longsong's price average is not `KTownMoney.ema_prices`; moving it changes every price.
- **A nav test can stall waiting on the navigation map inside a batch** the lane watchdog then kills; rerun it alone
  before treating it as broken. Each two-day audit round costs one to two hours in the queue: make a probe print
  every example line in one run instead of rerunning to see more.
- **Seats handed out mid-walk** (Erewhon C1, 275 jumps): moving a walker's path end to a seat without retiming the
  walk snaps the last stretch. Restart the walk from where they stand. A sitter's house seats count as set-down
  spots for its pantry (I2), and stacked-pair checks skip sitters on different floors.
- **Empty shots of a town sim**: a scene that starts with the clock stopped draws nobody at a seat; give each shot
  job `'clock_rate':80`. Drawing people at all needs the git-ignored character bodies and the LFS animation files.
- **Stacking from one exact point** (Mav's C11 33,438 -> 7,167): every socialiser on one venue point, or every eater
  on a store's point, counts as stacked pairs. Hand each a free spot (`KTownPlaces`) and give a crew its own yard.
- **People outside the sim's loops** (Mav's C8, C9): the 44 named NPCs were never fed and the 20 canopy porters had
  no bed record, so "sharing a bed" and missed meals were people no rule reached. List every person the audit sees
  and the rule that feeds and beds each; a bed record needs a drawn bed (Lease IV's bunkhouse replaced six undrawn).

## 12. A placed town's people on a mount that adds its parts over frames (2026-12-27, the merge of the open world's people)

- **Start the people from the last part's arrival, not the build's end.** The sim lists the town's wall bodies when it
  starts (`_tell_floors`); on a staged add most are not in the tree yet. `xa_erehwon_city_mount.gd` starts or wakes it in
  `_mounted`, which both the staged and the at-once path end in.
- **Clear the job before calling what may start another.** `_finish` ran `_mounted(nd, _job)` and then `_job = {}`: with the
  sim started inside `_mounted`, that wiped the sim's own job. Take the job into a local, clear the field, then call.
- **One owner for the wall cells.** The staged add's `_strip` splits the shape bodies itself; the at-once path needs
  `_in_cells`. A town dropped half in goes through `KLetGo` too, once its parts not yet added are freed.
- **"Take their file" can drop your lines.** Outside the conflict marks git had doubled three functions of `town_audit.gd`,
  so the whole file was taken from the branch, but that lost this side's Sanctum adapter. List the lines only your side has
  (`git diff HEAD <commit> -- <file>`, the `-` lines) before taking a file whole.
- **A frame limit on a machine out of memory fails on any part.** The city's drop read 416 ms on one small lamp mesh with
  under 1 GB free, 33 ms on the second drop of the same run, and passed on a re-run. Read which part it names, then re-run.
- **A full card is slow for good, not only while it is over** (2026-12-28, 8 GB RTX 5060). With Erehwon City's sixty figures at
  full size the open world used 7.5 GB by Godot's count: about 8 fps, still 8 with the figures hidden and then freed, 41 without
  them ever loaded; at 7.38 GB and under it never happened. So "hide it and time again" clears the guilty part. Look at the bus:
  `nvidia-smi dmon -s ut -d 5` (rxpci 0.3 GB/s as normal, up to 9 when textures spill) and Windows' counter
  `\GPU Process Memory(*)\Shared Usage`. Filling memory with textures nothing draws proves nothing: they are pushed out free.
- **Crowd figures are loaded through `glb_mips.gd` with a size cap** (`KCharFigure.LITE_TEX_PX`): mipmaps, 512 px, S3TC. 7.50 GB
  down to 7.14, and 22 fps with the people, 42 without. A new crowd loader should ask the same way. `KRATOR_CROWD_PACK=0` turns
  the packing off, to compare.
- **What sixty people cost after the 12-28 fixes** (`HANDOFF-GEMINI-PERF-2026-12-28.md` sections 4, 5): 27-30 fps with, 41 without; 5.5 ms the sim's tick, the
  rest 38 draws a person. The two bodies and their clothes take about 900 MB of system memory, which on a 15 GB machine pages.
- **The first figure of each body pays for the body.** `KCharFigure`'s table of which clothes hide which skin had 4.4 million entries built on the
  first use, 1.4-1.6 s a body. Build such a table with the mesh, packed, and warm a crowd with `KratorSimCrowd.prewarm(specs)` on a worker.

## 13. Who a citizen is, and which figure is theirs (2026-12-28, the owner: "bodies must be stable between npcs")

- **Never deal figures by distance rank.** Two people passing each other swap ranks, so they swap bodies. `KratorSimCrowd.deal(held, cands, slots)` lets a
  person keep a figure while near; a free figure goes to the nearest without one, and a taken one moves only to somebody 12 m nearer.
- **A figure is dressed as the person, not the person matched to a figure.** `stand_for(slots, look)` dresses one figure a frame at most (about 17 ms) and gives
  back only the slots already dressed. `entry["who"]` says whom: a slot whose `who` is another id is not drawn, so tests and fights skip it.
- **Everything about a person comes from `KPerson.of(town, citizen, parents, culture)`** (`krator/sim/town/kperson.gd`), seeded by `town:born`: name by the culture's
  rules, sex, age, people, build, height, temper, traits, habit, stats. Nothing is saved, and asking in another order gives the same person. A town needs `"born"` on each
  citizen, `person(ci)` and `_look_of(id)`.
- **Citizens no longer carry `"name"`** unless they are heroes. Ask `sim.person(ci)["name"]`.
- **Test it with a negative**: count how often dealing by rank would have swapped the same crowd (`tests/town_people_test.gd`). It shows nothing where everybody
  stands still, so put the eye where people pass each other.
- **Every town that draws people out of a pool is on it since 2026-12-29** (Girder, Mav's Refuge, Skywatch, Longsong's monastery, the bands and the Black Ninth came last). **Every
  branch merged is looked at for this**, and cured in the merge: grep it for `step_external_pool`; each call is given what `stand_for` returned, never the town's own slots.
- **A town that keeps its own way of dealing** (Girder's named and porters, Skywatch's crate teams) needs `stand_for` only, as long as nobody it holds loses his figure to one nearer.
- **The clothes are part of who somebody is.** A town whose citizens have no tier takes one by `KratorSimCrowd.tier_by_lot(who, people, body, tiers)`; the mask or disguise of one who
  changes clothes goes into the slot's id (`"id|people|tier|body"` in the Black Ninth), and the face stays.
- **What was in the figure's hand is the last one's**: `dress_as` empties it. A spec's own `"hold"` says what this one has.
- **`tests/town_bodies_test.gd -- --town=<town>`** asks the same without the town's names: the eye goes away and comes back, and whoever is seen again must look as he did.
