# South & Rift Multi-Regional Godot Build Plan (`openworld/SOUTH-RIFT-MULTI-REGION-PLAN.md`)

**Updated `2026-12-02`** against `origin/godot-unity` (Scale Model `5.1e45`, 18-biome Godot Testbed, `integration-4` flora expansions, `gemini-garments` Macro-Wave 2, and completed `MR-0` / `MR-1` / `MR-2` builds).

Companion documents:
- `openworld/LEY-LINES-SCOPE.md` + `openworld/ley_lines_scope.json` (5 Ley Lines, 64 Megaliths, 14 Wayside Eye-Stones, 28 Spurs)
- `openworld/SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md` (3 new warm benches, `Kraghoul`, and the **Warden Tribe** cliff-bridging cities)
- `core/region/WEST-RIFT-SCOPE.md`, `core/region/data/south-join.js` (`SOUTH_JOIN` 6-tune integration)
- `godot/data/ASSETS-NEEDED.md` & `core/materials/PROMPTS-NEEDED.md`

---

## 1. Completed Multi-Regional Baseline (as of `2026-12-02`)

| Macro-Region / Layer | Status | Verified Build & Repo State |
|---|---|---|
| **Shared Foundations (`R0`)** | **DONE** | `godot/kimr/` (`KmArch`, `KmMaterials`), 4 regional 6-layer ground sets (`xanadu`, `rift-floor`, `riftrim`, `labyrinth`), `KratorCliffLift`, `KratorWatercraftSpline`, `KratorLineTrainSpline`, `SOUTH_JOIN` 6-tune sim (`373` settlements). Verified: `r0_foundation_test.gd` (**23/23**), `test-south-integration.js` (**13/13**). |
| **`MR-0` Eastern Highlands** | **DONE** | All 11 inhabited settlements complete (`Guari`, `Tiguantin Viejo`, `Umapampa`, `Kallpamarca`, `Chakipunku` **20/20**, `Qoripata`, `Airuna`, `Furtxa`, `Samarfera`, `Nurzkeita`, `Uintarfera`); `LEY-LINES-SCOPE.md` published for Tiguantin session (`LEY-1` through `Umapampa` → `Viejo` → `Qoripata`). |
| **`MR-1` Catch & Bowl** | **DONE** | `godot/catch_bowl.tscn`, `Esper`, `Solta`, `Mantis` + Resinmonger Estates, `Skywatch`, Party Yard (carry fallen / captives). |
| **`MR-2` East Rift & Xanadu (`R1`–`R2`)** | **DONE** | `Erehwon` + 21 Lake Towns & Grēṭ-Āil (`erewhon_test.gd` **34/34**), `Strongbow` (**10/10**), `Qiblai` (**8/8**), `Lāiṭwāl` (**8/8**), `Gihon` (**8/8**), `Xanadu Marches` + `East Rift Overworld` (**11/11**). 100% world-PBR gap-free `XaInteriorBuilder` halls, wired Oidong trailside / trade cargo / palanquin / rigged caravan fauna (`yak`, `bactrian-camel`, `mule`, `pack-glyptodont`), registered in `gallery_nav.gd` & `godot/data/home/home.json` (`home_test.gd` **19/19**), `Krator.exe` rebuilt. |
| **18-Biome Godot Testbed & Garments** | **DONE** | Merged `origin/claude/integration-4` (`+311` species, `1,594` total) and re-exported all 34 stations across the 8 updated scope biomes (`ebadlands`, `firebliss`, `godshearth`, `godstep`, `highrift`, `oidong`, `seouterwall`, `xanadu`) into `godot/data/biome-testbed/` (`18 biomes, 84 stations`, `biome_testbed_test.gd` **0 failed**). Merged `gemini-garments` Macro-Wave 2 (`Voth`, `Drum/Torus`, `Eternal State`, `Farport`, `Hayrant`, `Valley/Wheel/Yusar`, `Battered Isle`). |
| **Scale Model `5.1e45` Terrain & Pins** | **DONE** | `tools/scale-model/edit_545_south_rim_benches.py` carved 3 Benchhold-sized warm benches (`Sunstep Bench` `482,1474`, `Draco-Wall Bench` `568,1564`, `Gila-Wall Bench` `672,1592`) + 2 mid-wall spring ledges (`ledge_high_eave`, `ledge_sun_shelf`) and registered `Kraghoul (372,1514)`, `Sunstep Bench`, and 5 Warden cliff towns in `60-settlements.js`. |

---

## 2. Next Multi-Regional Build Stages (`R3`–`R5`)

