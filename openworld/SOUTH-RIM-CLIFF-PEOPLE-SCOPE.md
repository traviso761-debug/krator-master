# South Rim Warm Benches, Western Raider Pueblo & the Warden Tribe — Scope (`openworld/SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md`)

Published `2026-12-02` on Scale Model `5.1` (`1 px = 2.0 km`). Pairs with `core/region/WEST-RIFT-SCOPE.md`, `openworld/LEY-LINES-SCOPE.md`, and the Benchhold / Chimes Shelf model (`px 476, 1389`, `+932 m`, `~32 × 20 km`).

---

## 1. Three New Benchhold-Sized Lower / Warmer Benches (`~32–36 × 18–22 km`)

Benchhold (`px 476, 1389`, `+932 m`) succeeds because a ~16–20 px (`32–40 km`) wide × ~8–10 px (`16–20 km`) deep temperate shelf sits at **`+400 m to +1,180 m`** (`~1.1–1.25 atm`, mild winters, frost-free lower lip) perched right above the `-1,700..-2,400 m` Rift floor and sheltered behind a `+3,500..+6,000 m` wall.

Below are **three matching Benchhold-sized warm benches** carved cleanly into existing topographic shoulders on Scale Model `5.1`:

| ID | Working Name | Location & `px` Center | Footprint (`px` / `km`) | Current Elev → Target Bench Elev | Climate & Strategic Role |
|---|---|---|---|---|---|
| **`bench_wildcat_east`** | **Sunstep Bench** *(Wildcat Tableland SE)* | SE flank of the tableland east of `Wildcat (427, 1453)` & WNW of `Cthonos (526, 1503)`: **`px (482, 1474)`** | `18 × 10 px` (`36 × 20 km`, `x 472..492, y 1468..1482`) | `+3,400..+4,480 m` → **`+780..+1,180 m`** (sloping SE toward the fjord lip) | Warm south-facing sun-shelf sheltered from high-rim winds by the `+4,300 m` tableland behind it. Serves as the Fellgang–Kimr raiders' winter-pasture, orchard/barley terrace, and fjord-overlook staging bench (`118 km` ESE of Wildcat, `105 km` WNW of Cthonos). |
| **`bench_srim_west`** | **Draco-Wall Bench** *(South Rim West)* | South Rim wall directly S of `Draco (584, 1523)` & W of `The Tubes (608, 1547)`: **`px (568, 1564)`** | `16 × 10 px` (`32 × 20 km`, `x 558..578, y 1558..1570`) | `-512..+2,432 m` steep scarp → **`+800..+1,150 m`** stepped terrace | Warm agricultural apron directly beneath the sheer `+5,800 m` South Rim wall, watered by meltwater cascades from the wall glaciers above. Primary daytime terrace-farms & fig/barley bench for the western South Rim cliff towns. |
| **`bench_srim_east`** | **Gila-Wall Bench** *(South Rim East)* | South Rim wall S of `Gila (653, 1485)` / `Skink (691, 1521)` & SW of `Iguana (713, 1569)` / `The Pile (720, 1567)`: **`px (672, 1592)`** | `18 × 10 px` (`36 × 20 km`, `x 660..686, y 1586..1600`) | `+362..+2,180 m` shoulder → **`+750..+1,120 m`** stepped terrace | Broadest warm South Rim shelf, leveraging the existing natural shoulder at `(660..700, 1588..1600)`. Supports terraced orchards, cliff-people market yard, and a guarded mule/cable trail east to `Iguana` & `The Pile (Loj Nahn)`. |

### Scale Model `5.1` Carve Specification (`edit_545_south_rim_benches.py`, ready to apply on owner approval)
- For each bench, blend an oriented superellipse plateau (`r_x = 8..9 px`, `r_y = 4.5..5 px`, smoothstep rim feather `2.5 px`) onto `h.png` targeting `+950 m ± 180 m` (with a gentle `~1.5%` tilt toward the Rift drop for drainage, and a crisp sheer riser along the back wall so the cliff overhang above stays vertical).
- Update `t.jpg` / `c.png` / `p.png` locally (temperate `Cfb`/`Csa` warmth band `+8..+10 °C` warmer than the surrounding `+3,500 m` rim, fed by orographic wall-seep snowmelt).

---

## 2. New Western Raider Pueblo — *Kraghoul* (`st_kraghoul`, `px 372, 1514`)

Completes a **three-pueblo western Fellgang–Kimr raider arc** bridging `Wildcat` and `Skalphorn` across the southern flank of the Kimr Labyrinth:

