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

The table above was read from the code by hand. The one below is the audit's own output.

### 3.1 The one audit's output (step 1, 2026-12-14)

`tests/sim/town_audit.gd` was run on every town through its adapter (`tests/sim/adapters/<town>.gd`, each read-only),
two sim days each (Loj Twenny four, as its own audit runs), headless:

```
& <godot> --headless --path godot --script res://tests/sim/town_audit.gd '--' --town=esper --days=2 --no-desert
& <godot> --headless --path godot --script res://tests/sim/town_audit.gd '--' --town=longsong --days=2 --no-flora --no-villages --no-shrines
& <godot> --headless --path godot --script res://tests/sim/town_audit.gd '--' --town=skywatch --days=2
& <godot> --headless --path godot --script res://tests/sim/town_audit.gd '--' --town=battered_port --days=2 --no-flora --no-crowd
& <godot> --headless --path godot --script res://tests/sim/town_audit.gd '--' --town=erewhon --days=2 --no-crowd
& <godot> --headless --path godot --script res://tests/sim/town_audit.gd '--' --town=girder --days=2
& <godot> --headless --path godot --script res://tests/sim/town_audit.gd '--' --town=mavs_refuge --days=2
& <godot> --headless --path godot --script res://tests/sim/town_audit.gd '--' --town=pinnacle_rock --days=2
& <godot> --headless --path godot --script res://tests/sim/town_audit.gd '--' --town=loj_twenny --days=4 --no-crowd
```

FAIL n is the count of findings the runner reports for the rule. MISS means the town cannot be read on that rule: the
system is missing, which is a finding too.

| Rule | Esper | Longsong | Loj Twenny | Skywatch | B. Port | Erewhon | Girder | Mav's | Pinnacle |
|---|---|---|---|---|---|---|---|---|---|
| P1 pace | PASS | PASS | **FAIL 1** | **FAIL 1** | **FAIL 1** | **FAIL 1** | **FAIL 1** | PASS | **FAIL 1** |
| H1 day fixed | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS |
| H2 two clocks | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS |
| C1 teleport | PASS | PASS | PASS | PASS | **FAIL 2** | PASS | **FAIL 12928** | PASS | **FAIL 35824** |
| C6a stuck walking | PASS | PASS | PASS | PASS | **FAIL 20** | PASS | **FAIL 72** | PASS | **FAIL 315** |
| C6b walking share | **FAIL 1** | PASS | PASS | PASS | MISS | MISS | **FAIL 1** | PASS | **FAIL 1** |
| C7 work | PASS | PASS | PASS | PASS | PASS | PASS | **FAIL 60** | PASS | **FAIL 18** |
| C8 off bed | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS |
| C8 housed past beds | PASS | PASS | PASS | PASS | PASS | **FAIL 1** | **FAIL 1** | PASS | **FAIL 1** |
| C9 meals | PASS | **FAIL 1** | PASS | PASS | **FAIL 50** | **FAIL 12** | **FAIL 2288** | **FAIL 27** | **FAIL 7800** |
| C10 seats | PASS | PASS | PASS | MISS | MISS | MISS | PASS | PASS | PASS |
| C11 stacked | PASS | PASS | PASS | MISS | **FAIL 4246** | MISS | **FAIL 108391** | **FAIL 7167** | **FAIL 405349** |
| I1 lost | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS |
| I2 teleport | PASS | **FAIL 84** | PASS | **FAIL 649** | **FAIL 2060** | **FAIL 47** | **FAIL 1765** | PASS | **FAIL 1068** |
| I3 used remote | PASS | **FAIL 792** | PASS | **FAIL 6** | PASS | **FAIL 38** | **FAIL 240** | PASS | **FAIL 1493** |
| I4 over containers | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS |
| I4 no containers | PASS | PASS | PASS | PASS | **FAIL 69748** | **FAIL 7774** | **FAIL 11326** | PASS | **FAIL 9085** |
| I4 holding assumed | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS |
| I5 cart over | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS |
| I5 no mass limit | PASS | PASS | PASS | PASS | **FAIL 3131** | **FAIL 204** | **FAIL 6336** | PASS | **FAIL 6336** |
| I7 conjured | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS |
| G1 ungoverned | PASS | PASS | PASS | PASS | **FAIL 11** | PASS | **FAIL 1** | PASS | **FAIL 1** |
| S1 no spoilage | PASS | PASS | PASS | PASS | MISS | MISS | PASS | PASS | PASS |
| M1 money books | PASS | PASS | PASS | PASS | **FAIL 1** | **FAIL 1** | **FAIL 1** | PASS | **FAIL 1** |
| T1 trade | PASS | PASS | PASS | PASS | **FAIL 1** | **FAIL 1** | **FAIL 1** | PASS | **FAIL 1** |
| **Total (of 25)** | 24 / 1 / 0 | 22 / 3 / 0 | 24 / 1 / 0 | 20 / 3 / 2 | 11 / 11 / 3 | 12 / 9 / 4 | 10 / 15 / 0 | 23 / 2 / 0 (7b) | 10 / 15 / 0 |

(Totals are passed / failed / missing.)

