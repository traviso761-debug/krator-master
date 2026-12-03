# Airuna & the Hill Talei Upland — plan

The warm south-western valley town of the **Ausari** (the Hill Talei), the clans of pre-Indo-European stone builders, herders, and ironworkers on the eastern highlands' south-western arm (`kits/hill-talei/PLAN.md`, `biomes/ehighlands/PLAN-PLATEAU.md` section 4). **Airuna** ("the iron", ~7,500 people in the town + ~2,500 in its valley farm hinterland) sits below the iron crest **Furtxa** and the painted cliff tombs **Tumak**, anchored to the three drove-road market villages (**Samarfera**, **Nurzkeita**, **Uintarfera**).

Sources: `kits/hill-talei/PLAN.md` (sections 1–8), `biomes/ehighlands/PLAN-PLATEAU.md` (sections 4 & 7), `godot/hill_talei/ht_arch.gd`, `godot/hill_talei/ht_materials.gd`, and `kits/hill-talei/names.json`.

## The sites (scale model 5.1, inside `godot/data/ehighlands/`)

| Site | 5.1 px | Altitude & climate | Role |
|---|---|---|---|
| **Airuna** ("the iron") | `1032, 1050` | ~2,660 m, Dsb, ~500 mm, +12 C | Main warm valley town (~7,500) + farm hinterland (~2,500): sanctuary spur with Cancho Roano ox-hide altar, *Lurta* council hall, great autumn fairground, *burdinola* forge leats |
| **Furtxa** ("the forge") | `1038, 1024` | ~3,620 m, highland iron crest | Wind-fed bloomery furnaces over top iron ore (`180/255`), guarded by cyclopean *nuraghe* towers |
| **Tumak** ("the tombs") | `1030, 1027` | ~3,000 m, sandstone cliffs | Painted rock-cut chamber tombs with carved stepped doorways |
| **Samarfera** (summer fair) | `1094, 990` | ~3,350 m, Dfb highland basin | ~300 permanent dwellers; herders' summer fairground, *txabola* huts, & cliff tombs nearby (`1083, 999`) |
| **Nurzkeita** (north gate) | `1084, 954` | ~2,500 m, northern pass | ~300; toll market on the road down to Talia & the night iron-smuggling road north to Guari |
| **Uintarfera** (winter fair) | `1080, 1052` | ~2,650 m, BSk lee valley | ~300; herders' winter meeting market |

## Core adoption

| Need | Module | How |
|---|---|---|
| Ground & geology bake | Guari's bake (`settlements/guari/tools/bake_ground.py`) | Imported by `settlements/airuna/tools/bake_ground.py` with Airuna pin `(1032, 1050)`, `ZONE_R = 650 m`, and sedimentary red/buff sandstone + iron-ore lithology palette |
| Ground in Godot | `godot/esper/es_ground.gd` | Loaded via `godot/airuna.gd` (`extends "res://guari.gd"`) on `godot/data/airuna/` and shared `godot/data/ehighlands/` far terrain |
| Architecture & materials | `godot/hill_talei/ht_arch.gd`, `ht_materials.gd`, `ht_patterns.gd` | World-metre triplanar PBR (`drystone`, painted `drystone_teal`/`_red`/`_ochre`/`_cream` with pre-Indo-European/Megalithic line patterns & frieze bands, `slab`, `cyclopean`, `tombrock`, `ashlar`, painted `timber_*`, `beam`, `thatch`, `flags`, `water`), Talei script lintel plaques (`kscript_plaques.gd`), `kspin` forge wheels, batched into 120 m chunks via `godot/hill_talei/ht_town.gd` |
| Ancient Megaliths | `godot/krator/kmegalith.gd`, `kmegalith.gdshader` | Procedural compositional Megalith generator (unique DNA per seed: solo, identical twins/triplets, and rare stone circles); 5 revered capital sets (twins, triplets, rare circle, solos) ringing Airuna and ~21 inert/broken countryside sets |
| Town & hinterland layout | `core/city` (`KCITY`) + `settlements/airuna/ai-load.js` | Segmented Valley & Drove-Road layout on Airuna's 650 m basin (`ht_baserri` small/mid/lord, `sanctuary`, `council`, `forge`, `stele`, `store`, `circle`) |
| Market villages & hamlets | `core/hamlet` + `core/hamlet/ext/22-hamlet-hill-talei.js` | Culture row `KHAMLET.CULTURES.hill_talei` covering `ranch` (pasture *txabola* & sheep folds), `farming` (hinterland threshing floors & stores), and `mining` (*burdinola* forges & ore stores) |
| Drove & iron roads | `core/world/42-world-roads.js` (`ROADS`) | Grade-routed tracks from Airuna's market to Furtxa/Tumak, Samarfera, Nurzkeita, Uintarfera, and down toward Talia |
| Weather, air & water | `krator/atmos_wx_host.gd`, `clouddeck.gd`, `krator/kbuild.gd` | Cloud deck at `2,150 m` over the Izani lowlands; warm mountain-valley air (`Dsb`); spring-fed forge leats |

