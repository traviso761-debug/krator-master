# Result — Gemini Open-World Town Sims, Shared Registry & 7-Region Economy/Highways (2026-12-30)

Branch: `gemini/town-sims` (worktree `C:\Users\travi\Documents\krator-gemini-town-sims`, not pushed).

## 1. Summary of Deliverables

1. **Initial Handoff (`HANDOFF-GEMINI-TOWN-SIMS-2026-12-29.md`)**:
   - Migrated **Mav's Refuge** (`cde76f42e1`), **Skywatch** (`2dd6d243ac`), and **Esper** (`33e839f82a`) onto `godot/krator/sim/registry.json` (`KTownLines`) + `KBeast`.
   - Added TECH-TREE §6.4's fifth check (`check_town_source` / `check_town_files`) in `godot/krator/sim/town/ktown_registry.gd` and `godot/tests/sim/ktown_registry_test.gd` (`91 passed, 0 failed` across **36** `TOWN_WORKS_FILES`).
2. **Upstream Branch Merges**:
   - `claude/merge-1205` (`c24350509f`)
   - `origin/claude/sweet-hypatia-i1m6hs` (`bedf9c3dee`) — Strongbow single intact breach entry & stand-in scarp rulings
   - `30e76a0ba0` (`9529b39e54`) — Lower Lake `Shel-Hīru`, `Shāh-Isṭabal` & `Krimsan-Grōbh`
   - `c8e3c1cc55` (`eb2fdd09fd`) — `origin/thalaba-dalab-biohub` 8-Zone Dalab Trade Mission & Bio-Hub + 12 Xanadu landmark plans
3. **12 Full Embodied Open-World `KTown*` Settlement Simulations (`25/25` on 10-Day `town_audit.gd`)**:
   Every settlement below is mounted at 1:1 scale on its real open-world scene, streams & ticks within a `4.0 ms` frame budget on `godot/xanadu/xa_placed_city_sim.gd`, gates every workshop/field on `registry.json` via `KTownLines`, stores goods in drawn `KTownStore` containers (`0` assumed holdings), moves goods via carriers & `KBeast` pack trains/barges, runs `KMoney` + `KTrade` + `KTownGovern` + `KTownSpoil` + `KTownBooks`, passes **10-day `town_audit.gd --days=10` (`25 passed, 0 failed, 0 missing`, `0` `"mem" is null`)**, passes its open-world mount test, and was visually verified via **noon RTX open-world screenshots**:

