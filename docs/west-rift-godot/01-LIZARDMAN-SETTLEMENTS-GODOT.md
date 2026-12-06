# Lizardman Rift-Floor & Cavern Settlements — Godot-Native Build Plan

**Path:** `docs/west-rift-godot/01-LIZARDMAN-SETTLEMENTS-GODOT.md`  
**Parent Plan:** [00-MASTER-WEST-RIFT-GODOT-PLAN.md](./00-MASTER-WEST-RIFT-GODOT-PLAN.md)  
**Polity & Census:** `Lizardmen` (`rmufwmqdl9qjf`), **`74,500` total** across `141,416 km²` dry abyssal/bench floor (`-2,600.5 m` to `+100 m`, `1.62–2.21 atm`) + **`1,000` sealed Tungangs** (`Loj Nahn`) in upper `Cube / The Pile` (`720, 1567`)  
**Canonical Sources:** `core/simulation/LIZARDMEN-CENSUS.md`, `core/region/data/lz-tune.js`, `core/region/data/south-join.js`, `kits/lizardmen/DESIGN.md`, `kits/lizardmen/settle/GUIDE.md`, `core/hamlet/lizardmen/23-hamlet-lizardmen.js`, `openworld/LEY-LINES-SCOPE.md`, `openworld/SOUTH-RIFT-MULTI-REGION-PLAN.md`, `settlements/{basilisk,gila,iguana,skink,tuatara,komodo,tubes}/PLAN.md`

---

## 1. Architectural & Simulation Invariants (Non-Negotiable Lizardman Rules)

1. **Autarkic Command Economy (`LZ_TUNE` + `51-region-allot.js`)**:
   - **Zero money, zero shops, zero foreign trade, zero captives.** `SOUTH_JOIN` enforces a hard assertion that **no commercial `V.roads` edge touches any Lizardman settlement**. Goods (`grain`, `produce`, `fish`, `meat_hide`, `salt`, `evaporites`, `copper`, `tin`, `bronze`, `bone`, `relics`) move strictly via the quarterly **Allotment** along the **West Coil** and **East Coil** (reversing clockwise/counter-clockwise across `wet1`, `wet2`, `dry1`, `dry2`) plus Kula-like ceremonial **Coil Gifts** (`gift.bell.*` bronze outward, `gift.crest.*` bone inward).
2. **Strict Material & Cultural Taboos**:
   - **Zero ferrous iron or steel** in buildings, doors, lamps, tools, or weapons (`9:1` copper-tin bronze, green stone, polygonal basalt, mudbrick, bone, and carapace only). Raider towns (`Tuatara`, `Komodo`, `Caiman`, `Draco`) store captured human steel untouched inside their `plunder` warehouse (`P.key + '.plunder'`).
   - **Zero woven plant cloth**, **zero hanging banners/flags** (suppress all cloth banner hooks), and **zero drums** (bronze bells and tonal hissing only).
   - **Zero human script signage**: never attach English or human script plaques; mark Allotment stores and caste portals with geometric notch/spiral relief blocks.
3. **Geometry, Caste Doors & `core/tags` Laws**:
   - **Squared `75°/105°` Rhombic `leiwen` Spirals**: Every surface town winds inward around its central `lz-nest` / `lk-greathall`, every doorway facing inward toward the nest **except one deliberate `flaw_band` per spiral** (`DESIGN.md` rule). Walls batter at intentional non-human angles; doorways are **triangular**, scaled to the six biological castes (`1 Tenders`, `2 Makers`, `3 Drovers`, `4 Line Warriors`, `5 Interpreters`, `6 Bulwarks`).
   - **Vessel Tag Law (`2026-11-17` owner ruling)**: Every `lz-barge` and `lz-skimmer` across town harbours and open-world splines registers as **`class: 'vessel'`** (`types: ['cargo', 'barge', 'ferry']`, `propulsion: 'paddles'`, `hull: 'raft'`, `crew: 6` — zero sails in calm `2.2 atm` terminal-sea air).

---

