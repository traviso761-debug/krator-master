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
| `ktown_needs.gd` | (static) the satisfaction meters Esper, Battered Port and Erewhon share (`decay`, `drain`, `low`, `pressing`) and meals (`eat_from` a larder, pail or bag, `food_kg`, `buy_kg`); (an instance) need meters with traits (eat, drink, sleep, company, wash, voice): pressure 0-100 rising by the hour, filled by acts, met by meals; mood modifiers that fade; happiness, its band, work efficiency, loyalty, a census by key | Loj Twenny `40-lt-sim.js` LTS.NEEDS |
| `ktown_carry.gd` | carriers: loads bounded by strength (`CARRY_KG`) or burden (`pack_cap`, `burden_room`, `fits`); room on arrival (`room_left`, `coming_in`); Esper's job board (`add_job`, `claim_nearest`, `release`, `claimed_from`, `coming_to`); Battered Port's standing orders (`order`, `order_take`, `order_set_down`, `order_prune`); Skywatch's wants by destination (`want_add`, `want_less`, `want_prune`) and Longsong's haul levels (`neediest`) | Esper `_plan_jobs`, Battered Port `deliveries`, Skywatch `_plan_hauls`, Longsong `_porter_decide` |
| `ktown_work.gd` | work: the hands present at a post (`hands_present`, `present_by_place`), their share of the posts (`crew_share`), the governor's rate (`rate`), the inputs on hand (`inputs_limit`, `inputs_cap`) | Esper `_produce_hour` |
| `ktown_unrest.gd` | a people's unrest at midnight from its happiness pool by key: stages (grumble, demand, strike, treason), demands for goods or a new ruler answered by the host, strikes, the moods that follow | Loj Twenny `40-lt-sim.js` unrest |
| `ktown_meetings.gd` | meetings on a calendar (the weekly loj meeting, the yearly Big Meeting): called ahead, sitting, hands counted, a cheer; `summon` a meeting out of the calendar (a steward's), `held_at` its record | Loj Twenny `40-lt-sim.js` meetings |
| `ktown_walk.gd` | the walk graph: nodes with a tag (a tier, a side of the wall, "road") and an optional name, edges with a cost and a kind (stair, tunnel, road, hoist); the nearest node (exact on a grid, by tag, the climb weighed), the nearest on the same level (Longsong); routes by AStar3D on a native graph or A* in script, next-hop trees and the lanes from a node (Dijkstra), all cached; pieces joined; the walk between two places cached by the pair | Longsong's AStar3D and grid, Battered Port's edge kinds, trees and pieces, Esper's lane search, Skywatch's roads |
| `ktown_places.gd` | places as records: by act, open by the hours, the nearest open place by the line or by the walk; standing slots and the town-wide stand grid (no two stands within 0.7 m); Longsong's spot shares and its places' load; one bed a sleeper, the rest away | Esper's and Battered Port's slots and stands, Longsong's spots and beds |
| `ktown_crisis.gd` | crises (blight, flood, fever): a kind of works' output cut for some days, the mood it costs | Loj Twenny PLAN.md 1.2, the blight |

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

## For Xanadu, and the rest of the JS sim

Already here for a settlement to opt into: abstract towns (`ktown_abstract.gd`), trade between them
(`ktown_trade.gd`), keeping and seasoning (`ktown_spoil.gd`), the markup level and savings-led spending
(`ktown_money.gd`), and role schedules with a week (`ktown_rota.gd`).

Not yet rewritten (in `core/simulation` only): building on empty lots and upkeep, refugees, founding settlements,
hamlets, herding bands, seasons, decrees, pilgrims as a cohort, outlaws and raids, the thieves' guild, expeditions,
merchant houses. Each will come here the same way: a rule on plain data, with the host's stores and carriers.

Test: `godot --headless --path godot --script res://tests/sim/ktown_test.gd`.