**Esper is unchanged.** Its own audit (`tests/esper_sim_audit_test.gd --no-desert --days=2`), run in the same checkout,
gives 23 passed and 1 failed (C6b, 16.2% of the town's time on the way). The runner gives the same verdict on every rule
the two share, with the same counts (755 people, 5013 meals, 8101 drinks, 216 purchases, 4 caravan trades). P1 is the
runner's own rule, and Esper passes it.

**How to read the rest.** Where a town's own audit reads a rule differently from the runner, a different verdict is
expected:
- **Longsong.** I2, I3 and I7 are read holder by holder here. The town's own audit checks porter and cart hand-overs at
  any of a depot's points (I2), tsampa used against meals (I3), and a crew at the works (I7). The runner puts a depot at
  one point a minute, so its I2 (carts unloading 20-39 m from the depot's point) and I3 (the halls' lamp oil, ink and
  incense used up hourly) are partly an artefact of that point. They are also partly real: the halls' upkeep goods are
  used with nobody at the depot. C9: one pilgrim ate once on day 31. Positions are plan (x, z); the rock's heights are
  dropped.
- **Skywatch.** P1 is a real finding: 80 m a game minute, not 4.29 (decision 2). The runner's C1 bound comes from the
  town's own pace, so C1 passes at 103 m a minute. C6a waits 90 minutes, where the town flags 10 minutes standing still.
  C7 asks for someone at each work place each day, where the town wants 240 minutes of work each. C9 is per day, where
  the town counts over the whole run. I2 allows 12 m from a single point, where the town allows 12, 25 or 60 m over cart
  bays and wagons. Most of its 649 are carts and caravans unloading at the caravanserai. Carts and wagons are counted in
  units, not kg. C10 and C11 are MISS because the town has no KSeats and no stacking check. The town-only rules (C2-C5,
  C6c, C6d, C12, C13, I6) have no runner rule yet.
- **Battered Port.** No walk share, seats or spoilage are kept (MISS). Ships' holds have no load limit, and no place
  has containers. Goods move between stocks without a carrier (hoist cradles, stores to shops), which shows as I2. A
  cradle sampled once a minute may sit short of its head, so some I2 lines may come from that.
- **Erewhon.** No walk share, seats, stacking or spoilage (MISS). C8 off bed passes by construction (sleepers are put on
  their bed). Its 88 unbedded people share beds dealt by modulo. Inputs are used up at the works with nobody there (I3).
- **Loj Twenny** (`godot/loj_twenny/`, merged from `claude/ecstatic-kalam-5cf909` on 2026-12-14; it had been ported
  on 12-13 but never merged). Its own audit (`tests/loj_twenny_sim_audit_test.gd --days=4 --no-crowd`) gives 23 of 23,
  and the runner gives the same verdict on every rule the two share, with the same counts (2042 meals, 2008 drinks).
  It fails only P1: it walks at 1.3 m/s (3.90 m a game minute), not KGamePace's 1.43. It also brought shared people
  modules to `krator/sim/town/` (`ktown_needs`, `ktown_unrest`, `ktown_crisis`, `ktown_meetings`), so section 4's
  needs module starts from them, not from scratch.
- **Mav's Refuge and Pinnacle Rock** are read through Girder's adapter (Mav's overrides its porters, goods and a third
  money pot; Pinnacle's sim subclasses Girder's and changes only its census). Both break the same rules as Girder.
- **Girder's sim is not repeatable.** Three runs of the same build gave I2 counts of 1765, 1764 and 1811, with every
  verdict the same. A gate on counts needs a repeatable sim; Girder's rebuild (decision 3) has to fix that first.
- **Girder.** C8 off bed passes by construction (sleepers are set on their bed); C1 counts those jumps instead. It
  keeps no per-person meal count, so C9 is read from the household pantries, and drinks equal meals. Porters and
  convoys have no load limit, and stalls have no containers. Its route failures cannot be read (no route search).

- **Kautoa and Valapo** (added 2026-12-17 for step 7b; `tests/sim/adapters/kautoa.gd`, one adapter, `--town=kautoa`
  or `--town=valapo`; `--days=2 --no-flora`). Base (`2c2593bfe`, before the town moved): **Kautoa 24 / 1 / 0**
  (I3 4), 6040 people, walking 14.9%, 41531 meals, 65735 drinks, 1832 carried loads (38411 kg), 2 days in 503 s;
  **Valapo 24 / 1 / 0** (I3 1), 2095 people, walking 12.0%, 2 days in 178 s. Every I3 line is a farm cart or a hull
  casting off: the hold leaves `holders()` in the minute it is booked `exported`, in a minute someone eats the same
  good. Kautoa's own audit (`tests/kautoa_sim_audit_test.gd`, 23 / 0) skips falls the minute's exports cover; the
  runner does not yet (a runner gap, sent to the master session). The runner's verdict is the town's own on every other
  rule.

The runner takes two optional fields from an adapter's `person()`: `m_min`, the pace a person moves at now when it is
faster than a walk (a run, a ride, a cart, a hoist), so the C1 bound is that pace × 1.25 + 3 m; and `dead` /
`away_day`, which skip the person for C9.

## 4. The one sim: the best version of each piece becomes the shared one

The shared sim is `krator/sim/town/`, a set of rule modules on plain data, as `PLAN-TOWN.md` already lays down. A town
becomes a **host** that hands those modules its places, people and stores. Its own features (Skywatch's moot, Longsong's
kora, Battered Port's hoists and ships) become opt-in rules on the same data. No town keeps an engine of its own.

| Piece | Shared module | Taken from | Folded in from the others |
|---|---|---|---|
| Pace | `KGamePace` (extend) | KGamePace | Cart, porter (laden), caravan, ship and hoist speeds added to it, so no town hard-codes 68, 84 or 150 m/min |
| Clock and stepping | `ktown_clock.gd` (new) | Esper's slice loop and `jump_to` | Battered Port's due-bucket queue (the cheap way to step 1,500 people); Skywatch's hourly and daily hooks |
| Walk graph | `ktown_walk.gd` (new) | Longsong's AStar3D and grid index (native, fast) | Battered Port's edge kinds and costs (stair, tunnel, hoist, tier); Longsong's cart graph (no stairs, ramps); `_walk_len` |
| Places, spots, seats, beds | `ktown_places.gd` (new) and `ktown_standing.gd` (places to stand found round what is built: Girder, Mav's Refuge, Pinnacle Rock) | Esper's slot claim and stand clash | Longsong's spot shares and load; KSeats for every town; one bed per sleeper, the rest away (Longsong) |
| Schedules | `ktown_rota.gd` (extend) | KTownRota | Weeks of any length and the variant offset (Longsong); JSON role schedules (Battered Port, Longsong); feast overrides |
| Needs and meals | `ktown_needs.gd` (new) | Esper's needs (the same keys and rates in four towns) | Meal from a store by kg; where to eat is the host's policy (hall, stall, larder, tavern), picked nearest by the walk; the walk held until fed (Longsong) |
| Stores | `ktown_store.gd` (new) | Esper's `es_goods.gd` (containers from the catalog and `cargo_amounts.json`) | Skywatch's sections (one good per section); `held`, `room_for`, `put`, `take`; overflow reported, never written; goods drawn with `instantiate_cargo` |
| Carriers | `ktown_carry.gd` (new) | Skywatch's haul planner (`_plan_hauls`: wants by destination) | Longsong's haul levels; Esper's job claims and bag limits; carts with bed kg and m³ (Skywatch, Longsong); caravans; ships and hoists (Battered Port) as carrier kinds |
| Production | `ktown_work.gd` (new) | Esper's `_produce_hour` (workers there, inputs, room, `gov_k`) | Work skills and pace (Skywatch, 7e43a3810); crew share (Longsong) |
| Governor, spoilage | `ktown_govern.gd`, `ktown_spoil.gd` | as they are | Per-container spoil rates (a cellar is not an open stall) |
| Books | `ktown_books.gd` (extend) | KTownBooks | The residual check with a holdings function (Esper's `_holdings`: stores, bags, carts, caravans), so `get_ledger_report` is written once; a `consumed` kind |
| Money | `ktown_money.gd` (extend) and KMoney | KMoney | Opening a town's accounts, the day's close (tills to treasury, wages: `wage`), one EMA price, `shop_record` for KTrade, written once |
| Movement | `KMover` (`krator/kmover.gd`, new; towns, the open world and its sites) | Skywatch's path sampling | Every pass that set `pos` (beds, pairs, seats, bays, hoists) says where it wants the agent; the mover takes it there at its speed, counts a catch-up, and names a warp |
| Embodiment | `KratorSimCrowd.step_external_pool` | as it is | One pool manager in place of six copies of `_update_embodiment` and `_configure_pool` |
| Town features | `ktown_rules/` (new) | each town's | News, unrest and law (Skywatch, already pasted into Battered Port); raids and heat (Esper); moot, Jimjam, kora, wheel, halls, hoists, ships |
| The audit | `tests/sim/town_audit.gd` (new) | Esper's audit (H1, H2, C1-C12, I1-I7, G1, S1, M1, T1) | Skywatch's extra C rules (C3-C5, C10-C13) and I6; thresholds from KGamePace, not 72 or 80 m/min; one host adapter per town |

## 5. The order

The audit comes first, so every later step is measured. Each step keeps every town's audit where it was or better.

1. **One audit for every town.** Write `tests/sim/town_audit.gd`: the union of the rules, with a small adapter each
   town writes. Run it on all six; the table in section 3 becomes its output. Nothing in the sims moves yet.
2. **Pace into KGamePace.** Add the vehicle speeds. Move Battered Port, Erewhon and Girder onto it. Skywatch is the
   owner's decision (section 6, decision 2).
   **In progress (2026-12-14; the owner: "Skywatch goes on the same pace as everywhere else").** KGamePace gains the
   registry's `town.porter_ms` (1.2), `town.cart_ms` (1.4), `town.caravan_ms` (1.3) and `town.ship_ms` (2.5), with
   `m_per_min`, `game_min` (a timed thing set in world seconds) and `one_x`. Every town now reads them: Battered Port
   (it walked 72 m a game minute, 24 m/s at 1x; its hoist keeps PLAN's 90 s lift and 4-minute cycle in world seconds),
   Erewhon (72), Girder, Mav's Refuge and Pinnacle Rock (3.3, set for the 48-minute day), Loj Twenny (1.3 m/s),
   Longsong's carts and caravans (68 and 52: 23 and 17 m/s), and Skywatch (80 m a game minute on a 24-hour day: its 1x
   is now the 72-minute day, its buttons multiples of it, its lifts, wagon turns, cart gap and a guard's chase kept at
   their real length). Every town passes P1. What the one pace showed, and what was fixed on the way:
   - Battered Port: carters were put at their cart from the yard and back (hidden by a 93 m teleport bound); they walk
     to it and from it now, and stay with it until the trip ends. A hoist's 30 riders stood on one point, now for 30
     minutes and more: they queue and ride on seats. Workers carry a pail (two meals from the pantry) and eat it at the
     post. Runner: 13 passed, 9 failed, 3 missing (was 11 / 11 / 3); C1 2 -> 0, C11 4246 -> 103, G1 11 -> 1. Worse:
     C9 50 -> 1354 (factors eat once on the half day the run starts on: their noon meal is a walk home), C7 0 -> 15
     (rim posts nobody reached on day 31), I2 the pail filled 19-22 m from the pantry's door point.
   - Erewhon: posts were dealt in list order; each adult takes the nearest free post now. 12 / 9 / 4 as before; C6a
     0 -> 244 (walks over 90 minutes), C9 12 -> 41.
   - Girder, Mav's Refuge, Pinnacle Rock: 11 / 14 / 0 each (P1 passes; the rest as before, within Girder's noise).
   - Loj Twenny: 25 / 0 / 0. Longsong: 22 / 3 / 0 (C9 1 -> 7, I2 84 -> 5).
   - Skywatch: runner 18 / 5 / 2 (was 20 / 3 / 2): C1 teleport 414 (stallholders and elders put on their caravanserai
     beds), C6b walking share, C9 meals. Its own audit 33 / 11: C6d long walk (its limit is 30 game minutes, 2.4 km at the
     old pace, 130 m now) and C11 bag slow home (90 minutes) are limits set in game minutes for the old pace; its farm
     households walk 540-580 m to market, over two hours each way. This is the timetable re-plan decision 2 names, as
     Esper's and Longsong's were on 12-13.
   The re-plans so far (2026-12-15): Skywatch's limits rebased (a long walk is 2.4 km, a bag's way home is its limit
   plus the walk; free time goes no further than an hour's walk, a social visit to a neighbour's house in its place;
   eating out only when no food is at home; sleepers walk to the bed they claim; carts park where they were last drawn
   and set out from there; conversation pairs dropped when their spots are out of reach). Own audit 33 / 11 -> 38 / 6:
   C1, C2 hop and C2 cart hop pass; left C7 (undercroft porters), C8 sleep 5, C9 1 (a night sight-keeper), C10 62%
   social (wants 80%), I2 1, I3 2. Its runner 20 / 3 / 2. Erewhon: posts dealt by the shortest walk over the whole
   town (not person by person), social visits within an hour's walk, shopping at the nearest shop with food: C6a 244
   -> 9 (askari's walks to one shop). Battered Port: carters held with their cart, pails for the town's first morning;
   its C9 177 (day 31: terrace growers, guards, mariners) now read from meals the layer counts where they are had,
   not from a rise in the lazy need (which missed a meal begun with the stored need high). The runner judges a day's
   meals only when the run saw it from before 07:00, and tallies C9 by day and role.
   Still to do: Battered Port's meals and rim posts (C7), Erewhon's I2 and I3, Skywatch's C10 and C7.
2a. **One mover (`krator/kmover.gd`, `KMover`; 2026-12-14).** The one pace showed that no sim moves its people as units
   with a speed: each computes a spot from a task's path and times, and then pass after pass writes `pos` straight (a
   bed claimed 36 m off, a conversation pair revived on spots from an earlier visit 12 m off, a cart put in a new bay
   30 m off, a hoist's riders on one seat, a pail filled in a hand 20 m from the pantry). Each was hidden by the old
   pace's teleport bound, and each patch in step 2 fixed one pass while the next did the same. The owner: "if the
   citizens were locked in as units with their walk speed teleportation shouldn't be a thing at all"; and the mover
   "should be able to govern movement in both the towns and the open world plus its various sites". So:
   - `KMover` is the only writer of where an agent is drawn: a sim says where each wants to be; `follow(a, want, now,
     m_min, book)` moves what is drawn toward it at the agent's speed and never faster (a frame's reach is the speed x
     the minutes x 1.25, plus 1.2 m of slack for a wander, a step, a snap). Speeds by kind from KGamePace (`m_min`:
     walk, porter, cart, caravan, ship), so no caller writes a number.
   - A wanted spot out of reach is gone to at that speed: a **catch-up**, counted in the caller's book with examples,
     because a rule put the agent somewhere with no way; the fix still belongs in that rule. Nothing is drawn jumping
     while it is found.
   - A jump the game means is `warp(a, why)`: set-up, a fast-travel ride (the fast-travel rule: no teleport, but a
     ride's arrival is its own), a streamed region coming in, a body taken away. Time going back (a reload, an earlier
     hour) is a warp. Warps are counted apart, by why.
   - Plain data on the agent's dictionary (`mv_at`, `mv_t`) and a book per world, so the open world, a site and a town
     inside the open world keep their own counts; nothing touches a node. Test: `tests/sim/ktown_test.gd` `_mover`.
   - Adoption: Skywatch first (its citizens and carts, after its poses and headway; its runner and own audit print the
     catch-ups), then Battered Port and Erewhon, then each town as step 5 gives it the walk graph; the open world's
     crowds, caravans and camps when they are embodied. A town is on the mover when it writes no drawn position
     anywhere else (the drift lint, section 6, gets `pos` writes outside the pose pass).
   - **On it (2026-12-15):** Skywatch (citizens and carts; set-up warps for both), Battered Port and Erewhon. In these
     two the task's spot became `_want_pos` and `citizen_pos` returns what is drawn: a pose pass at the end of each
     `step_minutes` runs every citizen through `follow`, so every rule that asks where someone is (the law's reach, a
     cart's boarding, the audit) gets the drawn spot. Battered Port's pace is the citizen's own (a run under the bell),
     a cart's for a carter, or a ride's (a stage of a minute or more faster than walking: the hoist's cradle); Erewhon's
     clock set over 12 hours is a warp ("jump"). Their runners print the mover's line. A Battered Port walk starts
     where the body is drawn (within 25 m of its spot), so the wanted way never hops ahead of it. Battered Port also
     deals its posts by distance over the whole town (`_deal_posts`: every adult-post pair, nearest first; a tier
     change costs 300 m) instead of person by person, which left rim posts empty.
     First runs (2 days, 2026-12-15): Skywatch's carts catch up at most 23 m (was 203); Battered Port 278 catch-ups,
     mean 8 m, C7 17 -> 1, C9 177 -> 10 (guards 9), but I2 33 -> 246 (pails and loads handed while the drawn body
     still walked the last metres: the start-from-the-body fix above is for this); Erewhon 0 catch-ups, I2 55 -> 54.
     Skywatch's I2 (649 in the table above, 260 before the mover): every hand-over was made at the cart's timetabled
     arrival, wherever it was drawn. A cart now takes or hands its load only when KMover has brought it to its wanted
     spot (`_cart_at_want`): 228, and Skywatch's own audit's I2 passes. (Waiting too for the way's end, the bay, cost
     29 deliveries in two days and moved nothing: dropped.) The rest was the runner: it put a place at one point,
     chosen each minute by whoever stood nearest, and read a pickup against the point of the minute before the cart
     came. A holder may now give all its points (`[pos, goods, [points]]`; the runner takes the nearest pair,
     `_pts_gap`), as the town's own audit takes a hand-over at any of a depot's points: Skywatch's places give their
     door, centre, spots and bays, a caravan each wagon, Battered Port's places their door, centre and spots and its
     pantries the house's spots and beds. Skywatch's I2 228 -> 6, its I3 passes: left, caravan 2 loading at the
     caravanserai from 13 m (its nearest wagon to any of the depot's points) and one cart 14 m off. Battered Port's
     I2 221 -> 30: porters putting loads into `cove:1` from 157-173 m, at night. A porter whose ship sailed before
     its outbound came aboard had the load written into the ship's store from the berth; `_porter_drop` now sets a
     load down only where the porter stands, else sends it on to the store as its next task
     (`porter_carried_back`): I2 30 -> 4. Left: the hoist's cradle loaded straight from `cove:1`'s stock 62-170 m
     off (no one carries it to the foot), and a store-to-store move of 7 kg over 305 m (`cove:1` to `cove:14`).
     C11 stacked 23 -> 40 in the same run.
     The hoists now work from their feet: a cradle lifts what is at its foot and sets down there what it lowers (the
     kinds lowered kept apart, `landed`); the quay's porters carry the rim's goods from the quay to a foot with less
     than a cradle waiting ("feed") and, before any ship's work, what was lowered from the foot to the quay
     ("unfeed"); a foot holds two cradles' loads set down, and a cradle lowers nothing past that. A hoist's crew no
     longer goes off carrying for the ships: the cradles had stood for want of a crew (3 runs in two days). Two
     days: 18 runs (120 kg up, 721 down), the feet left with 10 kg, I2 4 -> 1 (two porters 16 m apart), C7 passes,
     14 pass. The 305 m store-to-store move did not come up in this run. The runner prints the feet's line.
     Skywatch's own audit 39 / 5 -> 44 / 0 (2026-12-16); the runner 21 / 2 as before (C9 one sentinel's drink on
     the first day, I2 the caravanserai's loads to caravan 2 at 13 m). Free time and eating out were limited by
     the straight line and a third, which made the Fire-Court an hour from the west farms when the way round is 106
     minutes: the farms walked there each evening and slept 4.5 h (C8 5). `_walk_min_est` now takes the longer of
     the route's length on the ways (cached a pair of places) and the line with its climb weighed (the route alone
     sent folk up the mesa: walking share 16.3%). A farm's evening company is the next farm's: the neighbour
     fallback took only `home`s (no farmhouse ever qualified), and an evening's call on a neighbour within 25
     minutes is made once a day by one whose venue is out of reach (C10 62% -> 80%+). Ambro sleeps the morning out
     after a vigil (C8). The pilgrims are served only where someone is at work (I3: the inn's flatbread and the
     serai's almanacs went with nobody there). The own audit counts a porter on the carry, and the rear of a crate,
     as at work and loaded (C7, C13: the walk is the work; the lead held the whole crate on its books).
     Battered Port (2026-12-16): C9 passes (9 -> 0), C6a 6, 14 pass and 8 fail. The guards eating once were walking
     four hours between home, post and drink: a Ring guard is given the guard post nearest its door (by seed alone
     it was any post on its tier), a watch drinks the water kept at its post, and a post is dealt only within an
     hour and a half's walk (`POST_MAX_MIN`, by the routes with the stair and the hoist; 102 posts stay open). That
     shortened the longest commute, the runner's stuck bound, 695 -> 248 min, and showed 150 walks of four hours
     the old bound hid. Their cause: a walk started from the citizen's spot and ended at the place's spot, and a
     spot can snap to a stretch of path that meets the rest only by the hoists, so a walk reckoned an hour went
     round by the cradles in six. A walk now leaves by its place's door and comes in by the destination's door,
     as `_walk_between` reckons it (cached a pair); places for drink and company are chosen by that walk, not the
     line and 300 m a climb; the landing bell calls to the wall and the sally only those within an hour
     (`RAID_REACH_MIN`, measured afresh: the wall moves with each landing), and one too far from home shelters
     where it stands. Two days: C6a 150 -> 6 (guards and riggers going home to bed), 23 hoist runs (420 up), I2 3.
     Left: I2's three are the restock (`_end_of_day`): a shop or works draws from the store holding most of a good,
     a move between two stocks with no carrier, so `cove:14` takes paktong and jade from the quay 305 m off; it
     wants carriers like the hoist feed. The adapter's `--trace=<role>` and `--trace-id=<id>` print a citizen's
     assignments with each walk's length and minutes.
     Carried (2026-12-16): those three were not the restock but `_trade`: a vault lugger short of its outbound had
     the shortfall written from the quay into the vault (`cove:14`, 305 m). Every move between two stocks of the
     hour (`_produce_hour`: made goods to their store, a shop's or works' restock from its store) and the vault's
     shortfall is now a delivery order (`deliveries`, one a source, end and good, its amount the hour's want) unless
     the two doors are within 10 m. A place's own hands carry its orders within an hour's walk (`_hand_job`, one
     hand an order at a time), the cove's porters take the rest of the cove's after the ships and the hoists, the
     rim's carts the rest of the rim's beside the hoist runs; a restock is paid for as each load is set down. A
     restock is drawn only from its own tier (the hoists carry between them). Two days: I2 3 -> 1 (two citizens 12
     m apart, there before), I1 and I7 pass, C7 and C9 pass, 253 loads carried (239 by hands), 499 porter trips (was
     273), made 8653 kg (was 9011: the hands leave the bench to carry), 22 hoist runs. Left: the rim's made goods
     outrun its carriers (238 orders open, 5 t ready at the works at the end); C11 66 (it has read 31 to 66 across
     this round's runs: it prints counts, not places); C6a 8.
     The rim's backlog was the terraces' crops, about 80 kg a farm, bound for the rim store holding most of the
     good: over an hour's walk for most of the rim (217 of 238 open orders), so no hand took them. Made goods now go
     to the store of the tier nearest by the walk (`_nearest_store`, 23 on the rim). Two days: 666 loads carried
     (676 hand jobs), the rim's open orders 238 -> 84 (5 t -> 566 kg ready), made 8445 kg. I2 4: carriers 12-18 m
     apart, a load set down at a store and another taken up there in the same minute (the store's diff nets to
     nothing, so the runner pairs the two hands): the runner's inference, not a move with no carrier.
     Erewhon (2026-12-16): C6a passes, the adapter's flat 90-minute bound (written for the 72 m minute: at the one
     pace it is 386 m, the mint's haul to the halt) is now the town's longest given walk by its routes, a commute or
     a store's haul to the caravan's halt, plus 15 (148 min). I3 passes: a works made round the clock with nobody in
     it (the salt and the water used at lots 31, 32, 40 at night); it now makes as much as the hands arrived at work
     fill its posts, as Esper's and Battered Port's do. Made 5873 -> 2602 kg in two days, C9 passes. 16 pass, 5 fail
     (C8 housed past beds: 85 without a bed of their own; I4, I5, M1, T1 as before).
     Erewhon's beds: the furnishing plan (`XaFurnish.plan_lot`) gives some points twice (a shared room's beds laid
     over the room's own: 50), and a house's census ran past its beds, the rest put on a bed already taken
     (`beds[k % beds.size()]`). A bed point now serves one sleeper, a house holds as many as its beds, and those
     over are lodged in houses of the same shore with beds to spare (55; none left without a bed). Two days: C8
     passes, 17 pass and 4 fail (I4 containers, I5 mass limits, M1 KMoney, T1 the trade screen: the town-wide
     modules). C6a read 4 in one run between (lodgers buying across the town at night) and 0 in the next.
     Battered Port's C6a and C11 (2026-12-16). The riggers' four-hour walks were to hoist 1's foot: 77 m from the
     quay as the crow flies and 311 minutes by the routes, up hoist 0, across the rim and down hoist 1. The cove's
     ways lay in 23 pieces where two ways met just past the 8.5 m join (3-10 m, one 23 m), held together only by the
     hoists, so `_bridge_components` (which joins pieces of the whole graph) never saw them. `_bridge_cove_pieces`
     joins each piece the cove's walks do not reach to the largest at its nearest pair of nodes, up to 40 m
     (`COVE_GAP_MAX`; the gaps are reported), and the vault's passage is now joined at its far end as well as its
     mouth. Quay to hoist 1's foot 311 -> 26 min, hoist 2's 308 -> 63. C11: the market hall's crowd (rim:13, slots
     400-1060) stood two to a place, `_assign` giving up the search for a clear stand at slot 400; an outdoor venue
     with `CROWD_MAX` (300) is now passed over for the next. Two days: C6a 7 -> 0, C11 52 -> 7 (carts standing on
     one point at a hoist head), I2 passes, 26 hoist runs (754 kg up, was 443), 16 pass and 6 fail (C11, I4, I5, G1
     with superconductors now piling up beside tea and the rest, M1, T1). The runner prints the quay's walk to each
     hoist foot, the cove's joins and which pairs stand stacked.
     The town-wide modules (2026-12-16). Erewhon's money is on KMoney: the treasury, a till a place, a household's
     purse, a train's road account (opened and minted as it comes in, burned as it goes), the player's purse. Every
     payment is `_pay`; the old fields (`money["treasury"]`, a place's `cash`, a `purse`) are kept as mirrors of the
     balances, which the runner now checks (`money_mirror_off`: a field written past the accounts fails M1). The
     market's hands offer a Trade, and `shop_record`, `get_player_inv` and `book_player_trade` give the host's trade
     window (esper.gd `open_esper_trade`) the market's stock and till; a purchase books the goods out and the
     player's coin in (the player's purse is not the town's). Two days: M1 and T1 pass, 19 pass and 2 fail (I4 no
     containers, I5 no mass limit); C6b, C10, C11 and S1 the town cannot yet say.
     Spoilage: each night `KTownSpoil.night` rots the perishables of the places' stocks (fruit 4%, fish 1%, grain
     0.2%; the households' larders not), booked as spoiled. The runner's I3 leaves a good's falls alone in a minute
     its spoiled column rose (the nightly sweep is rot, not a use). Two days: 20 pass, 2 fail (I4, I5).
     The train's packs have a burden: `PACK_KG` 450 a pack glyptodont (a two-tonne beast carries a fifth of its
     weight), five carrying packs and the lead beast the howdah, 2250 kg. The town's sales to a train are cut to its
     room less what is aboard and on its way in the hands (`coming_kg`); a load that comes when the packs are full stays
     at the halt. Two days: I5 passes, 21 pass and 1 fails (I4 no containers).
   - Battered Port, the town-wide modules (2026-12-16). Money on KMoney as Erewhon's (a ship's account of the sea's,
     minted as it berths and burned as it sails; the bounty minted into the treasury, rounded to the hundredth); a
     Trade at the market. The governor (`KTownGovern`, hourly) sets each works' rate, and a works of several goods
     (the terraces: sweet potato, taro, tea) puts its hands by each good's multiplier, none on a good held past twice
     its target: tea had piled 235 to 2200 kg on the food's demand. The Council's factors buy of a ship's cargo what
     the lines carry out (two visits' worth) or the town uses (the governor's target), and a shelf of 40 kg; the rest
     stays aboard and sails on, booked out as it goes (alabaster, circuit glass, whale oil had piled with no outlet).
     Spoilage nightly (fish 6%, roots 1%, alecap 3%, grain 0.2%). Hulls have a burden (`HOLD_KG`: skiff 1.5 t, lugger
     8 t, galley 30 t, whaler 40 t) and the outbound is cut to the room. The runner passes a hand-over between two
     carriers through a store in one minute (the store's count does not move) when a place holding the good stands
     within reach of both. Two days: G1, S1, M1, T1, I5 pass; 21 pass, 2 fail (C11 8 pairs, I4 no containers).
   - Containers, both towns (2026-12-16). A place that keeps goods holds them in drawn containers, and its room is what
     they hold (`KTownStore`: `put` what fits, never more). Erewhon (`erewhon/er_goods.gd`): the room's own store
     furniture from Xanadu's furnishing plan (bins, barrel groups, chests, crates, bale racks, vats: their holds added to
     `cargo_amounts.json` from their boxes, the bin and the barrel group as their generic twins) and Xanadu store pieces
     laid along the free walls by the place's kind; `er_interiors` draws the laid ones from the same function. Battered
     Port (`battered_port/bp_goods.gd`): the catalog's sacks, jars, bins and barrel groups along an Eternian room's
     walls (kept off its beds), on an open lot, or in a row at a hoist's landing; the sim lays them and
     `bp_interiors` draws its places' records, on the seated lot's floor. Every write into a stock is a `put`; a carrier
     takes up only what its destination will have room for once what is on its way is in (`room_left`, `_coming`); a
     works or terrace stops when full; a cradle, porter or cart that meets a full store waits to set the rest down;
     Erewhon's hands carry a load the caravan cannot take back to its store. Two days: Erewhon 22 pass, 0 fail (142
     pieces laid, 92 t of room, 20.6 t held); Battered Port I4 passes (2386 pieces, 324 t, 31 t held; 51 porter
     waits). `tests/sim/store_pieces_shots.gd` writes GPU shot jobs looking at a town's laid pieces; the shots are
     owed before the drawing is called right.
     Erewhon's purchases: food bought went straight into the pantry at home while the buyer stood at the shop. It
     now goes into the buyer's bag (`BAG_KG` 8 kg, counted in `_sum_goods`), emptied into the pantry when the buyer
     is home; a hungry citizen with food in the bag goes home to eat. With the food a walk away, every hungry askari
     of the barracks set off for lot 60 (C6a 10 -> 16), so a household sends one shopper for every eight in it and
     the rest wait at home (`_food_coming`). The adapter gives bags as holders and carriers, a pantry the house's
     spots and beds, a place its spots. Two days: I2 63 -> 5 (the caravans loaded from lots 400-500 m off), C6a 6,
     C9 passes, I1 and I7 pass (the ledger closes with the bags).
     Erewhon's caravan bought from the stores across the town into its packs at once. What it buys is now carried
     by the hands at work where it is kept (`HAUL_KG` 30 kg each) to a beast of the train at the halt
     (`_caravan_halt`, the place nearest its route's end), and paid for as it comes aboard (`_haul_done`; one that
     comes after the train has gone stays in the halt's stock). The adapter gives each beast as a point of the
     caravan and the hands' loads as holders and carriers. Two days: I2 passes, 14 pass, 7 fail; C6a 6 -> 11, the 5
     new being those hands: the mint (lot 5) is more than 90 minutes' walk from the halt at the one pace (386 m),
     so carrying its pottery is a walk C6a reads as stuck.
     `--lines=N` prints N example lines a rule. Battered Port's guards keep no tune
     schedule, so three meal hours round the watch were given them (`_sched_act`): C9 10 -> 7, all still guards
     eating once on day 31 with their pantries never empty (no dole, no purchase in the run): a guard's day needs
     tracing. Battered Port's I2 221 after the start-from-the-body fix: mostly pails filled 14-21 m from the
     pantry's door point (the audit's one point for a house against the spot inside), which was there before the
     mover. Erewhon: a trip to the shop that bought food no longer counts as a third of a meal (the food is
     eaten at home, the next task); the isle's folk shop on the isle (they could not shop at all, so the pleasure
     dome's big households ran dry): C9 passes, I2 57 -> 63, because a purchase is still written into the pantry
     at home while the buyer stands at the shop (grain from lot 5 to hh.0, 126 m): it wants a bag carried home,
     as Skywatch's. Erewhon's I2 (caravans loaded from lots
     400 m off, grain from lot 5 to a pantry 126 m off), C9 for Battered Port's guards and Erewhon's pleasure
     workers.
3. **Stores and books.** Write `ktown_store` and the extended `ktown_books`, taken from Esper and proved on Esper: its
   audit must not move. Then Longsong, then Skywatch.
   **Done for Esper and Longsong (2026-12-14).** `town/ktown_store.gd`: `held`, `room_for` (bounded by kg and m3, the
   kit's bulk bins apart), `put` (what does not fit goes to an `over` dict, never written), `take`, a load's room and
   scale-down (`load_room`, `fit_load`), Skywatch's sections (`sections_fill`, `sections_room`: one good per section,
   kept while it needs it, a section held for a works' make) and the container rules (`piece_rule`, from
   `cargo_amounts.json`, else the catalog's specs). `town/ktown_books.gd` gains the running ledger (`ledger_book`,
   `ledger_open`, `ledger_residuals` over a ledger kept by good or by column). Esper (`es_goods.gd`,
   `es_sim_layer.gd`) and Longsong (`oidong/ov_monastery_econ.gd`) call them; their copies are gone. Proved: Esper's
   runner line is unchanged (24 / 1 / 0, C6b 16.2%; 755 people, 5013 meals, 8101 drinks, 216 purchases, 4 caravan
   trades), its own audit 23 / 1 and `esper_test` 55 / 0; Longsong's runner output is identical line for line
   (22 / 3 / 0), its own audit 24 / 1 (C9, as the runner). `oidong_monastery_full_test` fails M5 (no extraplanar
   NPCs spawned headless) and Cham (no dancers): character spawns, not the stores. `tests/sim/ktown_test.gd` covers the
   store and the ledger. Skywatch moves with its clock (step 2's decision); its sections are already the module's.
4. **Money.** The day's close, the EMA price and the shop record in `ktown_money`. KMoney for Battered Port, Erewhon and
   Girder.
   **Done (2026-12-16).** `town/ktown_money.gd` gains the accounts' side, taken from Esper and proved on it:
   `open_account` (an account and its opening mint), `balance` and `pay` (major units, floored to whole hundredths, as
   much as the payer holds), `mirror_off` (M1's line for a field off its account), `day_close` (each till past its
   float pays the rest to the treasury as dues, then each earner a wage of min(cap, what the treasury holds over its
   reserve over the earners); a host passes its own `_pay` to keep its mirrors), `ema_prices` (Skywatch's and Battered
   Port's moving-average price: the usual holding moves toward the stock by hrs over the memory, the factor
   sqrt(usual / held) clamped), `shop_lines` (a shop's prices, buy-backs, room and items for KTrade, listed by stock or
   all), `shop_open` (the record with its ledger opened once and kept after), `trade_coin` and `book_trade` (the
   player's trade in the town's books). Esper (`_bal`, `_pay`, `shop_record`, `book_player_trade`, `_end_of_day`),
   Battered Port and Erewhon (their opening accounts, `_pay`, `_mirror`'s balance, `money_mirror_off`, `shop_record`,
   `book_player_trade`, the day's close, Battered Port's `_tick_prices`), Skywatch (`_tick_prices`, `shop_record`,
   `book_player_trade`) and Longsong (`shop_record`, `book_player_trade`) call it; their copies are gone. Longsong's
   shop record re-opened its KTrade ledger on every call (so a trade's ledger never outlived the next look at the
   shop); it is now kept, as Esper's was. Girder is on KMoney: the Scrap-Wardens' treasury, Gördar Market's till, a
   purse a household (the citizens' 5200 Talents shared by members, in whole cents) and a band (empty: a band brings
   goods, not the town's coin), the player's purse; a household pays its 5% market dues into the till from its purse
   (they came out of the loose `citizens` pool), the till closes to the treasury nightly past a float of 20, and the
   player buys at the market through KTrade (`shop_record` over the stalls' stock at the day's price, `get_player_inv`,
   `book_player_trade`; `player_buy_from_market` goes through it). `money`'s treasury, tills and citizens and each
   purse mirror the balances (`money_mirror_off`); Pinnacle Rock, a subclass, has all of it. Girder's adapter reads
   the accounts and trades once. `tests/sim/ktown_test.gd` `_money_accounts` covers the module (96 / 0).
   Two-day audits, before -> after (the before on this branch with the old files): Esper 24 / 1 / 0 -> the same, its
   output identical line for line (C6b); Battered Port 21 / 2 / 2 -> identical (C11 4, I2 1); Erewhon 22 / 0 / 3 ->
   identical; Skywatch 21 / 2 / 2 -> identical (C9 1, I2 4); Longsong 22 / 3 / 0 -> identical (C9 7, I2 5, I3 797); Girder 11 / 14 / 0 -> 13 / 12 / 0
   (M1 and T1 pass, every other count unchanged); Pinnacle Rock 11 / 14 / 0 -> 13 / 12 / 0 (M1 and T1 pass; C1, C11 and I2 moved by 3, 15 and 2, within the
   Girder family's run-to-run noise, section 3.1, every verdict the same); Mav's Refuge, read through Girder's adapter
   with no accounts of its own, 11 / 14 / 0 as in step 2 (M1 and T1
   fail as before: its money is still loose; KMoney for Mav's comes with its rebuild). (A fresh worktree needs Longsong's and
   Battered Port's ground data from LFS: `git lfs pull --include="godot/data/oidong-valley/**,godot/data/battered-port/**"`;
   without them their sims do not come up.)
5. **The walk graph and places.** `ktown_walk` and `ktown_places`: Longsong first (it is already AStar3D), then Esper,
   Battered Port, Skywatch. Girder's teleports end here.
   **Done for Longsong, Esper, Battered Port, Skywatch and Erewhon (2026-12-17), and Girder after them.** `town/ktown_walk.gd`:
   the walk graph as plain data (nodes at their height with a tag and a key, edges with a cost and a kind; a grid for
   the exact nearest node, merges and `around`), routes cached by pair (A* in script with the towns' tie order, or
   Godot's AStar3D; a route held to edge kinds, Skywatch's roads), Battered Port's next-hop trees, Esper's
   Dijkstra from a node, Longsong's level search and walk length, a cache of walks between places, and the pieces
   and their joining (Battered Port's `_bridge_components` and `_bridge_cove_pieces`). `town/ktown_places.gd`: places
   as records (acts, hours, nearest open, nearest by walk), slots round a place's spots, the town's standing grid,
   Longsong's spot shares and beds, the nearest place with room. Each town's copies are gone; Longsong's cart graph
   (`cart_astar`) stays its own. Two days on the one audit, each against its run on HEAD: Longsong identical line for
   line (22 / 3 / 0; 12604 paths, 0 failed); Battered Port identical (22 / 1 / 2, C11 4); Erewhon identical (22 / 0 / 3);
   Skywatch identical (21 / 2 / 2); Esper identical to HEAD run in the same checkout (24 / 1 / 0, C6b 16.2%; 755 people, 5015 meals, 8107 drinks,
   217 purchases, 380 carried loads, 109 porter trips). The adapters checkout's run of the same HEAD gave 5013 meals,
   8101 drinks, 216 purchases, 384 loads and 112 trips: a checkout whose textures are LFS pointers runs Esper a little
   differently, so compare Esper in one checkout. A probe of the built graph (1496 nodes, every edge, the nearest node
   for every door and 600 points, sampled walks) was identical between the two codes. C1, C6a and I2 pass where they passed. `tests/sim/ktown_test.gd`
   covers both modules (110 / 0 with the lift case).
   **Girder (2026-12-17): its teleports end.** `girder/gi_sim_layer.gd` loads its layout's nav graph into `ktown_walk`
   (`walk`; script A* guessing on the flat, `h_flat`, as a lift's edge costs its ride, not its height). Its people walk
   routes there (`_route_step`): to bed and out of it, between bed and post (the named NPCs), up the towers' stairs and
   galleries, out to the hamlets. Only a jump of the clock still puts them in place. The capstan lifts are ridden: each
   lift's landings are stops on the graph (the F26 boarding bridge to its gallery), and a ride costs half the cage's round
   trip in waiting plus its climb at the cage's drawn 13.5 m/s (`gi_arch_builder.gd` `_step_working_lifts`), counted in
   walk-metres. A rider waits at the foot, then goes up with the cage (`plan_at`). The porters' runs are planned on the
   same graph, so the eight sky-roost porters ride the lift down with their loads; a probe counted 166 rides in four
   hours, and a floor-26 resident's way to work fell from 707 to 331 walk-metres. A hauling worker turns back only once
   at its spot (`_haul_leg`), and the rural beds are dealt at each resident's own hamlet or ranch: dealt across the vale,
   a hamlet's farmers slept 1.3 km from their work, which the snap to bed had hidden (1452 commutes over 900 walk-metres,
   now none). Two days against HEAD, run in the same checkout: C1 12912 -> passes; C6a 71 -> 69 (the porters, always
   on their way, and long town hauls); C7 61 -> 60; C11 163067 -> 155352; porter deliveries 858 -> 1068, stall sales
   823 -> 978. I3 92 -> 169 and I2 2005 -> 2112 are the same two faults with the pantries moved to their homes: a
   household is fed by the clock while it is out, and its pantry stocked from a stall 500 m off (step 6). Walking share
   39.1% -> 40.8%. Pinnacle Rock, which takes Girder's sim, keeps its straight walks (`_uses_routes`) until its own graph
   is checked; the adapter reports Girder's route failures (0) and bounds C6a by the route legs.
6. **Needs, meals, carriers, work.** One module each, town by town.
   **Done as shared rules (2026-12-17, `claude/recon-step6-needs-9d9111`).** Three modules, each taken from Esper first
   and called by the towns in place of their copies, each call keeping its town's own arithmetic, so no number moves:
   - `town/ktown_carry.gd` (new): a load bounded by strength (`CARRY_KG`, `carry_room`) or burden (`pack_cap`,
     `burden_room`, `fits`); the room on arrival (`room_left`, `coming_in` over any list of carriers bound there);
     Esper's job board (`add_job`, `claim_nearest`, `release`, `claimed_from`, `coming_to`, `keep_taken`); Battered
     Port's standing orders (`order`, `order_take`, `order_set_down`, `order_prune`); Skywatch's wants by destination
     (`want_add`, `want_less`, `want_prune`) and Longsong's haul levels (`neediest`).
   - `town/ktown_needs.gd` (extended, static): the satisfaction meters Esper, Battered Port and Erewhon share (`decay`
     at a rate, `drain` by a span, `low`, `pressing`) and meals (`eat_from` a larder, pail or bag; `food_kg`; `buy_kg`).
     Loj Twenny's pressure meters (the instance API) are untouched.
   - `town/ktown_work.gd` (new): the hands present at a post (`hands_present`, `present_by_place`), their share of the
     posts (`crew_share`), the governor's rate (`rate`), the inputs on hand (`inputs_limit`, Erewhon's `inputs_cap`).
   Moved: Esper (jobs, bags, meters, meals, purchase, production), Battered Port (deliveries, `room_left`, `_coming`,
   meters, pail and pantry meals, production), Erewhon (bags, the caravan's burden, meters, meals, production),
   Skywatch (haul wants; its pressure meters on `KTownNeeds.rise`, `relieve` with its activities' table `NEED_FILL`,
   and `ease` for a meal; its workshops' input clamp on `inputs_limit` in its own arithmetic), Longsong (the porters'
   haul levels; the works' crew share and the recipes' input cap). `tests/sim/ktown_test.gd` covers the three
   (121 / 0).
   Two-day runs of the one audit, same checkout:
   - Esper 24 / 1 / 0 (C6b 16.2%), and its pre-change code run beside it gives the same: 755 people, 5015 meals,
     8107 drinks, 217 purchases, 380 carried loads (4790 kg), 109 porter trips, every verdict the same.
   - Battered Port 21 / 2 / 2: C11 4 and I2 1 (2.6 kg of celadon hand to hand, 15 m apart); its pre-change code gives
     the same lines, so the I2 is the branch tip's, not this step's.
   - Erewhon 22 / 0 / 3; Skywatch 21 / 2 / 2 (C9 a sentinel's drink on the first day, I2 6: caravan 2 loading at
     13 m and a cart's almanacs set down 14 m off); Longsong 22 / 3 / 0 (C9 7, I2 5, I3).
   - Skywatch's committed code and this step's give the same lines in one checkout; Longsong's run before and after
     the needs and work move are the same line for line.
   - Every run above was repeated on 2026-12-17 after the master session restored `godot/data` (its LFS files had been
     turned into pointers on the evening of 12-16, which some of the first runs read): the same lines. Skywatch's I2
     read 4 in a run on the pointer files and 6 on the real data.
   Left for step 7, where each town becomes a host: the choice of task itself (each town's `_choose_task` still writes
   its own chain on `pressing`'s order), Longsong's meals (kept by the time since a monk was fed, not by meters) and Skywatch's
   meals out of its stores, Skywatch's eff-weighted hands at work, Skywatch's carts and team hauls
   and Battered Port's hoists and ships as carrier kinds on the one order book, and the three ways of sending goods
   (jobs, orders, wants) folded into one.
7. **Collapse the forks.** Battered Port and Erewhon become hosts on the shared modules plus their own rules; Girder,
   Mav's and Pinnacle the same; and (the owner, 2026-12-17) Loj Twenny and the Kingdom of Kautoa too. Their copied
   functions are deleted.
   - **Kautoa** (`isle_town.gd`, `isles/is_sim_layer.gd`, 3121 lines; Valapo runs the same code) was missing from this
     plan: it is a fork of Esper's sim on Skywatch's rules for a town of about 5,900 people, with sea trade to Valapo
     kept as an abstract town (`ktown_abstract.gd`), ward plans (`is_sim_wards.gd`) and quest hooks as sim states. It
     needs an adapter (`tests/sim/adapters/kautoa.gd`, with Valapo by the same adapter), its audit line in section 3,
     then the move. Being Esper's own fork it is the cheapest host; its lakatoi and oruwa are ship carriers on the one
     order book. The kingdom's other lands (Valapo, Bipo, the villages and tributaries; the owner's 2026-12-13 ruling,
     about 20,000 people in all) stay abstract towns until each is drawn.
   - **Loj Twenny** (`godot/loj_twenny/`, audit 25 / 0 / 0) keeps its own pressure meters on `KTownNeeds`' instance
     API; step 7 makes it a host on the task chooser and the order book like the others, its cavern walk on
     `ktown_walk`.
   - **How it runs.** 7a (one session): the shared task chooser (`ktown_task.gd`), the one order book with carrier kinds
     (porter, cart, team, hoist, ship), meals as a needs policy; Esper moves first. 7b (one session per town, cut from
     7a): Battered Port; Erewhon; Girder with Pinnacle Rock; Mav's Refuge; Loj Twenny; Kautoa with Valapo; Skywatch; Longsong. A town
     session edits only its own town and adapter; a gap in a shared module goes back to the master session.
   - **Steps 3 to 6 first, in every town (the owner, 2026-12-17).** Steps 3-6 moved only some towns. A 7b session
     brings its town through each of them before collapsing its fork: stores on `KTownStore` (step 3), money on
     `ktown_money` and KMoney (4), the walk and places on `KTownWalk` and `KTownPlaces` (5), carriers, needs, meals
     and work on `KTownCarry`, `KTownNeeds` and `KTownWork` (6), each checked by its town's audit line. Where each
     stood on 2026-12-17 (a grep of the sim layers for the modules):

     | Town | 3 store | 4 money | 5 walk | 5 places | 6 carry | 6 needs | 6 work |
     |---|---|---|---|---|---|---|---|
     | Esper | yes | yes | yes | yes | yes | yes | yes |
     | Battered Port | yes | yes | yes | yes | yes | yes | yes |
     | Erewhon | yes | yes | yes | no | yes | yes | yes |
     | Skywatch | no (sections) | yes | yes | no | yes | yes | yes |
     | Longsong (`oidong/ov_monastery_sim.gd`, `_econ.gd`) | yes | yes | yes | yes | yes | no (meals by time since fed) | yes |
     | Girder | no | yes | yes | no | no | no | no |
     | Mav's Refuge (7b, `claude/recon7b-mavs-refuge-f78538`) | yes | yes | yes | yes | yes | yes (pressure meters) | yes |
     | Pinnacle Rock (Girder's sim) | no | no | no | no | no | no | no |
     | Loj Twenny | no | KMoney | no | no | no | instance meters | no |
     | Kautoa, Valapo (7b done, below) | yes | yes | yes | yes | yes | yes | yes |

     Skywatch and Longsong are not 7b towns, so their gaps (Skywatch's stores and places, Longsong's needs) go to
     a 7b session each as well.
   - **7c, after the 7b branches merge: the shared modules' gaps the towns found** (each town keeps its own code for
     these until then, and says so in its entry). From Skywatch (2026-12-17):
     1. `KTownWork.hands_present` / `present_by_place` read `c["place"]` and `c["t1"]` and count each hand as 1:
        take the field keys as an argument (Skywatch's `place_id`, `travel_end_min`) and a weight `Callable(c) ->
        float` (Skywatch weights a hand by its efficiency x its trade's pace by skill), so Skywatch's
        `_tick_hourly_production` loop can go.
     2. `KGamePace.ACT_MIN` has no CONTEMPLATE row (Skywatch's prayer and stargazing, 38 min; a vigil 30 to 45):
        the owner (2026-12-17): standard between towns, but it can differ by type. So one row per kind in
        `ACT_MIN`, shared by every town: daily prayers shorter than a stargazing session, a vigil its own row.
     3. `KTownCarry`'s old wrappers `want_add`, `want_less`, `want_prune` have no caller once Skywatch's branch is
        merged (it moved to `want_most` / `less` / `prune`): delete them.
     From Loj Twenny (2026-12-17, its 7b entry; it keeps its own code for each):
     4. `KTownPlaces` spots: a claim of the nearest free standing spot to a point, one person a spot (Loj's
        `_pick_spot`, released through `release_slot`).
     5. `KTownPlaces` beds: shifts on one bed (Loj hot-bunks: three sleepers take a berth in turns, N/D/E), beside one
        bed a sleeper.
     6. `KTownCarry.claim` weighs the straight line from the source's door: take a distance `Callable` (Loj passes the
        walk's minutes through `door_of` as `Vector2(walk_min, 0)`).
     7. `KTownWork.hands_present` over a list with a weight per hand (Loj weights output by each hand's efficiency):
        the same change as item 1.
     8. `ACT_MIN` rows for WATER (Loj 8 min), STOW (5) and BATHE (45): by the owner's rule (one time per kind, the same
        in every town) these are everyday acts, so each gets its shared row, and every town's own minutes for them go.
     9. Carts: Loj's haulers push trolleys at the walk, not `town.cart_ms` (a beast's cart): a hand trolley wants its
        own `KGamePace` speed. And the trolleys' wants never call `take_up` (Esper's neither), so `promised_from`
        still counts a loaded want at its source: every caller to call it on loading.
     From Kautoa (2026-12-17; it keeps its own code for each):
     10. `KTownPlaces.nearest_with(act, pos, ok := Callable())` on a grid (Kautoa's 160 m act grid and `ok` filter,
         `_nearest_with`, for about 5,900 people).
     11. `KTownCarry.claim(..., ok := Callable(), max_d := INF)`: a porter claims only the wants on its beat (Kautoa's
         `BEAT_M`, `HAUL_M`, `JOB_M`); one change with item 6.
     12. `KTownCarry.promised_from` / `coming_into` walk every want (O(W) a call, per place and good every hour in
         Kautoa): the book keeps its own "place|good" index (Kautoa's, rebuilt at reopen and kept as wants post).
     From Erewhon (2026-12-17; audit 23/0/2 -> 24/0/1, walking 14.6%; it keeps its own code for each):
     13. `KTownCarry.KINDS` has no "caravan" (a pack-beast train): Erewhon's trains work only because `carrier()`
         does not check the kind, and `can_take` would refuse a caravan want.
     14. A shared sum of what a carrier has coming to it (`coming_to_carrier(book, field, id)`), for Erewhon's
         `_coming_aboard`.
     15. One stacked-pairs count (`KTownPlaces.stacked(points, r)`) for Esper's layer and Erewhon's adapter, which
         now count by the same rule in two copies.
     From Battered Port (2026-12-17; audit 24/0/1 as before, walking 11.2% -> 11.8%; it keeps its own code for each):
     16. `KTownPlaces.in_window` and `KTownTask.in_window` do not wrap past 24, though `ktown_task`'s own doc gives
         [18, 30] as a night (h = 2 fails); Battered Port's night watch asks `in_window(h, w) or in_window(h + 24, w)`.
         A bug: fix it in both.
     17. `ACT_MIN` rows for WARM_UP (Battered Port borrows COOL_OFF's 45) and DOLE (Esper 4, Battered Port 5): by the
         owner's rule each is one shared row.
     18. `KTownCarry`'s old standing-order wrappers (`order`, `order_take`, `order_set_down`, `order_prune`) have no
         town caller left, only `ktown_test`: delete them and their tests (with item 3).
     19. A per-key close of a standing want (the old `order_prune`: nothing asked, carried or claimed, so drop it),
         which Battered Port writes by hand in `_delivery_done`: one `KTownCarry` call for every standing-want town.
     From Kautoa, in the audit runner itself (2026-12-17):
     20. `town_audit.gd`'s I3 has no allowance for exports: a hull casting off takes its cargo out of `holders()` in
         the minute it is booked exported, and anyone eating that good in that minute reads as "used remote" (Kautoa 4
         falls, Valapo 1, all ship or farm-cart departures; both baselines 24 / 1 for it). Port Kautoa's own audit's
         rule (`tests/kautoa_sim_audit_test.gd` lines 462-468: skip a fall covered by that minute's exported delta)
         into `town_audit._goods_minute`, and re-run every town's line, since every town reads I3.
   **7c, done (2026-12-21, `claude/town-audit-adapters-c95cc8`, after every 7b branch merged).** The shared side is
   `0dd9154c9`; each town moved onto it after.
   - **Rows** (items 2, 8, 17): `KGamePace.ACT_MIN` gains WATER 8, STOW 5, BATHE 45, WARM_UP 45, DOLE 5 and contemplation
     a row a kind (`act_min(act, fallback, kind)`: CONTEMPLATE_VIGIL 45, _STARGAZING 34, _WITNESS 30, _REFLECTION 38;
     `KTownTask.contemplate`). Two towns' times moved to the one row: Esper's dole 4 -> 5 and its stow 3 -> 5.
     `TOWN_TROLLEY_MPS` (1.43, the walk) for a pushed trolley (item 9).
   - **KTownPlaces / KTownTask** (4, 5, 10, 15, 16): `in_window` wraps past 24 in both (the bug); `nearest_with(act,
     from, h, ok)` and `use_grid(m)` (Kautoa's 160 m cells); `spot_nearest_free`; `beds_open_shifts` /
     `bed_take_shift`; `stacked(points, r, floors)` (Esper's, Loj's and Erewhon's adapter's counts).
   - **KTownWork** (1, 7): `present_weighted(people, now, act, keys, weight)` (Skywatch by efficiency x pace, Loj by
     efficiency).
   - **KTownCarry** (3, 6, 11, 12, 13, 14, 18, 19): a "place|good" index for `promised_from` / `coming_into` (ends change
     only by `reroute`); `claim(..., opts)` with `dist`, `ok`, `max_d`; kinds caravan and trolley; `coming_to_carrier`;
     `close_if_done`. Deleted: the jobs board (`add_job` .. `release`), the orders (`order` .. `order_prune`) and the old
     wants (`want_add`, `want_less`, `want_prune`); `ktown_test` 242 / 0 with 23 checks for 7c.
   - **The audit** (20): I3 lets a minute's exports cover its falls (Kautoa's own rule).
   - **The towns:** Skywatch (contemplation rows, `present_weighted`), Esper (rows, `stacked`), Battered Port (the window,
     rows, `close_if_done`), Erewhon (`coming_to_carrier`; its adapter on `stacked` with floors), Loj Twenny (spots,
     claim by the walk, weighted hands, rows, trolleys at their speed with `take_up` on loading, `reroute`), Kautoa and
     Valapo (`isles/is_sim_layer.gd`: the gridded nearest, claim with its beat as `ok`, the book's index for its own).
     Left: Loj's berths (item 5) stay `_berth_for`, which weighs every berth by way, walk, mats and the grown-ups
     already there, not the next bed of one home.
   - **Kautoa's index (item 12) is a correction:** its snapshot took a load being carried off a store's stock twice. With
     it gone, cloves reached 130 kg in town (G1); the ships' clove cap read the stores alone, so `_town_has` now counts
     what porters carry on the book too.
   - **Audits after 7c (two days, 2026-12-21):** Esper, Erewhon, Loj Twenny, Kautoa, Valapo 25 / 0 / 0 (Kautoa and Valapo
     were 24 / 1, the I3 exports); Battered Port 24 / 0 / 1 and Skywatch 22 / 1 / 2 as before; walking shares unchanged
     (Kautoa 14.8%, Valapo 11.7%, Loj 10.9%). Girder, Pinnacle Rock, Longsong and Mav's Refuge take none of 7c's changes.
   **7a, the shared pieces (2026-12-17, `claude/recon-step7a-shared-4ff01d`).** What step 6 left, written as shared
   rules, with Esper moved onto them first; the town sessions (Battered Port, Erewhon, Girder with Pinnacle Rock, Mav's
   Refuge) are cut from this branch and build on them (`krator/sim/town/README.md`, "For the town sessions of step 7"):
   - **One order book** (`town/ktown_carry.gd`). Every move of goods is a want `{id, key, from, to, g, kg, due, by,
     carrying, claimed, kind, pay}` on one book: `kg` owed to the end and not yet landed, `carrying` the part on its
     way, `due` the game minute it is wanted by, `by` the carrier that claimed it whole, `claimed` the part of a
     standing want shared by several. The three ways of posting are three calls on it: a one-load want (`want`,
     Esper's jobs), a standing want one a (from, to, good) set to the hour's amount (`standing`, Battered Port's
     orders), a destination's largest want (`want_most`, `less`, `prune`, Skywatch's). It is worked by `claim` (the
     nearest by the source's door, a carrier's kind and ends checked), `take_up`, `landed`, `let_go`, `drop`,
     `reopen`, and read by `promised_from` and `coming_into`. Carrier kinds sit on it as records (`carrier`): a
     porter (`porter`, its strength), a cart (its bed's kg and m3), a team haul (`team`, its members' strengths
     summed), a hoist (only between its two `ends`), a ship (its hold); `room_of` is CARGO.md's min(kg left, m3 left
     x density), `can_take` the kind and the ends. The old calls (Esper's `add_job` and the rest on an Array of the
     same records, Battered Port's `order*`, Skywatch's `want_*`) stay as wrappers on their old shapes until each
     town moves; Longsong's levels (`neediest`) are as they were.
   - **The choice of task** (`town/ktown_task.gd`, new). A chain of steps asked in the needs' order (`ORDER`: night,
     drink, eat, heat, errand, work, social, rest), each a gate and the host's policy (`step`, `need_step` on a meter,
     `meal_step` on the town's meal policy); a host's own steps (a raid, a moot, the hoists) go in its own order; a
     policy answers `{}` (pass), a task, or `done()` when it set the task itself; a fallback; `settle` sends a task
     with no known place home.
   - **Meals as a policy** (`town/ktown_needs.gd`, the hooks only): `meal_policy("meter")` (Esper, Battered Port,
     Erewhon), `"fed_time"` (Longsong: the minutes since fed, a timetabled meal waited for through the host's
     `meal_soon` and `fed_today`, a try not repeated within the hour; `fed`, `since_fed`) and `"store"` (Skywatch:
     `dishes_from` the host's draw, `meal_ease` for a full meal or one dish); `hungry` is the eat step's gate.
     Longsong and Skywatch do not move in this step.
   - **Esper on them.** Its board is the book (`jobs` is now a read-only view of the book's wants, so the old audits
     still read it); its `_choose_task` is the chain (`_build_task_chain`, `TASK_ORDER`: the dead, a raid, the
     undertakers, an escort's trip and the heat before the night; the midday rest before company; a child's play),
     each policy the old branch's body unchanged. Its board records no `carrying` yet: a fetched load counts at its
     source until it lands, as before, so its numbers do not move; a town that calls `take_up` gets the true promise.
   - `tests/sim/ktown_test.gd` covers the book, the carriers, the meal policies and the chain (220 / 0).
   Two-day runs of the one audit, the base (0e34d68ea's files) and this step in one checkout: every town's output is
   identical line for line.
   - Esper 25 / 0 / 0, walking 14.6% (the base run beside it: 14.6%; 14.8% was the base's run in another checkout):
     755 people, 5006 meals, 8060 drinks, 231 purchases, 9 doles, 357 carried loads (4672 kg), 111 porter trips.
   - Battered Port 24 / 0 / 1 (C10 missing), walking 11.2%: 31266 meals, 754 porter trips, 39 hoist runs, 39 cart trips.
   - Erewhon 23 / 0 / 2 (C10, C11 missing), walking 14.5%.
   - Skywatch 21 / 2 / 2 (C9 1, I2 6), walking 14.4%.
   - Longsong 22 / 3 / 0 (C9 7, I2 5, I3 797), walking 14.2%.
   Left for the town sessions: Battered Port's orders, Skywatch's wants and carts, Battered Port's hoists and ships
   onto the book as carrier kinds; each town's `_choose_task` onto the chain; Longsong's and Skywatch's meals onto
   their policies; Skywatch's eff-weighted hands at work; the old calls deleted with their last caller.
   **7a, the rulings of 2026-12-17 (the same branch, after the merge of the base's step 7 entry and decisions 5 to 14).**
   - **One table of everyday acts** (decision 5): `KGamePace.ACT_MIN` (`town.act_min` in the registry, the fallback
     beside it), read by `KGamePace.act_min` and the chain's `KTownTask.act(dest, ACT)`. Its values are Esper's: DRINK 6,
     EAT 25, EAT_PACKED 20 (Esper's cold meal from a pack where one is; whether a packed meal keeps its own row is the
     owner's to say), BUY 12, SOCIALIZE 35, RELAX 40, REST 45, COOL_OFF 45, PLAY 40, WORK 60 (a stretch of a shift
     between two looks at the chain). Esper reads the table now (its audit identical). **The 7b sessions move their
     towns onto it** (Battered Port drink 5 and buy 10, Erewhon drink 10, eat 18 and buy 16, Kautoa drink 4, ...): no
     town keeps an override; a town whose audit moves on the shared values brings it to the master session.
   - **Loj Twenny's meters in the chain:** `KTownTask.pressure_step` and `meal_policy("pressure")` read pressure
     meters, 0 to 100, from the `KTownNeeds` instance's `c.nd` (or Skywatch's `c.needs`).
   - **Kautoa's sea trade on the book:** `KTownCarry.ship(id, hold_kg, berth, ports)`; a port may be an abstract town
     (Valapo), the host landing the load into its books (`ktown_abstract`, `ktown_trade`).
   - **Work's hooks** (decisions 6 to 14, shapes only, neutral): `KTownWork.recipe` (one shared record a crop or item:
     ins, outs, minutes, trade, act, tech, tier, culture_tech, region, equipment, lit), `can_make(rc, place)` (the
     gate: region, tech, cultural tech and its workshop, equipment, tier), `lit(space)` and `work_factor(w, table)`
     (skill in the trade, the station's tiers over the recipe's, its power, its cultural workshop, an unlit space
     unless the worker has night vision, mods on the trade or act), taken by `rate(gov_k, pid, enabled, w, table)`.
     No polity factor (decision 14). With no inputs or the `NEUTRAL` table the factor is 1: no town's numbers move.
   - `ktown_test.gd` 235 / 0; Esper's two-day audit identical to the run before these additions (25 / 0 / 0, 14.6%).
   **The registry: its own step after 7a (R1 built 2026-12-21, below).** One shared registry the 7b towns read, so no sim carries a
   production number of its own. Its interface, as the hooks above take it:
   - `recipes`: `{id: KTownWork.recipe(...)}`, a town listing only which recipes its works run (decision 6);
   - `techs(polity) -> [tech ids]`: tiered techs (`electronics_1` ..), cultural techs (a regional product's region,
     a unique workshop: the Iron Republic's gun works, Iziz's mech works), the player's polity on the same records;
   - `station(kind) -> {equipment, tier, power, culture_tech}` from the job furniture and tools;
   - `space(place, hour) -> {indoor, windows, light, night}` from the drawn room (its windows and lamps);
   - `worker(c) -> {skill: {trade: level}, mods: [ids]}` (a polity's masters are its skill, decision 14);
   - `table`: the effects (`skill`, `power`, `tier_step`, `dark`, `mods`, `culture`), replacing `KTownWork.NEUTRAL`.
   Two gaps for 7b, not fixed here: Esper and Kautoa never read `TOWN_PORTER_MPS` (their laden porters walk at 1.43
   m/s, not 1.2); Pinnacle Rock reads nothing from KGamePace.
   **The registry, R1 (2026-12-21, `claude/town-audit-adapters-c95cc8`): built, no town on it yet.**
   - `krator/sim/registry.json` (the tech tree's sketch promoted, TECH-TREE.md): 106 techs, 134 stations, 7 powers, 180
     recipes, 42 polities, the effects. Added to the sketch: `culture_tech` a list on every recipe; `serves` on 12
     stations that stand in for a simpler one (a geared mill for the quern, a wheel for the spindle, a plough, seed
     drill, tractor, ring terrace and glasshouse for the field, the power loom, sewing machine, trip-hammer, machine
     shop, sawmill), inferred from TECH-TREE 3.2's worked rates and marked `serves_basis` for the owner to confirm;
     `takes_in` (sulfuric acid: water and air) and `energy` (power-kwh) for the mass check.
   - `krator/sim/town/ktown_registry.gd` (`KTownRegistry.shared()`): `recipe`, `techs(polity)` (levels expanded,
     cultural, regional holders, kept), `station`, `station_at(kind, power, tier)`, `table()`, `check()` (6.4's first
     four: ids, loops, held techs, mass, inputs).
   - KTownWork (TECH-TREE 6.3 items 1-5, 7, 8): region and culture_tech lists; skill as a curve; power by the recipe's
     `machine` share and the power's gain; dark by `fine`, outdoor work lit by day alone; steam; tool grades and a
     station's own speed; `crew_factor` (the hands summed); `pick_inputs` (either-or inputs). With NEUTRAL every factor
     is 1: `ktown_test` 242 / 0.
   - `tests/sim/ktown_registry_test.gd` 24 / 0: the checks and a broken copy caught on each, techs and their
     negatives, the gate's refusals (tech, culture_tech, workshop, tier, region, equipment), TECH-TREE 3.2's worked
     rates (flour 2.5 by hand quern, 10.4 / 14.8 / 22.1 by mill on wind / water / electric; yarn .0833 / .25; a rifle
     .161), light, night vision, skill and tool, the crew, either-or inputs.
   - Left: hold time (6.3 item 6: a vat or kiln held `hold_h`), the fifth check (no town states a rate: the ratchet),
     and each town onto the registry. The towns' rates are 10 to 200 times off the recipes' (TECH-TREE finding 1), so a
     town moved onto it changes its numbers: one town at a time, its audit before and after.
   **Esper on the registry (2026-12-21, `claude/town-audit-adapters-c95cc8`; the owner: "Full chains").** Esper is the
   first town whose works run the registry's recipes. `esper/es_sim_layer.gd` states no rate, input or output of its own:
   each works lists `lines` (recipe, posts, station, power; TECH-TREE 6.1), `_place_lines` reads the record, places the
   station (`station_at`), gates it (`can_make` with `techs("iziz")`) and sums a nominal crew for the governor's and the
   porters' view (`recipe`: outside inputs and outputs an hour at full posts, a good made and worked up in the same
   place, the weaver's yarn, kept inside). `_produce_hour`: per line, batches = `per_hour(rc)` x `crew_factor(the hands
   present, the station, the space, table())` x `rate(gov_k, id, on)`, then `pick_inputs`, `inputs_limit`, the room (the
   waiting batches counted in) and the booking, as before.
   - The polity is **`iziz`**: the reeve is Izani, the coin the Izani Talent, the garrison Iziz's lancers, the works Iziz
     Vernacular (PLAN.md section 1). `dasri` and `jabal` hold the same levels in every family these recipes need (food,
     metal, textiles 2+, agriculture), so the gate gives the same answer with either; nothing is refused.
   - Workers: skill 50 in the recipe's trade for everyone (Esper keeps no skill by trade yet), common tools. Light: an
     indoor works counts as lit (its hearth, oven or forge and lamps; Esper draws no lamp record yet); outdoor work is
     dark before 06:00 and from 19:00 (the fields open at 05:00, at .7).
   - **Hold time built** (TECH-TREE 6.3 item 6) in `ktown_work.gd`: `hold_start(place_hold, rc, batches, now_h)` (inputs
     taken at the start by the host; the output waits `hold_h` on the place's list, or is returned at once when the
     recipe holds nothing), `hold_due(place_hold, now_h) -> {good: kg}`, `hold_held(place_hold, kg_m3)` (the waiting
     output fills the place's room: Esper's `held` and `room_for` count it, so I4 sees a full vat). Only Esper calls
     them. `ktown_registry_test` 24 -> 31 (the hold, its negatives, `dates_grove`).
   - Per works, at full posts, before -> after (kg an hour; average hands, hand power unless said):

     | works | before (Esper's own) | after (the registry) |
     |---|---|---|
     | bakery, 8 | grain 1 + water .6 -> 67 bread | `bread` at `bread_oven`: flour 40, water 28, salt .6, fuelwood 16 -> 56 bread, out 3 h later (hold_h 3) |
     | mill, 2 -> 4 | no recipe | `flour` at `grain_mill` on **beast** (a desert saqiya town has no stream; the quern makes 2.5 a hand, the beast mill 6.8): grain 30 -> 27.3 flour |
     | smithy 4, brazier 3 | timber -> .30 and .25 tools | `tools` at `forge`: iron 1.2, charcoal 1, timber .15 a kg -> .67 and .50 tools (iron and charcoal imported; Iziz holds metal 4, so `tools_reforged` is not used) |
     | weaver, 4 -> 7 | wool 1.5 -> 2.4 cloth | 3 at `spinning_wheel` (Iziz textiles 2): wool 1.05 -> .75 yarn; 4 at `loom`: yarn .7 -> .67 cloth (3.6 times less; the north train's 30 kg a day of cloth covers the market) |
     | tannery, 4 | hides 1.4, water 2.8 -> 1.12 leather at once | `leather`: hides 1.39, tanbark .56, water 2.8 -> 1.11 leather, out **720 h later** (none leaves the vat in a two-day run: 12.2 kg waiting) |
     | compound (pens) | fodder 24 -> .48 hides, .8 wool | `wool` at `byre`: fodder 24, water 48 -> .8 wool |
     | new pens | as the compound | `livestock` at `byre` (the registry's own record, E/E: fodder 20, water 40 -> 1 kg live weight, 60 min; no new herd recipe was needed): 2 kg |
     | butcher, 2 (was a hides shop) | none | `butcher` at `butcher_block`: livestock 100 -> meat 50, hides 7, tallow 4, bone 12 a batch, 1 batch an hour at most; fed by the pens' ~24 kg a day, so ~.25 beasts a day |
     | grain plot, 3 | 5 | `grain_field` 3 |
     | fodder plot, 3 | 4 | `fodder_field` 60 |
     | date grove, 3 | 4 | `dates_grove` 4 (new) |

   - **New recipe** in `registry.json`: `dates_grove` (dates 1 kg in 45 hand-minutes at the `field`, harvesting,
     agriculture_1, outdoor, machine .1, basis **estimate**: Esper's 4 kg an hour a three-hand grove). `check()` stays
     empty. The herd recipe the brief asked for exists already (`livestock`).
   - **New goods** (`es_goods.gd` densities): flour 600, fuelwood 400, charcoal 220, iron 3500, tanbark 300, yarn 250,
     meat 900, tallow 900, bone 700, livestock 250 (a beast with its standing room). The new pens draw a fold (`KIT_BULK`
     `vern_pens`, 24 m3: some 6 t live weight) beside their hay racks. The stores take flour, fuelwood, iron, charcoal,
     tanbark, tallow, bone; meat and flour spoil (.3, .003 a night). Prices: flour .5, fuelwood .2, iron 1.5, charcoal
     .6, tanbark .4, yarn 2, livestock .8, meat 1.2, tallow .9, bone .1.
   - **Imports** (the caravans, paid from the treasury): north train + iron 30, charcoal 30, tanbark 20, fuelwood 60 a
     day; the Jabal string + fuelwood 80, grain 80 -> 300 (the Bowl's grain: 57 hands by hoe make ~340 kg a day, which
     the larders take; the mill needs ~220). The north train no longer buys raw hides (the tannery works them); it
     buys tallow and bone, the Jabal string the meat (dried).
   - **Meat is not a food in Esper's meals** (run esper-reg-1): with meat in `FOOD`, households bought two days of it
     and their far hands, who pack only bread, dates and grain, ate once (C9: 9). It is exported.
   - **Fodder**: 20 kg an hour a hand heaped 3.5 t in two days at the governor's floor (G1, run esper-reg-1). The
     governor now has `minBy` fodder .005 and a stockpile policy (`GOVERN_POLICY`, fodder max 500 kg: at it the plots
     stop): G1 passes.
   - Audits (2 days): town_audit esper before 25 / 0 / 0, walking 14.6%; after **25 / 0 / 0**, walking 14.8% (DELIVER 1.5%), 5009 meals, 0 hungry.
     `esper_sim_audit_test` 24 / 0, walking 14.8%, 5009 meals, 0 hungry, 0 doles; the ledger closes. Made over the run:
     flour 251, bread 202 (+83 in the ovens), grain 559, dates 1346, fodder 1214, wool 5, yarn 5, cloth 4, tools 5,
     livestock 39, meat 28, hides 4; imported grain 600, fuelwood 280, iron 60, charcoal 60, tanbark 40.
     `ktown_test` 242 / 0, `ktown_registry_test` 31 / 0.
   - **The shortfalls (2026-12-22, the owner: "fix Esper's shortfalls").** No recipe's numbers moved; posts, keeps,
     imports, exports, the governor's policy and the wage reserve did. (1) Bread: the line diagnostics
     (`metrics.line_diag`, printed as "what bounds each works") showed the hands, not the grain or the fuel: split into
     an early and a late shift and kept out of the small hours, the eight bakers were at the ovens 3.3 at a time 8 hours
     a day and the mill's four 2.4 at a time 9 hours (100 kg of bread a day). Sixteen bakers and eight millers (two
     shifts each); flour in the stores' opening stock (the mill to order: flour capped at 240 kg by the governor's
     policy). (2) Treasury: the reeve paid 2.5 a worker whatever came in (5957 Talents of wages against 2152 of dues
     in six days); wages are now paid from what stands above a reserve of 600 (`WAGE_RESERVE`), so the wage follows the
     takings (~1.3-1.5 a day). The treasury buys of a train's cargo only what the town will use (`_import_want`: two
     days of the books' use or the shelves' keeps, less what the stores, shops, works and serai hold); the north train
     now buys tools, cloth and fodder besides dates, leather, tallow and bone (tools kept 20 kg at the serai). (3) Hides:
     the Bowl's herders' hides come up with the Jabal train (40 kg a visit), bought only as the stores run down: Esper's
     pens fatten a few beasts for the butcher, the Jabal are herders, and a tannery town buying its hides is how such
     towns stood. The tannery's four posts stay: at the hands present it works ~9 kg of hides a day, not 14.
     (4) Fodder: 72 hands cut over a tonne between two of the governor's hourly looks, and the field sacks are outside its
     count. A policy `max` (fodder 700, flour 240, grain 800 kg) now holds inside the hour, sacks and bags counted
     (`_policy_room`, also the cap on imports). (5) Grain: the treasury bought 1200 kg while the fields made what was
     used; an import now covers only the use the town does not make itself. (6) The mill and the ovens: porters took the
     nearest load, so the shops filled while the works stood empty; grain, flour and fuelwood bound for a works are
     claimed first (`BREAD_CHAIN`), and a works keeps 8 hours of them. A house buys two days' meals of several foods, grain
     only to a day's meals. (7) Missed meals: a house whose grown hands all work far plots could never shop. A
     jobless adult does the house's errands; with none, a worker goes only under 2 meals a head and before 14:00.
     **Six days** (`esper_sim_audit_test --no-desert --days=6`, run esper-fix-12): **24 / 0**, walking 15.0% (the limit
     is 15%: no slack); 0 missed meals. Bread 2524 kg made against 2728 eaten; held at midnight 672, 457, 633, 706, 812,
     835 kg (a dip on the first day, then rising). The fourteen-day runs below answer what six days could not.
     `town_audit esper --days=2` 25 / 0 / 0 (walking 14.8%), `ktown_test` 242 / 0, `ktown_registry_test` 31 / 0.
     Fixed on the way: a recipe's alternative input must beat the best by 1e-6 in `pick_inputs` (a stock of -1e-14 made
     the mill choose rice, no Esper good); I3 allows a fall no bigger than the night's spoilage booked that minute.
   - **Fourteen days (2026-12-23).** `esper_sim_audit_test --no-desert --days=14` (run esper-14d-6) **24 / 0**, walking
     12.4%; six days (esper-6d-6) 24 / 0, walking 12.7%; `town_audit esper --days=2` 25 / 0 / 0, walking 12.3%.
     - Treasury: level. It stands at 600 to 605 every midnight from the third day (the wage reserve) and 630 to 1000 at
       noon: wages take whatever comes in above the reserve.
     - Bread 6904 kg made against 6137 eaten; 0 hungry, 1 dole.
     - Fuelwood: the first run ran out by the tenth day (the ovens burn some 140 kg a day and the trains brought 140). They
       now bring 210 (north 90, Jabal 120); the lowest noon or midnight reading since is 97 kg.
     - Hides 270 -> 154, none bought in fourteen days: still above two days' use. The buying was tried on its own
       (`--hides=20`, run esper-hides, before the two walking fixes): 20 -> 39 kg, held there.
     - Walking: every REST was sent to the bed at home, so a far hand told to rest at the works or in the gardens' shade
       walked home and back at midday. A rest is now taken where it was sent; people resting outdoors are drawn there
       (seen in GPU shots, below). A hand whose evening ends nearer home than the field hut sleeps at home (one walked
       175 minutes out to the hut after supper in town). Erewhon's `_assign` has the same REST line
       (`erewhon/er_sim_layer.gd`), but nothing in that file was found to send anyone to a REST; unchanged.
     - C6a in Esper's own audit: a walk the raid bell or its all clear begins is timed afresh, and a lancer's walk home from
       a raid is held to its own route plus 15 minutes and half the line's length. Everyone else keeps the commute bound.
   - **The outdoor rests, looked at (GPU shots at 13:15, 2026-12-23).** `town_audit esper --days=2` 25 / 0 / 0 (walking
     12.7%), `esper_sim_audit_test --no-desert --days=14` 24 / 0 (run esper-14d-8, walking 12.6%), `ktown_test` 244 / 0.
     - The resters stood idle in their plots; they now sit cross-legged on the ground (`KSeats.CROSS_CLIP`).
     - 107 sat in full sun in grain and fodder plots, which have no palms (the sim counted "the plot's palms" as shade
       everywhere). `_noon_shade`: from an open plot or a well the rest is in the field shade within 12 minutes' walk on
       every noon, not only a hot one; with none, under the nearest date plot's palms (`_near_palms`). Now 0 in the
       open plots; one at the tanks still sits in the sun (no shade or palms in reach). The 14 at guard posts not looked at.
     - Found by the fourteen-day run: a larder with scraps of three foods adding up to a meal, none of them a meal by
       itself, sent the house home to eat, where it ate nothing, over and over, and never went to buy. "Eat at home" now
       asks what the eating asks (`KTownNeeds.has_meal`). **Battered Port had it too**, in
       the larder and in the pail (`bp_sim_layer.gd` `_task_eat`), and takes the same fix: `town_audit` 24 / 0 / 1 (C10
       missing, as before), walking 11.8%; `battered_port_sim_test` 40 / 1 with a scraps household added (the one failure
       the carts' 171 clips, as before). Its houses start with some 60 days of food, so no short run reaches it.
     - **The carts' 171 clips are fixed (2026-12-24).** Not two lots but the way of routing: of 3348 legs a cart could be
       sent on, 638 cut a lot, on the first or last stretch between the street and a door (a hop went round by one waypoint
       or straight through, and the cart's own place at the door was moved over with no look at the lots). `_clear_hop` now
       finds the shortest way by the lots' corners, also where a street runs over a lot (the ancestor gallery `rim:5`);
       `_find_stands` gives each door six places clear of the lots and of each other, found while the town loads (4.6 s).
       8856 legs, 0 cut; the test now tries 984 ways besides the day's own: `battered_port_sim_test` 44 / 0.
       The street over `rim:5` itself is the layout's and not changed, so walkers can still be sent along it (not looked at).
     - `exposure_of` still counts anyone sitting in any plot as shaded (a packed meal eaten in the open grain).
   - **Left.** (1) No skill by trade, no lamp records, the fifth check (the ratchet) not built. (2) Leather and the hold:
     no leather for 30 game days.
   **7b, Loj Twenny (2026-12-17, `claude/recon7b-loj-twenny-ce58d4`).** `loj_twenny/lt_sim_layer.gd` is a host: steps 3
   to 6 and the chain in one pass, each call keeping the hold's arithmetic, so no number moves.
   - Stores (3): `held`, `room_for`, `_put` on `KTownStore` (the places' `stock`, `cap_kg`, `cap_m3`); a pantry's,
     a train's and the Travellers' room on `load_room`; `_take` on `take` (a good used up leaves its stock, so an
     emptied trolley reads empty); a bag on `load_kg` and `KTownCarry.load_add`.
   - Money (4): the accounts opened by `open_account`; `_bal`, `_pay` on `balance`, `pay`; the day's close on
     `day_close` (the market's till past 10 chits to the chest, then up to 2 a worker into its household's purse over a
     reserve of 300); the market's trade window on `shop_lines` and `shop_open`; the player's trade on `book_trade`.
   - Walk and places (5): the hold's ways are a `KTownWalk` keyed by the export's nav ids (its Dijkstra gone: the script
     A*, `route_ids`; a walk between two places by `pair_m`; a route failure is `walk.metrics.route_fail`); the places
     are `KTownPlaces` records (`add`), a standing spot given back by `release_slot`. Seats were already KSeats.
   - Carriers and work (6): the trolleys are `KTownCarry.carrier("cart")` records and their jobs wants on one
     `book` (`want` at most a trolley's bed and not under 5 kg; the hour's plan reads `promised_from` and
     `coming_into`; `claim` with the walk's minutes as the distance, since a cavern's ways are not the straight line;
     `drop`); `jobs` is a read-only view of the book. A person's strength is `KTownCarry.strength` (a child's 8 kg is
     not 6, but no child runs an errand). The works' make is `KTownWork`: each recipe a `recipe` record (the hold's
     numbers, one batch a worker-hour), `rate` for the governor, `hands_present` and `present_by_place` for the hands. A
     purchase is bounded by `KTownNeeds.buy_kg`.
   - The chain (7): `_build_task_chain` on `KTownTask` (`TASK_ORDER`: meet, errand, eat, haul, park, free, work; the
     timetable's block the fallback), the block worked out once a choice (`_task_ctx`). The missed meal before a rest or
     a sleep is the `"fed_time"` meal policy (`MISSED_MEAL`: seven hours since `last_meal` and `meal_try`), not
     `"pressure"`: the hold eats by its turns' timetable, and its pressure meters set the mood and the work's efficiency
     rather than send anyone to eat. Act times from `KGamePace.ACT_MIN`: the errand's BUY (12, as it was), the missed
     meal's EAT (25, as it was), and a haulier's company after parking its trolley (SOCIALIZE 35, was 10). WATER 8,
     STOW 5 and BATHE 45 are not in the table and stay the hold's.
   - Kept, and why: the meters' fill and rise table (`NEEDS`): ACT_MIN says how long an act takes, not what it does to
     a pressure meter, and no shared table carries fills (Skywatch keeps `NEED_FILL` for the same reason); the mixed
     bowl (`_eat`: mash, grain and water a meal, where `eat_from` eats one food); the hot-bunked berths (three sleepers
     a berth by turn, where `KTownPlaces`' beds are one a sleeper); the nearest free standing spot to a point
     (`_pick_spot`: `KTownPlaces` has slots by index and Longsong's shares, not this); the output weighted by each hand's
     efficiency (no crew share); the train and the Travellers as caravans.
   - Deleted: `route_m`, `_kg_m3_of`, `_job_kg`, `_job_seq`, `nav_id`, `nav_p`, `nav_adj`, `nav_ix`, `_route_cache`,
     `_dist_cache`, `CARRY_KG`; the bodies of `route` (Dijkstra), `walk_min`, `held`, `room_for`, `_put`, `_take`, `_room`,
     `_bag_kg`, `_bag_add`, `_cart_room`, `_claim_job`, `_add_job`, `_present`, `_at_work`, `_bal`, `_pay`, the accounts'
     opening, the day's close in `_end_of_day`, `shop_record`'s lines and ledger, `book_player_trade`'s branches, and
     `_choose_task`'s branches (now `_task_meet`, `_task_errand`, `_task_missed_meal`, `_task_work`).
   - Runs, four days, HEAD and this step in one checkout on the real data (`godot/data/vehicles/catalog-props*` from LFS
     and the Tungang pack linked: without them the hold has no children's mats and 143 people, not 166): the one audit
     25 / 0 / 0 both, its output identical line for line (166 people, 2042 meals, 426 pails, 2029 drinks, 125
     purchases, 7 caravan trades, 63 trolley loads of 3508 kg, walking 10.6%); the own audit 23 / 23 both.
   - For the master session: `KTownPlaces` wants a nearest-free-spot claim and turn-shared beds; `KTownCarry.claim` a
     distance Callable (the walk) beside the door's line; `KTownWork` the hands present as a list (each one's
     efficiency); `ACT_MIN` rows for drawing water, stowing and bathing, or a ruling that they are not everyday acts;
     the hauliers push their trolleys at the walk's pace, not `town.cart_ms`; the trolleys' wants are never `take_up`
     (a loaded want still counts at its source, as Esper's).
   **7b, Battered Port (2026-12-17, `claude/recon7b-battered-port-40cdf0`).** `battered_port/bp_sim_layer.gd` is a host on
   the shared modules; its own rules are policies on them.
   - **The choice of task on the chain** (`KTownTask`): `TASK_ORDER` and `_build_task_chain`, Esper's pattern. Its own
     steps: the dead, a landing's bell (`_raid_task`), the undertakers, the heat (`_heat_task`, now a policy that
     returns its task) before the night; the night watch's morning sleep after it; the market hour's company
     (`trade`) before the lonely's. Policies `_task_drink` (a watch drinks at its post), `_hungry` (the meter under
     LOW or the schedule's meal hour under 0.75), `_task_eat` (the pail at the post, home, a food shop, the dole),
     `_task_work` (the pail taken, a rigger's or a hand's carrying job first). The bell's "nobody down to the quay" stays
     a host rule after the chain.
   - **The everyday acts on `KGamePace.ACT_MIN`** (`KTownTask.act`): drink 5 to 6, buy 10 to 12, relax 45 to 40, the
     market hour's company 40 to 35 (the town's own values, now gone); eat 25, the pail 20 (EAT_PACKED), company 35,
     play 40, a stretch of work 60, cooling off and rest 45 were already the table's. Not in the table, kept as tasks:
     SLEEP (to the morning), DOLE 5, the carriers' LOAD/UNLOAD 1.5; WARM_UP takes COOL_OFF's time (no row of its own).
   - **One order book** (`book`, `KTownCarry.book()`); a want's `use` tells its three kinds apart (`_wants_of`):
     `deliver` (the old `deliveries`: standing wants by `standing`, `asked` for its `q`, `take_up` and `landed` for
     `order_take` and `order_set_down`, closed by `drop` once nothing is asked, carried or claimed); `down` (the old
     `down_orders` and `_down_claimed`: one want a good, kind "hoist", rim to quay, the carts' CART_CAP in its
     `claimed`, the cradles' loads `less`); `ship` (a ship's outbound, the old `to_load`: a want a good from its store,
     kind "porter", taken up as the porters pick it, landed as it comes aboard, dropped as the ship sails).
   - **Carriers as records:** each hoist's cradle `KTownCarry.carrier("hoist", ..., {cap_kg: HOIST_GOODS, ends: [foot,
     head]})`, a run's room by `room_of`, only "hoist" wants lowered; each ship `KTownCarry.ship(id, hold, berth,
     [store])` with its cargo as the record's load (`ship_cap`, `ship_kg` read it). The heat, the hoists' people seats
     and the company kept at home and at work (`SOCIAL_KEPT` in `_complete`) stay the town's own rules.
   - **Deleted, a shared module owning them:** `_pail_kg` and `_cargo_total` (`KTownCarry.load_kg`), the if-chain of
     `_choose_task` (the chain), `_nearest_with`'s loop (`KTownPlaces.nearest_by_walk`), the `deliveries`,
     `down_orders` and `_down_claimed` dictionaries and the ships' `to_load` (the book), the `HOLD_KG` lookup in
     `ship_cap` (the ship record), the calls on the old `order*` wrappers. `_in_window` now delegates to
     `KTownPlaces.in_window` (at h and h + 24: the shared test does not wrap a night's window). The adapter reads the
     book (`_wants_of("deliver")`) and `KTownCarry.load_kg` for the pail.
   - Two-day audit, this step: 24 / 0 / 1 (C10 missing, as before), walking 11.8% (11.2% before): 30841 meals (31266),
     46464 drinks, 750 porter trips (754), 46 hoist runs (39), 38 cart trips (39). The lines that move are the shared
     act times': a drink a minute longer, a relax and the market hour's company five shorter, so the chain is asked at
     other minutes and the crews and porters stand at their posts at other times. `ktown_test.gd` 235 / 0;
     `battered_port_fight_test` 18 / 0, `battered_port_party_test` 14 / 0; `battered_port_sim_test` 37 / 1, the one failure the base's too (carts clear of the lots: 171 clips here, 290 in the base
     run in this checkout, rim:17 in both; this step against the base over its three days: meals 46359 / 48515, porter trips
     1358 / 1403, hoist runs 77 / 86);
     `battered_port_test` stops at its first check in this worktree (`res://data/kits/eternian.glb`, a git-ignored
     kit pack, is not here).
   - For the master session: `KTownPlaces.in_window` and `KTownTask.in_window` do not wrap a window past 24 (the
     `[18, 30]` their doc names); `ACT_MIN` has no WARM_UP or DOLE row (Esper's dole 4, this town's 5); no town calls the
     old `order*` wrappers now (only `ktown_test.gd`); a per-key close of a standing want (the old `order_prune`) is
     written here by hand on `asked`, `drop`.
   **7b, Kautoa with Valapo (2026-12-17, `claude/affectionate-ramanujan-251571`, cut from 7a).** One code runs both
   towns (`isles/is_sim_layer.gd`, 3121 lines before, 201 fewer after), so both moved at once, steps 3 to 6 first:
   - **3 stores:** `held`, `room_for`, `_put`, `_take`, the bag's and a hold's room are `KTownStore` (`held`,
     `room_for`, `put`, `take`, `load_kg`, `load_room`) and `KTownCarry.carry_room` / `load_add`.
   - **4 money:** `_bal`, `_pay`, the shop's lines and opening, the player's trade booking and the day's close (tills,
     treasury, households' wages: float 20, cap 2.5, reserve 120, as before) are `ktown_money`.
   - **5 walk and places:** the walk graph is `KTownWalk` (native A*, Kautoa's 40 m grid, 9 m links, 30 m lanes on a
     clear line, the pieces bridged to the main one as before); its own hash, grid, route cache and A* are deleted.
     Slots and standing are `KTownPlaces` (`take_slot`, `release_slot`, `stand_hold`, `stand_clash`, `stand_release`,
     `in_window`). The town keeps its 160 m act grid for `_nearest_with` (gap 1 below).
   - **6 carriers, needs, work:** the porters' board is the one order book (`book`; `jobs` is a read-only view of its
     wants; `want`, `reopen`, `let_go`, `drop`, `take_up`, `landed`); the porter's beat stays the town's claim (gap 2),
     its "pid|g" indices kept beside the book (gap 3). The lakatoi and oruwa are `KTownCarry.ship` records, their port
     Valapo, an abstract town; the farm carts are `"cart"` carriers between their warehouse and the farms' books. The
     meters fall by `KTownNeeds.decay` (the town's DECAY and NEED_KEYS copies deleted); the hour's work is
     `KTownWork.hands_present`, `rate`, `crew_share` and `inputs_limit`.
   - **The chain:** `_choose_task` is `KTownTask` (`_build_task_chain`, `TASK_ORDER`: a meal before sleep, the night,
     drink, a basket meal, a shop's bowl, the eat step on `meal_policy("meter")`, the errand, work with the porter's
     beat and the shopkeeper's fetch, the feast, the midday rest, company, a child's play; relax the fallback), each
     policy the old branch's body. Everyday acts take `KGamePace.ACT_MIN` through `KTownTask.act`: drink 4 -> 6, the
     shop's bowl 15 -> 25, a meal before sleep 20 -> 25, buy 10 -> 12, the midday rest 40 -> 45 (a basket meal is
     EAT_PACKED, 20, as it was). No override. The dole (4), the feast (45), a sleep to the morning and a porter's wait
     at its store (10) are not everyday acts and keep their own minutes (`DOLE_MIN`, `BEAT_WAIT_MIN`).
   - **The porter's pace:** a person with a load walks at `KGamePace.TOWN_PORTER_MPS` (1.2 m/s, `PORTER_M_MIN`), the
     rest at the town walk; `c.speed` holds it, the walk's position reads it, the adapter reports it as `m_min`. C6a's
     bound is a walk's time, so both audits now scale it by the pace (the adapter by the porter's, the town's own audit
     per person): a laden porter's 1 km haul across Valapo took past 300 minutes at 1.2 m/s.
   - **Kept:** the scale (6040 and 2095 people), the wards (`is_sim_wards.gd` untouched), the quest hooks
     (`kautoa_hooks_test` 25 / 0), the kingdom's other lands as abstract towns.
   Two-day runs, base -> after:
   - Kautoa, the runner: 24 / 1 / 0 -> 24 / 1 / 0 (I3 4 -> 5, every line a farm cart casting off: the runner gap);
     walking 14.9% -> 14.8%; 41531 -> 41414 meals, 65735 -> 64828 drinks (a drink is longer), 1832 -> 1745 carried
     loads, 0 hungry; 2 days in 503 s -> 358 s (the step: nav 672 -> 584 ms, people 4068 -> 2853 ms, warm 2113 -> 713 ms).
   - Kautoa's own audit 23 / 0 -> 23 / 0, 434 s -> 281 s; 0 route failures.
   - Valapo, the runner: 24 / 1 / 0 -> **25 / 0 / 0** (its one I3 a cart casting off, in a minute this run did not
     repeat); walking 12.0% -> 11.7%; 14609 -> 14563 meals, 44 -> 38 doles, 0 hungry, 639 -> 634 carried loads; 2 days
     in 178 s -> 137 s. Its own audit (--town=valapo) 23 / 0. One finding on the way, fixed in the town: a porter
     sent 400 m straight across an inlet walked 1.3 km by the streets (308 min, C6a). The walk graph is not the cause
     (a probe of 458 door pairs gave the same route lengths on the old graph and on KTownWalk): the town posted a
     load by its straight distance, so a want whose door-to-door route is over COMMUTE_ROUTE_M (900 m by the
     streets) is no longer posted (_add_job, metrics.haul_too_far).
   - `isle_town_test` (Kautoa 14 / 2, the same two fails before and after, both of the drawn town, not the sim: 97 lots not
     in the kit pack and one MultiMesh of boxes;
     Valapo 16 / 0), `kautoa_hooks_test` 25 / 0, `ktown_test` 235 / 0.
   Gaps sent to the master session: (1) `KTownPlaces.nearest_with` scans every place and takes no `ok` filter;
   (2) `KTownCarry.claim` takes no filter, so a porter's beat cannot be put to it; (3) `promised_from` and
   `coming_into` walk every want; (4) the runner's I3 has no exports allowance.
   **7b, Skywatch a host on the shared modules (branch `claude/sad-meninsky-2e206d`, from 7a's tip 2c2593bfe).**
   `skywatch/sw_sim_layer.gd` alone; no shared module edited.
   - **Stores on `KTownStore`:** `_place_hold` is `KTownStore.sections_fill` (one good a section, the recipe's outputs
     reserved where the stock is a works' own), `_hold_room` is `sections_room`; `_reserve_out_sections` deleted.
   - **The order book:** `_haul_wants` and its `_want_add` are `haul_book = KTownCarry.book()` and `want_most`; the
     in-flight loads come off with `less` and `prune`; a cart takes a want through `can_take`, `asked` and `take_up`.
     Carts are `carrier("cart", ...)` records (`_cart_carrier`), porters `carrier("porter", ...)` at their strength's
     share (`_porter_carrier`), a two-man crate `team(...)` of the two. Wants stay in the good's units (a want's `kg`
     holds units), as Skywatch's stores count them.
   - **Meals out of the stores:** `MEAL_POLICY = meal_policy("store")` (the dishes, two wanted, a full meal at 55% of
     them); `_consume_meal_at` draws through `dishes_from` (the mess or tavern's store, else the pantry, a dish whole or
     not at all) and eases through `meal_ease`; a dish eaten out is a full meal. The cooked bonus and the metrics stay.
   - **Places on `KTownPlaces`:** `place_reg = KTownPlaces.new(places, ids)` (`acts` the place's activities);
     `by_act` and `open_at` replace `_places_by_act` and the hour checks; `_shift_window` and `_is_hour_in_window` are
     `KTownRota.window` and `in_window`.
   - **The choice of task on `KTownTask`:** `_choose_next_task`'s inline branches are a chain (`TASK_ORDER`: hero,
     mate, night, wake, drink, supper, eat, bag, unrest, work, errand, moot, social), each branch's body a policy, drink a
     `pressure_step` on `c.needs`, eat gated by `hungry` on `meal_policy("pressure")` or a mealtime; `settle` sends a
     task with no known place home.
   - **The one table of acts:** drink, eat, buy, a stretch of work and free-time company and rest take
     `KGamePace.ACT_MIN` (drink 14 -> 6, eat 24-28 -> 25, buy 18-22 -> 12, work 75 -> 60), the heroes' everyday acts
     too. Kept as Skywatch's own: sleep, the crate mate's wait, the bag carried home, the unrest crowd, the porters'
     legs and the heroes' scripted work. Contemplation keeps its minutes under a key a kind (`CONTEMPLATE_MIN`:
     `vigil` 45, `stargazing` 34, `witness` 30, `reflection` 38; the task's `contemplate_kind`), for 7c's rows
     (the owner, 2026-12-17: one shared time a kind, the same in every town).
   - **Host rules that came with the shorter acts** (the audit's walking share rose to 15.2% and C9, C8 and C13 moved;
     each is Skywatch's own rule, no shared value overridden): company, rest or reflection go on where one already is
     (a venue, not a home, that offers the act and is open); a worker at the post drinks from the water kept there when
     the nearest well is more than 15 minutes off (`_post_or_well`); a night worker's mealtimes are on waking and after
     the shift (KTownRota's night), and everyone takes a cup at home on waking (the `wake` step: a meal eases thirst, so
     a day-sleeper fed twice went a day without a drink act); one far from home whose round and the walk back would run
     into bedtime goes home now, and one at home in the hour before bed stays in; the porters' loads go round strictly
     in turn (on a slow day every porter carries one before any carries a second).
   - **Stays the host's:** beds (claimed in the poses), seats, the eff-weighted hands at work
     (`_tick_hourly_production`), news, law, unrest and the moot (steps in the chain), the hourly and daily ticks.
   - **Gaps sent to the master session:** `KTownWork.hands_present` and `present_by_place` read fixed keys (`place`,
     `t1`) and count heads: Skywatch's hands are weighted by `eff` (a key and a weight callable would serve it); no
     CONTEMPLATE row in `ACT_MIN` (ruled: rows a kind in 7c); `KTownCarry.want_add`, `want_less`, `want_prune` (the
     wrappers on Skywatch's old shape) have no caller now. The town README's lines on Skywatch (it is "not on them
     yet") are the master's to update.
   - Two-day runs, HEAD (7a's tip) and this step in one checkout: the one audit 21 / 2 / 2 (C9 1, I2 6), walking 14.4%,
     now **22 / 1 / 2** (C9 passes, I2 4), walking 14.0%: 720 people, 2944 meals, 3320 drinks, 2103 errands, 84 porter
     hauls, 316 cart deliveries, 46 caravan trades. `ktown_test` 235 / 0. Skywatch's own tests against HEAD's: the sim
     audit 44 / 0 both; news 13 / 0 and talk 17 / 0 both; storage 10 / 0 and money 19 / 0 here (not run on HEAD);
     items 4 fails both (the staged crate; the team count passes in some runs); unrest 1, law 4 and `skywatch_test` 9 fail on HEAD as here (assets
     and scenes, not the sim); trade 11 / 1 as on HEAD (the caravans' news trade). In one run before the final code,
     trade failed one more (`relief comes late`, the Izani's rice 0.76): the test's own staging tells the Izani that
     the first spare stall ware is dear at home, and when that ware is rice its later rice check sees the test's news.
   **7b, Erewhon (2026-12-17, `claude/recon7b-erewhon-fceeee`, cut from 7a).** `erewhon/er_sim_layer.gd` is a host on the
   shared modules plus its own rules:
   - **Places on `KTownPlaces`** (`places_reg`, step 5): company is sought at the places for SOCIALIZE open at the
     hour (`by_act`, `open_at`); a person is dealt the lowest free standing slot at a place with the town-wide stand
     grid (`take_slot`, `stand_hold`, given back at its next task), where it stood on `spots[seed % n]` and everyone
     dealt one spot stood in one; the beds are dealt one a sleeper (`beds_open`, `bed_take`), in the furnishing plan's
     order as before. A lot's forecourt is three rows of six spots (it was one row: with it a crowded shop's rings ran
     to 13 m, and a shopper was handed grain past the audit's 12 m, I2). The farthest slot of the two days is 12
     rings out at the caravan halt, which keeps no goods.
   - **The choice of task on `KTownTask`** (`_build_task_chain`, `TASK_ORDER`): Erewhon's order (night, eat, drink,
     work, social; the meal before the drink, as it ran), its meters' level (0.45) passed to `meal_policy("meter")` and
     `need_step`, its policies its old branches (`_task_eat`: the pantry or a bag, food coming from the house, the
     nearest shop on its own shore; `_task_social`), the fallback RELAX at home. `_social_pick` is gone.
   - **The acts on `KGamePace.ACT_MIN`** (decision 5): EAT 18 -> 25, DRINK 10 -> 6, BUY 16 -> 12, RELAX 35 (30 when
     waiting for food) -> 40; SOCIALIZE 35 and WORK 60 as before. A sleep is still taken in 75-minute stretches
     (`SLEEP_STRETCH_MIN`: the table has no SLEEP row), a haul 3 and 2 minutes at its ends.
   - **The caravan on the one order book** (`book`): each train is a carrier record, kind "caravan", its packs'
     burden its hold and its cargo the carrier's load (one Dictionary); each hand's load to it is a want from the
     store to the halt, claimed by the hand, `take_up` as it leaves and `landed` as it goes aboard (what does not fit
     goes back to its store and the want is dropped). The packs' room is `room_of` less what the book has on its way
     to the train (`_coming_aboard`); the old `coming_kg` count is gone.
   - **The goods ledger on `KTownBooks`** (`ledger_open`, `ledger_book`, `ledger_residuals`), its report's shape kept.
   - Its own rules stay host policies: the two shores (the isle buys on the isle), one shopper a house of eight
     (`_food_coming`), the market and its stores (`_food_near`, `_store_for`), the caravan's trade and its halt.
   - The adapter (`tests/sim/adapters/erewhon.gd`) now reads C11: those standing still out of doors within 0.6 m, at
     their drawn place (Esper's count, kept in the adapter so the layer has no copy); it prints the farthest slot.
   Two days, the audit before and after (the same checkout):
   - before 23 / 0 / 2 (C10, C11 missing), walking 14.5%: 6727 meals, 9986 drinks, 48 purchases, 2426 work hours,
     2214 kg made, treasury 1690;
   - after 24 / 0 / 1 (C10 missing; C11 passes, 0 pairs), walking 14.6%: 6269 meals, 10188 drinks, 45 purchases,
     2359 work hours, 2181 kg made, treasury 1665; 0 catch-ups as before. The lines moved by the shared act times: a
     meal takes 25 minutes, not 18, and a rest 40, not 35, so fewer meals in the two days (6.9 a person, C9 passes)
     and fewer hours at work (-2.8%, and with them 1.5% less made); a drink takes 6, not 10, so a few more drinks.
   Seats (C10, 2026-12-20, the same branch): `erewhon.gd` `_make_seats` builds `KSeats` from the furnished rooms'
   records (`XaFurnish`'s chairs, stools, divans and cushions: 1338 seats, 321 at 553 tables, 148 at hearths), each
   seat's height read from its mesh, and keys every room ("er.lot.0.xa_cit_palace.gate") to its lot, the sim's place,
   so `find` matches (keyed by room, 10 of 156 homes had seats; by lot, 121). The layer takes Esper's seat code: EAT,
   DRINK, SOCIALIZE and RELAX in a furnished place claim a seat, rise from it (`KSeats.UP_S`) before walking on, keep it
   for a next sitting act there; the crowd draws the seated frames. `seat_present` seats those already there when the
   seats come in, walking them to it (from where they stand, or by the rest of their route with the arrival timed
   again: a moved path end with the old arrival time was 275 C1 jumps). The adapter's `seat_audit`, its pantry
   points take the house's seats (a bag is set down from one: I2), and C11 reads two sitters on storeys more than
   1.5 m apart as not stacked (a tower house's rooms laid out alike, one above the other: 4 pairs at 0.0-0.4 m).
   - with seats 25 / 0 / 0, walking 14.6%: 6349 meals, 10201 drinks, 45 purchases, 2338 work hours, 2157 kg made,
     treasury 1665; 0 catch-ups; 364 sat at the start, 180 on average, 350 at most (RELAX most, then EAT, DRINK,
     SOCIALIZE).
   Gaps sent to the master session: `KTownCarry.KINDS` has no "caravan" (a pack train; `carrier` takes the kind
   unchecked); no shared count of the carrying a carrier has coming to it, nor of stacked pairs (Esper's
   `stacked_pairs` is still a function of its layer).
   **7b, Longsong (2026-12-17, `claude/hopeful-lamarr-997e8e`, cut from 7a).** The monastery (`oidong/ov_monastery_sim.gd`,
   `ov_monastery_econ.gd`) is a host: stores, money, the walk, places and work were on the shared modules already
   (steps 3 to 6); this step moves the rest.
   - **Meals on the policy.** Hunger is `KTownNeeds.meal_policy("fed_time")` (`MEAL_POL`: hungry 390 min after a meal,
     840 when today's timetable feeds it, a try not repeated within 60, and the host's own field `hold_min` 180: one set
     off to a meal keeps to it until fed). The policy's hooks are the house's `_meal_soon` (a timetabled meal within
     `MEAL_WAIT_H`) and `_fed_today`. `fed` and `since_fed` keep and read the minute (the seat given up, the tea house's
     meal, the porter's meal at the kitchens). A meal lasts `KGamePace.act_min("EAT")` (25, as before). Where to eat stays
     the house's (`_mess_for`, `_lay_mess`, the halls' vats).
   - **The choice on the chain.** `_decide` is `KTownTask.choose` on `_build_task_chain` (`TASK_ORDER`: `hold` a meal
     under way or on the way; `load` a porter's or carter's run under way; `night`, asleep or away, to the timetable's
     berth; `eat` through `KTownTask.meal_step(MEAL_POL, ...)`; `porter`, `carter`; `kora`, `wheel`; the timetable as
     the fallback). Every policy sets its own goal (a seat, a spot, a berth, the ring) and answers `done()`. The kora, the
     wheel, the halls' meals and the feast's timetable (a role's week of any length) are the house's own rules on the
     same data.
   - **Carts on the book.** The six carts are `KTownCarry.carrier("cart")` records (bed kg and m3; the hand cart's
     `ports` the printing house, so it takes only loads to or from there), and the econ keeps one `book`. The supply
     chain (`CART_ROUTES`) is posted as wants (`_plan_cart_wants`: a route is wanted when its source holds its level,
     less what the book has promised out of it, and its destination is under 3.5 times the level with what is on its
     way in; a load is half the source, bounded by `room_left`). An idle cart with its carter aboard `claim`s the first
     want its bed takes two units of, in route order, `take_up` at the pickup, `landed` and `drop` at the delivery. Two
     carts are no longer sent for the same load.
   - **Deleted:** `HUNGRY_H`, `HUNGRY_FED_H`, `MEAL_HOLD_MIN`, `MEAL_STAY_MIN` (into `MEAL_POL` and the acts table);
     `_walk_len` (`walk.walk_len`); the second half of `_place_for` (a copy of `KTownPlaces.nearest_with_room`); the
     routes table inside `_dispatch_idle_cart` and its own sizing of a load (the book and `room_of`).
   - **Left as they are, for the master session:** the porters still choose by haul levels (`KTownCarry.neediest`,
     with `coming_in` over the people) rather than wants on the book; Longsong's price (an EMA of the holdings, ratio
     clamped 0.7 to 1.6, 72 h) is not `KTownMoney.ema_prices` (its square root and 0.6 to 2.2), so moving it moves
     every price and meal cost; the porters walk laden at the town pace, not `TOWN_PORTER_MPS`; a role's week of any
     length is still `_sched_act` (`KTownRota.sched_of` takes a 7-day week); the ledger is kept by column, not
     `KTownBooks.ledger_book`'s by good.
   - **Two days on the one audit:** 22 / 3 / 0 as before, every failing line smaller: C9 7 -> 2 (a servant and a
     pilgrim ate once on day 31), I2 5 -> 3, I3 797 -> 770; walking 14.2% (as before); 5667 meals (0 short), 130
     porter trips, 12581 paths (0 failed). `tests/longsong_sim_audit_test.gd` 24 / 1 (C9 2). `ktown_test` 235 / 0.
     Longsong's other tests, this step against the base run in the same checkout: `longsong_ramps_test` passes;
     `oidong_longsong_test` passes on both; `oidong_monastery_full_test` 31 / 3 on both (M5's extraplanar NPCs, the
     caravans' headway and the Cham dance, none of them the sim's); `oidong_test` 100 / 1 on both (the kit's library
     sets, which are LFS pointers in this worktree); `oidong_monastery_nav_test` 11 / 0 (its first run here was cut off waiting
     on the navigation map's sync; the rerun and the base both pass).
   **7b, Girder with Pinnacle Rock (2026-12-17, `claude/recon7b-girder-pinnacle-39b429`).** Girder's layer
   (`girder/gi_sim_layer.gd`, section 7 "The town as a host") is a host on `krator/sim/town/`; Pinnacle Rock takes it
   by inheritance (`pr_sim_layer.gd` only peoples the mesa and names it), so every step below is in both.
   - **Step 3, stores.** A hold is a `KTownStore` store (`stock` is its `stocks`): `bays` containers of its kind's
     piece (`container_grain_bin`, `container_slatted_crate` in `cargo_amounts.json`), enough that it opens at most
     half full (4 to 12 a storehouse or ranch, 2 to 12 the rest), drawn with that many bays; `max_good_kg` is gone.
     A stall holds what its bed of parcels holds (`cargo_bed_kg`, 1.15 x 0.65 m, two layers) and is drawn at its stock
     (`_draw_stall`), not a fixed 12 kg parcel. A pack train holds its beasts' drawn panniers.
   - **Step 5, places.** One bed a sleeper (`KTownPlaces.beds_open` / `bed_take`, the town's beds to the town, a
     hamlet's or ranch's to its own): the named, the porters and the citizens are dealt beds in that order and one dealt
     none lives away (`away`, out of the sim). **Girder draws 582 beds for 2,654 sleepers, Pinnacle 1,132 for 3,970:
     2,072 and 2,838 people live away** (the hamlets and ranches are the shortfall). Their beds are a builder's task in
     the town's own kit (`gi_hamlets_ranches.gd`, `pr_hamlets_ranches.gd`), not the sim's. Everyone standing holds a
     place on the standing grid (`stand_clash`, `stand_hold`), a seat too; KSeats as before.
   - **Step 6, needs, meals, work, carriers.** Pressure meters on a `KTownNeeds` instance (eat, drink, sleep, company,
     rest; `NEEDS_CFG`); a person eats a portion from its household's pantry at home (a full meal of two foods, or one)
     or the packed one it filled there after breakfast, and drinks from its skin; a household's pantry is stocked by
     one of it carrying the goods home from the stall or hold its walk reaches soonest (within 600 m), paying the
     market's dues. The named and the porters keep a larder of their own at their beds. A works makes only while a hand
     stands at its station (`KTownWork.crew_share`); the salvage crew is the smithy's second recipe, not a works with no
     worker. The porters are `KTownCarry.porter` carriers (30 kg) working the stalls' wants on one order book
     (`_plan_book` each hour: a stall kept to 80% of its bed from the nearest hold that can spare it), riding the
     capstan lifts with their loads; a lift's cargo slot draws the load of the porter riding it (the conjured 28 kg
     pallet is gone). The lifts are conveyances the porters ride, not hoist carriers of their own.
   - **The chain and the table.** `KTownTask` chooses every task (`PERSON_ORDER`: a band's stage override, the refuge
     bell, unloading, night by the shift, drink, eat, errand, work, company, rest; porters: unload, night, drink, eat,
     errand, haul, rest), each everyday act for `KGamePace.ACT_MIN`'s minutes (WORK a 60-minute stretch, the second work
     spot every other stretch). Company further than 350 m on the walk from work is rest where one is.
   - **Deleted:** `_serve_household_meal`, `_restock_pantry_good`, `_step_porters_sim`, `_withdraw_from_any_hold`,
     `_deposit_porter_to_stall_or_hold`, `_haul_leg` and `HAUL_DWELL_MIN`, `_update_nomad_poses_for_hour`, the body of
     `_update_citizen_poses_for_hour` (now a jump of the clock or a slice) and the fixed-recipe loop of `_tick_slice`
     (`_produce`). The layer is longer (2,991 to about 3,620 lines): the town's own policies for the chain.
   - **Pinnacle's walk** stays straight (`_uses_routes` false) until its graph is checked, but a climb is walked at the
     pace, no longer jumped; it reads KGamePace through Girder's layer.
   - **The audit** (`tests/sim/adapters/girder.gd` reads a host's own meals, drinks, bags, beds, posts, stores and
     carriers; Mav's Refuge's adapter, which extends it, is unchanged), two days, base (HEAD's layer) then this step:

     | Line | Girder base | Girder 7b | Pinnacle base | Pinnacle 7b |
     |---|---|---|---|---|
     | passed / failed | 14 / 11 | 21 / 4 | 13 / 12 | 19 / 6 |
     | C1 teleport | pass | pass | 35830 | 3 |
     | C6a stuck | 69 | pass | 521 | pass |
     | C6b walking | 40.8% | 20.3% | 45.9% | 41.2% |
     | C7 work | 60 | pass | 17 | 6 |
     | C8 housed past beds | 2072 | pass (away) | 2838 | pass (away) |
     | C9 meals | 108 | pass | 3092 | 20 |
     | C11 stacked | 155483 | 13 | 516011 | 20 |
     | I2 / I3 | 2139 / 166 | pass / 16 | 1306 / 599 | pass / 110 |
     | I4 no containers / I5 no mass limit | 11357 / 6336 | pass / pass | 9055 / 6336 | pass / pass |
     | G1 ungoverned | bone_spears to 5106 kg | to 2666 kg | to 1116 kg | pass |

     Pinnacle's climbs walked rather than jumped took its teleports from 3,681 to 3 and its walking from 26.4% to
     41.2% (the straight line up the mesa is a long walk; the graph, once checked, is the cure).
     **The follow-up (2026-12-20).** The town's upkeep (tool wear, beast feed, worn clothes, the ale) is owed
     (`_dues`, capped at two days) and paid only out of a works' hold with a hand standing within 30 m of it
     (`DUES_REACH_M`), never taken from every store; and a household is dealt its beds near the mean of its members'
     works, the rest of it next to the first (`KTownPlaces.bed_take_near`), not in list order. Girder: I3 16 to 3,
     walking 20.3% to 18.9%, 21 / 4 as before. Pinnacle: I3 110 to 42 (all at the run's first hour, day 2 18:16),
     walking 41.2% to 38.1%, C7 6 to 4, C11 20 to 18, C1 3 to 6 (company walks at 9 m a minute), C9 20 to 21; 19 / 6.
     Left: walking still over 15% (Girder's routes and their detours, its towers above all; Pinnacle's straight line up
     the mesa until its graph is checked); G1 is the governor's step. Pinnacle's test fails its lamp panes (fewer than
     90) where the Beast Riders kit pack (`data/kits/*.glb`, git-ignored) is missing: the panes are cast on the kit's
     drawn house fronts. Girder's own test reads the muster of the rural people who live in the vale and five
     need bars.
   **7b, Mav's Refuge (2026-12-18, `claude/recon7b-mavs-refuge-f78538`).** Mav's (`mavs_refuge/mr_sim_layer.gd`) brought
   through steps 3 to 6 and onto the chain, on its own adapter (`tests/sim/adapters/mavs_refuge.gd`, no longer Girder's):
   - **Stores (3).** Each hold a `KTownStore` store, its bays of its container kind (`piece_rule`) sized to its goods at the
     layout density and drawn as that many; deposits and takes through `put`/`take` and `room_for`. A market stall holds
     what its bed lays of its good's cargo (`instantiate_cargo`, `sync_cargo`; `stall_room`), a bed that cannot say kept
     at an assumed 32 kg.
   - **Money (4).** KMoney accounts as Girder's (treasury, the market's till, the Yuni enclave's purse, a purse a household
     and band, the player's); coin from outside minted (canoe exports, the moot's toll, the camp's levy), coin leaving
     burned (the safe-conduct gift); the enclave's royalty paid owed-up in whole hundredths; market dues to the till, the
     till closed daily (`KTownMoney.day_close`); the player's barter through KTrade.
   - **Walk and places (5).** `KTownWalk` on Mav's nav graph, a Baobab lift costing half its round trip waited plus the
     ride; named NPCs, nomads and citizens walk routes. Beds dealt one each by `KTownPlaces` (the coterie and the
     canopy), a household's home its first member's bed.
   - **Carriers, needs, work (6).** Convoys `KTownCarry` teams (their beasts' pack kg), porters `porter` carriers on the one
     order book (a standing want a stall for its room; they load, unload and wait at the lift top); a citizen's errand
     basket a carrier of 18 kg. Pressure meters (`c.nd`, 0 to 100) on `KTownNeeds`; production only with a hand there
     (`KTownWork.present_by_place`, `crew_share`); the workshops' hands dealt round them in turn.
   - **The chain (7).** `KTownTask` (night, drink, eat, work, social, rest), `meal_policy("pressure")`, acts for
     `ACT_MIN`: a drink where one stands; the meals to come before bed packed at waking and at each home meal and eaten
     at the work; supper at home; the pantry short, an errand to the nearest store (a stall, else a kitchen hold, both a
     sale paying the till's dues), a portion eaten there and the rest carried home. The day shift keeps company near home
     in the evening; a hauler changes spot once a shift.
   - **Deleted or replaced:** `_withdraw_from_any_hold` (now `_withdraw_nearest_hold`, for the order book); the citizens'
     hour-window poses (now `_step_citizens` on the chain); the households' meal batch for citizens (the nomads keep
     theirs) and the stall/hold restock teleport for them; the hourly eat, drink and socialize decay; the loose
     `money` writes (royalty, exports, toll, gift, levy) and the camp's direct treasury edits; the porters' always-walking
     loop; modulo bed and workshop dealing.
   - **Audit**, two days, the base (2c2593bfe) and this step in one checkout: 11 / 14 / 0 to 15 / 10 / 0. C1 43400 to 4,
     C6a 20 to 11, C7 520 to PASS, C9 5452 to 217, C11 234916 to 102618, I2 465 to 431, I3 791 to 136, I4 no containers,
     I5 no mass limit, M1 and T1 to PASS; C8 housed (362 without a bed of their own, 398 before) and G1 as before.
     **Walking 30.9%** (the base 30.3%, with 43,400 jumps; C6b fails on both). `ktown_test` 235 / 0; `mavs_refuge_test`
     39 / 0; `mavs_refuge_society_party_test` 10 / 0; `mavs_refuge_sim_test` 13 / 1, the one the crowd-pool line, which
     fails on the base too (a headless run lays no crowd figures).
   - **The open issues, a second pass (2026-12-20).** G1: the workshops on `KTownGovern` over `KTownBooks` (the ledger
     as books, the holds, stalls and what is carried as the position; three days' cover, a floor for the trade goods,
     food at the full rate), prism resin no longer piling up. Beds: a sleeper whose quarter is full takes a bed in the
     other before a shared one, and works in the quarter it sleeps in (362 without a bed of their own to 20). Porters:
     a load walked on from the path's end to the stall it lands in (a start load with no want to the first stall of its
     good with room), and the order fetched from its hold on foot (`_porter_take_up`; `_withdraw_nearest_hold`
     deleted). Meals are packed only at the household's pantry (`PACK_AT_HOME_M`), and a home meal marks where and when it was
     eaten (`ate_pos`, `ate_min`, read by the adapter's `users`). Audit 15 / 10 / 0 to 17 / 8 / 0: G1 to PASS, C6a 11
     to 9, C9 217 to 211, C11 102618 to 100450, I2 431 to 63, I3 136 to 13; C1 4 as before. **Walking 34.7%** (30.9%
     before: the beds across the quarters and the walks home for meals no longer packed away from the pantry; by who
     and what, the adapter's new line: citizens to work 15.7%, to company 7.9%, home 7.0%, to eat 3.0%). Tests as
     before (`mavs_refuge_test` 39 / 0, society 10 / 0, sim 13 / 1, the crowd-pool line).
   - **The walking share (2026-12-21).** The canopy's jobs were dealt with no thought of home (a trader's stall by
     `ci % stalls`, the workshops in turn, a rigger's bough a random node of the whole graph): `_deal_jobs_near_home`
     deals each class again, each citizen the nearest job of its class left to its household's home (a grid searched
     ring by ring), the jobs and every workshop's crew as before, only who holds which changed. The council's company
     is kept by those living within `COUNCIL_SOCIAL_M` (90 m) of it. A named NPC sleeps in the free bed nearest its
     post (a `named:<id>` pool on `KTownPlaces`), no longer ten hours on its way. Audit 17 / 8 / 0 as before, every
     line at or under the last: **walking 34.7% to 17.0%** (citizens to work 7.7%, to company 4.9%, home 2.3%, to eat
     1.0%), C1 4 to 1, C6a 9 to 2, C9 211 to 172, C11 100450 to 62776, I2 63 to 58, I3 13 to 7; stall sales 715 to
     1022. Tests as before.
   - **The open issues, a third pass (2026-12-21).** I2: a band's pantry is no longer topped up from the stores at its
     meal; its trader (`_nomad_errand_step`) walks a basket from the nearest food store when the pantry holds less than
     a day's food, buys, waits the buy's minutes and carries it home; the band eats only with members at its camp
     (`BAND_MEAL_M`, 12 m), those eating stamped as the citizens are; the adapter counts a band meal by a fall in its
     pantry. A porter fetches only from a hold within `PORTER_FETCH_M` (320 m) and rests between legs and when a landing
     finds no room. The canopy's fixed jobs (stalls and workshops) are dealt job by job to the nearest worker's home;
     every other worker is a rigger on the walks 8-24 m from home, at most three to a node in fixed slots 1 m out. A
     trader's two spots are slots of their own by its stalls (`_slot_near`: a node with room, else the first spot of a
     sunflower round it 0.75 m clear of every spot taken), no longer one point per stall. Lease IV's 55 refiners sleep
     in the canopy beds nearest the enclave (its six bunks among them; a `geo` pool), 530 m away in the median against
     1.4 km, and no longer sleep a whole day for arriving home after their waking. The beasts' feed, the tools' wear and
     the ale come only from a store with someone at work or eating within 30 m, and the beasts never eat from a
     kitchen's pantry. A socialiser takes a seat only within 4 m of where it stands. Audit **20 / 5 / 0**, every line
     at or under the last: **walking 17.0% to 9.8%** (C6b passes), C1 1 to 0, I2 58 to 0, C6a 2 to 1, C9 172 to 148,
     C11 62776 to 44290, I3 7 to 3; stall sales 1022 to 939, porter deliveries 97 to 78. Tests as before (Mav's 39/0,
     society 10/0, the sim test 13/1, its crowd-pool line failing headless as on the base).
   - **The open issues, a fourth pass (2026-12-21).** I3: a hand counts toward its workshop's output only while its
     task runs on past the slice (`clock_min >= t1` and the task's end after the slice), so a hand walking off no
     longer makes goods from a far hold. Stacking: every rigger's node slot, every trader's spot and both workstation
     spots of a fixed job are taken through `_slot_free` (a sunflower clear of every spot taken; a workstation's within
     about 2 m, inside `AT_STATION_M`). The canopy porters eat: at meal hours (`PORTER_MEAL_H`, 240 minutes apart at
     least) a porter empty at the lift top, or done at the path's end, walks to the nearest store within 320 m with
     food to spare, eats a portion out of it (booked as consumed) and walks back; the adapter reads its meals and
     drinks off the record. A porter back at the lift top empty looks at the book again instead of walking the line up
     empty, and rests at the path's end before the walk back (the 581-minute walks of C6a). Audit **22 / 3 / 0**, every
     line at or under the last: C6a 1 to 0, I3 3 to 0, C9 148 to 126, C11 44290 to 33438; walking 9.8%, porter
     deliveries 78 to 79, stall sales 939 to 941. Tests as before (Mav's 39/0, society 10/0, the sim test 13/1, its
     crowd-pool line failing headless as on the base).
   - **The open issues, a fifth pass, and the lease's bunkhouse (2026-12-21).** Lease IV has a bunkhouse
     (`mr_arch_builder.gd` `_build_enclave_bunkhouse`): a corrugated-steel crew hall, 26 by 8 m, on a concrete plinth
     between the warehouse and the north fence, its door in the east gable (2.3 m clear, steps down), 28 two-tier
     timber bunks along the long walls (56 berths, each a bed record on its mattress), a table by the door, two
     electric lamps; checked in GPU shots, day and night. It replaces the enclave's six bunks, which were bed records
     with nothing drawn. The refiners' `geo` pool is now its berths, so the canopy beds they held are free, and the
     canopy porters are dealt the free bed nearest their lift tops: a porter empty at the lift top between 21:00 and
     03:00 walks to it and sleeps till about 06:00 (porter deliveries 79 to 60 over the run, as they now sleep). The
     named NPCs eat: at the meal hours each walks from its post to the nearest store within 320 m with food to spare
     and eats a portion there with a drink. Spots: every citizen's social spot and a named NPC's eating spot by a store
     are taken through `_slot_free` (no longer `_spread` round a node); the refiners keep company in the yard east of
     their bunkhouse, each on a spot of its own, not all on one point. Audit **23 / 2 / 0**, every line at or under the
     last: C8 housed past beds 1 to 0, C9 126 to 27, C11 33438 to 7167; walking 9.8% to 9.3%. Tests as before
     (Mav's 39/0, society 10/0, the sim test 13/1, its crowd-pool line failing headless as on the base).
   - Left: C9's 27 (12 of them canopy porters on a long run past a meal window, a few silk reelers); C11 (about 36
     pairs a sample in the afternoon: riggers and cooks at work near each other). The quarters' beds are not added
     to: with the refiners in the bunkhouse every sleeper has a bed of its own.
8. **The thin layers.** Lizardmen and Warden take the shared crowd and books when they get a real economy; until then
   they are marked as display only.

   **Longsong on the registry, and the shared line runner (2026-12-24, `claude/town-audit-adapters-c95cc8`; the owner:
   Longsong and Erewhon next, for the open world build).**
   - **`town/ktown_lines.gd` (KTownLines) is the one way a town after Esper runs the registry:** `place` reads a works'
     lines (`[recipe, posts, station, power, {renames}]`) through the polity's gate, `split` deals the hands at work,
     `run` works the hour (hands, inputs, room, the governor's pace) and `report` says what bounded each line.
     Esper still has its own copy of this. Ten checks in `tests/sim/ktown_registry_test.gd` (41 / 0).
   - **Four recipes added, estimates for the owner to confirm:** `butter_tea`, `order_gear`, `relic_seals`,
     `mini_procrastinator` (the last three the Order's only).
   - **The works at the registry's rates.** Twelve lines at the gardens, the orchard, the printing house, the refectory
     and the Restoration Halls, none refused by the gate. Fuelwood takes charcoal's place; cloth, brass, lenses,
     steel, fruit and dried fruit are goods now. A cook makes a tenth of what the old numbers gave, so there are thirty
     cooks (12 before) and twenty-eight porters (16), and a porter carries 30 kg (25).
   - **Food past three days' use.** The kitchens keep the Feast, and at the governor's usual cover their bins stood
     empty after it: tsampa and butter tea have shelf stocks of 4.2 and 5.4 t. Six days: 2566 tries at a meal that
     found none became 34.
   - **Trade lands what the house uses:** at most four days of it, or the cart routes' keeps; a good another caravan
     carries on lands as it fits. The gifts' barley and butter are all taken in, the rest of them by the same rule
     (their ink alone was more than the presses use).
   - **A guest whose purse is down to a day's meals goes home** and the next takes the berth with a purse of their own.
   - **Checked.** Two days: 24 / 1 on its own audit (C9: one pilgrim; two people before), walking 14.4% (14.2%), 5687
     meals, 0 short. Six days, the Feast in them: 23 / 2, C9 20 (servants and pilgrims, not traced), C6b 20.9%: 13.7
     to 15.6% on every day but the Feast, whose procession is 49%. `oidong_monastery_full_test` fails the three it
     failed before (M5, the caravans' headway, Cham); its day's thresholds for chronicles and for the crafts were the
     old rates', and now ask for a kilo of chronicles, and for crafts that match their hand-hours at the
     registry's times. No six-day run of the old code was made to compare.
   - **Left open.** The treasury gains some 1400 T a day, the delegates' silver a large part of it. 30 t offered by
     caravans in six days rides on unbought.

   **Erewhon on the registry (2026-12-24, `claude/town-audit-adapters-c95cc8`).**
   - **Eleven lines through KTownLines**, none refused by the Sultanate's gate: fish, salted fish, the orchard, the
     hives, tools, dyed cloth, brocade, silk cloth, reeled silk, tea and cacao. The city has no fields: its grain and the
     works' raw goods come by the Great Caravan, up to two days' use or what its places keep. The governor sets each
     line's pace; the stores' hands carry to the works and shops (30 kg a load, at most 515 m by the streets).
   - **Prices are the inputs and the hands' hours** (brocade 40, saffron 130, silk cloth 19, tools 4.8, gold 600 a kilo). The
     saffron house is a shop: saffron is 400 hours a kilo where it grows. A train's purse is 600 qud, the treasury opens
     at 2400. For the owner to confirm.
   - **The isle is fed by a boat.** Nothing carried food over the water: its houses ate their larders up in a week and
     starved with 100 to 250 qud each, and its three works stopped. The provision boat (`_tick_ferry`, 400 kg) loads at the
     harbour quay when the isle's landing is short and a hand is at work there, crosses at 2.9 m/s and lands what the
     ghat's barrels take. It is a record: not drawn, no crew; the ferries on the lake run their own loop.
   - **Houses with no post.** 94 of 156 have nobody in work and no other income. A house buys what its purse runs to (it
     was a whole basket or nothing), two meals a head, and the treasury pays for up to 3 kg a trip of what it cannot, as
     Esper's reeve does: 74 kg and 88 qud in ten days.
   - Company is sought within 45 minutes' walk (60).
   - **Checked.** Two days 25 / 0, walking 12.6% (14.6% before the registry). Ten days 24 / 1: one person ate once on one
     day; walking 13.7%, 30,835 meals, the treasury 2400 to 3176. The two-day run was made before the porters' limit was
     measured by the streets. `erewhon_test` 31 / 6, all six the Lake Towns it also
     builds (great-isle's monastery model is an LFS pointer here; five draw lots as plain boxes, cause not found; not
     compared with the old code).
   - **Left open.** Half the lake's catch rots (2.2 t of 4.1 made in ten days) while the salting racks are short of
     fish. One pair stood within 0.6 m at one moment in each of the four ten-day runs before the last, not in the last.

**The integration branch merged in (2026-12-24, `claude/merge-1205` at 6064d4aaa).** Eight files conflicted.

- `es_sim_layer.gd`: the shared task chain stays; theirs adds a rest at the works between two shifts (`_task_relax`), the
  bag drawn in the hand, and `setup_steps` (the sim set up a few steps a frame).
- `is_sim_layer.gd`: the shared carry book stays, with their limit on a porter's walk by the streets (`_porter_reach`).
- `er_interiors.gd`: both sides. `es_town.gd`, `.gitattributes` and the three copies of a skill note: simple.
- **Checks after the merge:** `ktown_registry_test` 41 / 0, `ktown_test` 244 / 0; two-day audits: Erewhon 25 / 0, Esper 25 / 0,
  Kautoa 25 / 0, Valapo 25 / 0, Longsong 24 / 1 (one pilgrim, as before); `erewhon_test` 45 / 0; the monastery's full test
  fails the three it failed before (the extraplanar NPCs, the caravans' headway, the Cham dance);
  `xanadu_placed_sites_test --only=esper` 85 / 0.
- **Git-ignored inputs a fresh checkout lacks:** `data/xanadu-lake/kits` (without it five Lake Towns fall back to Erewhon's
  pack and draw 135 to 218 boxes each); `data/xanadu-drawn` (the open world's ground: copy it, then `bake_se_expansion.py
  --pins-only`). `--no-life` also leaves out the plants, so the placed sites test's two plant checks fail with it.
- **A town's sim in the open world has a pattern now:** Esper's, in `xanadu/xa_placed_sites_mount.gd` `_start_sim` and
  `xa_placed_esper_sim.gd`. Erehwon City has its own now (below); Longsong has its own too (below).

**Erehwon City's people in the open world (2026-12-24, `claude/town-audit-adapters-c95cc8`; the owner: "the whole city").**
`xanadu/xa_placed_erehwon_sim.gd` is Erewhon's sim (`er_sim_layer.gd`) on the 1,524 buildings the open world draws. The mount
(`xa_erehwon_city_mount.gd`) starts it when the city stands; `--no-erehwon-sim` leaves it out.

- **Who.** 15,014 people, one a drawn bed; the other 18,574 of the census are totals (`KTownAbstract`), fed apart.
- **Roles** by a building's piece without its variant (`ROLES`). The kilns, quarry, mint, lacquer works, mills, generators and
  dock yards have hands at posts and make nothing: their goods are not among Erewhon's yet.
- **District markets.** Six quays and thirty more buildings, chosen to be near the most people, then by the streets for
  houses a terrace wall cuts off. A barge or a pack train a day to each, sized to what it is short of; its porters
  carry on to the shops and works round it.
- **Suppliers are a list** (`SUPPLIERS`: the road's end, what it can send). The farms round the city and the upland hamlets
  the owner plans are rows to add. `sends` is unlimited for now and is not read yet.
- **The books are not balanced on purpose** (the owner, until the kingdom is there): the treasury (90,000 qud) is filled back
  each night and booked as imported, about 8,000 qud a day.
- **Time.** Tasks end off a list by the minute, needs are drained when a task ends, the hour's work runs a piece a frame, all
  within 4 ms a frame (`TICK_MS`). The setup's plain data and the 150 minutes lived before the start run on a worker. Out of
  range the people sleep; back in range they choose again at the clock, and nobody lived the time between.
- **Erewhon's own scene is unchanged:** its setup is the same work in named steps; two days 25 / 0 with the same goods,
  people and walking as before the split, `erewhon_test` 45 / 0.
- **Checked.** `town_audit --town=erehwon_city --days=1` 23 / 1 / 1, walking 7.3%, about seven minutes to run.
  `tests/xanadu_erehwon_sim_test.gd -- --drawn` 24 / 0: 0.12-0.18 ms a frame on average and 4-14 ms the longest (headless, no
  crowd drawn), 1.5-8 s of setup on the worker and 66-140 ms the longest frame of it, 47-65 ms the longest frame when the city
  is come back to (145 ms once, with the machine out of memory). The figures move with what else the machine is doing.
- **Feet.** The bare ground height sank those beside a house in its plinth (195 of 203 on one). `_stand_y` casts a ray down
  on the plinths, the garden paving and the ground, past the houses' bodies. In shots at 11:00 people walk the streets clothed
  and on the ground. The crowd draws the 60 nearest; about 174 were in reach of the chorten.
- **Left open.**
  - C6a: 5 of 15,014 walked past the 107-minute bound. 28 houses have no food within 400 m by the streets and no building
    near that could be a market.
  - C10: nobody sits. The city's houses are not furnished inside in the open world, so neither the stores' containers nor
    anyone indoors is drawn; the capacities are those of the furnishing plan.
  - The barges are not drawn moving, and six beasts serve whichever train is nearest the eye.
  - The isle's pleasure dome, ghat and teahouse have no beds, so no staff.
  - Not audited past one day.
  - Chorten `er:lm:545` stands against a shop row and all its standing spots are inside it (1 of 433 standing people, at 11:00).
  - The open-world shots and a headless town test together ran this machine out of memory: a kit `.glb` failed to load and
    `erewhon_test` failed 5 lake-town checks on massing. Alone it is 45 / 0. Look for `"mem" is null` before believing one.
- **The freeze when the drawn city is dropped is fixed (2026-12-25, `claude/serene-yalow-3b9624`).**
  - Cause: two bodies, `TownColliders` (94,878 shapes, 88 s to free) and `TownFurnitureColliders` (50,019, 23 s). Godot's
    physics server empties a freed body from the front, so the cost goes with the square of its shapes. 113 s in a window.
  - Fix: the mount splits both into a body a 32 m cell (`_in_cells`); `xa_shape_body.gd` takes its shapes off from the end
    before it is freed, wherever it is used; `krator/klet_go.gd` frees the city's 133,919 parts about 5 ms a frame, and the
    mount builds no new city until the old one is gone.
  - Measured: the longest frame 24-45 ms headless (88 s before), about 3-4 s in all; 63 ms in a window (RTX 5060) with the
    city in view from 13.5 km, where a frame is up to 65 ms before the drop. 6,000 rays (4,227 hit) meet the same walls and
    floors on one body and on the cells; the same leaks at exit as before. `xanadu_erehwon_sim_test` 26 / 0,
    `xs_lake_towns_mount_test` 421 / 0.
  - What a node carries is let go in pieces too: the `Buildings` node's lighting rig alone held a frame 54 ms, and 0.9 s with
    the machine out of memory (0.8 GB free). On such a machine the test's frame limits, this one and the sim's, can fail.
  - `claude/merge-1205` brings the city in by stages (`232441458a`) and still drops it whole: keep its staged add and this
    drop. Its `_strip` makes the cells itself, so `_in_cells` is only for a build that is not staged; `_tell_floors` must run
    after the last part is in.
  - Not done: the lake towns, the south sites and the other mounts still `queue_free()` a town whole (no longer quadratic).

**Longsong in the open world, with its people (2026-12-24, `claude/town-audit-adapters-c95cc8`).**
`xanadu/xa_longsong_mount.gd` stands the case and runs the monastery's own parts there (people, economy, affairs, ops,
cham), called in place. Its seat, ground and far blocks are `data/longsong-open/site.json`
(`openworld/xanadu-sphere/tools/bake_longsong_site.py`, `--check`).
- **Seat:** 407 m from its map pin, 83 m clear of the Lotus Mirror's box. The case's ground is laid in the region as one
  shape, 3 m under the case's own, eased out over 240 m.
- **A bug in the shared ground:** `xa_region_ground.gd` `_carve_box` left `shapes` out, so a chunk that only a shape
  touched was drawn uncut while `height_at` gave the shape's ground. Fixed; the test asks `_carve_box` over the box.
- **Defects of its own scene mended:** the kitchens' spots stood 3-6 m inside the ward's second terrace; the kora ran at one
  height all round; caravans outside the gate floated up to 12 m; animals bunched under the headway; a load in hand on a
  clock skip was lost from the books (`_set_down`).
- **Loading:** built on a worker, then a step a frame. Asleep past 3400 m it is hidden, not freed; the economy catches up.
- **Known:** the first sealed figure in each outfit takes 2-4 s on the main thread (headless; `KCharFigure`'s caches are not
  safe on a worker); waking after two days away takes about 10 s in one frame; the ground's colour changes at the box's
  straight edge; the Shingkha lodge, the navmesh and the grass in its courts are left out.
- **Not looked at:** the econ's other ward stores (granary, market, assembly, gardens, orchard, restoration halls) still have
  `pos` at y -7.5 where the ward stands 3 to 6 m higher.
- **Test:** `tests/xanadu_longsong_test.gd -- --drawn` 27 / 0; its own scene's full test 38 / 0 (with the character
  models). Two days' audit in its own scene 23 / 2 (I2 4, I3 514), both older than this work; traced and mended next.

**Longsong's goods where its people are (2026-12-25, `claude/town-audit-adapters-c95cc8`).** Two days' audit **25 / 0**,
0 meals short, walking 14.5% (limit 15%); its sim test 25 / 0, full test 38 / 0, open world 27 / 0.
- **I3, a real fault.** The printers and the restorers were dealt the nearest free of the workshops' 600 benches, so they
  "worked" up to 80 m from their paper. Each crew now has its own building's benches (`WORKSHOPS`: the printing house; the
  smithy and the carpenters'), and the restoration halls' store stands at the smithy. The paper mill's and dye house's
  benches are empty: nothing is made there yet.
- **I3 again, behind it.** A porter ate and loaded in the same minute; he now stays the meal's length. The archives' desks
  lie up to 100 m from their one set of vats: six vats now (`WING_VATS`), every desk within 39 m, each diner fed from the
  nearest. Sending the diners to the vats instead took walking to 16.2%. The levels rose from 150 / 200 kg to 440 / 587 in
  all: at 150 / 190 over four vats, 107 meals were short.
- **I2, the audit's.** The adapter put the refectory hall's store at the door the next porter was bound for, not where the
  load was set down; a store now also counts at its own point.
- **Not drawn:** the vats had no prop in the rooms (drawn since: the next entry).

**Longsong's serving vats drawn (2026-12-26).** `SERVING` (`ov_monastery_econ.gd`) places them, `STORES` counts the same pieces, and
the full test (39 / 0) checks that the two agree, that each stands clear on its floor and that it holds its level.
- **Nine vats and twelve arks.** Butter tea in the catalog's staved vat, tsampa in lidded meal arks: one tub cannot hold both, and
  a full-size vat holds a tonne, so the Assembly Hall needs one where four small ones were counted. Audit still 25 / 0, 0 short, walking 14.5%.
- **The Debate Court has a stand in each arcade** (`debate_hall`, `debate_west`): from one side the far debaters are over 40 m off.
- **The Assembly Hall is served from the Red Vestibule** at its south door: its own wall is full.
- **Trap: much of the case's furniture has no collider**, and a headless run reads every MultiMesh transform as identity, so a physics
  probe passed a vat standing in an armillary sphere. Rasterise the case's `world.glb` triangles instead, and look at the picture.
- **Trap: the catalog pack stands four iron posts round the round vat** (its exporter's `repairedStruts`): `no_struts` leaves them out.
- Catalog pieces under Longsong's roofs no longer take the weather's moss (`_keep_dry`).
- **Still not drawn:** the Assembly Hall's oil jars and incense chests, the meal arks of the wheel, Vault, drill ground, gardens and
  orchard, and the two stalls' chests.

**Longsong's rooms lit (2026-12-27).** The library was near black at noon. Its lamps and its rooms' baked light were right; two
faults kept them off the screen. No lamp was made stronger. Full test 40 / 0 (one new check), open world 27 / 0.
- **SDFGI wrote over the rooms' light.** `ov_monastery.gd` had the indoor surfaces take it as `IRRADIANCE` (`set_room_ambient`),
  and where SDFGI is on (the high tier, a discrete card) the engine puts its own ambient in that place: near black in a closed
  room. They take it as emission now, which SDFGI leaves alone. Any place that calls `set_room_ambient(true)` has this fault.
- **Day and night were swapped indoors.** The sun's height was read as `-basis.z.y`; the light shines along -z, so it is
  `+basis.z.y`. `KInteriorsLight.sun_up(sun)` is the one reading, for Longsong's scene and the open world. **`walk.gd` still has
  the old sign in three places** (the rooms' light, and twice the underwater effect): not changed, not looked at.
- A room's live lamps light layer 1 too, so its people take lamplight. They are still darker than the walls round them: their
  ambient is SDFGI's.

**The fold of 69 branches (2026-12-28 and 29, `claude/gallant-edison-k45tuk`).** The shared town sim met the work of sixty-nine
branches on seats, places to stand, drawn loads, caravans and laid ways. In every town the shared engine of this document is kept whole,
and that work is laid on it.
- **Two modules were called `ktown_places.gd`.** The shared one keeps the name. The other, places to stand found round what is built, is
  `ktown_standing.gd` (`KTownStanding`: Girder, Mav's Refuge, Pinnacle Rock). Mav's `_slot_near` (above) gave way to it.
- **Battered Port's ways are laid up ahead** in `data/battered-port/battered-port-legs.json` (made by `tools/bake_battered_port_legs.gd`, read
  by `battered_port/bp_legs.gd`): from the streets to every door, standing place and cart's stop, over ground, quays and steps that are drawn.
  They are nodes and edges of the shared walk graph, and take the place of `_bridge_cove_pieces`, `COVE_GAP_MAX`, `_clear_hop` and
  `_find_stands` above. A cart's trip is planned whole, its waits included (`_cart_leg`). Where the cart cannot come up to a door its
  carter carries the goods over the rest by hand (`_carry_way`). Riders wait for a hoist in file, 0.62 m apart.
- **A walk's estimate counts the laid way at both ends** (`find_route`), up to 270 m that it left out; and whether a guard is near enough to
  be called goes by how long they run, not walk (by the ways as built the barracks are 389 m off: nobody would have turned out).
- **The audit takes a bound of one's own.** A person's record may hold `stuck_min` (C6a). Battered Port gives it to who bears the dead or is
  sent for them, to who goes home from the graves (264 minutes, the longest walk of all), and to who rides a hoist on the way (its ride and
  the queue are added); everybody else is judged by the town's `stuck_bound()`. Erewhon's bound counts a load's way between any two stores.
- **A test that puts somebody somewhere, or jumps the clock, tells the mover** before each such step: `KMover.warp(c, "test")`. Otherwise the
  mover walks them after it in a straight line, and the test fails in ten places for one reason. Seconds of the world are turned into
  minutes of the town by `KGamePace.game_min`, never by a number.
- **Faults of the join, cured:** `_snap_people` (Girder, Pinnacle Rock) forgot who held which seat without giving the seats back;
  `_stand_at` there could step aside into a wall, and asks `KFloor.room` now; Skywatch's look-ahead for drawn people (`clock_rate > 4.0`)
  worked all 720 out in every frame at the shared pace; its caravans' people walked along the ground to a lodge and rose 7 m on arrival;
  caravans and carts waited for each other at a crossing for up to 64 game minutes (`_crossing_on`: a caravan swings wide where it turns);
  a porter's load is not put down where somebody is about to stand (`_load_stands`). Two of the freight vault's standing places lay in the
  gatehouse's walls, and Erewhon's quays and garden had fewer places than hands: both are `SPOTS` data. At Skywatch's dock the drovers
  waited 12 minutes for the porters, who walk 51 m in that time at the shared pace: `CART_UNLOAD_MIN` is the way there and back now
  (`main` has the 12). Who is called away on a house's upper floor takes the stairs (`sw_inside.gd node_at`).
- **A seat is on one's own floor.** `KSeats.find` measured on the plan, so in Mav's Refuge people were given benches a deck above or below
  and held them all the way there (`main` too). `SAME_FLOOR` is 1.5 m.
- **Mav's caravans' road** began inside the bunkhouse that came in with the shared engine; it begins beside it (`mr_layout.gd`). Pinnacle
  Rock's huts are cleared without the 14 script errors.
- **A cart keeps off what stands into half a street** (Battered Port, `_lane_for`): 0.4 or 0.8 m to the free side where a wall's or a
  terrace's corner is nearer the middle than half a cart.
- **A cart's ground is the rim's** (`rim_y`). `foot_y` answers with the floor of the sea vault and of the bolt-hole where these run under the
  town: at one door a wheel over the tunnel's edge had the cart 14 cm in the street. And its shafts are laid down by where the cart stands
  once its wheels have been moved, not by where it stood before.
- **Skywatch's carts and the pace** (`sw_sim_layer.gd`, `_in_the_way`). `main` pushes carts apart that come within 5.8 m of each other; here one waits for the
  other. At `main`'s pace, with 18 carts on the road nearly all day, the rules joined in `da09e0cd1` jammed: up to 98 % of an hour standing, 187 loads in two
  days for `main`'s 306. What holds now: no driving on to a crossing without room behind it (`_full_behind`); two on one crossing when their ways keep
  clear (`_ways_clear`); an arc into or out of a bay belongs to whoever began it (`_on_an_arc`); a caravan's road through a crossing counts at its real length
  (`_caravan_road`); a bay lies on level ground, off every road and every caravan's place (`_bay_stands`, `_in_a_way`); a yard is sent no more carts than
  it holds (`YARD_HOLDS`). `tests/skywatch_carts_test.gd` fails on a jam, `tests/skywatch_traffic_probe.gd` tells what holds whom. Now it is
  295 loads in two days and 1,100 in ten, with 13.5 % of the time on the way spent waiting. One deadlock in ten days is left (`HANDOFF-GEMINI-AFTER-FOLD-2026-12-29.md`, job 5a).
- **The audit after the fold** (passed / failed / missing; `main` on its own beside it; Skywatch's from before the mend of its carts):

  | | Esper | Erewhon | Loj Twenny | Kautoa | Valapo | Battered Port | Skywatch | Girder | Pinnacle Rock | Mav's Refuge | Longsong | Erehwon City |
  |---|---|---|---|---|---|---|---|---|---|---|---|---|
  | here | 25/0 | 25/0 | 25/0 | 25/0 | 25/0 | 24/0/1 | 21/2/2 | 22/3 | 21/4 | 23/2 | 25/0 | 23/1/1 |
  | `main` | 25/0 | 25/0 | 25/0 | 25/0 | 25/0 | 24/0/1 | 22/1/2 | 21/4 | 19/6 | 23/2 | 25/0 | 23/1/1 |

  Skywatch's second failure is C9, one priest's fourth meal in two days: it begins at 00:08, past the audit's midnight, where `main`'s ended at 23:52. On `main`
  he rises the last 6 m to his room through its floor; here he takes the stairs (208 m home from the forecourt instead of 183, `sw_ways.gd`). He misses none.
**Battered Port on the registry (2026-12-27, `claude/town-audit-adapters-c95cc8`).** Its works ran one invented rate each and
took no inputs for most goods. They run the registry's recipes through KTownLines now: 27 kinds of lot, none refused by the
exiles' gate (`bp_sim_layer.gd` `LINES`).
- **Six new recipes, estimates the owner accepted (2026-12-27):** the sweet potato field, kelp, nickel ore, nickel, nickel steel
  and potash from kelp. The mapping of works to lines is ours, not yet put to the owner: sake, lime, brick and alkali are made and have no buyer.
- **The mine was three hours' walk from the houses 51 m off, so nobody worked it.** Ways were joined only within 8.5 m, and
  the kiln row stops 16 m short of the next street. A dead end now joins the next street within 35 m of clear ground
  (`_join_dead_ends`), and an ore track runs from the outer ring past the mine to the kiln row (`RIM_TRACKS`). **The track is
  walked but not drawn.** The mine and quarry are given their hands first.
- **Orders go to the nearest store that has a load to spare**, one order a good (`_source_for`). They went to the store
  holding most, two to four hours off, and a new order was opened at each store that had once held the most. Several hands
  share an order; the hands of a works that has run out go up to 130 minutes for it (60 otherwise).
- **The governor hears of shortages.** Its `short` was an empty list, so a works out of clay used none, and the quarry was
  slowed for want of demand. A raw good's most is at least 1.5 times what the works' own bins hold.
- **A cart's choice gains 10 kg for each hour an order has waited.** The biggest load always went first: in eight days not one
  of 585 kg of beasts reached a butcher, though four asked.
- A delivery is set down at the door: at a full bazaar the carrier's stand was 14 m from the goods (I2).
- **Checked.** Two days 24 / 0, walking 11.8% (the same before the change; the 25th check, seats, does not apply: the town
  seats nobody). `battered_port_works_test` (new: five days from a tenth of the made goods, food stores whole) 11 / 0: all 35
  goods made, nobody hungry. `battered_port_sim_test` no failures, `ktown_registry_test` 43 / 0, `ktown_test` 244 / 0. Eight
  days from the normal opening, before the carts' change: nobody under two meals a day, walking 11.9%, the books close.
- **The audit's I2 takes a hoist's cradle for a carrier** where a store stands in reach of both hands, as it did two people.
  Only this town reports cradles, so the other towns' audits were not rerun.
- **Left open.** From low stores the chains recover slowly, held by the hauling (six carts, 30 kg a hand): in the works test
  the butchers took 132 kg of 671 raised, and books and paper were a trickle. Sail hemp and books hardly reach the ships, as before.
  No new pictures: nothing drawn was changed.

**Loj Twenny on the registry (2026-12-27, `claude/town-audit-adapters-c95cc8`).** Its two makers run the registry's recipes through
KTownLines (`lt_sim_layer.gd` `LINES`): the dark beds `fungus_bed` (1.43 kg a hand-hour, was 1.4), the vein `copper_ore` (6.67, was
2.0; PLAN.md 1.2 has its ore as copper and rare earths). No new recipe. A hand's efficiency, the blight and a strike scale the
line's rate as before. The cistern keeps its own 15 kg: water is `gathered`, drawn and not made.
- **The lamps count.** When the fans' man has no wax the hold is unlit, and the registry's penalty falls on the beds and the vein.
- **The gap station orders a tonne of ore a day** (the owner, 2026-12-27: "Bigger ore order"; the page's 48 lots, 275 kg, were a
  fifth of the 24 miners' hours). With no order all the train carried off read as demand: the vein ran up until ore filled the
  bins. The hold keeps 1200 kg cut and waiting (`STOCK_POLICY`), a train's load and a third.
- **The Line's purse is made up to 4000 chits as the train comes in**, as a ship's is, and it takes no more than it can pay for. It had
  run dry and gone on taking ore for nothing.
- **The loj's allowance.** The chest pays at the market what a house's purse is short of. A house of one wage and five mouths earns 2
  chits a day and eats 5: two of them missed meals from day 11, the first audit to run past day 10 (nothing here caused it).
- Four days 25 / 0 with the recipes alone, walking 10.6%, as before the change. Twelve days with the tonne's order 25 / 0: walking
  11.0%, nobody hungry, the vein at 0.95 of full rate, 12.8 t cut and 12.2 t gone. Twenty days at the page's order 25 / 0: walking 10.8%, nobody
  hungry, 300 kg of ore and 200 of mash a day, the allowance 146 chits in all, the chest 2000 to 1737. `ktown_registry_test` 46 / 0;
  `loj_twenny_test`, `loj_twenny_unrest_test` and `loj_twenny_sim_audit_test` pass.
- **Left open.** The ore pays more than the hold spends: the chest went from 2000 to 6300 chits in twelve days, and nothing
  draws on it yet.

### Kautoa and Valapo on the registry (2026-12-28)

`isles/is_sim_layer.gd`, one file for both towns. No works states a rate any more: each kind lists its `lines` and
KTownLines runs them.

- **What each works makes now.** Bakehouses grind rice to flour and bake it (the windmill's flour goes to them); smiths
  take iron, charcoal and timber; potters clay and fuelwood; tanners bark and hides, a month in the pit; salt pans the sea,
  three days drying; pens cut fodder and fatten beasts, and the butchers slaughter them (meat, hides, tallow, bone). Before, a
  pen made meat and hides from water, and the butchers only sold.
- **Fields.** Every crop has its registry recipe. A crop with no rule used to become rice without a word: Valapo's sugar cane,
  coffee, cotton and sweet potato fields (17 of its 25) were all "rice". They grow their own crops now, a crop with no recipe is
  an error, and Valapo buys its rice from Kautoa.
- **The hills.** The trades no townsman walks to (wood, charcoal, clay, bark, herds; in Valapo bog iron, kava and coir too)
  are kept in the farms' books, by hands and the same recipes (`HILLS`). Two wood carts, two droves to the butchers' doors (they
  take the bones and tallow back) and a cart straight to the quay with what is grown for the ships bring it in. Kautoa's quarry
  stands beyond anyone's walk and has no hands: its clay comes this way.
- **Porters** take a food shop's load before any other; a works sends for its stuff at half its keep.
- **Cacao** leaves Kautoa as pods: fermenting beans is Xanadu's craft (the registry's region rule).
- **Estimates for the owner to accept:** `coir` (a kilo an hour, as hemp), `kava_field` (two hours a kilo dried, as coffee),
  `mats` (five hours a kilo from 1.1 of coir). Coconut and banana use `orchard`, cloves `spice_field`.
- **The outlying food shops (an old fault, mended here).** About a third of Kautoa's stood past every porter's beat and ran bare
  while the stores were full: over twelve days 95 people were short of a meal. Two farm carts (`STALL_CARTS`) now sell at the shops' own
  doors, the emptiest first. They judge by the shelf alone: counting the loads posted for a shop, which no porter ever took, left
  six stalls bare for good.
- **The dole.** All of 846 doles in six days went to houses without a coin, mostly 12 to 18 people with few earners. They were sent to a shop
  first and only then to the dole; now they go straight there (`_penniless`). About 100 of 654 houses live on it: for the owner.
- **Fruit and bones.** A shop keeps 80 kg of bananas and 120 of coconuts (`SHELF`), not 240 of each: 17 t of bananas had piled up. Two
  herds, turn about, clear the butchers of bones and tallow, and the quays keep no bones.
- **Idle:** potters, smiths and weavers work at about 3% of their pace. No household buys or wears out pots, mats or tools,
  so the ships and farms are the only buyers.

**Checked on the final code (2026-12-28).** Twelve-day `town_audit`: Kautoa 25 passed, 0 failed (14.2% walking, limit 15%; 43 hungry
over the run, 268,161 meals, 2,933 doles); Valapo 25 passed, 0 failed (11.3% walking, 0 hungry, 828 doles). Island audit 23/0 in both
towns, drawn-town test 19/0 in both, `kautoa_hooks_test` 25/0, `ktown_registry_test` 49/0. All headless: no new GPU shots.

### Girder and Pinnacle Rock on the registry (2026-12-28)

`girder/gi_works.gd` (plain data) and `girder/gi_sim_layer.gd`, which Pinnacle Rock's layer extends: one change for both towns.
No works states a rate any more; KTownLines runs the lines `gi_works.gd` lists.

- **What was wrong.** Every trade had one recipe of its own, and most made goods from nothing or from the wrong thing (a cook
  turned a kilo of grain into 1.35 kg of roast meat; silk came from cordage). The town now
  keeps thirteen goods it did not have (bread, fruit, flour, salt, fuelwood, timber, tanbark, raw hides, bone, hemp, spider silk, fodder,
  livestock), and `livestock` walks: it is led, never carried in a crate.
- **Pack trains.** One a branch of the country's roads, calling at each hamlet and ranch on it with several goods at once. The drovers
  load only from a yard by the road (`hold_yard_*`); the site's people bring what it sends there. The yard stands on open ground, at most
  9 m from the stop. The Talia road's train sells abroad and brings back salt and dried fish.
- **Beds by the walk.** Households are dealt beds by the real walk to their work, lifts and bridges counted; a hamlet's reeve and a
  ranch's master sleep at their own place (they walked two hours and more each way from beds in the town).
- **The visiting bands** have a larder of their own at the camp (`hold_guest_camp`), and an envoy walks to its post instead of being
  set down there each frame.
- **Two faults only the ten-day audit showed** (the four-day one passed 25 of 25). A porter put the food it had bought into the nearest
  store instead of its own pantry, so all sixteen stopped eating on day six, when their opening food ran out. And a house with nothing to eat in
  reach sent its shopper for the good it was shortest of, however far: three bakers walked five hours for fruit. It takes the nearest now.
- **Estimates for the owner to accept:** `tack_sewn` (8 h a kilo), `bone_spears` (6 h a 2 kg spear), `fungus_ale` (a week in the vat); and
  the `reel` marked as the spider-silk culture's own workshop.
- **Fodder** is most of what Girder makes by weight (26 of about 30 t in ten days, about 20 kg green for a kilo of beast):
  the herds are replaced as the opening stock is slaughtered.
- **A shopper's share is kept for it while it walks** (`_kept_for`). A baker of Pinnacle Rock walked about nine hours in one day between
  stores that had each sold out before he came, and ate once.
- **Animals have a mover of their own, `krator/kbeast.gd`** (the owner, 2026-12-28: they "aren't supposed to be like trains on
  tracks"). A pack beast walks its own side of the road near the place its train has there, turns as its length allows, and stands
  when the clock does; a herd feeds and ambles about its pen; legs go at the rate of the ground covered (`CLIP_MS`, measured from
  the drawn feet of 70 species). The sim's times and goods do not read it. Beasts ridden in Girder and Mav's Refuge go at
  `travel.mount`'s pace, not 1.45 times it. A pack train's 1.3 m/s is 2.5 times what the millipede's walk clip covers: its legs run at
  twice their rate, the cap, and still slide a little. The three-horn, tiger, aurochs and pronghorn hardly lift their feet: new clips are owed.
- **Packs sit on the back they ride** (measured from each model), and yards stand off the crops and the road.

**Checked:** ten-day audits, Girder 25 of 25 (walking 14.0%, 31,489 kg made), Pinnacle Rock 25 of 25 (walking 13.1%, 10,693 kg made);
`girder_test` 35, `pinnacle_rock_test` 30, `ktown_registry_test` 52, `kbeast_test` 29, `mavs_refuge_test` 40, none failed; GPU pictures of both
towns' yards, trains and herds looked at. Girder's audit ran before the last yard change, which its yards never reach (no crops by them).
In Pinnacle's run before the last one a visiting trader ate once on day 8; it did not come back, and its cause was not found.

### Mav's Refuge on the registry (2026-12-29)

`mavs_refuge/mr_works.gd` (plain data) and `mavs_refuge/mr_sim_layer.gd`, on `KTownLines`. No works states a rate, input or output of its
own; the Confederacy's trades pass the Beast Riders' gate (`beast_riders`, with `spider_silk` cultural tech) and Lease IV's prism-oil
refinery passes the Yuni concession's gate (`yuni`, `chemistry_3`).

- **What was wrong.** Before, ten days of `town_audit` passed 22 of 25 (`C9` meals 215, `C11` stacked 77,281, `G1` ungoverned 1;
  walking 9.6%, 28,989 kg made). Every trade had a rate of its own and made goods from nothing or from the wrong thing (cooks made
  skewers without meat or fuel; cordwainers sewed tack from rawsilk; the Yuni retort distilled prism oil from resin with no fuel). The
  town now keeps thirteen intermediate and gathered goods it lacked (grain, flour, bread, fruit, fodder, livestock, raw hides, leather,
  bone, fuelwood, charcoal, timber, tanbark), and `livestock` walks: it is never boxed in a crate.
- **Roadside yards, pack trains and porters.** Each root camp and ranch has a drawn roadside yard (`hold_yard_*`) within 9 m of its
  convoy stop, clear of the road and crops; workers carry out to it and convoys load only there. Twenty canopy porters carry inputs and
  shelf restocks from the upper lift terminals and baobab vaults to the workshops and stalls, with beds in the central canopy near Mav's
  Crown and larder shelves reserved for them. Valley-floor fungus beds draw hands by the routed lift walk rather than horizontal proximity
  across the gorge, and Lease IV's workers are housed within 125 m of the enclave.
- **Beasts on `KBeast`.** Pack trains (`mr_sim_layer.gd`) move by `KBeast.on_road` and `KBeast.lie` with packs seated at
  measured spine heights (`_back_y`, never floating or driven when the clock pauses); the root-hollow and valley pastures and
  pens (`mr_fauna_stations.gd`) and the visiting nomad moot's tethered mounts (`mr_nomad_camp.gd`, flyers left alone) move by
  `KBeast.graze`, `KBeast.go`, `KBeast.lie` and `KBeast.legs`.
- **Estimate for the owner to accept:** `dyed_silk` (half an hour a kilo of spider-silk or silk cloth in the dye-vat with prism resin or
  tropical dye and fuelwood, a day drying, `textiles_1` on `dye_vat`).

**Checked:** ten-day `town_audit`, Mav's Refuge 25 of 25 (walking 12.4%, 131,117 citizens' meals, 132,979 drinks, 30,352 kg made, 2,350 kg
spoiled, 1,032 convoy deliveries, 1,018 porter deliveries, 5,841 stall sales; before: 22 of 25, walking 9.6%, 28,989 kg made);
`mavs_refuge_sim_test` 14, `mavs_refuge_test` 40, `mavs_refuge_society_party_test` 10, `ktown_registry_test` 55, `kbeast_test` 29, none
failed; noon GPU pictures of the baobab yard, moving and staged pack trains, south root pasture herds, nomad moot mounts and Crown market
stalls checked.

### Skywatch on the registry (2026-12-29)

`skywatch/sw_works.gd` (plain data) and `skywatch/sw_sim_layer.gd`, its works alone moved onto `KTownLines` over the town's existing
23-good unit catalog, container sections, order book, governor and books (nothing else in Skywatch touched).

- **What changed.** Every inline `"recipe"` rate and input/output map in `_register_all_places()` is gone. Each of the 38 works places
  (nineteen terrace fields, two apricot orchards, three wind-driven geared mills, the cedar woodcutters' camp, the bakeries, inns,
  chai-house, arrack tavern, apothecary, weavers, felt outfitter, bladesmith, wheelwright, four optics workshops and five almanac presses
  and scriptoria) runs `KTownLines` gated by `jimjam`, converting units and kilograms through `SkywatchItemCatalog` and clamping each
  hour's make to the place's drawn section room. Either-or inputs (`frostoat|rice` at the windmills, `tea_leaves|ivanchai` at the inns and
  chai-house, `lens_blanks|precision_parts` at the Orrery) bind to the goods each place's drawn containers accept, and `_govern_hour()`
  reads `KTownLines.govern_view`.
- **Jimjam's gate at `instruments_2`.** Jimjam holds `instruments` 2, not 3: `ktown_registry_test` checks that grinding lens blanks
  (`lenses`, `instruments_3`) is refused under `jimjam`, while mounting imported Roketstad blanks and escapements (`brass_optics_cast`,
  `optics_fitted`) passes at `instruments_2`, and under a 36-hour pass blockade both `brass_optics` and `almanacs` stall to `0.00`.
- **Estimates for the owner to accept:** `charcoal_wood` and `birch_tar_wood` (felling and clamp/retort in one forest camp where fuelwood
  is not kept apart, at `charcoal` and `pitch_tar`'s kiln times), `tandoor_bread` (`flatbread` fired over kiln charcoal), `samovar_chai`
  (tea or fireweed steeped by the urn over charcoal without milk, 12 min/kg), `pass_arrack` (frostoat and apricot mash distilled over
  charcoal, as `arrack`), `tar_poultice` (goldroot in birch-tar salve with salt, as `poultice`), `cotton_cloth` (wheel-spinning 4 h and
  weaving 6 h under one roof), `bronze_tools` (bronze tools forged and pitched with birch tar, as `tools`), `brass_optics_cast` and
  `optics_fitted` (1 h/kg mounting imported `lens-blanks` and `precision-parts` at `instruments_2`), `almanacs_folio` (45 min/kg
  block-printing inked `palm-folio` reams over lampblack charcoal) and `almanacs_observatory` (1 h/kg logging sightings and Orrery
  calibrations on `palm-folio` with replacement blanks or gears); plus `lens-blanks`, `palm-folio` and `precision-parts` listed as
  imported blanks in `gathered`.

**Checked:** ten-day `town_audit`, Skywatch 19 passed, 4 failed, 2 missing (walking 14.6%, 14,462 meals, 14,904 drinks, 165 porter hauls,
1,047 cart deliveries, 127 caravan trades, 0 route failures; `I5 cart over` moved from 323 failures to pass; before: 18 passed, 5 failed,
2 missing, walking 14.6%, 14,462 meals, 14,918 drinks); `skywatch_sim_audit_test` (2 days) 44 passed, 0 failed; `ktown_registry_test` 58
passed, 0 failed; all 15 simulation assertions in `skywatch_test` passed (`0.00000` ledger and money residuals, `0` container overflows,
`0.00` optics and almanacs under blockade; 1 pre-existing `wind_astrolabes` wheel-speed failure in `sw_celestial.gd`). All headless: no
yard, store, train or herd geometry changed.

### Esper on KTownLines (2026-12-29)

`esper/es_sim_layer.gd` was the first town whose works ran `registry.json`, before `KTownLines` was extracted from it. Its own copies of line
gating, worker-record building, hand splitting, hold accounting, line execution and the governor's recipe view (`_place_lines`, `_worker_rec`,
`_split_hands`, `held`, `_produce_hour`, `_govern_hour`) now delegate to `KTownLines` (`place`, `come_due`, `held`, `run`, `govern_view`),
keeping `func _produce_hour()` on the hourly boundary inside `_slice` (`H2`). No new recipe was needed.

- **Caravan dromedaries on `KBeast`.** `_update_camels` moves incoming and departing trains by `KBeast.on_road` and halted camels at
  `es.halt` by `KBeast.go`, sloped to the desert ground by `KBeast.lie` (`terrain_h` added alongside `height_at` on `esper/es_ground.gd`),
  standing still when the clock is held (`dt_w == 0.0`) and holding `>= 5.0 m` sequential headway (`min_camel_sep = 5.00 m >= 4.8 m`). The
  sim's caravan times, trades and books do not read the visual mover back.

**Checked:** ten-day `town_audit`, Esper 24 passed, 1 failed, 0 missing both before and after, reading the same line for line (`walking: 12.8%`,
755 citizens, 138 households, 26,789 meals, 40,691 drinks, 1,147 purchases, 5 doles, 0 hungry, 20 caravan trades, 2,424 carried loads of
39,144 kg, 884 porter trips; the one failure before and after is `C6a`, the 20 lancers walking back to `es.lot.0` after day 38's far raid
all-clear at 174 min); `esper_sim_audit_test` (`--no-desert --days=2`) 24 passed, 0 failed; `esper_test` 56 passed, 0 failed;
`ktown_registry_test` 61 passed, 0 failed; noon GPU pictures of the north-track camel train on `KBeast`, the caravan halt outside the North
Gate, and the open market's stalls and sacks checked.

### The fifth registry check (2026-12-29)

TECH-TREE 6.4's fifth check is built in `krator/sim/town/ktown_registry.gd` (`check_town_source`, `check_town_files`) and run in
`tests/sim/ktown_registry_test.gd` (`TOWN_WORKS_FILES`, 64 passed, 0 failed): no migrated town script (`lt_sim_layer.gd`, `is_sim_layer.gd`,
`gi_works.gd`, `gi_sim_layer.gd`, `pr_sim_layer.gd`, `mr_works.gd`, `mr_sim_layer.gd`, `bp_sim_layer.gd`, `sw_works.gd`, `sw_sim_layer.gd`,
`es_sim_layer.gd`, `er_sim_layer.gd`, `xa_placed_erehwon_sim.gd`, `ov_monastery_econ.gd`, `ov_monastery_sim.gd`) may state its own production
rate, time, inline `"recipe": {...}` map, or `KTownWork.recipe(...)` call for any recipe or output good in `registry.json` (including local
names mapped through `NAMES`; gathered-only draws with no registry recipe, such as Loj Twenny's water cistern, remain allowed). Negative cases
for inline `"per_hr"`, `"min"`, `KTownWork.recipe` and aliased `"rate_kg_hr"` are checked and caught.

### The eight remaining town sim files without an adapter (2026-12-29)

Before building any new full economy, each remaining town in `godot/` that has a sim script and no `town_audit` adapter was read and
classified into one of the hand-off's three kinds (*a real sim*, *a crowd with a small ledger*, or *a replay of an exported record*):

| Town | Script | What it is | What it actually runs today |
|---|---|---|---|
| **Ys** | `godot/ys/ys_sim_layer.gd` (474 lines) | **a crowd with a small ledger** | Builds a static 6-layer nav graph and 780 static citizen records, ticks a 9-good aggregate float table (`prod_per_hr` / `cons_per_hr` and `TRADE_LINES`) for 6 hours once during `setup_simulation`, and at runtime steps only `KratorSimCrowd` waypoint loops (static hardcoded need bars; no carriers, bounded containers, `KMoney`, spoilage or trade screen). |
| **Gihon** | `godot/gihon/gh_sim.gd` (114 lines) | **a crowd with a small ledger** | ~32 `KratorSimCrowd` two-waypoint walkers (`home` <-> `work`) plus a 4-pot zero-sum `money` float loop and three scalar counters ticked every few real seconds. |
| **Qiblai** | `godot/qiblai/qb_sim.gd` (117 lines) | **a crowd with a small ledger** | ~40 `KratorSimCrowd` Kora-circuit and venue walkers plus a 4-pot zero-sum `money` float loop and `kora_turns` / `oil_barrels` counters ticked every few real seconds. |
| **Strongbow** | `godot/strongbow/sb_sim.gd` (104 lines) | **a crowd with a small ledger** | ~32 `KratorSimCrowd` two-waypoint walkers plus a 4-pot zero-sum `money` float loop and `lift_cycles` / `cargo_lifted_tons` counters ticked every few real seconds. |
| **Lightwall** | `godot/lightwall/lw_sim.gd` (100 lines) | **a crowd with a small ledger** | ~30 `KratorSimCrowd` two-waypoint walkers plus a 4-pot zero-sum `money` float loop and `opal_carats` / `moonglass_panes` counters ticked every 4 real seconds. |
| **Deep Ward** | `godot/deep_ward/dw_sim.gd` (599 lines) + `dw_life.gd` | **a replay of an exported/precomputed record (with a crowd and macro ledger)** | GDScript port of `KCAMP.fleetWorld` over `golden-tide.json` (`slices["deepWard"]`) that pre-runs 91 daily aggregate ticks of 5 sea-nomad fleets (83 hulls) and an 8-good float ledger into `day_records` at setup and replays `day_snapshot(day_f)` by day index alongside `dw_life.gd`'s decorative crowd and fauna loops; no embodied per-citizen tasks, carriers, bounded containers, `KMoney`, spoilage or player trade. |
| **Warden** | `godot/warden/wd_sim.gd` (178 lines) | **a crowd with a small ledger** | 24 `KratorSimCrowd` two-waypoint walkers across three cliff benches, a raid-alarm retreat toggle, and a 4-pot zero-sum `ledger` float loop ticked every few real seconds. |
| **Lizardmen** | `godot/lizardmen/lz_sim_layer.gd` (205 lines) | **a crowd with a small ledger** | 16-26 `KratorSimCrowd` caste walkers, a `south_integration_sim.json` format check, canoe/barge tag metadata, a Chimes war-band toggle, and a 4-pot zero-sum `allotment_tons` float loop (no coin by Lizardman taboo, and no embodied allotments, carriers or containers). |

None of the eight was a real sim when surveyed; the owner then directed twelve open-world settlements across Greater Xanadu, SE Basins,
and the Eastern Highlands (**Gihon**, **Qiblai**, **Lightwall**, **Strongbow**, **Tuatara**, **Komodo**, **Shel-Hīru**, **Shāh-Isṭabal**,
**Krimsan-Grōbh**, **Thalaba & the Dalab Trade Mission Bio-Hub**, **Darling**, and **Guari**) to become full embodied sims on
`krator/sim/town/` (`xanadu/xa_placed_city_sim.gd`) and `registry.json` with lively comparative-advantage trade, moved the Sultan's Heir's
domain from Phēr to Gihon, merged `sweet-hypatia` (`bedf9c3dee`), `30e76a0ba0` (`9529b39e54`), and `c8e3c1cc55` (`eb2fdd09fd`), and tuned
the 7-region macro economy and consolidated terrain-routed highway network (`baa58c58d2`):

- **Gihon** (`b155b7ccaf` — `gihon/gh_works.gd`, `xanadu/xa_placed_city_sim.gd`, `xanadu/xa_placed_gihon_sim.gd`, `xanadu/xa_gihon_mount.gd`,
  `tests/sim/adapters/gihon_city.gd`, 2026-12-29/30): Reworked Gihon (rather than Phēr) as the Sultan's Heir's domain & royal Mint seat
  mounted directly on `res://xanadu_open.tscn --drawn` (`sgihon00001`). Runs water-driven `coin`, `goldwork`, `fish`, `salted_fish`, `flour`,
  `bread`, `tools`, `dyed_cloth`, and `brocade` under `POLITY = "xanadu"`, with `ErGoods` drawn containers, `KSeats`, `KPerson`, `KMoney`,
  `KTrade`, harbour barges, and `pack-glyptodont` `KBeast` trains. 10-day `town_audit --town=gihon_city --days=10` (and standalone `--town=gihon`):
  **25 passed, 0 failed, 0 missing**.
- **Qiblai** (`3cc7eee302` — `qiblai/qb_works.gd`, `xanadu/xa_placed_qiblai_sim.gd`, `xanadu/xa_qiblai_mount.gd`, `tests/sim/adapters/qiblai.gd`,
  2026-12-30): Mounted Eight-Spoke Mandala & Yuni West Oilfield `LC-06` (`skm4jjo2vl`, census 18,000) on `res://xanadu_open.tscn --drawn` under
  dual polities (`"qiblai"` Saffron Spoke printing presses, chandleries, goldsmiths, looms & bakeries + `"yuni"` deep-drilling pumpjacks &
  kerosene/petrol refinery). 10-day `town_audit --town=qiblai --days=10`: **25 passed, 0 failed, 0 missing**.
- **Lightwall / Lāitwāl** (`6a09b552c7` — `lightwall/lw_works.gd`, `xanadu/xa_placed_lightwall_sim.gd`, `xanadu/xa_lightwall_mount.gd`,
  `tests/sim/adapters/lightwall.gd`, 2026-12-30): Mounted 4-Band Glazier Cliff-Wall & Sinter-Lake Bench Town (`slaitwal0001`, census 5,000) on
  `res://xanadu_open.tscn --drawn` under `POLITY = "laitwal"` (`opal_mine`, culturally exclusive `moonglass`, crown `glass`, water-driven `lenses`,
  bench farms, and Sinter Lake fishery; **estimate for owner review:** `opal_mine`). 10-day `town_audit --town=lightwall --days=10`:
  **25 passed, 0 failed, 0 missing**.
- **Strongbow** (`967949687f`, w/ `sweet-hypatia` `bedf9c3dee` — `strongbow/sb_works.gd`, `xanadu/xa_placed_strongbow_sim.gd`,
  `xanadu/xa_strongbow_mount.gd`, `tests/sim/adapters/strongbow.gd`, 2026-12-30): Mounted Arcology Foot & T1–T3 Oidong Scarp Salvage Hub
  (`sfgtxw10kr`, census 7,000: 6,660 townsfolk + 40 T3 Rare Devisers + 300 Brotherhood of the Two Horns) on `res://xanadu_open.tscn --drawn`
  with single intact South Breach entry and `salvage`, `iron_scrap`, `tools`, cooperage, joinery, ring farms, and bakeries. 10-day
  `town_audit --town=strongbow --days=10`: **25 passed, 0 failed, 0 missing**.
- **Tuatara & Komodo** (`4bb0ae6686` — `lizardmen/lz_works.gd`, `lizardmen/lz_town_sim.gd`, `xanadu/xa_lizard_towns_mount.gd`,
  `tests/sim/adapters/{tuatara,komodo}.gd`, 2026-12-30): Mounted East Coil Lizardman copper diggings (`szv27b2reu` Tuatara, census 3,000) and
  tin placers & shore weirs (`spnqhezhiw` Komodo, census 3,000) on `res://xanadu_open.tscn --drawn` instead of Gila, strictly under
  `POLITY = "lizardmen"` (`metal: 1` non-ferrous copper/tin/bronze, `solar_salt` evaporite pans, reed mats, tar-poultice, `coil_tally`
  coinless allotment accounts, and `rift-pack-hexapod` `Slot_Tack_LizBronzeCradle` `KBeast` Coil-Gift carriers; **estimate for owner review:**
  `solar_salt`). 10-day `town_audit --town=tuatara --days=10` and `--town=komodo --days=10`: **25 passed, 0 failed, 0 missing** each.
- **Shel-Hīru, Shāh-Isṭabal & Krimsan-Grōbh** (`898f9f1192`, merged from `30e76a0ba0` — `xanadu/xa_lower_lake_works.gd`, `xanadu/xa_lower_lake_sim.gd`,
  `xanadu/xa_lower_lake_mount.gd`, `tests/sim/adapters/{shel_hiru,shah_istabal,krimsan_grobh}.gd`, 2026-12-30): Rebaked 10-settlement
  `godot/data/lower-lake/` pack and mounted Kimr-descended glyptodont-herding `Shel-Hīru` (`shel-hirw`, pop. 700, `XaKimrPueblo`),
  tri-cultural `Shāh-Isṭabal` (`shahi-istabal`, pop. 2,000, Crown + East Bowl Dasri + West Free Dasri royal stud/dairy), and redesigned
  lacquerware center `Krimsan-Grōbh` (`timbar`, pop. 2,200, 16-panel `XaLacquerPark`, `xa_temple_palopo`, `Sekriḍ` `monk_crimson`) on
  `res://xanadu_open.tscn --drawn`. 10-day `town_audit` on `shel_hiru`, `shah_istabal`, and `krimsan_grobh`: **25 passed, 0 failed, 0 missing** each.
- **Thalaba & Dalab Trade Mission Bio-Hub** (`53baaa7516`, merged from `c8e3c1cc55` — `thalaba_dalab/td_works.gd`, `thalaba_dalab/td_sim_layer.gd`,
  `thalaba_dalab/td_open_mount.gd`, `xanadu/xa_placed_thalaba_sim.gd`, `xanadu/xa_thalaba_mount.gd`, `tests/sim/adapters/thalaba.gd`, 2026-12-30):
  Mounted the 8-Zone Dalab Bio-Hub onto Thalaba's East Bench `(412, datum_m + 9, 96)` on `res://xanadu_open.tscn --drawn` (`shvo49k0y2`, census 2,424),
  suppressing legacy `dalab` shells and uniting `"xanadu"` (Salphar *calcaroni* sulfur kilns, 3 Circular Stone Threshing Floors, spring orchards,
  Rare Devisers' `instruments` hall) with `"dalab"` (`biogel` -> `inferior-biogel`, `genecraft`, `poultice` -> `medicine`, `herbs`, `hearthseed`,
  `hearth-wax`, 6 `3.8 m` `mpfb_giant` guards, live `KMods` Flesh-Shaper clinic, and `dalab-lizard` `KBeast` trains). 10-day
  `town_audit --town=thalaba --days=10`: **25 passed, 0 failed, 0 missing**.
- **Darling** (`8db4a3fb90` — `kits/abyss-salvage/src/65y-yuni-scrap.js`, `kyrene_fall/kf_darling.gd`, `kyrene_fall/kf_darling_works.gd`,
  `kyrene_fall/kf_darling_sim.gd`, `se_basins/sb_kyrene_host.gd`, `tests/sim/adapters/darling.gd`, 2026-12-30): Sculpted multi-storey circular
  scrap Ranger HQ (`ysc_rangers_hall`), added 3D `grain` & `sweet-potato` crop beds and salvaged Ancient atmospheric condensers/flumes across
  End-Cap Hulk steps 4..10 growing `60.4%` (`~2/3`) of Darling's food locally, and mounted the `POLITY = "yuni"` `KTown*` sim (`yuni_scrip`
  `KMoney`, `bactrian-camel` `Slot_Tack_YuniGuild` `KBeast` caravans) on `res://se_basins_open.tscn`. 10-day `town_audit --town=darling --days=10`:
  **25 passed, 0 failed, 0 missing** (620 embodied / 2,000 census, 7.8% walk share, 13,215.6 kg produced, 5,896.4 kg / 9,770.3 kg = 60.4% local food).
- **Guari** (`b26307ca25` — `guari/gu_works.gd`, `guari/gu_sim.gd`, `guari.gd`, `ehighlands_open.gd`, `tests/sim/adapters/guari.gd`, 2026-12-30):
  Mounted Tiguantin's highland capital (`guari`, census 8,516 at +3,503.4 m) on `res://ehighlands.tscn` and standalone `res://guari.tscn` under
  `POLITY = "guari"` (puna `snowpotato` & `grain` terraces, backstrap looms & yungas dyeing, royal silver parting & `silverwork`, blowpipe
  copper/bronze foundries, stone `qollqa` depots, `tiguantin`/`izani` `KPerson` kinship names, `khipu_tribute` `KMoney`, and `llama`
  `Slot_Tack_GuariPack` / `Slot_Tack_DoubleDarkOffering` `KBeast` trains). 10-day `town_audit --town=guari --days=10`: **25 passed, 0 failed,
  0 missing** (840 embodied / 8,516 census, 7.9% walk share, 21,211.4 kg produced, 80 caravan trades, 642 porter trips).
- **Registry Fifth Check & 7-Region Macro Trade/Highways** (`baa58c58d2`, 2026-12-30): `ktown_registry_test.gd` now verifies **36** migrated town
  scripts (`91 passed, 0 failed`, 0 inline rate violations), and `core/region/data/macro-east-join.js` + `openworld/macro-highways.json` +
  `godot/data/sim/macro_east_trade_and_highways.json` balance 528 settlements (~677k people across 7 equalized urban+rural regions) over 120 days
  (`36/36` `test-macro-east-tune-and-highways.js`) with consolidated terrain-routed highways and Rift/Catch Ex-Ancient vs. underground Line rules.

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

**Decided, 2026-12-17: the same act takes the same time everywhere (the owner).**
5. **Everyday acts are universal.** Eating is eating: drinking, eating, buying, socializing, resting and sleeping take
   the same time in every settlement. One table (`KGamePace`, beside the speeds) holds them; a town does not override
   them. The towns' differing values today (drink 4 to 10 min, buy 10 to 16) are drift to remove, not local colour.
6. **Work is by recipe, not by town.** A shift's length may vary a little by trade, but harvesting the same crop or
   making the same item takes the same time and the same raw resources anywhere, given equal skill and equal job
   furniture and tools. The recipe (time, inputs, outputs) is one shared record per crop or item; a town only says
   which recipes its works run.
7. **What may change the speed** is a modifier on the recipe, never a town's own number:
   - the worker's skill;
   - the quality of the job furniture and tools (the workshop's station, the tool in hand);
   - the polity's tech level, which unlocks production capabilities and bonuses: the Iron Republic fastest and most
     efficient at guns, Iziz less so, the Korona tribes unable to make their own; Iziz with far more and better mech
     options than any other polity;
   - cyber and biomods on the worker's body (the Hykkoussoi's gills for pearl diving).
   These modifiers are a shared module's (the work module's rate, `KTownWork.rate`), read from the worker, the
   station and the polity, so a town's sim carries no hand-tuned production numbers.

**Decided, 2026-12-17: the tech system (the owner).** A recipe is gated (can it be made here at all) and modified (how
fast and how efficiently), and both read shared records, never a town's own numbers.
8. **Regional products are gated by region.** The recipe for a regional product (champagne, scotch, mezcal and the
   other regional alcohols; lacquerware, qiviut, ranjrum and the like), and where it needs one its workshop and
   equipment (the stills), exist only in the region the product is originally exported from. Other countries do not
   have the recipe, and may lack the equipment too.
9. **Polity knacks** (a speed and efficiency bonus on a class of recipes): Voth for silver jewellery; Xanadu for gold
   jewellery; Torus for agriculture and food products, its whole chains efficient; the Iron Republic for guns (Iziz
   less, the Korona tribes unable to make them); Iziz for mechs, far ahead of every other polity.
10. **Electronics and high tech, by polity, best first:** the Yusar; the Seers; more distantly the Eternians, Yuni and
    the Geomancers, and the Order; then Iziz and the Republic; then the other civilized nations. Most Bronze Age and
    tribal polities have minimal electronic, high-tech or industrial capability, if any.
11. **Powered industry beats hand-crafting.** Powered industrial furniture and tools (the Iron Republic's watermills,
    Yuni's petrol-powered industry) can be significantly more productive than traditional hand-crafting. A station
    records its power (hand, beast, water, wind, petrol, electric), and the rate reads it.
12. **Light.** Indoors at any hour, and outside at night, a space without light suffers a production time penalty: a
    room needs at least one window to be lit by day and a light source to be lit at night. A worker with a night
    vision mod takes no penalty.
13. **Body mods** modify a worker's rate on the acts they serve (decision 7: the Hykkoussoi's gills for pearl diving;
    night vision for decision 12).
14. **How a polity's edge is represented (refines 9 and 10).** Not a bare polity multiplier: an edge is either a
    higher skill level among its workers or a higher tech level, and the player's polity uses the same system.
    - **Skill:** Voth's silver and Xanadu's gold jewellery come from more highly skilled workers (a higher share of
      masters in that trade), not from a polity bonus on the recipe.
    - **Tech tiers:** better workshops are gated behind tech levels (Electronics I, II, III and so on). A polity's
      electronics ranking (decision 10) is the tier it has reached; a station's tier caps what it can make and how fast.
    - **Cultural tech:** a culture particularly good at something may hold a cultural tech that unlocks a unique
      workshop (the Iron Republic's gun works, Iziz's mech works). Regional products (decision 8) are cultural techs of
      their exporting region, with their workshops.
    These records (recipes with their region and equipment, polity tech levels and knacks, station power, the light of
    a room, the worker's mods) are one shared registry; it is planned as its own step after 7a, and the 7b towns read it.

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
