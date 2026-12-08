# Longsong: furnishing the bare rooms (plan, 2026-12-07)

The owner, 2026-12-07, looking at the as-built sheets (`asbuilt/`): "a lot of these rooms just seem empty and bare. make a
cohesive plan for furnishing them further". This is that plan. **Built 2026-12-07: section 8 says what is in and what waits.**

## 1. Why the rooms read bare (measured)

The numbers come from the furnisher's records on the drum branch's page (696 furnished rooms, 12,883 pieces; the dump
script is in the as-built session's scratchpad, and `asbuilt/findings.json` keeps each room's piece count).

- **The pieces stop at a cap, whatever the room's size.** A room kind in `57a` (`KINDS`) has its required pieces and an
  optional list with a `max` for each type. The sum of those caps is about 28 pieces. So a 650 m² store, an 875 m² clerks'
  room and the 734 m² Chroniclers' cells all hold exactly 28: one piece per 23-31 m². The 32 m² cells hold 8.5 (one per
  4 m²) and look lived in; the halls do not.
- **The placer furnishes the walls.** `furnishRoom` sets pieces against walls and round tables and keeps every door's
  walk clear, so the middle of a 20-40 m span stays an empty floor. Only the hand layouts (`LAYOUTS`: the Chronicle
  Hall's desks, the stacks, the refectory, the Assembly) fill a middle, and the five `FULL` rooms are the only ones that
  get `decor()`'s hangings and lanterns.
- **The spans have no columns.** The rooms are Potala-sized: 108 rooms of 120 m² or more hold under one piece per 15 m²,
  and 221 rooms are over 150 m². None has a column except the Hall of Pillars (`LAYOUTS.pillars`). A Tibetan room is
  measured in pillars (*ka-ba*, a column every 2.5-3.5 m); without them a 30 m room is a bare hall whatever stands at its
  walls.
- **Some records are bigger than their use.** The Chroniclers' cells are four rooms of 734 m² each, the masters' common
  room is 823 m², the White Palace's service stairs are 377 m² for one flight, and the upper palace's stair hall is
  1065 m². Furniture cannot fix a room that should be eight rooms.

The worst rooms (m² per piece): the stair hall of the upper palace (107), the Archive's cold store (99: 2377 m², 24 pieces),
the Archive's repair bindery (66), the masters' common room (46), the service stairs (31-38), the keepers' armoury (34),
the hostel's family dormitory (32), the Council's clerks (31), the Abbot's bedchamber (31), the monks' reading rooms (29),
the Council (28), the Library's second reading room (27). All 108 are listed by the dump; section 6 orders them.

## 2. The idea: furnish by the bay

One rule ties the plan together: **a big room is a grid of bays, and each bay holds one working station.**

1. **Columns first.** Every rectangular room whose short span is over 9 m gets a column grid, like the Hall of Pillars:
   `LAYOUTS.pillars` already sets `r.columns`, 87 draws them as the room's own columns, and `compute()` hands them to the
   placer as fixtures. Generalise it to a `bays(r, pitch)` helper: pitch 3.2 m in the palaces (the Potala's rhythm), 4 m
   in the ward's houses, and columns set back 2.4 m from the walls so the wall band stays the placer's. 87's `roomShell`
   already draws any room's `r.columns` (an ashlar base, a painted shaft, a bracket capital: the `colpaint` look) into the
   shell buckets; the ward's houses want a plain-timber variant of it, a small addition there.
2. **A station per bay.** Each room kind names its **station**: the few pieces one person or one task uses, set as a
   group (section 3). The new layout puts one station in each interior bay, turned to the room's light or its head, and
   skips the bays in a door's walk (the 3.4 m aisle rule that `racks()` already uses). Stations are layout pieces, so they
   are fixtures to the placer and cost no walk-grid search.
3. **Walls stay the placer's,** with caps that grow with the room: `max × max(1, area / ref)`, where `ref` is the area the
   kind was tuned for (the cells' 32 m², a study's 120 m²). A store's shelves then run the whole wall instead of stopping
   at 16.
4. **Overhead and on the columns.** `decor()` runs for every room over 150 m², not only the five `FULL` ones: lanterns on
   the 8 m grid, and column banners (*ka-dar*: the silk wraps hung on a pillar's capital) on every third column of a hall,
   thangkas between the columns on the long walls in the shrines, halls and the Abbot's rooms.
5. **Runners in the aisles.** A rug strip down each kept walk (the walks are already computed: `walks()`'s door-to-hub
   paths) in halls, shrines and the Abbot's rooms: it marks the way and fills the floor without blocking it.
6. **Things on the tops.** Every table, desk and shelf the plan adds takes the placer's surface items (`SURF`: books, scroll
   bundles, cups, butter lamps, tools of the room's trade). Check that a station's tables get them too (layout pieces are
   fixtures; the surface pass may skip them).

The result is the same everywhere: a grid of columns, a station in each bay, the walls lined, light overhead, a runner down
the walk. A visitor can read a room's use from any doorway, and the density scales with the room's size.

## 3. The stations

Pieces are the catalog's (`kits/catalog/krator-master-furniture-xanadu.js`, the Order's `yuni_order_*`, the generic goods).
A name in *italics* is not in the catalog yet (section 5).

| room kind (`57a` KINDS) | station (one bay) | walls (placer) |
|---|---|---|
| `ls-clerks`, Chroniclers' cells, translators | a desk and its chair, a book lectern (`book_lectern` or `court_rehal`) beside it, a lamp; every fourth bay a `court_card_cabinet` pair back to back | scroll racks, tablet racks, ledger chests |
| `ls-study`, the monks' reading rooms | a `yuni_order_reading_table` with four `common_reader_seat`s; every third bay a *low reading platform* (a raised seat for cross-legged reading, with a *choktse* table) | bookcases, scroll racks, lamps |
| `ls-library` | a reading table and readers' seats; in the long rooms, bookcases back to back across alternate bays (a short stack) | bookcases full height |
| `ls-restoration`, `ls-bindery` | a workstation pair: a bench and a `common_press` or a *repair table*; a `common_specimen_jar` shelf between | relic cases, racks, `common_register_press` |
| `ls-store`, `ls-cold`, the granary's stores | stacked sacks or jars on a pallet (`stack`), shelving units back to back, ladders; aisles at every door | shelves full run |
| `ls-guard`, the keepers' armoury | a weapons rack pair back to back (`arms_bow_rack`, `arms_arrow_bin`), a `training_pell` in a drill bay | beds or racks, chests |
| `ls-servants`, `ls-refectory`-like messes | a `common_cup_table` or low table with cushions either side | shelves, a stove |
| `ls-guests`, `dormitory` | a sleeping bay: a pallet (`court_pallet`), a chest, a `common_turning_screen` between bays | chests, lamps |
| `ls-master` (the masters' common room) | a seating bay: `court_masnad` or floor cushions round a low table; a `court_dulcimer` or game table (`court_nard_table`) in one | shelves, thangkas |
| `ls-council`, `ls-abbot-study`, `ls-maproom` | the centre is the hand layout (the round table, the map table); the bays round it take `court_great_divan`s, `court_ledger_chest`s, an `court_astrolabe` or `court_dome_model` on a stand | cabinets, thangkas, lamps |
| `ls-abbot-bed` | the bed bay (`court_state_bed`) behind a `court_moonglass_screen`, a prayer bay (an altar, a cushion), a sitting bay | chests, thangkas |
| `ls-kitchen`, `ls-tea` | a work island: `works_tea_rolling_table` or a counter, a `common_tea_copper` per two bays along the back | shelves of jars, racks |
| `ls-gallery` | a *thangka stand* or `court_gift_display` per bay, benches facing them | thangkas, banners |
| `ls-founders`, `ls-chapel` | keep the hand layouts; add butter-lamp racks in the bays and a runner from the door to the altar | thangkas, `court_reliquary_wall` |
| `ls-stair` (landings) | at each landing: a niche shrine (a small altar, a lamp), a row of `common_prayer_wheels`, a bench | thangkas, lamps |
| `lv-open`, `lv-closed`, `lv-cistern` (the Vault) | relic shelving in ranks (`common_relic_crate`, `common_lead_case`), a keeper's desk at the head | keep sparse: crates along the walls |
| the ward's houses (`hall`, `stable`, `smithy`, `shop`, `cottage`) | by trade: stalls with mangers and hay (stables), an anvil and a hearth bay (smithy), a counter and goods (shops) | as now, caps scaled |

**Kept empty on purpose:** the Hall of Stillness (one cushion: the record says so), the quiet cells, and the Debate Court's
clapping ground (the dais, benches and planters are its furniture; it is a court). The Room of Slow Water takes its basin
and a ring of cushions round it, no more (it holds nothing today: as-built F1).

## 4. Targets and budget

Density targets, m² of floor per piece (the cells today: 4; the Chronicle Hall: 10):

| group | target |
|---|---|
| work rooms (studies, clerks, workshops, kitchens, library, infirmary) | 7 |
| stores and the Vault's stores | 6 |
| living and receiving rooms (guards, guests, dormitories, masters, the Abbot, council, galleries, halls) | 9 |
| stairs, corridors, the kora, loggias, the roof walk | 12 |
| shrines and the great halls (Founders, Assembly, Chronicle, refectory, stacks) | 14 (their layouts already set them) |

Reaching them raises 172 rooms and adds about 6,700 pieces to today's 12,900 (+52%). Most of the added pieces are stores
(1,400), the clerks' and Chroniclers' rooms (530), the Archive's cold store (440), the stairs (400), the bindery (370) and
the open vault (365). They draw through the indexed catalog batch, so the cost is instances and their lights. Two
guards: lamps stay under the room-light cap (`KF.LAMP_MAX`, `40g`), and the columns merge into 87's shell buckets (three boxes each; 221 rooms at a 3.2 m pitch is several
thousand columns, so watch the shell triangle count, or draw them instanced).

## 5. Pieces the catalog lacks

Add them to `kits/catalog/krator-master-furniture-xanadu.js` (marked NEW in `FURNITURE.md`, as on 2026-10-19), then
rebuild every build that vendors the catalog (`CLAUDE.md`, "Rebuild what a shared change reaches"):

- *choktse*: the low folding Tibetan table, carved and painted, for reading and tea (the stations' commonest piece);
- *low seat platform* (*den*): the long cushioned monks' bench, 0.4 m high, rows of it in the assembly rooms, reading
  rooms and the masters' room;
- *pecha cabinet*: pigeon-hole shelves of loose-leaf books wrapped in cloth (the Library and the clerks);
- *thangka* on a stand and on the wall, and *ka-dar* column banners (check `court_kubla_tapestry` and the hangings first:
  they may do as thangkas);
- *torma offering shelf* and *drum stand* for the shrines and the landings;
- *repair table* with a slanted board (the restorers'), *manger and hay* (the stables).

## 6. Order of work

1. **Records first (40c, after the drum branch lands: it is mid-change there).** Split the rooms that are too big for
   their use: the Chroniclers' cells into cells off a corridor (they are cells), the masters' common room into a common
   room and studies, the service stairs to a stair and a landing room. Each split is a record change; `LS.ROOMS.check`
   and the as-built run say whether it holds.
2. **The machinery (57a, 87).** `bays()`, the station layouts (one function per kind, like `scriptorium`), the cap scaling,
   `decor()` for every big room, the aisle runners, and 87's column for any room with `r.columns`. Check the surface items
   reach layout tables.
3. **The rooms, in order of how often they are seen:** the White Palace's L1-L2 (reading rooms, guests, tea hall, the
   Hall of Welcome), the stairs' landings, the Red Palace's working floors (clerks, Chroniclers, translators, the Archive's
   bindery and cold store), the Abbot's and the Council's rooms, the ward's houses, the Vault.
4. **The new pieces (section 5)** as the stations need them; until then a station uses the nearest existing piece.
5. **Re-bake** (`bake_interiors.py`, on a GPU lane) and rebuild; `verify.py --assert` (the `MUST` lists still hold).

## 7. How it is checked

- `tools/asbuilt` gains a **sparse** finding: a furnished room over its group's target m² per piece (section 4), shown on
  the sheets like an unfurnished room. The first run's 108 sparse rooms are the baseline; the work is done when only the
  rooms kept empty on purpose remain.
- The as-built **piece** check (over a void, outside its room) and **door** check run on the new pieces too: stations must
  not stand in a stair's opening (as-built P1 on four ward stairs) or in a door's walk.
- One look per storey in the inside views (arc lane) for the rooms in step 3.

## 8. What is built (2026-12-07, with the as-built fixes)

The owner: "integrate furnish-plan into this rebuild". In `src/57a-ls-interiors.js` ("the bays") and `src/87-ls-interiors.js`:

- **Columns** (section 2.1): `bays(r)` gives every furnished box room whose short span is over 9 m its grid (3.2 m in the
  palaces, 4 m in the ward, the lines 2.4 m in from the walls); `LSIX.columns(r)` sets `r.columns`, 87 draws them (the
  painted column in the palaces, a plain timber post on a stone pad in the ward's houses) and the placer takes them as
  fixtures. A column gives way to what a hand layout set (the map table, the council's table) and to a stair's opening.
  Not given columns: the rooms whose own layout fills them (the Chronicle Hall, the refectory, the stacks, the lecture
  rooms, the Lamp Hall, the drying rooms), the drill halls, the baths, round rooms, courts and roofs (`NOBAY_K`, `NOBAY_L`).
- **Stations** (2.2, section 3): `STATION` holds one per group of room kinds (clerks, study, library, bench, store, cold,
  guard, mess, sleep, master, receive, gallery, kitchen, shrine, stair, shop) and `STATION_OF` maps the kinds to them and
  says how thick they are set (every bay, every other bay, every other row). A bay in a door's lane, over a stair's
  opening or by a hand-laid piece takes none. Every piece is one the catalog has; where the table names a piece that is
  not there yet the station takes the nearest (`first(...)`).
- **Caps** (2.3): the placer's optional maxima grow with the room (`scaled(r)`: area over the kind's reference area,
  160 m² unless `CAP_REF` says otherwise, at most twice: at five times the first bake held 28,400 pieces, twice the
  budget of section 4).
- **Overhead** (2.4): `decor()` hangs lanterns on the 8 m grid in every furnished room over 150 m²; hangings down the long
  walls stay with the rooms a layout fills and are added to the shrines and the receiving rooms.
- **Runners** (2.5): `runners()` lays a rug every length along the straight walks from each door to the room's hub in the
  receiving rooms, the shrines, the galleries, the masters' rooms and the stairs.
- **Tops** (2.6): a station's table carries one thing (a book, a scroll, a bowl, a jug, a candle).
- **Nothing over a stair's opening**: the flights that come up into a room are fixtures to the placer and voids to the
  layouts (as-built P findings).
- **The Room of Slow Water**: a ring of cushions round the basin (`LAYOUTS.slowwater`).
- **The check** (section 7): `tools/asbuilt` reports `sparse` (S): a furnished room of 60 m² or more over its kind's
  target (`adapters/longsong.js`, `sparseTarget`: section 4's table).

**Waiting:**

- **The record splits** (section 6.1: the Chroniclers' cells, the masters' common room, the service stairs, the stair
  hall). They rename rooms the sim, the Godot case's views and the tests name, and the drum branch is still changing
  40c. With the bays those rooms are pillared halls of desks and seats, not bare floors; split them when 40c is quiet.
- **The new pieces** (section 5): none added; the stations use what the catalog holds. The *choktse*, the *den*, the
  pecha cabinet, thangkas on stands, *ka-dar* column banners, the torma shelf, the repair table and the manger are still
  owed, and a catalog change rebuilds every build that takes the catalog.
- **Column banners** (2.4): they need the *ka-dar* piece.

