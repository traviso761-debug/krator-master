# Skywatch sim audit: the plan

2026-12-10, branch `claude/skywatch-sim-audit` (from `origin/main` dd08a73e9, which already holds the Sim master's
`claude/sim-master-1203` storage work: that branch is an ancestor of main, so the audit runs on main as it is).

The question: does Skywatch's sim behave like a real town? Every citizen and every good is followed through two whole
simulated days at a fixed seed, and checked against the rules below. The numbers are the audit's defaults; the owner may
move any of them (they are constants at the head of the test).

## What the sim is (as read)

- **One loop of its own.** `sw_sim_layer.gd` does not use `core/simulation` or the shared needs code: needs rise per sim
  minute (`NEED_RATES_PER_MIN`), a task is `{act, place_id, dur}` chosen by `_choose_next_task` and laid as a path by
  `_assign_task` (nav graph `find_nav_route`, walked at `WALK_M_PER_MIN` = 80 m/min times the inventory's speed factor).
  A citizen's position is set from its path in `_evaluate_all_poses`, which runs once per `step_minutes` call. In the game,
  `tick_frame` calls `step_minutes` with a fraction of a minute (`clock_rate` up to 300 s/s); the audit calls
  `step_minutes(1.0)`: one slice and one pose evaluation a sim minute, the game's regime at full speed.
- **Goods are measures, not pieces.** A good is a float in a holder: a place's `stock` or `pantry` (laid into its
  containers' sections, `_place_hold`), a citizen's `bag` / `porter_cargo_*` (mirrored in its `KInventory`), a cart's
  `qty`, a caravan's wagon `load` sections, a porters' team crate (on the lead's books). The audit's "item" is a holder's
  measure of a good; its movements are the changes of those measures.
- **Work tools are hand props.** `_hold_spec_for_citizen` puts the trade's tools in the hands while `act == WORK`; they
  are not goods and are held nowhere when not in hand. Bought `fine_tools` and `cloth` are booked as consumed at once.

## The tracer

`godot/tests/skywatch_sim_audit_test.gd` loads `skywatch.tscn` headless, stops the scene's own clock (`clock_rate = 0`,
`set_process(false)` on the scene), sets the clock to 22:00 of the scene's day, steps 120 untraced minutes to settle,
then traces 2,880 ticks of one sim minute (two whole days, midnight to midnight). The tracer only reads the sim's
dictionaries (and calls its read-only helpers `get_place_storage_usage`, `_cart_load_max`, `_wagon_sec_cap`,
`_hold_spec_for_citizen`): it changes nothing the sim does. It writes plain CSV (about 200 MB for two days; Godot's own compressed files are not gzip, so the logs are left plain)
to `--out=<dir>` (default `user://skywatch_audit/`):

| File | One line per | Fields |
|---|---|---|
| `citizens.csv` | citizen per tick | t, idx, x, y, z, act, place, moving, hidden, arrived, R-hand, L-hand, carried good, kg carried |
| `vehicles.csv` | cart and caravan per tick | t, id, x, y, z, state, place/bay, good, qty |
| `items.csv` | change of a holder's measure | t, good, holder (`place:<id>:stock`, `place:<id>:pantry`, `cit:<idx>`, `cart:<k>`, `cv:<k>`), delta, new qty, holder's x, y, z |
| `transfers.csv` | matched movement | t, good, qty, from, to, distance m, kind (`hand` / `teleport` / `made` / `consumed` / `imported` / `exported`) |
| `events.csv` | task change | t, idx, old act and place, new act and place, path m, straight m, route found |

A full snapshot of every holder is written at the start and every sim hour.

## The rules, with their numbers

### Citizens

| # | Rule | Pass when |
|---|---|---|
| C1 | **No teleport.** Moved distance in one 1-minute tick | at most `1.25 x 80 m + 3 m = 103 m` (the walk, a 25% margin, the side-step of a walking pair) |
| C2 | **No hop while standing.** A citizen not walking in both ticks | moves at most `4 m` a tick (wander 0.85 m radius, the 1.15 m talking pair) |
| C3 | **Every walk on a route.** A task in another place | has a nav route (`route found`); a path over `3 x` the straight line (straight over 20 m) is a warning |
| C4 | **Reasonable commute.** Home to work path, every worker | at most `800 m` (10 min walk); over `1,200 m` (15 min) is a fail, 800-1,200 a warning |
| C5 | **Reasonable errand.** A trip to eat, drink, buy, socialise, relax or pray | path at most `600 m` (7.5 min) |
| C6 | **Never stuck.** (a) walking with under `0.2 m` of progress | for at most `10` ticks in a row |
| | (b) a task past its end and not replaced | for at most `2` ticks |
| | (c) one task and place without a break (not sleep) | at most `12 h`; sleep at most `12 h` |
| | (d) a walk that takes | at most `30` min (2.4 km) |
| C7 | **Goes to work.** A worker on a working day (not its rest day) | at least `4 h` arrived at its own work place (porters: at any porter station), in each traced day |
| C8 | **Sleeps at home, in a bed.** Every citizen | at least `5 h` of sleep a day, at its `home_id`, in a bed slot. A home with no drawn beds and no walkable interior hides its sleepers indoors by design: counted as in bed, and listed. Off bed = asleep in a place that has drawn beds (or a walkable interior) with none free |
| C9 | **Eats and drinks.** Every citizen | at least `2` meals and `1` drink a day; `eat` and `drink` needs never `>= 95` |
| C10 | **Socialises.** | at least `80%` of citizens have a SOCIALIZE or RELAX visit outside home in the two days |
| C11 | **Shops.** Every household whose pantry falls under `1.8` days of food | sends a shopper within `24 h`, and the bag reaches the pantry within `90 min` of the purchase |
| C12 | **The right work items.** At work and arrived | the hands hold the trade's items (the role table in `_hold_spec_for_citizen`, checked against `_tool_for_role`), and no trade tool is held away from work; roles with no tool at all are listed |
| C13 | **Moves goods to and from storage.** Porters and carts | every porter carries at least one load a day; every cart load picked up at its source is set down at its destination (none left on a cart over `12` min after arrival, `CART_UNLOAD_MIN`) |

### Items

| # | Rule | Pass when |
|---|---|---|
| I1 | **Never lost.** For each good, each tick | the change summed over every holder equals the ledger's made + imported - exported - consumed - spoiled, to `1e-3` units |
| I2 | **Never teleports.** A measure leaving one holder and reaching another in the same tick | the two holders are within `12 m` (a citizen at a store's door); a cart in one of its depot's bays and that store, `25 m` (a drover's carry across the yard); a caravan's wagons in their lane and its own depot, `60 m`; two vehicles, `50 m` (through the store between them). A place's position is the nearest of its door, its centre and its spots |
| I3 | **Used where it is used.** A measure consumed (a meal, a recipe's input, a pilgrim's bread) | leaves a holder within `12 m` of a citizen eating or working there, or a works whose recipe ran that hour |
| I4 | **Stored in a container.** Every place, every sim hour | no units over its containers' sections (`overflow_units < 0.01`), and no place holds goods with no containers drawn (`unbounded`) |
| I5 | **Vehicles hold what they can.** Every cart and wagon, every tick | a cart's load at most `_cart_load_max`; a wagon section at most `_wagon_sec_cap` |
| I6 | **Carried, not hoarded.** A citizen's bag | is not carried more than `3 h`, and what a citizen carries is at most its `KInventory` capacity |
| I7 | **Made where it is made.** A measure appearing with no giver | is a recipe's output at its works, or an import landed from a caravan at its depot |

Every check has a negative that must fail (`tools/ktest.js` style, in GDScript): the test plants a teleport, a lost unit
and an over-full section in copies of its own logs and checks the rules catch them.

## How it runs

```powershell
& "$env:USERPROFILE\Downloads\Godot_v4.7.2-stable_win64_console.exe" --headless --path godot --import
& "$env:USERPROFILE\Downloads\Godot_v4.7.2-stable_win64_console.exe" --headless --path godot --script res://tests/skywatch_sim_audit_test.gd '--' --days=2
```

Headless, no GPU. One run: the scene's build (about 90-120 s), then about 3,000 sim minutes. The test prints each rule's
PASS or FAIL with the count failing and the worst ten offenders by id, time and position, writes `summary.json` beside
the logs, and exits 1 if any hard rule fails. `--days=N`, `--out=<dir>`, `--warn-only` (exit 0 while the sim is being
fixed: the report needs the numbers even when rules fail).

## Report

`godot/skywatch/AUDIT-REPORT.md`: a table per rule, a day in the life of a few citizens of different trades, the life of a
few goods (food from the market to a home's larder to a meal; a good from the cart dock up to a works; a tool), and a
ranked fix list. Fixes in Skywatch's own code that are small and local go in as their own commits with the tests rerun;
anything in shared code, or a design question (what a reasonable distance is, where tools live when not in hand, whether
stores may restock each other with nobody carrying), goes to the owner.

## Already seen while reading (to be measured, not assumed)

1. `_restock_workshops_and_stalls_conservatively` moves goods each hour from eight stores to every works and stall with no
   carrier (I2).
2. `_draw_good_from_place_or_warehouses` takes from the granary, customs warehouse, serai, cliff vault and provisions
   cellar when the place itself is short: a shopper or a meal is filled from stores far away (I2, I3). Mess halls eat from
   the granary always.
3. Bought tools and cloth are booked as consumed at the shop: a tool is never an item that is carried to work or stored.
   Work tools appear in the hands at work (C12, the design question).
4. A new task in the same place has no path: the citizen is set on the new spot at once (C2).
5. `_return_in_transit_goods_conservatively` returns porters' and carts' loads to their sources on any clock set
   (`jump_to_clock`): by design, and outside the traced window.
