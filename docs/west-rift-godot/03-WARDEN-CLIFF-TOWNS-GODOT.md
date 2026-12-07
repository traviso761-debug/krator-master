# Warden Tribe South Rim Cliff Towns — Godot-Native Build Plan

**Path:** `docs/west-rift-godot/03-WARDEN-CLIFF-TOWNS-GODOT.md`  
**Parent Plan:** [00-MASTER-WEST-RIFT-GODOT-PLAN.md](./00-MASTER-WEST-RIFT-GODOT-PLAN.md)  
**Polity & Census:** `Warden Tribe` (`~7,550` souls across `5` vertical bench-bridging cliff towns + `2` carved `5.1e45` warm agricultural benches along the South Rim wall)  
**Canonical Sources:** `openworld/SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md` (§3), `openworld/SOUTH-RIFT-MULTI-REGION-PLAN.md` (Stage `R3`), `tools/scale-model/edit_545_south_rim_benches.py` (`5.1e45`), and **`kits/warden-cliff/` (`commit 985ca4956`, `2026-12-05`)**

---

## 1. Architectural Grammar & Locked `2026-12-05` Kit Rulings (`985ca4956`)

Descended from an eastward migration of the **Hall of Heroes** keepers (`376.5, 1473.5`), the Warden Tribe builds **directly on the sheer rock risers bridging 2–3 stacked narrow benches (`+750 m` to `+2,050 m`)** so every flat square metre of bench soil stays under irrigated cultivation while vertical stair-streets and counterweight hoists turn a grueling switchback climb into a single integrated civic spine.

### 1.1 Three-Grammar Synthesis & De-Sinicized Octagon Law
Per `kits/warden-cliff/README.md` (`985ca4956`, `src/44-wd-plan.js` `[G data]` + `src/47..53`), all five towns draw from the **7-piece `warden-cliff` kit** and **3 delivered Meshy PBR texture sets** (`roof.warden.ochre_glazed_tile`, `wall.warden.carved_chaitya_sandstone`, `wood.warden.lacquer_cedar_eave`):

1. **Signature `wd-octagon` (8-Sided Covered Platforms — Owner De-Sinicized Ruling `985ca4956`)**:
   - **Form**: Low, slightly domed octagonal roof (1-tier or 2-tier with lantern cupola) supported by carved sandstone/cedar **corbels** (explicitly replacing Chinese *dougong* bracket sets), pot column bases, ceramic ridge knobs, and a verdigris **kalasha** finial over a stone plinth and approach stair.
   - **Two-Tier Kiln-Fuel Realism**:
     - *Civic, market & bridgehead platforms* (`v` glazed variants): low-fire iron-ochre glazed clay tiles (`tileG.*`).
     - *Cantilevered cliff-pier & everyday watch decks* (`v` shingle variants): lightweight split mountain-cedar shingles sealed with yellow-ochre earth slip, pine pitch, and `birch-tar` (`shingle.*`).
   - **Aerodynamics & Sightlines**: Open-sided octagons shed katabatic South-Rim downdrafts; crowning cupolas/lanterns sit proud on tall collars so steep `~45°` upward stair approaches never eclipse the verdigris *kalasha* finial (`pitfalls.md §8`).
2. **Rock-Cut `wd-chaitya` Portals & Vaulted Cave Halls**:
   - Deep horseshoe *chaitya* arch cut back to its carved timber screen, interior vaulted stone ribs, pillared threshold (`2.2 m` clear door), carved sandstone balcony, and miniature blind-arch (`gavaksa`) friezes leading into cool rock-cut cave chambers (`stupa` / civic-hero memorial tablets inside, `layers = 3` for `KInteriorsLight` + `moon-cap` cultivation vaults).
3. **Mesa-Verde `wd-alcove` Cliff Pueblos & Shared Hall-of-Heroes `wd-kiva`**:
   - **`wd-alcove`**: 3-storey stepped sandstone room blocks (`KPUEBLO.house` via `WD.alcovePlan(v)`) tucked under stratified basalt/sandstone overhangs (`2.1 m` T-doors, lower terrace roofs serving as upper walkways).
   - **`wd-kiva`**: **the exact Hall-of-Heroes circular kiva**, shared in-place from `kits/kimr/src/45-km-kiva.js` (`kmKivaRec`) on the JS side and `godot/kimr/km_arch.gd` (`round_kiva`, radius `3.2–7.0 m`, wall `2.2–4.0 m`, `0.95 m` roof hatch, hollow `_add_annulus_ring` roof collar) in Godot, bound to Warden sandstone/cedar materials (`WD_KIVA_KEYS`).
4. **Vertical Spine Connectors (`wd-gallery`, `wd-bridge`, `wd-hoist`)**:
   - Cantilevered heavy-cedar stilt galleries (`1.05 m` rails), plank suspension bridges spanning meltwater cascades (`0.15–0.18 m` stair rises), and counterweight willow-basket derricks (`wd-hoist` coupled to kinematic `KratorCliffLift`).

