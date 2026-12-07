# Xanadu's cities on the modular kits: the plan (2026-12-07)

A plan only: nothing here is built. It says how Xanadu's towns move from fixed house pools onto the modular house engine
(`core/modhouse`, `KMODHOUSE`) on `core/city` lots, city by city, in session-sized stages with the checks that prove each.
The proposals for growing the modular system itself are in `core/modhouse/PROPOSALS.md`.

Read with: `kits/xanadu/PLAN-MODULAR-HOUSES.md` (the house record, M0-M5), `kits/qiblai/PLAN-MODULAR-HOUSES.md` (Q-M0 to
Q-M5), `kits/xanadu/PLAN-SCRAP.md` section 6 (XSMOD), `core/city/README.md` ("Porting a settlement"), `BUILD-PLAN.md`,
`BUILD-OUT.md` wave E, `STACK-PLAN.md`, and the sphere's `openworld/xanadu-sphere/handoffs/00-MASTER.md` and `02-SETTLEMENTS.md`.

## 0. What binds this plan (other sessions' decisions)

| Source | Decision | What it means here |
|---|---|---|
| Owner, 2026-12-05 | **One engine** (`KMODHOUSE.create`); **mix, don't replace**: modular houses fill ordinary streets, the fixed `xa_poor_*`..`xa_rich_*` stay as landmarks and variety | No second record engine; the fixed defs stay in every pool (section 3) |
| Owner, 2026-12-05 | Doors lock and unlock; Godot cuts doorways `{carved:true}`; never force `locked:false` | Modular doors keep `KDOOR` locks |
| Sphere D10 | "Native rings with world_stream's floating origin; towns and kit packs as exported places" | The first Godot route is exported protos (section 6). A Godot-native drawer is a D10 amendment: the owner's or the master's call |
| Sphere D11 | Antigravity's grand-capital plan is 02's Erehwon work (E1-E6); the citadel re-export first | Erehwon's modular streets fold into E3, not a parallel layout (section 2.1) |
| xs01 (owner, 2026-12-04) | "No town is held 1:1": overland ground at 1:30 (`k30L95k4`), towns at real building size on the compressed ground, continuous with the world | Lot sizes stay real; lake towns crowd (gaps 195-500 m) and some must be built small, merged or moved (question 4) |
| xs01 | 01 owns the ground, the trails (12 m benches, `trail_floor`) and the lake-rim valleys; 02 owns the mount | City layouts fit the drawn town points and valleys; no re-grading of 01's ground |
| xs06 / Sim master | `towns.json` ids and `sim_id` are THE town key (Erewhon `s57bkv9741`, Qiblai `skm4jjo2vl`, lake towns `lk.<key>`) | City records carry these ids; no new town registry |
| CLAUDE.md | core/city is owned by the city-layout work; keep out of its files or ask | The lot-seed bridge starts settlement-side (the Blakhed pattern) and goes into core/city only on a yes (question 7) |
| CLAUDE.md | Realistic logistics (`godot/krator/CARGO.md`) | A modular store or shop's stock is bounded by the containers its record's rooms draw |

Who does the work: the towns' mounts are the sphere's sub-session **02** (never started). This plan is the page-side and
record-side half of 02's work, and 02 (or the master, when restarted) should adopt it. The stages are sized so either a 02
session or separate sessions can take them one at a time.

## 1. Where things stand

### 1.1 The modular system (on `origin/main`, merged into this branch)

- **`core/modhouse`** (`[G data]`): `KMODHOUSE.create(spec)` gives an engine `E`. `E.house({id, world, wealth, seed})`
  returns a record `{id, world, wealth, seed, lot, frame, style, slots, need, tris, interior, grafts}`.
  - `E.edit` applies a delta by slot id. `E.validate` runs the rules (plain functions). `E.signature` gives the house's signature.
  - `E.setFit` is the hook where the interiors planner judges a candidate.
  - The opt-in cross-kit mix: `mixPolicy`, `pickBuildingKit` (one whole kit per lot) and `detailMix` (accent grafts on
    `graftSlots`, never on `lockedSlots`).
  - Every draw is keyed by (seed, slot id, salt) through `KRAND`, so changing one slot moves nothing else.
