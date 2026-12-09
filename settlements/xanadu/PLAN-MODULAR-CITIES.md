# Xanadu's cities on the modular kits: the plan (2026-12-07)

A plan only: nothing here is built. It says how Xanadu's towns move from fixed house pools onto the modular house engine
(`core/modhouse`, `KMODHOUSE`) on `core/city` lots, city by city, in session-sized stages with the checks that prove each.
The proposals for growing the modular system itself are in `core/modhouse/PROPOSALS.md`.

Read with: `kits/xanadu/PLAN-MODULAR-HOUSES.md` (the house record, M0-M5), `kits/qiblai/PLAN-MODULAR-HOUSES.md` (Q-M0 to
Q-M5), `kits/xanadu/PLAN-SCRAP.md` section 6 (XSMOD), `core/city/README.md` ("Porting a settlement"), `BUILD-PLAN.md`,
`BUILD-OUT.md` wave E, `STACK-PLAN.md`, and the sphere's `openworld/xanadu-sphere/handoffs/00-MASTER.md` and `02-SETTLEMENTS.md`.

**The owner's answers (2026-12-07)** to the questions in the first draft, folded in below:
1. **The mix: 25 % fixed houses** on ordinary streets. The fixed share favours the fixed house types that look most unlike the modular ones (section 3, item 3).
2. **Each house draws its own style.** A district may favour some mixes (its weights over frames, parts and fixed defs), but houses do not share a district style (section 3, item 4).
3. **Godot: the menu of seeds is enough** (route 1, MC9). A native Godot drawer for every record (route 3) is not planned.
4. **Lake towns: build small** to fit their valley mouths on the 1:30 ground.
5. **Erehwon is Godot-native.** Its modular streets go into the Godot-side layout (`tools/lay_erewhon.js` and `godot/erewhon.gd`), not into a core/city port of the page (section 2.1).
6. **Awnings: the kit's own** (`cloth`, `hood`, `mat`); `core/sockets` is not brought in.
7. **The lot seed lives in each town's code**, not in `core/city` (the Blakhed pattern).

## 0. What binds this plan (other sessions' decisions)

| Source | Decision | What it means here |
|---|---|---|
| Owner, 2026-12-05 | **One engine** (`KMODHOUSE.create`); **mix, don't replace**: modular houses fill ordinary streets, the fixed `xa_poor_*`..`xa_rich_*` stay as landmarks and variety | No second record engine; the fixed defs stay in every pool (section 3) |
| Owner, 2026-12-05 | Doors lock and unlock; Godot cuts doorways `{carved:true}`; never force `locked:false` | Modular doors keep `KDOOR` locks |
| Sphere D10 | "Native rings with world_stream's floating origin; towns and kit packs as exported places" | Modular houses reach Godot as exported protos, a menu of seeds (section 6; the owner, 2026-12-07). D10 stands |
| Sphere D11 | Antigravity's grand-capital plan is 02's Erehwon work (E1-E6); the citadel re-export first | Erehwon's modular streets go into E3's Godot-native layout (section 2.1) |
| xs01 (owner, 2026-12-04) | "No town is held 1:1": overland ground at 1:30 (`k30L95k4`), towns at real building size on the compressed ground, continuous with the world | Lot sizes stay real; lake towns crowd (gaps 195-500 m), so they are built small (the owner, 2026-12-07) |
| xs01 | 01 owns the ground, the trails (12 m benches, `trail_floor`) and the lake-rim valleys; 02 owns the mount | City layouts fit the drawn town points and valleys; no re-grading of 01's ground |
| xs06 / Sim master | `towns.json` ids and `sim_id` are THE town key (Erewhon `s57bkv9741`, Qiblai `skm4jjo2vl`, lake towns `lk.<key>`) | City records carry these ids; no new town registry |
| CLAUDE.md | core/city is owned by the city-layout work; keep out of its files or ask | The lot seed stays in each town's code (the Blakhed pattern; the owner, 2026-12-07); core/city is not changed |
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
  - **Frames:** `block`, `roofcourt`, `row`, `ell`. The `court` frame is not built, and is not planned (the haveli stays the fixed `xa_rich_d`).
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
- **Under the citadel:** havelis (the fixed `xa_rich_d`, favoured in the fixed share) and rich blocks with gilt pavilions.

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

