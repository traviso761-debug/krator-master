# Pilgrimages & Diplomacy — Godot-native Audit (read-only)

Repo: `C:\Users\travi\Documents\krator-garments` · branch `gemini-garments` · audited 2026-12-03 · no repo files touched, zero Meshy calls.
Paths are repo-relative; `L` = line number.

---

## 0. TL;DR

- **The canon is rich, the Godot side is thin.** The JS sim has shipped pilgrim cohorts, observances and the Pilgrim's Market (`core/simulation/PLAN-PILGRIMS.md` L3, "Implemented & Verified 2026-11-27"). Diplomacy has a **locked** scope: 3-tier legations, diplomatic pouches, 6 treaty instruments, spy services (`core/region/ESPIONAGE-DIPLOMACY-SCOPE.md` L4, Rulings #111–114).
- **Godot today:** pilgrims are **counters, not walkers.** Longsong's affairs log has party sizes (`godot/oidong/ov_monastery_affairs.gd` L173–184). Skywatch swaps 8↔36 "active_pilgrims" on almanac dates (`godot/skywatch/sw_sim_layer.gd` L5531–5534, L5601–5628). The Cham festival (`godot/oidong/ov_monastery_cham.gd`) and the Skywatch Silent Moot (`sw_sim_layer.gd` L3174, L3646–3787) are the only **embodied** rite and festival events.
- **Diplomacy in Godot** is a 101-line `KSimFaction` with relations, treaty tags, intel and Talent transfer (`godot/krator/sim/ksim_faction.gd`). The polity graph has 20 factions (`ksim_world_polities.gd` L4–68), but it has **none of the scope's core diplomatic players**: Iziz, Voth, Dalab, Jimjam, the Iron Republic, Ys and Yuni-proper. Its treaty vocabulary (`tribute/trade_charter/intel_sharing/escort_pact/pasture_rights/prismarchy_seat/vassalage`, L89) **does not match** the locked `SIM.treaty` kinds (scope L48–57).
- **Content is ~25 % there.** There are 2 pilgrim tiers, about 17 envoy/delegate tiers and about 80 clergy tiers. Some rite clips already exist (`pilgrim_prostrate`, `envoy_bow_scroll`, `monk_kora_walk_wheel`, `cham_vow_bow`, `cham_seal_binding`). There are many staffs, censers and seals, and 30 shrine/truce trailside setpieces. Missing: badges, tokens and khata as props, any audience-hall or embassy Hero Station, and gift-presentation, kneel-audience, kowtow and seal-stamp clips. Pilgrim crowds and caravans are not embodied either.
- **Calendar mismatch.** Canon year = **365 d** (`LORE.md` L39, L1576). Skywatch's moot math uses **360** (`godot/skywatch/sw_celestial.gd` L526). Cham uses 365 (`ov_monastery_cham.gd` L20). A shared `KCalendar` is a prerequisite.

---

## A. Canon