- **Xanadu's spec `XMOD`** (`kits/xanadu/extra/88p`, `88q` parts, `88r` drawer and defs):
  - **Defs:** `xa_mod_poor` (lot 12x12), `xa_mod_middle` (16x16), `xa_mod_rich` (22x22).
  - **Frames:** `block`, `roofcourt`, `row`, `ell`. The `court` frame is not built.
  - **About 35 parts:**
    - windows: win, tib, tibShut, slit, jali, niche, blank;
    - bays: jharokha, cumba, rabsel, balcony;
    - doors: door, double, iwan, portico, shop;
    - roofs: parapet, stepped, eave, banded, fodder;
    - tops: chhatri, pavilion, badgir, flags, stairhut, smokepot;
    - awnings: cloth, hood, mat.
  - **Style sheet:** one window family a storey, a rhythm, a door and roof that agree, a palette.
  - **Rules:** 15 of them.
  - **Triangle caps:** 5k, 12k and 30k (hollow).
  - **Interior:** `H.interior`, a kits/interiors set item keyed `xa_mod_<wealth>@<seed>`, hollow by construction.
  - **Status:** M0-M4 done in source. The page rebuild, `verify.py --assert ?interiors=1` and the owner's look are owed. M5 (Godot) is not started.
- **Scrap Xanadu's `XSMOD`** (`extra/88s-88u`):
  - poor frames: `tank`, `tank_pair`, `shack_box`, `shack_ell`;
  - middle: `panel_block`, `stepback`, `panel_ell`, `turret`;
  - rich: `grand_block`, `turret_manor`, `lantern_step`, `court_ranges`.
  
  It is live on `xanadu-scrap.html` and in `XAK` (`bundle(scrap=True)`).
- **Qiblai's `QMOD`** (`kits/qiblai/src/89q6a-c`): Q-M0 to Q-M3 are live on the kit sheet. The owner's canon:
  - flush lay facades;
  - small gilt on the rich only;
  - a shrine room in every house;
  - spoke colours;
  - stables for the poor;
  - shared plinth and storey lines.
  
  Q-M4 (city lots by lot id) and Q-M5 are not done.
- **The pueblo-style specs** (Kimr `KMMOD`, Warden Cliff `WDMOD`, Fellgangs `FGMOD`) delegate their massing to
  `KPUEBLO.house(...)`. Their slots are whole-house choices (walls, vigas, parapet, T-door, crest, dress), not per-bay
  facades. The Lizardmen's `LMOD` wraps the engine to add caste and standing, and draws through `core/engine`.
- **No bridge to core/city.**
  - A core/city lot has no `seed`, and its `w/d/h` come from `kit.dims(key, v)`, one fixed box per key.
  - Nothing in core/city calls `pickBuildingKit`.
  - The one working pattern is settlement-side, in `settlements/blakhed/src/69bn-bk-town.js`:
    - `kit.dims` gives the modular keys their fixed lot boxes (`xa_mod_poor:[12,12,9]` ...);
    - the town writes `seed` into each output lot (`hash('fgmod:'+lot.id)`);
    - the world builder passes `o.seed` to the def.
- **Godot:** no `.gd` reads a modhouse record. Buildings reach Godot as protos in the kit packs (`tools/kit_pack.py`).
  `G.userData.xmod` carries the record "for an exporter".

### 1.2 The towns and how each is laid out now

