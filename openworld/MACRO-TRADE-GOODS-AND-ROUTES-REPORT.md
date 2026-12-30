# Seven-Region Equalized Macro Economy — Trade Goods & Routes Report

**Date:** 2026-12-30  
**Branch:** `gemini/econ-tune-highways`  
**Simulation Span:** 120 simulated days (`H.simValley` / `SIM.trade` / `SIM.ledger` balanced within `tol: 1`, `0` problems)  
**Source Export:** `godot/data/sim/macro_east_trade_and_highways.json` (`trade_flows`, `comparative_advantage`, `modern_highways`, `ancient_transit`)

---

## 1. Equalized Seven-Region Census & Macro Trade Overview

With all **21 proposal-canon `prov.*` rural countryside, qanat/delta farmstead, terrace *ayllu*, and confederate *qabā'il* districts (`+156,508` souls)** added across the six eastern and highland regions, every region in the 7-region tune now sits on the exact same **urban + rural/pastoral countryside** footing as `greater_xanadu`:

| Region | Inhabited Nodes | Equalized Pop. | 120-Day Primary Exports (`kg`) | 120-Day Mfg Exports (`kg`) | Rural / Countryside Anchors Added (`prov.*`) |
| :--- | ---: | ---: | ---: | ---: | :--- |
| **`greater_xanadu`** | 420 | **684,213** | 6,600,496 | 307,215 | `prov.p1..p8` (`218.6k`), `wr.basin` (`48.4k`), town rings, Jabal delta, Coil warrens |
| **`east_abyss`** | 25 | **82,500** | 430,503 | 123,332 | `prov.ea.yuni_sista_qanats` (`5,820`), `prov.ea.tabisti_deltas` (`7,900`), `prov.ea.reed_marshes` (`3,600`) |
| **`e_highlands`** | 18 | **68,000** | 299,340 | 49,957 | `prov.eh.t1_guari_benches` (`13,200`), `t2_hatun_puna` (`4,800`), `t3_cloud_terraces` (`13,800`), `t4_chaki_escarp` (`2,888`), `talei_steadings` (`9,000`) |
| **`sedesert`** | 17 | **56,510** | 201,394 | 52,475 | `prov.sed.n1_steppe` (`16,000`), `n2_caliche` (`19,200`), `viiib_oases` (`7,380`), `bowl_bedouin` (`4,200`) |
| **`e_badlands`** | 10 | **42,020** | 176,977 | 84,942 | `prov.eb.n3_qasr_sakhr` (`18,250`), `n4_dhahab` (`14,800`), `verge_bench` (`2,000`) |
| **`tiers`** | 15 | **21,500** | 97,488 | 29,937 | `prov.tr.tier_risers` (`2,420`), `sunrise_outlands` (`2,200`), `sunset_gemhills` (`2,200`) |
| **`se_basins`** | 18 | **13,770** | 87,685 | 13,394 | `prov.seb.ostrukh_basin` (`3,150`), `loom_country` (`2,250`), `slabfields` (`1,650`) |
| **Total (7 Regions)** | **523** *(526 w/ gates)* | **968,513** | **7,893,883** | **661,252** | **`284,300` across the 6 eastern/highland regions (`~1.4×` Sultanate proper)** |

### Macro Comparative-Advantage Balance (120 Simulated Days)

- **404 Rural Hamlets, Villages, `prov.*` Countrysides & Nomad Confederations:**
  - Export **`4,601.1 t`** of primary staples & raw inputs vs. `542.9 t` imported -> **`+4,058.2 t` net primary export**.
  - Import **`277.8 t`** of finished manufactures vs. `69.5 t` exported -> **`+208.3 t` net manufactures import**.
- **70 Cities, Craft Towns, Hoist Entrepôts & Refinery/Salvage Hubs:**
  - Export **`584.6 t`** of finished manufactures vs. `340.7 t` imported -> **`+243.9 t` net manufactures export**.
  - Import **`7,076.2 t`** of primary staples & raw inputs vs. `3,272.0 t` re-exported -> **`+3,804.2 t` net primary import**.
- **Network Throughput:** **`524` active commercial routes** (out of `591` defined, excluding seasonal/emergency-only chords) move **`89` distinct traded commodities** over **`548` terrain-routed modern highway legs**, alongside **`93` non-commercial Lizardman Coil Allotment loads**.

---

## 2. Trade Goods Ledger by Commodity Family (120-Day Live Volumes)

### 2.1 Bulk Food Staples, Orchard Produce & Cold-Chain Provisions