| # | Settlement | Open-World Host | Polity & Key Chains / Special Features | 10-Day `town_audit` | Commit |
|---|---|---|---|---|---|
| 1 | **Gihon** (`sgihon00001`, Sultan's Heir's domain) | `res://xanadu_open.tscn --drawn` | `"xanadu"`: Reworked as Sultan's Heir's domain & royal Mint (`coin`, `goldwork`, `brocade`, `fish`, `salted-fish`, `bread`, `tools`); harbour barges + `pack-glyptodont` trains | **25 / 0 / 0** (`--town=gihon_city` & `--town=gihon`) | `b155b7ccaf` |
| 2 | **Qiblai** (`skm4jjo2vl`, pop. 18,000) | `res://xanadu_open.tscn --drawn` | `"qiblai"` + `"yuni"`: Eight-Spoke Mandala (`books`, `candles`, `goldwork`, `cloth`, `bread`, `tools`) + Yuni West Oilfield `LC-06` (`crude-oil`, `kerosene`, `petrol`) | **25 / 0 / 0** (`--town=qiblai`) | `3cc7eee302` |
| 3 | **Lightwall / Lāitwāl** (`slaitwal0001`, pop. 5,000) | `res://xanadu_open.tscn --drawn` | `"laitwal"`: 4-Band Glazier Cliff-Wall & Sinter-Lake Bench (`opal`, culturally exclusive `moonglass`, `glass`, water-driven `lenses`, `fish`, `bread`) | **25 / 0 / 0** (`--town=lightwall`) | `6a09b552c7` |
| 4 | **Strongbow** (`sfgtxw10kr`, pop. 7,000) | `res://xanadu_open.tscn --drawn` | `"xanadu"`: Arcology Foot & T1–T3 Salvage Hub w/ `sweet-hypatia` (`scrap`, `iron`, `tools`, `barrels`, `furniture`, `dyed-cloth`, `bread`) | **25 / 0 / 0** (`--town=strongbow`) | `967949687f` |
| 5 | **Tuatara** (`szv27b2reu`, pop. 3,000) | `res://xanadu_open.tscn --drawn` | `"lizardmen"` (`metal: 1`): East Coil non-ferrous copper/bronze diggings, `solar_salt`, shore weirs, `coil_tally` coinless allotment accounts, `rift-pack-hexapod` trains | **25 / 0 / 0** (`--town=tuatara`) | `4bb0ae6686` |
| 6 | **Komodo** (`spnqhezhiw`, pop. 3,000) | `res://xanadu_open.tscn --drawn` | `"lizardmen"` (`metal: 1`): Mounted alongside Tuatara instead of Gila; East Coil tin placers, bronze smithing, sea weirs, reed mats & tar-poultice | **25 / 0 / 0** (`--town=komodo`) | `4bb0ae6686` |
| 7 | **Shel-Hīru** (`shel-hirw`, pop. 700) | `res://xanadu_open.tscn --drawn` | `"xanadu"`: Kimr-descended glyptodont-herding pueblo (`XaKimrPueblo`, `fodder`, `leather`, `tack`, `cheese`, `bread`) | **25 / 0 / 0** (`--town=shel_hiru`) | `898f9f1192` |
| 8 | **Shāh-Isṭabal** (`shahi-istabal`, pop. 2,000) | `res://xanadu_open.tscn --drawn` | `"xanadu"`: Tri-cultural Crown + East Bowl Dasri + West Free Dasri royal horse & herds town (`fodder`, `milk`, `cheese`, `butter`, `tack`, `tools`, `bread`) | **25 / 0 / 0** (`--town=shah_istabal`) | `898f9f1192` |
| 9 | **Krimsan-Grōbh** (`timbar`, pop. 2,200) | `res://xanadu_open.tscn --drawn` | `"xanadu"`: Redesigned Lower Lake lacquerware center w/ 16-panel `XaLacquerPark`, `xa_temple_palopo` & `Sekriḍ` `monk_crimson` (`lacquersap`, `lacquer`, `lacquerware`, `ship-timber`, `cacaocake`, `fish`) | **25 / 0 / 0** (`--town=krimsan_grobh`) | `898f9f1192` |
| 10 | **Thalaba & Dalab Bio-Hub** (`shvo49k0y2`, pop. 2,424) | `res://xanadu_open.tscn --drawn` | `"xanadu"` + `"dalab"`: 8-Zone Bio-Hub on Thalaba's East Bench (`inferior-biogel`, `genecraft`, `medicine`, `herbs`, `hearthseed`, `hearth-wax`, 6 `3.8 m` `mpfb_giant`s, live `KMods` Flesh-Shaper clinic) + Salphar `sulfur`, 3 Threshing Floors & Rare Devisers' `instruments` | **25 / 0 / 0** (`--town=thalaba`) | `53baaa7516` |
| 11 | **Darling** (`kf-darling`, pop. 2,000) | `res://se_basins_open.tscn` | `"yuni"`: Multi-storey circular scrap Ranger HQ (`ysc_rangers_hall`), 3D `grain` & `sweet-potato` crops + salvaged Ancient condensers/flumes on End-Cap Hulk steps 4..10 growing **60.4% (~2/3)** of food locally, Breakers' Yard `scrap`/`iron`/`tools`, `bactrian-camel` (`Slot_Tack_YuniGuild`) caravans | **25 / 0 / 0** (`--town=darling`) | `8db4a3fb90` |
| 12 | **Guari** (`guari`, pop. 8,516, +3,503.4 m) | `res://ehighlands.tscn` & `res://guari.tscn` | `"guari"`: Puna `snowpotato` & `grain` terraces, backstrap looms & yungas `dyed-cloth`/`clothes`, royal silver parting & `silverwork`, blowpipe copper/`bronze`/`tools`, kaolin `pottery`, stone `qollqa`s, `tiguantin`/`izani` `KPerson` names, `khipu_tribute` `KMoney`, `llama` caravans | **25 / 0 / 0** (`--town=guari`) | `b26307ca25` |