| Place | People | Layout today | Houses today | Godot |
|---|---|---|---|---|
| **Erehwon** (`s57bkv9741`) | 25k (tune); grand capital 35k, ~85k with the lake ring | Bespoke: `targets/erewhon/87-er-layout.js`, `88-er-place.js` (own OBB hash), 1,995 street buildings. Also a Godot-side layer, `tools/lay_erewhon.js` (writes `godot/data/erewhon/erewhon-laid.json` from the baked ground and the kits manifest) | Fixed pools by district: `xa_poor_*`, `xa_mid_*`, `xa_rich_*`, `xa_andean_*`, `xa_house_turk_*`, `xa_shops`, `_palopo` twins; about 80 landmark pieces; the citadel (`78l-78n`) | `godot/erewhon.gd`, `erewhon/er_*.gd`, ~158 lots |
| **The 20 lake towns** (`lk.<key>`) | ~37k (900-4,000 each) | core/city, one `KCITY.create` per town (`settlements/xanadu-lake/targets/town/89zq-xl-plan.js`, `?town=`) | `XL.HOUSES` fixed pools, `classes` `xa_rich_a`, `xa_mid_a/c`, `xa_poor_c` | `xanadu_lake_town.gd`, one host for all 20 |
| **Qiblai** (`skm4jjo2vl`) | 14.7k | core/city `KCITY.squares` (`settlements/qiblai/targets/city/89zq-qc-site.js`) | `qb_*` fixed plus a third Xanadu lay houses | `qiblai.gd`, `qiblai/qb_city.gd` |
| **Gihon** | 8.5k | core/city `KCITY.grid`, a forbidden city; Landing; 5 Alph hamlets | Fixed `xa_*`, `88h` | `gihon.gd` |
| **Phēr** | 6k | core/city (`targets/town/89zp-ph-site.js`) | Fixed `xa_*` | none |
| **Theodiga** (`s4zvgepuru`) | 6k | core/city, one instance (`settlements/theodiga/src/40-th-town.js`) inside the arcology | Scrap set through `XAK.dims` | none |
| **Lāitwāl** | 5k | core/city; half Glaziers (`kits/tungang`) | Fixed `xa_*` plus Glazier pieces | `lightwall.gd` |
| **Strongbow's foot** (`sfgtxw10kr`) | 4k | core/city (`settlements/strongbow/src/40-sb-town.js`) | Scrap set through `SB_XAK` | `strongbow.gd` |
| **Kirstabal** | 3k | core/city `KCITY.grid`; ring and 8 lake villages on core/hamlet | Fixed `xa_*`, `_badgir` | none |
| **Thalaba** | 2.4k | core/city (`89zt-tb-site.js`); ring on core/hamlet | Fixed `xa_*` | none |
| **Ōpal-Phōrḍ** | 1.5k | core/city | Fixed `xa_*`; `88j` crossing | none |
| **Villages, rings, isles, works camps** | at most 500 each | core/hamlet's `xanadu` row (`core/hamlet/20-hamlet-cultures.js`); Longsong's three lay villages through `XAK` | Fixed `xa_poor_*`, `xa_mid_*`, `xa_rich_a` | through the regions |
| **Forts and monasteries** (Strongwall, the Marches, the Tempest, the Beacon, Viridian, the Flashing Eye, the Azure Dream, the Iridescent) | 150-900 | Blueprints and sheets | Hand-composed set pieces | some |

The forts and monasteries stay hand-composed: they are blueprints, not streets. This plan touches only the lay housing
round them, where a village or a foot town has some.

### 1.3 The culture's architecture (what the modular houses must read as)

**Massing is Tibetan:**
- battered whitewashed masses stepping up the hillsides;
- flat parapet roofs with the maroon twig band and gold roundels;
- black trapezoid windows under corbelled lintels;
- gilt roof pavilions.

**Detail comes from three traditions:**
- **India:** the jharokha, jali and chhatri.
- **Turkey:** the cumba over the street, painted frames, the timber upper storey.
- **Persia:** the iwan, pointed arcades, tile, the turquoise dome, the chahar bagh and rills, the badgir.

**Gold goes on everything wealthy, religious or civic.** There are no minarets: prayer wheels instead.

**Local flavours:**
- Erehwon's Andean "cholet" paint (the Palopó filter).
- Qiblai's strict grids and spoke colours.
- The lake towns' ghats, boats, nets and terraces.
- Scrap Xanadu: the same forms in reclaimed Ancient panels, girders, glazing and bronze ("nothing ramshackle").

**Rules:**
- Electric light goes to the rich and civic only.
- On a slope, `o.drop` grows a battered rubble footing.

## 2. The target, city by city

For each city: the look, the pieces it needs, how it lays out on core/city, and what stays or goes. The piece lists are
gathered in section 4; the stages in section 5.

### 2.1 Erehwon, Pearl of Xanadu

**The look.** The capital, terraced up from the caldera lake's south shore under the 80 m acropolis and the walled
citadel. Each tier is its own quarter, and the street mix tells the tier:
- **The shore:** dense poor rows and shop-houses on the ghats.
- **The middle terraces:** roof-court houses with rabsels and cumbas over the contour lanes, cholet-painted Andean quarters among them.
- **Under the citadel:** havelis (the `court` frame) and rich blocks with gilt pavilions.

Fixed landmarks stay:
- the citadel;
- the Pleasure Dome;
- the grand temple and bath;
- the arena;
- the guilds;
- one or two fixed `xa_rich_*` per quarter as its "named houses".

**How it lays out.** Erehwon has three layouts today:
- the page's bespoke placer;
- the Godot-side `lay_erewhon.js`;
- core/city, which is owed (wave E).

