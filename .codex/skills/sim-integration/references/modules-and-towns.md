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
Commits 55b2b2863, ee0d192e1, c7d5f2100, b7dca9c65, 5b429498d. `oidong.gd` must not redeclare what `esper.gd`
declares (`TradeWindow`, `_trade_layer`, `_trade_win`): a duplicate stops the scene loading.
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

At the drawn pace (2026-12-13; 72-minute day, 1.43 m/s):
- walks counted at `WALK_M_MIN` = `KGamePace.town_m_per_min()`; the fight and the `]` key start at 1x;
- `_give_works`: adults matched to posts by lane distance from home, the rest militia or the nearest field;
- far workers (`PACK_OVER_MIN` 25 game minutes) pack two meals and a skin, rest at the works at noon;
- field-bank paths (`_link_fields`): the gardens joined to each other and the gates outside the wall;
- the gardens' shades: the Dasri way-shade (`ds_vil_shade_loggia`) on a bank among every two or three plots
  (`es_town._add_field_shades`, 58 of them, each plot within about 50 m), a place of kind `sablah` (rest, drink, cool off;
  indoors). On a hot sun (`HOT_SUN_C` 40 felt) hands cool off there early, the open plots stop for the afternoon, and
  anyone at home waits the heat out; the desert scatter keeps off them;
- audit: 23 of 24, walking 16.2% (WORK 40%, RELAX 18%: the commute to the far plots, about 84 game minutes each way);
  `esper_test` 55 of 55 (the dead-heat afternoon and the cold night pass).

Open:
- the walking share is over 15% by the far-plot commute itself;
- the town still eats more bread than it bakes while its opening stock runs down;
- loads are not drawn in walkers' hands (session "Draw carried loads in sim walkers' hands").

### Walking speed in every town (the owner's 2026-12-12 rule)
Esper and Longsong walk at the drawn pace (`KGamePace.town_m_per_min()`, 4.29 m a game minute). Longsong's node grid was
empty until 2026-12-13 (`(_grid[c] as PackedInt32Array).append(i)` appends to a copy: a packed array is a value), so
every `nearest_node` gave node 0 and every walk ran straight from the ward's corner through the rock; 72 m a minute hid
it. With real routes its audit read 22 of 25, walking 49.1%. The owner's ruling (2026-12-13): fewer hall changes a day,
the halls rotating over the week; paths and the 15% limit kept. `P.WEEK_SCHEDULES` (`settlements/longsong/src/40-ls-plan.js`)
gives each role a rota (`ROTA[(weekday + variant) % n]`): a monastic keeps to one hall a day beside two meals and his cell,
in three sittings an hour apart (the refectory seats 273); a library day's afternoon is in the open Debate Court, so
everyone is seen outdoors (the JS test). The Godot sim keeps a meal walk until fed (`MEAL_HOLD_MIN` 180), feeds the ward at
its kitchens (`_mess_for`), sends cell study to the bed, holds a spot per share (`_spot_share`) and fills a works' crew
before the nearest. The owner chose food in the halls (2026-12-13): serving vats in the
assembly hall, the Debate Court and the archives, meal arks at the wheel, the Vault, the drill ground and both fields, each a
store the porters keep stocked from the kitchens (`HAULS`); a monastic eats in the hall he is at, else the one his day next
takes him to (`_day_hall`), a porter at the kitchens where he loads. Audit 23 of 25: walking 15.5% (monk 13, novice 18,
operative 22, servant 25, warden 15), C9 down to 15 (pilgrims on a kora day, one servant). A wardens' mess at the barracks
made it worse (20%, meals short) and was dropped. The lay then got stalls of their own (e6413c3b0): the works stall, the
hostel stall and the fields' arks, picked as the nearest **by the walk graph** (`_walk_len`, AStar path length), never the
crow (from the workshops the orchard was 0.6 m nearer as the crow flies and 100 m farther on foot: 29 artisans walked all
evening and ate once). The lay's evening TEA holds like a meal walk; a pilgrim ending the kora walks the ring the shorter
way to the way in nearest its goal (`kora_exit`), not over the rock, and that ring walk counts as walking in sim and audit.
Raising one store's haul level drains the porters from every other store (the refectory at 900 kg: 743 meals short):
deepen the store that ran dry, read `short meals by why` in the audit first. Audit 24 of 25: walking 14.2%, 16 short, C9
one pilgrim. Skywatch's works teach their trades (7e43a3810: `WORK_TRADE`, pace from skill, NPC gain x0.002 of a PC's,
the owner's "more true to life"). The audit of every Godot sim and the plan to make them one: `godot/krator/sim/RECONCILE.md`. Still to move: Skywatch (`WALK_M_PER_MIN` 80), Battered Port and Erewhon (72; esper.gd's host, each its own layer: Battered Port a fork of Esper's, Erewhon a rewrite), Girder (3.3 on a 48-minute day).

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
