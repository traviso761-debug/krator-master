# Skywatch sim audit: the report

2026-12-10. The plan and its thresholds are in `AUDIT-PLAN.md`. The tracer is `godot/tests/skywatch_sim_audit_test.gd`.

## How it ran

- Two simulated days at the fixed seed (days 45 and 46, after 120 untraced minutes from 22:00 on day 44).
- One `step_minutes(1.0)` per tick, headless, on Godot 4.7.2. The tracer only reads, so sim behaviour is unchanged.
- 2,880 ticks, 700-odd citizens, the carts and caravans, and every good in every holder.
- The final run is `audit5`, with both fixes below in place. Its logs (`citizens.csv`, `vehicles.csv`, `items.csv`, `transfers.csv`, `events.csv`, `summary.json`) are written to `--out`; they are not committed.

To run it:

```
godot --headless --path godot --script res://tests/skywatch_sim_audit_test.gd -- --days 2 --out <dir> [--warn-only]
```

- The planted negatives all fire: a 200 m citizen jump, a salt teleport, a lost unit, a conjured unit and a 5-unit overflow. So a pass means something.
- `--warn-only` keeps the exit code 0 while the open findings below stand.

## Verdict per rule

| Rule | What | Result | Worst cases |
|---|---|---|---|
| C1 | No teleport over 103 m in a minute | **pass** | |
| C2 hop | A standing citizen moves under 4 m in a tick (same task) | **36,757** | 35,607 SOCIALIZE and 1,138 RELAX: conversation dyads re-pair and each partner snaps to a new slot, all under 10 m (finding 8) |
| C2 in place | A citizen not walking and with no path stays put | **29** (was 13,349) | fixed by fix 2; the rest are seat and slot re-picks |
| C2 cart | A parked cart moves under 6 m | **39** | `_resolve_vehicle_headway` re-places parked carts, up to about 60 m (finding 9) |
| C3 route | Every walk has a route | **pass** | |
| C3 detour | Route within 3× the straight line (warning) | 1,347 warnings | scholars residence ↔ mesa optics cellar: 191 m of route for 20 m straight (finding 12) |
| C4 commute | Home to work 800 m at most | **pass** | median 51 m, p90 181 m, max 307 m |
| C5 errand | Shopping and eating out 600 m at most | **pass** | |
| C6 stuck | No stall, overdue task, 12 h task or 30 min walk | **pass** | |
| C7 work | At least 4 h at work on a working day | **pass** | Ambro, the high priest, failed before heroes counted WORK anywhere |
| C8 sleep | At least 5 h asleep at home, in a bed | **181** short sleep, **182** off bed | far more sleepers than drawn beds (finding 3); 50 homes have no beds and hide their sleepers, and are counted as in bed |
| C9 meals | At least 2 meals and 1 drink a day | **pass** | |
| C9 need | Eating and drinking needs never reach 95 | **3** | `cit_363` Pema Pāsu, a night-watch sentinel: thirst 100 (finding 10); Phil and Ambro at 96 |
| C10 social | At least 80% socialise outside home | **pass** | |
| C11 shopper | A household under 1.8 days of food sends a shopper within 24 h | **pass** | |
| C11 bag home | Shopping reaches the larder within 90 min | **23** | `cit_126` 1,394 min, `cit_710` 1,378 min, `cit_556` 1,346 min (finding 5) |
| C12 at work | The right tool in hand at work | **22 trades with empty hands** | finding 6 |
| C12 off work | No tool away from work | **pass** | heroes exempt (Ambro's astrolabe) |
| C13 | Porters carry loads; carts don't stand laden | **pass** | |
| I1 lost | Every good's town total matches the ledger | **pass** | residual 0.00000 on every good |
| I2 hand-over | Goods move only within reach | **407 routes, 1,625 units teleported** | table below |
| I3 remote use | Goods are used where someone uses them | **32 entries, 205 units** | messes and eating out drawing rice, frostoat, flatbread and apricot from the customs warehouse and the granary; flatbread at the pilgrim inn |
| I4 storage | No container overflow, no unbounded place | **pass** | |
| I5 vehicles | Loads within capacity | **pass** | |
| I6 lift | Loads within lift capacity | **pass** | |
| I6 hoard | A bag carried at most 3 h | **16** | `cit_373` spiced chai from d45 18:45, `cit_357` ivan-chai from 18:51, `cit_547` spiced chai from 18:53: bought drinks that are never drunk |
| I7 conjured | Nothing appears from nothing | **pass** | |

Transfer totals over the two days, in units:

| Kind | Units |
|---|---|
| hand | 4,309 |
| used (consumed where used) | 2,357 |
| teleport | 1,625 |
| made | 1,152 |
| used-remote | 205 |

## Teleports by mechanism

| Mechanism | Routes | Units | Max distance | Where |
|---|---|---|---|---|
| Store to citizen: shopping filled from far stores | 512 | 831 | 356 m | `_draw_good_from_place_or_warehouses` |
| Store to place: the hourly restock | 252 | 334 | 396 m | `_restock_workshops_and_stalls_conservatively` (for example windmill rice to stall 16, 92 m) |
| Caravan to a store that isn't its depot | 53 | 327 | 203 m | the serai's almanacs to the royal subsidy caravan (135 m); Izani imports landing in the customs warehouse (78 m) |
| Cart beyond its bays | 45 | 117 | 251 m | `_route_cart` and `_dispatch_idle_cart` load and unload against the place's stock, not the cart |
| Porter drop elsewhere | 4 | 10 | 67 m | the porter's bag lands in the vault while the porter stands at the depository |
| Citizen to citizen | 4 | 5 | 183 m | |

## A day in the life

These come from the run logs; `summary.json` holds every event.

**Pema Pāsu (`cit_363`), night-watch sentinel, home `sw_haveli_se`, post `sw_wall_gate_east`.**
- d45: eats at home, then works four 80-minute blocks at the east gate.
- Goes to contemplate at the forecourt plaza, a 307 m walk (212 m straight). Socialises and relaxes, buys at the almanac print shop, contemplates again, then walks home 326 m to sleep.
- Wakes, drinks at home, eats at stall 23, contemplates at the plaza, buys at the cliff vault and walks 312 m back to the gate.
- d46: four more work blocks. One drink at the gate mid-shift, then home to eat and back to the plaza.
- Thirst reaches 100 during the long shift. Water is at hand at the gate but is only drunk once a block ends.

**Citizen 240, apothecary household: food from shop to larder to plate.**
- d45 07:23: sent to BUY at the chai tavern, 185 m away.
- The bag fills there with 2 rice and 2 frostoat from the caravanserai (52 m away) and 1 snow potato from the granary (70 m away). These are teleports: the tavern lacked them, and `_draw_good_from_place_or_warehouses` reached the stores.
- 07:32: carried home by hand into `sw_apothecary:pantry`.
- 18:12–18:20: three household meals, 0.5 rice and 0.5 frostoat each, eaten from the pantry.
- d46 07:25: 2 flatbread bought by hand at the south wayfarer inn and carried home.

**Porter `cit_084`, mesa: a porter's loads from cart dock to works.**
- 06:49–07:34: two runs of 5.06 bronze ingots, cliff vault → optics cellar, picked up and put down by hand.
- 08:18: charcoal from the vault to the almanac depository.
- 10:13: 2.75 charcoal off cart k:14 at 15 m, the cart bay reach.
- 12:15: the next load is gathered from a fellow porter (`c:90`, 4.5 m), cart k:7 (15 m), and 0.02 from the vault 13 m away (a teleport).
- 12:31: that load is put into the **cliff vault**, 67 m from where the porter stands (a teleport, finding 11).
- Afternoon: rice and salt from the vault to the provisions cellar, by hand.

**A tool: `fine_tools`.**
- Made every hour at the weapons shop (about 1.3) and the wheelwright (1.23), into the shop's stock.
- When bought, the units are booked as consumed at the shop and vanish. The buyer carries nothing and owns nothing new.
- Cloth works the same way.
- A citizen's owned tool (the `tool_name` that wears out and is replaced) is a separate record from the prop in their hand (finding 6).

Traces for Phil, Ambro, lens-smith `cit_224`, weaver `cit_252`, baker `cit_260`, stallholder `cit_287`, guard `cit_335` and farmer `cit_454` are printed at the end of the run log.

## Fixes made here (local to `sw_sim_layer.gd`)

1. **`e891eb16e`, "a sleeper keeps the bed it lay down in."**
   - Before: `_evaluate_all_poses` re-picked bed slots each frame, so sleepers swapped beds during the night (9 visible swaps in the 2-day run).
   - Now: a claimed slot is kept while the citizen still SLEEPs at that place, and dropped when they wake. Swaps: 0.
2. **`51a3ffdf0`, "another task in the same place walks there, or stays put."**
   - Before: a new task at the same place snapped the citizen to the new spot, up to tens of metres in one frame (C2 in place: 13,349).
   - Now: the same act keeps the spot, and a different act walks to it. C2 in place: 29.
   - Caution: the walk is a straight line inside the place, so it may cross an interior wall (question 14).

The other Skywatch tests are no worse. The failure set is identical before and after the fixes:

| Test | Before | After |
|---|---|---|
| `skywatch_test` | 5 failures (figures and HUD, headless) | same 5, diffed |
| `items` | 1 (crate hands) | same |
| `news` | 1 | same |
| `unrest` | 1 ("eases back") | same |
| `storage`, `law`, `trade`, `player_talk` | pass | pass |

## Fix list, ranked

1. **Shopping and meals reach into far stores** (I2: 512 routes, 831 units; I3: 205 units).
   - `_draw_good_from_place_or_warehouses` fills a bag, and `_consume_meal_at` fills a plate, from any warehouse.
   - Fix: draw only from the place's own stock, and let a shortfall be a shortfall (the ledger's "short"), or send the shopper on to the store.
   - *Owner question:* should a stall with nothing on it send the buyer on, or sell nothing?
