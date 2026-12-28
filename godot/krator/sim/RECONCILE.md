# One town sim: the audit of every Godot sim, and the plan to reconcile them (2026-12-14)

The owner, 2026-12-14: "audit the most functional versions of the sim together and reconcile them to each other so we
have one sim that covers all cases, without drift or entropy". This file holds three things:

- the audit: what each sim does, and where;
- the drift between the sims, measured;
- the plan: which version of each piece becomes the shared one, the order the work goes in, and the guard that keeps it
  from drifting again.

`PLAN-TOWN.md` stays the design of the rules. This file is the plan for the machinery underneath them.

## 1. The sims, and their families

There are four engines, not one. Each was forked or written fresh, and the forks have drifted.

| Family | Files (lines) | What it is |
|---|---|---|
| **Skywatch** | `skywatch/sw_sim_layer.gd` (11.8k) | The fullest rule set and the reference audit. Its engine was written on its own. |
| **Esper** | `esper/es_sim_layer.gd` (4.0k), `es_goods.gd` | The most complete on the rules, and the only one bounded by drawn containers with KMoney, governor, spoilage, books and KTrade all wired. |
| ↳ Battered Port | `battered_port/bp_sim_layer.gd` (4.4k) | A fork of Esper's layer (not a subclass). It has its own tiered navigation, ships, hoists and carts, and Skywatch's news, unrest, law and prices pasted in. Stock is unbounded and money is floats. |
| ↳ Erewhon | `erewhon/er_sim_layer.gd` (1.1k) | A small rewrite with Esper's API shape. Most hooks are stubs; production runs with nobody there; stock is unbounded. |
| **Longsong** | `oidong/ov_monastery_sim.gd` (1.7k), `ov_monastery_econ.gd` (1.4k) | Driven by the JS plan's export: AStar3D walk and cart graphs, week rotas, KSeats, halls and stalls, porters on haul levels. On the shared governor, spoilage and books, and KMoney. |
| **Girder** | `mavs_refuge/mr_sim_layer.gd` (2.7k), `girder/gi_sim_layer.gd` (2.5k), `pinnacle_rock/pr_sim_layer.gd` (subclass of Girder) | Mav's came first and Girder forked it. No shared module and no KMoney. People teleport into beds and buildings; beds are dealt by modulo; holds are bounded by kg only; production runs with nobody there. |
| Thin layers | `lizardmen/lz_sim_layer.gd`, `warden/wd_sim.gd` | A crowd plus a four-number ledger. |
| Not sims | `krator/isle_sim.gd`, `krator/verge_sim.gd` | Readers and replays of JS exports. |
| Shared renderer | `krator/sim_crowd.gd` (3.5k) | Figures, level of detail and the external pool. It has no economy. |

Note: `.claude/skills/sim-integration/references/modules-and-towns.md` says Battered Port and Erewhon run "through
esper.gd's layer". They run through esper.gd's **host** (`extends "res://esper.gd"`), and each has a layer of its own.

## 2. Drift, measured

The measure: function bodies compared by name, whitespace stripped, with difflib on the lines.

| Pair | Same name | Identical | Diverged (<80%) |
|---|---|---|---|
| Esper / Battered Port | 87 | 20 | 62 |
| Esper / Erewhon | 36 | 3 | 33 |
| Mav's / Girder | 51 | 15 | 18 |
| Skywatch / Battered Port | 40 | 2 | 37 |
| Skywatch / Esper | 14 | 0 | 14 |
| Skywatch / Longsong | 0 | 0 | 0 |

The same jobs are written over and over:

- the route search: 6 versions (Skywatch A*, Esper A*, Battered Port Dijkstra-with-heap, Erewhon Dijkstra, Longsong
  AStar3D, Girder straight lines);
- `get_ledger_report`: 6 versions;
- `_produce_hour`: 5;
- the embodiment pool: 6;
- the EMA price: 4, with two formulas;
- the day's money close: 4;
- `room_for` (min of kg and m³): 4.

Each one fixed in one town stays broken in the rest. That is the entropy the owner means.

## 3. Where each sim stands against the rules (`.claude/skills/sim-integration/SKILL.md`)