| Commodity | Unit | 120d Exported | Active Routes | Top Exporting Producers | Top Importing Consumers / Entrepôts |
| :--- | :---: | ---: | ---: | :--- | :--- |
| **`fish`** | `kg` | **1,601,734** | 81 | `Mingal-Mējar` (`117.9 t`), `Sēkrid-Rībhar` (`112.8 t`), `Tabisti Deltas` (`38.2 t`), `Braita Reed` (`23.1 t`) | `Erehwon` (`597.2 t`), `Phēr` (`284.8 t`), `Kirstabal` (`183.0 t`), `Liikofi` (`38.2 t`), `Lower Verge` (`35.0 t`) |
| **`fruit`** | `kg` | **1,476,623** | 50 | `Lēk-Shor` (`251.5 t`), `Qātarāq` (`223.4 t`), `Bhēl` (`164.9 t`) | `Erehwon` (`484.1 t`), `Qiblai` (`220.6 t`), `Theodiga` (`160.7 t`) |
| **`grain`** | `kg` | **730,429** | 36 | `Sēkrid-Rībhar` (`177.5 t`), `Nulab` (`161.2 t`), `Verge Bench` (`79.4 t`), `Ostrukh` + `Scarp` (`47.3 t`) | `Erehwon` (`177.0 t`), `Ledge` (`152.4 t`), `Upper Verge` (`105.7 t`), `Darling` (`45.7 t`), `Hullfall` (`28.5 t`) |
| **`ice`** | `kg` | **720,562** | 6 | `South-Rim Ice-Cutters` (`312.5 t`), `Coldwater` (`127.2 t`), `Pondhead` (`124.5 t`) | `Blakhed` (`407.2 t`), `Nulab` (`124.6 t`), `The Hearth Hold` (`63.6 t`) |
| **`dairy`** | `kg` | **568,386** | 76 | `Qātarāq` (`65.7 t`), `Katal` (`16.8 t`), `Verge Bench` (`14.2 t`) | `Qiblai` (`409.4 t`), `Blakhed` (`40.9 t`), `Upper Verge` (`16.8 t`), `Hullfall` (`5.0 t`) |
| **`meat`** | `kg` | **333,576** | 33 | `Great Lake Basin` (`56.2 t`), `Tabisti Deltas` (`45.3 t`), `Waita Riba` (`40.5 t`), `Verge Bench` (`30.5 t`) | `Nulab` (`56.0 t`), `Yuni` (`44.4 t`), `Upper Verge` (`41.4 t`), `Liikofi` (`38.2 t`), `Sfenops` (`29.7 t`) |
| **`honey`** | `kg` | **51,455** | 25 | `Qātarāq` (`8.4 t`), `T3 Cloud-Terraces` (`7.4 t` *tower-honey*), `Hani-Dyū` (`6.7 t`) | `Phēr` (`10.0 t`), `Qiblai` (`8.3 t`), `Guari` (`6.3 t`) |
| **`cheese`** | `kg` | **41,931** | 7 | `T1 Guari Benches` (`16.0 t`), `Hill Talei Steadings` (`9.6 t`), `T2 Hatun Puna` (`9.3 t`) | `Guari` (`15.9 t`), `Eidolon` (`9.6 t`), `Umapampa` (`9.1 t`) |
| **`eggs`** | `kg` | **29,098** | 6 | `North-Rim Cliff Fowlers` (`25.4 t`), `Blakhed` (`3.0 t`) | `Blakhed` (`18.7 t`), `The Hearth Hold` (`4.9 t`), `Nulab` (`1.5 t`) |
| **`tea`** | `kg` | **28,946** | 90 | `T3 Cloud-Terraces` (`11.9 t`), `Guari` (`2.8 t`), `Qiblai` (`2.7 t`) | `Guari` (`10.3 t`), `Longsong` (`1.9 t`), `Umapampa` (`1.9 t`), `Darling` (`426 kg`) |
| **`cacao`** | `kg` | **16,205** | 4 | `Qiblai` (`6.5 t`), `Kirstabal` (`6.5 t`), `Strongbow` (`3.1 t`) | `Kirstabal` (`6.5 t`), `Strongbow` (`5.8 t`) |
| **`dates` & `figs`** | `kg` | **14,306** | 13 | `Riceford W4` (`4.8 t`), `Windrock W5` (`2.8 t`), `Furrow` (`1.4 t`), `VIIIb-S Bowl Bedouin` (`1.1 t`) | `Hullfall W9` (`5.2 t`), `Eidolon` (`2.8 t`), `Downback` (`1.7 t`), `Coyote Canyon` (`1.4 t`) |
| **`nut`** | `kg` | **12,092** | 2 | `Yūt-Shōr` (`11.6 t` shelf-oak/pistachio), `Starfall W1` (`480 kg` pinyon) | `Coyote Canyon` (`11.4 t`), `Bir-Sakhr Reed` (`480 kg`) |
| **`potato` / `sweet_potato` / `fungus`** | `kg` | **5,110** | 3 | `Ice-Cutters` (`1.8 t`), `Cthonos` (`2.1 t`), `Guari` (`1.0 t`) | `Blakhed` (`1.8 t`), `Airuna` (`1.0 t`) |
| **`saffron` & `coffee`** | `kg` | **3,433** | 5 | `Bhēl` (`1.9 t` saffron), `Jabal` (`200 kg` Bowl coffee) | `Theodiga` (`1.9 t`), `Upsprings` (`200 kg`) |

### 2.2 Pastoral Fibres, Hides, Timber, Fuel & Biogenic Specialties

