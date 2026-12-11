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

## For Xanadu, and the rest of the JS sim

Already here for a settlement to opt into: abstract towns (`ktown_abstract.gd`), trade between them
(`ktown_trade.gd`), keeping and seasoning (`ktown_spoil.gd`), the markup level and savings-led spending
(`ktown_money.gd`), and role schedules with a week (`ktown_rota.gd`).

Not yet rewritten (in `core/simulation` only): building on empty lots and upkeep, refugees, founding settlements,
hamlets, herding bands, seasons, decrees, pilgrims as a cohort, outlaws and raids, the thieves' guild, expeditions,
merchant houses. Each will come here the same way: a rule on plain data, with the host's stores and carriers.

Test: `godot --headless --path godot --script res://tests/sim/ktown_test.gd`.
