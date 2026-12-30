# Krator Master Scope & Plan Index (`371` Documents)

> **Living Index Rule:** Update this file whenever a new scope, proposal, or plan is drafted, approved, queued, superseded, or shipped.
> **Last Census:** `2026-12-05` (`gemini-garments` @ `6d6ef2508` / `godot-unity` @ `230cb54e5` / `main` @ `12b4e8f09`)
> **Totals:** `10` active build scopes (`2` approved/queued, `8` awaiting review) · `12` shipped build-wave scopes · `20` repo canonical scopes (`core/region/`, `openworld/`) · `26` regional/settlement proposals · `282` repo `PLAN` files · `21` brain garment/runtime plans.

---

## 1. Active Build-Wave Scopes (`10` — Queued & Awaiting Review)

### A. Approved & Queued (Not Started)

| Scope | Artifact | Status | Key Locked Decisions |
|---|---|---|---|
| **Bandits, Screamers & Mercenaries** | [bandits_screamers_mercs_scope.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/bandits_screamers_mercs_scope.md) | **APPROVED · QUEUED** | Mercs spread into home cultures (no standalone `mercenaries` people); Screamer captive-pen hoist station stays; `bf_nazar_chainbreaker` -> BF-10 & `bf_fume_gang` -> BF-09 fixed. `39` tiers (`468` fits), `14` stations, `52` props. |
| **Port Mira & Hookfleet Polity** | [port_mira_scope.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/port_mira_scope.md) | **APPROVED · QUEUED** | Godot-native scene(s) only (no Three.js twin); whole Hookfleet polity (`9,000` locked pop: Port Mira, Karena, Pharos Mira, Brinehook, cane/`Ranj` slopes) in one build; tri-script `Hykkousik`/`Izani`/`Hikau` plaques. |

### B. Awaiting Owner Review

| Scope | Artifact | Domain | Headline Deliverables & Main Open Questions |
|---|---|---|---|
| **Empire of Iziz & Vassals** | [iziz_vassals_scope.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/iziz_vassals_scope.md) | Fits, Props, Stations, Textures, Anims | `~25` tiers (incl. `6` MC-02 Watch), `49` ported + `21` new props/edibles, `10` stations, `9` patterns, `18` clips, `6` combat profiles. *Needs:* Hook governor name; Isla de Karbon timing. |
| **Hykkousoi & Scyvoi (Borunsa)** | [hykkousoi_scyvoi_scope.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/hykkousoi_scyvoi_scope.md) | Fits, Props, Stations, Textures, Anims, Mounts | `24` tiers + `5` hero/PC (`gill_safe` Hykkousoi + MC-08 Scyvoi), `35` props/edibles, `16` stations, `8` patterns, `23` clips (incl. salamander riding), Borunsa fauna/chariots. *Needs:* 3 Scyvoi hero names; Hykkousoi religion. |
| **The Iron Republic** | [republic_scope.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/republic_scope.md) | Fits, Props, Stations, Textures, Anims | `21` v2 tiers (incl. `6` MC-01 Frikompanier), `34` props/edibles, `8` hydro/science stations, `8` patterns (retiring stale Tlingit formline), `14` clips, `4` combat profiles. *Needs:* Roketstad pop (`10k`/`15k`/`32k`); Speaker & Astronomer names. |
| **Ruins & Dungeon Exploration** | [ruins_dungeons_scope.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/ruins_dungeons_scope.md) | Gameplay Systems + Content (Godot) | 6 phases starting w/ Tiguantin First Monastery MVP: `kdelve_move` (climb/ladder/rope/swim), `kcavelight` port, `kloot`, `kdelve_edits` save, Ancient traps, `5` stations. *Needs:* MVP site; finite vs respawning loot; Historian colour. |
| **Pilgrimages & Diplomacy** | [pilgrimage_diplomacy_scope.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/pilgrimage_diplomacy_scope.md) | Gameplay Systems + Content (Godot) | 9 phases starting w/ `365`-day `kcalendar.gd`: observances, walking cohorts, shrine stamps, `6` locked treaties, missing Tier-A polities, `21` tiers, `30` props, `8` stations, `14` clips. *Needs:* Undefined religions; hostages/gifts/truce rules. |
| **War & War Camps** | [war_camps_scope.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/war_camps_scope.md) | Gameplay Systems + Content (Godot + Sim) | 7 phases (`W0–W6`): `KCAMP.army`, `rows` castra, MVP Hook legion camp, `KCombatFormation`, 3-tier battle LOD (`<=40` live/side), sieges, `SIM.contract`, `5` camp stations, `12` clips. *Needs:* Can wars wake without player; Izani shields status. |
| **Unimplemented Trade Goods (`64 / 118`)** | [unimplemented_trade_goods_scope.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/unimplemented_trade_goods_scope.md) | Trade Cargo `.glb`s & Packaging | All `64` missing goods from `trade-gemini.json` across 4 batches (`T1–T4`) + `118/118` `CANONICAL_TRADE_GOOD_MAP` in `item_catalog.gd` + `10` missing packaging triads (`48 -> 58`). |
| **Remaining Unscoped Peoples & Lore Factions (Excl. Ria Valley)** | [remaining_peoples_and_lore_gaps_scope.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/remaining_peoples_and_lore_gaps_scope.md) | Fits, Props, Stations, Trailside, Anims | `9` remaining unscoped groups (Shumar, Talovolci & Vrivolci Giants, Frogmen, Yeti/Khaayken & Sasquatch, Tungang & Glaziers, Yonni & Moleshelf, Hush-Kin, South Rim Cliff People & Kraghoul, Extraplanars). *Group 9 (Court of the Amber Seal) SHIPPED.* |

---

## 2. Shipped Build-Wave Scopes (`12` Completed Artifacts)

| Scope | Artifact | Status |
|---|---|---|
| **Lower Ria & Upper Ria Dynasties v3 (SE Asian × African, Rank 1–4 Pinnacled/Nāga/Swan Helms)** | [ria_dynasties_garment_and_arms_scope.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/ria_dynasties_garment_and_arms_scope.md) | **SHIPPED** (`24` M+F tiers, `4` procedural props, `8` PBR swatches) |
| **Visionary Order of the Needle (*Seers*) & Court of the Amber Seal** | [order_of_the_needle_refinement.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/order_of_the_needle_refinement.md) | **SHIPPED** (`10` M+F tiers = `120` fits, `14` props/edibles, `6` stations, `4` trailside, `6` clips, `1` combat profile; `0%` ferrous iron verified) |
| **Zeijani, Andarū, Islanders, Hookfleet, Throne & Mariners/Pirates** | [zeijani_andaru_ring_sea_scope.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/zeijani_andaru_ring_sea_scope.md) | **SHIPPED** (`385681d6a` / `923006315`) |
| **Fleet-Born (`!Flīt-!Bōn`), Shore-Kin & Deep-Ward (`godot/deep_ward.tscn`)** | [fleet_born_and_deep_ward_scope.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/fleet_born_and_deep_ward_scope.md) | **SHIPPED** (`f1f1b64d2` / `923006315`) |
| **Voth, Twin Arcologies (`Drum` & `Torus`) & Eternal State / Farport / Hayrant** | [voth_arcologies_and_eternal_state_scope.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/voth_arcologies_and_eternal_state_scope.md) | **SHIPPED** (`4a8838140` / `05f2feeab`) |
| **Eastern Highlands Props, Furniture, Fauna & Animations** | [ehighlands_props_and_animations_scope.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/ehighlands_props_and_animations_scope.md) | **SHIPPED** |
| **Jimjam, Ardent, The Cut, Catch/Bowl & Stalker Range Props/Stations/Fauna** | [jimjam_ardent_cut_catch_bowl_stalker_prop_scope.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/jimjam_ardent_cut_catch_bowl_stalker_prop_scope.md) | **SHIPPED** |
| **Lizardmen, Dalab, Fellgangs & Kimr Props & World-Kits** | [lizardmen_dalab_fellgangs_kimr_prop_scope.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/lizardmen_dalab_fellgangs_kimr_prop_scope.md) | **SHIPPED** |
| **Oidong, High Rift & Xanadu Props, Stations & Fauna** | [oidong_highrift_xanadu_prop_scope.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/oidong_highrift_xanadu_prop_scope.md) | **SHIPPED** |
| **Utari-Kuran (`Hueru-Kuran`, `Timpar-Kuran`, `Hayrant`) Wardrobes** | [utari_kuran_wardrobe_scope.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/utari_kuran_wardrobe_scope.md) | **SHIPPED** |
| **Xanadu Caravaneers & Catch/Twins Trail-Stops** | [xanadu_caravaneers_catch_twins_stops_scope.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/xanadu_caravaneers_catch_twins_stops_scope.md) | **SHIPPED** |
| **Yuni + Geomancers, Dasri/East Abyss + Coyotes, Beast Riders + Painted Men + Korona** | [yuni_abyss_korona_props_anims_items_fits_scope.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/yuni_abyss_korona_props_anims_items_fits_scope.md) | **SHIPPED** |

---

## 3. Canonical Repo Scopes (`20` Docs in `core/region/` & `openworld/`)