1. **`Wildcat`** (`px 427, 1453`, `+3,427 m`, ~1,145 souls) — eastern anchor, raids the Ice-cutters' road & Dalab trains; now backed by **Sunstep Bench (`482, 1474`)** to its east.
2. **`Skalphorn`** (`px 405, 1471`, `+3,520 m`, ~650 souls) — central Kopa-Rim raider pueblo overlooking the Hall of Heroes neck.
3. **`Kraghoul` (*Crag-Hold*, NEW)** (`px 372, 1514`, **`+2,450 m`** on the SW labyrinth-rim saddle, **~500 souls**):
   - **Position**: `66 km` WSW of `Skalphorn`, `115 km` WSW of `Wildcat`, and `128 km` E of Kimr `K2 Tawn Shwfl (308, 1514, +1,815 m)`.
   - **Role & Culture**: Mixed Fellgang–Kimr scrap-and-basalt tiered pueblo built around a fortified notch guarding the southern bypass between the Labyrinth and the SW Rim. More Kimr-leaning in blood and megafauna-hunting gear than Wildcat, but fiercely independent of the Hall of Heroes' elders.
   - **Dalab Refugees & Giants**: Like `Wildcat` and `Skalphorn`, the western raider tribes are known to **accept Dalab refugees** fleeing Nulab's frontier or Genepriest servitude — **including the occasional Giant** (`mpfb_giant`), who often serves as a famed gate-breaker, forge-hammerer, or war-leader at the pueblo's fire.
   - **Economy & Raids**: Raids Kimr winter-herd trails toward `K2`, collects obsidian & pelts from the SW Labyrinth edge, and runs seasonal droves down to **Sunstep Bench (`482, 1474`)** for winter grain and `melinbru` (melon beer).
   - **Kit / Godot Reuse**: Built on the existing `kits/tungang` Fellgang pueblo + `godot/kimr/km_arch.gd` raised stone-plinth hybrid (`fg-wc-greathouse` + `km_clan_house` / `km_tusk_pen`), with `mpfb_giant` refugee characters in the raider crowd roster.

---

## 3. The Warden Tribe — South Rim Cliff Towns

### 3.1 Identity, Lineage & Multi-Bench Bridging Niche
- **Canonical identity**: **The Warden Tribe**, descended from the **Hall of Heroes** (`px 376.5, 1473.5`). An eastward-migrating offshoot of the Hall's ancient keepers who settled the stepped South Rim wall, carrying their circular kiva heritage and ancestor-warding traditions into vertical cliff-bridging cities.
- **Civic Heroism & Hall of Heroes Link**: Like Wildcat's Kimr half, the Warden Tribe **still sends its honored heroes back west to the Hall of Heroes (`376.5, 1473.5`)**, but Warden heroism is **civic rather than martial** — master cliff-bridge and hoist builders, cistern-engineers who tapped new spring lines, landslide/storm rescuers, and peace-brokers who kept the bench markets fed are the ones borne back across the western chasm to be enshrined at the Hall.
- **Where they live**: **True vertical cliff towns** built directly into the **sheer risers bridging 2–3 stacked narrow benches** along the South Rim wall (`~+750 m` to `+2,050 m`), above the `-2,400 m` Rift floor and below the `+5,500..+12,000 m` polar wall.
- **Why they build on the cliff face (convenience, land economy & water — not defense alone)**:
  - **Every flat meter stays arable**: The South Rim's stepped strata form **stacked narrow benches** at multiple elevations — a **lower warm bench** (`+750..+1,050 m`) for figs, olives, and terraced barley; a **mid-wall bench** (`+1,250..+1,500 m`) at the bedding-plane spring-seep line for gardens and trade yards; and an **upper cool bench** (`+1,700..+2,050 m`) for goat/sheep pasture, timber, and the lateral rim-road. Putting houses on flat soil wastes precious farmland, so settlements grow directly on the vertical rock risers **bridging the benches**.
  - **Vertical convenience**: A cliff-bridging town turns an arduous switchback climb between benches into an integrated civic spine — stair-streets, terraced markets, workshops, and counterweight basket-hoists (`KratorCliffLift`) run straight up the town's vertical face, linking the lower warm farms, mid-wall springs, and upper pastures on the shortest vertical axis.
  - **Thermal mass & gravity water**: Rock-backed cliff masonry moderates diurnal temperature swings, taps bedding-plane meltwater seeps directly into tiered cisterns, and *incidentally* provides strong natural security against floor-raids or upland bandits without defense being the sole reason people live there.