---

## 2. Master Directory of the 5 Warden Cliff Towns & 2 Warm Benches

All 7 pins and carved bench shelves are live in Scale Model `5.1e45` (`60-settlements.js` `SETT_ADDED['5.1e45']`):

| Pin ID | Name | `5.1 px` | Bridged Elevation Bands | Pop | Godot Scene / Host | Specific Multi-Bench Form & Trade Role |
|---|---|---|---:|---:|---|---|
| **`swardheave01`** *(Hero Slice)* | **`High-Eave`** + **`Draco-Wall Bench`** (`bench_srim_west`) | `568, 1572` *(bench `568, 1564`)* | Lower bench **`+950 m`** → Mid spring bench **`+1,460 m`** (`ledge_high_eave`) → Upper pasture **`+1,750 m`** | **`2,200`** | **`godot/high_eave.tscn`** *(Stage `R3` Hero Vertical Slice)* | **Western Warden Capital**: 6-tier cliff-face city & recessed overhang galleries split by a twin glacier-meltwater cascade; `3` live `KratorCliffLift` counterweight basket-hoists; Chaitya Hall of Civic Names honoring bridge-builders & cistern-engineers borne west to the `Hall of Heroes`; overlooks Lizardman `Draco` (`584, 1523`). |
| **`swardsunsh01`** | **`Sun-Shelf`** *(Great Gallery)* + **`Gila-Wall Bench`** (`bench_srim_east`) | `674, 1602` *(bench `672, 1592`)* | Lower bench **`+920 m`** → Mid cistern bench **`+1,440 m`** (`ledge_sun_shelf`) → Ridge terrace **`+1,720 m`** | **`2,600`** | `godot/warden_cliff_town.tscn` (`site = "sun_shelf"`) | **Eastern Warden Capital**: sweeping cantilevered cedar market-galleries above the broadest South Rim shelf (`576 km²`); premier *Mist tea* (`tea`), `saffron`, `whorl-olive` oil, and `wallhemp` cordage hub; grand 2-tier glazed-ochre `wd-octagon` council deck. |
| **`swardcleft01`** | **`Cleft-Town`** | `524, 1556` | Mid cleft **`+1,250 m`** → Upper lip **`+1,720 m`** (`+1,684 m` pin) | **`1,100`** | `godot/warden_cliff_town.tscn` (`site = "cleft_town"`) | Vertical fissure-town bridging both walls of a narrow waterfall gorge facing ruined `Cthonos` (`526, 1503`) with multiple criss-crossing `wd-bridge` suspension spans; cautious cross-chasm barter point with Fellgang `Sunstep Bench` (`482, 1474`). |
| **`swardspire01`** | **`Spire-Ledge`** | `708, 1598` | Lower spur **`+1,050 m`** → Upper road **`+1,640 m`** (`+1,638 m` pin) | **`900`** | `godot/warden_cliff_town.tscn` (`site = "spire_ledge"`) | Easternmost hoist-market & cable-head overlooking `Iguana` (`713, 1569`) and **`The Pile / Loj Nahn` (`720, 1567`)**: trades Warden *Mist tea*, dried figs, `wallhemp` rope, honey, and clean glacial water to `Loj Nahn` Tungangs for forged iron tools, bronze pulleys, and copper-bronze *kalasha* finial caps! |
| **`swardvent001`** | **`Vent-Gallery`** | `612, 1584` | Spring shelf **`+1,180 m`** → Lateral cliff-road **`+1,580 m`** (`+1,255 m` pin) | **`750`** | `godot/warden_cliff_town.tscn` (`site = "vent_gallery"`) | Compact 2-bench stair-town, beacon-octagon, and `LEY-5` wayside eye-stone watchpost perched directly above Lizardman **`The Tubes` (`608, 1547`)** bore-lip. |

---

## 3. Godot-Native Scene & Vertical-Terrain Engineering