**Erehwon is Godot-native** (the owner, 2026-12-07). Its modular streets go into the grand-capital plan's E3 ("`lay_erewhon.js`: tiers, boulevards, garden grid, districts, about 1,800 lots"), which writes `godot/data/erewhon/erewhon-laid.json` for `godot/erewhon.gd`. The page is not ported to core/city by this plan. Concretely:

1. **`lay_erewhon.js` picks modular houses.** For each ordinary lot it decides fixed or modular (section 3, items 3 and 4) and writes `key` and `v`: the menu entry of the seed menu (MC9), never a free seed. Godot then draws exactly the house the layout chose.
   - The records are `[G data]`, so the script `require`s `core/modhouse` and XMOD in node, builds each lot's record, and checks it against the lot (`need.front`, the rules) before writing it.
   - The script's own placer stays (it is the Godot-native layout). Its lot boxes for the modular keys are the wealth lots (12/16/22 m, 10 m for the small poor lot).
2. **Districts become district mixes.** Each district carries `{id, wealth mix, frame weights, fixedShare, favoured fixed defs}`, which the pick reads. Each house still draws its own style.
3. **The capital's menu is bigger.** At about 1,800 lots, 24 seeds a wealth repeat visibly. The Erehwon pack takes 48 a wealth, or more if the owner's look says so (`kit_pack.py` cost: about 0.7 MB of glb a proto).
4. **The page.** `dist/erewhon.html` keeps its bespoke placer and fixed pools until 02 or the master decides its future. This plan does no modular work on it.

**Pieces needed:**
- a `terrace` frame (a downhill storey under the street storey, the house stepping with the slope: section 4.1);
- an `arcade` shop-row frame for the market streets.

The haveli stays the fixed `xa_rich_d` (no modular `court` frame), and the Andean cholet paint stays on the fixed `_palopo` twins and `xa_andean_*`. Both are kept on purpose: they are the fixed types that look most unlike the modular houses.

**Kept:** every landmark, the citadel and its interiors (STACK-PLAN XP2), the `xa_andean_*`, `xa_house_turk_*`, `_palopo` and `xa_rich_d` defs, favoured in the fixed share.

**Retired:** nothing on the page. In Godot, the fixed-only street pools of `lay_erewhon.js`.

**Order.** Erehwon comes last (stage MC8). It is the biggest, it needs the seed menu (MC9) and the grand-capital plan's E1-E2 (02's), and the lake towns and Qiblai prove the pipeline first.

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
3. Write each lot's house into the lot in the town's own plan code: `v` (the menu entry, so the page and Godot draw the same house) and the seed it stands for.

The trade decides each town's `place` input, so a dyer town's yards carry vats and a net town's carry drying racks
(the `yard` slot, section 4.1).

**Build small** (the owner, 2026-12-07, for the 1:30 crowding: gaps of 195-500 m between drawn towns):
- **Smaller houses.** The poor take a 10 m lot and the `row` frame by default; the middle take `row` and `block` on their 16 m lot; a town has at most one or two rich houses.
- **Tighter streets.** The lanes go to the narrowest width `TUNE` allows for a lake town.
- **The town table's population does not change.** Each town's people still have beds: the residence audit counts them.
- **The check.** Every lot lies inside the town's drawn radius, at most half the gap to the next town (xs01's drawn town points). A town that still does not fit is reported to the owner, not moved or merged by this plan.

**Pieces needed:**
- a `ghat` frame (built in MC2; the stilt is this frame): a boat-store ground storey on a low plinth at the water's step, the home above;
- the `yard` slot, with trade dress (nets, vats, kilns, hives, drying racks);
- a smaller poor lot (10x10).

**Kept:** every works, landmark, ghat, quay and stall; `xa_poor_c`, `xa_mid_a/c` and `xa_rich_a` in the pools as the fixed share.

**Retired:** nothing.

**Why first.** It is the lowest-risk pilot: one target, one plan file, 20 towns to prove variety, a Godot host already reading `towns.json`, and the sim's beds and work places to check.

### 2.3 Qiblai

**The look:** the holy city of the Decree. Tibetan cubes with gilt crowns in nested squares (`KCITY.squares`), strict
window grids, every house with a shrine room, the spoke colour of its Order's quarter.