- **Daily vertical rhythm**: Households move freely up and down the town's bridged tiers — tending lower-bench orchards and grain terraces, trading and milling on the mid-bench market galleries, and herding or quarrying on the upper cool shelf — using the cliff-face stairs and hoists as everyday streets.

### 3.2 Settlement Network (~6,500–8,000 Total Souls)

| ID | Working Name | `px` | Elev Band (m) | Pop (est.) | Multi-Bench Bridging Form & Function |
|---|---|---|---|---:|---|
| **`st_cliff_cleft`** | **Cleft-Town** *(Western Wall-Bridge)* | `524, 1556` | `+1,250..+1,720 m` | `1,100` | Vertical fissure-town (`+1,684 m` pin) bridging two narrow mid/upper benches facing `Cthonos (526, 1503)`; trades meltwater, dried figs, and cliff-rope with Cthonos and Sunstep Bench (`482, 1474`). |
| **`st_cliff_alcove_w`** | **High-Eave** *(Draco-Wall Cliff City)* | `568, 1572` | `+950..+1,750 m` | `2,200` | **Western capital**: 6-tier cliff-face city & recessed basalt-overhang galleries bridging **Draco-Wall Bench (`568, 1564`, `+950 m`)** up to a narrow mid-wall spring-bench (`+1,460 m`) and upper pasture ledge (`+1,750 m`) via stair-streets and 3 counterweight timber hoists. |
| **`st_cliff_tubes`** | **Vent-Gallery** *(Tubes Overlook)* | `612, 1584` | `+1,180..+1,580 m` | `750` | Compact 2-bench stair-town & signal-gallery (`+1,255 m` pin) bridging a narrow spring shelf above `The Tubes (608, 1547)` (`LEY-5` bore-lip) to the upper lateral cliff-road. |
| **`st_cliff_alcove_e`** | **Sun-Shelf / Great Gallery** *(Gila-Wall Cliff City)* | `674, 1602` | `+920..+1,720 m` | `2,600` | **Eastern capital**: sweeping multi-tier cliff town & cantilevered cedar market-galleries bridging **Gila-Wall Bench (`672, 1592`, `+920 m`)** across a mid-wall cistern bench (`+1,440 m`) up to the `+1,720 m` ridge terrace; painted ochre-roofed 8-sided platforms. |
| **`st_cliff_pile_watch`** | **Spire-Ledge** *(East Trade Gallery)* | `708, 1598` | `+1,050..+1,640 m` | `900` | Easternmost bench-bridging market & hoist-station (`+1,639 m` pin) linking the South Rim cliff-road down to `Iguana (713, 1569)` and `The Pile / Loj Nahn (720, 1567)`. |

### 3.3 Architecture, Materials & Godot Build Plan
- **Architectural grammar** *(distinct three-way synthesis locked by owner reference board)*:
  1. **Indian rock-cut cave & chaitya facades** *(Ajanta / Bhaja / Karle feel)*: Deep pointed/horseshoe *chaitya* arch portals cut straight into the cliff riser, flanked by carved sandstone balcony friezes with miniature blind-arch (`gavaksa`) galleries and pillared cave-hall thresholds leading into cool interior rock chambers.
  2. **Southwestern / Mesa Verde cliff-pueblo dwellings + Hall-of-Heroes circular kivas**: Stacked warm ochre-sandstone masonry rooms and **circular kiva drums** (directly echoing their **Hall of Heroes / Kimr** ancestry via `godot/kimr/km_arch.gd` `round_kiva`) tucked beneath sweeping stratified overhangs, stepped so lower terrace roofs serve as walkways for the tier above.
  3. **Signature Warden Ochre-Roofed Octagonal (8-Sided) Covered Platforms**: The tribe's unmistakable civic landmark — Chinese-esque **8-sided (octagonal) covered platforms** crowned with brilliant **ochre / saffron ribbed glazed-tile swept eaves**, upturned corners with verdigris/blue-green ridge finials, carved red-terracotta timber columns, double-tiered lantern cupolas, and pale carved-stone balustrades. Built on cantilevered cliff piers, bench-lip overlooks, waterfall bridgeheads, and assembly plazas as Warden watch-decks, markets, and council pavilions.
  4. **Waterfall-stepped vertical bridges & suspension walkways**: Heavy timber-stilt galleries clinging to cliff pinnacles and risers, bridged across cascades and fissures by plank suspension walkways, stone stair-streets, and counterweight basket-hoists (`KratorCliffLift` rope/timber preset — zero trimesh, carries `CharacterBody3D` walker vertically between stacked benches).
