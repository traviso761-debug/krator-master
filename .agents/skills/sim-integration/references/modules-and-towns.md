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
| `ktown_needs.gd` | `new(cfg)` (list, rate, fill by act, work, weight, traits, meal, bands, init); `init_person(c, seed)`, `advance(c, minutes, act, labour, role_rate)`, `meal(c, kind)`, `add_mod(c, n, days, why, minute)` (+ angrier), `happiness(c, minute)`, `band`, `efficiency`, `census(people, key_of, minute)`. `c.nd` is pressure 0-100, `c.needs[m]` satisfaction (what C9 reads). Configure a meal to meet the eat and drink meters (`{"full": {"eat": 100, "drink": 100}}`) so two meals a day register |
| `ktown_unrest.gd` | `new(cfg, ruler Callable(demand) -> bool)`; `midnight(day, pool {key: mean happiness}, short {good: kg}, ask Callable(goods) -> sent)` returns events: `stage`, `demand`, `answer`, `mood` {keys, n, days, why}, `strike` {key, days, share}, `treason`; `report()` |
| `ktown_meetings.gd` | `new(list [{id, name, day, every, hour, hours, cheer, days}], call_min)`; `call_due(minute)` (once, call_min ahead), `sitting(minute)`, `hands(minute, n)`, `report()` |
| `ktown_crisis.gd` | `new(kinds)` (blight, flood, fever by default); `start(kind, minute, days, opt)`, `factor(work_kind, minute)` (multiply production), `active`, `ended`, `report`. The host applies `mood` with `add_mod` |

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

### Loj Twenny, 23/23 (Godot-native, `godot/loj_twenny/`)
`loj_twenny.tscn` draws the page's own plan (`lt_hold.gd`: KCavern rock, station.glb, the Tungang kit's defs, the page's
furniture through `catalog-props`, the lamps, volumetric colliders); `lt_sim_layer.gd` runs it at KGamePace's 1x with walks
at the drawn 1.3 m/s (3.25 m a game minute). `tests/loj_twenny_sim_audit_test.gd --days=5` passes 23 of 23 (166 people,
0 hungry, 14% of the time walking, residuals 0); `tests/loj_twenny_test.gd` (scene, census, books, blight);
`tests/sim/ktown_people_test.gd` (the four people modules, 22/22). Gallery row `native:loj-twenny`.
- **The census is the JS one, on drawn beds.** Three-turn hot bunking (a berth's N, D and E slots); the forty children on
  `tungang_common_mat_bed` laid on the family's free floor (`lt_hold.gd` `_lay_mats`, clear of every piece and door).
- **Containers for stand-in places.** The plan's market, stores, stop, shop, vein and shaft foot had no store pieces:
  `lt_goods.gd` `LAID` lays Tungang store pieces there, ruled in `cargo_amounts.json` (12 parcels rules).
- **Meters at the 1x clock.** The JS ran its meters on a slowed clock (`LTS.TIMESCALE` 6), so its rates are not game-hour
  rates; at the drawn pace eat is 4.5 an hour so three meals 6-10 h apart each lift `needs.eat` past C9's 0.2.
- **Long walks absorbed in the plan:** the pail eaten at the works; breakfast moved earlier by each worker's commute;
  errands named only when the round fits the free hours (else the scarcer of food or water alone); a meal missed at a
  meeting eaten at home; the turn at work (and the one about to go down) keeps working through a meeting.
- **C6a's limit is the plan's longest walk** (`sim.longest_walk()` + 10: the vein to the loj hall, 171 game minutes), not a
  fixed number; C7 and C9 judge whole days only (the scene opens at noon).
- Done 2026-12-13:
  - **Stairs:** the hold's own stairs (`lt_stairs.gd`) at the mezzanines' north ends, landing through a cut in the station's rail
    (`_cut_rail` clips the merged steel mesh at two z planes). n1 to the shop went from 92 game minutes to 23, n4 to the signal
    box from 103 to 19.
  - **Mash:** the beds run at 1.4 kg a worker-hour, and the governor counts the gap station's 55 kg a day (`elsewhere`).
    Over 5 days, 142 kg went south.
  - **Steward:** a ruler demand summons a steward's meeting (`KTownMeetings.summon`), and the steward is chosen by the hands
    counted there.
  - **Unrest test:** `tests/loj_twenny_unrest_test.gd` walks the ruler, refused-goods (strike) and granted-goods paths.
  - **Vertex colours:** the page's glTF vertex colours are enabled at load (`_vertex_colours`). Godot's runtime loader leaves
    them off, so the station drew in bare textures and the island hut came out white.

### The isle demo (Kautoa, Valapo): next
Today `case:world-isle-kautoa` in `godot/krator/gallery_nav.gd` opens a page export (`data/world-isle-kautoa`,
`world.glb`, citizens replayed by `krator/isle_sim.gd`), and `tests/isle/isle_books_test.gd` checks the JS week's
books. The kit pack is `data/kits/islanders.glb` (and `.glb.json`). Not yet a live Godot sim.
