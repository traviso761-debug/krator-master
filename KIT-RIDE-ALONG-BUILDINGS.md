# Krator Building Kits — Approved Ride-Along Building Plans for the All-Builds Rebuild (`[APPROVED]`)

> **Status (`2026-11-28`):** **`[APPROVED FOR ALL-BUILDS REBUILD]`** — Build all 3 waves (`~118` targeted buildings) as ride-alongs during the imminent all-builds rebuild (`TODO.md` §"Ride along with the next all-builds rebuild" & `KIT-REBUILD-SURVEY.md` §0).
> **Audit Scope:** All **78** building kits (`3,124` pieces) in `kits/kits-manifest.json`, all `*_TRADES` tables via `tools/check_trades.py`, `LORE.md`, `core/region/CONTINENTAL-SCOPE.md` (`Rulings #1–114` & §2 Universal Workshop Model), `settlements/ALL-BUILDS-REBUILD-PLAN.md`, `KIT-REBUILD-SURVEY.md`, and `TODO.md`.

---

## 1. Executive Summary

Cross-referencing every cultural building kit against the **44 Voth census trades**, the **27 Continental Scope specialized industrial `works`** (`CONTINENTAL-SCOPE.md` §2.1B), and the **Rulings #68–114 institutional/systemic venues** (`ALL-BUILDS-REBUILD-PLAN.md`) yields:

- **Green / Near-Complete Cultural Kits (0 census gaps):** `beast-riders`, `eternian`, `hayrant`, `highlands-rustic`, `hueru-kuran`, `hush-kin`, `islanders`, `iziz-vernacular`, `jimjam`, `kulanewa`, `marr`, `molu-che`, `painted-men`, `ria`, `shore-kin`, `shumari`, `spider-lake`, `tabisti`, `timpar-kuran` (plus autarchic `lizardmen` and yardstick `voth`). Most need **0–3 surgical Continental Scope additions** (e.g., `lacquer_works`, `superconductor_delve`, `rare_earth_separator`, `crucible_works`, `black_tally_cellar`).
- **14 Kits with Major Economic or Cultural Gaps:** `dalab`, `yuni`, `locus` *(currently failing `check_trades.py`)*, `eastern-abyssal`, `xanadu`, `hykkousoi`, `zeijani`, `highlands-republican`, `pylon`, `talia`, `kimr`, `yeti`, `screamers`, `reedlake` — plus the 3 nomad tent kits (`scyvoi`, `ash-nomads`, `desert-nomads`), `dasri`/`shade`, `noahs-regret`, and `port`.
- **Total Approved Ride-Along Additions:** **~118 targeted buildings** across **3 execution waves**, built inside the topological all-builds rebuild (`KIT-REBUILD-SURVEY.md` §0 -> `tools/kit_pack.py --manifest` -> `tools/kit_pack.py --export-glb`).

> [!IMPORTANT]
> **Live `check_trades.py` Failure to Fix in Wave 1:** `settlements/locus` currently **fails** `tools/check_trades.py --all` because `67-lo-trades.js` references 6 `tb_*` keys from `kits/tabisti` (`tb_butcher_icehouse`, `tb_weaver_dyehouse`, `tb_tannery_airy`, `tb_incense_distillery`, `tb_bronze_foundry`, `tb_ganch_mason_yard`) that are not in `EXTRA_SRC['settlements/locus']`. Fix this alongside Wave 1 to restore a 100% green `check_trades.py --all`.

---

## 2. Full Cultural Kit Health Matrix