4. **7-Region Economic Tune & Consolidated Terrain-Routed Highway Network (`baa58c58d2`)**:
   - Tuned **528 settlements** (~677,000 combined urban + `prov.*` rural/nomad population) across **Greater Xanadu**, **SE Basins**, **SE Desert**, **East Badlands**, **East Abyss**, **Eastern Highlands**, and **The Tiers**, incorporating all lore updates, Gihon as Sultan's Heir's domain, Lower Lake (`Shel-Hīru`, `Shāh-Isṭabal`, `Krimsan-Grōbh`), Thalaba & Dalab Bio-Hub special goods (`inferior_biogel`, `genecraft`, `medicine`, `herbs`, `hearthseed`, `wax`, `instruments`), Darling (~2/3 local End-Cap Hulk food), Hullfall (W9), Yuni City, Guari, Lizardman strict autarky, nomad tribes, and outlaw bands.
   - Verified 120-day live 7-region mass-conservation simulation and comparative-advantage trade (`core/region/tests/test-macro-east-tune-and-highways.js`: **`36 passed, 0 failed`**).
   - Generated consolidated, terrain-routed modern & Ex-Ancient highway networks (`openworld/macro-highways.json`, `godot/data/sim/macro_east_trade_and_highways.json`, `openworld/ancient-roads-draft.json`): Tier 1 (`7.5–9.0 m`) > Tier 2 (`4.5–6.0 m`) > Tier 3 (`2.5–3.5 m`), Yuni pass highway routed via waystations, Trickster's House -> Verge terrain-following, parallel corridors consolidated, and Rift/Catch surface Ex-Ancient alignments strictly limited to `Strongbow <-> Theodiga` (partly maintained), `-> the Pile` (very ruined), and `Shelf -> Chimes / Hub 02` (all other Rift/Catch Ancient transit underground through the Line).

---

## 2. `"basis": "estimate"` Recipes & `gathered` Entries in `godot/krator/sim/registry.json` for Owner Review

All `registry.json` integrity checks (`ktown_registry_test.gd`: **`91 passed, 0 failed`**) pass with `0` errors:

| Recipe / Entry | Used By | Inputs -> Outputs (kg) | `min` / `hold_h` | Station & Gate |
|---|---|---|---|---|
| `opal_mine` | Lightwall | *(seam cutting)* -> `opal` 1.0 | 600 min | `mine_face`, `extraction_2` |
| `solar_salt` | Tuatara & Komodo | `water` 8.0 -> `salt` 1.0 | 30 min | `evaporation_pan` / `field`, `extraction_1` |
| `dyed_silk` | Mav's Refuge | `spider-silk\|silk-cloth` 1.0, `siphon-wax\|dye-tropical` 0.25, `fuelwood` 0.5, `water` 4.0 -> `dyed-silk` 1.0 | 30 min, 24 h hold | `dye_vat`, `textiles_1` |
| `charcoal_wood` | Skywatch | *(forest felling + clamp)* -> `charcoal` 1.0 | 15 min | `charcoal_clamp`, `extraction_1` |
| `birch_tar_wood` | Skywatch | *(bark stripping + retort)* -> `pitch-tar` 1.0 | 36 min | `tar_kiln`, `chemistry_1` |
| `tandoor_bread` | Skywatch | `flour` 1.0, `water` 0.6, `salt` 0.02, `charcoal` 0.35 -> `flatbread` 1.3 | 12 min | `hearth` / `bread_oven`, `food_1` |
| `samovar_chai` | Skywatch | `tea\|herbs` 0.03, `water` 1.0, `charcoal` 0.1 -> `chai` 1.0 | 12 min | `hearth` / `kitchen`, `food_1` |
| `pass_arrack` | Skywatch | `grain` 2.0, `fruit` 1.5, `water` 4.0, `charcoal` 1.0 -> `spirits` 1.0 | 60 min | `pot_still`, `food_2` |
| `tar_poultice` | Skywatch, Lizardmen | `herbs` 0.5, `pitch-tar` 0.4, `salt` 0.1 -> `poultice` 1.0 | 60 min | `apothecary_bench`, `medicine_1` |
| `cotton_cloth` | Skywatch | `cotton` 1.2 -> `cloth` 1.0 | 600 min | `loom`, `textiles_2` |
| `bronze_tools` | Skywatch, Lizardmen | `bronze` 1.2, `charcoal` 1.0, `pitch-tar` 0.1 -> `tools` 1.0 | 360 min | `forge`, `metal_1` |
| `brass_optics_cast` | Skywatch | `bronze` 0.7, `lens-blanks` 0.35, `charcoal` 0.5 -> `instruments` 1.0 | 60 min | `clockmaker_bench` / `forge`, `instruments_2` |
| `optics_fitted` | Skywatch | `lens-blanks` 0.4, `precision-parts` 0.4, `bronze` 0.3 -> `instruments` 1.0 | 60 min | `clockmaker_bench`, `instruments_2` |
| `almanacs_folio` | Skywatch | `palm-folio` 1.1, `charcoal` 0.1 -> `books` 1.0 | 45 min | `print_press` / `scribe_desk`, `paper_2` |
| `almanacs_observatory` | Skywatch | `palm-folio` 1.0, `lens-blanks\|precision-parts` 0.15 -> `books` 1.0 | 60 min | `print_press` / `scribe_desk`, `instruments_2` |
| `gathered`: `lens-blanks`, `palm-folio`, `precision-parts` | Skywatch | Imported Roketstad optical/escapement blanks & Jimjam palm-paper reams | — | `gathered` list |