## 2. Master Directory of Lizardman Sites Scoped for Godot (`MR-3` & `MR-3b`)

### 2.1 West & Central Rift Barrier Cluster (`lizardmen-west`, Stage `MR-3` Priority)

This cluster (`px 506..725`) physically severs the East and West Rifts below `+100 m` and couples directly to `LEY-4`, `LEY-5`, `Chimes`, `The Pile`, and the Warden South Rim benches:

| ID / Key | Name | `5.1 px` | Elev & Air | Pop | Scene / Host | Core Architectural & Gameplay Role |
|---|---|---|---:|---:|---|---|
| `sze26pgivd` (`gila`) | **`Gila`** | `653, 1485` | `-1,614 m` / `1.96 atm` `XV` | **`3,000`** *(+`740` in 4 ring hamlets)* | `godot/lizardman_town.tscn` (`preset = "gila"`) | Hypersaline soda-lake (`-1,723 m`, `WATER.open`) evaporite & `lakecake` skimmer town (`gl-pans`, `gl-saltstore`, `gl-tank`, `gl-well`); 5-winding rhombic spiral + `4` `KHAMLET`s (`gl.ring.west-pans`, `skimmers`, `crest-farm`, `quarry`). |
| `reliquary-west` | **West Reliquary (`mg_gila_spit`)** | `652.2, 1486.2` | `-1,638 m` | `0` *(unmanned store)* | Mounted in `gila` near-grid & overworld | Helical bronze-and-basalt flute monolith (`kmegalith.gd` on `LEY-5`) + repaired `lz-reliquary` sink (`1.6 km W, 2.4 km S` of Gila on the dry south spit) receiving `The Tubes`' relics. |
| `skink` | **`Skink`** | `691, 1521` | `-1,650 m` / `1.97 atm` `XV` | **`1,500`** *(+`540` in 3 ring hamlets)* | `godot/lizardman_town.tscn` (`preset = "skink"`) | Peak `halite:254` salt-works town (`300 t/yr` salt for Basilisk) on the West Coil between Iguana and Gila; Drover/Maker-heavy spiral + `skink.pans`, `sk.ring.halite` dome adits, `sk.ring.savanna`. |
| `iguana` | **`Iguana`** | `713, 1569` | `-373 m` / `1.68 atm` `Af` | **`3,000`** *(+`760` in 4 ring hamlets)* | `godot/lizardman_town.tscn` (`preset = "iguana"`) | Flat (`0.3%`) tropical granary (`3,500 t/yr` grain), mouth oriented `90° E` toward `The Pile` (`14.6 km` away); **27-hall Mohenjo-daro Great Granary spiral** `1.25 km W`; Muckle Weyt Beck (`r202`) `lz-placer` tin sluices (`8 t/yr`) + `ig.ring.pile-cordon` night-gleaners. |
| `slonhq0jgv` (`the_pile`) | **`The Pile` (`Loj Nahn` Crown Island Seam)** | `720, 1567` | `-224 m` base (`+211 m` cap) / `1.65 atm` `Cfa` | **`1,000` Tungangs** *(crown)* + Liz. gleaners *(SE foot)* | `godot/the_pile.tscn` (`arcpile.glb` `decay = 1`) | Ruined `940 × 940 × 435 m` **`arcpile` megastructure** (`kits/ancients/targets/arcpile/`, `82` standing 10-storey slabs, terraced ziggurat capstone, `mg_pile_crag` `LEY-4`/`LEY-5` nexus): **collapsed SE corner (`x + z > 275 m`)** gleaned at night by Iguana Lizardmen (`1.5 t/yr` relics); **cut-off Crown Island (`Loj Nahn`, `TU3x`, `832` roof farm plots & `6` rope bridges)** held by `1,000` Tungangs trading pulleys/wire via high cable/hoist trail to Warden **`Spire-Ledge` (`708, 1598`)**! |
| `sa8xk6pimb` (`tubes`) | **`The Tubes`** | `608, 1547` | `-77 m` ridge / `-117 m` hall / `1.62 atm` `Csa` | **`6,500`** *(+`620` in 4 ring hamlets, `~7.1k` metro)* | `godot/the_tubes.tscn` (bespoke `KCAVERN` city scene) | **Major subterranean lava-tube city (`6–7k` ruling)** inside `tube_rift_08`: `3` linked vaults (`260 × 180 m` Great Bottle-Hall under `38 m` collapse skylight + `190 × 130 m` East Caste-Gallery Vault + `180 × 125 m` West Station #8 Garrison Vault), NE rock-cut caste bore, `12` `lz-fungus` dark-crop side tubes, geothermal `gl-tank`, and SW ruined Station #8 subway w/ wrecked train & warrior lodges. Watched from above by Warden **`Vent-Gallery` (`612, 1584`)**. |
| `lz.caiman` | **`Caiman` & Sea-Head Third Reliquary** | `506, 1431` | `-2,311 m` / `2.13 atm` `XA` | **`~450`** *(war-muster & Interpreters)* | `godot/lizardman_town.tscn` (`preset = "caiman"`) | Westernmost Lizardman bastion at the Western Terminal Sea head beside **`mg_caiman_reliquary`** (`labyrinth_cubes`, `LEY-5` `amber`): **whenever Dalab/Tungangs energize `Chimes` Station-6 (`468, 1392`), Interpreters sense the `LEY-5` surge and dispatch Bulwark/Raptor war-camps up-gorge!** |
| `lz.draco` | **`Draco`** | `584, 1523` | `-1,840 m` / `2.01 atm` `XV` | **`~400`** *(raider & shore warren)* | `godot/lizardman_town.tscn` (`preset = "draco"`) | South-shore Western Sea muster town directly north of **`Draco-Wall Bench` (`568, 1564`)** & Warden **`High-Eave` (`568, 1572`)**; stages seasonal probing raids up the lower warm bench toes (triggering Warden cliff-horn retreats). |
| `lz.v.narrows-*` | **Western Sea Narrows Ferry** | `645, 1518` ↔ `615, 1536` | `-2,600 m` sea | `~320` *(2 ferry slips)* | `KratorWatercraftSpline` (`lz-barge`) | `66 km` (`1.5-day`) paddled reed/timber barge crossing bridging Gila/Skink (`NE`) and The Tubes (`SW`) across the `29,472 km²` Western Terminal Sea. |

### 2.2 East Rift Capital & Monsoon/Savanna Cluster (`lizardmen-east`, Stage `MR-3b`)

| ID / Key | Name | `5.1 px` | Elev & Air | Pop | Scene / Host | Core Architectural & Gameplay Role |
|---|---|---|---:|---:|---|---|
| `slrodrkrls` (`basilisk`) | **`Basilisk`** *(Stone Capital)* | `766.6, 1597.25` | `-2,600 m` / `2.21 atm` `XA` | **`30,000`** (`32,605` beds, `2,327` lots) | `godot/basilisk.tscn` (bespoke capital scene) | `~180 ha` cyclopean-walled (`lk-wall`, `lk-watchtower`) green-stone metropolis on `7` `+5 m` brick platforms + `+12 m` Mound (`lk-greathall`, `lk-college`), `1.3 m` party-wall spacing, 2-storey `lk-insula` & `lk-caravanserai`, `7` Dholavira reservoirs, Lothal dock (`lk-dockstore`), twin `lk-bronzehall`s, `700 m` ley mole (`50.6°` straight across sea to `East Reliquary`), `6` ring hamlets. |
| `reliquary-east` | **East Reliquary** | `790, 1578` | `-2,598 m` | `0` *(unmanned store)* | Overworld landmark (`lizardmen-east`) | North-strand Eastern Sea reliquary receiving Pile/Komodo/Tuatara relics via **the sole straight transport line in Lizardman country** (`60.6 km` `lz-barge` run from Basilisk's ley mole). |
| `szv27b2reu` (`tuatara`) | **`Tuatara`** | `818, 1554` | `-1,704 m` / `1.98 atm` `XV` | **`3,000`** *(+`760` in 4 ring hamlets)* | `godot/lizardman_town.tscn` (`preset = "tuatara"`) | Waterless volcanic-savanna copper hub (`98 t/yr` copper, `7 × lz-cistern` + `gl-tank`), `4` ring hamlets, and `150`-strong war-band (`lz.v.rim-watch` `820, 1546`) raiding Xanadu's Marches (`march.w`, `march.s`, `march.e`). |
| `spnqhezhiw` (`komodo`) | **`Komodo`** | `865, 1617` | `-2,452 m` / `2.17 atm` `XA` | **`3,000`** *(+`740` in 4 ring hamlets)* | `godot/lizardman_town.tscn` (`preset = "komodo"`) | `4,000 mm/yr` hypertropic bluff town above Eastern Sea; extended `18 km` near-grid holding Kruk Warra (`r088`) `komodo.placers` tin/gold sluices, coastal `lz-barge` relay, and `120`-strong war-band (`lz.v.tears-watch` `856, 1624`) raiding `Golden Tears` gold camp (`850, 1628`). |
| `lz.v.*` & `lz.halt.*` | **Minor Shore/Savanna Camps & Coil Halts** | `26` camps + `24` halts | `-2,600..+50 m` | `7,420` + `720` | `stream_villages.gd` + `trailside_setpieces.gd` | Includes **`Cataract-Foot` (`864, 1594`, `520` pop)** catching Vale drift-timber below Xanadu's `1,180 m³/s` cataract, **`Garth-Placer` (`791, 1604`, `450` pop)** unworked tin reserve, and `24 × lz-wayhalt` sledge-drover stations every `20–25 km` along both Coils. |

---

## 3. Data Bake & Godot Module Design

### 3.1 Pure `[G data]` Bake Scripts (Zero HTML Dependency)
1. **Kit Export (`godot/data/kits/lizardmen.glb`)**:
   - Pack `kits/lizardmen` (`src/50..63-lk-works.js` + `settlements/gila/src/66-gl-works.js` lifted cleanly into `kits/lizardmen`) via `python tools/kit_pack.py --export-glb lizardmen --out godot/data/kits`.
   - Verify all `lk-*` (capital green-stone), `lz-*` (vernacular mudbrick/carapace/tusk + `lz-barge`, `lz-wayhalt`, `lz-fungus`, `lz-placer`, `lz-weir`), and `gl-*` (`gl-well`, `gl-tank`, `gl-pans`, `gl-saltstore`) prototypes seal with `allow_nan=False` and `inverted == 0` CW normals (`pitfalls.md §2, §11`).
2. **Spiral & Capital Layout Bakes (`godot/data/lizardmen/<site>-laid.json`)**:
   - Promote `kits/lizardmen/settle/82-lzv-site.js` (`LZV_SITE`) to a pure Node CLI baker (`bake_lzv_godot.js`) writing `krator-laid-town` JSON (`gila-laid.json`, `skink-laid.json`, `iguana-laid.json`, `tuatara-laid.json`, `komodo-laid.json`, `caiman-laid.json`, `draco-laid.json`) with `KRAND`-seeded lots, `75°/105°` spiral ways, caste door metadata, `WATER.still` tanks/pans, and ring `KHAMLET` records (`23-hamlet-lizardmen.js`).
   - Convert `settlements/basilisk/basilisk_plan.json` (`2,327` placements, `7` platforms, Mound, Dholavira step-reservoirs, Lothal dock, ley mole) into `godot/data/lizardmen/basilisk-laid.json` + graded height-stamp masks (`KDRAWN` -> `es_ground.gd`).
   - Bake `The Tubes` (`settlements/tubes/PLAN.md` on `core/city/cavern`) into `godot/data/lizardmen/tubes-cavern.json` (bottle hall SDF envelope, skylight shaft `(0, +38 m)`, `600 m` NE wall-cut cells, `7` fungus side-tubes, SW ruined Station #8 transform).

### 3.2 Godot Scene & Script Breakdown (`godot/lizardmen/`)
- **`godot/lizardmen/lz_town_builder.gd`**:
  - Instantiates `lizardmen.glb` via `KratorMultikitCity` on `es_ground.gd` (`rift-floor` 6-layer PBR ground + `ground.salt` C2 Voronoi sabkha ridges at Basilisk/Gila/Skink, `pitfalls.md §14`).
  - Builds stepped polygonal basalt/brick podiums (`Basilisk` `+5 m` / `+12 m` Mound) and sunken Dholavira reservoir steps with volumetric `BoxShape3D` colliders (`0` trimesh) and `WATER.still` (`water_still.gdshader`) brine/tank planes.
  - Wires `kmegalith.gd` along exact `LEY-4` / `LEY-5` azimuths (`50.6°` at Basilisk ley mole, `mg_gila_spit`, `mg_caiman_reliquary`, `mg_pile_crag`).
- **`godot/the_tubes.gd` (`godot/the_tubes.tscn`)**:
  - Pairs `es_ground.gd` surface basalt ridge (`-77 m`) with `godot/krator/kcavern.gd` (`kcavern.gdshader` triplanar oxidised/vesicular flood-basalt walls, `0` `pow(0, k)` fireflies), carving the `38 m` natural collapse skylight directly above `lz-nest` so real-time sun/sky light shafts down into the bottle hall while `KCAVELIGHT`-equivalent warm bronze-lamp pools (`layers = 3`) light the NE cell arm and SW ruined subway (`ancient-transit.glb`).
- **`godot/lizardmen/lz_sim_layer.gd` & Character/Fauna Embodiment**:
  - Consumes `godot/data/sim/south_integration_sim.json` (`LZ_TUNE` Allotment + Coil Gift state).
  - Spawns rigged Lizardman caste figures (`core/charactermodels` / `godot_native_peoples.json` reptile head/tail morphs & bronze/carapace harness fits; `0` woven cloth, `0` iron weapons) across caste warrens, bronze halls, salt pans, and Coil sledge convoys (`_FaunaDraftTemplates` shared beast/frilled-lizard haulers).
  - Wires **`LEY-5` Chimes–Caiman Surge Hook**: activating a Station-6 biogel lock at `Chimes` (`468, 1392`) pulses `mg_caiman_reliquary` (`506, 1431`) and dispatches a live `KPartyCombat` Bulwark/Line-Warrior war-band (`05-LIZARDMEN-RAIDS.md`).
- **Atmosphere & High-Pressure Optics (`kair.gd` / `shimmer_fx.gd`)**:
  - Applies `1.96–2.21 atm` dense Rayleigh horizon haze, sabkha salt-pan heat shimmer (`Basilisk`, `Gila`, `Skink`), and `4,000 mm/yr` hypertropic monsoon downpours (`Komodo`).

---

## 4. Verification & Acceptance Checklist (`01-Lizardmen`)

- [ ] **Autarky & Taboo Assertions (`lizardmen_sim_test.gd`)**: `0` commercial `V.roads` connected; `0` shop/coin records; `0` iron/steel weapons or props on Lizardman actors outside static `plunder` piles; `0` banners; `0` English `Label3D`s; all `lz-barge` nodes carry `class == "vessel"`.
- [ ] **Caste Portal & Cavern Walkthrough (`lizardmen_walk_test.gd`)**: `CharacterBody3D` walks every town's `75°/105°` spiral from outer gate to central `lz-nest`, climbs Basilisk's Mound & Dholavira reservoir stairs (`step <= 0.35 m`), descends `The Tubes` NE/SW portals into the bottle hall (upward skylight raycast hits sky!), and boards the Narrows `lz-barge`.
- [ ] **Perf & Vulkan Visual Gate**: `Basilisk` (`30,000` pop, `2,327` buildings) stays `< 1,200` `MeshInstance3D`s via cell-batched `KratorMultikitCity` (`cells_test.gd` pattern) and `< 16.7 ms` p95 on RTX; inspect dawn/noon/night Vulkan PNGs for `Basilisk`, `Gila`, `Iguana + The Pile`, `The Tubes`, and `Caiman`.
