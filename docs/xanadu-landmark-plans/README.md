# Xanadu Interactive AAA Landmark Plans (`docs/xanadu-landmark-plans/`)

This folder collects the **Citadel (`godot/citadel.tscn`) & The Black Ninth (`godot/black_ninth.tscn`)** gold-standard architectural, simulation, and open-world drop-in plans for **26 Xanadu, West-Rift & Catch-Bowl landmarks**, plus the canonical `core/quest/` opt-in role-flag registry specification and the completed hub plans.

---

## Global Owner Build Mandates (Mandatory for Every Future Landmark)

1. **Citadel & Black Ninth Craft Gold Standard:**
   - Every landmark is polished to the bar of `godot/citadel.tscn` and `godot/black_ninth.tscn`: true load-bearing masonry/joinery (cut-stone arches, piers going to floor/water, collared beams, recessed reveals), rich lived-in clutter & storytelling (zero sterile empty halls), zero dark voids `> 3 m` without light/gloss/gilt contrast, intentional room lighting, solid section-cut poché, zero accidental crosses/letters/English in 3D, and Fresh Blind Critic **`VERDICT: PASS`** (`>= 8.5`, `0` P0s).
2. **Real Character Models (`KratorSimCrowd` MakeHuman MPFB2) & `KMover` Sim Stack:**
   - Every NPC across every landmark MUST render as a full animated **MakeHuman MPFB2 skeletal figure** via `KratorSimCrowd` (`res://krator/sim_crowd.gd`, `KCharFigure`, `godot/data/characters/pieces/`, `godot_native_peoples.json`, `KCharNativeKits`) — zero static or box mannequins — driven strictly by **`KMover` + `KTownWalk` at `KGamePace` speeds (`0` catchups)**, `KSimNames`, `KMoney`, `KInventory`, and standard `[E]`/`[Alt]`/`[Ctrl]`/`[I]` interaction.
3. **Opt-In Role-Flag & Generic-Fallback Dialogue Registry ([`spec_core_quest_role_flags.md`](spec_core_quest_role_flags.md)):**
   - Role-specific dialogue, titles, private audiences, and faction/story activities (e.g., *Sibling of Fulcrum*, *Messenger of Strongbow*, noble court access, laureate recognition) **MUST** be gated by an explicit opt-in flag registered in `core/quest/role_flags.json` & `core/quest/roles/<site>.json` (conferred by PC origin, `KQuestRun` stage, in-world event, or standing).
   - Default exploration (`flags = {}`) ALWAYS displays natural generic stranger dialogue and public activities; automated `*_sim_test.gd` suites must pass paired negative (`flags = {}`) and positive (`--role-flag=...` / live trigger) tests.
4. **Meshy Textures & Hero Props Authorized:**
   - Owner permission is explicitly granted (2026-12-30) to generate and use **Meshy PBR textures and sculpted hero props** (`tools/textures/gen_meshy.py`, `godot/data/props/`) wherever they elevate focal craftsmanship (e.g., ceremonial statues, carved reliefs, organic fauna/mounts, botanicals, woven banners, bespoke architectural tiles/silks, and signature workshop props).

---

## Registry Specification

- [`spec_core_quest_role_flags.md`](spec_core_quest_role_flags.md) — `[G data]` schema for `core/quest/role_flags.json`, `core/quest/roles/<site>.json`, `core/quest/roles.js`, and Godot `KQuestFlags` + `KratorNpcTalk` integration.

---

## 26 Planned Interactive AAA Landmarks