**How it lays out:**
- Already on core/city. This is Q-M4 of `kits/qiblai/PLAN-MODULAR-HOUSES.md`: lots seeded by lot id, and `qb_mod_*` keys in the classes. The spoke colour by Order's quarter is Qiblai's canon (the owner, 2026-12-05), applied per house from its quarter; each house still draws the rest of its style.
- A third of the lay houses are Xanadu's today. Those become `xa_mod_*` through the cross-kit `buildingMix` (`KMODHOUSE.mixPolicy({foundingKit:'qiblai', buildingMix:{qiblai:2, xanadu:1}})`). This is the first city use of `pickBuildingKit`.

**Pieces needed:** none new for Q-M4. A Qiblai `row-end` (corner) frame would replace `qb_corner_house` in the rows.

**Kept:** the monastery, the Temple Mountain, walls, gates, trades, guilds, and the fixed `qb_*` houses as the fixed share.

**Retired:** the hand-written `qb_street_*` mixed streets become sheet rows only. They stay as regression rows for `QB_streetAudit`.

### 2.4 The province towns: Phēr, Thalaba, Kirstabal, Gihon, Ōpal-Phōrḍ, Lāitwāl

**The look:**
- **Phēr and Thalaba:** north-shore towns, middle-heavy.
- **Kirstabal:** the barge port in a walled square, with badgirs on most middle houses (hot and dry: the town's mix weights the `badgir` top part up, so its `_badgir` twin defs, which modular houses can now imitate, drop out of the fixed share).
- **Gihon:** the garrison and the Mint, a forbidden city, with Landing's rows by the water.
- **Ōpal-Phōrḍ:** the ford town of the Iridescent.
- **Lāitwāl:** half Glaziers. The Glaziers' quarter stays on `kits/tungang`, and its houses could go to `FGMOD` (the Fellgangs' spec) with Xanadu accents through `detailMix`.

**How they lay out.** All are on core/city already. The same change as the lake towns: modular keys in the classes, the lot seed in the town's code, and a mix per district.

**Pieces needed:** none beyond section 4.1 (`badgir` is a weight in Kirstabal's mix, not a new part).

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
- a hut frame for the poorest (built in MC1: one storey, two bays, on the poor lot or the 10 m small lot).

**Kept:** the works (`88g`, `88l`), shrines, mills and fixed farm pieces.

### 2.7 The Orders' temples in the towns (the owner, 2026-12-07)

The modular temples (`XTEMPLE`, `kits/xanadu/PLAN-MODULAR-TEMPLES.md`; `XORDER.list`: `crimson` the Flashing Eye,
`saffron` the History Monks, `gold` the Beacon, `green` Viridian Thought, `turquoise` the Iridescent Order, `blue` the Azure
Dream, `violet` the Violet Storm, `white` the White Lily) come into the cities by the owner's rule:

- **Erehwon has one modular temple of each Order: eight.** Each is drawn for its Order from the start (`XTEMPLE.temple({order})`),
  so the Order's predisposition shapes it: about seven in ten are its first plan, the rest another plan in its dress. Tier
  `temple`; the `great` tier stays for the Grand Temple's own landmarks. They stand on civic lots, one an Order, each in a
  different district, and do not replace the fixed `xa_temple`, `xa_lhakhang` or the Grand Temple (landmarks, kept).
- **Each lake has one temple of each Order between its towns, scattered round the shore, not in one town.**
  The Orders' own monasteries do not count toward it, and a town that hosts a monastery may still take one of the lake's
  temples: Grēṭ-Āil (the Azure Dream's head house, on the isle in Erehwon's lake), Sekriḍ's Red Monastery (the lower
  lake) and the Iridescent Order's head house at the outlet of Lāitwāl's lake.
  - **Erehwon's lake:** the 20 lake towns (`lk.*`), which do not include Erehwon itself, take eight temples, one a town at most.
  - **The Lower Xanadu Lake:** its eight villages (`ll.*`, with the Landing) take eight, one each. A village under 1,000 takes the `chapel` tier.
  - **Lāitwāl's lake:** Lāitwāl and its works villages across the lake take eight. Where there are fewer places than Orders, a place takes two, and no place takes three until every place has two.