### 3.1 Multi-Bench Cliff Riser Ground & Overhang Carving (`godot/warden/wd_cliff_terrain.gd`)
At `2.0 km/px`, Scale Model `5.1e45` resolves the `32–36 × 20 km` warm benches (`+920..+950 m`) and mid-wall ledges (`+1,440..+1,490 m`), while local vertical cliff risers and recessed *Mesa Verde* alcoves are sculpted at `1:1` in the site ground bake (`bake_warden_ground.py` -> `godot/data/warden/<site>/ground.json`):
- **Three-Bench Stepped Profile**:
  - **Lower Warm Bench (`y_rel = 0 m`, world `+920..+950 m`)**: broad terraced alluvial fan (`ground.terrace.field`, `ground.tilled`, orchard rows of `fig`, `bodhi-fig`, `whorl-olive`, `apricot`, `pomegranate`, `saffron`, `emmer`, `wallhemp`).
  - **Lower Sheer Riser (`+0..+510 m` local relief)**: stratified `KSTRATA` sandstone-and-basalt cliff face (`cliff.*` / `sand.*` `1:1` world-metre triplanar shader, `0` `pow(0, k)`) with **volumetric overhang alcoves** (`KBuild` rock hoods — never heightfield spikes!) sheltering `wd-alcove` 3-storey pueblos and `wd-chaitya` cave mouths.
  - **Mid-Wall Spring-Seep Bench (`+510 m` local, world `+1,440..+1,460 m`)**: bedding-plane contact spring line (`godot/CLAUDE.md` gravity-fed hydrology rule!) feeding stone cisterns (`WATER.still`), terraced *Mist tea* (`tea`) & `jade bamboo` gardens, `wd-octagon` market galleries, and rock-cut `moon-cap` mushroom cellars.
  - **Upper Riser & Cool Pasture Ledge (`+770..+800 m` local, world `+1,720..+1,750 m`)**: lateral South-Rim cliff road, `stonepine` / cedar belt, `ichu` sheep/goat folds, `bistort` / `snowpotato` plots, and `birch-tar` pitch kilns.

### 3.2 Kit Pack, Hoist Rigs & Shared Kiva Integration
1. **Kit Export (`godot/data/kits/warden-cliff.glb`)**:
   - Export `kits/warden-cliff` (`985ca4956`) via `python tools/kit_pack.py --export-glb warden-cliff --out godot/data/kits` (adding `warden` style / culture tag support cleanly when wired).
   - Bind `KmArch.round_kiva` (`godot/kimr/km_arch.gd`) with `WD_KIVA_KEYS` (`sand`, `cedar`, `plaster`) for walkable recessed cliff kivas (`layers = 3`, ladder entry through `0.95 m` roof hatch, upward raycast open through hatch).
2. **Counterweight Basket-Hoists (`KratorCliffLift` Rope/Willow Preset)**:
   - Each `wd-hoist` derrick mounts a dual-cable `AnimatableBody3D` woven-willow passenger/cargo basket (`2.4 × 2.4 m`, `1.05 m` parapet, `0` trimesh) with synchronized counterweight stone box moving in opposite phase (`y_counter = y_top + y_bot - y_car`) and rotating cedar `Pivot_SheaveWheel`s (`d_y / r`).
   - NPC households (`KratorSimCrowd`) and the player `CharacterBody3D` use hoists and continuous `wd-gallery` / `wd-bridge` stair-spines interchangeably in daily vertical schedules (morning descent to lower-bench orchards → midday mid-bench tea/market work → evening return to alcove homes & kiva hearth).
3. **Gameplay Venture & Cultural Hooks (`wd_sim_layer.gd` + `wd_fight.gd`)**:
   - **Lower-Bench Lizardman Raid-Alarm Loop**: When a `Draco` or `Gila` Lizardman probing party (`KPartyCombat`) enters the lower warm bench perimeter, watch-deck `wd-octagon` sentries sound bronze/horn cliff-alarms (`KCUE`), farm NPCs retreat up the lower riser hoists/stairs, and hoist baskets lock at the mid-wall bench until the party repels the raiders.
   - **Civic-Hero Funeral Cortege (`SOUTH_JOIN` / `Hall of Heroes` Link)**: Periodic ceremonial litter bearing a deceased master bridge-wright or cistern-engineer departs `High-Eave` -> `Cleft-Town` -> across the western rim to the **`Hall of Heroes` (`376.5, 1473.5`)**, sharing ancestor-mask rites peacefully with Kimr keepers.

---

## 4. Verification & Acceptance Checklist (`03-Warden`)

- [ ] **Continuous 3-Bench Kinematic Climb (`high_eave_test.gd`)**: `CharacterBody3D` walks continuously from `Draco-Wall Bench` (`+950 m`) up stair-streets, `wd-gallery` cantilevers, and `wd-bridge` waterfall spans to `+1,460 m` and `+1,750 m` **and** rides all 3 `KratorCliffLift` basket-hoists round-trip with `0` snags, `0` trimesh walls, and `>= 2.1 m` T-door / `>= 2.2 m` chaitya headroom.
- [ ] **De-Sinicized Octagon, Gravity Hydrology & Indoor Layer Gate**: Verify `wd-octagon` uses low domed roofs, corbels, pot bases, and *kalasha* finials (`985ca4956`), waterfalls originate strictly from upper glacier-melt / mid-wall bedding springs (`0` pumped hilltop fountains), and rock-cut `wd-chaitya` halls + `wd-kiva` chambers render on `layers = 3` (`0` black vaults).
- [ ] **Vulkan Forward+ Sightline & Perf Gate**: Capture steep upward (`+45°`) bench-to-cliff, waterfall suspension-bridge, chaitya interior, and dusk lantern shots on RTX (`< 1,200` `MeshInstance3D`s, `p95 < 16.7 ms`) and verify via `read_file`.
