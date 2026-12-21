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
| Places, spots, seats, beds | `ktown_places.gd` (new) | Esper's slot claim and stand clash | Longsong's spot shares and load; KSeats for every town; one bed per sleeper, the rest away (Longsong) |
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
     | Kautoa, Valapo | no | KMoney | no | no | no | no | no |

     Skywatch and Longsong are not 7b towns, so their gaps (Skywatch's stores and places, Longsong's needs) go to
     a 7b session each as well.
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
   **The registry: its own step after 7a (not built).** One shared registry the 7b towns read, so no sim carries a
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