| Rule | Skywatch | Esper | B. Port | Erewhon | Longsong | Girder/Mav's |
|---|---|---|---|---|---|---|
| Pace: KGamePace, 72-min day, 4.29 m/min | **no** (80 m/min; 1x = 24 h day) | yes | no (72) | no (72) | yes (carts and caravans own) | no (3.3, 48-min day) |
| Rota and week | KTownRota, in part | own | JSON schedules | own | JSON weeks of any length | own |
| Beds one each, the rest away | own | yes | yes | drawn beds | yes | **modulo-shared** |
| Pathing, no teleports | own A* | A* | tiered Dijkstra | Dijkstra | AStar3D | **straight lines; teleports** |
| Stores bounded by kg and m³ | sections | **containers** | unbounded | unbounded | stores | kg only |
| Goods move by carrier | yes | yes | in part | no porters | yes | in part |
| Work needs a worker there | yes | yes | yes | **no** | crew share | **no** |
| Governor, spoilage, books | yes | yes | no | no | yes | no |
| KMoney | yes | yes | floats | floats | yes | floats |
| Trade window (KTrade) | yes | yes | no | no | yes | no |
| A rules audit test | yes (C, I only) | **yes (full)** | no | no | yes | no |

## 4. The one sim: the best version of each piece becomes the shared one