### Stage `R3` — Central Rift, Lizardmen & **Warden Tribe Hero Vertical Slice** (`MR-3`)
1. **Warden Tribe Hero Vertical Slice — `High-Eave` + `Draco-Wall Bench` (`godot/high_eave.tscn`, `px 568, 1572` / `568, 1564`)**:
   - **Kit (`kits/warden-cliff/`)**: `wd_octagonal_platform` (1- & 2-tier Chinese-esque 8-sided covered platforms with low-fire iron-ochre terracotta tiles on civic decks & ochre-slipped cedar shingles on cantilevered piers, red-ochre/madder columns, verdigris finials), `wd_chaitya_portal` (Indian rock-cut horseshoe arch + carved `gavaksa` balcony frieze), `wd_alcove_pueblo` (Southwestern stacked sandstone cliff rooms), `wd_cliff_kiva` (Hall-of-Heroes circular kiva via `godot/kimr/km_arch.gd`), `wd_stilt_gallery`, `wd_suspension_bridge`, `wd_hoist_derrick`.
   - **Vertical Multi-Bench Layout**: Bridges **Draco-Wall Bench (`+950 m`)** (`emmer`, `fig`, `bodhi-fig`, `whorl-olive`, `saffron`, `wallhemp`) across the **mid-wall spring bench (`+1,460 m`)** (`tea` *Mist tea*, `bamboo`, `willow`, `moon-cap` cave vaults, `cedar-incense`) up to the **upper pasture ledge (`+1,750 m`)** (`bistort`, `stonepine`, `ichu`, `birch-tar`), connected by walkable stair-streets, suspension walkways over cascades, and live counterweight basket-hoists (`KratorCliffLift`, `0` trimesh colliders).
   - **Civic-Hero Tradition**: Town plaza & chaitya memorial tablets honoring Warden civic heroes (bridge-builders, cistern-engineers, storm rescuers) sent west to the **Hall of Heroes (`376.5, 1473.5`)**.
   - **Sibling Warden Sites (parameterized host `godot/warden_cliff_town.tscn`)**: `Cleft-Town (524,1556)`, `Vent-Gallery (612,1584)`, `Sun-Shelf (674,1602)` + `Gila-Wall Bench`, and `Spire-Ledge (708,1598)`.
2. **Central Rift Floor & Arcologies (`MR-3`)**:
   - Port `Gila`, `Skink`, `Iguana`, `Caiman` (Lizardman floor towns + `lz-ley` reliquary bearings along `LEY-4`/`LEY-5`), and `The Pile (Loj Nahn)` (upper Tungang warrens trading hardware/pulleys with Warden `Spire-Ledge`, lower Lizardman warrens).

### Stage `R4` — West Rift, Raider Arc & Dalab Frontier (`MR-4` East/North)
1. **Western Raider Arc + Warm Bench**:
   - `Wildcat (427,1453)`, `Skalphorn (405,1471)`, **`Kraghoul (372,1514)`** (mixed Fellgang–Kimr scrap/basalt pueblos welcoming **Dalab refugees including `mpfb_giant` Giants**), and **`Sunstep Bench (482,1474)`** (winter-pasture & grain bench east of Wildcat).
2. **Dalab / Chimes Shelf & Firebliss Frontier**:
   - `Nulab` + mixed Fellgang–Dalab villages (`Kouldmuth`, `Brodshor`), `Benchhold (476,1389)` + Chimes Shelf (`Ridhed`, `Scarpwatch`, `Brinkstead`), `Chimes Excavation`, `Barricade (283,1341)`, and the Eastern Firebliss geothermal valleys (`ground.geothermal.sinter_warm`, `wall.barricade.earth_timber`).

### Stage `R5` — Kimr Labyrinth, Hall of Heroes & Grand Sim Closure (`MR-4` West)
1. **`Hall of Heroes (376.5, 1473.5)` & Kimr Pueblos (`K1 Tawn Leig Geid`, `K2 Tawn Shwfl`)**:
   - Unites Kimr martial-hero burials, Wildcat's Kimr half, and **Warden Tribe civic-hero pilgrimages** from the South Rim in one shared ceremonial hub.
2. **Grand Sim Closure**:
   - Extend `SOUTH_JOIN` (`core/region/data/south-join.js`) to include the Warden Tribe's 5 cliff towns (`~7,550` souls), `Sunstep Bench`, and `Kraghoul` in the balanced ledger (`tea`, `saffron`, `wallhemp`, `moon-cap`, and `The Pile` hardware trade).
