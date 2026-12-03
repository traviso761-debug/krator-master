# South Rim Warm Benches, Western Raider Pueblo & Cliff People — Scope (`openworld/SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md`)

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

1. **`Wildcat`** (`px 427, 1453`, `+3,427 m`, ~400 souls) — eastern anchor, raids the Ice-cutters' road & Dalab trains; now backed by **Sunstep Bench (`482, 1474`)** to its east.
2. **`Skalphorn`** (`px 405, 1471`, `+3,520 m`, ~650 souls) — central Kopa-Rim raider pueblo overlooking the Hall of Heroes neck.
3. **`Kraghoul` (*Crag-Hold*, NEW)** (`px 372, 1514`, **`+2,450 m`** on the SW labyrinth-rim saddle, **~500 souls**):
   - **Position**: `66 km` WSW of `Skalphorn`, `115 km` WSW of `Wildcat`, and `128 km` E of Kimr `K2 Tawn Shwfl (308, 1514, +1,815 m)`.
   - **Role & Culture**: Mixed Fellgang–Kimr scrap-and-basalt tiered pueblo built around a fortified notch guarding the southern bypass between the Labyrinth and the SW Rim. More Kimr-leaning in blood and megafauna-hunting gear than Wildcat, but fiercely independent of the Hall of Heroes' elders.
   - **Economy & Raids**: Raids Kimr winter-herd trails toward `K2`, collects obsidian & pelts from the SW Labyrinth edge, and runs seasonal droves down to **Sunstep Bench (`482, 1474`)** for winter grain and `melinbru` (melon beer).
   - **Kit / Godot Reuse**: Built on the existing `kits/tungang` Fellgang pueblo + `godot/kimr/km_arch.gd` raised stone-plinth hybrid (`fg-wc-greathouse` + `km_clan_house` / `km_tusk_pen`).

---

## 3. South Rim Cliff People — True Cliff Towns on the South Rim Wall

*(Working ethnonym: **The Wall-Folk / Sillers** — placeholder until the owner assigns their canonical name & tongue.)*

### 3.1 Core Concept & Ecological Niche
- **Where they live**: **True vertical cliff towns** built inside huge wind-cut alcoves, recessed bedding-plane galleries, and cantilevered timber-and-stone shelves cut into the **sheer South Rim wall** at **`+1,350 m to +2,450 m`**, directly **above** the two new South Rim warm benches (`Draco-Wall Bench` and `Gila-Wall Bench`) and **below** the airless `+5,500..+12,000 m` southern rim wall.
- **Why they live in the cliff**:
  - **Below (`-2,400..-1,500 m`)**: Hostile Lizardman towns (`Draco`, `Gila`, `Skink`) and `2.0+ atm` hypertropic heat.
  - **Above (`+3,500..+6,000 m`)**: Fellgang raiders, freezing katabatic gales, and thin air.
  - **On the sheer wall (`+1,350..+2,450 m`)**: Temperate air (`~1.0–1.15 atm`), abundant glacial meltwater seeps trickling down vertical rock fissures into rock-cut cisterns, and **near-total impregnability** — every approach from the warm benches below narrows to retractable counterweight basket-hoists (`KratorCliffLift` rope-winch variant) and switchback rock-cut chimney stairs that a handful of slingers or crossbowmen can seal.
- **Daily vertical rhythm**: Farmers, herders, and orchardists descend at dawn to the two Benchhold-sized warm benches (`+750..+1,150 m`) to work terraced barley, figs, mountain olives, and goat-pens, then hoist harvests and people back up into the cliff alcoves before dusk (or during Lizardman floor-raids).

### 3.2 Settlement Network (~6,500–8,000 Total Souls)

| ID | Working Name | `px` | Elev (m) | Pop (est.) | Form & Function |
|---|---|---|---|---:|---|
| **`st_cliff_cleft`** | **Cleft-Town** *(Western Wall-Hold)* | `524, 1554` | `+1,680 m` | `1,100` | Narrow vertical fissure-town facing `Cthonos (526, 1503)` across the western chasm; trades meltwater, dried figs, and cliff-rope with Cthonos smugglers and Sunstep Bench (`482, 1474`). |
| **`st_cliff_alcove_w`** | **High-Eave** *(Draco-Wall Main Cliff City)* | `568, 1572` | `+1,720 m` | `2,200` | **Western capital**: 6-tier Mesa-Verde / Bandiagara-style alcove city recessed 40 m into a sweeping 450 m basalt overhang directly above **Draco-Wall Bench (`568, 1564`)**, linked by 3 heavy counterweight timber basket-hoists and a carved zig-zag mule stair. |
| **`st_cliff_tubes`** | **Vent-Gallery** *(Tubes Overlook)* | `612, 1568` | `+1,540 m` | `750` | Watch-gallery & signal-roost clinging to the wall above `The Tubes (608, 1547)` (`LEY-5` / Rift-Line cavern mouth); monitors Lizardman movement and salvages brass/wire from the ruined bore-lip. |
| **`st_cliff_alcove_e`** | **Sun-Shelf / Great Gallery** *(Gila-Wall Main Cliff City)* | `674, 1602` | `+1,650 m` | `2,600` | **Eastern capital**: twin-tier hanging-monastery & cliff-palace complex with cantilevered cedar balconies, painted mineral-ochre clan stripes, and deep rock-cut cistern vaults directly overlooking **Gila-Wall Bench (`672, 1592`)**. |
| **`st_cliff_pile_watch`** | **Spire-Ledge** *(East Trade Gallery)* | `708, 1594` | `+1,380 m` | `900` | Easternmost cliff-market & hoist-station on the guarded cliff-road to `Iguana (713, 1569)` and `The Pile / Loj Nahn (720, 1567)`; primary trade interface with the Tungangs of The Pile's upper warrens. |