- **Where each one goes** is data, not hand placement: one pure function (proposed `XMODCITY.lakeTemples(towns, world)`,
  in `88rc`) that:
  - takes a lake's towns (key, bearing from the lake's centre, people);
  - assigns the eight Orders, so that the temples are spread round the shore. It walks the towns by bearing and starts at a
    seeded offset, so no two temples stand in neighbouring towns where a gap is possible;
  - then swaps toward each Order's **affinity**, where one is on record: Viridian Thought to Ṭī-Ṭeras (tea), the Azure Dream
    to a fishing town, the White Lily to Hoṭ-Bāṭh (the baths), the Iridescent Order toward the opal road. The affinities are
    proposed: one line a lake, for the owner to strike or change;
  - seeds each temple from its stable id `<lake>/<order>`, so it is the same build after build, and editing one town moves
    only its temple.
  
  Each town takes its temple on a civic lot by its landmark. The tier is `temple` for a town of 2,000 or more, `chapel` below.
- **In Godot** the temples go the way of the houses: a seed menu per Order and tier packed as protos with their rooms (MC9).
  A town's laid json writes `key`, `order` and `v` per temple lot.

**The lake's temples are one list, not twenty town decisions:** they live in the lake's records (`settlements/xanadu-lake`'s
`XL`, the lower lake's hamlet rows), and the town pages read their own entry.

## 3. The shared layer: lot to house

Every city above needs the same five pieces first. They are stage MC0.

1. **The lot seed, in each town's code** (the owner, 2026-12-07; core/city is not changed). Each town's plan writes `seed = KRAND.hash(world, lot.id, 'mod')` and the menu entry `v` into every lot that draws a modular key, as Blakhed's `69bn-bk-town.js` does. Its house is then the same build after build, and a lot edit moves only that lot.
   - The kit offers only what is the same for every town, in `kits/xanadu/extra/88rc-xa-mod-city.js`: the lot boxes (`xmodDims`), the pick (items 3 and 4), and the seed-to-menu mapping. If `core/modhouse/PROPOSALS.md` P1 is taken, the pick becomes `KMODHOUSE.lotPick` and 88v keeps only Xanadu's tables.
   - **The menu.** A lot meant for Godot takes one of the menu's seeds (`v` in 0..N-1, MC9), so the page and Godot draw the same house. A page-only town may use the free seed.
2. **The fit.** A modular lot box is the wealth's fixed lot (12/16/22 m; 10 m for the new small poor lot), so `kit.dims` stays one box per key. The record already keeps the house inside that lot and stands it back by `need.front`.
3. **The pick: fixed or modular.**
   - A lot of class `poor`/`middle`/`rich` picks modular or fixed: `KRAND.u(seed, 'fixed') < fixedShare`. **`fixedShare` is 0.25** (the owner, 2026-12-07). A district may set its own.
   - Landmarks, works and civic are never modular.
   - **The fixed pick favours the types that look least like the modular houses** (the owner, 2026-12-07). Each fixed def gets a `distinct` weight:
     - **high:** `xa_andean_*` (cholet paint, Andean massing), `xa_house_turk_*` (the Turkish timber house), the `_palopo` twins (painted), `xa_rich_d` (the haveli round its court), `xa_rich_a/b/c` (the hand-composed rich houses);
     - **low:** fixed houses that a modular frame imitates: `xa_mid_d` (a roof court with a rabsel), the `_badgir` twins (modular houses take the `badgir` top), and the plain blocks among `xa_poor_a/b/c` and `xa_mid_a/b/c`.
     
     **As built (MC0, 2026-12-07): a hand table, `XMODCITY.DISTINCT` in `88rc`,** not a measured one: the fixed defs draw from many builders and carry no signature to compare, so a measure would only restate this list. High (3): the Andean houses, the Turkish houses, the Palopó twins, `xa_rich_a`-`d`; plain (1): `xa_poor_a`-`d`, `xa_mid_a`-`c`; low (0.5): `xa_mid_d` and the `_badgir` twins. `test-modular-city.js` holds the order (a high def is drawn more often than a plain one, a plain one more than a low one). The owner looks at the table once.
4. **The district mix** (the owner, 2026-12-07: each house draws its own style; a district may favour some mixes).
   - A district record `{id, wealth mix, frame weights, part weights, fixedShare, fixed weights}` passes through `E.house({..., mix})` to `frameOf`, `styleOf` and `fill`, which already receive `o`.
   - The weights multiply the menus' own weights, for example:
     - Kirstabal: `badgir` up;
     - the lake shore: `row` and `ghat` up;
     - Erehwon's market streets: `arcade` up.
   - Every house still draws its own palette, windows, roof and tops. There is no shared district style.
   - This is a change in Xanadu's spec, not the engine. It must not move any record that has no mix: the 30,000-record digest stays.
   - Qiblai's spoke colour is not a district style but Qiblai's canon (`kits/qiblai/PLAN-MODULAR-HOUSES.md`).
5. **Tags and ids.**
   - The house id is `<town sim_id>/<lot id>`, and the interior's room ids are `<house id>/<room id>`, so the sim (sphere 03) can key beds, work places and stalls stably.
   - Registered in core/tags with the slot ids, as the drawer does today.

**Checks for MC0:**
- `node core/modhouse/test-modhouse.js` and `node kits/xanadu/tests/test-modular.js`: the digest over 30,000 records is unchanged without a mix.
- A new `kits/xanadu/tests/test-modular-city.js`:
  - a toy core/city run seeds lots by id;
  - editing one lot moves only that lot's house;
  - the fixed share over 2,000 lots is 25 % within 2 points;
  - the fixed picks favour the high `distinct` defs;
  - a district's frame weights shift the frame histogram;
  - two neighbours with the same mix still differ in style;
  - `T.neg`: a modular key on a civic lot must fail.

## 4. The pieces: what exists, what is missing, per culture

### 4.1 Xanadu lay (`XMOD`)

| Kind | Exists | Missing (new) |
|---|---|---|
| Frames | `block`, `roofcourt`, `row`, `ell` | (no `court` frame: the haveli stays the fixed `xa_rich_d`, kept distinct on purpose); **`terrace`** (a downhill storey under the street storey, the house stepping with `lot.drop`: the hillside Tibetan look, and the basements of core/city's `hillside` strategy); **`arcade`** (a shop row whose ground storey is a continuous pointed arcade across the party walls); **`stilt`/`ghat`** (the lake towns' boat-store ground storey); **`hut`** (8x10 m, one storey, the poorest farm house); **`rowend`** (a row's corner house with two street faces) |
| Window / bay | win, tib, tibShut, slit, jali, niche, blank; jharokha, cumba, rabsel, balcony | a **twin jharokha** over two bays (in the plan, not built); **tiled spandrel** over an arch (Persian) |
| Door | door, double, iwan, portico, shop | **arcade bay** (for the `arcade` frame); **byre door** (a wide low door into a stable) |
| Roof / top | parapet, stepped, eave, banded, fodder; chhatri, pavilion, badgir, flags, stairhut, smokepot | **prayer-wheel niche** on the parapet; **small dome** (turquoise, rich only: the Persian accent) |
| Awning | cloth, hood, mat | none: the kit's own awnings (the owner, 2026-12-07); a library cloth set for them (PROPOSALS P9) |
| Wall / storey | battered wash, earth, stone; string course, band | **timber upper storey** (Turkish *hımış* infill over a masonry ground: a wall part per storey) |
| Yard (new slot) | none | **`yard.<n>`**: trade dress by the lot's trade (net racks, dye vats, kiln, hives, drying frames, threshing floor, glyptodont stall, mani wall, garden rill). The trade comes from the sim's census through `XA_TRADES`; every stored good is bounded by its containers (CARGO.md) |
| Palette | wash, earth, stone; `XPAL` trims | none. The cholet paint stays on the fixed `_palopo` and `xa_andean_*` houses, so they stay distinct; the spoke colours are Qiblai's |
| Interior | `H.interior` by wealth; shop; balconies; roof hut | rooms for **`yard`** trades (a workshop room behind a trade yard, so 03's workers have a work place); the **roof court walked** (an M4 debt) |

### 4.2 Qiblai (`QMOD`)

**Exists:** Q-M0 to Q-M3 (the kit's plan).

**Missing:**
- a `rowend` corner frame;
- the spoke colour taken from the lot's Order's quarter (Qiblai's canon; each house draws the rest of its style);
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
| **MC0** | The shared layer (section 3): `88rc-xa-mod-city.js` (dims, the 25 % fixed pick with `distinct` weights, the district mix, the seed-to-menu mapping), the mix weights in XMOD's `frameOf`/`styleOf`/`fill`, house and room ids | none (source and tests only) | `test-modhouse.js`, `test-modular.js` (digest unchanged without a mix), new `test-modular-city.js` with its `T.neg`s; the `distinct` list shown to the owner once |
| **MC1** | New XMOD frames `terrace`, `rowend`, `hut`, and the 10 m small poor lot | `xanadu-modular.html`, the kit sheet | `test-modular*.js` over 10,000 seeds a wealth (rules, reach, residence); `test-modular-draw.js` headless; sheet `verify.py --assert` on a GPU lane; caps hold hollow |
| **MC2** | The `yard` slot and its trade dress, with workshop rooms; the `stilt`/`ghat` and `arcade` frames | the same | as MC1, plus each yard's stock bounded by its containers (`cargo_amounts.json`); every trade in `XA_TRADES` that has a yard has its dress |
| **MC3** | **Pilot: the lake towns, built small.** Modular keys in `XL.HOUSES`/`classes`, lot seeds and menu entries in the town's plan code, the trade as the `place` input, small lots and tight lanes (section 2.2) | the 20 `settlements/xanadu-lake` pages; the regions' town bakes via `core/world/bake_towns.py` | `node settlements/xanadu-lake/tests/test-xl-towns.js` and `test-xl-site.js`; `verify.py --assert` on three towns (one per size), then all 20 in the queue; the residence audit holds the town's population in beds; every lot inside the town's drawn radius (half the gap to the next town); `export_godot_lake_towns.js` writes `key` and `v` per lot |
| **MC4** | **Qiblai (Q-M4).** Lot seeds in its plan code, `qb_mod_*` classes, the spoke colour by quarter, the `buildingMix` third of Xanadu houses (the first city use of `pickBuildingKit`) | `qiblai.html`, Qiblai's ring in `xanadu-oidong-highrift` | Qiblai's `verify.py --assert` city invariants and `QB_streetAudit`; `node core/city/test-city.js` |
| **MC5** | **The province towns:** Phēr, Thalaba, Kirstabal, Ōpal-Phōrḍ, Gihon (outside the forbidden city), Lāitwāl's Xanadu quarter; Xanadu registered as a donor | those pages; `xanadu-north-shore`, `xanadu-lake-shore` | each town's `verify.py --assert`; no lot overlap or street encroachment (`TUNE.exact`); `check_assembly` |
| **MC6** | **Scrap towns:** XSMOD `row` and `yard`; Strongbow's foot and (once its design is settled) Theodiga on `xa_scrap_mod_*` | `kits/ancients` `strongbow-today`, `theodiga-today` | their `verify.py --assert`; `KRUINS` unaffected; the XAK digest test |
| **MC7** | **Villages:** core/hamlet's `xanadu` row with modular entries and the `farm` style; `XAK` modular by default with core/rand | every page that takes core/hamlet's xanadu row or `XAK` (Longsong, kits/construction, the regions) | `node core/hamlet/test-hamlet.js` and `test-hamlet-xanadu-row.js`; the reached pages' `verify.py --assert`; this is a wide change, so it rides with an all-builds rebuild |
| **MC8** | **Erehwon, Godot-native**, inside the grand-capital plan's E3 (section 2.1): `lay_erewhon.js` picks fixed or modular per lot from the district mixes and writes `key` and the menu entry `v`; the capital's larger menu (48 a wealth) | `godot/data/erewhon/erewhon-laid.json` (git-ignored, regenerated); the Erehwon kit pack; no page | a node test of `lay_erewhon.js` (every modular lot's record passes its rules on its lot; the 25 % fixed share; no overlap); headless Godot: the city mounts, every modular house's street door opens and its rooms are free; E4's five viewpoint shots |
| **MC9** | **Godot: the seed menu** (M5; the owner, 2026-12-07): a menu of seeds per wealth (`xa_mod_<wealth>#0..23`, the same for XSMOD and QMOD; 48 for Erehwon) packed as protos with `userData.rooms`/`userData.walk` in the proto meta; towns write the menu entry `v` per lot, so Godot draws exactly the page's house | kit packs (`tools/kit_pack.py`), `xanadu_lake_town.gd` first | headless Godot test: every lake town mounts, every modular house's street door opens and its rooms are free (`xa_rooms.gd`); `xanadu_open_test.gd` unchanged |

**Stages MC-1 to MC2, as built (2026-12-07, branch `claude/xanadu-modular-plan-982fd6`).**
- **MC-1:** `xanadu-modular.html` rebuilt and verified with its interiors on the arc lane.
- **MC0:** `kits/xanadu/extra/88rc-xa-mod-city.js` (`XMODCITY`: `lotSeed`, `lotPick`, `dims`, `houseId`, `house`, `check`, `DISTINCT`) and `kits/xanadu/tests/test-modular-city.js` (the 30,000-record digest pinned, the 25 % share, the distinct order, a district's frame and part factors, the menu seeds, every option under the rules, three `T.neg`s). XMOD takes the town's options as `o.frame`, `o.mix` (`{frame, part}` factors), `o.trade` and `o.small`; a record with none is unchanged. 88rc is read in place by the tests and goes on a page with the first town that uses it (MC3): the modular page carries no town.
- **MC1:** the frames `terrace` (a storey stepping back over the one below on each floor, depth only, so the stairs run up a shared side wall), `rowend` (a party wall to the west), `hut` (one storey, two bays), and the small poor lot (10 x 10, `o.small`).
- **MC2:** the `yard` slots behind the house (`yard.<n>`, from the trade's table `XMOD.TRADES`: fisher, dyer, weaver, potter, beekeeper, farmer, herder, gardener, silk, devout), a back door `B.0.0` onto the yard (on a ground big enough to keep the planner's stair clear of it; a small house reaches its yard by the side passage), a workshop room on the ground for the trades that work indoors, a byre door in an ell's wing for farmers and herders; the frames `ghat` (a boat store under the home) and `arcade` (a shop row behind a pointed arcade). The sheet shows one row of each (`targets/modular/89z-rows.js`).
- **Not done in MC2:** the yards hold no goods yet, so no `cargo_amounts.json` entries (the vats, hives and kiln are drawn empty: a town that stocks them declares them); the trades are XMOD's own table, not mapped from Xanadu's `XA_TRADES` (MC3 maps the lake towns' trades on to it).
- **Found on the way:** `test-modular-draw.js` never measured the drawn triangles (it read the record off the wrong group). It does now, and the record's estimates run up to 1.4 x low against the drawn count (`kits/xanadu/KNOWN_ISSUES.md`, "Modular estimates").

**MC9's first half, as built (2026-12-07, the same branch).**
- **The pack:** `tools/kit_pack.py`'s `xanadu` kit takes `mod_variants: 24`, so `--export-glb xanadu` packs `xa_mod_<wealth>#0..23`
  hollow beside the other pieces. The Erewhon pack (`godot/data/erewhon/kits/xanadu.glb`) is re-exported with its 70 keys plus the menu.
- **The rooms:** `tools/kit_rooms.py --xa-mod 24` writes each entry's rooms and walk records under `xa_mod_<wealth>#<v>`, from
  the record 88r draws for `(key, v)`. `XaRooms.item(key, v)` finds them, and `XaFurnish.wealth_of` already reads the wealth
  from the key.
- **The test:** `godot/tests/xa_furnish_test.gd` checks every entry is walkable, furnished and has beds.
- **Still open, for MC3:** a menu entry is the default record: no context frame, trade or mix. A town lot that asks for
  `frame`, `trade` or `small` draws a record the menu does not hold. Before MC3 writes such lots for Godot, the menu needs
  entries keyed by option as well (`xa_mod_<wealth>~<frame|trade>#v`; the record's key hash already includes the trade and
  `small`), or Godot takes the nearest default entry and says so.

**MC3, as built (2026-12-08, Xanadu sphere 02, branch `claude/xs02-settlements-8fe870`).** `settlements/xanadu-lake/README.md`,
"The modular houses and the lake's temples", has the detail.
- The pools take the modular defs at 75 % of each wealth (`XL.FIXED` 0.25). The fixed-or-modular choice is core/city's pool draw,
  not `lotPick`'s lot-seed draw, because a fixed house needs its lot cut for it; the measured fixed share is 23-26 % a town.
- Built small: the poor's 10 m lot for every poor house, the middle's 16, the rich's 22. The poor weight takes 0.6 so the small lot
  does not crowd the middling out (the towns' wealth stays within 0.12 of each spec).
- Each modular lot: `lotPick` with the town's options (small; `block`, or `ghat` on a harbour's shore row; middle `block`/`ell`: the lots stand apart, so no party-walled `row`;
  the trade's yard on half the poor and middling), the menu entry written as `gkey` and `v`. `XMODCITY.lotPick` takes the menu
  json now (`menuTag`, `approx`), which closes MC9's "still open".
- `kits/xanadu/mod-menu.json` filled from the towns (`settlements/xanadu-lake/tools/lake_mod_menu.js`): 34 option sets, 272 protos.
- The lake's eight temples placed (`XL.temples`): saffron at Qōqō, gold at Ōlḍ-Thalaba, green at Ṭī-Ṭeras, white at Saphran,
  turquoise at Boṭ-Yārḍ, crimson at Qorī, blue at Phīsh-Mārkiṭ, violet at Hāibh. Two temples took the chapel's plan where the
  slope's rows stand too close for the 57 m temple (Boṭ-Yārḍ, Ṭī-Ṭeras).
- Godot: `export_godot_lake_towns.js` writes the page's lots, ground and ways; the scene drapes the ways in packed earth; `xanadu_lake_town.gd` draws them from the lake pack.
  **Open:** the temples in Godot are `xa_temple_<tier>#<the Order's spoke>` without the Order's dress (the temple menu by Order
  is MC9's second half); the houses' colliders are still boxes (the rooms, `xa_rooms.gd`, come with the furnishing).

**The temples (section 2.7) ride with the stages:**
- **MC3** adds `XMODCITY.lakeTemples` and its test:
  - the eight Orders once a lake;
  - none in neighbouring towns where the lake allows;
  - the same assignment build after build;
  - a `T.neg` for a lake with an Order missing or twice.

  It also places Erehwon's lake's eight temples.
- **MC5** places Lāitwāl's lake's eight.
- **MC7** places the lower lake's eight (its villages are core/hamlet's).
- **MC8** places Erehwon's eight, one an Order by district.
- **MC9** packs the temple menu beside the houses'.

MC3 needs only MC0. MC1 and MC2 can run in parallel with MC3 because the lake towns start on the existing frames. MC4 and MC5 can run side by side once MC3 lands. MC9 can start after MC3. MC8 needs MC9 and the grand-capital plan's E1-E2.

A native Godot drawer for every record (`KBuild`; it was MC10) is not planned: the owner chose the seed menu (2026-12-07). It stays a proposal (`core/modhouse/PROPOSALS.md` P7) for the player settlement builder.

## 6. Godot and the sphere

- **The seed menu** (MC9; the owner, 2026-12-07) keeps D10 as it stands: towns and kit packs as exported places.
  - The lake towns' host and 02's mount read `key` and the menu entry `v` per lot from the laid json.
  - Towns meant for Godot pick their lots' houses from the menu, so the page and Godot draw the same house.
  - Variety comes from the menu's size (24 a wealth, 48 for Erehwon), the frames, the fixed share and the district mixes. If a town's shots show repeats, the menu grows (about 0.7 MB of git-ignored glb a proto).
- **No native drawer.** Godot drawing every record (`KBuild`) is not planned; it stays PROPOSALS P7.
- **Scale.**
  - Buildings stay real size.
  - Lots and frames are real metres; the 1:30 compression is the ground's, not the houses'.
  - Lake towns are built small to fit their valley mouths (section 2.2). A town that still does not fit is reported to the owner.
- **Floating origin and keys.** Godot-side code uses 01's `rebased(delta)` and 06's `drawn_height_at`, and keys on the town table's ids. This plan writes no Godot file before MC9.

## 7. What is kept and what is retired, in one list

**Kept:**
- every landmark, civic, works, guild, temple, fort, monastery and citadel piece;
- the nine fixed house defs and `extra/88m` (`xa_poor_d`, `xa_mid_d`, `xa_rich_d`) as the fixed share (25 %) and named houses, weighted to the most distinct (section 3, item 3);
- `xa_andean_*`, `xa_house_turk_*` and the `_palopo` twins, favoured in the fixed share;
- every core/city town plan (only the pick changes);
- core/hamlet's row;
- the lake towns' per-town PLANs;
- Erehwon's page (`dist/erewhon.html`) as it is: its future is 02's or the master's.

**Retired, each in its stage:**
- the fixed-only street pools of `lay_erewhon.js` (MC8);
- the `_badgir` twins from the street pools of towns whose mix weights the `badgir` top up (MC5); they stay as defs;
- the `qb_street_*` hand rows from city streets, which stay as sheet regression rows (MC4).

## 8. Questions

The first draft's seven questions are answered (the owner, 2026-12-07; the top of this file). One is left, for the owner's look, not a decision now: the `distinct` table (section 3, item 3, as built in `88rc`), which fixed defs get the low weight.