**Do not add a fourth.** The modular streets go into whichever layout 02 and the master settle for the grand-capital plan's E3 ("`lay_erewhon.js`: tiers, boulevards, garden grid, districts, about 1,800 lots"). The plan's recommendation:

1. **E3 lays on core/city.** Use the `hillside` strategy on the tier benches (contour alleys, basements). Fit stance to the door (`TUNE.stance:'door'`) so `lot.drop` feeds XA.def's footing. Run one `KCITY.create` per tier band, as the lake towns run one per town.
2. **Districts become quarter records.** Each district's paint in `87-er-layout.js` becomes a quarter record `{id, wealth mix, style bias, fixed share}`, which the house pick reads (section 3).
3. **`lay_erewhon.js` reads the plan instead of placing.** It becomes the exporter of the core/city plan to `erewhon-laid.json`, with `seed` and `key` per lot and no placer of its own. That keeps one layout for the page and Godot (the STACK-PLAN rule: records free of three.js).
4. **Retire the bespoke placer.** `88-er-place.js` and its OBB hash go once the core/city plan verifies.
5. **Port the paint.** `87-er-layout.js`'s district paint and `83-er-data.js` (the owner's map) stay as the site layer's input, ported to core/city's site steps 0-5.

**Pieces needed:**
- XMOD's `court` frame (the haveli: four ranges round a court; the plan's M3 gap);
- a `terrace` frame (a downhill storey under the street storey, the house stepping with the slope: section 4.1);
- an `arcade` shop-row frame for the market streets;
- the Andean cholet palette as a style, so the `_palopo` twins become a palette choice and not separate defs.

**Kept:** every landmark, the citadel and its interiors (STACK-PLAN XP2), the `xa_andean_*` and `xa_house_turk_*` defs as
named houses.

**Retired:**
- `88-er-place.js` after the core/city plan passes;
- the `_palopo` twin keys in the street pools, which become a palette;
- the third layout path.

**Order.** Erehwon comes last (stage MC8). It is the biggest, its layout decision is the master's, and the lake towns and Qiblai prove the pipeline first.

### 2.2 The 20 lake towns (`settlements/xanadu-lake`)

**The look.** The Atitlán-like caldera:
- each town is in a valley mouth 0.5-9 m over the lake;
- terraces climb behind it;
- ghats and quays are at the water;
- every town has its trade and its landmark (the per-town `PLAN.md`s: boatyard, cocoa, dyer, fish market, hive, hot bath, lotus, mulberry, net, pottery, quarry, saffron, tea terraces, weaver...).

The houses are mostly poor and middle, with a rich house or two by the landmark.

**How it lays out.** It is already on core/city (`89zq-xl-plan.js`, one `KCITY.create` per town). Only the house pick changes:
1. Add the modular keys to `XL.HOUSES` and `classes` beside the fixed ones.
2. Use `kit.dims` boxes for them as Blakhed does.
3. Write `seed = KRAND.hash(world, lot.id)` into each lot.

The trade decides each town's `place` style input, so a dyer town's yards carry vats and a net town's carry drying racks
(the `yard` slot, section 4.1).

**The 1:30 crowding** (xs01, gaps 195-500 m) is answered by the owner (question 4). Modular frames make "build small" cheap:
a `row` frame on a 10 m lot and smaller lots for the poor.

**Pieces needed:**
- a `stilt`/`ghat` frame: a boat-store ground storey on piles or a ghat step, the home above;
- the `yard` slot, with trade dress (nets, vats, kilns, hives, drying racks);
- a smaller poor lot (10x10).

**Kept:** every works, landmark, ghat, quay and stall; `xa_poor_c`, `xa_mid_a/c` and `xa_rich_a` in the pools as the fixed share.

**Retired:** nothing.

**Why first.** It is the lowest-risk pilot: one target, one plan file, 20 towns to prove variety, a Godot host already reading `towns.json`, and the sim's beds and work places to check.

### 2.3 Qiblai

**The look:** the holy city of the Decree. Tibetan cubes with gilt crowns in nested squares (`KCITY.squares`), strict
window grids, every house with a shrine room, the spoke colour of its Order's quarter.

**How it lays out:**
- Already on core/city. This is Q-M4 of `kits/qiblai/PLAN-MODULAR-HOUSES.md`: lots seeded by lot id, `qb_mod_*` keys in the classes, and the spoke colour as the quarter's style.
- A third of the lay houses are Xanadu's today. Those become `xa_mod_*` through the cross-kit `buildingMix` (`KMODHOUSE.mixPolicy({foundingKit:'qiblai', buildingMix:{qiblai:2, xanadu:1}})`). This is the first city use of `pickBuildingKit`.

