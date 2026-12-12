# Shared Modules and Each Town's Parity

## The shared modules

`godot/krator/sim/town/` (read its `README.md`): plain data and pure rules, no nodes, no random draws, each a
`preload` with no `class_name`.

| Module | Use |
|---|---|
| `ktown_books.gd` | `new(window)`; `observe(minute, totals)` hourly with the town's running totals; `rebase(totals)` when the books reopen; `rate(good, minute, kinds)` |
| `ktown_govern.gd` | `new(cfg)` (cover, least by good, min 0.3, max 1.5); `look(minute, books, recipes {place: {out: [goods]}}, inputs {good: {in_good: per_unit}}, position Callable)` returns `{place: k}`. An order-up-to rule |
| `ktown_spoil.gd` | `KTownSpoil.night(stores, SPOIL {good: share a night}, {"whole": false})` |
| `ktown_money.gd`, `ktown_rota.gd` | prices and wages, shifts and schedules (Skywatch) |
| `ktown_abstract.gd`, `ktown_trade.gd` | a town nobody is watching (Jimjam), carriers between abstract towns |

Money and trade, `godot/krator/items/`:

| File | Use |
|---|---|
| `kmoney.gd` (KMoney) | `MINOR = 100`; `new(currencies)`; `account({id, kind, cur, ...})`, `has`, `balance`, `mint(id, n, why)`, `burn`, `pay(from, to, n, why)`, `totals`, `open_books`, `check`, `report`, `accounts(q)`. Amounts are integers in minor units |
| `ktrade.gd` (KTrade) | `open_shop(money, shop)`, `buy(money, shop, inv, payer, good, n)`, `sell`, `record`, `ledger` |
| `trade_window.gd` (TradeWindow) | `bind(kmoney, shop, inv, payer)`; signals `traded(kind, good, n, result)`, `closed`, `refused` |
| `kitems.gd`, `kinventory.gd` | `KItems.register_goods`; `KInventory.new(strength)`, `amount` (the player's pack) |

Cargo: `godot/krator/item_catalog.gd` (`BASE_CONTAINER_SPECS`, `CARGO_AMOUNTS_JSON`, `instantiate_cargo`),
`godot/data/props/trade/cargo_amounts.json` (hand rules allowed; `godot/tools/build_trade_goods_wave.py` merges, it
does not overwrite), `godot/krator/CARGO.md`.

## The towns (2026-12-12, all on `claude/skywatch-sim-audit`, unpushed)

### Skywatch, the reference
`godot/skywatch/sw_sim_layer.gd`. Needs, walking on the nav graph, beds, food from real stores, porters, bags, carts
by kg and m3, governor, spoilage, KMoney wages, tills and prices, conversations, news, law and crime, trade screen.

### Longsong, 24/24
Files: `godot/oidong/ov_monastery_sim.gd` (people), `ov_monastery_econ.gd` (depots, recipes, carts, caravans),
`ov_monastery_ramps.gd`, and the Order's layers (`_affairs`, `_ops`, `_vault`, `_cham`). Audit
`tests/longsong_sim_audit_test.gd`; tests `longsong_ramps_test.gd` and the full Longsong test (37).
Commits 55b2b2863, ee0d192e1, c7d5f2100, b7dca9c65, 5b429498d.
- Diners seated on the cushion rows (KSeats from the bake).
- Stores held in their rooms' drawn furniture.
- Rooms with no beds and little use made bunks and stores; everyone housed (1494 on 1543).
- Carts on the open ground, and ramps between the ward terraces.

Open:
- carts drive straight through a midpoint between bays;
- the caravanserai's (5.6 t) and market's (1.9 t) drawn stores are smaller than their trade;
- some depots have no store room;
- the avenue reads thin (32 drawn bodies for about 1200 people).

Longsong keeps what Skywatch lacks: role weeks with feast days, the Order's affairs, the intelligence wing, tribute
caravans.

### Esper, 23/23
Files: `godot/esper/es_sim_layer.gd`, `es_goods.gd` (densities, store pieces, holdings, `KIT_BULK`), `es_interiors.gd`
(draws the laid pieces), `godot/esper.gd` (`open_esper_trade`). Audit `tests/esper_sim_audit_test.gd`; tests
`esper_test` (55), `esper_dead_test`, `esper_fight_test`, `esper_kamal_test`, `esper_rigo_test`, `esper_mouse_test`.
Commits 9f555c0d6, b568bd322.
- 22 porters and an hourly job plan; farmers' baskets; household errands; the dole drawn from any place holding food.
- KMoney with a 60 treasury reserve and a till float of 20; wage 1.86-2.50 a day.
- Eight bakers; the pens work fodder into hides and wool.

Open:
- the town still eats more bread than it bakes while its opening stock runs down;
- loads are not drawn in walkers' hands (session "Draw carried loads in sim walkers' hands").

### Walking speed in every town (open, the owner's 2026-12-12 rule)
Esper counts a walk at `WALK_M_MIN` 72 m per sim minute, and its clock's default rate is 60 (a sim minute a real second),
so its walkers zoom. Longsong and Skywatch keep their own clocks. Each must move to KGamePace's 1x with walks at the
drawn speed (SKILL.md section 3), and re-plan trips that come out too long.

### Loj Twenny (JS, `settlements/loj-twenny`): audited, port in progress
`tests/audit-lt-sim.js` (node, f830e8979): 11 of 19 over 5 days. Walks take a median of 61 game minutes (238 m at the
drawn 1.3 m/s, a world minute being 3 s); purchases land in the pantry; the market sells from the stores 171 m away;
wax, ice and plate are drawn hourly by nobody; goods are counts; there is no money and no player trade. Its own
features to share: five need meters with traits, unrest by trade, meetings, a crisis model, trade on the drawn
train's timetable.

### The isle demo (Kautoa, Valapo): next
Today `case:world-isle-kautoa` in `godot/krator/gallery_nav.gd` opens a page export (`data/world-isle-kautoa`,
`world.glb`, citizens replayed by `krator/isle_sim.gd`), and `tests/isle/isle_books_test.gd` checks the JS week's
books. The kit pack is `data/kits/islanders.glb` (and `.glb.json`). Not yet a live Godot sim.
