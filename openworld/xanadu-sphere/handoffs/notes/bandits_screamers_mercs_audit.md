# Audit: Bandits · Screamers · Mercenaries (wardrobe v2 · Hero Stations · hand props)

Repo `C:\Users\travi\Documents\krator-garments` @ `385681d6a` (read-only audit). Paths are repo-relative. Data checks were done with scratch scripts (`brain/.../scratch/a4.py`, output `a4.txt`).

> **ID correction:** the bandit faction codes are **`BF-01..BF-10`** (pirates are `PF-01..06`, mercenaries `MC-01..12`). No `BT-xx` codes exist in `core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md`.

---

## A. Lore and canon

### A1. Screamers: what they are
They are a **feral tribe and raider society** living in and under the ruined **Hexahedron** arcology. They are not a drug and not a mercenary band.
- `LORE.md:436-457` (§6.7):
  - Home: the Hexahedron, a 1,100 m double pyramid, plus out-villages, war-camps and a **coastal raider-barge village** (L438).
  - They **communicate only by screaming, yelling and grunting**. They kidnap outsiders, who later come back as Screamers (L439). They mean it as a favour: they bring foreigners home "so the elders can make them Talk Good" (L441).
  - Raid gear: punji traps, **nets and lassos**, night raids (L439).
  - The chief's palace is a skyscraper lashed to the waist promenade (L445). Captives, "pale and unpainted", go to a pen (L446).
  - Style: **Amazonian post-apocalyptic**, with lashed hardwood, palm thatch and salvaged sheet. **Rust and plastic are "worn as treasure"** (L447).
  - History: they sacked Port Visas about 120 years ago (L448).
  - **Sign: skull and painted dots** (L449, also L1526). Economy: **millipede ranches and orchards** (L450).
  - Screamer wood (L452-457): howl-bamboo, eye-scar bark (they **carve it into masks**), hand-flower trees ("the elders"), skull-pod poles, and **bloodwood sap = the red of their painted dots**.
- `LORE.md:186`: "The Screamers feed captives to one [ruin/hypertree], that warps them into more Screamers." `LORE.md:1598` keeps what happens to captives an **open question**, so stations should not depict the rite explicitly.
- Population is **locked at about 18,000** (band 14,500–28,750) across 4 Broods (`core/simulation/PROPOSAL-RAIDING-FACTIONS.md:208-216`; `core/region/CONTINENTAL-SCOPE.md:37`).
- Pins: Hexahedron **(817,670)**, out-villages **Fort Kalor (863,693)**, Howl-Gate (796,684), Red-Pan and Mirage-Boma, and the coastal barge village **(838,720)** (`CONTINENTAL-SCOPE.md:37-38`).
- Broods (`PROPOSAL-RAIDING-FACTIONS.md:105-111`):

  | Brood | Role / ground | Signature gear |
  |---|---|---|
  | I. Talk-Good Elders | Hexahedron core | 260 farm plots, millipede ranch, `bloodwood-red` and `tar-black` war-paint |
  | II. Howl-Culm | West Cut ambush march, Howl-Gate | `ghostpipe` blow-dart sedative, salvage traps |
  | III. Rust-Skull | Fort Kalor | ruin scrap "forged into jagged machetes/spearheads" |
  | IV. Scald-Mist | Steampits coast | wreck-scavenging, silent dead-drop |