### 3.3 Architecture, Materials & Godot Build Plan
- **Architectural grammar** *(distinct from Xanadu domes, Kimr raised pueblos, and Tungang arcology warrens)*:
  - **Recessed alcove masonry**: 2–5 story stacked dry-laid/mortared cliff-stone & pale ochre-plastered rooms built flush against natural concave rock ceilings (no freestanding pitched roofs inside alcoves; flat parapet terraces with trapdoor ladders between tiers).
  - **Cantilevered timber galleries**: Heavy cedar/pine corbel beams socketed straight into drilled cliff-face holes, carrying plank walkways, drying racks, and painted wooden lattice screens out over the sheer drop.
  - **Vertical infrastructure**: Counterweight basket-hoists & timber A-frame derricks (`KratorCliffLift` rope/timber preset — zero trimesh, carries `CharacterBody3D` walker vertically between bench and alcove!), rock-cut switchback stairs with stone parapet walls, and gravity-fed stone aqueduct channels tapping wall-seep waterfalls into vaulted cisterns.
  - **Visual signature**: Warm terracotta/ochre limewash bands and dark-basalt lintels contrasting against the cold blue-grey South Rim cliff wall; fluttering vertical prayer/wind-streamers and hanging clay bee-hives (cliff apiaries) under the eaves.
- **Reused Godot systems**:
  - `godot/krator/cliff_lift.gd` (`KratorCliffLift`) for bench-to-cliff-town vertical hoists.
  - `godot/xanadu/xa_interior_builder.gd` / `KBuild` volumetric-only colliders (`0` trimesh) for walkable alcove interiors, rock-cut cistern halls, and cantilevered galleries.
  - `godot/krator/kmegalith.gd` for any South Rim wall wayside eye-stones (`LEY-4` / `LEY-5` sightlines across the Rift).
- **Net-new assets owed (if promoted to full kit)**:
  - `kits/south-rim-cliff/` (new modular kit: alcove-box tiers, cantilevered corbel galleries, rope-hoist crane headframes, rock-cut stair flights, hanging apiary cylinders, painted ochre-plaster + drilled-basalt PBR materials).
  - 2–3 new tileable material prompts in `core/materials/PROMPTS-NEEDED.md` (`wall.cliff.ochre_plaster`, `rock.southrim.stratified_basalt`, `wood.cliff.weathered_cedar_corbel`).

### 3.4 Economy, Trade & Regional Couplings (`SOUTH_JOIN`)
- **Exports**: Terrace barley & dried figs (from the two warm benches), wild cliff-honey & beeswax, mineral ochre/cobalt pigments mined from wall strata, braided hemp/sinew cliff-rope, and high-altitude swift/falcon feathers.
- **Imports**: Iron tools, bronze cables/pulleys, and salvage fittings from **The Pile (`Loj Nahn`)** & **Cthonos** smugglers; salt & pelts from the western rim.
- **Diplomacy**:
  - **Lizardmen (`Draco`, `Gila`, `Skink`)**: Cold hostility / zero open floor-trade; Lizardman raids occasionally probe the warm benches (`bench_srim_west` / `bench_srim_east`), triggering bell-and-horn alarms and rapid rope-hoist retreats up the cliff wall.
  - **The Pile (`Loj Nahn` Tungangs)**: Pragmatic trade partners via `Spire-Ledge (708, 1594)` — Tungangs supply pulleys, wire, and metal hardware in exchange for fresh bench produce, honey, and clean glacial water.
  - **Fellgangs (`Wildcat`, `Skalphorn`, `Kraghoul`) & `Sunstep Bench`**: Cautious bartering across the western chasm (`Cleft-Town` ↔ `Cthonos` ↔ `Sunstep Bench`); cliff walls make Fellgang raiding impractical, keeping relations wary but non-existential.

---

## 4. Open Decisions for Owner
1. **Canonical name & language family** for the South Rim Cliff People (distinct isolate, or distant mountain-refugee cousin of Tungang / Dalab / Xanadui?).
2. **Scale Model `5.1` bake**: Ready to run `edit_545_south_rim_benches.py` to carve `bench_wildcat_east (482, 1474)`, `bench_srim_west (568, 1564)`, and `bench_srim_east (672, 1592)` into `h.png` and register `st_kraghoul` + the 5 cliff towns in `60-settlements.js` whenever you want the map updated.
3. **Hero vertical slice**: Recommend **`High-Eave (568, 1572)` + `Draco-Wall Bench (568, 1564)`** as the flagship playable Godot cliff-town scene (showcasing a live bench-to-alcove `KratorCliffLift` rope-hoist ascent and multi-tier cantilevered cliff galleries overlooking the Rift).