### A1. Pilgrimage & festivals
| Item | Source |
|---|---|
| JS contract: opt-in, zero baseline drift, `ksim.gd` untouched, 0.00 ledger residual for meals, souvenirs and offerings | `core/simulation/PLAN-PILGRIMS.md` L5–9 |
| `SIM.calendar` cycles (drifting, lunar, sub-daily) → `S.windows` | PLAN-PILGRIMS L15–18 |
| `SIM.observance`: forbidActs, closeKinds, openKinds (vigil), holdRecipes, roleSched, banners, lamps | PLAN-PILGRIMS L20–36 |
| `SIM.pilgrimage`: internal circuits + cross-regional floods. Gated by presence/stance; escorted cohorts (Eternian wardens, lodgeOnly, forbidKinds); tiered lodging → `core/camp` overflow tents | PLAN-PILGRIMS L38–43 |
| `SIM.pilgrimMarket`: lots stocked only from streams that actually arrived; covert lots; taxed purchase | PLAN-PILGRIMS L45–48 |
| Polity matrix: Jimjam (Double Dark 91 d, Day Outside, Solstice d350, Concordance 434 d), Xanadu (kora, decree feasts, Phēr launches), Order (Singing Gjár), Voth/Dalab/Hykkousoi/Lizardmen | PLAN-PILGRIMS L52–59 |
| Ruling #79: Xanadu Minor Pilgrim Circuit Erehwon↔Theodiga↔Qiblai↔Opal Valley↔Chorten-Gate (1026,1602); demand for tea, incense, silk prayer-scarves and **pilgrim-tokens** | `core/region/CONTINENTAL-SCOPE.md` L108, L448–449 |
| Major passenger spines: Dalab medical/reformation supplicants, **Ys Amphitriton quadrennial truce pilgrims**, Drum arena, scholar envoys | CONTINENTAL-SCOPE L450 |
| Temple priests & servants consumer class (incense, camphor, wax candles, sacramental oil, vestments) | CONTINENTAL-SCOPE L223 |
| The Singing Gjár is "the Decree's holiest place outside…" (pilgrimage site) | `openworld/oidong-highrift/PLAN.md` L91; `openworld/SITES.json` L145 (`ssinggjar01`, state planned) |
| Jimjam sky calendar: Double Dark every 91 d, Great Round, temple arch = solstice anchor, Eye school / Eighty-One heresy, Raja's Eye quest | `LORE.md` L700–722 |
| Year = 365 d (shared sky code's 360 is a simplification) | `LORE.md` L39, L1576 |
| Owner open question: religions of Iziz, Yuni, Beast Riders and Hykkousoi are undefined. On record: Dalab's God, the Republic Pantheon, Voth's Temple and ancestor cult, Xanadu's Decree and Broken Wheel, the Altar of the Abyss, the Deep Aquifer, Jimjam's calendar, Beast Rider nature shrines | `LORE.md` L1609 (and L357, L432, L467, L479) |
| The God's Road (Coyote trickster): Sleeping City → Gate → Trickster's House, 1,938 km, top 7,728 m | `openworld/gods-road.json` L1–30; `openworld/ANCIENT-ROADS.md` L149–150 |
| Umapampa keeps the Double Bright, Guari the Double Dark (megalith lunar festival) | `openworld/LEY-LINES-SCOPE.md` L15 |
| Caravan truce-cairn (Chimes gorge) and Apu boundary huaca | `openworld/ley_lines_scope.json` L567, L1683 |

No openworld JSON encodes pilgrim routes, shrine networks or festival calendars as data. The only routing data is the God's Road polyline. *Silent Moot* exists only in Godot data and skills, not in `openworld/`.

### A2. Diplomacy
| Item | Source |
|---|---|
| 3-tier presence: **A** extraterritorial embassies (Iziz Embassy Quarter, Voth Foreign Canton, Dalab Embassy Row, Roketstad, Ys, Erehwon Envoys' Terrace, Yuni Diwan…); **B** border fondacos only (Eternal State: Farport, Palewharf, Bastion; Xanadu at Nulab); **C** wartime caretaker compounds (Iziz↔Voth) | ESPIONAGE-DIPLOMACY-SCOPE L11–18 |
| Polities with **zero** legations: Lizardmen, Sasquatch (silent equinox barter at Skywatch only), Screamers, Hub 01, Cyberliches | ibid L20–21 |
| Diplomatic pouch (0.5 t, customs-immune), `suspicion` 0–100, Sovereign Pouch Seizure: persona non grata / CARETAKER 90 d / +15 % tariff, or a −2 scandal on a false alarm | ibid L23–30 |
| `SIM.treaty` kinds: `commercial_pact`, `punitive_tariff`, `transit_rights`, `embargo`, `war_blockade`, `witnessed_truce` (Order-witnessed / Amber-Seal escrow) | ibid L48–57 |
| Neutral rerouting homeostasis (Port Mira, Ys, Tauranga-Hikau, Silkhead, Battered Isle, Span) | ibid L59–62 |
| 6 intelligence services; blueprint theft; artisan defection; sabotage → KCONS repair; orderliness cap ±0.06 | ibid L66–107 |
| Contacts on record: embassies in Dalab (Iziz, Voth, Order, Republic); Voth's clan-compound embassy in Iziz; Dilihan↔Iziz envoys via the Hykkousoi League | `LORE.md` L1547–1554, L232 |
| Politics draft (not built): bowl model, contests as authored data, "diplomacy failed" as a latent-war trigger; the player is the main actor | `core/simulation/PLAN-POLITICS.md` L1–5, L9–12, L42–76 |
| JS `SIM.presence` / `SIM.stance` exist | `core/simulation/77-sim-1-world.js` L22, L25 |

**Hostages, gift economy, audiences and marriage diplomacy:** no canon text found in `core/region/*.md`, `PLAN-POLITICS.md` or `LORE.md` beyond a royal-truce qvevri jar (`LORE.md` L1435) and Handspeak moot-amphitheatres (L1442). This is an open design area.

---

## B. What exists in Godot

### B1. Systems
| System | What it does | Path |
|---|---|---|
| Longsong affairs | 5 bells; diplomacy windows 10–13 and 15–17; envoy rotates by `day % 5` (5 envoys, including the Xanadu chancery "singing_gjar_pilgrimage_safe_conduct"); `audiences_held` and `dispatches_sealed` counters; pilgrim parties (3–7) from 5 origins at hours 9, 14 and 18. Log only, **no walkers**. Diplomatic Reception Pavilion + `xanadu_court_palanquin` fixture | `godot/oidong/ov_monastery_affairs.gd` L9–26, L160–184, L325 |
| Cham festival | Day 180 of 365, 5 acts 08–16, 8 rigged dancers + 4 musicians, festival tents, ledger-closed offerings, `festival_pilgrims ≥ 180` metric. **Acts use generic `walk/attack/idle` clips** even though `cham_*` clips exist | `godot/oidong/ov_monastery_cham.gd` L1–37, L83–211 |
| Monastery HUD | "PILGRIMAGE & CHAM FESTIVAL" panel | `godot/oidong/ov_monastery_hud.gd` L245 |
| Skywatch pilgrim cohort | Pilgrim count 8, or 36 on an astrological occasion. Rents beds across 10 lodgings, eats flatbread and chai, exports almanacs, books `pilgrim_revenue`. **Abstract.** | `godot/skywatch/sw_sim_layer.gd` L5531–5628 |
| Skywatch Silent Moot | Equinox days 18–27 and 198–207 (on a **360-day** year). Cairn barter slabs, embodied Sasquatch actors, witness pavilion `sw_moot_witness_pavilion` with truce witnesses, `silent_moot_broker` tier, rumour line | `sw_sim_layer.gd` L97, L1748–1759, L3610–3787; `godot/skywatch/sw_celestial.gd` L502–554 |
| Faction core | relations ±100, treaty tags, SEEN/SAID/INFERRED intel, conserved Talent transfers, `establish_treaty`, `trade_intel` | `godot/krator/sim/ksim_faction.gd` L21–101 |
| Governance | 6 archetypes; decrees include `festival_prep`, `envoy_hospitality`, `pilgrim_hospitality`, `envoy_court`; escort/pasture stipends | `godot/krator/sim/ksim_governance.gd` L9–49, L125–146 |
| World polities | 5 countries, 4 orders/guilds, 3 tribes, 8 settlements; 17 seed treaties | `godot/krator/sim/ksim_world_polities.gd` L13–87 |
| Polity HUD | Lists treaties per faction (text only) | `godot/krator/sim/ksim_polity_hud.gd` L101–119 |
| News | "the ground diplomacy will stand on": standing by hearsay, carry-out by caravan | `godot/krator/news.gd` L2–21, L211, L370 |
| Combat | `hookfleet_truce_enforcer` profile using `hf_port_mira_truce_charter_seal` | `godot/krator/combat/combat_ai.gd` L53–68; `weapons_data.gd` L314–326 |
| Ride cars | `kl_suudme_treaty_barge` with `Slot_Cargo_TreatyCoffers` | `godot/krator/ride_cars.gd` L95–100 |
| Authored crowd | Monk-pilgrims, highland pilgrims, a prayer-wheel villager and "Envoy Qiao · Qiblai" with talk lines (static spawns) | `godot/krator/sim_crowd.gd` L2380, L2652–2741, L3226–3322 |
| Tests | Monastery M7 (audiences ≥ 2, pilgrims ≥ 9), M9 (Cham), governance (8 oks), news, skywatch | `godot/tests/oidong_monastery_full_test.gd` L155–201; `godot/tests/sim/ksim_governance_test.gd`; `godot/tests/news_test.gd` |

**Absent in Godot:** embassies and legations as places, envoy travel, the pouch, any treaty lifecycle (sign, breach, expiry), hostages, gifts as diplomatic acts, audiences as a player interaction, truce *zones* as sim volumes (only setpieces and buoys), a festival or observance scheduler outside Longsong and Skywatch, pilgrim caravans on world roads, a diplomacy UI beyond a text list, and a Pilgrim's Market.

### B2. Peoples tiers (`godot/data/characters/godot_native_peoples.json`: 63 peoples / 1,087 tiers; 102 match clergy/envoy terms)
- **Pilgrims (2):** `xanadu.pilgrim_festival_longsong` (L29585) and `xanadu.qib_kora_pilgrim` (L29620). Also the generic studio word list `"pilgrim"` (`godot/krator/character_lab/studio_data.gd` L23).
- **Envoys/legates (~17):** `eternian.farport_overseas_envoy` L8744 · `historians.lux_envoy` L12853, `skywatch_visiting_scholar`, `oidong_courier` · `islanders.het_exile_envoy` L15187 · `izani.dil_hykk_envoy` L16495, `pc_legatus` · `kulanewa.pc_suudme_treaty_envoy` L19807 (+ `suudme_kellakoda_cantor` "Truce Witness" L19749) · `xanadu.pc_floral_envoy` L29210, `qiblai_prismatic_delegate` L29596 · `xanadu_expats.xan_dalab_envoy / xan_yuni_envoy (L36594) / xan_citadel_envoy` · `yonni.sun_sabre_scabbard_envoy` L30528 · `yuni.yuni_hero_qiblai_legate` · `talovolci.envoy` · `tabisti.pc_azure_emir` · `hayrant.kuran_legation_elder` · `tungang.lodge_master_dispatcher` · `northern_pass_caravaneers.silent_moot_broker` L37679.
- **Clergy (~80):** e.g. Chichani `sun_high_priest`, `temple_ordinator` (L4193), `grey_penitent` (L4220); Izani `flamen`, `pontifex`; Jimjam `astronomer_priest`, `sibyl`, `oracle_attendant`; Xanadu `priest` + 8 order monks; Dalab `solar_eye_high_priest`; Hykkousoi `amphitriton_abyssal_priest`; Yusar electro-priests; many shamans and oracles.
- **Gaps:** no envoy tier for **Voth, Dalab-native, the Iron Republic, Jimjam, Ys/League or Iziz-capital**, which are the Tier-A embassy owners. No pilgrim tiers outside Xanadu (Dalab supplicant, Amphitriton truce pilgrim, Jimjam Double-Dark pilgrim, Voth penitent pilgrim, Order scholar-pilgrim). No hostage/ward tier, embassy guard, interpreter/dragoman or herald (beyond the Cham herald and the Korona Hām herald).

### B3. Activities & clips
- `godot/data/characters/activities.json`: `WORSHIP` L1988 (kneel_pray, enter bow_formal, **gap "prostration; raised arms"** L1996, by_people props); `PRIEST` L2107 (orate + censer, gap "leading a rite"); `HONOUR` L2206 (kneel, gap "laying an offering" L2213); `CHAM` L2277 (spectator role → pilgrim clips); `GREET` L3112 (wave, bow_court, nod); `PROSTRATE`, `WATCH_CHAM`, `UNLOAD_CARAVAN`, `PRESENT_CHARTER` (envoy_bow_scroll + scroll + `xan_vizier_decree_seal`) at about L3846–3870. Other relevant gaps: "laughing, a handshake, an embrace" L867, "a throne pose" L2781, "a furtive hand-over" L2839, "singing" L2275, "folk dances" L2326.
- `godot/data/characters/clips.json` (343 clips) has `bow_formal` L2767, `bow_court` L2774, `kneel_pray` L3078, `double_dark_ramp_procession` L3974, `cham_seal_binding` L4451, `cham_vow_bow` L4461, `monk_kora_walk_wheel` L4568, `pilgrim_prostrate` L4691, `pilgrim_applaud_watch` L4701, `envoy_bow_scroll` L4725, `eternian_brush_register_scroll` L5074, `hookfleet_truce_seal_decree` L5617, `double_dark_present_offering`, `voth_solstice_heart_offering`, `eternian_closed_eye_reverence_bow`, `islander_kava_cup_clap_toast`, `banquet_recline_toast`, `guari_captive_kneel_bound`. Procedural: `godot/krator/kchar_anim.gd` L25, L113–118, L709.
- **The WORSHIP "prostration" gap note is stale.** `pilgrim_prostrate` exists but is only wired to `PROSTRATE`/`CHAM`, not to WORSHIP's clip pool.
- **Missing clips:** gift presentation (two-hand offer of a casket or bolt), receive-gift, kneel-and-wait audience, kowtow (repeated), seal/wax stamping at a desk, treaty signing (brush or quill), handshake/forearm clasp, oath on a relic, hostage hand-over, herald proclaim (scroll unrolled), pilgrim staff-walk (staff-in-hand locomotion), circumambulation with offering, votive-lamp lighting, khata draping, sprinkling or ablution, procession carry (palanquin/reliquary, 2–4 bearers).

### B4. Props
- `godot/data/characters/props.json` (587) and `godot_native_props.json` (475). Relevant existing props:
  - Staffs: `msh_yonni_staff`, `etno_khakkhara_ring_staff`, `dalab_solar_eye_staff`, `coy_sacred_runner_plume_staff`, `xnv_vizier_serpent_staff`.
  - Censers: `censer`, `jj_sibyl_alabaster_censer`, `vth_dhelv_ancestor_censer`, `abyss_crystal_altar_censer`.
  - Prayer: `xan_hand_mani_wheel`, `qiblai_soundgrid_prayer_scroll`, `xan_caravan_route_prayer_pennant`, `hist_pecha_sutra_bundle`.
  - Seals and credentials: `xan_vizier_decree_seal`, `hf_port_mira_truce_charter_seal`, `hist_courier_seal_baton`, `etn_farport_seal_pike`, `xexp_serai_treaty_touchstone_case`, `xexp_yuni_credential_volt_scroll`, `qiblai_decree_prism_scepter`, `scroll`.
  - Offerings and relics: `kimr_mimbres_killhole_offering_bowl`, `hist_lead_relic_caddy`.
  - Edibles: `bread`, `dasri_tannur_date_flatbread`, `pher_cacao_cake_wedge`, `liz_lakecake_*`, `fg_bellseed_starberry_bannock`, `Bite_/Sip_` items, many gourds and flasks.
  - Moot: `cairn_truce_clapper`, `salt_assay_scale` (`sw_sim_layer.gd` L97).
- **Missing props:** pilgrim tokens and badges (Ruling #79 names `pilgrim-tokens`), khata / silk prayer-scarf, scallop-style shrine badges per faith, votive lamps and candles, offering baskets and garlands, pilgrim gourd/water-flask variants per faith, pilgrim passports / safe-conduct tablets, diplomatic pouch (lead-stamped satchel), credentials case, gift caskets and bolts of brocade, tribute chest (hand-held), wax-seal matrix + sealing-wax stick, treaty diptych/codex, hostage token/ring, herald trumpet/standard, embassy pennants and protecting-power pennant, Amber-Seal escrow coffer. Pilgrim edibles: tsampa ball, prasad sweet, Double-Dark fasting cake, ghat honey-milk cup, festival bread.
- Trade bulk: `godot/data/props/trade/*.glb` has `chapterhouse_sutra_crate`, `container_treasury_coffer`, `frankincense_resin_sack` and `ampala_tablet_coffer`, which can be reused for tribute and gift cargo.

### B5. Hero Stations & trailside
- `godot/krator/hero_station_rig.gd` (2,803 L, 124 `glb_path`s). Devotional ones: `theodiga_great_prayer_wheel` L12, `dalab_god_cabinet_terminal_shrine_rig` L444, `abyss_salt_crystal_altar_rig` L807, `kl_suudme_kellakoda_clearing_bell_rig` L1098, `voth_solstice_sun_brazier_altar_rig` L1112, `pm_pukamani_bullroarer_wind_rig` (truce-ring) L925–931/L1801, `port_mira_truce_semaphore_chain_rig` L1570–1575/L1896, `liz_bianzhong_silent_bell_rack_rig` L390. **There is no audience/throne, chancery seal-press, embassy gate, treaty table, votive-lamp rack, offering altar for pilgrims, or reliquary-procession station.**
- `godot/krator/trailside_setpieces.gd` (171 entries; about 30 shrine, cairn or truce pieces). Examples: `Qiblai_KoraPrayerWheelChorten` L327, `Qiblai_AlphGhatHoneyMilkShrine` L333, `SingingGjar_FellgangVugShrine` L41, `Godsgate_FourTongueRimeShrine` L144, `Voth_RoadsideAncestorUrnShrine` L814, `Driyan_SutonQappuBilingualTruceStele` L826, `PortMira_FiftyKmTruceBoundaryBuoy` L1035, `PM_PukamaniTruceRingPoles` L668, `Kolli` shared-well truce kerb L408–410, `Hikau_WhiteMoonMaraeAncestorPost` L1017, `Hykkousoi_GrownNacreTideShrine` L1047. These are inspect-only and carry no sim hook such as blessing, rest, token stamp or truce-zone membership.
- Kits: "Silent Moot Monolith" and "Barter Slab" (`godot/data/kits/kits-manifest.json` L45498–45633).

---

## C. Recommended scope

### C1. Design principles
1. **Mirror the JS contracts and don't reinvent them.** Godot `KPilgrimage`, `KObservance`, `KTreaty` and `KLegation` should use the same field names as `SIM.pilgrimage`, `SIM.observance` and `SIM.treaty`, so baked `openworld` data drives both.
2. **Bowl model** (PLAN-POLITICS L42–65). Treaties, festivals and envoys move inside authored bounds. Irreversible acts (expulsion, war wake, hostage execution) need a player push.
3. **Ledger closure.** Offerings, gifts, tribute, ransoms and pilgrim spend go through `KSimFaction.transfer_talents` or the settlement `_book_*` calls with 0.000000 residual.
4. **Embodied at LOD0, abstract at LOD1+.** Pilgrim cohorts are counts on the world graph and become rigged walkers only in the streamed bubble (reuse `sim_crowd.step_external_pool`, `sim_crowd.gd` L190).

### C2. Phased plan
| Phase | Deliverable | Reuse | Exit test |
|---|---|---|---|
| **P0 Calendar & data** | `godot/krator/kcalendar.gd`: 365-d year, solstice d350, Jimjam cycles (Double Dark 91 d, Concordance 434 d, Day Outside), equinox windows, per-faith feast table from `godot/data/faith/festivals.json`. Migrate the Skywatch moot (360→365) and Cham onto it | `sw_celestial.gd` L522; PLAN-PILGRIMS L15–18 | Moot and Cham days are stable across 3 simulated years; Jimjam Double Dark drifts +1 d/yr (LORE L700) |
| **P1 Observances** | `KObservance` (forbidActs, close/openKinds, lamps, banners, roleSched) applied to Skywatch, Longsong and Esper places | PLAN-PILGRIMS L20–36; `es_sim_layer.gd` L52 (PRAY) | Double-Dark freeze closes kilns and courts; vigil opens temples; no SIM.WAKE stalls |
| **P2 Pilgrim cohorts (abstract → embodied)** | `KPilgrimage` streams on world roads (origin, shrine, window, lodging prefs, governance mode). Skywatch's 8/36 swap and Longsong's counters become cohort records. LOD0 spawns staff-walking pilgrims; overflow tents | `ov_monastery_affairs.gd` L173–184; `sw_sim_layer.gd` L5531–5628; `sim_crowd.gd` | Cohort arrives, lodges in inns then tents, spends, departs; 0.00 ledger; ≥ 1 embodied cohort visible at Longsong and Skywatch |
| **P3 Shrine interactions** | Trailside shrines and devotional Hero Stations get `blessing` hooks: rest buff, token stamp into a **pilgrim passport** item, offering (Talent or good) → shrine treasury. Wire WORSHIP/HONOUR/PRIEST to the new clips | `trailside_setpieces.gd` prompts; `hero_station_rig.gd` stations | Player completes the Xanadu Minor Circuit (5 stamps) and gets a reward and a news item |
| **P4 Pilgrim's Market** | Seasonal market at a flood seat (Longsong's Cham or Skywatch on an occasion) stocked only from arrived streams | PLAN-PILGRIMS L45–48; `news.gd` carry_out | A blocked stream removes its lots; purchases close the ledger |
| **P5 Diplomacy core** | Extend `KSimFaction` with `stance` (allied, friendly, neutral, cold, hostile, war). New `KTreaty` records: kind ∈ the 6 locked kinds **plus** the existing Godot kinds, kept as a compatibility enum. Fields: start, expiry, witness/escrow, breach. Add the **missing Tier-A polities** (Iziz, Voth, Dalab, Jimjam, Iron Republic, League of Ys, Yuni, Eternal State) to `ksim_world_polities.gd` | `ksim_faction.gd` L45–95; scope L48–57 | Embargo shuts listed goods and rerouting via a neutral port keeps food floors; `witnessed_truce` breach triggers an Order embargo |
| **P6 Legations & envoys** | `KLegation` (tier A/B/C, host, sender, status ACTIVE/CARETAKER, suspicion, staff). Envoy convoys travel with pouches. Audiences are scheduled at host courts (generalise the Longsong envoy rotation) | `ov_monastery_affairs.gd` L160–171, L325; `news.gd` | Pouch seizure at suspicion ≥ 75 either flips the legation to CARETAKER for 90 d with +15 % tariff, or gives a −2 scandal |
| **P7 Player diplomacy loop** | Audience UI: present credentials, gifts, petitions, and sign or stamp a treaty. Gifts scale relation by value × cultural preference. **Hostage/ward exchange** as a treaty clause (collateral NPC lodged at a legation; release on expiry; ransom). Truce zones as `Area3D` volumes (Port Mira 50 km, Silent Moot cairns, Pukamani ring) that suppress combat AI aggression | `ksim_polity_hud.gd`; `combat_ai.gd` truce profile | E2E: player delivers gifts, wins `commercial_pact`, tariff falls in the trade sim; a breached truce zone posts a bounty |
| **P8 Festivals at scale** | Per-faith flagship festivals as data-driven events (Cham pattern generalised: acts, ring layout, spectator role, offerings): Jimjam Great Round / Double Dark, Ys Amphitriton quadrennial truce, Voth solar triumph, Dalab Reformation session, Skywatch moot | `ov_monastery_cham.gd` structure; activities `CHAM.by_role.spectator` | Each festival spawns ≥ 8 performers + ≥ 24 spectators at LOD0 with ledger-closed offerings |

### C3. Content lists

**Fits (new tiers, via the Godot-native 1K PBR pipeline `godot/tools/godot_native_garments/`)**
- Pilgrims (8): Dalab medical/reformation supplicant; Ys Amphitriton truce pilgrim; Jimjam Double-Dark night pilgrim (lamp veil); Voth ash-penitent pilgrim (reuse the `grey_penitent` base); Order scholar-pilgrim to the Gjár; Eternian escorted-cohort pilgrim + **cohort warden** (PLAN-PILGRIMS L41); Coyote God's-Road runner-pilgrim; Beast Rider Deep-Root shrine pilgrim.
- Envoys (8): Voth Foreign-Canton envoy (purple/gold); Iziz Imperial legate-envoy (civil, not `pc_legatus`); Iron Republic Kontor consul; Jimjam Raja's envoy (almanac sash); League of Ys consul; Dalab Embassy Row genepriest-diplomat; Eternian Farport factor-commissioner; Amber-Seal escrow notary (neutral).
- Support (5): dragoman/interpreter, herald, embassy guard (sending-culture kit), diplomatic-pouch courier, hostage-ward (noble youth, two cultural variants).

**Hand props (about 30)**
- Pilgrimage: pilgrim token per faith (6), passport tablet with stamp slots, khata scarf, prayer-scarf bundle, votive lamp, offering basket, garland, pilgrim water-gourd per faith (3), cohort-warden tally baton.
- Diplomacy: diplomatic pouch, credentials case, gift casket, brocade bolt, wax-seal matrix + wax stick, treaty diptych, herald trumpet, protecting-power pennant, hostage ring/token, Amber-Seal escrow coffer (hand-held).
- Edibles: tsampa ball, prasad sweet, Double-Dark fasting cake, ghat honey-milk cup, festival flatbread. Use the edible pipeline's `Bite_`/`Sip_` naming.

**Hero Stations (8)**: Audience Throne & Petition Dais (per-culture skin), Chancery Seal-Press & Wax Brazier, Treaty Table (two-sided, witness stool), Embassy Gate & Protecting-Power Mast (Tier C swap), Votive Lamp Rack (pilgrim light-a-lamp), Pilgrim Passport Stamp Kiosk, Reliquary Procession Litter (4-bearer), Amphitriton Truce Altar (Ys).

**Trailside (6)**: pilgrim rest-shelter with water jar (per region), circuit waymarker (Xanadu chorten-pillars), safe-conduct toll post, festival-tent cluster (transient), legation milestone (Tier B "no-go" glyph, building on L898), envoy camp.

**Textures**: brocade and silk (envoy robes), lead-seal and wax, khata silk, per-faith token metals (bronze, nacre, alabaster, iron), embassy pennant cloths (sending-culture palettes).

**Clips (14; Meshy or procedural via `kchar_anim.gd`)**: `gift_present_two_hand`, `gift_receive`, `audience_kneel_wait`, `kowtow_repeat`, `seal_stamp_desk`, `treaty_sign_brush`, `forearm_clasp`, `oath_on_relic`, `hostage_handover`, `herald_proclaim_scroll`, `pilgrim_staff_walk` (locomotion), `votive_lamp_light`, `khata_drape`, `procession_bear_litter`. Also wire the existing `pilgrim_prostrate` into WORSHIP and the `cham_*` clips into the Cham acts (currently walk/attack/idle, `ov_monastery_cham.gd` L26–37).

### C4. Reuse map
| Need | Reuse |
|---|---|
| Festival event skeleton | `ov_monastery_cham.gd` (acts by hour, ring spawn, forced flag, ledger offerings) |
| Audience scheduler | `ov_monastery_affairs.gd` envoy rotation, pavilion and palanquin |
| Truce/moot zone | Skywatch moot slabs + witness pavilion (`sw_sim_layer.gd` L1748, L3652) |
| Lodging overflow | `_sync_rentable_beds_occupancy` (`sw_sim_layer.gd` L5531) + `core/camp` tents |
| Standing/opinion | `news.gd` `standing` / `standing_abroad` |
| Money | `KSimFaction.transfer_talents` (conserved) |
| Truce enforcement AI | `combat_ai.gd` `hookfleet_truce_enforcer` |
| Treaty cargo | `ride_cars.gd` `kl_suudme_treaty_barge`; trade `container_treasury_coffer.glb` |
| Activity props by people | `activities.json` `by_people` / `by_role` |

### C5. Test contract (proposed new headless tests under `godot/tests/`)
1. `kcalendar_test.gd`: 365-d year; moot windows; Double Dark +1 d/yr; Cham d180.
2. `pilgrimage_test.gd`: cohort lifecycle (depart → road → lodge → rite → depart), overflow tents strike to 0, ledger and money residual = 0.000000, a hostile stance blocks a non-covert stream, an escorted cohort never enters `forbidKinds`.
3. `observance_test.gd`: closeKinds closed, openKinds 24 h, recipes held (smoke = 0), no wake stall.
4. `diplomacy_test.gd`: all 6 treaty kinds apply and expire; breach of a witnessed truce triggers the witness embargo; embargo reroute keeps the 14-day food floor; pouch seizure has both outcomes; the legation goes CARETAKER for 90 d.
5. `audience_e2e_test.gd`: gift value × preference → relation delta; treaty signed; hostage lodged and released; truce-zone Area3D suppresses aggression.
6. Regression: `oidong_monastery_full_test.gd` M7/M9 and `skywatch_test.gd` stay green (moot migration must keep 39/39).
7. Embodiment: 0 box NPCs; every new tier loads in Character Lab; every new clip passes the skeleton retarget for `mpfb_male/female/giant`.

### C6. Open design questions for the owner
1. **Religions** of Iziz, Yuni, the Beast Riders and the Hykkousoi (`LORE.md` L1609). Pilgrim fits and tokens depend on them.
2. **One calendar or many?** Is Jimjam's reckoning the common dating (`LORE.md` L1552) and the festival clock for everyone?
3. **Hostages:** canon or not? Voluntary wards (fosterage) or coercive? Can the player be one?
4. **Gift economy:** per-culture preference tables (who prizes books, who prizes beasts), and is refusing a gift an insult?
5. **Audience access:** can the player hold an envoy commission (the scope's pouch rule mentions "Player carrying an Envoy/Attaché commission", L25)? What rank gates an audience with the Raja, the Sultan or Tzintzun?
6. **Truce zones:** do they hard-block combat, or only add law/bounty consequences?
7. **The Godot treaty vocabulary:** retire `tribute/escort_pact/pasture_rights/prismarchy_seat`, or keep them alongside the 6 locked kinds?
8. **Pilgrim flood scale at LOD0:** what cap on embodied pilgrims per scene (perf), given the Cham test's `festival_pilgrims ≥ 180` abstract count?
9. **Zero-legation polities** (Lizardmen, Sasquatch, Screamers): their diplomacy is entirely ritual (silent moot, beach swap). Should that be modelled as "rite-diplomacy" events instead of treaties?
10. **Ys Amphitriton quadrennial truce:** where is it held and how long is the cycle relative to the 365-d year?
