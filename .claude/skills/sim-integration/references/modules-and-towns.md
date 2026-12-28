# Shared Modules and Each Town's Parity

## The shared modules

`godot/krator/sim/town/` (read its `README.md`): plain data and pure rules, no nodes, no random draws, each a
`preload` with no `class_name`.

| Module | Use |
|---|---|
| `ktown_books.gd` | `new(window)`; `observe(minute, totals)` hourly with the town's running totals; `rebase(totals)` when the books reopen; `rate(good, minute, kinds)` |
| `ktown_govern.gd` | `new(cfg)` (cover, least by good, min 0.3, max 1.5); `look(minute, books, recipes {place: {out: [goods]}}, inputs {good: {in_good: per_unit}}, position Callable)` returns `{place: k}`. An order-up-to rule |
| `ktown_spoil.gd` | `KTownSpoil.night(stores, SPOIL {good: share a night}, {"whole": false})` |
| `ktown_money.gd` | M1/M2 rules (cost prices, wage, scarcity, markup level, spend budget) and the accounts' side (RECONCILE step 4): `open_account(km, spec, opening)`, `balance`, `pay(km, from, to, amount, why)` (major units, floored to hundredths), `mirror_off(km, [[acct, field]])` (M1's line), `day_close(km, tills, treasury, earners, {float, cap, reserve}, payer)` -> the wage or -1, `ema_prices(hold, goods, ref, fac, hrs, {memory_h, lo, hi})`, `shop_lines(goods, stock, unit, {markup, buys, buy_all, listed, room, item, min_each, buy_min})`, `shop_open(km, prev, rec)` (keeps the ledger), `trade_coin`, `book_trade(book, kind, good, n)`. Esper, Battered Port, Erewhon, Skywatch, Longsong and Girder (and so Pinnacle Rock) call it; a host keeps its own `_pay` only to set its mirrors |
| `ktown_rota.gd` | shifts and schedules (Skywatch) |
| `ktown_abstract.gd`, `ktown_trade.gd` | a town nobody is watching (Jimjam), carriers between abstract towns |
| `ktown_needs.gd` | `new(cfg)` (list, rate, fill by act, work, weight, traits, meal, bands, init); `init_person(c, seed)`, `advance(c, minutes, act, labour, role_rate)`, `meal(c, kind)`, `add_mod(c, n, days, why, minute)` (+ angrier), `happiness(c, minute)`, `band`, `efficiency`, `census(people, key_of, minute)`. `c.nd` is pressure 0-100, `c.needs[m]` satisfaction (what C9 reads). Configure a meal to meet the eat and drink meters (`{"full": {"eat": 100, "drink": 100}}`) so two meals a day register |
| `ktown_unrest.gd` | `new(cfg, ruler Callable(demand) -> bool)`; `midnight(day, pool {key: mean happiness}, short {good: kg}, ask Callable(goods) -> sent)` returns events: `stage`, `demand`, `answer`, `mood` {keys, n, days, why}, `strike` {key, days, share}, `treason`; `report()` |
| `ktown_meetings.gd` | `new(list [{id, name, day, every, hour, hours, cheer, days}], call_min)`; `call_due(minute)` (once, call_min ahead), `sitting(minute)`, `hands(minute, n)`, `report()` |
| `ktown_crisis.gd` | `new(kinds)` (blight, flood, fever by default); `start(kind, minute, days, opt)`, `factor(work_kind, minute)` (multiply production), `active`, `ended`, `report`. The host applies `mood` with `add_mod` |
| `ktown_facing.gd` | `new(FACING)` (what there is to look at, `[u, v]` or `[u0, v0, u1, v1]` in the lot's frame, or a field's row angle, by the lot's key or the place's kind; what is in the place's `containers` counts too, and with neither its middle). `at(place, spot, seed, act)` in `_assign`: the heading to keep (`c["face"]`); `leg(path, i, otherwise)` for who waits to set off. Each frame `stand(slot, heading, place, spot, act)` for a body that stands, `here(...)` for one that sits, then `turn(npcs, _slot_to_cit, dt)` before `step_external_pool`. A place's `look` is the one point its people look to |
| `ktown_footing.gd` | `new(town, ground)` once both are built, each with `laid_down = []`; `feet(e, pos, yaw, moving, near)` each frame as the y of `world_pos`, with `exact_y` true; `stands(q, near)` and `stand(q, near, reach, apart)` for the places' spots and doors; `floor_at(q, near)`. `near`: the height the sim has (a stair, a cave), else NAN (Battered Port, Erewhon). `clear(a, b, near_a, near_b, berth, up)`: can one walk straight there; `way(from, to, near)`: the way on foot to the nearest of some points, round what stands between: slow, so bake it (`godot/tools/bake_battered_port_legs.gd`, read by `battered_port/bp_legs.gd`). `across(a, b)`: does something built stand across a short line in the world, and `dry_at(q)`: the floor there, NAN in water or without room to stand up (Battered Port tries the edges and the wheels of its carts with them) |
| `ktown_store.gd` | stores bounded by kg and m3 (the kit's bulk bins apart): held, room, put with the overflow reported and never written, take; a load's room and scale-down; Skywatch's one-good sections; container rules from `cargo_amounts.json` or the catalog | Esper's `es_goods.gd`, Skywatch's `_place_hold` |
| `ktown_carry.gd` | carriers: loads bounded by strength (`CARRY_KG`) or burden (`pack_cap`, `burden_room`, `fits`); room on arrival (`room_left`, `coming_in`); the one order book (`book`, `want`, `standing`, `want_most`, `claim` with `dist` / `ok` / `max_d`, `take_up`, `landed`, `let_go`, `reroute`, `close_if_done`; `promised_from` / `coming_into` on its "place|good" index; `coming_to_carrier`); carrier kinds porter, cart, team, hoist, ship, caravan, trolley; Longsong's haul levels (`neediest`). The old jobs board, orders and wants wrappers went in step 7c | every town's carriers |
| `ktown_work.gd` | work: the hands present at a post (`hands_present`, `present_by_place`), their share of the posts (`crew_share`), the governor's rate (`rate`), the inputs on hand (`inputs_limit`, `inputs_cap`) | Esper `_produce_hour` |
| `ktown_walk.gd` | the walk graph: nodes with a tag (a tier, a side of the wall, "road") and an optional name, edges with a cost and a kind (stair, tunnel, road, hoist); the nearest node (exact on a grid, by tag, the climb weighed), the nearest on the same level (Longsong); routes by AStar3D on a native graph or A* in script, next-hop trees and the lanes from a node (Dijkstra), all cached; pieces joined; the walk between two places cached by the pair | Longsong's AStar3D and grid, Battered Port's edge kinds, trees and pieces, Esper's lane search, Skywatch's roads |
| `ktown_places.gd` | places as records: by act, open by the hours, the nearest open place by the line or by the walk; standing slots and the town-wide stand grid (no two stands within 0.7 m); Longsong's spot shares and its places' load; one bed a sleeper, the rest away. Where the first spots of a place are its workers', `take_slot(..., first)` deals who comes for company one of those behind them, `room(place, first)` says whether there is one, and `rounds([[x, z, n], ...])` lays the spots of people who stand and talk (Erewhon's `SPOTS`) | Esper's and Battered Port's slots and stands, Longsong's spots and beds |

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
`esper_test` (55), `esper_dead_test`, `esper_fight_test`, `esper_fight_end_test`, `esper_runaway_test`, `esper_kamal_test`, `esper_rigo_test`,
`esper_mouse_test`.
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

### Kautoa (and Valapo), Godot-native, 22 of 23
The isle demo's capital as a native town (`claude/suspicious-mcnulty-c85041`): `settlements/isle-demo/tools/export-godot-town.js`
bakes a town's ground, laid kit pieces (`data/kits/islanders.glb`) and sim records into `godot/data/kautoa` (and
`valapo`; the shared island height is `data/isle-region`). `godot/isle_town.gd` extends `esper.gd` (SIM_LAYER
`isles/is_sim_layer.gd`, INTERIORS `isles/is_interiors.gd`); `kautoa.tscn`, `valapo.tscn`; gallery row "Kautoan
Kingdom" (`native:kautoa`). Audit `tests/kautoa_sim_audit_test.gd` (`--town=`, `--days=`, `--trace=id,id`), the Esper
audit's copy; town test `tests/isle_town_test.gd`. 6040 people, 1188 households: over 4 days 22 of 23, walking 10.6% of
the people's time at 4.29 m a game minute; C9 one household a meal short on day 33.
- **The farmland is a partner, not a walk**: the fields lie 0.6 to 2 km from every home, past a 1x commute. They are a
  `KTownAbstract` ("farms", 900 hands, `fields:<crop>` trades) whose buffalo carts (`CART`, 900 kg / 2.2 m3, crew 1)
  run on the ship machinery (`ships`, `far: "farms"`, port and road minutes) to the store holding least food
  (`_hungriest_store`), take pots, tools and salt out, and pay 80% of their takings back as the farms' rents (the
  land is the crown's: without it the money drains out of the town). They stop bringing staples above
  `FOOD_TARGET` and spice above what the ships will take (G1).
