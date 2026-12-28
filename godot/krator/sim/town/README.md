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
| `ktown_books.gd` | the goods books by the day (made, used, short, exported, imported, spoiled); reads a host's running totals; the running ledger (opening, made, imported, exported, consumed, spoiled, stolen) and its residual per good, kept by good or by column | `77-sim-6-economy.js` E.day; Esper's ledger |
| `ktown_store.gd` | stores bounded by kg and m3 (the kit's bulk bins apart): held, room, put with the overflow reported and never written, take; a load's room and scale-down; Skywatch's one-good sections; container rules from `cargo_amounts.json` or the catalog | Esper's `es_goods.gd`, Skywatch's `_place_hold` |
| `ktown_govern.gd` | the production governor: each workshop's rate from demand, cover and the supply line | `77-sim-6-govern.js` |
| `ktown_spoil.gd` | nightly spoilage, keeping by a preserver (salt), seasoning | `77-sim-6-govern.js` |
| `ktown_money.gd` | cost prices (labour and inputs), wages by the hour, scarcity prices from the governor's look, the markup level, spending that follows savings; the accounts' side on KMoney: opening an account, paying in whole hundredths, the mirror check (M1), the day's close (tills past their float to the treasury, then a wage to each earner from what the treasury holds over its reserve), the moving-average price (a factor a good from its stock against its usual), the shop record for the trade window (prices, buy-backs, room, its ledger kept) and the player's trade in the books | `77-sim-6-money.js` M1, M2; Esper's day's close and shop, Skywatch's price (RECONCILE.md step 4) |
| `ktown_rota.gd` | shifts, sleeping hours, days off, 24-hour role schedules with a week | `77-sim-0-core.js` SIM.sched, `77-sim-3-actors.js` schedOf |
| `ktown_abstract.gd` | a town nobody is watching: people, trades and stores as books, on all the rules above | `77-sim-7-lod.js` |
| `ktown_trade.gd` | a carrier between two abstract towns: loads the surplus, lands it where it is short | `77-sim-6-trade.js` |
| `ktown_needs.gd` | (static) the satisfaction meters Esper, Battered Port and Erewhon share (`decay`, `drain`, `low`, `pressing`) and meals (`eat_from` a larder, pail or bag, `food_kg`, `buy_kg`); meal policies (`meal_policy`: by the meter, by the time since fed, by dishes out of a store; `hungry`, `fed`, `dishes_from`, `meal_ease`); (an instance) need meters with traits (eat, drink, sleep, company, wash, voice): pressure 0-100 rising by the hour, filled by acts, met by meals; mood modifiers that fade; happiness, its band, work efficiency, loyalty, a census by key | Loj Twenny `40-lt-sim.js` LTS.NEEDS |
| `ktown_carry.gd` | carriers: loads bounded by strength (`CARRY_KG`) or burden (`pack_cap`, `burden_room`, `fits`); room on arrival (`room_left`, `coming_in`); the one order book (`book`, `want`, `standing`, `want_most`, `claim`, `take_up`, `landed`, `let_go`, `reopen`, `promised_from`, `coming_into`) and its carrier kinds (`carrier`, `porter`, `team`, `room_of` by kg and m3, `can_take`); the old calls (Esper's jobs, Battered Port's orders, Skywatch's wants) as wrappers until each town moves; Longsong's haul levels (`neediest`) | Esper `_plan_jobs`, Battered Port `deliveries`, Skywatch `_plan_hauls`, Longsong `_porter_decide` |
| `ktown_task.gd` | the choice of task: one chain of steps in the needs' order (night, drink, eat, heat, errand, work, social, rest), each a gate and the host's policy, the host's own steps in its own order, a fallback; `settle` sends a task with no place home | Esper `_choose_task` |
| `ktown_work.gd` | work: the hands present at a post (`hands_present`, `present_by_place`), their share of the posts (`crew_share`), the governor's rate (`rate`), the inputs on hand (`inputs_limit`, `inputs_cap`); the shared recipe record (`recipe`, `per_hour`), its gate (`can_make`) and the work's factor (`work_factor`, `lit`; worker skill, station tier and power, light, mods), neutral until the registry | Esper `_produce_hour` |
| `ktown_unrest.gd` | a people's unrest at midnight from its happiness pool by key: stages (grumble, demand, strike, treason), demands for goods or a new ruler answered by the host, strikes, the moods that follow | Loj Twenny `40-lt-sim.js` unrest |
| `ktown_meetings.gd` | meetings on a calendar (the weekly loj meeting, the yearly Big Meeting): called ahead, sitting, hands counted, a cheer; `summon` a meeting out of the calendar (a steward's), `held_at` its record | Loj Twenny `40-lt-sim.js` meetings |
| `ktown_walk.gd` | the walk graph: nodes with a tag (a tier, a side of the wall, "road") and an optional name, edges with a cost and a kind (stair, tunnel, road, hoist); the nearest node (exact on a grid, by tag, the climb weighed), the nearest on the same level (Longsong); routes by AStar3D on a native graph or A* in script, next-hop trees and the lanes from a node (Dijkstra), all cached; pieces joined; the walk between two places cached by the pair | Longsong's AStar3D and grid, Battered Port's edge kinds, trees and pieces, Esper's lane search, Skywatch's roads |
| `ktown_places.gd` | places as records: by act, open by the hours, the nearest open place by the line or by the walk; standing slots and the town-wide stand grid (no two stands within 0.7 m); Longsong's spot shares and its places' load; one bed a sleeper, the rest away; who comes for company dealt a spot behind those of the people who work there (`first`, `room`), and the spots of people who stand in rounds and talk (`rounds`: Erewhon's `SPOTS`) | Esper's and Battered Port's slots and stands, Longsong's spots and beds |
| `ktown_crisis.gd` | crises (blight, flood, fever): a kind of works' output cut for some days, the mood it costs | Loj Twenny PLAN.md 1.2, the blight |
| `ktown_caravan.gd` | how a caravan goes to and fro on its road: at either end it stops, its beasts turn round on the spot in two game minutes, and it goes back (`walk`, `yaw`); each swings through the bends over its own length (`at`); where they turn (`turn_spots`), which `block_routes` keeps clear. Girder, Mav's Refuge and Pinnacle Rock walk on it | those towns' sims |
| `ktown_facing.gd` | which way the people who stand about look: the nearest thing of the place (the host's `FACING` table, what is laid there), the rows of a field, or whom they are with; the drawn body comes round to it | Skywatch's `look_target`, no JS |
| `ktown_footing.gd` | what is underfoot, from what the town was built of (its ground's triangles, streets, masonry, kit pieces): the floor somebody stands on, whether a point is a good place to stand, the nearest that is, a walker's feet from frame to frame, whether one can walk straight from a point to another, the way on foot round what stands between | none |
| `ktown_standing.gd` | places to stand, each for one person: beside the furniture, the stalls and the houses (`block`), 0.9 m from everybody else's, the nearest free one to where he wants to be (`stand`), to meet the others at or for when the refuge bell rings (`BELL`: that may lie where others meet or work, who are called away too); the named people's posts and the fronts of the seats are held first (`hold_posts`). Nobody gets a place in the way of the caravans and the porters, who stop for nobody, and a seat there is given up (`block_routes`, before `hold_posts`: the routes have to be known when the people get their places). And a way for everybody to go to and fro on at work (`give_work`), 4.2 m of floor next to his workplace that no other way crosses: `krator/kfloor.gd` says where there is a floor and no wall. What a builder draws besides the furniture (a rail, a column, a row of crops, a cliff's foot) it blocks itself, in the line beside it. A band's camp is blocked with the spot its beast is tied up at (`block_camp`), those of a campground all before the first band gets its places, and `perch` finds the room for a flyer nearest to a spot. Girder, Mav's Refuge and Pinnacle Rock meet and work on it | Esper's stand clash, `godot/esper/es_sim_layer.gd` |

## For the town sessions of step 7: becoming a host (RECONCILE.md step 7a)

The 7b towns: Battered Port, Erewhon, Girder with Pinnacle Rock, Mav's Refuge, Loj Twenny, Kautoa with Valapo, Skywatch,
Longsong (RECONCILE.md step 7).

Esper is the worked example (`godot/esper/es_sim_layer.gd`: `book`, `_build_task_chain`, `_choose_task`). A town on
the shared modules keeps its places, people and stores as Dictionaries and hands them to these rules; it writes no
engine of its own.

**The order book (`ktown_carry.gd`).** Every move of goods between two stocks is a WANT on one book:

```gdscript
var book := KTownCarry.book()                                    # {"seq", "wants": {key: want}}, posting order kept
KTownCarry.want(book, from, to, g, kg, {due = 600.0, kind = "cart"})   # one load (Esper's job); {} under min_kg (2)
KTownCarry.standing(book, from, to, g, q, {pay = 0.5, tier = "rim"})  # one a (from, to, good), set to the hour's want
KTownCarry.want_most(book, to, g, q, from)                       # a destination's largest want of the hour
var w := KTownCarry.claim(book, here, door_of, own_place, carrier_id, carrier)  # the nearest open want it can take
KTownCarry.take_up(w, kg)      # out of the source, on its way   (promised_from falls; coming_into does not)
KTownCarry.landed(w, kg)       # set down at the end             (pay the end's `w.pay` a unit here)
KTownCarry.let_go(book, w)     # done (under 2 kg left) it goes; else it is open again
KTownCarry.reopen(book)        # the hour's plan: open wants go, claimed ones stay
```

A want is `{id, key, from, to, g, kg, due, by, carrying, claimed, kind, pay}` plus any field of the host's own: `kg`
is what is owed to `to` and not yet landed, `carrying` the part of it on its way, `by` the carrier that claimed it
whole, `claimed` the kg claimed of a standing want several carriers share, `due` the game minute it is wanted by (-1
none), `kind` the carrier kind it needs ("" any). Carriers are records too: `KTownCarry.carrier(kind, id, {cap_kg,
cap_m3, ends, members, ...})` with kinds `porter` (`porter(id, age)`: its strength), `cart` (bed kg and m3), `team`
(`team(id, members)`: strengths summed), `hoist` (`ends`: it takes only wants between its two places) and `ship`
(its hold). `room_of(carrier, g, density)` is CARGO.md's min(kg left, m3 left x density); `can_take(carrier, want)` its
kind and ends.

Moving a town onto it: Battered Port's `deliveries` become `standing` wants (its `q` is `asked(w)`, its `claimed`
and `carrying` the want's own, `order_set_down` is `landed`, `order_prune` is `prune`); Skywatch's `_haul_wants`
become `want_most` (its `qty` is `kg`, `dst` is `to`, `src` is `from`; `want_less` is `less(book, to + "|" + g, q)`).
Every town is on the book since step 7c (2026-12-21), and the old wrappers are deleted. Since 7c: `claim` takes `opts`
(`dist(here, from)`, `ok(want)`, `max_d`), the book keeps a "place|good" index for `promised_from` / `coming_into` (a
want's ends change only by `reroute`), `close_if_done` closes a standing want with nothing asked, carried or claimed,
and `coming_to_carrier(book, field, id)` sums what is coming aboard a carrier.
Esper's board records no `carrying` yet (a fetched load counts at its source until it lands, its numbers before this
step); a host that calls `take_up` gets the true promise.

**The choice of task (`ktown_task.gd`).** A chain of steps asked in order; the first that answers sets the task:

```gdscript
var chain := KTownTask.chain({
	"night": KTownTask.step(func(c, t): return t["night"], _task_sleep),   # gate, then the town's policy
	"drink": KTownTask.need_step("drink", _task_drink),                    # gated on the meter under KTownNeeds.LOW
	"eat":   KTownTask.meal_step(KTownNeeds.meal_policy("meter"), _task_eat),
	"raid":  KTownTask.step(Callable(), _raid_policy),                     # a town's own step, no gate
}, ["raid", "night", "drink", "eat", "work", "social", "rest"], _task_idle)
var task := KTownTask.settle(KTownTask.choose(chain, c, ctx), places.has, home)
```

A policy returns `{}` to pass, `KTownTask.task(dest, act, dur)`, or `KTownTask.done()` when it set the task itself (a
claimed load, a pack at the larder). Build `ctx` once a choice (the hour, the needs, the household, the night) so no
step works it out twice. `KTownTask.ORDER` is the default order; put a town's own steps (a raid, a moot, a hoist's
crew) where they belong in its own. Keep the policies' bodies as they were and the audit will not move: Esper's
moved with no line of its audit changed.

**The everyday acts' times (`KGamePace.ACT_MIN`, `KGamePace.act_min`; decision 5).** Drink, eat, buy, company, rest,
relax, play and a stretch of work take the same game minutes in every settlement, from one table; a town writes no
minutes of its own for them and has no override. In the chain, `KTownTask.act(dest, "DRINK")` gives the task its time
(`act(dest, "EAT", "EAT_PACKED")` for a row that is not the act's own name); `task(dest, act, minutes)` is for what
is not an everyday act (a sleep to the morning, a fetch). The values are Esper's; a 7b town moves onto the table, and
an audit line that moves is a finding for the master session, not a reason for an override.

**Two kinds of meter in the chain.** Satisfaction 1 (met) to 0 (Esper's family: `need_step`, `meal_policy("meter")`)
and pressure 0 (met) to 100 (Loj Twenny's `KTownNeeds` instance in `c.nd`, Skywatch's static pressures in `c.needs`:
`pressure_step(key, policy, above, field)`, `meal_policy("pressure", {field, key, above})`).

**Ships and abstract towns.** `KTownCarry.ship(id, hold_kg, berth, ports)`: a ship takes only wants bound to one of its
ports or coming from one; a port may be an abstract town's id (Kautoa's lakatoi and oruwa to Valapo), where the host
lands the load into that town's books (`ktown_abstract`, `ktown_trade`).

**Work by recipe (`ktown_work.gd`, decisions 6 to 14: the hooks only).** `recipe(id, ins, outs, minutes, {trade, act,
tech, tier, culture_tech, region, equipment, lit})` is the one shared record a crop or item; `per_hour(rc)`.
`can_make(rc, place)` is the gate ("" or why not: region, tech, culture_tech, workshop, equipment, tier), `place` being
`{region, techs, station: {equipment, tier, culture_tech, power}}`. `work_factor(w, table)` is the only change of speed:
the worker's skill in the recipe's trade, the station's tiers over the recipe's, its power, its cultural tech's
workshop, an unlit space (`lit`: a window by day, a light at night; waived by the "night_vision" mod), each mod on the
trade or act it serves; `rate(gov_k, pid, enabled, w, table)` multiplies it in. With no `w`, or the `NEUTRAL` table, it
is 1: no town's numbers move until the registry (its own step) gives the tables. A polity has no factor of its own: its
edge is its workers' skill or its tech tier (decision 14).

**Meal policies (`ktown_needs.gd`, the hooks only).** `meal_policy("meter")` (Esper, Battered Port, Erewhon: the eat
meter under LOW), `meal_policy("fed_time", {hungry_min, fed_day_min, retry_min, fed_key, try_key})` (Longsong: the
minutes since fed, waiting for a timetabled meal through the host's `meal_soon(c)` and `fed_today(c)`; `fed` keeps
the minute) and `meal_policy("store", {dishes, want_n, min_share, ease_full, ease_one})` (Skywatch: `dishes_from`
with the host's `draw(good, portion)`, then `ease(needs, meal_ease(pol, n))`). `hungry(pol, c, now, hooks)` is the
eat step's gate. Longsong and Skywatch are not on them yet.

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
KSeats), `crisis` (KTownCrisis: `start_crisis(kind, days)`, `start_blight(days)`). Since step 7b a host on the rest too
(RECONCILE.md section 5, "7b, Loj Twenny"): its stores on `KTownStore`, money on `ktown_money`, ways on `KTownWalk`, places
on `KTownPlaces`, trolleys on the order book (`book`), works on `KTownWork`, the choice of task on `KTownTask`
(`_build_task_chain`, the timetable's block its fallback, a missed meal by the `"fed_time"` policy). Test:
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