**Pieces needed:** none new for Q-M4. A Qiblai `row-end` (corner) frame would replace `qb_corner_house` in the rows.

**Kept:** the monastery, the Temple Mountain, walls, gates, trades, guilds, and the fixed `qb_*` houses as the fixed share.

**Retired:** the hand-written `qb_street_*` mixed streets become sheet rows only. They stay as regression rows for `QB_streetAudit`.

### 2.4 The province towns: Phēr, Thalaba, Kirstabal, Gihon, Ōpal-Phōrḍ, Lāitwāl

**The look:**
- **Phēr and Thalaba:** north-shore towns, middle-heavy.
- **Kirstabal:** the barge port in a walled square, with badgirs on every middle house (hot and dry: the `badgir` top part becomes a town-wide style bias, not a twin def).
- **Gihon:** the garrison and the Mint, a forbidden city, with Landing's rows by the water.
- **Ōpal-Phōrḍ:** the ford town of the Iridescent.
- **Lāitwāl:** half Glaziers. The Glaziers' quarter stays on `kits/tungang`, and its houses could go to `FGMOD` (the Fellgangs' spec) with Xanadu accents through `detailMix`.

**How they lay out.** All are on core/city already. The same change as the lake towns: modular keys in the classes, the lot seed, and a quarter style per district.

**Pieces needed:** none beyond section 4.1, except `badgir` as a style bias (a `top` weight, no new part).

**Kept:** each town's works, landmarks, walls and gates, and Gihon's forbidden city (fixed: civic).

**Retired:** the `_badgir` twin keys in street pools.

### 2.5 Theodiga and Strongbow's foot (Scrap Xanadu)

**The look.** Xanadu forms in reclaimed Ancient material, inside and under the arcologies.

**How they lay out.** Both are on core/city through `XAK`. Swap the scrap street pools to `xa_scrap_mod_*` (XSMOD, already in `XAK` with `scrap=True`), and seed each lot by its id.
- Strongbow's town was last seen on `claude/keen-swanson-68a311`: check it is on main before starting.
- Theodiga's redesign is open (D5: the Vale seat, a theocracy), so its stage waits on that design.

**Pieces needed:** a scrap `row` frame (XSMOD has no party-wall frame) for the arcology's inner streets.

**Kept / retired:** the fixed scrap defs are kept as landmarks and the fixed share.

### 2.6 Villages, rings, isles and works camps (core/hamlet)

**The look.** Farm villages of rammed earth, fodder parapets, flags and stables, and a rich house for the headman.

**How they lay out.** On core/hamlet's `xanadu` row. Give the row modular entries (`xa_mod_poor` with a `farm` place, `xa_mod_middle`), seeded by the hamlet's house id. Longsong's three lay villages draw through `XAK`, which needs the modular bundle (`files(..., modular=True)`) and core/rand by default (an M4 debt).

**Pieces needed:**
- a `farm` place style: fodder roof, a stable or byre ground storey for the glyptodont, a threshing yard in the `yard` slot;
- a small 8x10 hut frame for the poorest.

**Kept:** the works (`88g`, `88l`), shrines, mills and fixed farm pieces.

## 3. The shared layer: lot to house

Every city above needs the same five pieces first. They are stage MC0.

1. **The lot seed.** Every lot that draws a modular key gets `seed = KRAND.hash(world, lot.id, 'mod')`, so its house is the same build after build and a lot edit moves only that lot.
   - Settlement-side first: a shared helper `kits/xanadu/extra/88v-xa-mod-city.js`, with `xmodLotSeed(world, lot)` and `xmodDims`, so the towns don't each write it.
   - It mirrors Blakhed's `69bn-bk-town.js`.
   - In core/city later, if the owner and the city-layout work agree (`core/modhouse/PROPOSALS.md` P1).
