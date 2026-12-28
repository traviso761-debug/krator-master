# krator/sim/town: the town rules for Godot settlements

The rules of `core/simulation` (the isle demo's sim), rewritten for a settlement that keeps its goods in real stores
and moves them on real carriers (`godot/krator/CARGO.md`). Skywatch runs on them first; Xanadu takes them next (the
owner, 2026-12-11: "Rewrite for skywatch; Xanadu will use containers and carriers"). These are not line-for-line twins
of the JS: each takes the JS rule and fits it to stores bounded by mass and volume, with the host settlement keeping
its own places, people and accounts (`krator/items/kmoney.gd`).

Every file is plain data and pure rules: none touches a node, none draws a random number. Each is a `preload`, with
no `class_name`.

| File | What | The JS it follows |
|---|---|---|
| `ktown_books.gd` | the goods books by the day (made, used, short, exported, imported, spoiled); reads a host's running totals | `77-sim-6-economy.js` E.day |
| `ktown_govern.gd` | the production governor: each workshop's rate from demand, cover and the supply line | `77-sim-6-govern.js` |
| `ktown_spoil.gd` | nightly spoilage, keeping by a preserver (salt), seasoning | `77-sim-6-govern.js` |
| `ktown_money.gd` | cost prices (labour and inputs), wages by the hour, scarcity prices from the governor's look, the markup level, spending that follows savings | `77-sim-6-money.js` M1, M2 |
| `ktown_rota.gd` | shifts, sleeping hours, days off, 24-hour role schedules with a week | `77-sim-0-core.js` SIM.sched, `77-sim-3-actors.js` schedOf |
| `ktown_abstract.gd` | a town nobody is watching: people, trades and stores as books, on all the rules above | `77-sim-7-lod.js` |
| `ktown_trade.gd` | a carrier between two abstract towns: loads the surplus, lands it where it is short | `77-sim-6-trade.js` |
| `ktown_needs.gd` | need meters with traits (eat, drink, sleep, company, wash, voice): pressure 0-100 rising by the hour, filled by acts, met by meals; mood modifiers that fade; happiness, its band, work efficiency, loyalty, a census by key | Loj Twenny `40-lt-sim.js` LTS.NEEDS |
| `ktown_unrest.gd` | a people's unrest at midnight from its happiness pool by key: stages (grumble, demand, strike, treason), demands for goods or a new ruler answered by the host, strikes, the moods that follow | Loj Twenny `40-lt-sim.js` unrest |
| `ktown_meetings.gd` | meetings on a calendar (the weekly loj meeting, the yearly Big Meeting): called ahead, sitting, hands counted, a cheer; `summon` a meeting out of the calendar (a steward's), `held_at` its record | Loj Twenny `40-lt-sim.js` meetings |
| `ktown_crisis.gd` | crises (blight, flood, fever): a kind of works' output cut for some days, the mood it costs | Loj Twenny PLAN.md 1.2, the blight |
| `ktown_caravan.gd` | how a caravan goes to and fro on its road: at either end it stops, its beasts turn round on the spot in two game minutes, and it goes back (`walk`, `yaw`); each swings through the bends over its own length (`at`); where they turn (`turn_spots`), which `block_routes` keeps clear. Girder, Mav's Refuge and Pinnacle Rock walk on it | those towns' sims |
| `ktown_facing.gd` | which way the people who stand about look: the nearest thing of the place (the host's `FACING` table, what is laid there), the rows of a field, or whom they are with; the drawn body comes round to it | Skywatch's `look_target`, no JS |
| `ktown_footing.gd` | what is underfoot, from what the town was built of (its ground's triangles, streets, masonry, kit pieces): the floor somebody stands on, whether a point is a good place to stand, the nearest that is, a walker's feet from frame to frame, whether one can walk straight from a point to another, the way on foot round what stands between | none |
| `ktown_places.gd` | places to stand, each for one person: beside the furniture, the stalls and the houses (`block`), 0.9 m from everybody else's, the nearest free one to where he wants to be (`stand`), to meet the others at or for when the refuge bell rings (`BELL`: that may lie where others meet or work, who are called away too); the named people's posts and the fronts of the seats are held first (`hold_posts`). Nobody gets a place in the way of the caravans and the porters, who stop for nobody, and a seat there is given up (`block_routes`, before `hold_posts`: the routes have to be known when the people get their places). And a way for everybody to go to and fro on at work (`give_work`), 4.2 m of floor next to his workplace that no other way crosses: `krator/kfloor.gd` says where there is a floor and no wall. What a builder draws besides the furniture (a rail, a column, a row of crops, a cliff's foot) it blocks itself, in the line beside it. A band's camp is blocked with the spot its beast is tied up at (`block_camp`), those of a campground all before the first band gets its places, and `perch` finds the room for a flyer nearest to a spot. Girder, Mav's Refuge and Pinnacle Rock meet and work on it | Esper's stand clash, `godot/esper/es_sim_layer.gd` |
| `ktown_spots.gd` | a spot of one's own at a place, so that no two people stand on one: claim the first free one from a number on, leave it, is there room; and the spots of people who stand in rounds and talk (Erewhon's `SPOTS`) | Esper's slot claim, no JS |

## Skywatch (`godot/skywatch/sw_sim_layer.gd`)

- `GOVERN`, `governor`, `books`: each hour the workshops' `per_hr` is set to their full rate times the governor's
  multiplier. `get_governed()` is its last look. Switch: `govern_enabled`.
- `SPOIL`: each midnight the stores' perishables rot (the households' larders keep theirs), booked in
  `ledger.spoiled`. Switch: `spoil_enabled`.
- Wages are paid for the hours worked (`WORK_DAY_H`). `get_cost_prices()` gives what each good costs to make.
- The shifts and days off are the rota's.
- `JIMJAM`: the Raja's seat as an abstract town. The royal caravan's load is drawn from its stores (what they do not
  hold it does not bring), and the almanacs it takes from Skywatch land there. `get_jimjam_report()`. Switch:
  `jimjam_enabled`.

## Loj Twenny (`godot/loj_twenny/lt_sim_layer.gd`)

The first host of the four people rules: `needs` (KTownNeeds, meals configured to meet the eat and drink meters),
`unrest` (KTownUnrest, its ruler demand answered by a steward chosen by show of hands, its goods demands by the gap
station on the next train), `meetings` (KTownMeetings: everyone but the children to the loj hall, on its benches by
KSeats), `crisis` (KTownCrisis: `start_crisis(kind, days)`, `start_blight(days)`). Test:
`tests/loj_twenny_sim_audit_test.gd`, `tests/sim/ktown_people_test.gd`.

## Battered Port and Erewhon: what people stand on (`ktown_footing.gd`)

A sim walks its people on the plan, and the height of the ground is not where their feet go: decks, plinths and streets
lie over it, and past a shore it is the bed. A town takes this in three steps:

- It is built with `laid_down = []` (`esper/es_town.gd` keeps its streets there; a town that lays more to walk on adds it
  with `_keep` or `_keep_model`, as `battered_port/bp_town.gd` does), and so is its ground, which keeps its streams there.
- Its sim makes `KTownFooting.new(town, ground)` once the town stands, and each frame writes
  `footing.feet(e, pos, yaw, moving, near)` as the y of a body's `world_pos`, with `exact_y` true. `near` is the height the
  sim has for somebody on a stair or in a cave, else NAN.
- Its standing places are tried with `footing.stands`, and moved with `footing.stand` where they fall in water or a wall.
  So are its doors: people set out from them, and are seen there as the town opens.
- Between a street and a door or a standing place there may be a wall, a basin or a kiln. `footing.way(from, to, near)` finds the
  way on foot from a point to the nearest of some others (tens of milliseconds, so a town looks its doors up ahead), and
  `footing.clear(a, b)` tells whether a straight line can be walked. Battered Port's are baked by
  `godot/tools/bake_battered_port_legs.gd` into `battered-port-legs.json`, with a doorstep for every place (people live on farms and
  quays too) and, where a crowd meets, as many standing places as come. Between bed and doorstep nobody is seen.

Tests: `godot --headless --path godot --script res://tests/character/town_footing_test.gd -- battered_port` (or erewhon), and
`tests/battered_port_ways_test.gd`: every street and every way that was looked up can be walked.

The player is a body and stands on colliders. A house has one box; a landing (a quay, a dock, a stage, a ghat) is walked on, so
it has its own drawn solids, by `krator/kit_solids.gd` (`KKitSolids`): the town calls `collide(body, at, proto)` for the lot in
`build_colliders` or `_lot_colliders`. A deck the kit draws no way up on to is given a flight of steps before the town is built
(`add_flight`, in `_strip_kit_folk`): it goes into the piece's own mesh, so it is drawn, the people walk on it, and it is solid.
Two ways past the colliders are the scene's own to close. Who comes down out of flight is put at the height of the ground, which
lies under a deck: the scene's `_place_walker` calls `KKitSolids.set_down`. And a player in a party (`esper.gd` `_make_party`) is
moved by the party, at its `ground_y`: the scene gives it the sim's `foot_y`, the floor its heroes and its fights have.

Test: `godot --headless --path godot --script res://tests/landing_walk_test.gd -- battered_port` (or erewhon). A landing laid
since is asked for there: give it its way from the shore in `WAYS`.

## For Xanadu, and the rest of the JS sim

Already here for a settlement to opt into: abstract towns (`ktown_abstract.gd`), trade between them
(`ktown_trade.gd`), keeping and seasoning (`ktown_spoil.gd`), the markup level and savings-led spending
(`ktown_money.gd`), and role schedules with a week (`ktown_rota.gd`).

Not yet rewritten (in `core/simulation` only): building on empty lots and upkeep, refugees, founding settlements,
hamlets, herding bands, seasons, decrees, pilgrims as a cohort, outlaws and raids, the thieves' guild, expeditions,
merchant houses. Each will come here the same way: a rule on plain data, with the host's stores and carriers.

Test: `godot --headless --path godot --script res://tests/sim/ktown_test.gd`.