2. **The hourly restock moves goods with no carrier** (252 routes, 334 units, up to 396 m).
   - Fix: hand the restock to porters or carts as jobs. The machinery exists: porter cargo, carts and bays.
   - *Owner question:* is the conservative restock meant to stay as an abstraction?
3. **Beds: residents far outnumber drawn beds** (C8: 182 off bed).
   - About 41k sleeper-minutes in a bed against 102k off one. Scholars residence: 31,346 off against 8,964 in. Visitor residence: 20,732 against 8,907.
   - 50 homes have no beds at all; their sleepers are hidden.
   - This breaks `godot/CLAUDE.md` invariant 7, "`0` off-bed sleepers". The existing Skywatch checks pass only because they count the sleepers that are drawn.
   - Fix: draw beds to the head count, or cap residents to beds (the housing data). A design question for the owner.
4. **Caravans load and land across stores that aren't their depot** (53 routes, 327 units).
   - Fix: land at the depot, then move the goods by porters or carts.
5. **Full larders leave shopping carried for a day** (C11: 23; I6: 16).
   - A bag that doesn't fit the larder stays carried. Bought drinks are never drunk.
   - Fix: buy only what fits; drink a bought drink at once or drop it at home.
6. **Tools.**
   - 22 trades work empty-handed: Truce Chronicler, Birch-Tar Kilner, Block-Printer, Wheelwright, Bladesmith, Astrolabe Maker, Tapster, Vigil Star-Priest and others. Fix: add them to `_hold_spec_for_citizen` and `_tool_for_role`.
   - The owned tool and the held prop disagree: astronomers own a brass astrolabe but hold a spyglass; clerks own a reed stylus but hold a quill; bakers own a copper ladle but hold a peel; guards own a halberd spear but hold the Xanadu spear and shield.
   - Bought `fine_tools` and cloth vanish at the shop instead of becoming owned items.
   - *Owner question:* should tools become real items (CARGO.md's rule), held from a citizen's own stock?
7. **Carts load and unload beyond their bays** (45 routes, 117 units, up to 251 m). Fix: move goods between cart and stock only at the bay.
8. **Conversation dyads re-pair every few minutes** (C2 hop: 36,757 under 10 m). Partners snap to new slots. Fix: keep a dyad's slots until it ends, or walk to the new one.
9. **Parked carts are moved by `_resolve_vehicle_headway`** (39, up to about 60 m). Fix: resolve a parked cart's headway once, when it parks.
10. **Night sentinels go thirsty** (`cit_363`, thirst 100). Work blocks chain without a drink break. Fix: let a need over 80 interrupt WORK where water is at hand.
11. **Porter drops land in the wrong store** (4 routes, up to 67 m). A drop goes to the source place's stock, not where the porter stands. Fix: drop at the destination of the walk.
12. **Detour, scholars residence ↔ mesa optics cellar** (191 m of route for 20 m straight). Check the nav link between the two levels. A warning only.
13. **Phil and Ambro reach need 96.** The heroes' schedules leave little room for meals. Low priority.
14. **`walk_here` (fix 2) walks straight inside a place.** If the place has interior walls, give it the place's nav path.

## The owner's rulings (2026-12-10)

1. **Carry.** The restock and shopping from far stores are carried by porters or carts, never moved from store to store abstractly.
2. **Add beds**, and homes if needed, so every resident sleeps in a drawn bed.
3. **Tools are real items.** A tool is stored at home or in the workshop when not in use.
4. **Caravans.**
   - The royal supply caravan comes **once a week**. It carries the supplies that the prior week's caravan took back as a request.
   - A few **independent caravans** may also arrive from day to day, trade, and leave.

## Piece 1, carriers (done)

What changed, in `sw_sim_layer.gd` alone:

- **No more store-to-store restock.** Each hour `_plan_hauls()` writes down what each place wants and where it comes from:
  - a works' recipe inputs
  - a shop's goods
  - a mess kitchen's food for its residents' next two days
  - a caravan's export staging at its depot
  - goods landed at a depot that is not a store, sent on to their store

  Carts take these wants as jobs and stop loading at what was wanted. Porters carry a mesa hall's wants up from the dock, and carts first bring those goods to the dock.
- **Shopping goes by weight.** A household buys a few days' food by kilogram, at the nearest stall that has food, and carries it home in the bag. A meal is 0.5 kg of food, not half a unit.
- **Stores reach only next door.** A place draws from a store whose door is within 10 m, and no further.
- **Caravans unload and load only at their depot.**
  - The royal caravan comes every seven days, bringing what last week's caravan took back as a request.
  - Independent caravans come on about 45% of days.
- **Overflow stays on its carrier.**
  - A cart whose destination is full drives its load to the roomiest store.
  - A porter whose hall is full carries the load back down to the dock.
- **Smaller fixes on the way:**
  - The two mesa residence halls got larders.
  - Larders start with 2.5 days' food and mess kitchens with two days'.
  - Porters take loads in turn.
  - Carts no longer take the dock's mesa supply away.
  - A walk shorter than a tick ends at its spot before the task's hand-over.
- **Tracer changes** (in `skywatch_sim_audit_test.gd`):
  - It knows a cart's bays and a holder's position a tick back.
  - It matches hand-overs through a store and crossed hand-overs.
  - It counts caravan people as buyers and the High Priest's contemplation as his work.

**Audit after the piece:** I2 teleport 0 (was 64 units), I4 0, C13 porter idle 0. I2 is now locked.

**A bug found on the way:** the royal caravan lands its week in parts, and every part booked the whole week's subsidy. One visit paid 26,880 Talents instead of 1,680. Each part now books its share. The money test checks that every wage is paid for five days and that the subsidy is a week at a time.

**Left over:**
- I3 used remote, 4 units: the 36 pilgrims are a number, not people. They eat flatbread at the pilgrim inn and buy almanacs at the caravanserai without anyone drawn there. Giving them bodies is its own piece.
- C2 in-place: 35 (porters set on another spot of the optics cellar).
- C9 need: the night sentinels and sight-keepers are thirsty (piece 4).

## Piece 2, beds (done)

Before this piece, 182 sleeper-hours in two days were spent hidden for want of a bed. The worst homes:

| Home | Peak sleepers | Drawn beds |
|---|---|---|
| Scholars residence | 37 | 5 |
| Visitor residence | 25 | 5 |
| Porter lodge | 21 | 4 |
| East scribe terrace | 22 | 0 |
| Ateliers | 15 | 4 |
| Historian atelier | 15 | 0 |
| Caravanserai | 26 | none known to the sim |
| Chai tavern | 10 | 2 |

What changed:

- **Sleeping lofts** in the six mesa halls (`sw_citadel_builder._build_sleeping_loft`, laid out by the new `sw_beds.gd`). Each hall is 7 to 9 m tall, so each got:
  - a timber deck over its back half, on a front beam, ledgers and columns, left open round the hearth's chimney breast
  - a rail with posts, mid rail and hand rail, all colliders, open where the stair lands
  - a stair of open treads on stringers with a handrail, walked by a smooth ramp collider:
    - in the residences it rises through a well by the right wall
    - in the lodges and ateliers it runs along the right wall
  - rows of two-tier charpoy bunks (`sw_interiors.build_charpoy_bunk`): teak posts, woven decks, a gadda, a quilt and a bolster, a guard rail on a stanchion, and a ladder on a stile

  The bedding is the material library's `cloth.quilted` and `cloth.cotton.coarse`, the first library sets Skywatch takes (`sw_materials._make_lib_pbr`). Chandeliers, an almirah and a shelf moved clear of the stairs.

  Beds per hall:

  | Hall | Bunks | Loft beds | With the hall's own beds | Residents |
  |---|---|---|---|---|
  | Each residence | 22 | 44 | 49 | 47 |
  | Each lodge | 10 | 20 | 26 | |
  | Each atelier | 10 | 20 | 24 | |

- **The kit pieces' own beds.** The jimjam caravanserai and tavern already draw beds that the sim did not know about:
  - the caravanserai has one in each of its cells, 19 on the ground floor and 21 upstairs
  - the tavern has three on its gallery

  They were found by rays on a 0.1 m grid (`tests/skywatch_serai_floor_probe.gd`, which prints each piece's floors and beds) and are listed in each piece's own frame (`sw_beds.KIT_BEDS`).
  - The tavern's `beds` now matches what it draws, 5 (two divans and three gallery beds).
  - The caravanserai's `beds` is 34, of its 40.
- **The sim takes every drawn bed.** `_add_place` adds `SkywatchBeds.bed_spots(id)` to a place's `bed_spots`. A bunk's spot sits 0.15 m toward its bolster, because the sleep pose stands on the hips.

**Audit after the piece:**
- C8 off bed: 0 (was 182 sleeper-hours). It is now locked.
- C8 sleep: 1, Ambro alone. On a vigil night he keeps the sky from 22.2 h and sleeps only from 3.6 h to 8.0 h, by design. It stays unlocked.

**GPU shots** (rtx lane), checked at noon and at 23.5 h: each loft, a bunk close up, a caravanserai cell and the tavern's gallery bed. Every sleeper lies on a bed, head on the pillow.

Two things the shots needed in a fresh worktree:
- the LFS textures outside `godot/` that Skywatch reads (`settlements/longsong/tex`, `settlements/jimjam/tex`, the props' `kits/*/tex`)
- the git-ignored character pieces (`godot/data/characters/pieces`)

Without them, surfaces draw flat and nobody is drawn at all.

**Left over:**
- ~~The caravanserai is still the fallback home when no bed slot is free, and the fallback is not capped.~~ Capped (2026-12-11). A job with no free bed anywhere stays open, and dependants stop at the last free bed; before, they wrapped round onto taken beds. Today every citizen has a bed: 0 jobs open, 0 dependants unsettled. The new audit rule "C8 housed past beds" is locked.
- `rent_beds` guests are a number, not people, like the pilgrims (I3).

## Piece 3, tools (done)

Before this piece:
- 22 trades worked empty-handed.
- What a citizen owned and wore out (`tool_name`) was a different table from what it held: astronomers owned an astrolabe but held a spyglass.
- A bought tool or bolt of cloth vanished at the shop.

What changed, in `sw_sim_layer.gd`:

- **One work kit per trade** (`_work_kit`, the owner's "tools are real items"). The tools a citizen owns are the tools in its hands at work.
  - Its main tool is the one that wears out and is replaced.
  - Every one of the 22 trades now has a kit, from the props the item table already draws: the Kilner's ladle and bucket, the Assayer's balance, the Engraver's iron stylus and palm-leaf bundle, the Block-Printer's dye tray, the Clock-Keeper's escapement, and so on.
  - The Brewer's chai glass became a ladle, because everyone holds a chai glass at a meal.
- **Each tool is a record** (`tools`: `{id, kind, owner, side, at, carrier}`), kept at its owner's work place, or at home for someone with no work place.
  - It is in the owner's hand only while the owner works there; otherwise it rests there (`get_tools_at(pid)` lists a workshop's rack).
  - `_sync_tools` runs every step.
- **Bought things go home or to work.**
  - A new tool is carried from the shop to the work place and replaces the worn one there. It stays with its owner overnight if bought late.
  - Cloth is carried home and made up into clothes there; only then is the clothing new.
- **Sleepers' hands are empty.** What they carry is set down by the bed.

**Audit after the piece.** Five C12 rules pass, all locked:
- C12 tool off work
- C12 tool astray, checked hourly over every tool record
- C12 empty-handed, now a rule: every trade with a kit has it in hand at work
- C12 tool not held: the owned tool is the one in hand
- C12 item undrawn

Minutes at an eyepiece are exempt, because empty hands there are the rule. So is the hand prop of a good being carried.

**GPU shots** (rtx lane, 10:30; the shot batch's new `focus_role` job puts the camera on a trade at work):
- the Kilner with ladle and bucket
- the Assayer with the balance
- the Wheelwright with hammer and tongs
- the Guards with spear and shield
- the Engraver with stylus and bundle

The Block-Printer's tray didn't show from either angle tried, so it is unconfirmed by eye.

**Left over:** the tools resting on a rack are records, not drawn yet.

## Piece 4: the smaller findings

| Rule | Before | After |
|---|---|---|
| C2 hop (standing citizens jump) | 38,688 | 6 |
| C2 in-place | 31 | 22 |
| C9 need (thirst or hunger 95+) | 6 | 0, locked |
| C11 bag slow home, I6 bag hoarded | 23, 16 at the audit | 0, locked (fixed by the carrier and bed pieces) |
| C2 cart hop | 44 | 45 (see below) |

- **Conversations (finding 8).** A pair that has met keeps its partner and its two spots for as long as both stay at the place. Before, the pairing was rebuilt every tick from whoever was present, so partners swapped and snapped up to 16 m.
  - A new pair forms only between people standing within 2.8 m of each other. The second person steps up to face the first, along the line between them, so neither joining nor leaving is a jump.
- **Thirst (finding 10).** Two gaps:
  - A worker whose nearest drinking place is shut (a night watch) drinks from the water kept at the post (`metrics.drinks_at_post`).
  - A sleeper gets up for a cup of water at home between sleeps. A day-sleeper's 7.5 hours otherwise took thirst to 100 (`metrics.drinks_between_sleeps`). Heroes too: Phil and Ambro reached 96.
- **Parked carts (finding 9).** A parked cart stands in its bay's own slot. The headway pass takes it first and never moves it, so the caravans and carts that come and go give way to it.
  - The cart hops did not fall, because most of them were never the resolver's. A cart's errand starts its way, and loads it, at a bay where it is not standing, so it jumps there.
  - Starting the way where the cart stands turned the jump into a load from 31 m away, which fails I2. So the cart is still put at its new bay, counted in `metrics.carts_rebayed`.
  - The fix belongs with finding 7 (carts load and unload beyond their bays): drive the cart to the bay before it loads.

## Money, shopkeepers and the trade screen (the owner, 2026-12-11)

The owner asked for money, shopkeepers, paying to buy, and a trade screen for the player. The owner's ruling: Jimjam's coin is the rupee, 12 to the Izani Talent. It is now in LORE.md, under "Coinage is settled" and §6.14.

**Shared** (`godot/krator/items/`, no Skywatch names):

- **`kmoney.gd`**, a port of `SIM.money`'s M0 (`core/simulation/77-sim-6-money.js`) with its names: `account`, `pay`, `exchange`, `mint`, `burn`, `report`, `snap`, and a `check` that the books close.
  - A currency is `{id, name, talent, unit}`.
  - An account is `{id, owner, kind, currency, settlement, owned_by, name, balance}`, with whole hundredths in `balance`.
  - Each currency's money changers get an account, and an exchange pays through them less a 3% spread.
- **`ktrade.gd`** holds the rules of buying and selling at a shop record: `{till, currency, stock, prices, buys, room, items}`.
  - A buyer in another currency pays through the changers.
  - The shop refuses a buyer short of money, a load past twice what the buyer carries freely, more than the stock holds, and goods its stores have no room for or its till can't pay for.
  - The shop's ledger closes.
- **`trade_window.gd`** is the screen:
  - the shop's wares with prices in rupees and their Talents
  - what the shop will buy from the bag
  - how many, Buy and Sell, the purse and the till
- **`kmods.gd`** can now take its fee from an account: `{money, account, to}`, the fee in Talents. `{units}` purses still work.
- **Tests:**
  - `tests/trade_test.gd` (28 checks) covers payments, the spread, the books, and buying and selling both ways with every refusal.
  - `mods_test` gained two checks.

**Skywatch** (`sw_sim_layer.gd`):

- **Accounts:**
  - in Talents: the Raja's treasury, the bazaar's merchant houses (who deal with the caravans), and the player (40 T on arrival)
  - in rupees: the Crown's purse for wages, a till for every shop owned by its keeper (the first citizen who works there), and every citizen's purse
- **Where money goes:**
  - A citizen's purchase pays the till of the place that sold it, or the Crown's purse at a hall's own kitchen.
  - Each day a till's takings over its float are split: a quarter goes to the Crown as excise and 15% to the keeper's household. The rest pays the bazaar's merchant houses for the goods, changed into their Talents. That returns rupees to the changers, who change them out again for the Crown's wages. Without this step the changers ran out of rupees on the third day, and wages and the dole stopped.
  - A quarter of the merchant houses' Talents (to 120 a day) goes to the treasury as excise.
  - The Crown pays wages in rupees, changing the treasury's Talents at the changers when its purse runs short. The Priory's dole is paid the same way.
  - Caravan revenue, the subsidy, customs and pilgrims' spending are booked as money in and out, as before, now as mints and burns on the accounts.
- **Money in the world:** the coffers draw the coin the accounts hold, and the citizen panel shows a purse in rupees.
- **The player trades:**
  - A shopkeeper at work offers **Trade** in the talk window. It opens the trade screen on that shop's own stock, at prices from each good's `price_t`, scaled by the town's `price_factor`, in rupees. The shop buys back at 60%.
  - What the player buys leaves the town's goods ledger as exported; what the player sells comes in as imported.
- **Tests:**
  - `tests/skywatch_money_test.gd` covers the tills, keepers and purses, a day of wages, takings and excise with both books closing, and the player's Trade through a keeper.
  - The trade and unrest tests now read the accounts.

**Left over:**
- Coins have no weight in a purse yet. The realistic-logistics rule would make them items.
- Jimjam's own browser sim calls its currency "Raja Solar Talent" (`settlements/jimjam/targets/city/78-jj-sim.js`). The label is one line, but changing it means rebuilding and re-verifying Jimjam's page, so it is a follow-up.
- Wages (0.35 T a day) and prices are Skywatch's old numbers, not re-tuned to M1's labour cost.

## The carts' errands (2026-12-27)

Up to 19 carts stood at the mesa's dock at once, and the row of its bays had no end: the eighth cart stood in the river, the twelfth on its other bank, and the porters walked out over the water to unload them. Two sessions cured it, one by the yards and one by the errands; this is both together.

**Why so many.** Every idle cart looked at the same stock and set out for the same load, so two in three came for nothing. And the almanacs went to and fro between the dock and the caravanserai all day, because each was a store the other was filled from.

**What changed**, in `sw_sim_layer.gd`:

- **A cart is sent only for what is there for it.** What it is on its way to fetch is spoken for (`claim_q`, `_haul_avail`), and so is the room where it brings it (`_cart_room_for`), the shelves that other goods on their way will take included.
- **What is gathered stays.** Goods held at a depot for a caravan in town, or at the dock for the mesa's halls and for the caravan that comes there, are not carted away again.
- **A yard that is closed in holds only so many** (`_yard_open`): four at the mesa's dock, the windmill and the cedar camp, three at the print shop, the highway inn and the yaks' corral (`YARD_HOLDS`). No cart sets out for one that is full, from either end. Elsewhere the bays go in a row by the road (`_cart_bay`), past whatever stands in it, and a cart that would drive into another waits for it.
- **A load with no room** goes to a store that has room, or back to where it was loaded.
- **The two water gates** are manned from the town's bank. Their nodes lay on the river's bed, so the guards stood on the water, and their way there went through the town wall.
- **The royal caravan** no longer lands again the almanacs it has just bought. (Now that they are left at its depot for it, it landed 73.8 of them a second time in two days, and the books counted them as imports.)

What the errands alone did, two days before and after, on the branch they were made on (its dock had five numbered bays):

| Two days | Before | After |
|---|---|---|
| Carts at the dock at once, at most | 19 | 5 |
| Trips to fetch a load, and those that found none | 1567, 1075 | 313, 1 |
| Loads with no room where they were brought | 104 of 706 | 0 of 319 |
| Loads delivered | 672 | 379 |
| Carts on the move, on average | 4.5 | 1.0 |
| Units short | 186.3 (flour 18.2) | 170.3 (flour 2.4) |
| Units made | 880.7 | 854.7 (flatbread 94 to 74, chai 101 to 87, brass optics 19 to 26) |
| Units sold to caravans | 436.3 (almanacs 43.7) | 460.6 (almanacs 69.1) |
| C2 cart hop (this audit) | 28 | 8 |

Meals and what is eaten are the same. The roads are quieter: most of the traffic was carts that drove for nothing. Joined with the yards, in one day and night: 145 carts sent for a load, 1 of them for nothing; no good carted to and fro between two depots (almanacs were, until a cart took only what it was sent for and the dock kept what its own caravan buys on two visits); 15 loads brought to the dock and 14 carried in by the porters.

**Tests:** `tests/skywatch_hauls_test.gd` checks every depot's bays, then steps a day and a night and looks at every cart that stands, what each is sent for and every walk over the river; `tests/skywatch_carts_test.gd` how they drive.

## What goes to the owner

- Nothing in `core/simulation` was touched. Skywatch runs its own loop (`sw_sim_layer.gd`), so every fix above is local to Skywatch.
- The design questions are in items 1, 2, 3 and 6: whether to keep the restock and the reach into stores as abstractions; whether to size beds to residents or residents to beds; and whether tools become real items.
- Running with `claude/sim-master-1203` isn't needed for this audit, because Skywatch takes nothing from the shared sim.