The shared sim is `krator/sim/town/`, a set of rule modules on plain data, as `PLAN-TOWN.md` already lays down. A town
becomes a **host** that hands those modules its places, people and stores. Its own features (Skywatch's moot, Longsong's
kora, Battered Port's hoists and ships) become opt-in rules on the same data. No town keeps an engine of its own.

| Piece | Shared module | Taken from | Folded in from the others |
|---|---|---|---|
| Pace | `KGamePace` (extend) | KGamePace | Cart, porter (laden), caravan, ship and hoist speeds added to it, so no town hard-codes 68, 84 or 150 m/min |
| Clock and stepping | `ktown_clock.gd` (new) | Esper's slice loop and `jump_to` | Battered Port's due-bucket queue (the cheap way to step 1,500 people); Skywatch's hourly and daily hooks |
| Walk graph | `ktown_walk.gd` (new) | Longsong's AStar3D and grid index (native, fast) | Battered Port's edge kinds and costs (stair, tunnel, hoist, tier); Longsong's cart graph (no stairs, ramps); `_walk_len` |
| Places, spots, seats, beds | `ktown_spots.gd` (begun: a spot each, on Erewhon; Esper, Battered Port and the isles still claim with their own copies) and `ktown_places.gd` (places to stand found round what is built: Girder, Mav's Refuge, Pinnacle Rock) | Esper's slot claim and stand clash | Longsong's spot shares and load; KSeats for every town; one bed per sleeper, the rest away (Longsong) |
| Schedules | `ktown_rota.gd` (extend) | KTownRota | Weeks of any length and the variant offset (Longsong); JSON role schedules (Battered Port, Longsong); feast overrides |
| Needs and meals | `ktown_needs.gd` (new) | Esper's needs (the same keys and rates in four towns) | Meal from a store by kg; where to eat is the host's policy (hall, stall, larder, tavern), picked nearest by the walk; the walk held until fed (Longsong) |
| Stores | `ktown_store.gd` (new) | Esper's `es_goods.gd` (containers from the catalog and `cargo_amounts.json`) | Skywatch's sections (one good per section); `held`, `room_for`, `put`, `take`; overflow reported, never written; goods drawn with `instantiate_cargo` |
| Carriers | `ktown_carry.gd` (new) | Skywatch's haul planner (`_plan_hauls`: wants by destination) | Longsong's haul levels; Esper's job claims and bag limits; carts with bed kg and m³ (Skywatch, Longsong); caravans; ships and hoists (Battered Port) as carrier kinds |
| Production | `ktown_work.gd` (new) | Esper's `_produce_hour` (workers there, inputs, room, `gov_k`) | Work skills and pace (Skywatch, 7e43a3810); crew share (Longsong) |
| Governor, spoilage | `ktown_govern.gd`, `ktown_spoil.gd` | as they are | Per-container spoil rates (a cellar is not an open stall) |
| Books | `ktown_books.gd` (extend) | KTownBooks | The residual check with a holdings function (Esper's `_holdings`: stores, bags, carts, caravans), so `get_ledger_report` is written once; a `consumed` kind |
| Money | `ktown_money.gd` (extend) and KMoney | KMoney | Opening a town's accounts, the day's close (tills to treasury, wages: `wage`), one EMA price, `shop_record` for KTrade, written once |
| Embodiment | `KratorSimCrowd.step_external_pool` | as it is | One pool manager in place of six copies of `_update_embodiment` and `_configure_pool` |
| Town features | `ktown_rules/` (new) | each town's | News, unrest and law (Skywatch, already pasted into Battered Port); raids and heat (Esper); moot, Jimjam, kora, wheel, halls, hoists, ships |
| The audit | `tests/sim/town_audit.gd` (new) | Esper's audit (H1, H2, C1-C12, I1-I7, G1, S1, M1, T1) | Skywatch's extra C rules (C3-C5, C10-C13) and I6; thresholds from KGamePace, not 72 or 80 m/min; one host adapter per town |

## 5. The order

The audit comes first, so every later step is measured. Each step keeps every town's audit where it was or better.

1. **One audit for every town.** Write `tests/sim/town_audit.gd`: the union of the rules, with a small adapter each
   town writes. Run it on all six; the table in section 3 becomes its output. Nothing in the sims moves yet.
2. **Pace into KGamePace.** Add the vehicle speeds. Move Battered Port, Erewhon and Girder onto it. Skywatch is the
   owner's decision (section 6, decision 2).
3. **Stores and books.** Write `ktown_store` and the extended `ktown_books`, taken from Esper and proved on Esper: its
   audit must not move. Then Longsong, then Skywatch.
4. **Money.** The day's close, the EMA price and the shop record in `ktown_money`. KMoney for Battered Port, Erewhon and
   Girder.
5. **The walk graph and places.** `ktown_walk` and `ktown_spots`: Longsong first (it is already AStar3D), then Esper,
   Battered Port, Skywatch. Girder's teleports end here.
6. **Needs, meals, carriers, work.** One module each, town by town.
7. **Collapse the forks.** Battered Port and Erewhon become hosts on the shared modules plus their own rules; Girder,
   Mav's and Pinnacle the same. Their copied functions are deleted.
8. **The thin layers.** Lizardmen and Warden take the shared crowd and books when they get a real economy; until then
   they are marked as display only.

## 6. Keeping it from drifting again

- **An ownership lint, `tools/check_sim_drift.py`.** A sim layer may not define a function whose job a shared module
  owns (a list: `find_route`, `room_for`, `get_ledger_report`, `_produce_hour`, `_update_embodiment` and the rest). It
  is ratcheted (`tools/ratchet.py`), so it fails only on what is new, and the count may only fall.
- **One audit.** It runs for every town in the nightly job, with the counts in a budget file that may only fall, as
  the as-built counts do.
- **One test per module** (`tests/sim/ktown_test.gd`, extended). A fix lands in the module once, and every town takes
  it.
- **No new town writes an engine.** A new town starts as a host on `krator/sim/town/`, as a new HTML build starts on
  `core/`.

## 7. Decisions for the owner

**Decided, 2026-12-14 (the owner took each recommendation):**
1. The base engine is Esper; Longsong's AStar3D pathing and Skywatch's haul planner are folded in.
2. Skywatch moves to the shared clock: the 72-minute day and 4.29 m a game minute, its timetable re-planned.
3. Girder, Mav's Refuge and Pinnacle Rock are rebuilt on the shared modules, after Esper, Longsong and Battered Port.
4. This session writes the one audit (step 1) and the store module (step 3); the later steps then go to separate
   sessions, one per module or town.

The questions as they were put:

1. **The base engine.** Which sim the shared pieces are mostly taken from: Esper (the most complete on the rules,
   already on the shared modules and containers), Skywatch (the most features, but its engine was written on its own
   and breaks the pace rules), or Longsong (the fastest pathing, but a JS export feeds it).
2. **Skywatch's clock.** At 1x Skywatch's game day lasts 24 real hours, and its people walk 80 m a game minute. Moving
   it to the 72-minute day and 4.29 m retunes its whole timetable (the Longsong and Esper re-plans of 12-13 were the
   same work).
3. **Girder, Mav's and Pinnacle.** Rebuild them on the shared modules (they break the most rules), or mark them as
   display only until a later pass.
4. **How fast.** One step at a time on this branch, or the steps split across sessions once the audit (step 1) and
   the store module (step 3) are in, since those two set the shape the rest follow.