- **Local-materials realism for the 8-sided covered platforms**:
  - **Structure & aerodynamics**: Meltwater-fed South Rim conifer belts (`+750..+2,050 m`) supply straight cedar/pine trunks for the 8 columns, bracket sets, and socketed cliff corbels; stratified bench sandstone/basalt supplies plinths and balustrades. An **open-sided octagon** sheds canyon crosswinds and katabatic downdrafts far better than a broad gabled hall on a cliff edge.
  - **Two-tier ochre roofs (kiln-fuel realism)**: High-fired glazed tiles are fuel-heavy on narrow benches, so the Wardens split cleanly by tier:
    - *Civic & bridgehead 8-sided platforms* (council decks, market hubs, waterfall shrines): **Low-fire iron-ochre terracotta or wood-ash-glazed clay tiles** fired in communal brush/charcoal kilns from local yellow-ochre seep-bed clays.
    - *Cantilevered & everyday 8-sided platforms*: **Ochre-slipped cedar shingles** (split mountain cedar sealed with yellow-ochre earth slip, pine pitch, and `birch-tar`) — light on cliff piers, zero heavy kiln fuel, identical golden-ochre silhouette from afar.
  - **Colour trim**: Red-terracotta timber columns use local iron-oxide red earth + `cave-madder` / pine-resin oil stain; verdigris/blue-green ridge finials use malachite/copper-oxide-slipped ceramic ridge tiles or light hammered copper-bronze caps (from Rift copper seams / `The Pile` trade) that naturally patina bright verdigris in waterfall mist.
- **Reused Godot systems**:
  - `godot/krator/cliff_lift.gd` (`KratorCliffLift`) for bench-to-bench vertical hoists.
  - `godot/kimr/km_arch.gd` (`round_kiva`) & `godot/xanadu/xa_interior_builder.gd` / `KBuild` volumetric-only colliders (`0` trimesh) for walkable alcove rooms, rock-cut chaitya halls, kivas, and open-sided 8-sided ochre-roofed platforms.
  - `godot/krator/kmegalith.gd` for South Rim wall wayside eye-stones (`LEY-4` / `LEY-5` sightlines across the Rift).
- **Net-new assets owed (when promoted to full kit)**:
  - `kits/warden-cliff/` (new modular kit: `wd_octagonal_platform` [1- & 2-tier ochre-roofed 8-sided covered platforms], `wd_chaitya_portal` [rock-cut horseshoe arch + carved balcony frieze], `wd_alcove_pueblo` [stacked Southwestern cliff rooms], `wd_cliff_kiva` [Hall-of-Heroes circular kiva], `wd_stilt_gallery` [cantilevered timber cliff-walk], `wd_suspension_bridge`, `wd_hoist_derrick`).
  - 3 new tileable material prompts in `core/materials/PROMPTS-NEEDED.md`: `roof.warden.ochre_glazed_tile`, `wall.warden.carved_chaitya_sandstone`, `wood.warden.lacquer_cedar_eave`.

### 3.4 Stacked-Bench Local Crops (`kits/crops` Canonical Mapping)

Every crop below is verified against `kits/crops` (`CROPS.forBiome('riftrim')`, `CROPS.forBiome('labyrinth')`, and `CROPS.at(...)` for `standard`/`thin` air across the three South Rim bench bands):

