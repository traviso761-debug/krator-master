# Hub 01 — notes

Target `hub01` (`dist/hub01.html`), builder `buildHub01(scene,gx,gz,d)` in `src/8aq-hub01.js`, seed `reseed(12300+d)`
(claims 12300-12304; 0 and 1 are used; it was 12100 until 2026-12-07, which clashed with the Podium's 8aq3 and
failed the podium target's build). Intact at x = -2600, the present-day ruin at x = +2600 (`ROWS.hub01.s`).
Presets are derived from `HB_SITE`, which the builder fills (`91z-views.js`).

Hub 01 is the ruined arcology in the Stalker Peaks (`LORE.md` §4; `biomes/catch/PLAN.md` section 6c): no human has
reached it since the Cataclysm, it is run by a mad AI, and it is where the Stalkers come from. The owner asked for
it (2026-12-07) as **a tower recessed into an industrial pit, with extensions from the arcology into the
surrounding landscape: a combined mining and industrial facility**, with five references: a ruined rust-red HQ
tower with long halls and pipelines; a ringed pit with a tower and outbuildings on the plain; a dense industrial
tower rising out of a round pit; a grey plant with blue pipelines; a tower in a cracked pit with arms and trenches
across the ground and satellite domes.

## The form (from the builder)

| | |
|---|---|
| pit | rim r 430 m, 240 m deep, floor r 150; 8 benches of 30 m (face run 10, ledge 25); a spiral haul road, one 300 m ramp per bench |
| tower | podium r 112 on the floor; 12-sided core r 78 / 70 / 54 / 40 in four setbacks from -222 to +470; dome to +504; mast to +620 |
| blocks | ~50 works blocks hung on the core in four bands (19 in the pit), process columns on their roofs, four stacks to +600 |
| ties | 6 bridges (deck +10..+14, deep trusses, pipes) to gatehouses on the collar; 6 buttress legs to the second ledge; 2 low galleries to the third ledge |
| collar | 24 curved blocks (24 or 34 m) on the rim, r 426-460; a ring road at r 500-516 |
| east | conveyor gallery on trestles, 1 km, to the concentrator: crusher tower 78 m, mill hall 160 x 90, bays, 4 thickeners, 3 silos |
| north-east | three pipes on bents, 870 m, to the tank farm: six tanks r 18, two spheres, a bund |
| south-east | a trench 44 m wide, 26 m deep, 940 m long, girders across it, to a station of domes (main dome r 44 on a plinth r 112, four small domes, a ring of standing stones) |
| north | the road to the tunnel portal (the road to Yuni), cut into the valley wall where the ground first stands 34 m above the road |
| west | the road to Stair, to 1.7 km, with posts and a mile post carrying the mark |
| west, beside the Stair road | three barrel-vault hangars, 150 x 40 m, on an apron facing the pit |
| north-west | two headframes (62 m), the waste dump (12 m lifts, 50 m), the tailings pond (r 212) |

**The datum.** The kit's camera stops at y = 2 and the pit goes 240 m down, so the site stands on `HB_Y0` = 260:
the valley floor is y = 260 in the page. The target hides the kit's flat ground plane and the builder draws its own
ground: a valley running east-west, levelled round the works, ridges past |z| 1 600 m rising to ~1.3 km, snow
on the high and north-facing ground, the pit, trench, dump, pond and the cutting to the portal carved into it. The
ridges and the valley's roll are in world coordinates, so the two sites' tiles meet at x = 0 without a seam.

## Ruin (d = 1): the present

Most of it is wreck: a third of the tower's blocks gone (rubble on the setbacks and the podium), the crown open and
its mast down across the top setback, one bridge fallen into the pit in two pieces and one patchy, one stack fallen
outward across the benches to the rim and one broken short, a fifth of the collar gone, most of the pit's cladding
slumped off the rock with talus under every bare face, the gallery broken in two places, tanks and a dome holed, the
hangars' middle vault open, drifts against everything, the pond dried to a crust.

**But the works still run**, and the page shows it without saying it: one stack still smokes, the foundry pools on
the pit floor glow, cold cyan slits burn low on the core and on the blocks in the pit and round the broken crown,
where a cold light sits in the open top, and on the hangar apron stand the Stalkers: six triads (a harpooner and two
blades) in three ranks before the doors, standing, eye slits lit, all facing the pit, and a pair keeps the tunnel
portal. They are the `kits/mechs` models (`st_harpooner`, `st_blade`), built by `KratorMechs.build` from the bundle
`build.py` generates for this target only (`MECH_TARGETS`, `8ap9-mechs-bundle.js`, culture `stalker`), as the Catch
does. Without the bundle the builder falls back to plain white stand-in hulls. They are posed, not animated: the page
never calls `KratorMechs.update`.

## The robot hamlets (the mine set)

Three outlying mine nodes, run by machines, on the valley floor between the arms (`targets/hub01/8aq7-hub01-hamlet-plan.js`,
`8aq8-hub01-hamlet-draw.js`; the owner asked for "a more extensive mine set so Hub 01 can have a few robotic hamlets",
2026-12-07). Node A (north-east, between the gallery and the pipeline), Node B (east-south-east, between the gallery and
the trench), Node C (south-south-west, below the hangars): about 136, 97 and 159 robots in 34, 30 and 42 buildings.

- **They are `core/hamlet` villages** (`KHAMLET.village`), read in place by this target only (`build.py` `TARGET_READS`:
  core/space, core/city 33, core/hamlet 10, 20, 30; core/rand and core/tags through `TAGS_TARGETS`). The culture row
  `HB_BOTS` is passed as an object, so core/hamlet's table is untouched: a household is one robot, the houses are the
  docks (a charging rack of four crawlers, a garage of eight, a bay of sixteen, the overseer's dome), the shrine the AI's
  relay mast, the hall the control node, the store the fabricator, the food the power yard, the warehouse the ore bin.
- **The mine set** (`HB_MINESET`, a box per key): headframe with hoist house, adit in a spoil berm with rails and cars,
  crusher on legs with its incline conveyor, twin-bin loadout over a siding, tracked drill rig, ore bin with its pile,
  power yard, relay mast, control node, sawtooth fabricator, rack, garage, bay, overseer's dome. Robots: tracked ore
  haulers and four-legged crawlers, drawn from the kit's instanced boxes, in the docks, at the works and on the lanes.
- **The ground rule** is the builder's (`ok` in 8aq8): the flat ring 640-1660 m out, off every road it laid (`RAYS`),
  the arms' corridors and the kept works (`KEEP`). Every record, lane and robot is registered in `core/tags`
  (`KTAGS.hub01`, build `ancients-hub01`) before it is drawn; every draw comes from `core/rand` (one stream per record and
  state), so the hamlets move nothing else and both sites share one layout.
- **Ruined**, the nodes still run: rust, drifts, about a third of the docks and a few sheds fallen in, the relay masts
  standing with cold cyan eyes, the haulers still loaded.
- Views: Node A, Node B, Node C, In a node, Node A now, In a node now.

## The machines' economy (the sim layer)

A basic `core/simulation` economy for the present-day site (`targets/hub01/8aq9-hub01-sim.js`, the page side
`91y-hub01-sim-page.js`; the owner asked for "a basic version of the sim layer where the robots mine rare earths and
other materials to keep the facility maintained and (very slowly) replace their number", 2026-12-07). Nothing in
`core/simulation` was changed: Voth's stocks proof, `test-sim.js` and the baseline are untouched.

- **Who.** One faction (`hub01-ai`) and org (`hub01-machines`). Each node is a settlement with its own economy. The
  hub is a settlement too, with one depot. Every building record the draw kept becomes a place. Fallen docks give
  no berths and fallen works no posts. The roles are miner, crusher, hauler (a `SIM.cart`), fabber, overseer and
  keeper. Each node starts at 72% of its posts, with at least one overseer. The robots work three charging shifts.
- **The ore deposits** are `kits/resources` nodes (`RES_ORE`, `42r-res-ore.js`, read in place: `build.py` `TARGET_READS`),
  laid out by the plan (`HB_HAMLET_SPECS` `dep`, `HB_HAMLETS.deposits`): Node A rare earth (high grade); Node B tin
  (high) and copper (medium); Node C iron (medium) and rare earth (low). Each sits 30-35 m to one side of its ore
  body's centre, moved out until it is clear of the village's buildings, and is drawn as an outcrop in its kind's
  colour, sized by its grade, and registered in `core/tags` (class `feature`, kind `resource-node`). Each mine
  digs the nearest deposit in reach (`resSource`), at `T.mineRate` times its grade's yield (x0.5, x1, x2); a mine
  with none in reach stands idle. On the page: A 6 mines on its rare earth; B 2 on tin, 2 on copper; C 2 on iron,
  4 on rare earth.
- **The chain (tonnes).**
  - Ore: from the deposits above.
  - Crushing: ore to concentrate at 5:1 rare earths, 3:1 copper, 4:1 tin and 2:1 iron.
  - Fabrication: parts = 2 iron + 1 tin; cores = 2 rare earths + 1 copper; a robot = 30 parts + 6 cores and 30
    working days on the overseer's frame.
  - Ore bins are bounded (6 t, 12 t at the loadout). The mines stop when a node's bins are over 80% full.
- **Upkeep.** Each node draws parts every day. The hub draws rare earths, iron, copper and tin. Condition (0-1)
  rises when the day's upkeep is met and falls when it is not, and it scales the work (60% + 40% × condition).
  Haul routes run from each node to the hub depot, and two rings run between the nodes.
- **Lives.** Each robot gets a working life of 2000-4000 days from a `core/rand` hash. A worn-out robot leaves.
  A new one is commissioned into a free berth: the overseer's post first, then the role furthest under strength.
  If a node has lost its overseer, its next frame finishes at once, so the node can rebuild one.
- **Level.** Every settlement is abstract, so nothing is posed.
- **The drawn robots follow it.** The present site's robots are drawn into instanced sets of their own
  (`HB_LIVE[1]`, `liveMeshes` in 8aq8: each robot's parts kept in its own frame, `lodSkip`, dynamic matrices), not
  the kit's baked instances. Each node shows one drawn robot for each robot the sim counts, up to the 65, 52 and 65
  slots drawn, in a fixed hashed order: a new robot appears in the next slot, and a worn-out one leaves the last.
  The lane haulers shuttle their lanes while the clock runs. Five spare trucks drive the haul routes while their
  carriers are on the road (the routes' timers: `SIM.TRADE`), round the valley floor between the stops.
- **The worker robots** (`91x-hub01-workers.js`, [draw]) are `core/charactermodels`'s machine frame on the man's
  skeleton (`tools/robot.py`: `mod_robot_hub`, and on the present site the rusted `mod_robot_hub_ruin`). They stand
  in the docked crawlers' slots (idle) and in a row across the front of each intact works, facing it: 2 at a
  drill, 3-4 elsewhere; at the headframes, adits and drills they swing a pickaxe (`quarry_pick_face`, the QUARRY
  activity's), at the crusher, loadout and fabricator they work with a hammer (`ual_repair`, CRAFT's) (`WORKPOSE`
  in 8aq8, `POSES` in 91x). The present site's count still follows the sim (`_hbSim.drawn()`).
  - **Flip-book.** Each finish and pose is baked (`KCharCrowd.bake`) at 4 (idle) or 8 frames of its clip, one
    instanced set per frame; each robot steps through the frames at the clip's own speed from a hashed phase.
  - **Three tiers.** Every frame is baked twice: on the crowd bake's 5 cm grid (about 1,400 triangles) and on an 8 mm
    grid (about 6,100, nearly the frame's whole 6,600) for robots within 50 m of the camera (`NEAR`). The nearest
    12 within 32 m (`LIVE`) are live `KCharFigure`s, as Longsong draws its nearest people: the frame's textures and
    metal, the clip played through. A figure is dressed once per finish (two at a time, after the bakes) and handed
    from robot to robot as the eye moves, taking up the robot's prop, clip and phase; the baked tiers skip the
    robots the figures hold.
  - **The body left out.** The man's body under the frame (`Human.*`) is hidden while baking. A live figure keeps
    it out of sight, but the bake clusters every vertex, drawn or not, and on the 5 cm grid its skin turned the
    robots peach. (That clustering of undrawn vertices is a `KCharCrowd` matter for every crowd page.)
  - **Eyes.** The slits are baked again alone at 3 mm and merged in with a `glow` attribute, which the sets'
    material adds as emissive light (warm white intact, cyan in the ruin).
  - **Pieces.** build.py reads the charactermodels fragments in place (`KCHAR_TARGETS`, `KCHAR_FILES`) and writes
    sidecars beside the page (`dist/hub01-kchar/`, about 9.5 MB). `kchar_page.fragment` takes `props` (the pickaxe
    and hammer, their records in `HB_KCHAR.props`) and `clips` (the anims cut to the three clips: 13.2 MB to
    0.19 MB). They load 1.2 s after the page is up; the 80 sets bake in about 4 s (76 s on SwiftShader), and until
    then (or if they fail) the crawlers' boxes stand in and the workers at the works are not drawn. The page holds
    `window._hostPending` until the bakes are done, so verify's shots have the robots. `window._hbBots`: {ready,
    err, sets, shown, near, live, tris, ms}. The build needs `core/charactermodels/dist/pieces/mpfb_male/` (base, anims, the two
    mods) and `dist/pieces/props/` (pickaxe, hammer), all git-ignored, which a fresh worktree lacks.
- **On the page.** The panel at the bottom left shows the hub's and each node's condition, robots/berths, how far
  the next robot is along, stores, and how many robots were built and worn out. Speeds: pause, 1 min/s, 1 h/s
  (default) and 1 day/s. From the console, `_hbSim.run(days)` steps ahead and `_hbSim.report()` reads the state;
  `_hbSim.drawn()` gives the robots drawn per node and `_hbSim.trucks()` the trucks on the road. 120 days take
  about 1.5 s.
- **Test.** `node kits/ancients/targets/hub01/test-hub01-sim.js [days]` runs eleven checks: clean world checks;
  mining; rare earths won; the hub supplied; robots built, slowly; no node over its berths; every deposit has a
  mine on it; each mine digs at its deposit's grade; the books balance. Over 365 days: 51→58, 35→41 and 62→69
  robots, 11 built and 4-5 worn out per node, condition 1.0 everywhere.

## Views

Hub 01 (hero, from the north-west hillside) · Into the pit · The tower · The benches · The spiral road · The conveyor
gallery · The concentrator · The tank farm · The trench · The domes · The portal · The hangars · The mine · From
above · By night · Hub 01 now · The pit now · The fallen bridge · The broken crown · The hangars now · The portal now ·
The trench now · Ruin by night · Ruin from above.

## Known issues / not yet

- The ground under the works is levelled flat at the datum; buildings out on the arms sit on it with no aprons.
- The 56 Stalkers are skinned meshes outside the kit's instancing: ~270 draw calls and ~0.4 M triangles when the
  apron is in view (`Hub 01 now` 312 calls, under the 900 ceiling), and not counted in `hub01/1`'s budget line.
- Hub 01's mark (`TEX.hbMark`: a ring broken at the top, a stencilled 01, a bar under it) is **a proposal**, not
  taken from any lore or reference; it is on four tower faces, the gatehouses, the crusher tower, the portal lintel,
  the hangar doors and the Stair mile post. Swap the canvas drawing if the owner has the real mark.
- The arms' bearings follow `openworld/ancient-roads-draft.json`: the Hub 01 to Yuni road (880 km, 44 km in
  tunnel) leaves north, hence the portal on the north wall; the road to Stair leaves west. If the draft changes,
  change `AR` in the builder.
- The ground's vertex colours are written as sRGB and converted to linear (`pow 2.2`): three r128 here reads
  vertex colours as linear, and without the conversion the valley washed out pale. The fog is thinned
  (`scene.fog.density = .00012`, the views file) for the high, thin air.
- Checked only on SwiftShader (software GL): this checkout's `tools/harness.py` has no GPU lanes; a GPU pass on
  the arc or rtx lane is still owed.
- The trench is cut into a 16 m ground grid, so the ground behind its retaining walls is ragged; the walls and the
  coping deck hide it from every preset.
- No interiors. The hangars are shells with dark doors.
- The nodes' works stand 300-400 m out from their yards, toward the ore body (core/hamlet's `reach`), so a node reads
  as two clusters. The haulers and trucks are still box-built. Past 32 m the worker robots are baked to vertex colours
  on a Lambert (the frame's textures sampled at 64 px, no metal), stepping at 4-8 frames a clip; the switch to a
  live figure at 32 m can be seen as a small change of shade. A live figure costs about 6 draw calls (11 live: about
  150 calls at that camera). The robots stay outside `hub01/1`'s budget line (about 0.4 M triangles). Their headframes (40 m) are small beside the hub's own (62 m), on purpose.
- The lane haulers' shuttling is a picture, not the sim: the sim's own haulers are abstract carts with no path.
  The haul trucks cross the arms at ground level (over the trench, through the pipeline's line), and they are
  hidden while docked. Robots that move keep their `core/tags` records where they were drawn.
- The live robots are outside the kit's instance counts, so `hub01/1`'s budget line (336 k triangles) no longer
  includes them.
- Core carts unload without checking a warehouse's cap. The throttle and `land()` (into the store with room) work
  around this here. The fix in `core/simulation` is parked in `TODO.md`, "Ride along with the next all-builds
  rebuild": it changes every page that takes core/simulation.
- Deposits never run out (kits/resources's rule, for now).
- No player trade, and nothing leaves the valley: the hub only consumes its upkeep.
- New placement here draws from the kit's own seeded stream (`reseed`/`rng`), as every Ancients builder does, not
  from `core/rand`.