| Kit | Lineage | Bldgs | Census Gaps / Partials | Continental Scope Gaps | Priority |
|---|---|---:|---|---|---|
| `dalab` | `vernacular` | 47 | 9 gaps, 3 partial | **Missing `dalab-biogel-vat` (Ruling #3!), `crucible-works` (#2), `cryo-sanctum` (#36), gaol/customs** | **Wave 1 (Critical)** |
| `xanadu` | `xanadu` | 163 | 12 gaps, 4 partial | **Missing `lacquer-works` (`TODO.md`), `paper-mill`, `moonglass-furnace`/`crucible-kiln`, madrasa, hospital, bakery, butcher, tannery, brewhouse** | **Wave 1 (Critical)** |
| `yuni` | `yuni` | 45 | 15 gaps, 2 partial | **Missing prayer hall, power substation, customs/hawāla gate, barracks, warehouse, funerary court, bakery, butcher, tannery, date-press, dairy, orchard, mine, quarry, mill** | **Wave 1 (Critical)** |
| `locus` | `yuni` | 16 | 4 gaps, 5 partial *(FAIL)* | **Missing `rare-earth-separator` (#30), `crucible-retort-works` (#2), `Verge` oil-barrel cableway (#45), walled enclave gate** | **Wave 1 (Critical)** |
| `highlands-republican` | `vernacular` | 111 | `trd=0` (4 basic trades missing) | **Missing `clockwork-and-optics-bench` (*Urverkstad*), `nauen` lake boatyard & quay (#57), optical glassworks, bakery, butcher, tannery, fulling mill, magistrate gaol** | **Wave 1 (Critical)** |
| `eternian` | `core_engine` | 92 | 0 gaps (41/44) | **Missing `lacquer-works` (`TODO.md`), `rare-earth-separator` (38.2% world share!), Censorate RF/rad quarantine gate & *fondaco* (#76/#111)** | **Wave 1 (Critical)** |
| `ria` | `core_engine` | 76 | 0 gaps (40/44) | **Missing `superconductor-delve` (`Lodestone` 85 mT, #102 — 0 hits in entire repo!), `pioneer-dynamo-lodge` (`PN-*`), `black-tally-cellar` (`BT-*`, #108)** | **Wave 1 (Critical)** |
| `iziz-vernacular` | `vernacular` | 65 | 0 gaps (42/44) | **Missing `brick-tile-kiln` (#2), `crucible-works` (#2), Forgemasters shallow oil rig (#44), Magistrate Gaol (#110), Merchant Clearinghouse (#68), funerary columbarium** | **Wave 1 (Critical)** |
| `voth` | `catalog` | 147 | 0 gaps (yardstick) | **Missing `crucible-kiln` (#2), Tzintzun Artificer Vault (#89), Magistrate Gaol/Stockade (#78/#110), `paper-mill`** | **Wave 1 (Critical)** |
| `hykkousoi` | `vernacular` | 63 | 10 gaps, 2 partial | Missing bakery, butcher, wine-press, sharkskin tannery, customs house, Asclepeion healers, watch house, river quay, dairy, sty/coop, orchard, *Sideros* quarry-smelter (#13) | **Wave 2 (High)** |
| `zeijani` | `core_engine` | 83 | 7 gaps, 6 partial | Missing butcher, bakehouse, tannery, tablet-school, customs house, healers, mine, quarry, mill, orchard, **staghorn beetle pen**, dairy, sty/coop | **Wave 2 (High)** |
| `pylon` | `vernacular` | 29 | `trd=0` | Missing **Blueprint Folio Vault (#100/#113 `#2` heist target)**, clockwork-optics bench, nonferrous foundry, Monolith slag-pit penal camp/gaol (#110) | **Wave 2 (High)** |
| `talia` | `vernacular` | 43 | `trd=0` | Missing `HM-10` Keepwell Chapterhouse (#89), nitre/gunpowder mill, hydro-sawmill, **`1.55 atm` foothill break-of-bulk serai (#29/#106)**, Pioneer lodge, magistrate gaol | **Wave 2 (High)** |
| `dilihan` | `vernacular` | 28 | 10 gaps *(most paired)* | Missing Cut Salt Lake potash/halite pan & penal camp (#55/#110), skarn bronze foundry, `HM-13` library chapterhouse, Cut optical relay tower (#81) | **Wave 2 (High)** |
| `eastern-abyssal` | `yuni` | 38 | 11 gaps (`mungo`) | Missing bakery, butcher, brewhouse, tannery, reed-boat yard, healers, funerary court, dairy, orchard, mill, Mungo tar-boiling works | **Wave 2 (High)** |
| `kimr` | `core_engine` | 1 | `trd=0` *(1 piece only!)* | **Severe cultural gap:** only `km-house` exists; missing Hall of Heroes, glyptodont-shell kiva, mammoth-bone corral/smokehouse, craft yard, watch gate, granary terrace | **Wave 2 (High)** |
| `tungang` | `core_engine` | 73 | `trd=0` *(very rich)* | Missing subterranean `nitre-works` (`492,1255`, #42/#72), `rare-earth-leach` (`TU1/TU2`), Bookman union-archive hall | **Wave 2 (High)** |
| `yeti` | `core_engine` | 43 | 4 gaps | Missing covered-street trading dome, ice-fishing shelter, winter market stall, roofed mine, **White Pass prohibition customs watch (#71, `Whitelake`)** | **Wave 2 (High)** |
| `lizardmen` | `core_engine` | 83 | 0 gaps (27/44, 17 NA) | Missing `lz-calamine-foundry` (golden calamine zinc-brass `caste-metal`, Ruling #65) | **Wave 2 (High)** |
| `beast-riders` | `catalog` | 78 | 0 gaps (43/44) | Kit is complete (`girder`/`mavs-refuge` gaps are legacy fork adoption); add **Flyer elevator-tree (#26)**, **Land-Crab mangrove jetty (#31)**, `1.60 atm` foothill transfer pen (#29) | **Wave 2 (High)** |
| `dasri` / `shade` | `core_engine` | 28+10 | 17 gaps (`shade`) | Missing butcher, smithy, tannery, **agave mezcal still**, customs toll-gate, barracks, school, funerary court, date orchard, dairy, **Solta/Ṣalṭ al-Bān salt-pan works** (#60) | **Wave 3 (Frontier)** |
| `scyvoi`, `ash-nomads`, `desert-nomads` | `core_engine` | 33/27/35 | 6 gaps, 1–2 partial each | Shared 6–7 nomad tent types: butcher, weaver/dyer, brewing, guest+tether, healer, dairy/cheese, war-band arms tent (+ Scyvoi Baelu quarry & mess tent) | **Wave 3 (Frontier)** |
| `screamers` | `vernacular` | 26 | 14 gaps | **High lore value:** Hypertree rite altar (`LORE` §6.7), skull shrine, *Talk Good* elders' lodge, warriors' lodge, bone ground, **coastal raider-barge slip (#11)** + 8 survival sheds | **Wave 3 (Frontier)** |
| `reedlake` | `vernacular` | 29 | 10 gaps, 3 partial | Floating-island reed craft gaps: bake hut, fish/fowl smokehouse, chicha hut, tannery isle, reed-boat yard, floating market raft, lore school, healer, dairy, ferry stage | **Wave 3 (Frontier)** |
| `noahs-regret` & `port` | `core_engine` / `vernacular` | 9 / 24 | 9+6 gaps | `noahs-regret`: `ranjrum` still (#20), slipway, forge, smokehouse, bakery, watch, beacon room, fish dock, ferry; `port`: hostel, quay watch, chandlery, seamen's mess, substation, ferry, quarantine lock | **Wave 3 (Frontier)** |
| `coyote`, `dzagh-vardzi`, `hayrant`, `highlands-rustic`, `hueru-kuran`, `hush-kin`, `islanders`, `jimjam`, `kulanewa`, `marr`, `molu-che`, `painted-men`, `qiblai`, `shore-kin`, `shumari`, `spider-lake`, `tabisti`, `timpar-kuran`, `yonni` | mixed | 16–132 | 0 gaps *(or `trd=0` full sets)* | **Green / Complete** — wire `*_TRADES` tables for `coyote`, `dzagh-vardzi`, `yonni`, `qiblai`; optional `jj_paddy_brick_kiln` & `jj_healer` for 50k Jimjam | **Green** |

---

## 3. Wave 1 — Critical Continental-Scope Ride-Along Building Plans

### 3.1 `dalab` (`settlements/dalab/src/` — Vernacular Lineage)
- `dalab_biogel_vat` — **Ruling #3 (CRITICAL):** `16 × 12 × 6.5 m` stepped rammed-earth fermentation hall with 6 bulbous glazed-clay tuns, copper hoods, red-ochre bands, timber catwalk, and exterior `spent-mash` troughs (`15–20%` harvest -> `inferior-biogel`).
- `dalab_crucible_works` — **Ruling #2:** `14 × 10 × 6.0 m` twin-beehive bottle kilns firing refractory `fireclay` crucibles (for `clay=0` Shelf/Ledge/Tungang/Republic) and glazed `vat-biogel` tuns.
- `dalab_cryo_sanctum` — **Ruling #3/#36:** `14 × 14 × 8.5 m` megalithic grey-stone & Ancient-panelled rotunda (`minDoorH: 3.8 m` for 4A Giants) housing `ancient-biogel` cryo-bioreactors.
- `dalab_funerary_court` — **Court of Return (`DALAB_TRADES` partial):** `14 × 12 × 5.0 m` walled red-ochre ossuary & biocompost garden with Tiwanaku stelae.
- **Core trade closures (`DALAB_TRADES`):** `dalab_bakery`, `dalab_butcher`, `dalab_brewhouse` (agave `tequila` still + beer), `dalab_tannery`, `dalab_boatyard`, `dalab_fish_dock`, `dalab_dairy`, `dalab_sty_coop` (closes `vat-biogel` spent-mash loop), `dalab_guild_hall`, `dalab_mine`, `dalab_quarry`, `dalab_gaol` (`minDoorH: 3.6 m`, Ruling #110).

### 3.2 `kits/xanadu` (`XAK` — Xanadu Lineage)
*(First fold parked `extra/88c-xa-caravanserai.js`, `88d-xa-lakecraft.js`, `88e-xa-stall.js`, and `87k-xa-lake-trades.js` into `kits/xanadu/src/` per `KIT-REBUILD-SURVEY.md` §2.9.)*
- `xa_lacquer_works` — **`TODO.md:188`:** `12 × 10 × 6.5 m` shaded courtyard lacquer workshop with enclosed humid curing chamber and cinnabar/gilt racks.
- `xa_moonglass_furnace` — **Ruling #2 (`Lāiṭwāl` `clay=253`):** `14 × 11 × 7.5 m` battered-stone reverberatory furnace for opal-potch `moonglass`, optical lenses, and refractory `fireclay` crucibles (exported to `clay=0` Erehwon & Strongwall).
- `xa_paper_mill` — **§2.1B:** `14 × 10 × 6.0 m` streamside overshot-wheel mulberry/linen paper mill with louvered drying loft.
- **Core trade closures (`XA_TRADES`):** `xa_madrasa` (four-iwan school), `xa_hospital` (bimaristan clinic with cooling rill), `xa_bakery`, `xa_butcher`, `xa_brewhouse`, `xa_tannery`, `xa_funerary_court` (octagonal turbe), `xa_coop`.

### 3.3 `kits/yuni`, `kits/locus` & `kits/eastern-abyssal` (`Yuni` Frame Lineage)
- **`locus` (5 pieces):** `ind_rare_earth_separator` (acid-leaching stoneware carboy shed, Ruling #30), `ind_crucible_retort_works` (acid-proof stoneware & `fireclay` retorts, Ruling #2), `ind_cableway_head` (`Verge` `856 m` `naphtha`-winched oil-barrel cableway tower, Ruling #45), `locus_enclave_gate` (walled compound gatehouse for licensed enclaves), `ind_mine_head`.
- **`yuni` (16 pieces, `YU_TRADES`):** `civic_prayer_hall` (hypostyle Sahel-organic prayer hall), `civic_wayside_shrine`, `civic_funerary_court`, `civic_power_substation` (Vault geothermal transformer hall), `civic_customs_gate` (Caravan Gate + *Aʿyān* `hawāla` clearinghouse, Ruling #47/#68), `civic_barracks`, `trade_bakery`, `trade_butcher`, `trade_tannery`, `trade_date_press` (**non-alcoholic** date syrup/vinegar per dry-law Ruling #71), `trade_warehouse`, `trade_mill`, `trade_dairy`, `trade_orchard`, `trade_mine_head`, `trade_quarry`.
- **`eastern-abyssal` (10 pieces, `MUNGO_TRADES`):** `abyss_bakery`, `abyss_butcher`, `abyss_brewhouse`, `abyss_tannery`, `abyss_boatyard`, `abyss_healers`, `abyss_funerary_court`, `abyss_mill`, `abyss_dairy`, `abyss_tar_works`. *(Fix `settlements/locus` `check_trades.py` failure by adding `kits/tabisti/src` to `EXTRA_SRC['settlements/locus']` or remapping `67-lo-trades.js` to these keys.)*

### 3.4 `kits/highlands` (`highlands-republican` — Vernacular Lineage)
- `hl_rep_clockwork_optics` — **§2.1B (*Urverkstad* / `Roketstad`):** `12 × 9 × 7.5 m` Slavic-carved stone/timber atelier with transit-dome skylight & lens-grinding waterwheel.
- `hl_rep_glassworks` — **§2.1B:** Optical & window glass furnace.
- `hl_rep_nauen_boatyard` & `hl_rep_lake_quay` — **Ruling #57 (`96` *Nauen* lake vessels on `L1–L7`):** Currently `0` boat/port pieces in `highlands-republican`!
- `hl_rep_bakery`, `hl_rep_butcher`, `hl_rep_tannery`, `hl_rep_fulling_mill` (water-powered wool fulling), `hl_rep_magistrate_gaol` (Cantonal Court & `Cascade <-> Drum` penal bore stockade, Ruling #57/#110).

### 3.5 Surgical Continental-Scope Additions to `eternian`, `ria`, `iziz-vernacular` & `voth`
- **`eternian` (3):** `et_lacquer_works` (`TODO.md:188`), `et_rare_earth_works` (`38.2%` world share, §2.1B), `et_quarantine_fondaco` (`Farport`/`Palewharf`/`Bastion` closed-interior border *fondaco* + Censorate RF/rad arch, Rulings #76/#109/#111).
- **`ria` (3):** `ra_superconductor_delve` (`Lodestone` `85 mT` zero-iron bronze/jade toroidal delve, Ruling #102 — currently `0` hits in manifest!), `ra_pioneer_dynamo_lodge` (`PN-01..15` clean hydro-dynamo & telegraph lodge), `ra_black_tally_cellar` (`BT-01..12` smuggling undercroft & forged-tally press, Ruling #108).
- **`iziz-vernacular` (6):** `vern_brick_tile_kiln` & `vern_crucible_works` (Ruling #2), `vern_cable_oil_rig` (Forgemasters shallow cable-tool oil rig, Ruling #44), `vern_magistrate_gaol` (Ruling #110), `vern_clearinghouse` (Merchant Houses & *Colonia* bureau, Rulings #68/#96), `vern_funerary_columbarium`.
- **`voth` (4):** `voth_crucible_kiln` (Ruling #2), `voth_paper_mill` (§2.1B), `voth_artificer_vault` (Tzintzun Reverse-Engineering Lab, Ruling #89), `voth_magistrate_gaol` (Tribunal & Captive Stockade, Ruling #78/#110).

---

## 4. Wave 2 — High-Priority Regional & Cultural Completeness Plans

1. **`hykkousoi` (`YS_TRADES` + Ruling #13, 13 pieces):** `hyk_bakery`, `hyk_butcher`, `hyk_brewhouse`, `hyk_tannery` (sharkskin/ray-leather), `hyk_customs_house`, `hyk_healers` (Asclepeion), `hyk_watch_house`, `hyk_river_quay`, `hyk_orchard`, `hyk_dairy`, `hyk_sty_coop`, `hyk_cenotaph_court`, `hyk_quarry_smelter` (*Sideros* & *Skopelos Isle*).
2. **`zeijani` (`ZT_TRADES`, 11 pieces):** `zj_bakery`, `zj_butcher`, `zj_tannery`, `zj_school` (clay-tablet scribe school), `zj_customs_house`, `zj_healers`, `zj_mine`, `zj_mill`, `zj_beetle_pen` (rideable staghorn beetle pen), `zj_dairy_coop`, `zj_orchard`.
3. **`pylon` (4), `talia` (5), `dilihan` (4):**
   - `pylon`: `pyl_folio_vault` (`#2` blueprint heist target, Ruling #100/#113), `pyl_clockwork_bench`, `pyl_nonferrous_foundry`, `pyl_magistrate_gaol` (Monolith Slag-Pit Penal Camp).
   - `talia`: `tal_keepwell_chapterhouse` (`HM-10` + radio switchboard), `tal_transfer_serai` (`1.55 atm` foothill `Longcrawler`-to-mule transfer + `lung-salt` depot), `tal_powder_mill`, `tal_hydro_sawmill`, `tal_magistrate_gaol`.
   - `dilihan`: `dil_salt_pan_works` (`-1,608 m` Cut Salt Lake potash/halite + penal camp), `dil_skarn_foundry`, `dil_library_chapterhouse` (`HM-13`), `dil_optical_relay`.
4. **`kits/kimr` (`1 -> 7` pieces + `materials.json`):** `km-hero-hall` (*Hall of Heroes*), `km-kiva` (glyptodont-shell round shrine), `km-corral-smoke` (mammoth-bone pen + smokehouse), `km-craft-yard`, `km-granary-terrace`, `km-watch-gate`.
5. **`kits/tungang` (3):** `tg-nitre-works` (`492,1255` subterranean Saltpeter Works), `tg-rare-earth-leach` (`TU1/TU2`), `tg-bookman-hall` (Union Bookman English archive).
6. **`kits/yeti` (5):** `yt_trading_dome`, `yt_ice_fishing_shelter`, `yt_winter_market_stall`, `yt_roofed_mine`, `yt_prohibition_gate` (White Pass / `Whitelake` toll & alcohol-prohibition inspection post, Ruling #71).
7. **`kits/beast-riders` (3) & `kits/lizardmen` (1):** `br_flyer_elevator_tree` (Ruling #26), `br_landcrab_jetty` (Ruling #31), `br_foothill_transfer_pen` (`1.60 atm`, Ruling #29); `lz-calamine-foundry` (golden calamine zinc-brass `caste-metal`, Ruling #65). *(Port `girder`/`mavs-refuge` onto `kits/beast-riders` during `KCITY` rebuild.)*

---

## 5. Wave 3 — Frontier, Nomad, Swamp & Pirate Kit Plans

1. **Nomad Tent Trio (`kits/scyvoi`, `kits/ash-nomads`, `kits/desert-nomads`):** *(Split `ash-nomads` & `desert-nomads` into `.tex.*.js` sidecars first — 95–98% of inline cap!)* Shared tent helper adding `*-butcher-tent`, `*-weaver-tent`, `*-brew-tent`, `*-guest-tent`, `*-healer-tent`, `*-dairy-tent`, plus `an-warband-tent`, `dn-warband-tent`, `sy-quarry`, `sy-mess-tent`.
2. **`kits/dasri` & `settlements/shade` (11):** `ds_jabal_butcher`, `ds_jabal_smithy`, `ds_jabal_tannery`, `ds_jabal_mezcal_still` (blue-agave `mezcal`), `ds_jabal_customs_gate`, `ds_jabal_barracks`, `ds_jabal_school`, `ds_jabal_funerary_court`, `ds_jabal_date_orchard`, `ds_jabal_dairy`, `ds_salt_pan_works` (Solta / Ṣalṭ al-Bān).
3. **`settlements/screamers` (14):** `scr_hypertree_rite_altar` (`LORE` §6.7), `scr_skull_shrine`, `scr_talk_good_lodge`, `scr_warriors_lodge`, `scr_bone_ground`, `scr_raider_barge_slip` (Ruling #11 coastal barge village), plus `scr_cookhouse_oven`, `scr_slaughter_smoke`, `scr_dye_rag_shed`, `scr_brew_shed`, `scr_tannery`, `scr_healer_hut`, `scr_fish_platform`, `scr_barter_mill`.
4. **`settlements/reedlake` (12):** `rl_bake_hut`, `rl_smoke_butcher`, `rl_brew_hut`, `rl_tannery_isle`, `rl_boatyard_isle`, `rl_shop_isle`, `rl_market_raft`, `rl_lore_school`, `rl_healer_hut`, `rl_dairy_shed`, `rl_ferry_stage`, `rl_dye_yard`, `rl_mill`.
5. **`settlements/noahs-regret` (12) & `kits/port` (7):** `noahs-regret`: `nr_rum_still` (`ranjrum`, Ruling #20), `nr_slipway_yard`, `nr_forge`, `nr_bakery_galley`, `nr_smokehouse`, `nr_tannery`, `nr_watch_house`, `nr_beacon_room`, `nr_fish_dock`, `nr_granary_mill`, `nr_ferry_stage`, `nr_reading_room`; `port`: `pk_hostel`, `pk_quay_watch`, `pk_chandlery`, `pk_seamens_mess`, `pk_substation`, `pk_ferry_landing`, `pk_quarantine_lock` (Ruling #76).

---

## 6. Execution Checklist During the All-Builds Rebuild

1. **Pre-Flight:** Split `kits/ash-nomads` & `kits/desert-nomads` textures to `.tex.*.js` sidecars; merge `kits/xanadu/extra/` into `kits/xanadu/src/`; add the lacquer tree crop to `kits/crops`.
2. **Build Waves 1 -> 2 -> 3** into each kit's `src/` fragments, updating its `*_TRADES` table (fixing `settlements/locus` and adding `*_TRADES` for `coyote`, `dzagh-vardzi`, `yonni`, `pylon`, `talia`, `tungang`, `kimr`, `qiblai`).
3. **Topological Rebuild & Sync:** `kits/crops` -> `kits/catalog` -> `kits/interiors` -> `kits/*` (`core/engine` + `fingerprint.py`, `vernacular`, `xanadu`, `yuni`, `catalog`) -> `settlements/*` -> `openworld/*`.
4. **Verify & Export to Godot:**
   - `python3 tools/check_trades.py --all` (`0` failures)
   - `python3 tools/kit_pack.py --manifest` (sync to `godot/data/kits/kits-manifest.json`)
   - `python3 tools/kit_pack.py --export-glb <changed-kits> --out godot/data/kits`.