| File | Scope Subject | Status / Rulings |
|---|---|---|
| [core/region/CONTINENTAL-SCOPE.md](file:///C:/Users/travi/Documents/krator-garments/core/region/CONTINENTAL-SCOPE.md) | Unified Continental Scope, Workshop Model & Decision Matrix | **LOCKED** (`114` Rulings) |
| [core/region/RING-SEA-SCOPE.md](file:///C:/Users/travi/Documents/krator-garments/core/region/RING-SEA-SCOPE.md) | Ring Sea Population, Provinces & Economy | **LOCKED** (`28` Rulings; Ruling #12 Hookfleet updated to `9,000`) |
| [core/region/CROOK-RIA-SCOPE.md](file:///C:/Users/travi/Documents/krator-garments/core/region/CROOK-RIA-SCOPE.md) | Exterior Coast & Northern Margin (`The Crook`, `Shroudhills`, `Ria Valley`) | **LOCKED** |
| [core/region/DALAB-SCOPE.md](file:///C:/Users/travi/Documents/krator-garments/core/region/DALAB-SCOPE.md) | Greater Dalab & Frogmen Border | **LOCKED** |
| [core/region/FREE-CLANS-SCOPE.md](file:///C:/Users/travi/Documents/krator-garments/core/region/FREE-CLANS-SCOPE.md) | Free Clans of Ardent (`FC1–FC4`) | **LOCKED** |
| [core/region/WEST-RIFT-SCOPE.md](file:///C:/Users/travi/Documents/krator-garments/core/region/WEST-RIFT-SCOPE.md) | West Rift Preliminary Population & Economy | **BASELINE** (synthesized in `PROPOSAL-WEST-RIFT.md`) |
| [core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md](file:///C:/Users/travi/Documents/krator-garments/core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md) | Bandit Factions (`BF-01..10`), Pirate Coves (`PF-01..06`) & Bounties | **APPROVED** (Rulings `#90–94`) |
| [core/region/CONTRABAND-LAW-PENAL-SCOPE.md](file:///C:/Users/travi/Documents/krator-garments/core/region/CONTRABAND-LAW-PENAL-SCOPE.md) | Smuggling, Contraband, Law, Courts & Penal Labor | **LOCKED** (Rulings `#108–110`) |
| [core/region/CONVOY-LOGISTICS-SCOPE.md](file:///C:/Users/travi/Documents/krator-garments/core/region/CONVOY-LOGISTICS-SCOPE.md) | Physical Caravan, Canal-Barge & Maritime Convoy Sim | **LOCKED** (Rulings `#105–107`) |
| [core/region/ESPIONAGE-DIPLOMACY-SCOPE.md](file:///C:/Users/travi/Documents/krator-garments/core/region/ESPIONAGE-DIPLOMACY-SCOPE.md) | Espionage, Legations (`A/B/C`), Pouches & `6` Treaty Kinds | **LOCKED** (Rulings `#111–114`) |
| [core/region/GEOMANCER-SCOPE.md](file:///C:/Users/travi/Documents/krator-garments/core/region/GEOMANCER-SCOPE.md) | Geomancer Technate, Oil, Rare-Earths & Deep Bores | **APPROVED** (Rulings `#19, #30, #44–47, #50, #70, #82`) |
| [core/region/MERCENARIES-SCOPE.md](file:///C:/Users/travi/Documents/krator-garments/core/region/MERCENARIES-SCOPE.md) | Mercenary Companies (`MC-01..12`), `10` Bourses & Contracts | **APPROVED** (Rulings `#85–88`) |
| [core/region/MONASTERY-NETWORK-SCOPE.md](file:///C:/Users/travi/Documents/krator-garments/core/region/MONASTERY-NETWORK-SCOPE.md) | Order of Historians (`HM-xx`) Monastery & Sanctuary Network | **APPROVED** (Rulings `#33, #64, #70–73, #79, #83, #89`) |
| [core/region/MULTI-KIT-SCOPE.md](file:///C:/Users/travi/Documents/krator-garments/core/region/MULTI-KIT-SCOPE.md) | Multi-Kit Settlements & Dynamic Architectural Unlocks | **APPROVED** |
| [core/region/NORTHERN-CARTELS-SCOPE.md](file:///C:/Users/travi/Documents/krator-garments/core/region/NORTHERN-CARTELS-SCOPE.md) | *Visionary Order of the Needle (Seers / Flux-Seers / Compass-Seers)* & *Court of the Amber Seal* | **LOCKED · REFINED** (Rulings `#102–104, #108` + `2026-12-03` Seers Canon) |
| [core/region/RELICS-SCOPE.md](file:///C:/Users/travi/Documents/krator-garments/core/region/RELICS-SCOPE.md) | Ancient Relics (`RC-1..6`), Tiers `T1–T4` & `relicEdits` | **APPROVED · LOCKED** (Rulings `#52–57, #70, #73, #84`) |
| [core/region/SETTLEMENT-MIGRATION-SCOPE.md](file:///C:/Users/travi/Documents/krator-garments/core/region/SETTLEMENT-MIGRATION-SCOPE.md) | Player Settlement Demography, Migration & Colonization | **APPROVED** (Rulings `#95–98`) |
| [openworld/TRADE-SCOPE.md](file:///C:/Users/travi/Documents/krator-garments/openworld/TRADE-SCOPE.md) | Resource & Trade Changes Scope (`1,038` lines) | **CANON BASELINE** |
| [openworld/LEY-LINES-SCOPE.md](file:///C:/Users/travi/Documents/krator-garments/openworld/LEY-LINES-SCOPE.md) | Ley Lines & Megalith Network | **ACTIVE** |
| [openworld/SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md](file:///C:/Users/travi/Documents/krator-garments/openworld/SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md) | South Rim Warm Benches, Raider Pueblo & Cliff People | **ACTIVE** |

---

## 4. Regional & Settlement Simulation Proposals (`26` Docs)

- **Ring Sea & The Throne (`6`):**
  - [PROPOSAL-HYKKOUSOI.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PROPOSAL-HYKKOUSOI.md) · [PROPOSAL-RING-ISLES.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PROPOSAL-RING-ISLES.md) · [PROPOSAL-THRONE.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PROPOSAL-THRONE.md) · [PROPOSAL-VOTH.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PROPOSAL-VOTH.md) · [PROPOSAL-IZIZ-EXCLAVES.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PROPOSAL-IZIZ-EXCLAVES.md) · [settlements/hook/PROPOSAL-METROPOLIS.md](file:///C:/Users/travi/Documents/krator-garments/settlements/hook/PROPOSAL-METROPOLIS.md)
- **Inner Crater, Highlands & Raiders (`6`):**
  - [PROPOSAL-IRON-REPUBLIC.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PROPOSAL-IRON-REPUBLIC.md) · [PROPOSAL-ARDENT-JIMJAM.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PROPOSAL-ARDENT-JIMJAM.md) · [PROPOSAL-BEAST-RIDERS.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PROPOSAL-BEAST-RIDERS.md) · [PROPOSAL-COYOTE-OUTLANDS.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PROPOSAL-COYOTE-OUTLANDS.md) · [PROPOSAL-JABAL-EAST-NOMADS.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PROPOSAL-JABAL-EAST-NOMADS.md) · [PROPOSAL-RAIDING-FACTIONS.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PROPOSAL-RAIDING-FACTIONS.md)
- **West Rift, Shumar & Dalab (`4`):**
  - [PROPOSAL-WEST-RIFT.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PROPOSAL-WEST-RIFT.md) · [PROPOSAL-SHUMAR.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PROPOSAL-SHUMAR.md) · [PROPOSAL-NORTH-DALAB-FROGMEN.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PROPOSAL-NORTH-DALAB-FROGMEN.md) · [PROPOSAL-GUARI-TALOVOLCI.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PROPOSAL-GUARI-TALOVOLCI.md)
- **South, Xanadu & East Abyss (`6`):**
  - [PROPOSAL-XANADU.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PROPOSAL-XANADU.md) · [PROPOSAL-CATCH.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PROPOSAL-CATCH.md) · [PROPOSAL-LIZARDMEN.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PROPOSAL-LIZARDMEN.md) · [PROPOSAL-LONGSONG-PINNACLE.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PROPOSAL-LONGSONG-PINNACLE.md) · [PROPOSAL-EAST-ABYSS-YUNI.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PROPOSAL-EAST-ABYSS-YUNI.md) · [PROPOSAL-SOUTH-INTEGRATION.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PROPOSAL-SOUTH-INTEGRATION.md)
- **North Rim, Eternal State, Crook/Ria & Ancient's Valley (`4`):**
  - [PROPOSAL-ETERNIANS.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PROPOSAL-ETERNIANS.md) · [PROPOSAL-CROOK-RIA-BRAINSTORM.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PROPOSAL-CROOK-RIA-BRAINSTORM.md) · [PROPOSAL-YETI-SASQUATCH-NE.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PROPOSAL-YETI-SASQUATCH-NE.md) · [PROPOSAL-YUSAR-ANCIENTS-VALLEY.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PROPOSAL-YUSAR-ANCIENTS-VALLEY.md)

---


---

## 5. Repository Plans (`282` Files)


### Root Architecture & Platform Plans (`5`)

| File | Lines | Title |
|---|---:|---|
| [GODOT-LOOK-PLAN.md](file:///C:/Users/travi/Documents/krator-garments/GODOT-LOOK-PLAN.md) | `876` | Krator in Godot: the look plan |
| [GODOT-PLAN.md](file:///C:/Users/travi/Documents/krator-garments/GODOT-PLAN.md) | `952` | Krator to Godot: the audit and the port plan |
| [MODULARITY-PLAN.md](file:///C:/Users/travi/Documents/krator-garments/MODULARITY-PLAN.md) | `543` | Modularity plan: move shared code off kits and settlements onto core |
| [docs/archive/OPTIMIZATION-PLAN-2026-11-10.md](file:///C:/Users/travi/Documents/krator-garments/OPTIMIZATION-PLAN-2026-11-10.md) | `253` | Krator Optimization Analysis & Implementation Plan (2026-11-10) |
| [PERF-PLAN.md](file:///C:/Users/travi/Documents/krator-garments/PERF-PLAN.md) | `123` | Krator: the optimization plan for the next all-builds rebuild (2026-11-10) |

### STAGE-8 (`1`)

| File | Lines | Title |
|---|---:|---|
| [STAGE-8/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/STAGE-8/PLAN.md) | `343` | Stage 8, the all-builds rebuild: the plan |

<details>
<summary><strong>core (18 plans)</strong></summary>

| File | Lines | Title |
|---|---:|---|
| [core/atmos/SKY-PLAN.md](file:///C:/Users/travi/Documents/krator-garments/core/atmos/SKY-PLAN.md) | `485` | core/atmos: one sky for every world (plan) |
| [core/audio/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/core/audio/PLAN.md) | `270` | core/audio: the sound module and the Audio Lab (plan, 2026-10-28) |
| [core/camp/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/core/camp/PLAN.md) | `703` | core/camp: bands, camps and the journeys between them (plan, 2026-10-20; owner's answers 2026-10-26) |
| [core/charactermodels/ACTIVITIES-PLAN.md](file:///C:/Users/travi/Documents/krator-garments/core/charactermodels/ACTIVITIES-PLAN.md) | `231` | Activities to clips: the plan (2026-11-25; steps 1-3 done the same day) |
| [core/city/cavern/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/core/city/cavern/PLAN.md) | `93` | core/city/cavern: the cavern setting (plan, 2026-11-11) |
| [core/city/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/core/city/PLAN.md) | `151` | core/city: the city-layout module (plan, owner 2026-10-14) |
| [core/coast/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/core/coast/PLAN.md) | `263` | core/coast (`KCOAST`): natural coastlines for the open world |
| [core/hamlet/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/core/hamlet/PLAN.md) | `285` | core/hamlet: the hinterland settlements module (plan, 2026-10-18) |
| [core/materials/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/core/materials/PLAN.md) | `2369` | The material library: plan |
| [core/simulation/PLAN-LIZARDMEN.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PLAN-LIZARDMEN.md) | `158` | The Lizardmen: the settlements and the tune, the plan of work (2026-11-17) |
| [core/simulation/PLAN-MONEY.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PLAN-MONEY.md) | `308` | Money in the sim: research and a proposal (2026-11-02; the owner's answers 2026-11-03; **M0 built 2026-11-03** |
| [core/simulation/PLAN-PILGRIMS.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PLAN-PILGRIMS.md) | `59` | `core/simulation` — Liturgical Cycles, Observances, Pilgrimages & The Great Pilgrim's Market |
| [core/simulation/PLAN-POLITICS.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PLAN-POLITICS.md) | `204` | Politics: a draft (not built) |
| [core/simulation/PLAN-RIDING.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PLAN-RIDING.md) | `405` | Riding: people and cargo aboard moving vehicles (plan, 2026-11-11) |
| [core/simulation/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/core/simulation/PLAN.md) | `873` | World Simulation Layer: standardization plan |
| [core/terrain/STRATA-PLAN.md](file:///C:/Users/travi/Documents/krator-garments/core/terrain/STRATA-PLAN.md) | `170` | Strata: the plan (draft, 2026-10-23) |
| [core/world/PLAN-MICRO.md](file:///C:/Users/travi/Documents/krator-garments/core/world/PLAN-MICRO.md) | `227` | core/world micro-relief: the land a DEM shows (PLAN-MICRO) |
| [core/world/PLAN-RELIEF.md](file:///C:/Users/travi/Documents/krator-garments/core/world/PLAN-RELIEF.md) | `690` | core/world relief: the land below the model's 2 km (plan) |

</details>


<details>
<summary><strong>openworld (20 plans)</strong></summary>

| File | Lines | Title |
|---|---:|---|
| [openworld/catch-bowl/PLAN-BANDS.md](file:///C:/Users/travi/Documents/krator-garments/openworld/catch-bowl/PLAN-BANDS.md) | `128` | The Bowl's bands on the move: camps that strike, march, pitch and live off the land (plan, 2026-11-30) |
| [openworld/catch-bowl/PLAN-BLUEPRINTS.md](file:///C:/Users/travi/Documents/krator-garments/openworld/catch-bowl/PLAN-BLUEPRINTS.md) | `783` | The Bowl's places on their ground: site blueprints and sim deployment plans (plan, 2026-11-29) |
| [openworld/catch-bowl/PLAN-HAZARDS.md](file:///C:/Users/travi/Documents/krator-garments/openworld/catch-bowl/PLAN-HAZARDS.md) | `290` | The Catch, the Bowl, the Godsgate and the Stalker Range: the hazards (plan, revised 2026-11-24) |
| [openworld/catch-bowl/PLAN-RAIDS.md](file:///C:/Users/travi/Documents/krator-garments/openworld/catch-bowl/PLAN-RAIDS.md) | `178` | Bandits and Stalkers against the caravans (plan, 2026-11-24) |
| [openworld/catch-bowl/PLAN-SETPIECES.md](file:///C:/Users/travi/Documents/krator-garments/openworld/catch-bowl/PLAN-SETPIECES.md) | `135` | Setpieces: the Twins' two trails, their named stops, and the Catch's own (plan, 2026-11-24) |
| [openworld/catch-bowl/PLAN-SIM.md](file:///C:/Users/travi/Documents/krator-garments/openworld/catch-bowl/PLAN-SIM.md) | `731` | The Catch, the Bowl, the Godsgate and the Stalker Range on the simulation (plan, 2026-11-24) |
| [openworld/catch-bowl/PLAN-SITES.md](file:///C:/Users/travi/Documents/krator-garments/openworld/catch-bowl/PLAN-SITES.md) | `593` | The site plans across the four provinces (plan, revised 2026-11-24) |
| [openworld/catch-bowl/PLAN-TERRAIN.md](file:///C:/Users/travi/Documents/krator-garments/openworld/catch-bowl/PLAN-TERRAIN.md) | `662` | The Catch, the Bowl, the SE outer wall and the Stalker Range: the terrain survey and the pitfall register |
| [openworld/catch-bowl/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/openworld/catch-bowl/PLAN.md) | `827` | One region: the Catch, the Bowl, the SE outer wall, the Stalker Range, the Stalker Gate and the Twins |
| [openworld/iziz-cluster/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/openworld/iziz-cluster/PLAN.md) | `41` | The Iziz cluster: the plan |
| [openworld/oidong-highrift/PLAN-MONASTERY.md](file:///C:/Users/travi/Documents/krator-garments/openworld/oidong-highrift/PLAN-MONASTERY.md) | `128` | Longsong in the Godot-native valley: the monastery, its people, its props and its vault |
| [openworld/oidong-highrift/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/openworld/oidong-highrift/PLAN.md) | `185` | The Oidong Valley and the High Rift: the plan |
| [openworld/outposts/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/openworld/outposts/PLAN.md) | `230` | The player's settlements (KOUTPOST): the plan |
| [openworld/pinnacle/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/openworld/pinnacle/PLAN.md) | `53` | Pinnacle: the plan |
| [openworld/PLAN-FAUNA.md](file:///C:/Users/travi/Documents/krator-garments/openworld/PLAN-FAUNA.md) | `331` | Fauna in the open world: animals, their behaviour, and game as a resource |
| [openworld/PLAN-SETTLEMENTS.md](file:///C:/Users/travi/Documents/krator-garments/openworld/PLAN-SETTLEMENTS.md) | `835` | Every built settlement into the open world: scope |
| [openworld/PLAN-SITES.md](file:///C:/Users/travi/Documents/krator-garments/openworld/PLAN-SITES.md) | `343` | Sites: settlements planned on the open world's ground (agreed 2026-11-09) |
| [openworld/PLAN-VOTH.md](file:///C:/Users/travi/Documents/krator-garments/openworld/PLAN-VOTH.md) | `188` | Voth into the open world: scope |
| [openworld/xanadu-oidong-highrift/PLAN-TWINS-CROSSING.md](file:///C:/Users/travi/Documents/krator-garments/openworld/xanadu-oidong-highrift/PLAN-TWINS-CROSSING.md) | `163` | The Twins crossing and the White Gills Hermitage in the open world (plan, 2026-11-16) |
| [openworld/xanadu-oidong-highrift/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/openworld/xanadu-oidong-highrift/PLAN.md) | `59` | Xanadu, Oidong and the High Rift: the plan |

</details>


<details>
<summary><strong>kits (42 plans)</strong></summary>

| File | Lines | Title |
|---|---:|---|
| [kits/ancient-transit/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/ancient-transit/PLAN.md) | `119` | kits/ancient-transit: the Ancients' transport infrastructure (plan, 2026-11-08) |
| [kits/ancients/targets/stonebow/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/ancients/targets/stonebow/PLAN.md) | `79` | Stonebow: the canyon-bridge arcology in the Chīng-Mā Shut-In (`kits/ancients/targets/stonebow`) |
| [kits/arcoforte/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/arcoforte/PLAN.md) | `97` | Arcoforte — the sea-cliff arcology (`kits/arcoforte`) |
| [kits/cascade/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/cascade/PLAN.md) | `111` | kits/cascade: the Cascade hydropowered industrial arcology kit (plan, 2026-11-24) |
| [kits/construction/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/construction/PLAN.md) | `26` | kits/construction: plan |
| [kits/coyote/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/coyote/PLAN.md) | `312` | The Coyote kit: the design plan (draft, 2026-11-16) |
| [kits/crops/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/crops/PLAN.md) | `145` | kits/crops: the Crops kit (plan, 2026-10-18) |
| [kits/dasri/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/dasri/PLAN.md) | `112` | The Dasri Kit: Design Plan (`kits/dasri`) |
| [kits/dilihan/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/dilihan/PLAN.md) | `33` | `kits/dilihan` — Vassal City Building Kit Plan (Dilihan / Dellu-Handu) |
| [kits/dzagh-vardzi/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/dzagh-vardzi/PLAN.md) | `61` | kits/dzagh-vardzi: Petty Gorge-Kingdoms of Dzagh-Vardzi (Vardzieti / Crookwash, K1-K7) — Plan |
| [kits/eternian/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/eternian/PLAN.md) | `324` | The Eternian kit: the design plan (draft, 2026-10-20) |
| [kits/extraplanar/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/extraplanar/PLAN.md) | `177` | kits/extraplanar: the Ancient's Valley's extraplanar entities (plan, 2026-11-09) |
| [kits/fauna/BIOME-FAUNA-PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/fauna/BIOME-FAUNA-PLAN.md) | `92` | Biome fauna plan (proposal, 2026-10-12) |
| [kits/fauna/PLAN-MESHY.md](file:///C:/Users/travi/Documents/krator-garments/kits/fauna/PLAN-MESHY.md) | `485` | kits/fauna: the Meshy upgrade pass (review and plan, 2026-11-01) |
| [kits/guari/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/guari/PLAN.md) | `175` | The Guari of Tiguantin: plan |
| [kits/hayrant/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/hayrant/PLAN.md) | `370` | `kits/hayrant` — Design Plan: The Hayrant Vassal Kit of the Western Outer Wall (`E6`) |
| [kits/hill-talei/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/hill-talei/PLAN.md) | `156` | The Hill Talei: plan |
| [kits/hueru-kuran/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/hueru-kuran/PLAN.md) | `67` | `kits/hueru-kuran` — Plan: The Hueru-Kuran ("Whale Clans") of Crookshore's Four Drowned Ejecta Craters |
| [kits/hush-kin/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/hush-kin/PLAN.md) | `71` | `kits/hush-kin` — Design Plan: The Hush-Kin (*Handspeak* Sanctuary Folk) of Silent Vales |
| [kits/kimr/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/kimr/PLAN.md) | `36` | The Kimr kit: the plan (2026-11-11) |
| [kits/korona/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/korona/PLAN.md) | `48` | The Korona & Silkhead Building Kit (`kits/korona/PLAN.md`) |
| [kits/kulanewa/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/kulanewa/PLAN.md) | `30` | `kits/kulanewa` — Implementation Plan & Core Adoption |
| [kits/marr/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/marr/PLAN.md) | `311` | Marr (`Porta Marr`): The Canal-Divided Ring Sea Port & Vassal Kit (`kits/marr`) |
| [kits/metropolis/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/metropolis/PLAN.md) | `215` | kits/metropolis: the test bed for the metropolis system (plan, 2026-11-02) |
| [kits/molu-che/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/molu-che/PLAN.md) | `29` | `kits/molu-che` — Implementation Plan & Core Adoption |
| [kits/painted-men/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/painted-men/PLAN.md) | `134` | `kits/painted-men` — Rework Design Plan: The Painted Men (`Payntja-Mana`) of the Northeast Danxia & Badland Cl |
| [kits/pylon/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/pylon/PLAN.md) | `254` | The Pylon kit: the design plan |
| [kits/qiblai/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/qiblai/PLAN.md) | `283` | The Qiblai kit: plan |
| [kits/resources/REBAKE-PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/resources/REBAKE-PLAN.md) | `111` | The geology rebake on scale model 5.1 (plan, 2026-11-03) |
| [kits/ria/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/ria/PLAN.md) | `53` | Ria Dynasty Architectural Kit (`kits/ria`) — Plan |
| [kits/shore-kin/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/shore-kin/PLAN.md) | `87` | Shore-Kin Vernacular Architectural Kit (`kits/shore-kin`) — Plan |
| [kits/shumari/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/shumari/PLAN.md) | `371` | The Shumari kit: the design plan (draft, 2026-11-17) |
| [kits/spider-lake/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/spider-lake/PLAN.md) | `68` | `kits/spider-lake` — Plan: The Silk Principality of Spider Lake (`1288, 220`) & Ham-Tsek (`1055, 219`) |
| [kits/tabisti/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/tabisti/PLAN.md) | `54` | Urban Tabisti Architectural Kit (`kits/tabisti`) — Design & Implementation Plan |
| [kits/talia/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/talia/PLAN.md) | `231` | The Talia kit: the design plan |
| [kits/tents/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/tents/PLAN.md) | `57` | kits/tents: plan |
| [kits/timpar-kuran/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/timpar-kuran/PLAN.md) | `142` | `kits/timpar-kuran` — Design Plan: The Timpar-Kuran ("Timber-Clans") of the Veiled Mountains |
| [kits/tungang/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/tungang/PLAN.md) | `1562` | The Tungang kit: the design plan (proposal, 2026-11-10) |
| [kits/xanadu/PLAN-SCRAP.md](file:///C:/Users/travi/Documents/krator-garments/kits/xanadu/PLAN-SCRAP.md) | `116` | Scrap Xanadu: the plan |
| [kits/yeti/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/yeti/PLAN.md) | `383` | The Yeti kit: the design plan (draft, 2026-10-25) |
| [kits/yonni/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/yonni/PLAN.md) | `59` | kits/yonni: Twin-Born Spear-Queens of Yonni & the Scoured Hills — Plan |
| [kits/zeijani/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/kits/zeijani/PLAN.md) | `819` | The Zeijani kit and Dhelv: the build plan |

</details>


<details>
<summary><strong>biomes (92 plans)</strong></summary>

| File | Lines | Title |
|---|---:|---|
| [biomes/abyssal-savannah/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/abyssal-savannah/PLAN.md) | `414` | abyssal-savannah: the plan (2026-10-26) |
| [biomes/ancientsvalley/PLAN-ANOMALIES.md](file:///C:/Users/travi/Documents/krator-garments/biomes/ancientsvalley/PLAN-ANOMALIES.md) | `295` | The Ancient's Valley: where physics fails (plan, 2026-11-02) |
| [biomes/ancientsvalley/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/ancientsvalley/PLAN.md) | `659` | The Ancient's Valley: the overlay (plan, revised 2026-11-03) |
| [biomes/arachnoids/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/arachnoids/PLAN.md) | `392` | arachnoids: the plan (locked design, 2026-11-22) |
| [biomes/arcflow/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/arcflow/PLAN.md) | `140` | arcflow: the plan (locked design, 2026-11-24) |
| [biomes/arch/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/arch/PLAN.md) | `680` | arch: the plan (proposal, 2026-11-11) |
| [biomes/batteredisle/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/batteredisle/PLAN.md) | `396` | batteredisle: the plan (locked design, 2026-11-23) |
| [biomes/catch/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/catch/PLAN.md) | `381` | The Catch: a closed basin (plan) |
| [biomes/clivobredos/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/clivobredos/PLAN.md) | `721` | clivobredos: the plan (proposal, 2026-11-02) |
| [biomes/compasshills/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/compasshills/PLAN.md) | `393` | compasshills: the plan (locked design, 2026-11-22) |
| [biomes/copperglacier/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/copperglacier/PLAN.md) | `181` | Copper Glacier: the plan |
| [biomes/crater-drylands/PLAN-STATIONS.md](file:///C:/Users/travi/Documents/krator-garments/biomes/crater-drylands/PLAN-STATIONS.md) | `166` | crater-drylands: more stations (plan, 2026-10-26) |
| [biomes/crook/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/crook/PLAN.md) | `419` | crook: the plan (locked design, 2026-11-22) |
| [biomes/cut/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/cut/PLAN.md) | `369` | cut: the plan (draft, 2026-10-23) |
| [biomes/dambasins/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/dambasins/PLAN.md) | `128` | The dam basins: an overlay (plan) |
| [biomes/deeps/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/deeps/PLAN.md) | `508` | deeps: the plan (proposal, 2026-11-02) |
| [biomes/doubledelta/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/doubledelta/PLAN.md) | `397` | doubledelta: the plan (locked design, 2026-11-21) |
| [biomes/drownlands/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/drownlands/PLAN.md) | `389` | drownlands: the plan (locked design, 2026-11-22) |
| [biomes/eastabyss/PLAN-STATIONS.md](file:///C:/Users/travi/Documents/krator-garments/biomes/eastabyss/PLAN-STATIONS.md) | `27` | eastabyss: the winding lakes (plan, 2026-10-23) |
| [biomes/ebadlands/PLAN-STATIONS.md](file:///C:/Users/travi/Documents/krator-garments/biomes/ebadlands/PLAN-STATIONS.md) | `92` | ebadlands: the transect as stations (plan 2026-10-23; built 2026-11-02, the final rebuild's pair 5) |
| [biomes/ehighlands/PLAN-PLATEAU.md](file:///C:/Users/travi/Documents/krator-garments/biomes/ehighlands/PLAN-PLATEAU.md) | `85` | The eastern highlands plateau, holistically: plan |
| [biomes/ehighlands/PLAN-STATIONS.md](file:///C:/Users/travi/Documents/krator-garments/biomes/ehighlands/PLAN-STATIONS.md) | `180` | ehighlands: the two stations (plan, 2026-10-23) |
| [biomes/farside/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/farside/PLAN.md) | `224` | farside: the plan (draft, 2026-10-23) |
| [biomes/firebliss/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/firebliss/PLAN.md) | `708` | The Firebliss Range: the plan (seed, 2026-11-09; the patera and its domes, 2026-11-12: section 11) |
| [biomes/galvanic/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/galvanic/PLAN.md) | `484` | galvanic: the plan (proposal, 2026-11-11) |
| [biomes/geyser/PLAN-STATIONS.md](file:///C:/Users/travi/Documents/krator-garments/biomes/geyser/PLAN-STATIONS.md) | `298` | geyser: more fields (plan, 2026-10-26) |
| [biomes/gills/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/gills/PLAN.md) | `814` | gills: the plan (proposal, 2026-11-02; re-sited and re-shaped the same day) |
| [biomes/godshearth/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/godshearth/PLAN.md) | `417` | Godshearth: the plan (2026-11-09) |
| [biomes/godstep/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/godstep/PLAN.md) | `573` | godstep: the plan (rewritten on scale model 5.1, 2026-11-03; the owner's answers folded in the same day) |
| [biomes/godthrone/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/godthrone/PLAN.md) | `384` | godthrone: the plan (draft, 2026-10-26) |
| [biomes/greatchasm/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/greatchasm/PLAN.md) | `409` | The Great Chasm: the plan (seed, 2026-11-09) |
| [biomes/greenstep/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/greenstep/PLAN.md) | `343` | greenstep: the plan (draft, 2026-11-06) |
| [biomes/hearths/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/hearths/PLAN.md) | `834` | hearths: the plan (proposal, 2026-11-02) |
| [biomes/highrift/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/highrift/PLAN.md) | `290` | highrift: the plan (written on scale model 5.1, 2026-11-03) |
| [biomes/hyperjungle/PLAN-LANDS.md](file:///C:/Users/travi/Documents/krator-garments/biomes/hyperjungle/PLAN-LANDS.md) | `420` | The hyperjungle's lands and the savannah rims (plan, 2026-10-26) |
| [biomes/hyperjungle/PLAN-STATIONS.md](file:///C:/Users/travi/Documents/krator-garments/biomes/hyperjungle/PLAN-STATIONS.md) | `68` | hyperjungle: more stations (plan, 2026-10-23) |
| [biomes/k-guilin/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/k-guilin/PLAN.md) | `209` | k-guilin: the plan (2026-10-26) |
| [biomes/korona/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/korona/PLAN.md) | `225` | biomes/korona: plan |
| [biomes/labyrinth/PLAN-GATE.md](file:///C:/Users/travi/Documents/krator-garments/biomes/labyrinth/PLAN-GATE.md) | `211` | The Gate: the Kimrs' ancestral arcology, its stacks, and the Labyrinth's station 1 (plan, 2026-11-11) |
| [biomes/labyrinth/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/labyrinth/PLAN.md) | `293` | The Labyrinth: the plan (seed, 2026-11-09) |
| [biomes/leucoxene/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/leucoxene/PLAN.md) | `327` | leucoxene: the plan (proposal, 2026-11-11) |
| [biomes/line/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/line/PLAN.md) | `826` | The Line: the Rift line's biome and its train (plan, 2026-11-11) |
| [biomes/loom-chasms/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/loom-chasms/PLAN.md) | `432` | The Loom-Chasms: the plan (2026-11-09) |
| [biomes/matronscoast/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/matronscoast/PLAN.md) | `119` | matronscoast: the plan — Matron's Coast / The Snail Coast (proposal & build-ready design, 2026-11-27) |
| [biomes/necanyons/PLAN-STATIONS.md](file:///C:/Users/travi/Documents/krator-garments/biomes/necanyons/PLAN-STATIONS.md) | `41` | necanyons: the stations to Korona (plan, 2026-10-23) |
| [biomes/necanyons/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/necanyons/PLAN.md) | `228` | necanyons: the plan (2026-10-19; built the same day) |
| [biomes/neouterwall/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/neouterwall/PLAN.md) | `383` | The NE Outer Wall: the plan (build plan, 2026-11-09) |
| [biomes/nhighlands/PLAN-STATIONS.md](file:///C:/Users/travi/Documents/krator-garments/biomes/nhighlands/PLAN-STATIONS.md) | `214` | nhighlands: more stations (plan, 2026-10-23) |
| [biomes/nsemiarid/PLAN-STATIONS.md](file:///C:/Users/travi/Documents/krator-garments/biomes/nsemiarid/PLAN-STATIONS.md) | `101` | nsemiarid: the high country (plan, 2026-10-26) |
| [biomes/nsemiarid/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/nsemiarid/PLAN.md) | `393` | The north basin: n semiarid and its two overlays (plan, 2026-10-20) |
| [biomes/nwbay/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/nwbay/PLAN.md) | `118` | biomes/nwbay: plan |
| [biomes/nwlowlands/PLAN-FLORA.md](file:///C:/Users/travi/Documents/krator-garments/biomes/nwlowlands/PLAN-FLORA.md) | `38` | nwlowlands: species from the wall above (plan, 2026-10-26) |
| [biomes/nwlowlands/PLAN-STATIONS.md](file:///C:/Users/travi/Documents/krator-garments/biomes/nwlowlands/PLAN-STATIONS.md) | `54` | nwlowlands: the tropical lake margins (plan, 2026-10-26) |
| [biomes/nwlowlands/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/nwlowlands/PLAN.md) | `78` | biomes/nwlowlands: plan |
| [biomes/nwouterwall/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/nwouterwall/PLAN.md) | `321` | nwouterwall: the plan (draft, 2026-10-23) |
| [biomes/oidong/PLAN-STATIONS.md](file:///C:/Users/travi/Documents/krator-garments/biomes/oidong/PLAN-STATIONS.md) | `87` | oidong: the stations (plan 2026-10-23; built in the rebuild turn, pair 6, 2026-11-03) |
| [biomes/opalvalley/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/opalvalley/PLAN.md) | `343` | opalvalley: the plan (draft 2026-11-06; checked and approved 2026-11-11) |
| [biomes/outlandgate/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/outlandgate/PLAN.md) | `296` | The Outland Gate: the plan (build plan, 2026-11-09) |
| [biomes/outlands/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/outlands/PLAN.md) | `522` | outlands: the plan (2026-10-26; the colonies, 2026-11-09) |
| [biomes/paintedhighlands/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/paintedhighlands/PLAN.md) | `449` | paintedhighlands: the plan (draft 2026-10-23; build plan 2026-11-09) |
| [biomes/rheolith/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/rheolith/PLAN.md) | `503` | rheolith: the plan (proposal, 2026-11-17) |
| [biomes/riavalley/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/riavalley/PLAN.md) | `48` | riavalley: the plan & macro-basin index (updated 2026-11-22) |
| [biomes/ricochetpeaks/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/ricochetpeaks/PLAN.md) | `122` | ricochetpeaks: the plan — The Ricochet Peaks Boreal Crater-Archipelago (proposal & build-ready design, 2026-11 |
| [biomes/rift/PLAN-STATIONS.md](file:///C:/Users/travi/Documents/krator-garments/biomes/rift/PLAN-STATIONS.md) | `426` | rift: the stations (plan, draft, 2026-10-27) |
| [biomes/riftrim/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/riftrim/PLAN.md) | `728` | riftrim: the plan (draft, 2026-10-23) |
| [biomes/ringisles/PLAN-STATIONS.md](file:///C:/Users/travi/Documents/krator-garments/biomes/ringisles/PLAN-STATIONS.md) | `182` | ringisles: the high isle (plan, 2026-10-26) |
| [biomes/scablands/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/scablands/PLAN.md) | `211` | The scablands: an overlay (plan) |
| [biomes/sedesert/PLAN-BOWL.md](file:///C:/Users/travi/Documents/krator-garments/biomes/sedesert/PLAN-BOWL.md) | `202` | sedesert: the Bowl (detailed plan, 2026-10-23) |
| [biomes/sedesert/PLAN-STATIONS.md](file:///C:/Users/travi/Documents/krator-garments/biomes/sedesert/PLAN-STATIONS.md) | `67` | sedesert: more stations (plan, 2026-10-23) |
| [biomes/sedesert/PLAN-STEPPE.md](file:///C:/Users/travi/Documents/krator-garments/biomes/sedesert/PLAN-STEPPE.md) | `102` | sedesert: the steppe fringe (station 3, detailed plan, 2026-10-26) |
| [biomes/seouterwall/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/seouterwall/PLAN.md) | `443` | SE Outer Wall (`seouterwall`) — Scenic Alpine Cordillera, The Godsgate Pass & Hidden Highland Tarn Oases (`PLA |
| [biomes/shighlands/PLAN-STATIONS.md](file:///C:/Users/travi/Documents/krator-garments/biomes/shighlands/PLAN-STATIONS.md) | `166` | shighlands: the upper stations (plan, 2026-10-23) |
| [biomes/shroudhills/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/shroudhills/PLAN.md) | `147` | Shroudhills Biome Kit — Plan (`biomes/shroudhills/`, Scale Model `5.1`) |
| [biomes/siphon-pits/PLAN-STATIONS.md](file:///C:/Users/travi/Documents/krator-garments/biomes/siphon-pits/PLAN-STATIONS.md) | `148` | Siphon Pits & Ostrukh Terraces: Stations Plan (Region 98) |
| [biomes/siphon-pits/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/siphon-pits/PLAN.md) | `328` | The Siphon Pits & Ostrukh Terraces of Region 98 (Plan) |
| [biomes/slabfields/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/slabfields/PLAN.md) | `606` | The Slabfields: the plan (2026-11-12) |
| [biomes/spiderlake/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/spiderlake/PLAN.md) | `388` | spiderlake: the plan (locked design, modernized 2026-11-22) |
| [biomes/springhollows/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/springhollows/PLAN.md) | `390` | springhollows: the plan (locked design, 2026-11-22) |
| [biomes/stalker-gate/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/stalker-gate/PLAN.md) | `215` | stalker-gate: the plan (proposal, 2026-11-25) |
| [biomes/swbay/PLAN-FLORA.md](file:///C:/Users/travi/Documents/krator-garments/biomes/swbay/PLAN-FLORA.md) | `45` | swbay: the highland kin, backfilled (plan, 2026-10-26) |
| [biomes/swbay/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/swbay/PLAN.md) | `92` | biomes/swbay: plan |
| [biomes/swhighlands/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/swhighlands/PLAN.md) | `381` | swhighlands: the plan (draft, 2026-10-26) |
| [biomes/swlowlands/PLAN-FLORA.md](file:///C:/Users/travi/Documents/krator-garments/biomes/swlowlands/PLAN-FLORA.md) | `46` | swlowlands: species from the highlands above (plan, 2026-10-26) |
| [biomes/swlowlands/PLAN-STATIONS.md](file:///C:/Users/travi/Documents/krator-garments/biomes/swlowlands/PLAN-STATIONS.md) | `62` | swlowlands: the great river gorge (plan, 2026-10-23) |
| [biomes/swouterwall/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/swouterwall/PLAN.md) | `93` | swouterwall: the plan — The South-Western Outer Wall & Trigemini Pass (proposal & build-ready design, 2026-11- |
| [biomes/thedome/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/thedome/PLAN.md) | `370` | thedome: the plan (locked design, 2026-11-22) |
| [biomes/throne/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/throne/PLAN.md) | `136` | The Throne: plan |
| [biomes/tiers/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/tiers/PLAN.md) | `564` | The Tiers: the plan (biome plan, 2026-11-10) |
| [biomes/twins/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/twins/PLAN.md) | `324` | The Twins (`twins`) — Active Twin-Volcano Divide, Pyroduct & Geothermal Oasis Caravan Crossings, and Guide Tra |
| [biomes/veiledmountains/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/veiledmountains/PLAN.md) | `220` | veiledmountains: the plan (proposal & build-ready design, 2026-11-27) |
| [biomes/wouterwall/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/biomes/wouterwall/PLAN.md) | `459` | wouterwall: the plan (draft 2026-10-26; build plan 2026-11-09) |
| [biomes/xanadu/PLAN-STATIONS.md](file:///C:/Users/travi/Documents/krator-garments/biomes/xanadu/PLAN-STATIONS.md) | `117` | xanadu: the ranges and the descent (plan, 2026-10-26) |

</details>


<details>
<summary><strong>settlements (103 plans)</strong></summary>

| File | Lines | Title |
|---|---:|---|
| [settlements/airuna/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/airuna/PLAN.md) | `36` | Airuna & the Hill Talei Upland — plan |
| [settlements/ALL-BUILDS-REBUILD-PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/ALL-BUILDS-REBUILD-PLAN.md) | `984` | Krator All-51 Settlements (`60`-Target) Master Audit: Scale Model `5.1` Terrain Fit, Pin Relocations, Map Surg |
| [settlements/almua/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/almua/PLAN.md) | `108` | Almua: the plan (draft, 2026-10-17) |
| [settlements/arcodiga/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/arcodiga/PLAN.md) | `150` | Kōpa-Dīga / Arcodiga (`settlements/arcodiga/`): Build Plan |
| [settlements/ardent/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/ardent/PLAN.md) | `93` | Ardent: Narrow-Cobbled Burgh of the Nine Clans, Clanthing & Silk-Trail Muster (`sn6y4sx8tr`, `px 830, 553`) |
| [settlements/azure-dream/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/azure-dream/PLAN.md) | `631` | Grēṭ-Āil: the head monastery of the Order of the Azure Dream (plan, 2026-11-16) |
| [settlements/basilisk/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/basilisk/PLAN.md) | `300` | Basilisk, the Lizardmen's stone capital: the plan and the blueprint (elaborated, 2026-11-17) |
| [settlements/battered-port/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/battered-port/PLAN.md) | `416` | Bè-tõ-pò (*Bare-Stone Port*): the plan (`settlements/battered-port/`, locked design 2026-11-23) |
| [settlements/beacon/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/beacon/PLAN.md) | `387` | The Beacon: the Order of the Beacon's head house over the Rift (plan, 2026-11-16) |
| [settlements/blakhed/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/blakhed/PLAN.md) | `559` | Blakhed, the Fellgangs' market town at the Blak Riba head: a site plan (proposal, 2026-11-16) |
| [settlements/chakipunku/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/chakipunku/PLAN.md) | `30` | Chakipunku (*Chaki Punku*) — Eastern Lee-Slope Oasis & Dasri Salt-Fair Gate (plan) |
| [settlements/dalab/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/dalab/PLAN.md) | `293` | Dalab — Scale Model 5.1 Capital City Plan & `core/city` + `core/world` Port Blueprint |
| [settlements/dalab-camp/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/dalab-camp/PLAN.md) | `105` | The Dalab party's camp at the Grove: a site plan (proposal, 2026-11-16) |
| [settlements/devisers-camp/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/devisers-camp/PLAN.md) | `221` | Kāmp, the Rare Devisers' camp at Godshearth: a site plan (2026-11-16) |
| [settlements/dilihan/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/dilihan/PLAN.md) | `457` | Dilihan: the plan (draft 2026-10-18; Scale Model 5.1 site blueprint 2026-11-19) |
| [settlements/drum/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/drum/PLAN.md) | `113` | Drum: the plan (draft, 2026-10-17) |
| [settlements/eidolon/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/eidolon/PLAN.md) | `262` | Eidolon: Iziz's Bowl-rim garrison & caravan town around refurbished Arckibuz (plan, 2026-11-24) |
| [settlements/esper/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/esper/PLAN.md) | `415` | Esper: a Godot-native town and caravan stop under raid (plan, 2026-11-29) |
| [settlements/eternian-canal/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/eternian-canal/PLAN.md) | `490` | Eternian Canal Testbed (*Chī-Mā* / *Shuāng-Zhá*, "Twin-Locks"): Site Scope & Blueprint (proposal, 2026-11-19) |
| [settlements/flashing-eye/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/flashing-eye/PLAN.md) | `620` | The Order of the Flashing Eye: its head house on the east volcano (site plan, 2026-11-16) |
| [settlements/fleetborn-cove/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/fleetborn-cove/PLAN.md) | `82` | Fleetborn Cove & Arcoforte Sanctuary: Scope & Build Plan (`settlements/fleetborn-cove/`) |
| [settlements/floating-city/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/floating-city/PLAN.md) | `301` | The Floating City: Build Plan (`settlements/floating-city/`) |
| [settlements/furtxa/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/furtxa/PLAN.md) | `12` | Furtxa ("The Forge") — Hill Talei Crest Iron Works, Cyclopean *Nuraghe* & *Tumak* Approach (plan) |
| [settlements/gihon/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/gihon/PLAN.md) | `277` | Gihon: the garrison town at the Opal River's mouth (site plan, 2026-11-22) |
| [settlements/gila/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/gila/PLAN.md) | `188` | Gila, the Lizardmen's salt village on its lake: a site plan (proposal, 2026-11-16) |
| [settlements/guari/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/guari/PLAN.md) | `72` | Guari: the capital of the Four Benches (G6) |
| [settlements/highlands/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/highlands/PLAN.md) | `124` | Highlands & Roketstad Rebuild Plan (`s28hf1s9ab`, `px 632, 716`, `+2,949.6 m`) |
| [settlements/hook/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/hook/PLAN.md) | `326` | Hook: the plan (draft, 2026-10-17) |
| [settlements/iguana/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/iguana/PLAN.md) | `107` | Iguana, the Lizardmen's granary town on the Pile's plateau: a site plan (proposal, 2026-11-17) |
| [settlements/iridescent/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/iridescent/PLAN.md) | `120` | The Iridescent Order's head monastery at the lake's outlet (plan, 2026-11-17) |
| [settlements/iron-millstream/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/iron-millstream/PLAN.md) | `72` | Snou Bruk Iron Millstream (`settlements/iron-millstream`, Scale Model 5.1 `r201` at `px 632.5, py 716.6`, `+2, |
| [settlements/isle-demo/PLAN-ECONOMY.md](file:///C:/Users/travi/Documents/krator-garments/settlements/isle-demo/PLAN-ECONOMY.md) | `94` | Isle demo: the economy's extension plan |
| [settlements/isle-demo/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/isle-demo/PLAN.md) | `1305` | Isle demo: the plan (draft, 2026-10-14) |
| [settlements/jimjam/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/jimjam/PLAN.md) | `335` | Jimjam — Scale Model 5.1 City Site Blueprint (`st5e01l76v`) |
| [settlements/kallpamarca/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/kallpamarca/PLAN.md) | `23` | Kallpamarca — Northern Bench Seat & *Apu's Pasture* Expedition Gate (plan) |
| [settlements/kirstabal/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/kirstabal/PLAN.md) | `380` | Kirstabal: the staging town at the head of the Lower Xanadu Lake (site plan, proposal, 2026-11-16) |
| [settlements/komodo/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/komodo/PLAN.md) | `111` | Komodo, the Lizardmen's tin town at the far end of the eastern sea: a site plan (proposal, 2026-11-17) |
| [settlements/ledge/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/ledge/PLAN.md) | `585` | Ledge: the brief for its blueprint (plan, draft, 2026-11-16) |
| [settlements/lightwall/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/lightwall/PLAN.md) | `214` | Lāiṭwāl, the Light Wall: a town of 5,000 in Opal Valley (proposal, 2026-11-16) |
| [settlements/locus/PLAN-ONMAP.md](file:///C:/Users/travi/Documents/krator-garments/settlements/locus/PLAN-ONMAP.md) | `86` | Locus on its real site (W7, 2026-11-24) |
| [settlements/loj-twenny/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/loj-twenny/PLAN.md) | `107` | Loj Twenny: the plan (2026-11-11) |
| [settlements/longsong/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/longsong/PLAN.md) | `95` | Longsong — the plan |
| [settlements/mantis/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/mantis/PLAN.md) | `252` | Mantis: the Bowl's second city on its fresh lake, and the incense village in its hinterland, native Godot (pla |
| [settlements/marches/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/marches/PLAN.md) | `112` | The Marches' two watch forts: the west and the south watch forts (plan, 2026-11-22) |
| [settlements/mirabilis/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/mirabilis/PLAN.md) | `279` | Mirabilis (*Mirapiris* / *Sutar-Kotan*) — Circuit E6 Escarpment Prefecture & Hayrant Showcase |
| [settlements/nulab/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/nulab/PLAN.md) | `554` | Nulab, the Realm of Dalab's city on the great lake: a site plan (proposal, 2026-11-16) |
| [settlements/nurzkeita/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/nurzkeita/PLAN.md) | `3` | Nurzkeita — Hill Talei North-Gate Pass Market & Tally Crossing (plan) |
| [settlements/opal-ford/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/opal-ford/PLAN.md) | `96` | Ōpal-Phōrḍ, the Opal Ford: a river town on the opal road south of Gihon (plan, 2026-11-23) |
| [settlements/pher/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/pher/PLAN.md) | `444` | Phēr, the north shore's fair: a lake town of 6,000 on Erewhon's caldera lake (proposal, 2026-11-16) |
| [settlements/pinnacle-rock/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/pinnacle-rock/PLAN.md) | `238` | Pinnacle Rock: the plan (draft, 2026-10-18) |
| [settlements/qiblai/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/qiblai/PLAN.md) | `291` | Qiblai, the city: the build plan (Q7) |
| [settlements/qoold-lheek/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/qoold-lheek/PLAN.md) | `215` | Qoold Lheek: Capital of Khaay Qantïr on Cold Lake (Plan & Blueprint, 2026-11-18) |
| [settlements/qoripata/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/qoripata/PLAN.md) | `29` | Qoripata — Silver-Smelters' Town & Southern Izani Tollhouse (plan) |
| [settlements/samarfera/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/samarfera/PLAN.md) | `3` | Samarfera — Hill Talei Summer Fair Basin Market Village (plan) |
| [settlements/shelf/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/shelf/PLAN.md) | `130` | Shelf: the site, and the Ancients' cliff-city target designated for it (draft, 2026-11-17) |
| [settlements/shim/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/shim/PLAN.md) | `113` | Shim: the plan (draft, 2026-10-17) |
| [settlements/shumar/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/shumar/PLAN.md) | `246` | Amaro (*ʾAmāru*): canyon-lip capital of the Kingdom of Shumar, 12,000 people (proposal, 2026-11-18) |
| [settlements/skink/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/skink/PLAN.md) | `131` | Skink, the Lizardmen's salt village: what the economy ran short of, and the village that mends it (2026-11-17) |
| [settlements/skywatch/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/skywatch/PLAN.md) | `204` | Skywatch: Royal Observatory, Skarn-Brass Pass Citadel & Sasquatch Silent-Barter Moot (`s8921htcjy`, `px 776, 4 |
| [settlements/solta/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/solta/PLAN.md) | `132` | Solta: the Train of Jabal's salt works on the sabkha, native Godot (plan, 2026-11-30) |
| [settlements/span/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/span/PLAN.md) | `376` | Span: the plan (draft, 2026-10-27) |
| [settlements/strongbow/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/strongbow/PLAN.md) | `328` | Strongbow today: the town and the ruin (plan, draft, 2026-11-11) |
| [HANDOFF-STRONGBOW-INTERIOR-2026-12-30.md](HANDOFF-STRONGBOW-INTERIOR-2026-12-30.md) | `595` | Strongbow's inside in the open world, to be built anew: lived-in levels, the Rare Devisers' guildhouse, the ruin as a delve (hand-off, 2026-12-30) |
| [settlements/strongwall/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/strongwall/PLAN.md) | `540` | Strongwall, the Master of Mines' fort in the Gold March, and the Xanadui fort asset (proposal, 2026-11-16) |
| [settlements/tempest/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/tempest/PLAN.md) | `38` | The House of the Tempest: the build plan |
| [settlements/thalaba/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/thalaba/PLAN.md) | `408` | Thalaba, the town at the mouth of Godshearth: a site plan (proposal, 2026-11-16) |
| [settlements/theodiga/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/theodiga/PLAN.md) | `353` | Theodiga today: the surface town (plan) |
| [settlements/tiguantin-viejo/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/tiguantin-viejo/PLAN.md) | `63` | Tiguantin Viejo — plan |
| [settlements/torus/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/torus/PLAN.md) | `72` | Torus: the plan (draft, 2026-10-17) |
| [settlements/tuatara/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/tuatara/PLAN.md) | `120` | Tuatara, the Lizardmen's copper town on the volcanic savanna: a site plan (proposal, 2026-11-17) |
| [settlements/tubes/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/tubes/PLAN.md) | `116` | The Tubes, the Lizardmen's cavern town in the Rift line's ruined station: a site plan (proposal, 2026-11-17) |
| [settlements/uintarfera/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/uintarfera/PLAN.md) | `3` | Uintarfera — Hill Talei Lee-Valley Winter Fair Market Village (plan) |
| [settlements/umapampa/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/umapampa/PLAN.md) | `142` | Umapampa — High-Puna Sanctuary, Jimjamite Quarter & Regional Astrology Center (plan) |
| [settlements/urundashi/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/urundashi/PLAN.md) | `71` | Urundashi (*Urundaši*, `srbp1bvh1r`) — Fortified Steppe Garrison Seat of the 4th Regiment |
| [settlements/viridian/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/viridian/PLAN.md) | `624` | Misṭ-Gārḍan: the Order of Viridian Thought's head monastery and master tea and herb estate (plan, 2026-11-16) |
| [settlements/voth/catalog/PLAN-SCRAP.md](file:///C:/Users/travi/Documents/krator-garments/settlements/voth/catalog/PLAN-SCRAP.md) | `81` | Scrap Voth: the plan |
| [settlements/xanadu/BUILD-PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/xanadu/BUILD-PLAN.md) | `220` | Xanadu: the build plan to built, and Xanadu as the next region on the vertical stack (2026-11-22) |
| [settlements/xanadu/HAMLETS-PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/xanadu/HAMLETS-PLAN.md) | `197` | Xanadu's villages and hamlets on core/hamlet: the isles, Theodiga's ring and the countryside (plan, 2026-11-22 |
| [settlements/xanadu/STACK-PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/xanadu/STACK-PLAN.md) | `279` | Xanadu on the vertical stack: the integration plan (2026-11-22) |
| [settlements/xanadu/WORKS-PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/xanadu/WORKS-PLAN.md) | `171` | Xanadu's works, mines and camps: Kōlḍ-Lōḍ, Opal Valley Mines, the Golden Tears' camp, the Great Caravan's halt |
| [settlements/xanadu-lake/alph-head/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/xanadu-lake/alph-head/PLAN.md) | `106` | Ālph-Hēḍ (Alph Head): a lake town of 4,000 on Erewhon's lake (plan, 2026-11-22) |
| [settlements/xanadu-lake/boatyard/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/xanadu-lake/boatyard/PLAN.md) | `104` | Boṭ-Yārḍ (Boatyard): a lake town of 2,000 on Erewhon's lake (plan, 2026-11-22) |
| [settlements/xanadu-lake/cocoa/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/xanadu-lake/cocoa/PLAN.md) | `102` | Qōqō (Cocoa): a lake town of 1,800 on Erewhon's lake (plan, 2026-11-22) |
| [settlements/xanadu-lake/dyer/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/xanadu-lake/dyer/PLAN.md) | `101` | Ḍāiyar (Dyer): a lake town of 1,400 on Erewhon's lake (plan, 2026-11-22) |
| [settlements/xanadu-lake/fish-market/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/xanadu-lake/fish-market/PLAN.md) | `104` | Phish-Mārkiṭ (Fish Market): a lake town of 4,000 on Erewhon's lake (plan, 2026-11-22) |
| [settlements/xanadu-lake/garden/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/xanadu-lake/garden/PLAN.md) | `102` | Gārḍan (Garden): a lake town of 1,800 on Erewhon's lake (plan, 2026-11-22) |
| [settlements/xanadu-lake/hive/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/xanadu-lake/hive/PLAN.md) | `102` | Hāibh (Hive): a lake town of 1,200 on Erewhon's lake (plan, 2026-11-22) |
| [settlements/xanadu-lake/hot-bath/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/xanadu-lake/hot-bath/PLAN.md) | `110` | Hoṭ-Bāṭh (Hot Bath): a lake town of 1,800 on Erewhon's lake (plan, 2026-11-22) |
| [settlements/xanadu-lake/lotus/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/xanadu-lake/lotus/PLAN.md) | `103` | Lōṭas (Lotus): a lake town of 1,500 on Erewhon's lake (plan, 2026-11-22) |
| [settlements/xanadu-lake/mouth/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/xanadu-lake/mouth/PLAN.md) | `103` | Māuṭh (Mouth): a lake town of 1,500 on Erewhon's lake (plan, 2026-11-22) |
| [settlements/xanadu-lake/mulberry/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/xanadu-lake/mulberry/PLAN.md) | `109` | Malbari (Mulberry): a lake town of 2,200 on Erewhon's lake (plan, 2026-11-22) |
| [settlements/xanadu-lake/net/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/xanadu-lake/net/PLAN.md) | `101` | Nēṭ (Net): a lake town of 1,400 on Erewhon's lake (plan, 2026-11-22) |
| [settlements/xanadu-lake/old-thalaba/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/xanadu-lake/old-thalaba/PLAN.md) | `101` | Ōlḍ-Thalaba (Old Thalaba): a lake town of 600 on Erewhon's lake (plan, 2026-11-22) |
| [settlements/xanadu-lake/orchard/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/xanadu-lake/orchard/PLAN.md) | `103` | Ōrcharḍ (Orchard): a lake town of 1,600 on Erewhon's lake (plan, 2026-11-22) |
| [settlements/xanadu-lake/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/xanadu-lake/PLAN.md) | `227` | The lake towns of Erewhon's lake: one shared target for twenty towns (plan, 2026-11-22) |
| [settlements/xanadu-lake/pottery/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/xanadu-lake/pottery/PLAN.md) | `102` | Pāṭari (Pottery): a lake town of 1,500 on Erewhon's lake (plan, 2026-11-22) |
| [settlements/xanadu-lake/quarry/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/xanadu-lake/quarry/PLAN.md) | `103` | Qorī (Quarry): a lake town of 1,500 on Erewhon's lake (plan, 2026-11-22) |
| [settlements/xanadu-lake/saffron/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/xanadu-lake/saffron/PLAN.md) | `101` | Saphran (Saffron): a lake town of 1,800 on Erewhon's lake (plan, 2026-11-22) |
| [settlements/xanadu-lake/stack/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/xanadu-lake/stack/PLAN.md) | `100` | Siṭāq (Stack): a lake town of 900 on Erewhon's lake (plan, 2026-11-22) |
| [settlements/xanadu-lake/tea-terraces/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/xanadu-lake/tea-terraces/PLAN.md) | `102` | Ṭī-Ṭeras (Tea Terraces): a lake town of 2,000 on Erewhon's lake (plan, 2026-11-22) |
| [settlements/xanadu-lake/weaver/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/xanadu-lake/weaver/PLAN.md) | `102` | Wībhar (Weaver): a lake town of 2,500 on Erewhon's lake (plan, 2026-11-22) |
| [settlements/xanadu-works/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/xanadu-works/PLAN.md) | `21` | Xanadu's works sheet: the plan |
| [settlements/ys/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/ys/PLAN.md) | `307` | Ys — build plan |
| [settlements/zeydanin/PLAN.md](file:///C:/Users/travi/Documents/krator-garments/settlements/zeydanin/PLAN.md) | `162` | Zey'danin: the plan (draft, 2026-10-18) |

</details>


### docs (`1`)

| File | Lines | Title |
|---|---:|---|
| [docs/CARNELIAN-FRONTIER-PLAN.md](file:///C:/Users/travi/Documents/krator-garments/docs/CARNELIAN-FRONTIER-PLAN.md) | `89` | The SW→NE Carnelian Ecological Frontier & Rogue Ecoforming Gradient (`docs/CARNELIAN-FRONTIER-PLAN.md`) |

---

## 6. Brain Garment, Arsenal & Runtime Plan Artifacts (`21` Files)

| Artifact | Lines | Title |
|---|---:|---|
| [beast_riders_13_tribes_garment_plan.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/beast_riders_13_tribes_garment_plan.md) | `150` | Beast Riders: All 13 Canonical Tribes — Lore Survey, Asset Audit & Garment Plan |
| [catch_twins_and_xanadu_expats_garment_plan.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/catch_twins_and_xanadu_expats_garment_plan.md) | `71` | Garment Plan: Caravaneers of the Catch & The Twins + Foreign Traders & Expats in Xanadu |
| [cultural_wardrobe_master_plan.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/cultural_wardrobe_master_plan.md) | `1062` | Krator Cultural Wardrobe Master Plan & Stylistic Compendium |
| [dalab_kimr_fellgangs_lizardmen_garment_plan.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/dalab_kimr_fellgangs_lizardmen_garment_plan.md) | `143` | Garment & Hero Plan: Dalab, Kimr, Fellgangs & Lizardmen |
| [dasri_and_tabisti_garment_plan.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/dasri_and_tabisti_garment_plan.md) | `105` | The Dasri & The Tabisti: Syncretic Lore Survey, Asset Audit & Garment Plan |
| [eternians_garment_plan.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/eternians_garment_plan.md) | `350` | The Eternal State (`eternian`) — Unified Cultural Garment, Caste, Regional & Meshy Arms Plan |
| [frogmen_and_korona_garment_plan.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/frogmen_and_korona_garment_plan.md) | `300` | Cultural Garment, Non-Human/Human Morphology, PBR Texture & Arms Scoping Plan: Frogmen (`frogmen`) & Korona Tr |
| [hueru_kuran_yonni_fleet_born_plan.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/hueru_kuran_yonni_fleet_born_plan.md) | `480` | Cultural Garment, Body-Scale, PBR Texture & Arms Scoping Plan: Hueru-Kuran (`hueru_kuran`), Yonni (`yonni`) &  |
| [hykkousoi_and_jimjam_garment_plan.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/hykkousoi_and_jimjam_garment_plan.md) | `129` | Hykkousoi (`hykkousoi`) & Kingdom of Jimjam (`jimjam`) — Canonical Garment, PBR Texture & Meshy Hero/Arms Plan |
| [iron_republic_garment_plan.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/iron_republic_garment_plan.md) | `343` | The Iron Republic (`iron_republic` / *Jernrepublika*) — Cultural Garment, Military/Civic Regiment, PBR Texture |
| [islanders_andaru_zeijani_garment_plan.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/islanders_andaru_zeijani_garment_plan.md) | `290` | Ring Sea Islanders (`islanders`), Zeijani (`zeijani`), and Andarū Ash Nomads (`andaru`) — Canonical Cultural G |
| [iziz_regional_garment_and_arms_plan.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/iziz_regional_garment_and_arms_plan.md) | `176` | Empire of Iziz (`izani`) — Unified Roman / Western Science-Fantasy Regional Garment, Guard, Mercenary & Meshy  |
| [krator_complete_arsenal_plan.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/krator_complete_arsenal_plan.md) | `88` | Complete Krator Cultural Arsenal Plan — Meshy Intake, Ranged/Gunpowder Parity & Doctrinal Gap-Fillers |
| [painted_men_garment_plan.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/painted_men_garment_plan.md) | `139` | Painted Men (*Kwéent'qw*) — Part-Pictish + Part-Tlingit Garment, Warpaint, PBR Texture & Meshy Hero/Arms Plan |
| [prop_and_kit_runtime_implementation_plan.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/prop_and_kit_runtime_implementation_plan.md) | `127` | Practical Runtime Integration & Implementation Plan (Godot 4.7.2 + Core/Web) |
| [ring_sea_sailors_smugglers_pirates_plan.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/ring_sea_sailors_smugglers_pirates_plan.md) | `306` | Ring Sea Sailors, Smugglers & Pirates (`ring_sea_sailors`, `ring_sea_smugglers`, `ring_sea_pirates`) — Canonic |
| [shumari_and_talovolci_garment_plan.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/shumari_and_talovolci_garment_plan.md) | `325` | Shumari (`shumari`), Talovolci (`talovolci`), Guari (`tiguantin`) & Vrivolci (`free_giants`) Cultural Garment, |
| [vothic_chichani_garment_plan.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/vothic_chichani_garment_plan.md) | `135` | Vothic Kingdom (`chichani`), Twin Arcologies & Auxiliaries — Garment Scoping Plan |
| [xanadu_and_history_monks_garment_plan.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/xanadu_and_history_monks_garment_plan.md) | `207` | Sultanate of Xanadu & History Monks: Comprehensive Lore Survey, Garment Plan & Texture Requests |
| [yeti_bandits_scyvoi_coyotes_garment_plan.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/yeti_bandits_scyvoi_coyotes_garment_plan.md) | `328` | Frontier & Wilderness Peoples — Cultural Garment, Body-Scale, PBR Texture & Rigid Arms Scoping Plan |
| [yuni_and_geomancers_garment_plan.md](file:///C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/yuni_and_geomancers_garment_plan.md) | `95` | Unified Garment & Roster Plan: Yuni & The Geomancer Technate ("Outback Technomancy") |

---

## 7. Remaining Unscoped Godot-Native Backlog (Watchlist)

- **Peoples & Regions Reserved for Dedicated Owner Scope:** **`Ria Valley`** (`Lower Ria Dynasty`, `Upper Ria Dynasty`, Ma-Ria River — dedicated future scope with direct owner input). *(All other canonical peoples and organizations, including the Visionary Order of the Needle / Seers, are now scoped!)*
- **Gameplay systems with locked repo scopes but no Godot-native implementation scope yet:** `SETTLEMENT-MIGRATION-SCOPE.md` (player colonization), `CONTRABAND-LAW-PENAL-SCOPE.md` (courts, scanner arches & penal labor), and `CONVOY-LOGISTICS-SCOPE.md` (3-tier world/abstract/embodied convoys).