- **Carriers load before they leave**: `_ship_load` LOAD_MIN before casting off, so the falls are seen at the quay; the
  audit's I3 counts a holder's falls booked `exported` that minute as exports, not a remote use.
- **Doors at reach**: a page door farther than reach + 4 m from its lot is pulled in (`doors_pulled_in`); a great house's
  members use the hall's door.
- **The nav graph's lanes**: grid nodes linked within `LINK_M` and, where `_seg_clear` (lot rectangles, Liang-Barsky),
  within `LANE_M`; a walk under `DIRECT_M` with a clear line goes straight; the street is joined by `_entry_nav`.

### The 1x walk: what absorbed it (Kautoa, 2026-12-13)
Kautoa went from 27% of the people's time walking (and 2060 walks past 150 minutes) to 10.6%, with these:
- **Posts near home**: a post only within `COMMUTE_M` (450 m) of home; days off staggered by place (both workers of a
  two-post shop were off on the same day: C7).
- **Porters' beat**: a porter takes only loads whose both ends are within `BEAT_M` of its store (and the drop within
  `BEAT_M + 80` of home), hauls of at most `HAUL_M`; it musters at its store or right after a delivery. A porter's
  load is tracked apart from its basket meal (`c.load`): a delivery once handed over the meal too.
- **Meals where people are**: a worker who lives past `NEAR_M` packs a basket at the house (only at the door, from a
  pantry holding three meals) and eats it at work (eat < 0.45); with none, a bowl at a cookshop within `NEAR_M` by the
  streets (`_meal_shop`, paid; no retry for two hours after one found empty); the larder is eaten only at home, and
  from odds and ends when no one food makes a meal; home late and hungry, it eats before it sleeps.