2. **The fit.** A modular lot box is the wealth's fixed lot (12/16/22 m; 10 m for the new poor lot), so `kit.dims` stays one box per key. The record already keeps the house inside that lot and stands it back by `need.front`. Nothing in core/city has to read a record footprint for stage MC0.
3. **The pick: fixed or modular.** A lot of class `poor`/`middle`/`rich` picks modular or fixed by a `fixedShare` per quarter: `KRAND.u(seed, 'fixed') < fixedShare`, then a fixed def from the old pool. Landmarks, works and civic are never modular. The default `fixedShare` is 0.3 (question 1).
4. **The quarter style.**
   - A quarter record `{id, bias}` passes through `E.house({..., quarter})` to `styleOf`, which already receives `o`.
   - The bias weights the palette, window family, roof and tops (Erehwon's Andean quarter; Qiblai's spoke colour; Kirstabal's badgirs), so neighbours read as one quarter but no two houses match.
   - This is a change in Xanadu's spec, not the engine. It must not move any record that has no quarter: the 30,000-record digest stays.
5. **Tags and ids.**
   - The house id is `<town sim_id>/<lot id>`, and the interior's room ids are `<house id>/<room id>`, so the sim (sphere 03) can key beds, work places and stalls stably.
   - Registered in core/tags with the slot ids, as the drawer does today.

**Checks for MC0:**
- `node core/modhouse/test-modhouse.js` and `node kits/xanadu/tests/test-modular.js`: the digest over 30,000 records is unchanged without a quarter.
- A new `kits/xanadu/tests/test-modular-city.js`:
  - a toy core/city run seeds lots by id;
  - editing one lot moves only that lot's house;
  - a quarter bias shifts the palette histogram;
  - `T.neg`: a modular key on a civic lot must fail.

## 4. The pieces: what exists, what is missing, per culture

### 4.1 Xanadu lay (`XMOD`)

| Kind | Exists | Missing (new) |
|---|---|---|
| Frames | `block`, `roofcourt`, `row`, `ell` | **`court`** (the haveli; the M3 gap); **`terrace`** (a downhill storey under the street storey, the house stepping with `lot.drop`: the hillside Tibetan look, and the basements of core/city's `hillside` strategy); **`arcade`** (a shop row whose ground storey is a continuous pointed arcade across the party walls); **`stilt`/`ghat`** (the lake towns' boat-store ground storey); **`hut`** (8x10 m, one storey, the poorest farm house); **`rowend`** (a row's corner house with two street faces) |
| Window / bay | win, tib, tibShut, slit, jali, niche, blank; jharokha, cumba, rabsel, balcony | a **twin jharokha** over two bays (in the plan, not built); **tiled spandrel** over an arch (Persian) |
| Door | door, double, iwan, portico, shop | **arcade bay** (for the `arcade` frame); **byre door** (a wide low door into a stable) |
| Roof / top | parapet, stepped, eave, banded, fodder; chhatri, pavilion, badgir, flags, stairhut, smokepot | **prayer-wheel niche** on the parapet; **small dome** (turquoise, rich only: the Persian accent) |
| Awning | cloth, hood, mat | none (question 6: the kit's own or `core/sockets`) |
| Wall / storey | battered wash, earth, stone; string course, band | **timber upper storey** (Turkish *hımış* infill over a masonry ground: a wall part per storey) |
| Yard (new slot) | none | **`yard.<n>`**: trade dress by the lot's trade (net racks, dye vats, kiln, hives, drying frames, threshing floor, glyptodont stall, mani wall, garden rill). The trade comes from the sim's census through `XA_TRADES`; every stored good is bounded by its containers (CARGO.md) |
| Palette | wash, earth, stone; `XPAL` trims | **cholet** (Erehwon's Andean paint, replacing the `_palopo` twins); **spoke colours** are Qiblai's |
| Interior | `H.interior` by wealth; shop; balconies; roof hut | rooms for **`yard`** trades (a workshop room behind a trade yard, so 03's workers have a work place); the **roof court walked** (an M4 debt) |

### 4.2 Qiblai (`QMOD`)

**Exists:** Q-M0 to Q-M3 (the kit's plan).

**Missing:**
- a `rowend` corner frame;
- the spoke colour as a quarter bias (section 3, item 4);
- a **pilgrims' lodging** frame: the lay house with an upper dormitory, since Qiblai is a pilgrimage city.

### 4.3 Scrap Xanadu (`XSMOD`)

**Exists:** twelve frames over three wealths.

**Missing:**
- a party-wall `row` frame for the arcology streets;
- a **`yard`** slot shared with XMOD (the same trade dress, salvaged).

### 4.4 Cross-kit

- **The Glaziers in Lāitwāl:** `FGMOD` houses with Xanadu accents through `detailMix`. Xanadu is not yet a donor: register its accent-safe parts (awnings, door trims, the parapet's maroon band as `parapet_accent`) with `KMODHOUSE.registerDonor('xanadu', ...)`.
- **A preset policy:** `xanadu_lake`, Qiblai's `qiblai_holy` in `20-modhouse-donors.js`.

## 5. Stages (each one session)

Every stage:
- edits only `src/`, `targets/`, `extra/` and tests;
- rebuilds the pages it reaches (`python3 tools/reach.py <file>` first);
- runs `python3 tools/test_all.py --no-build` and then the stage's own checks;
- rewrites the hash baseline (`python3 tools/port_baseline.py`) only for the pages listed as meant to change;
- runs its GPU verifies one at a time (`KRATOR_GL=gpu`, a lane from the queue);
- commits with `python3 tools/commit.py -F`.

| Stage | What | Pages meant to change | Done when (the checks) |
|---|---|---|---|
| **MC-1** | The owed M1b-M4 render: rebuild `xanadu-modular.html` and verify with interiors (held for the coordinator's go after the all-builds rebuild) | `settlements/xanadu/dist/xanadu-modular.html` | `verify.py dist/xanadu-modular.html --assert` and `?interiors=1` (furnished residence and reach audits) pass on a GPU lane; the owner looks at one row shot per wealth |
| **MC0** | The shared layer (section 3): `88v-xa-mod-city.js` (lot seed, dims, fixed/modular pick, quarter record), the quarter bias in `styleOf`, house and room ids | none (source and tests only) | `test-modhouse.js`, `test-modular.js` (digest unchanged without a quarter), new `test-modular-city.js` with its `T.neg`s |
| **MC1** | New XMOD frames `court`, `terrace`, `rowend`, `hut`, and the 10 m poor lot | `xanadu-modular.html`, the kit sheet | `test-modular*.js` over 10,000 seeds a wealth (rules, reach, residence); `test-modular-draw.js` headless; sheet `verify.py --assert` on a GPU lane; caps hold hollow |
| **MC2** | The `yard` slot and its trade dress, with workshop rooms; the `stilt`/`ghat` frame; the cholet palette | the same | as MC1, plus each yard's stock bounded by its containers (`cargo_amounts.json`); every trade in `XA_TRADES` that has a yard has its dress |
| **MC3** | **Pilot: the lake towns.** Modular keys in `XL.HOUSES`/`classes`, lot seeds, the trade as the `place` input | the 20 `settlements/xanadu-lake` pages; the regions' town bakes via `core/world/bake_towns.py` | `node settlements/xanadu-lake/tests/test-xl-towns.js` and `test-xl-site.js`; `verify.py --assert` on three towns (one per size), then all 20 in the queue; the residence audit holds the town's population in beds; `export_godot_lake_towns.js` writes `seed` per lot |
| **MC4** | **Qiblai (Q-M4).** Lot seeds, `qb_mod_*` classes, the spoke-colour quarter, the `buildingMix` third of Xanadu houses (the first city use of `pickBuildingKit`) | `qiblai.html`, Qiblai's ring in `xanadu-oidong-highrift` | Qiblai's `verify.py --assert` city invariants and `QB_streetAudit`; `node core/city/test-city.js` |
| **MC5** | **The province towns:** Phēr, Thalaba, Kirstabal, Ōpal-Phōrḍ, Gihon (outside the forbidden city), Lāitwāl's Xanadu quarter; Xanadu registered as a donor | those pages; `xanadu-north-shore`, `xanadu-lake-shore` | each town's `verify.py --assert`; no lot overlap or street encroachment (`TUNE.exact`); `check_assembly` |
| **MC6** | **Scrap towns:** XSMOD `row` and `yard`; Strongbow's foot and (once its design is settled) Theodiga on `xa_scrap_mod_*` | `kits/ancients` `strongbow-today`, `theodiga-today` | their `verify.py --assert`; `KRUINS` unaffected; the XAK digest test |
| **MC7** | **Villages:** core/hamlet's `xanadu` row with modular entries and the `farm` style; `XAK` modular by default with core/rand | every page that takes core/hamlet's xanadu row or `XAK` (Longsong, kits/construction, the regions) | `node core/hamlet/test-hamlet.js` and `test-hamlet-xanadu-row.js`; the reached pages' `verify.py --assert`; this is a wide change, so it rides with an all-builds rebuild |
| **MC8** | **Erehwon** on core/city, inside the grand-capital plan's E3 (section 2.1), after the master settles wave E | `erewhon.html`; `godot/data/erewhon/erewhon-laid.json` (git-ignored, regenerated) | `verify.py dist/erewhon.html --assert` (the island within 10 m, `--interiors`); the 25 M triangle budget with LOD; no overlap; the old bespoke placer removed |
| **MC9** | **Godot, route 1** (M5 first step): a menu of seeds per wealth (`xa_mod_<wealth>#0..23`, the same for XSMOD and QMOD) packed as protos with `userData.rooms`/`userData.walk` in the proto meta; towns map `seed` to the nearest menu entry by `signature` class | kit packs (`tools/kit_pack.py`), `xanadu_lake_town.gd` first | headless Godot test: every lake town mounts, every modular house's street door opens and its rooms are free (`xa_rooms.gd`); `xanadu_open_test.gd` unchanged |
| **MC10** | **Godot, route 3** (the owner's call, D10): `KBuild` draws the record's parts natively, so every lot's house is its own | `godot/krator/kbuild.gd` and a Xanadu parts pack | the same record draws the same house in both (a signature and footprint compare per house), Gate-5-style perf on the lake shore |

MC3 needs only MC0. MC1 and MC2 can run in parallel with MC3 because the lake towns start on the existing frames. MC4 and MC5 can run side by side once MC3 lands. MC8 waits on the master. MC9 can start after MC3.

## 6. Godot and the sphere

- **Route 1** (MC9) keeps D10 as it stands: towns and kit packs as exported places.
  - The lake towns' host and 02's mount read `seed` and `key` per lot from the laid json.
  - A lot whose exact seed is not in the menu draws the menu entry of the same signature class (wealth, frame, storeys, bays). It is the same house in outline, not in every slot. Page and Godot then differ in facade detail only, and the doc says so.
- **Route 3** (MC10) makes Godot draw every record. It is the only route to the player settlement builder and to full fidelity, and it amends D10. Ask the owner (question 3).
- **Scale.**
  - Buildings stay real size.
  - Lots and frames are real metres; the 1:30 compression is the ground's, not the houses'.
  - Lake towns that do not fit their valley mouths are the owner's call (question 4).
- **Floating origin and keys.** Godot-side code uses 01's `rebased(delta)` and 06's `drawn_height_at`, and keys on the town table's ids. This plan writes no Godot file before MC9.

## 7. What is kept and what is retired, in one list

**Kept:**
- every landmark, civic, works, guild, temple, fort, monastery and citadel piece;
- the nine fixed house defs and `extra/88m` (`xa_poor_d`, `xa_mid_d`, `xa_rich_d`) as the fixed share and named houses;
- `xa_andean_*` and `xa_house_turk_*`;
- every core/city town plan (only the pick changes);
- core/hamlet's row;
- the lake towns' per-town PLANs.

**Retired, each in its stage:**
- Erehwon's bespoke placer `88-er-place.js` (MC8);
- the Godot-side placement in `lay_erewhon.js`, which becomes an exporter of the core/city plan (MC8);
- the `_palopo` and `_badgir` twin keys in street pools, which become palette and top choices (they stay as defs for the landmarks that use them) (MC2, MC5);
- the `qb_street_*` hand rows from city streets, which stay as sheet regression rows (MC4).

## 8. Questions only the owner can answer

1. **The mix.** On an ordinary street, what share stays fixed houses? This plan's default is 30 % fixed, varied per quarter: more fixed near landmarks, fewer in the poor rows.
2. **A quarter's look.** Should neighbours share a quarter style (one palette family, window family and roofline bias per quarter), or should each house draw its own? This is the open question 3 of the house plan. This plan assumes quarter styles.
3. **Godot.** Is route 1 (a menu of seeds as protos, D10 unchanged) enough for the sphere's milestone X2 (the towns), or do you want route 3 (Godot draws every record natively: an amendment to D10)? Route 3 is what the player settlement builder will need.
4. **Lake towns at 1:30.** Some lake towns stand 195-500 m apart on the drawn ground. Should they be built small (10 m poor lots, `row` frames), merged, or moved?
5. **Erehwon's layout.** Is E3 laid on core/city, with `lay_erewhon.js` becoming its exporter? Or does the Godot-side layout stay its own, and the page keep its bespoke placer? This plan recommends one core/city plan for both.
6. **Awnings.** Should they be the kit's own (as now), or come through `core/sockets`, which would also bring its banners, flags and shop signs to Xanadu?
7. **core/city.** May the lot seed (and later a record-derived footprint) go into `core/city` itself (PROPOSALS P1), or should it stay settlement-side as Blakhed does?