- Camp row (L115): **foot-only (`mounts: null`, `carts: null`)**, thorn and bone-stake boma, skull-totem poles, `ghostpipe`/bitumen firepit, **bamboo captive cage**. Missing bespoke huts (L114): tannery, pottery, kava/sugar-cane war-beer brew, captive-rite shrine, elders' place.
- Trade and language constraints:
  - `trade_regime: raider_autarky_hostile`, zero legal trade (L111, L179).
  - The only exception is a **wordless dead-drop of ≤5 t/yr at Boiling Bay**: scrap blades swapped for `bloodwood-red` and `ghostpipe` (`CONTINENTAL-SCOPE.md:38`; `ESPIONAGE-DIPLOMACY-SCOPE.md:21`, Ruling #11). The broker is PF-04 "Brimstone" Goro (`BANDITS-PIRATES-BOUNTIES-SCOPE.md:74`).
  - **Never mercenaries** (`MERCENARIES-SCOPE.md:63`).
  - **No script and no tongue**: the Screamers have no entry in `lore/tongues-of-krator.html`.

### A2. Bandits
- `BANDITS-PIRATES-BOUNTIES-SCOPE.md:46-61` defines **10 regional factions**. Each has one HQ of 60–150 under a Named Boss, plus 1–4 satellite camps of 12–30 (L14). They follow a 5-stage lifecycle driven by `orderliness` (L16-30).

  | ID | Faction (Boss) | HQ (px,py) | Look / gimmick |
  |---|---|---|---|
  | BF-01 | Hull-Breakers of Boatmurder ("Lord-Admiral of the Dry Fleet") | Boatmurder (766,404) | rotten naval coats, ship ranks, brass pass-token |
  | BF-02 | Broken-Count / Eighty-One Fire-Brands ("The Uncounted") | Jimjam–Serai cleft | millenarian calendar-heretics; burn tax-ledgers |
  | BF-03 | **Chain-Snappers** maroons ("Iron-Collar") | above **Port Koron (912,532)** | runaway Shell debt-peons, **filed iron neck-rings** |
  | BF-04 | Red-Chalk / Broken-Kin Reivers ("Turned-Disc") | NE Korona (1035,390) | unpaid Ardent MC-06; **inverted bronze disc** |
  | BF-05 | Salt-Thirsters / Dust-Cloaks ("Dry-Tongue") | culvert E of Mantis (1113,1164) | demand water/grain/salt |
  | BF-06 | Glass-Eaters ("Cracked Retort") | Mid Basin (1385,1110) | naphtha fire-pots, sulfur smoke |
  | BF-07 | Tin-Skulls ("Unit Zero-Nine") | near Stair (1106,1442) | Stalker scrap-plate, machine-wax |
  | BF-08 | Wildcat's Pack ("The Wildcat") | W of Blakhed (441,1400) | Fellgang highwaymen, "never cut a gorge-rope" |
  | BF-09 | **Scalded Brotherhood / Ash-Lungs** ("Half-Lung") | **Cthonos lava-tube (526,1503)** | respirator-masked penal fugitives |
  | BF-10 | **The Inverted / Upside-Down Masks** ("The Unsacrificed") | sinkhole E of **Nazar (582,1079)** | inverted purple Vothic masks |

- Bounties (L84-99):
  - Tiers T1–T4 run from 20 to 5,000 Talents and are per-polity.
  - Proof tokens are a **`warrant_signet`** or a captain's jack (L96).
  - Prisoners travel by **`cage_cart`** (L95). There are Manhunter / Thief-Taker posses of 4–12 (L98).
- Other lore anchors:
  - Dam-basin bandits in grounded Ancient ships (`LORE.md:923-927`).
  - Wildcat's Boast, Deeds book and earned **Aurochs-horn helmet** (`LORE.md:274-279`).
  - BF-04 origin (`LORE.md:378-380`).

### A3. Mercenaries
- `MERCENARIES-SCOPE.md` (Rulings #85–88):
  - Each company is a persistent `KCAMP` band of **24–120 fighters, plus a smith, chirurgeon, quartermaster and pack-train** (L12).
  - **Rosters come from home-culture census** (L15). This argues against inventing a new ethnicity.
- Twelve traditions MC-01..12 (L44-57). Key looks:
  - **MC-01** Iron Republic *Frikompanier*: *jern'knekt* pike, rifled musket, **spin-rocket** wain.
  - **MC-02** Izani **"The Watch"** (Ancient police station, `LORE.md:316`): musketeers, shield-bearers, sappers.
  - **MC-03** Yuni rifle-banners: long-rifles, camel water-train, tea not spirits.
  - **MC-04/05** Talovolci and Vrivolci **Giants**. Giant bodies are outside the standard MPFB pipeline.
  - **MC-06** Ardent silk-guards: broadsword and *čindžal*, bronze field guns.
  - **MC-07** Beast-Rider lances.
  - **MC-08** Scyvoi and Dasri outriders.
  - **MC-09** *Matok* horse-archers.
  - **MC-10** corsair marines.
  - **MC-11** Fellgang *Kradz* shaft-pioneers and Frogman divers.
  - **MC-12** Yusar hazard-riggers.
- Ten Bourses (L69-82): Iziz Watch (963,985), Roketstad Kontor (632,716), Port Mira (865,895), Talia, Verge/Mungo, Strongbow/Qiblai, Drum, Blakhed, Dilihan/Shell, Silkhead/Ardent Tolbooth.
- Hard constraints:
  - **No heavy walkers**. At most 1 light scout-walker **or one bronze/spin-rocket battery** (L99-100, Ruling #88).
  - Pay is a 20% advance plus weekly retainer (L89-91).
  - Payer witness can be `watch` | `kontor` | `order`.
- Never-hire list (L60-65): Lizardmen, Sasquatch, Screamers, Order of Historians, Cyberliches.

---

## B. What already exists

### B1. `godot/data/characters/godot_native_peoples.json` (63 peoples)

**`screamers` (L21641), 12 tiers: 8 legacy and 4 v2.**
- **8 legacy tiers** use `scr_m_*`/`scr_f_*` garments. These are absent from `kit_godot_native.json` and live only in legacy `kit.json` (v1 HTML-twin):
  - `tg_speaker_elder`, `tg_hex_warden`, `hc_reed_piper`, `hc_net_catcher`
  - `rs_megaphone_brute`, `rs_rebar_warchief`, `sm_whistle_raider`, `sm_fumarole_stalker`
- **4 v2 tiers** (6/6 garments `made_by: godot_native_v2`):
  - `hexahedron_echo_cantor`, `rust_horn_berserker`, `fumarole_ash_ambusher`, `speaker_tower_arch_warden`
- Builder: `godot/tools/godot_native_garments/screamers_native.py`, output `out/screamers_manifest.json`.
- ⚠ **Canon drift:** `tg_hex_warden`, `rs_rebar_warchief`, `rust_horn_berserker` and `speaker_tower_arch_warden` hold **Vothic** gear: `msh_voth_sun_eater_glaive`, `msh_voth_eclipse_carapace_shield`, `msh_voth_drum_panel_shield`. The Screamers have no trade, so Vothic arms make no sense; canon is Fort Kalor scrap machetes and spears.
- No tier exists for **convert/captive, millipede rancher, raider-barge crew, named chief**, or ordinary villagers.

**`bandits` (L32565), 23 tiers: all v2 garments (6/6).**
- Regional crowds:
  - `db_hulk_cutter`, `db_aral_salt_stalker`, `db_matok_wrecker_boss`
  - `ac_dune_ambusher`, `ac_camel_jezailchi`, `ac_oasis_emir_renegade`
  - `ih_broken_stair_footpad`, `ih_legion_deserter`, `ih_boiling_bay_wrecker`
  - `hp_fellgang_reiver`, `hp_godsgate_toll_taker`, `hp_crag_warlord`
- BF tiers:
  - `bf_nazar_chainbreaker`, `bf_retort_raider`, `bf_fume_gang`, `bf_unsacrificed`
  - `bf05_salt_thirster_raider`, `bf05_solta_pan_deserter`, `bf07_tin_skull_mimic`, `bf07_godsgate_scrap_sniper`
- Bosses: `boss_dry_tongue_bf05`, `boss_cracked_retort_bf06`, `boss_unit_zero_nine_bf07`
- Builder: `bandits_cluster2_native.py`, output `out/z_bandits_cluster2_manifest.json`.
- ⚠ **Canon drift in labels** (people note and tier labels):
  - `bf_nazar_chainbreaker` is labelled "BF-03 Nazar Maroon Chain-Breakers". Canon BF-03 is the **Chain-Snappers at Port Koron**; Nazar belongs to BF-10.
  - `bf_fume_gang` is labelled "BF-09 Siphon-Pit Fume-Gangs". Canon BF-09 is the **Scalded Brotherhood / Ash-Lungs at Cthonos**.
- Factions with **no dedicated tiers:** BF-01 (only the generic `db_*` crowd tiers, no boss), **BF-02**, **BF-04** (only `ih_broken_stair_footpad` holds `clan_turned_bronze_disc`), and BF-08 (lives in `fellgangs`).
- **Bosses missing** for BF-01, 02, 03, 04, 08, 09 and 10.

**`fellgangs` (L10131), 13 tiers: 8 legacy and 5 v2.** These matter for bandit dedupe.
- 8 legacy tiers use `fg_*` garments: `blakhed_stairman`, `fowler_icecutter`, `drover_slate`, `coppersmith`, `traveller`, **`barricade_picket`** ("Highway-Choke Barricade Toll Raider"), **`wildcat_boast_hero`** (the BF-08 boss), `kradz_caver`.
- 5 v2 tiers: `rift_cable_winchman`, **`roadsign_buckler_reiver`**, `blakhed_peat_burner`, `kradz_deep_lamp_warden`, `pc_rorri_the_braggart` (PC, Fellgang raider champion).
- Builders: `fellgangs_native.py` and `heroes_jaqaar_matu_rorri_legacy_native.py`.

**No `mercenaries` people exists.** Mercenary-flavoured tiers are scattered:

| Culture / MC | Tier(s) | Garments |
|---|---|---|
| `tabisti` (L23770), free company | `tab_merc_mirror_dervish`, `tab_merc_striped_lancer`, `tab_merc_white_glaive`, `tab_merc_white_pavise` | v2 (`tabisti_mercenary_company_native.py`) |
| MC-02 | `izani.pc_rigo_iziz_musketeer` (PC) | v2 |
| MC-06 | `northern_pass_caravaneers.ardent_silk_guard`, `pc_yuri_silkhead_mercenary` (PC) | v2 |
| PC mercenaries | `jimjam.pc_darmodhi_jimjam`, `yonni.pc_kira_yonni_twin` / `pc_kiri_yonni_twin`, `dasri.pc_kamal_dasri_bandit` | v2 |
| Contract auxiliary | `eternian.aux_arquebus_lancer` | v2 |
| Manhunters | `captives_and_arena.licensed_bounty_hunter`, `izani.shl_enforcer` | v2 |

- **No tiers for** MC-01 Republic *Frikompanier* (nothing in `iron_republic` matches), MC-02 Watch crowd, MC-03 Yuni rifle-banners, MC-11 Kradz pioneers (only `fellgangs.kradz_*`), MC-12 Yusar riggers, or company support staff (quartermaster, chirurgeon, smith, standard-bearer).

### B2. Legacy `godot/data/characters/peoples.json`
Legacy copies: `screamers` (L14762, 8 tiers), `bandits` (L13580, 16 tiers), `fellgangs` (L12310, 8 tiers), `tabisti` (L4021). There is no `mercenaries` people there either.

### B3. Props
The runtime **merges** `props.json` and `godot_native_props.json` (`godot/krator/character_lab/studio_data.gd:566-596`; `godot/krator/character/kchar_native_kits.gd:87`; `godot/krator/item_catalog.gd:16`).
- **Zero holds are truly broken**: every hold id resolves.
- Many holds, though, point at **legacy-only (non-1K-PBR) props**.

| Group | In GN props (v2-ready) | Legacy-only, held by tiers (port candidates) |
|---|---|---|
| Screamers | **none** | `msh_screamer_megaphone_maul` (props.json:4671), `msh_screamer_tuning_fork_man_catcher` (:7474), `msh_screamer_whistling_staff_sling` (:6630) |
| Bandits | `msh_bandit_hullcutter_boarding_axe` (gn:9292), `bdt_dust_cloak_culvert_cleaver` (gn:6336) | `msh_bandit_camel_jezail` (:6078), `msh_bandit_salvage_arbalest` (:6109), `bdt_naphtha_fire_pot` (:9754), `bdt_tin_skull_wax_pot` (:9701), `clan_turned_bronze_disc` (:9356), `msh_stalker_salvaged_hook_blade`, `qirba_waterskin`, `msh_tungang_timber_rail_shield`, `msh_tabisti_flyssa_dagger`, `msh_tabisti_tuareg_arer`, `msh_clan_cindzal_dagger`, `msh_izani_legion_gladius`/`_scutum`, `msh_dalab_axe`/`falx`, `msh_talovolci_round_shield`/`hexagonal_shield`, `cut_hyperbamboo_billhook`, `siphon_flensing_spade`, `relic_sniper_rifle`, `bowl_brinelamp_gourd`, `cut_measure_melon_half` |
| Fellgangs (BF-08) | `rrr_braggart_notched_cleaver` (gn:7550), `rrr_braggart_bearded_hatchet` | `msh_fell_lochaber_axe` (:4501), `msh_fell_slate_targe`, `msh_fell_icecutter_war_pick`, `msh_fell_blakhed_cliff_crossbow`, 9× `fg_*` tools/edibles (`fg_bellseed_starberry_bannock` :10498, `fg_wildcat_boast_aurochs_horn`, …) |
| Mercenaries | `tbm_company_falchion_r`/`_l`, `tbm_gilded_forearm_buckler`, `tbm_company_war_glaive` (gn:8380), `tbm_company_white_pavise`, `msh_bounty_revolving_pepperbox_carbine`, `msh_arena_lead_sling` | `msh_caravan_packhook_partisane`, `msh_izani_aidol_voltigeur_musket`, `msh_dasri_jezail_musket`, `msh_fell_lochaber_axe` (on `ardent_silk_guard`), `ardent_bronze_horn` |

- No edibles exist for the Screamers or bandits in either file. The only fellgang edible is legacy `fg_bellseed_starberry_bannock`.

### B4. Packaging and trade cargo
- `godot/data/props/trade/cultural_packaging_kit.glb` has **48 culture emblems**.
  - **`fellgangs`, `tabisti`, `iron_republic`, `ardent` and `ring_sea_pirates`** are present.
  - **No `screamers`, `bandits` or `mercenaries`** emblems.
- `godot/krator/item_catalog.gd` `PACKAGING_CULTURE_ALIASES` (L18…):
  - **`"bandits": "fellgangs"` (L48)** and `"boatmurder": "fellgangs"` (L47).
  - `tabisti` at L88; `ring_sea_mariners` and `noahs_regret` map to `ring_sea_pirates` (L139-141).
  - There is **no alias for screamers or mercenaries**, and the substring fallback (L645-706) has no case for them either.
- Trade cargo: `godot/data/props/trade/` has no screamer, bandit or mercenary `.glb`. Related catalog entries are `pirate_prize_plunder_sea_chest` (item_catalog L458) and `smuggler_false_bottom_amphora_crate` (L463).

### B5. Hero Stations (`godot/krator/hero_station_rig.gd`)
**There are no bandit, screamer or mercenary-company stations.** Adjacent stations to avoid duplicating:

| Station | Line | Notes |
|---|---|---|
| `ard_tolbooth_muster_bell_rig` | L226 | "Tolbooth Free-Company Muster Bell", the bourse bell; placed L1714 |
| `ard_vaktberg_screamer_cresset_rig` | L239 | anti-Screamer border beacon; placed L1715 |
| 4 Fellgang Family-A stations | L497-549 | `fg_barricade_rail_portcullis_rig` (toll portcullis, close to a bandit toll-gate idea), `fg_blakhed_ropewalk_twister_jack_rig`, `fg_chimes_gorge_stair_gin_hoist_rig`, `fg_kradz_vent_shaft_tripod_rig`; `npc_prop` points at legacy `fg_*` props; placed L1749-1753 |
| `boiling_bay_false_beacon_brazier_rig` | ~L1609 | Wrecker false-beacon, culture `noahs-regret` |
| `pirate_gibbet_prize_steelyard_rig` | L1622 | Prize weighing; overlaps a "paymaster scale" idea |

- The placement map has keys for `tabisti` (L1785) and `noahs-regret` (L1903), but **none for bandits, screamers or mercenaries**. The culture alias map (L1931-1933) folds fellgang, labyrinth and blakhed into `fellgangs`.

### B6. Trailside setpieces (`godot/krator/trailside_setpieces.gd`)
`Vaktberg_ScreamerAbatisAndHorn` (L126), `Outlaws_BrokenCountAndSaltThirsters` (L192), `Outlaws_GlassEatersAndTinSkulls` (L198), `Fell_HighwayChokePicketBarricade` (L260), `Fell_KradzHiddenShaftWaymark` (L266), `BoilingBay_ScreamerDeadDropAltar` (L1065, `ringsea_throne_trailside_kit.glb`).

### B7. Activities and combat
- `godot/data/characters/activities.json`: only **`fellgangs`** has `by_people` entries:
  - EAT L276, DRINK L515, HAUL L1040, WORK L1621. All of them use **legacy `fg_*` props**.
  - **bandits, screamers and tabisti have none.** `captives_and_arena` appears in EAT, HAUL, FIGHT, BRAWL and others.
- `godot/krator/combat/combat_ai.gd` has only 4 profiles (L14 zeijani, L34 islander, L53 hookfleet, L71 corsair). **There are no bandit, screamer or mercenary profiles.** Unknown culture ids fall back to `islander_karakoa_raider` (L134).
  - Legacy bandit props are already referenced as weapons: hullcutter axe at L58/L77, and `msh_bandit_salvage_arbalest` at L59.

### B8. Textures and kits (presence only)
- `core/materials/patterns/`: `bandits/` (2 sets), `desert-bandits/` (1), `fellgang/` (2), `screamers/` (3), `tabisti/` (2). Each set is albedo + normal + roughness + meta.
- Kits:
  - `kits/catalog/krator-master-furniture-screamer.js` (12 hits) and `-fellgang.js` (51)
  - `kits/interiors/sets/fellgang.js`, `post-apoc.js`
  - `kits/tents/src/41-tn-dress.js` (4 hits, from L92)
  - `settlements/screamers/` is referenced in the raiding proposal at L114.

---

## C. Gaps and recommended scope

### C1. SCREAMERS (largest gap: 8/12 tiers legacy, 0 GN props)
**Wardrobe:** rebuild the 8 legacy tiers **in place as v2**, keeping the tier ids. Then add 6 tiers:

| New tier id | Description |
|---|---|
| `scr_fresh_convert` | Half-painted ex-captive in torn foreign clothes (one sleeve Izani or Dilihan), bloodwood dots still wet; the canon hook |
| `scr_millipede_rancher` | Chitin-plate apron, goad pole, ranch-cord sash (Brood I economy) |
| `scr_raider_barge_netman` | Coastal (838,720) bargeman: plastic-float net bandolier, tar-black paint, rusted sheet-metal cuirass |
| `scr_punji_trapper` | Howl-Gate trapper: blindgrass ghillie, bamboo stake quiver, ghostpipe pouch |
| `scr_kalor_scrap_smith` | Fort Kalor forge-hand: rebar apron, welded-mask, scrap-chain tool belt |
| `scr_chief_of_the_waist` | **Named:** palace chief with plastic-and-rust treasure mantle, skull crown, eye-scar bark mask |

**Hero Stations** (Family B; culture key `screamers`; also add a placement key):
1. `scr_captive_pen_shaduf_cage_rig`: a counterweighted pole-sweep lifts a bamboo captive cage from the pen to the promenade lip. The cage rocks and the counterweight stones swing.
2. `scr_howl_culm_wind_organ_rig`: a crank-bellows pushes air through beetle-bored culms. Flap valves pop in sequence; uses the `wind/howl` audio.
3. `scr_millipede_ranch_feed_gate_rig`: a stockade drop-gate rises while a rotating log feed-trough tips orchard mash.
4. `scr_watcher_bark_mask_bow_lathe_rig`: a bow-lathe spins a pale bark blank for carving eye-scar masks. The bow reciprocates and the chisel rest tilts.
5. *(optional)* `scr_raider_barge_net_boom_rig`: a lashed barge boom swings out and drops a weighted net. Rope sheaves turn.

Avoid depicting the captive "rite" itself (`LORE.md:1598` keeps it open).

**Props:**
- Port to GN v2: the 3 legacy weapons above.
- New weapons and tools:
  - `scr_weighted_capture_net`, `scr_liana_lasso`
  - `scr_ghostpipe_blowpipe` (with `scr_ghostpipe_dart_quiver`)
  - `scr_kalor_rebar_machete`, `scr_kalor_scrap_spear`, `scr_skull_pod_rattle`
  - `scr_punji_stake_bundle`, `scr_bloodwood_paint_gourd`, `scr_millipede_goad`
- Edibles: `scr_roast_millipede_segment`, `scr_shade_manioc_cake`, `scr_kava_war_beer_gourd` (or `scr_sugarcane_stalk`).
- Swap the **Vothic holds** on 4 tiers for these props.
- **No packaging triad**, because canon is zero trade. At most one dead-drop cargo `.glb`, `scr_deaddrop_bloodwood_ghostpipe_bundle` (bark bale plus sealed gourd), to pair with `BoilingBay_ScreamerDeadDropAltar`.

**Constraints:**
- No writing or signage glyphs; use the skull and dot motif only.
- Foot-only.
- Hot, dense air (1.87 atm), so no heavy fur or wool.
- Iron comes only as Fort Kalor scrap.
- Rust and plastic count as treasure.

### C2. BANDITS (garments are v2; gaps are canon factions, bosses, props and stations)
**Wardrobe:** add 10 tiers and fix the 2 drifted labels (`bf_nazar_chainbreaker` → BF-10 Inverted context; `bf_fume_gang` → BF-09 Ash-Lungs, or re-label it as generic).

| New tier id | Description |
|---|---|
| `bf01_dry_fleet_deck_captain` | Rotten naval frock and tricorn, brass rank gorget |
| `boss_lord_admiral_dry_fleet_bf01` | Hull-plate epaulettes, salt-crusted admiral coat |
| `bf02_broken_count_firebrand` | Scorched ledger-page sash, Wanderer-star tabard, torch |
| `boss_the_uncounted_bf02` | Hooded and faceless, tally-stick crown |
| `bf03_chain_snapper_maroon` | **Filed iron neck-ring**, Korona karst wraps |
| `boss_iron_collar_bf03` | Massive broken collar worn as a pauldron |
| `bf04_red_chalk_reiver` | Ardent brigandine with red-chalk face, **inverted bronze disc** |
| `boss_turned_disc_bf04` | "Skein-Cutter", silk-skein bandolier |
| `bf09_ash_lung_scalded` | Respirator mask, scald-scar wraps (Cthonos) |
| `boss_half_lung_bf09` | Brass bellows-lung harness |

- Optional: `boss_the_unsacrificed_bf10` (inverted purple Vothic mask) and a v2 `bf08` boss to replace legacy `fellgangs.wildcat_boast_hero`.

**Hero Stations** (`bandits` culture key):
1. `bdt_dry_dock_toll_davit_rig` (BF-01): a ship davit swings a tonnage-dues bucket and lowers the brass pass-token box. The pawl ratchets.
2. `bdt_ledger_bonfire_tally_press_rig` (BF-02): a treadle press snaps tally-sticks and tips a ledger cradle into a brazier.
3. `bdt_outlaw_hq_cage_winch_and_cache_rig`: a ravine prisoner cage winches up while the iron-banded `ol_cache` door swings. This covers ransom and bounty play.
4. `bdt_glass_eater_naphtha_retort_rig` (BF-06): a bellows-pumped retort still. The drip valve, flare and sulfur smoke all move.
5. `bdt_lookout_mirror_tripwire_rig` (`KCAMP.lookout`): a swivelling signal mirror on a tripod, a tripwire bell, and a rotating sentry hood.

`fg_barricade_rail_portcullis_rig` already covers highland toll gates, so do not add one.

**Props:**
- Port to GN: `msh_bandit_camel_jezail`, `msh_bandit_salvage_arbalest`, `bdt_naphtha_fire_pot`, `bdt_tin_skull_wax_pot`, `clan_turned_bronze_disc`, `qirba_waterskin`.
- New:
  - `bdt_dry_fleet_rusted_cutlass`, `bdt_brass_pass_token`, `bdt_tally_firebrand_torch`
  - `bdt_neck_ring_chain_flail`, `bdt_skein_cutter_sickle`, `bdt_ash_lung_breaker_pick`
  - `bdt_inverted_mask_obsidian_knife`, `bdt_warrant_signet` (bounty proof token)
- Edibles: `bdt_stolen_hardtack_jerky_bundle`, `bdt_ransom_salt_cone`.

**Packaging and cargo:** the existing `bandits→fellgangs` alias is acceptable. Optionally add one cargo `.glb`, `bdt_ol_cache_plunder_sack_and_ransom_crate`.

### C3. MERCENARIES (no people exists; this is the biggest design decision)
Canon says companies **draw from home cultures** (`MERCENARIES-SCOPE.md:15`). Two options:
- **(a) Recommended:** a new people **`mercenaries`** ("Free Companies of the Bourses") with mixed ancestry and per-tier MC tags, built like `tabisti_mercenary_company_native.py`.
- **(b)** Distribute the tiers into their home peoples.

Skip **MC-04/05**, which need Giant bodies, and skip MC-06, MC-08 and the tabisti free company, which are already covered.

| New tier id | Description |
|---|---|
| `mc01_frikompani_pikeman` | Republic steel half-plate, guild-bond sash, *jern'knekt* pike |
| `mc01_spin_rocket_gunner` | Leather apron, sooted goggles, rocket quiver |
| `mc02_watch_musketeer` | Izani Watch: salvaged police-style shield-bearer coat, numbered brass badge |
| `mc02_watch_sapper` | Gabion basket, entrenching tools |
| `mc03_yuni_rifle_banner_marksman` | Long-rifle, desert banner pole on back |
| `mc09_matok_wreck_rider_archer` | Felt deel, ruin-breaker hammer |
| `mc10_corsair_marine` | Port Mira boarding jack, grapnel |
| `mc11_kradz_shaft_pioneer` | Rope coils, bore lamp, chitin knee-guards |
| `mc12_yusar_hazard_rigger` | Rad-cape, drone-mule tether rig |
| `merc_company_quartermaster` | Paybook, keyring, coin satchel |
| `merc_company_chirurgeon` | Bloodied apron, instrument roll |
| `merc_company_standard_bearer` | Company colours |
| `merc_bourse_broker_captain` | **Named / PC-preset:** charter case, sash of contracts |

**Hero Stations** (`mercenaries` culture key):
1. `merc_bourse_contract_board_rig`: a rotating slate drum shows posted contracts and bounties. Cards flip and a stamp arm presses the Watch or Kontor seal.
2. `merc_paymaster_talent_strongbox_rig`: a triple-lock iron strongbox, a lid hinge and a counting-tray steelyard for the 20% signing advance. Make it distinct from `pirate_gibbet_prize_steelyard_rig`.
3. `merc_company_forge_wain_rig`: a travelling smith's wagon with bellows, a grindstone wheel and a quench bucket.
4. `merc_spin_rocket_battery_rig` (MC-01; allowed by Ruling #88): the elevation screw tilts the rack, the trainer swivels and a fuse sparks.
5. *(optional)* `merc_chirurgeon_litter_hoist_rig`: a field-tent tripod and stretcher hoist.

The bell is already covered by `ard_tolbooth_muster_bell_rig`.

**Props:**
- Port to GN: `msh_caravan_packhook_partisane`, `msh_izani_aidol_voltigeur_musket`, `msh_dasri_jezail_musket`, `msh_fell_lochaber_axe`, `ardent_bronze_horn`.
- New:
  - `merc_jernknekt_pike`, `merc_republic_rifled_musket`, `merc_watch_riot_shield`, `merc_yuni_long_rifle`
  - `merc_company_charter_scroll`, `merc_paybook_ledger`, `merc_talent_purse`
- Edibles: `merc_hardtack_salt_pork_ration`, `merc_tea_brick_canteen` (dry-law) and `merc_spirits_flask`.

**Packaging:** use the home-culture triads (`iron_republic`, `izani`, `yuni`, `ardent`, `tabisti`). Optionally add a `"mercenaries": "iron_republic"` alias (Kontor). No new triad is needed.

### C4. Broken holds and wiring summary
- **No truly broken holds.** About 35 hold references are **legacy-only props** (table B3) and should be ported to `godot_native_props.json` before a v2 release:
  - **Screamers 3/3 weapons**
  - **Bandits about 20 holds**
  - **Fellgangs 4 weapons and 9 tools**, also used by stations L511-544 and activities.json.
- Missing wiring to add after building:
  - Placement keys in `hero_station_rig.gd` near L1700-1910 for `screamers`, `bandits`, `mercenaries`.
  - `combat_ai.gd` profiles: suggested `screamer_net_ambusher` (capture-first, non-lethal grapple), `bandit_highwayman`, `merc_pike_and_shot`.
  - `activities.json` `by_people` for `screamers` and `bandits` (EAT, DRINK, WORK, FIGHT).