- **Errands in the quarter**: the household's errand goes only to a food shop within `ERRAND_M` (320 m) of home, from
  home (an errand to nowhere kept a whole household from work all day: the errand comes before work in the chain);
  the hungry walk up to `FAR_ROUTE_M` (720 m) by the streets for a shop or the dole (`_in_reach`), and otherwise go to
  work and buy a bowl there; leisure stays within `LEISURE_M` of the spot and of home, by route.
- **The audit**: `TELEPORT_M` from the sim's walk; `STUCK_MIN` 300 (Kautoa is 2 km across); the entry day owes meals
  by the hours left; reports the walking share, the longest walk, basket meals and walks over 150 minutes.
- **Tried and dropped**: shopkeepers fetching their own stock (porters lost their loads: carried kg halved); stores
  filled to twice a keep (food stuck store to store); the stores selling at the door (shops starved; 659 missed meals);
  a supper rule for all (meals rose 6% and the larders ran out).

Open: Valapo's audit (`--town=valapo`); the farm carts and lakatoi in-world; direct walks may cut lots; the HUD line
still says "caravans"; Nephtos (no site drawing) and the islands' hamlets.

### The Thunderdome (Godot-native, `godot/thunderdome_arena.tscn`, 2026-12-17)

A user of `krator/sim/town/ktown_walk.gd` beside Girder: flights one node per tread on "stair" edges, row lines at deck
height, edge kinds that split the crowd's ways (`walk`, `stair`) from the fighters' and crews' (`gate`); nobody teleports,
the fallen are dragged off. Its director (`arena/arena_plan.gd`) is a pure clock with events; the next set goes in
when the floor is empty (`busy`). Tests: `godot/tests/arena/thunderdome_timetable_test.gd -- --scene` (114),
`arena_cards_test.gd` (each card near its odds, and the terms it is fought on), `thunderdome_bouts_test.gd` (nobody out of the pit, nobody in a beast).