| Commodity | Unit | 120d Exported | Active Routes | Top Exporting Producers | Top Importing Consumers / Entrepôts |
| :--- | :---: | ---: | ---: | :--- | :--- |
| **`timber`** | `kg` | **681,059** | 14 | `Qātarāq` (`394.2 t`), `Timbar` (`167.7 t`), `Great Lake Basin` (`68.7 t`), `Wagonhold W6` (`10.4 t`) | `Qiblai` (`389.3 t`), `Kirstabal` (`166.3 t`), `Nulab` (`68.5 t`), `Upper Verge` (`12.6 t`) |
| **`charcoal`** | `kg` | **439,984** | 22 | `Qātarāq` (`167.6 t`), `T3 Cloud-Terraces` (`70.5 t`), `Wagonhold W6` (`32.8 t`), `Kallpamarca` (`20.5 t`), `Starfall W1` (`17.8 t`) | `Qiblai` (`165.5 t`), `Guari` (`64.4 t`), `Theodiga` (`56.4 t`), `Hullfall W9` (`41.8 t`), `Umapampa` (`20.5 t`), `Airuna` (`10.8 t`) |
| **`mats` & `rope`** | `kg` | **100,221** | 26 | `Sinyuas-Rilz` (`19.1 t`), `Rīd` (`9.2 t`), `Blakhed` (`8.0 t` rope), `Braita Reed` (`3.6 t`), `Reed` (`1.5 t`) | `Erehwon` (`16.7 t`), `Kirstabal` (`8.4 t`), `Nulab` (`7.0 t` rope), `Lower Verge` (`3.6 t`), `Sfenops` (`1.5 t`) |
| **`wool`** | `kg` | **70,391** | 20 | `Hill Talei Steadings` (`13.8 t`), `T1 Guari Benches` (`12.0 t` *cushion-wool*), `Ahl Sharq Jabal` (`8.2 t`), `T2 Hatun Puna` (`5.2 t`), `N1 Steppe` (`3.9 t`) | `Upper Verge` (`15.0 t`), `Guari` (`12.0 t`), `Eidolon` (`8.8 t`), `Umapampa` (`5.2 t`), `Airuna` (`5.0 t`), `Yuni` (`4.6 t`), `Coyote Canyon` (`4.3 t`) |
| **`wax` & `machine_wax`** | `kg` | **29,277** | 9 | `Loj Twenny` (`7.2 t`), `The Kradz` (`5.8 t`), **`Pit-Head 04` (`3.8 t` Siphon `machine_wax`)**, `T2 Hatun Puna` (`2.4 t` *wormwick*/*thorn-gum*) | `The Kradz` (`7.2 t`), `Blakhed` (`6.6 t`), `Nulab` (`5.3 t`), `Darling` -> `Yuni` (`2.4 t` / `1.4 t` `machine_wax`), `Umapampa` (`2.4 t`) |
| **`hides`** | `kg` | **16,000** | 8 | `Ahl Sharq Jabal` (`5.0 t`), `Waita Riba` (`3.6 t`), `Saltcross W3` (`3.2 t`), `N2 Caliche` (`720 kg`) | `Upper Verge` (`8.8 t`), `Yuni` (`3.6 t`), `Blakhed` (`2.9 t`), `Chakipunku` (`720 kg`) |
| **`peat`, `fibre`, `ivory`, `feathers`, `silk`, `lacquersap`** | `kg` | **10,360** | 15 | `Fellgang Fells` (`4.1 t` peat), `Kimr K1/Vigil/East-Watch` (`2.1 t` megafauna ivory), `Great-Tread` (`810 kg` ostrich feathers), `Qiblai`/`Longsong` (`606 kg` silk) | `Blakhed` (`4.1 t` peat), `Wildcat` (`ivory`), `Coyote Canyon` (`810 kg` feathers) |

### 2.3 Evaporites, Caliche Oxidizers, Stone & Gems

| Commodity | Unit | 120d Exported | Active Routes | Top Exporting Producers | Top Importing Consumers / Entrepôts |
| :--- | :---: | ---: | ---: | :--- | :--- |
| **`salt`** | `kg` | **337,694** | 200 | `Shelf` (`84.5 t`), `Ṣalṭ al-Bān` (`40.9 t`), `Erehwon` (`35.5 t`), `Chakipunku` (`9.6 t`), `Wūn-Mīr` (`6.6 t`), `Eidolon` (`5.3 t`) | `Erehwon` (`84.5 t`), `Blakhed` (`34.1 t`), `Guari` (`10.1 t`), `Coyote Canyon` (`6.6 t`), `Airuna` (`2.8 t`), `Darling` (`2.8 t`) |
| **`slate`** | `kg` | **53,222** | 1 | `Slatebank` (`53.2 t`) | `Blakhed` (`52.8 t`) |
| **`saltpeter` & `nitre`** | `kg` | **43,825** | 7 | `Tungang Cave Works` (`12.6 t`), **`T4 Chaki Escarp` (`9.7 t` nitre)**, **`N2 Caliche Trains` (`9.4 t`)**, **`Starfall W1` (`7.6 t`)** | **`Hullfall W9` (`15.8 t` cutting-lance oxidizer)**, `Loj Twenny` (`12.1 t`), `Guari` (`8.8 t`), `Riceford W4` (`1.4 t`) |
| **`sulfur`** | `kg` | **29,751** | 7 | `Māiti-Phāuntan` (`11.2 t`), `Thalaba` (`8.7 t`), `T2 Hatun Puna` (`7.2 t` Lesser Throne fumaroles) | `Erehwon` (`12.2 t`), `Phēr` (`8.7 t`), `Guari` (`7.2 t`) |
| **`gypsum`, `potash` & `soda`** | `kg` | **17,420** | 3 | `Ṣalṭ al-Bān` (`8.6 t` gypsum, `5.2 t` potash), `Braita Reed` (`3.7 t` soda) | Catch & Abyss glass/soap works |
| **`obsidian`, `opal`, `crystal` & `pearls`** | `kg` | **3,614** | 13 | `Kimr K4` & `Kraghoul` (`3.1 t` Firebliss obsidian), `Lightwall`/`Opal-Phōrd` (`289 kg` opal), `Singing Gjar` (`209 kg` quartz) | `Kimr K1..K8` & `Wildcat` (`obsidian`), `Gihon` Fifth Treasury (`opal`), `Ostrukh` (`crystal`) |

### 2.4 Metals, Ores, Arcology Salvage & Station Hull Plate

| Commodity | Unit | 120d Exported | Active Routes | Top Exporting Producers | Top Importing Consumers / Entrepôts |
| :--- | :---: | ---: | ---: | :--- | :--- |
| **`copper`** | `kg` | **182,005** | 14 | `Gōld-Mārch` (`66.6 t`), `Skarnpit` (`19.2 t`), `Blakhed` (`15.7 t`), `Nulab` (`13.1 t`), `Red-Step Copper` (`6.3 t`) | `Strongwall` (`66.0 t`), `Nulab` (`19.6 t`), `Ledge` (`13.1 t`), `Coyote Canyon` (`6.3 t`) |
| **`iron` & `iron_ore`** | `kg` | **133,197** | 36 | `Theodiga` (`45.6 t`), `Yuni` (`15.9 t`), `Skarnpit` (`15.4 t`), `Hill Talei Steadings` (`14.0 t` ore), `Great Caravan` (`8.0 t`) | `Erehwon` (`41.1 t`), `Airuna` (`16.8 t` ore), `Nulab` (`14.9 t`), `Qiblai` (`13.3 t`), `Darling` Hinterland (`2.8 t`) |
| **`scrap`, `alloy` & `salvage`** | `kg` | **40,985** | 20 | `Rare Devisers Theodiga` (`13.9 t`), `Theodiga` (`7.3 t`), `Slice` (`5.6 t`), **`Hullfall W9` (`4.1 t` Station alloy)**, **`Darling` (`3.6 t` scrap, `800 kg` alloy)** | `Theodiga` (`13.9 t`), `Lower Verge` (`5.6 t`), **`Yuni` (`3.6 t` scrap, `2.6 t` alloy)**, `Riceford` & `Mulberry` (`3.1 t` hull sheet) |
| **`goldore`, `gold` & `silver`** | `kg` | **7,498** | 10 | `Kōld-Lōd` (`2.7 t` goldore), `Golden Tears` (`2.3 t`), `Qoripata` (`1.9 t` silver) | `Strongwall` (`3.8 t`), `Guari` (`1.2 t` silver), `Eidolon` (`720 kg` silver) |
| **`bronze`, `tin` & `rareearths`** | `kg` | **7,745** | 17 | `Coyote Canyon` (`2.3 t` bronze), `Guari` (`1.7 t` bronze), `CK3 Sunrise Outlands` (`1.6 t` tin), `The Gate` (`240 kg` tin), `Loj Tuu` (`rareearths`) | `T1/T3 Guari Ayllus` (`1.1 t` bronze), `Coyote Canyon` (`1.6 t` tin), `Furrow` (`480 kg` bronze), `Shelf` (`rareearths`) |

### 2.5 Petroleum, Geomancer Distillates & Urban Manufactures

| Commodity | Unit | 120d Exported | Active Routes | Top Exporting Producers | Top Importing Consumers / Entrepôts |
| :--- | :---: | ---: | ---: | :--- | :--- |
| **`pottery`** | `kg` | **180,475** | 87 | `Plēzhar-Dōm` (`40.3 t`), `Erehwon` (`22.9 t`), `Upper Verge` (`11.2 t`), `Liikofi` (`3.1 t`), `Yuni` (`3.2 t`), `Coyote Canyon` (`4.2 t`) | `Erehwon` (`33.5 t`), `N1–N4` Dasri Confederations (`6.3 t`), `Tabisti Deltas` (`3.1 t`), `Waita Riba` (`3.2 t`) |
| **`petroleum` & `bitumen`** | `kg` | **145,692** | 10 | `Licensed Yuni Co. West Oilfield` (`129.9 t` crude, `14.2 t` bitumen), `Starfish` & `Bissa` Derricks -> `Locus` | `Qiblai` (`104.8 t` crude, `14.2 t` bitumen), `Erehwon` (`7.5 t`), `Strongbow` (`3.7 t`), `Locus` Refineries |
| **`cloth` & `brocade`** | `kg` | **125,276** | 136 | **`Upper Verge` (`29.4 t`)**, **`Guari` (`20.7 t` Four-Bench mantles)**, **`Coyote Canyon` (`7.6 t`)**, `Yuni` (`3.9 t`), `Liikofi` (`3.5 t`) | `Nulab` (`7.2 t`), **`N2 Caliche` (`6.5 t`)**, **`N4 Dhahab` (`5.3 t`)**, **`T1 Guari Ayllus` (`4.9 t`)**, **`N3 Qaṣr/Ṣakhr` (`4.6 t`)**, **`N1 Steppe` (`4.3 t`)** |
| **`tools`** | `kg` | **113,952** | 196 | **`Upper Verge` (`16.2 t`)**, **`Guari` (`9.9 t`)**, **`Hullfall W9` (`8.9 t` hull-wire/rivets)**, **`Darling` (`5.0 t`)**, **`Coyote Canyon` (`6.0 t`)**, `Yuni` (`4.5 t`) | **`N2 Caliche` (`4.9 t`)**, **`N4 Dhahab` (`4.0 t`)**, **`N3 Qaṣr/Ṣakhr` (`3.8 t`)**, **`T1 Guari Ayllus` (`3.0 t`)**, `Tabisti Deltas` (`2.9 t`), `N1 Steppe` (`2.6 t`) |
| **`kerosene`, `petrol` & `lubricant`** | `kg` | **96,343** | 76 | `West Oilfield` (`25.1 t` kerosene, `9.4 t` petrol, `7.1 t` lubricant), **`Upper Verge` (`17.5 t`)**, **`Yuni` / `Locus` (`12.4 t`)** | `Qiblai` (`41.6 t` distillates), `N1–N4` Dasri Confederations (`9.0 t`), `Tabisti Deltas` (`2.9 t`), `Waita Riba` (`2.9 t`), `Jabal` (`720 kg`), `Darling` (`669 kg`) |
| **`coin`** | `qud` | **5,500** | 1 | **`Gihon` Forbidden City Mint (`5,500 qud`)** | `The Citadel` (`4,750 qud` imperial Fifth remittance) |
| **`glass`, `moonglass` & `lenses`** | `kg`/`lens` | **5,521** | 13 | **`Lightwall` (`1,650 kg` glass, `1,288 kg` moonglass, `353` lenses)**, `Liikofi` (`800 kg`), `Upper Verge` (`440 kg`) | `Gihon` (`1,650 kg`), `Qiblai` Mandala & Observatory (`moonglass`, `lenses`), `Tabisti Deltas` (`480 kg`) |
| **`wine` & `spirits`** | `kg`/`l` | **2,874** | 3 | `Qiblai` (`2.1 t` wine), `Nurzkeita` (`196 L` Hill Talei spirits) | `Nulab` (`2.1 t`), Highland contraband frontier |
| **`medicine`, `explosives`, `paper`, `almanacs` & `books`** | mixed | **6,646** | 19 | `Yuni` & `Locus` (`medicine`, `explosives`), **`Umapampa` (`1,620` Pettai `almanacs`)**, `Qiblai` & `Rēnbō-Phāl` (`books`, `paper`) | `Tabisti Deltas`, `Waita Riba`, **`Darling` (`240 kg` mining explosives, `187 kg` medicine)**, `Shade`, `T2 Puna` |
| **`arms`, `wheels`, `lacquerware` & `goldwork`** | mixed | **2,556** | 17 | **`Hullfall W9` (`560` hull-steel blades/points)**, `Theodiga`, `Qiblai` (`wheels`, `goldwork`), `Gihon` (`goldwork`), `Erehwon` (`lacquerware`) | `N2 Caliche` (`480` arms), `Starfall W1` (`80` arms), Sultanate towns |

---

## 3. Inter-Regional Trade Corridors (Cross-Border Flows, 120 Days)

Across the **23 active region-to-region trade pairs**, primary staples, pastoral wool/meat/cheese, fuelwood, and specialty minerals flow toward urban hoist/refinery/pass gateways, while finished textiles, lamp-oil, tools, pottery, salt, and hull-alloy flow back out:

| Corridor (`From -> To`) | 120d Volume (`kg`) | Principal Gateway Route(s) | Top Traded Goods (`120d`) |
| :--- | ---: | :--- | :--- |
| **`sedesert -> e_badlands`** | **67,543** | `Wagonhold -> Upper Verge`, `Riceford -> Upper Verge`, `N1/N2/VIIIb -> Upper Verge`, `Saltcross -> Upper Verge` | `grain` (`27.8 t`), `timber` (`10.4 t`), `charcoal` (`8.8 t`), `wool` (`8.2 t`), `meat` (`5.5 t`), `hides` (`3.8 t`), `dairy` (`2.6 t`) |
| **`e_badlands -> sedesert`** | **35,589** | `Upper Verge -> N1 Steppe / N2 Caliche / Wagonhold / Riceford / Saltcross` | `cloth` (`14.3 t`), `kerosene` (`9.0 t`), `pottery` (`6.3 t`), `tools` (`5.5 t`), `glass` (`440 kg`) |
| **`e_highlands -> greater_xanadu`** | **28,060** | `Hill Talei Steadings -> Eidolon`, `Qoripata -> Eidolon`, `Nurzkeita -> Eidolon`, `Airuna -> Esper` | `cheese` (`10.1 t`), `wool` (`8.8 t`), `charcoal` (`7.2 t`), `iron` (`1.3 t`), `silver` (`720 kg`) |
| **`e_badlands -> east_abyss`** | **27,970** | **`Upper Verge <-> Lower Verge` (856 m Cataract Hoist)** | `meat` (`20.2 t`), `grain` (`4.2 t`), `timber` (`2.2 t`), `wool` (`1.4 t`) |
| **`greater_xanadu -> e_highlands`** | **7,862** | `Esper -> Airuna`, `Eidolon -> Qoripata`, `Eidolon -> Nurzkeita` & `Hill Talei` | `salt` (`5.3 t` — solving Tiguantin's `0.0` halite deficit!), `cloth` (`1.8 t`), `dates` (`600 kg`) |
| **`se_basins -> east_abyss`** | **5,800** | **`Darling -> Yuni` (over Stalker Mountain Wayhouses)** | `scrap` (`3.6 t` Kyrene hull), `machine_wax` (`1.4 t` Pit-Head 04), `alloy` (`800 kg`) |
| **`east_abyss -> e_badlands`** | **5,772** | `Lower Verge -> Upper Verge`, `Furrow -> Rīfar al-Qaṣr`, `Mungo -> Rifar al-Dhahab` | `iron` (`1.6 t`), `tools` (`1.6 t`), `cloth` (`1.1 t`), `fish` (`960 kg`), `kerosene` (`521 kg`) |
| **`sedesert -> e_highlands`** | **4,013** | **`Hullfall W9 -> Chakipunku`**, `Riceford W4 -> Chakipunku`, `N2 Salt-Trains -> Chakipunku`, `Shade -> Umapampa` | `dates` (`1.4 t`), **`tools` (`1.0 t` Hullfall wire/bracing)**, `hides` (`720 kg`), **`alloy` (`480 kg`)**, `iron` (`240 kg`), `kerosene` (`200 kg`) |
| **`east_abyss -> se_basins`** | **3,807** | **`Yuni -> Darling` (via Vapora Wayhouses 5..1 & Ranger HQ)** | `salt` (`984 kg`), `grain` (`751 kg`), `kerosene` (`669 kg`), `cloth` (`550 kg`), `tea` (`426 kg`), `explosives` (`240 kg`), `medicine` (`187 kg`) |
| **`east_abyss -> sedesert`** | **3,443** | `Bir-Sakhr -> Starfall W1`, `Downback -> Windrock W5`, `Furrow -> Cline` | `fish` (`880 kg`), `kerosene` (`708 kg`), `tools` (`575 kg`), `cloth` (`533 kg`), `pottery` (`427 kg`), `mats` (`320 kg`) |
| **`e_highlands -> sedesert`** | **3,378** | `Chakipunku -> N2 Caliche & Riceford W4`, `Umapampa -> Shade` | `cloth` (`1.5 t`), **`nitre` (`1.4 t`)**, `almanacs` (`240`), `honey` (`182 kg`) |
| **`sedesert -> greater_xanadu`** | **3,280** | `Windrock W5 & VIIIb-S Bowl Bedouin -> Eidolon` | `dates` (`1.8 t`), `figs` (`1.5 t`) |
| **`tiers <-> east_abyss`** | **4,106** | `Coyote Canyon & Kū-Kē Knoll <-> Furrow` | Out: `timber` (`1.4 t`), `bronze` (`480 kg`), `dye` (`320 kg`), `cloth` (`243 kg`); In: `dates` (`1.4 t`), `kerosene` (`263 kg`) |
| **`greater_xanadu <-> east_abyss`** | **2,547** | `Jabal <-> Upsprings` | Out: `coffee` (`200 kg`); In: `fruit` (`1.6 t`), `kerosene` (`720 kg`) |
| **`tiers -> se_basins`** | **240** | `The Gate -> The Sill / Sam-Lok` (522 km Great Chasm Bench) | Outland `tin` (`240 kg`) |

---

## 4. Regional Route Highlights Across All 7 Regions

1. **Greater Xanadu, West Rift & Dalab (`greater_xanadu`):**
   - **Lake & Tithe Barges:** `Qātarāq -> Qiblai` (`849.0 t`: `timber`, `fruit`, `charcoal`, `dairy`), `South-East Lake Round` (`541.4 t`), `Sēkrid-Rībhar -> Erehwon` (`291.3 t`), `Lēk-Shor -> Erehwon` (`249.5 t`), `Timbar -> Kirstabal` (`186.1 t`), `West Oilfield -> Qiblai` (`147.7 t` crude + distillates).
   - **West Rift, Dalab & 50/50 Rim Lifts:** `South-Rim Ice-Cutters / Pondhead / Coldwater -> Blakhed` (`414.1 t` ice), **`Nulab <-> Ledge` (`Loj Fower` 1.3 km cliff lifts: `165.5 t` grain + copper)**, `Blakhed <-> Nulab` (`163.1 t`), `Great Lake Basin -> Nulab` (`134.0 t`), **`Great Caravan` (`Shelf -> Ledge -> Nulab -> Blakhed -> Erehwon -> Qiblai`: `95.5 t` rock-salt, iron, wine, tea)**, plus the 5 `SD2` Mound-Hundred towns (`Kouldmauf`, `Chimsfod`, `Silbabruk`, `Kopafol`, `Benchhold`) and zero-metal **Kimr Labyrinth** (`East Watch <-> Wildcat`: `ivory`, `hides`, `gold` for `salt` & `obsidian`).
2. **SE Basins & Kyrene's Fall (`se_basins`):**
   - **`Darling` (`kf-darling`, `63.3%` local food)** draws its ~1/3 imported food & smelting fuel down **`Scarp Pass -> Darling` (`28.3 t`)**, **`Ostrukh-on-Water -> Darling` (`20.1 t`)**, **`Y6 Ostrukh Farmsteads -> Darling` (`11.8 t`)**, **`Spindle Fan -> Darling` (`7.1 t`)**, **`Y4 Loom Homesteads -> Darling` (`3.1 t`)**, and **`Pit-Head 04 -> Darling` (`2.6 t` Siphon `machine_wax`)**, while shipping hull `scrap`, `alloy`, `iron`, and `tools` back to the basin settlements and `1,008 km` over the **Yuni Mountain Wayhouse Pass (`9.6 t`)** to `Yuni`.
3. **SE Desert & `W9 Hullfall` (`sedesert`):**
   - **Station "Tooth" Crater Salvage Hub (`W9 Hullfall`, `113.8 t` 4-spoke turnover):** `Riceford W4 -> Hullfall` (`37.2 t` rice/grain, meat, dairy, dates vs. `2.6 t` hull-wire tools & `1.8 t` alloy), `Wagonhold W6 -> Hullfall` (`30.8 t`: `24.0 t` `Bruk Loña` charcoal), `Starfall W1 -> Hullfall` (`27.9 t`: `17.8 t` charcoal + `7.2 t` cutting-lance `saltpeter`), and `N2 Caliche Qabā'il -> Hullfall` (`17.9 t`: `8.7 t` `saltpeter` + `3.9 t` grain vs. `1.4 t` tools, `1.1 t` alloy, `480` hull-steel `arms`).
   - **Imperial `VIIIb` Wagon Spine:** `Mulberry W8 -> Riceford W4 -> Wagonhold W6 -> Upper Verge` (`45.5 t` on the final leg alone).
4. **East Badlands (`e_badlands`):**
   - **`Upper Verge` Hoist & Rim Redistribution:** Pulls `129.2 t` from `Verge Bench`, `45.5 t` from `Wagonhold`, `28.1 t` from `N1/N2` Dasri *qabā'il*, and `11.5 t` from `N3 Banū Qaṣr/Ṣakhr`, exchanging rim `cloth` (`29.4 t`), `kerosene` (`17.5 t`), `tools` (`16.2 t`), and `pottery` (`11.2 t`) across the desert while lowering `29.6 t` down the **856 m `Verge` Cataract Hoist** to `Lower Verge`.
5. **East Abyss & Yuni Emirate (`east_abyss`):**
   - **Southern Emirate & Technate:** `Waita Riba -> Yuni` (`60.9 t`), `Yuni <-> Locus` (food/cloth/wine for `kerosene`, `petrol`, `lubricant`, `explosives`, `glass`), `Starfish` & `Bissa` oil patches -> `Locus`, and `Braita Reed` (`27.9 t` fish/mats) & `Sista Riba` (`18.3 t`) -> `Lower Verge`.
   - **Autonomous Tabisti & Reed-Lake Trench:** `A1/A3 Tabisti Deltas -> Liikofi` (`89.5 t`), `Furrow -> Sfenops` (`37.4 t`), `Bani Ghawr -> Tafidda` (`26.9 t`), and `Reed -> Sfenops` (`23.5 t`).
6. **Eastern Highlands (`e_highlands`):**
   - **Four Benches of `Guari` (`s5p5j083tj`):** `T3 Cloud-Terraces -> Guari` (`86.7 t`: `64.4 t` ragbark charcoal, `10.3 t` cloud-tea, `6.3 t` tower-honey vs. Four-Bench mantles, tools & bronze), `T1 Guari Benches -> Guari` (`45.1 t`: `15.9 t` cheese, `12.0 t` cushion-wool, `8.8 t` meat), `Chakipunku -> Guari` (`16.7 t`: `9.6 t` imported desert pan-salt), `Qoripata -> Guari` (`12.9 t`: cupelled `silver` & charcoal), and `T2 Hatun Puna` + `Kallpamarca -> Umapampa` (`38.6 t` feeding the Pettai astronomical press).
   - **Hill Talei Iron Confederation:** `Talei Steadings -> Airuna` (`34.3 t` hematite `iron_ore`, `charcoal`, `wool`) and `Talei Steadings -> Eidolon` (`27.4 t`).
7. **The Tiers & Outland Gate (`tiers`):**
   - **Staircase & Hounds' Road:** `Yūt-Shōr -> Coyote Canyon` (`44.2 t` lake fish, nuts, grain), `CK1–CK2 Risers -> Coyote Canyon` (`32.2 t`), `Great-Tread Herders -> Coyote Canyon` (`11.7 t` meat, wool, ostrich feathers), `Wūn-Mīr -> Coyote Canyon` (`8.3 t` rock-salt), `Red-Step -> Coyote Canyon` (`7.2 t` copper), and **`CK3 Sunrise Outlands -> The Gate -> Coyote Canyon` (`4.8 t`, delivering `1,575 kg` Outland `tin` for Tierhound bronze-smiths)**.

---

## 5. Hierarchical Modern Highway Spines & Ex-Ancient / `Line` Transit

### 5.1 Three-Tier Modern Highway Hierarchy (`548` Terrain-Routed Edges, `1` Component)

- **Tier 1 — Major / Imperial Trunk Highways (`67` edges, `width_m: 7.5 – 9.0 m`, `quality_rank: 3`, paved/metalled & caravanserais):**
  1. `hwy.t1.xan_spine` (`8.5 m`): `Phēr -> Erehwon -> Theodiga -> Qiblai -> Gihon Landing -> Gihon -> Lightwall`
  2. `hwy.t1.theodiga_strongbow` (`8.5 m`): `Theodiga <-> Strongbow` (on the refurbished ~4% Ex-Ancient scarp alignment)
  3. `hwy.t1.north_rim` (`7.8 m`): `Erehwon -> West March -> Warden Bench Towns -> Blakhed -> Nulab -> Ledge -> Sautgeit -> Salpita -> Shelf`
  4. `hwy.t1.catch_godsgate` (`7.8 m`): `Strongbow -> Lasso -> Stair -> Arfwai -> Kolli -> Bab al-Hawa -> Ruinsgate -> Mantis`
  5. `hwy.t1.bowl_south` (`8.2 m`): `Eidolon -> Mantis -> Jabal -> Upsprings -> Yuni`
  6. `hwy.t1.yuni_emirate` (`8.8 m`): `Yuni -> Downback -> Locus -> Bissa -> Lower Verge <-> Upper Verge`
  7. `hwy.t1.high_desert` (`8.0 m`): `Eidolon -> Mount Esper -> Mulberry (W8) -> Riceford (W4) -> Wagonhold (W6) -> Upper Verge`
  8. `hwy.t1.tiguantin` (`7.8 m`): `Eidolon -> Nurzkeita -> Qoripata -> Guari`
  9. `hwy.t1.east_abyss_tiers` (`7.8 m`): `Lower Verge -> Sista Riba -> Tafidda -> Liikofi -> Sfenops -> Furrow -> Kū-Kē Knoll -> Yūt-Hām -> Yūt-Shōr -> Coyote Canyon`
- **Tier 2 — Provincial Market & Pass Roads (`89` edges, `width_m: 4.5 – 6.0 m`, `quality_rank: 2`, graded gravel & stone kerbs):**
  - **Yuni Mountain Wayhouse Pass:** `Upsprings -> Wayhouses 5..1 -> Ranger HQ (Vapora) -> High Wayhouse`, forking NE via `Loom Wayhouses -> Weavers' Cradle -> Spindle Fan` and SE via `Slabfield Wayhouses -> Bani Lauh -> Darling -> Scarp Pass -> Ostrukh-on-Water`;
  - **Puna, Outlands, Dalab & Desert Market Spokes:** `Guari -> Tiguantin Viejo -> Kallpamarca -> Umapampa`, `Guari <-> Airuna`, `Chakipunku <-> Saltcross / Hullfall / Riceford`, `Hounds' Road` (`Coyote Canyon -> Gate Tarn Mires -> The Gate -> Howl`), `Outland-Sill Road` (`Gate Tarn Mires -> Plume-Camp -> The Sill -> Spindle Fan`), `Dalab Great Lake Ring` (`Ledge -> Kouldmauf -> Nulab -> Kopafol` & `Nulab -> Silbabruk -> Chimsfod -> Benchhold`), and `Kimr Labyrinth Spine` (`Tawn Geid -> K7 -> K2 -> K8`).
- **Tier 3 — Local Village, Oasis & `prov.*` Countryside Spurs (`392` edges, `width_m: 2.5 – 3.5 m`, `quality_rank: 1`, packed earth & cairns):**
  - Links every `< 1,000`-pop hamlet, salvage/salt claim, monastery, nomad halt, and all `21` `prov.*` rural/nomad countryside districts into the main network (`min(T1)=7.5 > max(T2)=6.0 >= min(T2)=4.5 > max(T3)=3.5 >= min(T3)=2.5`).

### 5.2 Ex-Ancient Surface Highways vs. Underground `the Line`

- **Rift / Catch Sphere (`sphere: "rift_catch"`) — Strictly 4 Surface Alignments, 12 Underground `Line` Bores:**
  - *Surface (`mode: "ex_ancient_surface"`):* (1) **`Strongbow <-> Theodiga`** (`partly_maintained`, `~4%` grade, `8.5 m` usable on `30 m` bench), (2) **`East Rift Scarp -> the Pile (Loj Nahn)`** (`very_ruined`: broken/scoured/buried, `0.0 m` wheeled), (3) **`Shelf -> Chimes`** (`worn_scarp_cut` from `[461.43, 1160.39]` to `[468, 1392]`), and (4) **`Shelf -> Hub 02`** (`ruined_scarp_way` to `[112, 1083]`).
  - *Underground (`mode: "underground_line"`):* All 12 other Rift/Catch Ancient links (`Shelf -> Loj Twenny -> Ledge`, `Ledge -> Chimes`, `Chimes -> Cthonos -> The Tubes -> the Pile -> Pluton`, `Shelf -> Pluton`, `Theodiga <-> Stair`, `Strongbow <-> Stair`, `Ruinsgate -> Bab al-Hawa Shaft -> Stair`, `Stair -> Hub 01`, `Hub 02 -> Shelf` deep sub-bore) run strictly underground through `the Line`.
- **Eastern Outer-Sphere Ex-Ancient Surface Alignments (`sphere: "eastern_basins_rim"`):**
  - `Eidolon <-> Yuni` (`partly_maintained`, `8.0 m`), `Verge <-> Locus <-> Yuni` (`kept_up`, `9.0 m` Grade 1 embankment), and `Verge -> Quintagon -> Trickster's House` (`very_ruined`, `2.5 m` pack trace).

---

## 6. Autarkic Lizardman East & West Coil Allotment Ledger

All **23 Lizardman settlements (`80,600` pop.)** enforce `0` commercial roads, `0` human highway edges, and `0` `coin`, moving goods exclusively over internal reed-barge & bearer loops (`51-region-allot.js`, **`93` loads in 120 days**):
- **Eastern Coil (`53,000` — `Basilisk` `30k`, `Tuatara` `3k`, `Komodo` `3k`, `Cataract-Foot` `520`, `Garth-Placer` `450`, `warrens-e1..e3`):** Allots savanna/delta `grain`, `Komodo` & `Garth-Placer` cassiterite `tin` (`4,295 kg`) + sea `salt`/`evaporites`, and `Tuatara` & `East-Savanna` `copper` (`28,473 kg`) into `Basilisk`'s temple foundries (`20,178 kg` `bronze` redistributed) and Reliquary (`2,021 kg` `relics`).
- **Western Coil (`27,600` — `The Tubes` `6.5k`, `Iguana` `6k`, `Skink` `4k`, `Gila` `3k`, `Caiman` `450`, `Draco` `400`, `Narrows NE/SW Slips` `320`, `warrens-w1..w3`):** Ferries `1,760.7 t` of floodplain `grain`, `163.6 t` `salt`, and `bronze` across the `Narrows NE <-> SW` barge slips to feed subterranean `The Tubes` (`497.7 t` grain imported) and arm frontier bastions `Caiman` (Sea-Head Third Reliquary on `LEY-5`), `Draco`, and `Gila`.