| # | Landmark | Location | Highlights | Plan |
|---:|---|---|---|---|
| 1 | **Pher Fairground** | Pher | Grand fairground arena, livestock assay yards, caravan patronage pavilions & 7-day fair cycle | [`plan_pher_fairground.md`](plan_pher_fairground.md) |
| 2 | **The Landing Dockyards & Quay** | The Landing | Active lake drydocks, keel cranes, customs warehouse, ferry quay & harbor logistics | [`plan_landing_dockyards.md`](plan_landing_dockyards.md) |
| 3 | **Gihon Forbidden City, Imperial Mint & Heir's Palace** | Gihon | Sultan's Heir's palace seat, bullion assay vault, coin-striking mint & ceremonial court screens | [`plan_gihon_forbidden_mint_heir.md`](plan_gihon_forbidden_mint_heir.md) |
| 4 | **Lightwall Half-Underground Glazier Temple** | Lightwall | Half-subterranean Tungang–Xanadu syncretic temple, prism skylights & fault-cliff meeting hall | [`plan_lightwall_glazier_temple.md`](plan_lightwall_glazier_temple.md) |
| 5 | **Qoqo Confectionery & Grand Pastry House** | Qoqo | High-value Xanadui sweets, royal sugar-sculpture atelier, saffron/cardamom ovens & ice-cellar | [`plan_qoqo_confectionery.md`](plan_qoqo_confectionery.md) |
| 6 | **Wibhar Silk Weaver & Clothier's Guildhall** | Wibhar | Loom gallery, mordant dye-works & **8 unique equippable MPFB2 silk garments** (`KCharNativeKits` + `KInventory`) | [`plan_wibhar_silk_guildhall.md`](plan_wibhar_silk_guildhall.md) |
| 7 | **Qori Great Quarry & Sculptors' Colony** | Qori | Stepped caldera basalt quarry, timber jib cranes, live rock-cleavage terrace & sculptors' ateliers | [`plan_qori_quarry_colony.md`](plan_qori_quarry_colony.md) |
| 8 | **Orchard Ciderhouse & Hero Tavern** | Orchard | Press hall, failing apiary terrace (*The Bees* hook) & **live 3-round `-sin`/`-se` dueling Xanadui poets** | [`plan_orchard_ciderhouse.md`](plan_orchard_ciderhouse.md) |
| 9 | **Māiti-Phāuntan Hero Bathhouse & Aristocratic Retreat** | Māiti-Phāuntan | Stepped sinter-terrace thermal baths, dulcimer pavilion & **launch-arriving traveling aristocrats** | [`plan_maiti_phauntan_bathhouse.md`](plan_maiti_phauntan_bathhouse.md) |
| 10 | **Sinyuas-Rilz Moving Reed Shrine** | Sinyuas-Rilz | Local drift-sect **moving `AnimatableBody3D` totora-reed temple** cycling across 4 lake berths | [`plan_sinyuas_rilz_reed_shrine.md`](plan_sinyuas_rilz_reed_shrine.md) |
| 11 | **Gārdans-Brāit Trio-Megalith Shrine** | Gārdans-Brāit | Orchard shrine around a `KMegalith` `"triplets"` trio **lit by live `2.4689 h` Station orbital ephemeris** | [`plan_gardans_brait_megalith_shrine.md`](plan_gardans_brait_megalith_shrine.md) |
| 12 | **Sekriḍ Crimson Monastery & Victory Shrine** | Sekriḍ | Unarmed Qiblai Crimson monastery around the 800 BP Great Lizardman Invasion Oath-Stone & iron-free Shang-bronze trophy reliquary | [`plan_sekrid_crimson_monastery.md`](plan_sekrid_crimson_monastery.md) |
| 13 | **House of the Golden Tears / Xanadu Mission** | Blakhed (East Road) | Winterized `3,653 m` walled caravanserai, Hall of the Decree, peat-hypocaust hammam, bullion escrow vault & Gihon-style blind-shuttered dark-slate cipher chancellery | [`plan_blakhed_golden_tears_mission.md`](plan_blakhed_golden_tears_mission.md) |
| 14 | **Blakhed Meeting Grounds** | Blakhed (Town Core) | 16 Truce Monoliths & Peace Stone sanctuary, Double Meeting Hall (72 Fowler rope pegs vs. 48 Ice-Cutter slats), lanternlobelia Dugout Ice-House, Cairn Hall & Fairfell cob-racing ring | [`plan_blakhed_meeting_grounds.md`](plan_blakhed_meeting_grounds.md) |
| 15 | **Dalab Fellgang Mission & Blaktol Cryo-Toll** | Blakhed (Ring 2 `bm.0`) | Sovereign Dalab overlord enclave (thematic inverse of Thalaba), glacier-ice cryo-assay vault (`Batch #09` link), alpine Seed Bank, soft-power Fellgang Healers' Hall, `4.6 m`-arched Giant Guardhouse & Skinchanger watch-corridor | [`plan_blakhed_dalab_fellgang_mission.md`](plan_blakhed_dalab_fellgang_mission.md) |
| 16 | **Lake Island Lighthouse (`Lāiṭ-Hāus` / `east_isle`)** | Lake Erehwon (East Channel) | Off-grid `36 m` oil-and-clockwork moonglass Fresnel lighthouse seconded by Order of the Beacon keepers, Sultan's Lake Customs House, wave-lapping Tidal Smuggler's Arch & watch over Lake Erehwon's solitary `lake_plesiosaur` | [`plan_lake_island_lighthouse.md`](plan_lake_island_lighthouse.md) |
| 17 | **Custom Iziz Embassy & Trade Mission** | Erewhon (District D7 East) | Verdigris-copper domed & Iziz-orange Tier-A embassy across Fondaco Ave from Rare Devisers: Vinzenda IX Audience Dome, rival Getmastarz/Goldanda Rare-Earth Vault (`82%` war lifeline), `iz_catulus` drone bay, `iz_six_wheeler` Courier, Watch "Quiet-Copy" cipher attic & `0.5 t` diplomatic pouch vault | [`plan_erewhon_iziz_embassy.md`](plan_erewhon_iziz_embassy.md) |
| 18 | **Summit of Mt. Abora Pilgrimage Shrine** | Grēṭ-Āil (Mt. Abora Caldera Rim) | Pan-Prismarchy Damsel & Dulcimer Sanctuary perched on `xd.trail.abora`'s `1.174 atm` volcanic caldera rim overlooking the `640 m` reed-ringed Crater Lake ("Mirror of the Dome in Air"), 8-spoke *kora*, rock-cut prayer-wheel tunnel & Station-watch armillary | [`plan_mt_abora_summit_shrine.md`](plan_mt_abora_summit_shrine.md) |
| 19 | **Nulab Central Ceremonial Mound** | Nulab (West Rift / South Dalab) | Dual-axis turfed-earth & cyclopean-stone sanctuary (East Harbour Ave + `7.7° E of N` Lab-facing Summit Sanctum), Dual-Order human + `3.8 m` 2A/4A Giant clearances, hollowed Thracian *dromos*/*tholos* Seed Bank & Cryo-Vault, Daughter Halls of Reformation & Giant Hormone Dispensary | [`plan_nulab_ceremonial_mound.md`](plan_nulab_ceremonial_mound.md) |
| 20 | **Mantis Central Bazaar Square (The Souq)** | Mantis (Catch-Bowl) | Three-culture stepped monsoon-oasis bazaar (`1.81 atm`, `4.6%` downhill spring water): giant `mantis_fig` court, `qamariya`-lit Resin Khan (`mantis_resin_steelyard_winnow_rig`), Train of Jabal Salt *Wakala* rivalry, Izani Three-House Loggia & Yuni Caravan Hall, `24.8 m` Call Tower & BF-05 Salt-Thirster mystery | [`plan_mantis_central_bazaar.md`](plan_mantis_central_bazaar.md) |
| 21 | **House of the Golden Tears HQ (Revamp)** | Gihon Forbidden City (w/ Erewhon D7 adapter) | Full 8-zone dark-slate fortress-chancellery expanding `tears.gihon` (`160` pop): blind-shuttered cedar *mashrabiya* Cipher Hall, Three-Key Gold Room strongbox, zero-mercury Rift placer assay, Escort Armoury (Samyu!), Dovecote Heliograph Bastion & Erewhon D7 `addKeepRect` companion fix | [`plan_golden_tears_hq.md`](plan_golden_tears_hq.md) |
| 22 | **Ranger HQ — Lake Vapora Geothermal Shore (Revamp)** | Lake Vapora Shore (Stalker Range, `+1,904 m`) | Relocated onto Lake Vapora's steaming shore (`sz85a8i5js`): geothermal hypocaust heating, thermal bath quay & winter cold-frames, continuous ramparts & playable `stalker_pneumatic_gategun_turret` towers, Gaudí Rangers' Hall, dissected `stalker_rigs.glb` Salvage Yard, `-3.6 m` Geothermal Manifold/Magazine & strict `Hub 01` ambiguity | [`plan_ranger_hq.md`](plan_ranger_hq.md) |
| 23 | **The Mother's Ruin (Hero Tavern, Inn & Caravanserai)** | Stair Oasis (The Catch, `+1,379 m`) | Four-culture (Xanadu/Yuni/Dasri/Iziz) scrap-built Mos Eisley cantina grafted into the dead Hill Arcology & half-buried `anc_tram` railcar: "One-Eye" Ahmad's 4-storey verdigris-capped tower (card-game & honor-duel relic parlor), courtyard sand duel-pit, Divers' Assay Cage, `-3.6 m` bootleg gin still & BF-05/06/07/11/12 underworld hooks | [`plan_mothers_ruin_tavern.md`](plan_mothers_ruin_tavern.md) |
| 24 | **The Sheikh's Palace in Jabal** | Jabal Citadel (Catch-Bowl, `-1,139 m`) | 7-storey *Dar al-Hajar* Yemeni rock-pinnacle tower-palace (`1.86 atm`, `+47 °C` `deadheat`, flame-only lighting & zero `kershef`): `-4.2 m` *malqaf*-cooled *qanat* *sardab*, walkable `jb_barracks`, Grand Majlis, Salt-Monopoly Treasury & `BF-12` grass-silver intrigue, Royal Mezcal Alembic & `+21.0 m` triple-`qamariya` Crowning *Mafraj* | [`plan_jabal_sheikhs_palace.md`](plan_jabal_sheikhs_palace.md) |
| 25 | **The Gallery Cabaret of Erewhon (*Nigāristān-e Charkh*)** | Erewhon City (Mid-Terrace Golden Way West, `(-36, 267)`) | Citadel-level salon `25 m` from the Citadel Grand Stair foot overlooking Lake Erehwon & the Pleasure Dome: Double-Height Sculpture Atrium (6 Meshy PBR sculptures), 14-canvas Masterworks Painting Gallery, Domed Cabaret Theater & live `-sin`/`-se` Poetry-Duel Daises, Fine Dining & Seven-Tap Copper Bar, Rooftop Starlight Terrace & the **Grand Vizier's incognito `+5.4 m` velvet loggia** (`xanadu:grand_vizier_of_xanadu`) | [`plan_erewhon_gallery_cabaret.md`](plan_erewhon_gallery_cabaret.md) |
| 26 | **The Unfinished Mausoleum of the Sultana (*Rauẓa-ye Nā-Tamām*)** | Erewhon Outskirts (East Alph Plateau, `(+440, +425)`, `+170 m`) | Extravagant half-constructed Mughal white-marble, red-sandstone & *pietra dura* money-pit on a 100%-empty plateau across the River Alph gorge dead-level with the Sultan's Citadel: half-clad onion dome wrapped in `+34 m` walkable cedar scaffolding & jib-crane, 4 corner minarets in 4 completion stages, split *char-bagh*, diverted Iziz military iron chains, `184,000 qud` deficit & mutinous masons' pay-camp | [`plan_sultanas_unfinished_tomb.md`](plan_sultanas_unfinished_tomb.md) |

---

## Completed Xanadu Hub Plans (Reference)

- [`completed/plan_two_horns_hq.md`](completed/plan_two_horns_hq.md) — Built on branch `two-horns-hq`
- [`completed/plan_qiblai_oil_yuni.md`](completed/plan_qiblai_oil_yuni.md) — Built on branch `qiblai-oil-yuni`
- [`completed/plan_thalaba_dalab_biohub.md`](completed/plan_thalaba_dalab_biohub.md) — Built on branch `thalaba-dalab-biohub` (`godot/thalaba_dalab_hub.tscn`)