| Bench Tier & Climate | Canonical Food & Orchard Crops (`CROPS` IDs) | Craft, Fibre, Dye & Fuel Couplings |
|---|---|---|
| **Lower Warm Bench** (`+750..+1,050 m`, `standard` air, warm-temperate, meltwater-irrigated — `Draco-Wall Bench`, `Gila-Wall Bench`) | **Staples**: `emmer` (*Plain emmer*), `dustmillet` (*Dustmillet*), `helix-bean` (*Helix bean*), `dust-lentil` (*Terrace lentil*), `sweet-potato`.<br>**Orchards & Oils**: `fig`, `bodhi-fig` (*Sacred fig*), `whorl-olive`, `apricot` (*Vale apricot*), `pomegranate` (*Crest pomegranate*), `persimmon` (*Frost persimmon*), `almond`, `pinyon`, `carob` (*Kiln carob*).<br>**Spice**: `saffron` (*Vale saffron*), `bench-garlic`. | **`wallhemp`** & **`rope-puff`** (heavy hoist & suspension-bridge cordage), **`mulberry`** & **`flax`** (cloth), **`cave-madder`** (terracotta-red stain/dye) & **`woad`** (teal-blue dye). |
| **Mid-Wall Spring Bench** (`+1,250..+1,500 m`, `standard` air, temperate, `humid` waterfall-mist & seep line — cliff-town civic core) | **Staples & Greens**: `redstem` (*Redstem buckwheat*), `frostoat`, `helix-bean`, `fiddlehead` (*Fiddleheads*), `tamarillo` (*Cloud tamarillo*), `cherry` (*Valley cherry*).<br>**Beverage & Cave Crops**: **`tea`** (*Mist tea*, prized cliff-mist export), **`moon-cap`** (*Moon caps* cultivated in cool rock-cut cave chambers). | **`bamboo`** (*Jade bamboo* — light cliff scaffolding, ladders, lattice screens, hoist frames), **`willow`** (woven counterweight hoist baskets), **`cedar-incense`** (*Temple-cedar incense* for chaitya shrines & 8-sided platforms), **`camphor`** & **`valley-ginseng`**. |
| **Upper Cool Bench** (`+1,700..+2,050 m`, `thin` air, `cool`, `subhumid` — summer pasture & lateral cliff-road) | **Cold Staples & Tubers**: `bistort` (*Snow bistort*), `frostroot`, `snowpotato` (*Snow potato*), `mountain-sorrel`.<br>**Nuts, Berries & Herbs**: `stonepine` (*Pine nuts*), `bilberry` (*Wall bilberry*), `serviceberry` (*Canyon serviceberry*), `snow-lotus`, `monks-sage`, `ivanchai`. | **`ichu`** (goat/sheep pasture grass), **`birch-tar`** & pine pitch (waterproofing cliff ropes, pulleys & ochre cedar shingles), **`cairn-nettle`** (hard-wearing highland cloth), **`woolly-willow`** (cold-bench basketry). |

### 3.5 Economy, Trade & Regional Couplings (`SOUTH_JOIN`)
- **Exports**: **`tea`** (*Mist tea*), **`saffron`**, dried `fig`/`apricot`/`carob`, `whorl-olive` oil, **`wallhemp`** cliff-rope, `cedar-incense`, wild cliff-honey & beeswax, mineral ochre/madder pigments, and `moon-cap` / `snow-lotus` apothecary goods.
- **Imports**: Iron tools, bronze cables/pulleys, copper-bronze finial caps, and salvage fittings from **The Pile (`Loj Nahn`)** & **Cthonos** smugglers; salt & pelts from the western rim.
- **Diplomacy**:
  - **Lizardmen (`Draco`, `Gila`, `Skink`)**: Cold hostility / zero open floor-trade; Lizardman raids occasionally probe the lower warm benches (`bench_srim_west` / `bench_srim_east`), triggering horn alarms and swift retreat up the bridged cliff risers.
  - **The Pile (`Loj Nahn` Tungangs)**: Pragmatic trade partners via `Spire-Ledge (708, 1594)` — Tungangs supply pulleys, wire, and metal hardware in exchange for `tea`, fresh bench produce, `wallhemp` rope, honey, and clean glacial water.
  - **Fellgangs (`Wildcat`, `Skalphorn`, `Kraghoul`) & `Sunstep Bench`**: Cautious bartering across the western chasm (`Cleft-Town` ↔ `Cthonos` ↔ `Sunstep Bench`); shared Hall-of-Heroes roots with the Kimr-descended westerners keep relations wary rather than existential.

---

## 4. Status & Next Steps
1. **Scale Model `5.1e45` applied (`2026-12-02`)**: `tools/scale-model/edit_545_south_rim_benches.py` carved `bench_wildcat_east` (`596 km²`, `+1,018 m`), `bench_srim_west` (`472 km²`, `+950 m`), `bench_srim_east` (`576 km²`, `+900 m`), `ledge_high_eave` (`204 km²`, `+1,490 m`), and `ledge_sun_shelf` (`204 km²`, `+1,440 m`) into `h.png` (`849` cells moved, `0` airless cells given air, `Csa`/`Cfa`/`Cfb` bench climates) and registered all 7 pins (`Kraghoul`, `Sunstep Bench`, `Cleft-Town`, `High-Eave`, `Vent-Gallery`, `Sun-Shelf`, `Spire-Ledge`) in `tools/scale-model/model/src/60-settlements.js` (`SETT_ADDED['5.1e45']`).
2. **Multi-Regional Plan integration**: Added **`High-Eave + Draco-Wall Bench`** as the **Warden Tribe Hero Vertical Slice** under Stage `R3` in `openworld/SOUTH-RIFT-MULTI-REGION-PLAN.md`.