## Stages

- **A1, the ground & scene.** Wrapped Guari ground bake at `(1032, 1050)` with sandstone/iron lithology (`tools/bake_ground.py`), `godot/airuna.gd` / `airuna.tscn` (no Guari llamas), shared `KHAMLET.CULTURES.hill_talei` + Node test, chunk-batching `ht_arch.gd` `draw_into` + `ht_town.gd`, and `godot/tests/airuna_test.gd`.
- **A2, Airuna town & hinterland.** `40-ai-town.js` + `bake_airuna.js` + `test-ai-town.js`: ~7,500 townsfolk in *baserri* lanes round the fairground, ox-hide sanctuary, *Lurta* council hall, stream-side *burdinola* forges, and surrounding valley farm-steadings (~2,500).
- **A3, the upland drove network & satellites.** `42-ai-country.js`: drove roads (`ROADS`) marked by *Estunerrina* stone circles and *Uriurestuna* warrior stelae, plus **Furtxa**, **Tumak**, **Samarfera**, **Nurzkeita**, and **Uintarfera**.
- **A4, Ausari inhabitants, interiors & transhumance.** **Built & verified (2026-12-02):** Hill Talei fauna subset pack (`godot/data/hill_talei/fauna/fauna.glb`, 6 species: `horse`, `sheep`, `goat`, `cliff-sheep`, `ridge-ibex`, `crag-eagle` — zero llamas) + `godot/hill_talei/ht_fauna.gd`, dedicated `godot/hill_talei/ht_host.gd` minimap (`AIRUNA (+2,660 m)`), `KratorHeroStationRig` placement (`htalei_burdinola_forge_station`, `htalei_txalaparta_station`), `settlements/airuna/src/44-ai-sim.js` + `test-ai-sim.js` (`5/5 PASS`, `0.00` `SIM.ledger` residual), and `godot/tests/airuna_test.gd` (`21/21 PASS`); interiors/garments live in `kits/interiors/sets/hill-talei.js` and `core/charactermodels`.
- **A5, the town centre & wrapped murals (2026-12-03).** The fairground's north half is now Airuna's civic core (`40-ai-town.js` FIXED `ai.core.*`, drawn by `ht_arch.gd`): a flagged square with kerb and red-sandstone sun-disc roundel, the processional way to the ox-hide altar between two painted standing stones, the sacred well-house, painted market halls west and east, the iron weigh-house and the open-fronted **smithy** that houses the Burdinola forge hero station (seated on its floor via `HtTown.station_seats`), and eight fair stalls; the south half stays open for the autumn fair. Painted walls carry a perimeter mural coordinate (`_make_mural_uv_fn`): the mural and its hero roundels run unbroken round every corner and up into the gables, on denser rosette-filled tiles.
