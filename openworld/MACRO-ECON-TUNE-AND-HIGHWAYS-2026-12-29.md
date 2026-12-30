# Seven-Region Macro Economic Tune, Comparative-Advantage Trade & Hierarchical Highway / Ex-Ancient Transit Synthesis

**Date:** 2026-12-29  
**Branch:** `gemini/econ-tune-highways`  
**Scope:** `[G data]` Regional Simulation Modules (`core/region/data/`), Verification Suite (`core/region/tests/test-macro-east-tune-and-highways.js`), Open-World Road Schemas (`openworld/`), and Godot Simulation Exports (`godot/data/sim/`)

---

## 1. Executive Summary

This pass unifies and tunes the live regional economy (`H.simValley` / `SIM.ledger`) and road/transit hierarchy across **all seven requested macro-regions** of eastern and central Krator:

1. **Greater Xanadu (`greater_xanadu`)** — Xanadu Sultanate (`xan-tune.js`, `east-rift.js`), Oidong / Longsong (`15-ls-tune.js`), The Catch & Twins (`catch-tune.js`), The Bowl & GX Placed Settlements (`bowl-tune.js`), Stalker Range & Gate (`stalker-tune.js`), West Rift & Fellgangs (`wr-tune.js`), and Eastern + Western Coil Lizardmen (`lz-tune.js`, `south-join.js`).
2. **SE Basins (`se_basins`)** — Kyrene's Fall / **Darling (`kf-darling` / `sc3dsw9tjl`)**, Lake Ostrukh, Weavers' Cradle (`Spindle Fan`), Siphon Pits (`Pit-Head 04`), `The Sill`, `Singing Gjar`, Ricochet Peaks pioneer claims, and `Bani Lauh` Slabfield nomads (`se-basins-tune.js`).
3. **SE Desert (`sedesert`)** — **`W9 Hullfall` (`sq11desertw9` / `hullfall`, `px 1204, 901`, `700` pop in the 1.8 km Station "Tooth" impact crater)**, canonical `W1..W8` desert villages (`W8` `Mulberry`, `W6` `Wagonhold`, `W4` `Riceford`, `W3` `Saltcross`, `W1` `Starfall`, `W2` `Horsewell`, `W5` `Windrock / Wadi Winda`), `Shade`, `Wāhat al-Shamal`, `Cline`, and `Bani Shamal` / `Bani Winda` caravan pastoralists (`desert-badlands-tune.js`).
4. **East Badlands (`e_badlands`)** — `Upper Verge`, `Rifar al-Dhahab`, `Rīfar al-Qaṣr`, `Wādī al-Ṣakhr` (`Banū Ṣakhr` copper & woad valley), `Rīfar al-Milḥ` (gold-placer & pinyon valley), `Ahl Sharq Jabal` (East-of-Jabal nomads), and `Bani Kibrit` sulfur-flat drovers (`desert-badlands-tune.js`).
5. **East Abyss (`east_abyss`)** — Yuni Emirate (`Yuni`, `Lower Verge`, `Bissa`, `Downback`, `Upsprings`, `Sista Riba`, `Quintagon`), Geomancers of `Locus`, Autonomous Tabisti Delta & Trench towns (`Sfenops`, `Liikofi`, `Tafidda`, `Middle Tabisti`, `Slice`, `Furrow`, `Mungo`), Floating Reed-Lake villages (`Reed`, `Reed Upriver`, `Bir-Sakhr Reed`, `Braita Reed`), and `Bani Ghawr` trench pastoralists (`east-abyss-yuni-tune.js`).
6. **Eastern Highlands (`e_highlands`)** — Tiguantin Confederation (`Guari`, `Umapampa`, `Kallpamarca`, `Qoripata`, `Chakipunku`, `Tiguantin Viejo`), Hill Talei ironworks towns (`Airuna`, `Salkantay`, `Nurzkeita`, `Pukara`, `Qillqay`), plus extended `Apu White-Clay Pits` and `Apu Cushion-Puna` alpaca/llama pastoralists (`ehighlands-tune.js` + `macro-east-join.js`).
7. **The Tiers (`tiers`)** — Coyote Kingdom / Tierhound staircase terraces (`Coyote Canyon`, `Lake of the Tiers North-Shore Town`, `Kū-Kē Knoll`, `Yūt-Hām Terrace`, `Red-Step Copper Works`, `Wūn-Mīr Coyote Salt Works`, `Howl`, `The Gate` via the 898 km Hounds' Road, and `Great-Tread` stair herders) (`tiers-tune.js`).

### Seven-Region Census & 120-Day Simulation Rollup

| Region Key | Governing Tune Module(s) | Populated Settlements | Regional Population | Outlaw / Raider Bands |
| :--- | :--- | ---: | ---: | :--- |
| `greater_xanadu` | `xan-tune`, `east-rift`, `15-ls-tune`, `catch-tune`, `bowl-tune`, `stalker-tune`, `wr-tune`, `lz-tune`, `south-join`, `macro-east-join` | 420 | 684,213 | `BF-07`, `BF-06`, `BF-08` / `BF-08b`, `BF-09`, `BF-11`, `BF-13`, `BF-15`, `BF-05.qaht` (+ Lizardman Coil raiders) |
| `se_basins` | `se-basins-tune.js` | 18 | 13,770 | `BF-16` (The Halves), `BF-17` (The Skippers: East Hearth Shore & Skipper's Notch) |
| `sedesert` | `desert-badlands-tune.js` | 17 | 56,510 | `BF-12` (Dust-Devils: winter & summer camps; peace pact w/ `Hullfall`), `BF-05` (Salt-Thirsters) |
| `e_badlands` | `desert-badlands-tune.js` | 10 | 42,020 | `BF-18` (Hoodoo Brigands), `BF-19` (Rim-Screamers) |
| `east_abyss` | `east-abyss-yuni-tune.js` | 25 | 82,500 | `BF-14` (`sbf14clutch1` The Clutch / Ifrilen Lizard-Riders) |
| `e_highlands` | `ehighlands-tune.js`, `macro-east-join.js` | 18 | 68,000 | `BF-20` (Condor-Crag Contrabandistas) |
| `tiers` | `tiers-tune.js` | 15 | 21,500 | `BF-21` (Tsēk-Gèl Breach-Reivers) |
| **Total (7 Regions)** | **`macro-east-join.js` (`MACRO_EAST_TUNE`)** | **523** *(526 w/ 3 Stalker edge gates)* | **968,513** | **17 named outlaw clusters + Coil war-bands** |

- **Mass-Conservation Ledger:** `SIM.ledger` balances to within `tol: 1` across **all 526 simulation nodes** over 120 simulated days (`0` `simValley` problems, `0` conservation leaks, `93` internal Lizardman Coil Allotment loads, `4` frontier raids).
- **Equalized Urban + `prov.*` Rural/Nomad Countryside Footing:** All seven regions now sit on the exact same **urban + `prov.*` rural/nomad countryside** census footing: `greater_xanadu` (`684,213` across its 5 sub-spheres: `Xanadu Sultanate` `404,537`, `West Rift, Dalab Basin & Kimr Labyrinth` `129,615`, `East + West Lizardmen` `80,600`, `Bowl / Jabal / Mantis` `~53,900`, `Oidong / Longsong + Catch` `~15,560`) and **`284,300` across the 6 eastern & highland regions** (`east_abyss` `82,500`, `e_highlands` `68,000`, `sedesert` `56,510`, `e_badlands` `42,020`, `tiers` `21,500`, `se_basins` `13,770`), incorporating the 21 proposal-canon `prov.*` rural *ayllus*, qanat/delta farmsteads, and confederate *qabā'il* districts (`+156,508` people). See companion **[MACRO-TRADE-GOODS-AND-ROUTES-REPORT.md](./MACRO-TRADE-GOODS-AND-ROUTES-REPORT.md)** for the full 89-commodity and 524-route ledger.
- **Yuni City (`ss0il0ejb7`) & Off-Map Stand-Ins Reconciled:** **`Yuni` (`ss0il0ejb7`, `px 1263, 1089`, `10,000` LORE canon city + `yuni.waita_valley` `8,500` Waita Riba qanat breadbasket)** replaces both off-map stand-in pools (`crown.yuni` and `gate.yuni`) and is registered in `openworld/SITES.json` (`"page": "settlements/yuni"`), where the `east-abyss` `py <= 1079` cut had previously left it out; `gate.geomancers` re-homes onto **`Locus` (`sx4srhrf5g`, `2,650` LORE canon town + `locus.starfish_fields` `2,350` oilfield camps)**; and `EHIGHLANDS_TUNE`'s four off-map `gate.*` nodes are replaced by real cross-plateau caravan corridors to `Eidolon`, `W4`, `Mount Esper`, and `Shade`.

---

## 2. Key Lore, Settlement & Economic Updates (Part A)

### 2.1 Greater Xanadu & Sultanate Updates (`core/region/data/xan-tune.js`, `bowl-tune.js`, `south-join.js`)

- **Gihon as the Sultan's Heir's Domain (`xan.gihon` + `xan.gihon.fort`, pop. `8,500`):**
  - `XAN_TUNE.heirDomain` is set to `'xan.gihon'` (`domain: 'sultan_heir'`), replacing `Phēr` (`xan.pher`, updated to `domain: 'provincial_governor'`).
  - Gihon operates the Forbidden City Mint (`gh.mint`, striking imperial `qud` `coin`), the Fifth bullion & opal assessors (`gh.assessors`), court goldsmiths (`gh.goldsmiths` -> `goldwork`), silk-brocade looms (`gh.weavers` -> `brocade`), the Golden Tears' head house (`tears.gihon`), and Lake Qiblai harbour trade via `Gihon Landing` (`ll.landing`, `2,500`).
- **Qiblai (`skm4jjo2vl` + `qb.order`, pop. `18,000`):**
  - Raised to its full **`18,000` census** (`17,700` urban + `300` Order monastery) while keeping total standalone Sultanate population at `393,159` (`< 400,000` regression ceiling).
  - Sacred Eight-Spoke Mandala workshops produce printed `books` (`volume`), astronomical `almanacs` (`ea`), temple `candles` (`kg`), `goldwork`, `wheels`, `tools`, and `power`.
  - **Licensed Yuni Company West Oilfield (`geo.oilfield`):** Alongside `400 t/yr` crude `petroleum` (1/5 Fifth to the Sultan's Treasury, 1/8 of the Prismarchy's share to the Order), refinery stills fractionate `kerosene`, `petrol`, `lubricant`, and `bitumen` for lamp lighting, vehicles, winches, and boat-caulking.
- **Lightwall / Lāitwāl (`slaitwal0001`, pop. `5,000`):**
  - Tungang Glaziers produce `moonglass` (`6 t/yr`), crown/flint optical `lenses`, and window-`glass`, sort Great Potch Line `opal` (routing the Fifth down the gorge to Gihon), and harvest bench `grain` and Sinter Lake cove `fish`.
- **Strongbow (`sfgtxw10kr` + `devisers.strongbow` + `horns.strongbow`, total pop. `7,000` — 2026-12-30 Canonical Rulings):**
  - Incorporates the 2026-12-30 owner rulings (`HANDOFF-STRONGBOW-INTERIOR-2026-12-30.md`, `settlements/strongbow/PLAN.md` §10): Strongbow is one of the **two origins of the Xanadui people** (`Strongbow -> Gihon` founded the Kingdom of Gihon; `Theodiga -> Erehwon` founded Erehwon) and the refuge to which Gihon's survivors fled ~800 years ago (`origins: 'strongbow_to_gihon'`, `refuge_of: 'xan.gihon'`).
  - Total census **`7,000`**: `6,660` across the re-occupied lower arcology levels up to T3 (`~2,100–2,300`) and the ringed scrap-Xanadu town below (`~4,700–4,900` total w/ the gate plaza, Drum 3.1/3.0/T4 outcasts, and History Monks sealing the leaning tower & Nock `sb.order_seal`), **`40` in the Rare Devisers' T3 western-ring guildhouse (`devisers.strongbow`)** licensing delves into sealed Ancient sectors (`scrap`, `rarities`), and **`300` in the Brotherhood of the Two Horns' gate muster court & guildhouse (`horns.strongbow`)**; produces `scrap`, `iron`, `tools`, `casks` cooperage, `joinery`, and terrace `tea`/`silk`.
- **Theodiga Dam-Bench Villages, Viridian / Misṭ-Gārḍan, Iridescent Monastery & Pinned Inland Triads:**
  - Added `th.bench` (`260`), `th.aisdrai` (`140`), and `th.notch` (`110`) tithing grain/fruit/charcoal into Theodiga (`s4zvgepuru`), plus `sviridvill01` (`180`) supporting the Order of Viridian Thought (`qb.viridian`) tea terraces and scriptoria.
  - Reconciled all scale-model 5.1 (`60-settlements.js`), `openworld/SITES.json`, and Godot sphere sites in `MACRO_EAST_TUNE`: **`siridesc0001` `Rēnbō-Phāl`** (Head Monastery of the Iridescent Order in Opal Valley, `300`), **`sxanwestroad01` `Wesṭ-Rōḍ`** (`400`, Lake Shore H6 foothill orchard village & halt) and **`sxanrimfarm01` `Rim-Phārm`** (`240`, Lake Shore H6 rim-plain farm village), **`slonhq0jgv` `Loj Nahn / The Pile`** (`1,000` Tungang Union arcology hold perched atop ruined Station #9 Cube, trading `bronze`, pulleys/`tools`, and `scrap` via hoist with `Spire-Ledge`), the **three 2026-12-07 inland Xanadu villages + six farming/ranching hamlets** (`se51vill001..003`, `se51h0011..0032`), **`ssunstep0001` `Sunstep Bench`** (`450`, Fellgang lower bench), and the **five Warden Tribe cliff-bridging towns** along the South Rift Wall (`swardcleft01` `Cleft-Town` `1,100`, `swardheave01` `High-Eave` `2,200`, `swardvent001` `Vent-Gallery` `750`, `swardsunsh01` `Sun-Shelf` `2,600`, `swardspire01` `Spire-Ledge` `900`).
- **GX Placed Settlements & Solta North-Shore Relocation (`bowl-tune.js`):**
  - **`Solta` (`s0zgu7u6yb`)** moved from its old dry-savanna pin to Jabal's dry north lake shore at **`px (1168, 1124)`**, **`230 m` from the brine** (`distToBrineM: 230`, `shore: 'north'`, `rainMm: 327`), harvesting shoreline alkali/salt and dryland grain.
  - **`Ruinsgate` (`scyeauyek7`, ex-Parabola)** renamed and active on the Godsgate pass; **`Resinmonger Estates` (`mn.estates`)** wired into `Mantis` (`slw9dufqfs`); **`Mount Esper` (`sq11desertw7`)**, **`Jabal` (`sa5o6dvjdv`)**, **`Eidolon` (`skz25tuq0w`)**, **`Wadi Winda` (`sq11desertw5`)**, and **`Upsprings` (`supspring1`)** linked across the GX–Desert–Abyss frontier.
- **Lizardmen East & West Coils (`lz-tune.js`, `docs/west-rift-godot/01-LIZARDMAN-SETTLEMENTS-GODOT.md`, `settlements/tubes/PLAN.md` — 23 Autarkic Coil Nodes, `80,600` pop.):**
  - **Eastern Coil (`53,000`):** `Basilisk` (`30,000`), `Tuatara` (`3,000`, copper works, savanna farms & war camp on the GX tile), `Komodo` (`3,000`, tin placers, sea weirs & reed barges on the GX tile), **`Cataract-Foot` (`lz.cataract-foot`, `px 864, 1594`, `520`, drift-timber booms & giant river-weirs below `Nahr ash-Shalālāt`)**, **`Garth-Placer` (`lz.garth-placer`, `px 791, 1603`, `450`, `Garth Warra` south-shore delta & cassiterite tin reserve)**, plus East-Coil rural warrens (`warrens-e1..e3`, incl. `16 t/yr` surface malachite pits).
  - **Western Coil (`27,600`):** **`The Tubes` (`tubes` / `sa8xk6pimb`, `px 608, 1547`, `6,500`-pop subterranean `tube_rift_08` cavern-city & ruined Station 8)**, `Iguana` (`6,000`), `Skink` (`4,000`), `Gila` (`3,000`), **`Caiman` (`lz.caiman`, `px 506, 1431`, `450`, Western Terminal Sea head bastion & Sea-Head Third Reliquary `mg_caiman_reliquary` on `LEY-5`)**, **`Draco` (`lz.draco`, `px 584, 1523`, `400`, south-shore Western Sea muster warren probing `Draco-Wall Bench` below Warden `High-Eave`)**, **`Narrows NE Slip` (`lz.narrows-ne`, `px 645, 1518`, `160`) & `Narrows SW Slip` (`lz.narrows-sw`, `px 615, 1536`, `160`, paddled `lz-barge` ferry slips for the 66 km Western Sea narrows)**, plus West-Coil rural warrens (`warrens-w1..w3`).
  - Enforces strict Lizardman Coil autarky across all 23 Coil settlements (**`0` commercial roads or modern highways touching any non-Lizardman settlement, `0` `coin`, `24 px` terrain-router keep-out mask**), internal `51-region-allot.js` Coil Allotment transfers (`93` loads in 120d), and active `52-region-raid.js` frontier raids against the Marches & Golden Tears camp.
- **Planned Dalab Towns, Bore Forts, 50/50 Rim Arcologies, Fellgang Raider Arc & Kimr Labyrinth (`docs/west-rift-godot/02..05`, `west_rift_sites.json`):**
  - **50/50 Dual-Culture Rim Arcologies & Urban Census Alignment:** **`Shelf + Loj Tuu`** (`dalab.shelf` `3,500` Dalab + `tg.tuu` `3,500` Tungangs = **`7,000` combined** at canonical **`px 461.43, 1160.39`**); **`Ledge + Loj Fower`** (`dalab.ledge` `5,000` Dalab + `tg.fower` `5,000` Tungangs = **`10,000` combined** at `px 437, 1330`); **`Nulab`** (`wr.nulab` / `ssk1wsnjjd`, `px 443, 1359`, **`10,000` urban** + `wr.basin` adjusted to **`48,400`** single-counted countryside, `ΔPop == 0`); and **`Skarnpit`** (`dalab.skarn`, `px 416, 1377`, **`475`**: `425` Dalabites + `50` `2A` Giants).
  - **8 Planned Discrete Dalab Towns & Bore/Road Posts:** **`Kouldmauf` (`sd2.kouldmauf`, `px 434, 1355`, `3,100`, west-lake `Kould Riba` grain-barge & Drovers salt market)**, **`Chimsfod` (`sd2.chimsfod`, `px 460, 1380`, `2,900`, `Chims Riba` weir-mills, brickworks & teamsters)**, **`Silbabruk` (`sd2.silbabruk`, `px 462, 1366`, `2,400`, east-shore boatyards & fisheries)**, **`Kopafol` (`sd2.kopafol`, `px 436, 1375`, `2,200`, `Skarnpit` stamp-mill & charcoal smelters)**, **`Benchhold` (`sd2.benchhold`, `px 476, 1389`, `900`, fortified SE terrace hold above `Caiman` Reach)**, **`Borgeit` (`nd3.borgeit`, `px 457, 1165`, `800`, North Dalab bore-mouth customs fort)**, **`Salpita` (`nd3.salpita`, `px 482, 1192`, `700`, `Salpita Riba` saltpetre & gunpowder works)**, and **`Sautgeit` (`sd1.sautgeit`, `px 477, 1245`, `100`, High Plateau Great Caravan wayhouse)**.
  - **Planned Fellgang Raider Arc & Zero-Metal Kimr Labyrinth (`west_rift_sites.json` 100% parity):** Added **`Skalphorn` (`fg.skalphorn`, `px 405, 1471`, `650`, central Firebliss plateau muster town)** and **`Kraghoul` (`skraghoul001`, `px 372, 1514`, `500`, scarp-rim pueblo raiding `Tawn Geid`)**, reconciled `Barricade Camp` (`283, 1341`) & `Coppersmiths Camp` (`320, 1248`) (`wr.fells` adjusted `3,050 -> 1,450`), and modeled all **12 Kimr settlements (`12,000` exact census, `0.00` metalness everywhere)** — the 4-site Hall of Heroes keeper ring (`gate.kimr` / `Tawn Geid` `500` at `383, 1478`, `km.vigil` `250`, `km.east-watch` `150`, `km.north-toe` `100` = `1,000`) plus **`km.k1..km.k8` (`K1 Tawn Leig Geid`..`K8 Tawn Sawt`, `11,000`)**, bartering Firebliss `obsidian` and `hides` for `salt` solely through `East Watch` (`km.east-watch <-> wr.wildcat`).

### 2.2 SE Basins & Kyrene's Fall / Darling (`core/region/data/se-basins-tune.js`)

- **Darling (`sc3dsw9tjl`, alias `kf-darling`, pop. `2,000`, `px 1582, 1341`):**
  - **~2/3 Local Food Self-Sufficiency (`63.33%`, within `60–67%` target):** Darling consumes `180 kg/person/yr` of staple food (`360,000 kg/yr` total: `110 kg` `grain` + `70 kg` `sweet_potato`). Using semi-functional **Ancient atmospheric water condensers** (`darling.condensers`) and hulk end-cap terrace rills, Darling harvests **`140,000 kg/yr` `sweet_potato` + `88,000 kg/yr` `grain` = `228,000 kg/yr` (`63.33%`)** locally.
  - **~1/3 Food & Specialist Imports (`36.67%`):** Darling imports the remaining `~132,000 kg/yr` of `grain` (`~47.6 t` in a 120-day run) plus dried `fish`, `charcoal`, `salt`, `tea`, `cloth`, `kerosene`, `explosives`, `medicine`, and `machine_wax` from `Ostrukh-on-Water`, `Spindle Fan`, `Pit-Head 04`, and `Yuni`.
  - **Multi-Storey Yuni Ranger HQ & Salvage Industry:** Houses **`darling.ranger_hq`** (`Yuni Mid-Basin Multi-Storey Ranger HQ`, `180` garrison & salvage-licence court) and exports recovered Kyrene hull `scrap` (`95 t/yr`), reverberatory `iron` (`42 t/yr`), pioneer `tools` (`28 t/yr`), structural `alloy` (`14 t/yr`), and licensed `relics`.

### 2.3 SE Desert, East Badlands, East Abyss, Eastern Highlands & The Tiers

- **SE Desert & East Badlands (`desert-badlands-tune.js` — incl. `W9 Hullfall` & Canonical `W1..W8`):**
  - **`W9 Hullfall` (`sq11desertw9`, alias `hullfall`, `px 1204, 901`, pop. `700`, `kits/hullfall`):** Mixed Bowl Dasri smith families (`45%`), Free Dasri haulers (`38%`), and an Izani buyers' house (`4%`) working under 16 curved hull-plate overhangs inside the **1.8 km Station "Tooth" impact crater** between `Saltcross` (`W3`) and `Riceford` (`W4`). Hullfall imports cutting-lance **`saltpeter` (`14.4 t` in 120d) from `W1 Starfall`**, **`charcoal` (`41.8 t` in 120d) from `W6 Wagonhold`**, and **`grain`/`dates`/`meat`/`dairy` (`51.2 t` in 120d) from `W4 Riceford`**, exporting non-rusting Station hull-plate **`alloy`, `scrap`, `tools` (wire/rivets/well-bracing), `iron`, and `arms` (blades/arrowheads)** through its `35°` NE and `205°` SW crater-wall road gaps while maintaining its peace pact with the **`Dust-Devils` (`BF-12`)**.
  - **Canonical `W1..W8` Desert Villages (`lore/PLAN-DASRI-SPLIT.md` §4, `KHAMLET.DSV.VILLAGES`):** `W1` **`Starfall`** (*Staarfawł* / *Qaṣr al-Kawkab*, `450` Free Dasri: `saltpeter`, horses, meteoric `iron`), `W2` **`Horsewell`** (*Hurswał* / *Bi'r al-Ṣafā*, `450` Free Dasri: neutral water-truce steppe horses), `W3` **`Saltcross`** (*Sawłtk'raas* / *Bi'r al-Malāḥa*, `480` Free Dasri: `48 km²` playa winter salt-train base for `Chakipunku`), `W4` **`Riceford`** (*Rraisforda*, `950` Izani-Dasri: wagon post & two `Rrivar Blaca` rice-paddy quarters), `W5` **`Windrock / Wadi Winda`** (*Windruq*, `450` walled Bowl Dasri oasis & Dust-Devils fence), `W6` **`Wagonhold`** (*Guagonolda*, `1,100` Izani-Dasri: `Bruk Loña` `charcoal`/`timber`, two serais & toll gate before `Upper Verge`), and `W8` **`Mulberry`** (*Malberi*, `1,800` Izani-Dasri: `silk` shed & mulberry groves, rice paddies, horse stud, granary town, and flax/woad fields).
  - **East Badlands (`e_badlands`, `7` settlements, `6,970` people):** **`Upper Verge` (`eb.upper_verge`, `3,200` Iziz plateau-rim city — `8,000` combined Verge census w/ `Lower Verge` `4,800`)**, `Rifar al-Dhahab` (`1,150`), `Rīfar al-Qaṣr` (`760`), `Wādī al-Ṣakhr` (`540`, `Banū Ṣakhr` copper & woad *maṣyaf*), `Rīfar al-Milḥ` (`460`, gold-placer & pinyon *maṣyaf*), `Ahl Sharq Jabal` (`520`), and `Bani Kibrit` (`340`).
- **East Abyss & Yuni Valley (`east-abyss-yuni-tune.js`):** 22 settlements (`65,180` people) anchored by **`Yuni` (`ss0il0ejb7`, `10,000` LORE canon city + `yuni.waita_valley` `8,500` Waita Riba qanat/date-fan farmsteads)**, **`Locus` (`sx4srhrf5g`, `2,650` LORE canon town + `locus.starfish_fields` `2,350` oilfield camps)**, `Lower Verge` (`4,800`), `Bissa` (`850`), `Downback` (`420`), `Upsprings` (`380`), `Sista Riba` (`600`), and `Quintagon` (`220`) in the south; the autonomous **Tabisti** delta & alluvial cities (`Sfenops` `8,400`, `Liikofi` `9,200`, `Tafidda` `6,500`, `Middle Tabisti` `2,400`, `Mungo` `1,950`, `Furrow` `1,850`, `Slice` `1,350`) in the north; and the **Floating Reed-Lake** mat-island polities (`Reed` `720`, `Reed Upriver` `460`, `Bir-Sakhr Reed` `580`, `Braita Reed` `610`).
- **Eastern Highlands (`ehighlands-tune.js` + `macro-east-join.js`):** 13 settlements (`24,312` people) across the high Tiguantin altiplano anchored by **`Guari` (`s5p5j083tj`, alias `guari`, `8,516` pop, embodied open-world town sim on `ehighlands.tscn` — silverwork `goldwork`/`silver`, `wool` & `dye`d-`cloth` mantles, `bronze` & `tools`, snowpotato `sweet_potato` & quinoa `grain` terraces, and llama-train highways to `Qoripata` `2,200`, `Tiguantin Viejo` `1,200`, `Kallpamarca` `2,850`, `Airuna` `1,600`, and the Izani pass via `Nurzkeita`/`Eidolon`)**, `Umapampa` (`4,500` observatory/pilgrim centre), `Chakipunku` (`1,600` nitre/salt gate), 5 Hill Talei blast-furnace towns, `Apu White-Clay Pits` kaolin hamlet (`190`), and `Apu Cushion-Puna` alpaca/llama pastoralists (`420`).
- **The Tiers (`tiers-tune.js`):** 12 Tierhound / Coyote Kingdom settlements (`14,680` people) led by **`Coyote Canyon` (`soksvzt1h9`, `5,400`)**, `Yūt-Shōr / Lake of the Tiers Town` (`1,650`), `Peak Coyote Plume-Camp` (`sljo3qlbvn`, `1,400`), **`The Gate` (`sthegate`, `1,150`, tin/feather/dye trade via the 898 km Hounds' Road)**, `Kū-Kē Knoll` (`s7ci2atl8h`, `920`), `Gate Tarn Mires` (`sekx18xkrz`, `900`), `Yūt-Hām Terrace` (`680`), `N5 / Tīr-Bōrḍar` (`sq11korn5`, `650`), `Red-Step Copper Works` (`480`), `Howl` (`460`), `Wūn-Mīr Coyote Salt Works` (`sd3o47efic`, `450`), and `Great-Tread` stair pastoralists (`540`).

---

## 3. Nomad Pastoralist Tribes & Outlaw / Raider Factions

### 3.1 Active Nomad Pastoralist & Caravan Tribes

| Nomad ID | Tribe / Band Name | Region | Pop. | Primary Exports | Primary Imports |
| :--- | :--- | :--- | ---: | :--- | :--- |
| `sa5o6dvjdv:dasri:*` | **Dasri Salt-Train & Bowl Clans** (5 bands) | `greater_xanadu` | ~1,800 | `salt`, `meat`, `wool`, `beasts`, caravan haulage | `grain`, `coffee`, `tools`, `cloth` |
| `wr.*` drovers | **West Rift & Rim Seasonal Drovers** | `greater_xanadu` | ~900 | `meat`, `hides`, `wool`, `cheese` | `grain`, `salt`, `tools`, `iron` |
| `seb.nomads.slab` | **Bani Lauh** (Slabfield Camel Drovers) | `se_basins` | 240 | `meat`, `dairy`, `wool`, `hides`, `beasts` | `grain`, `salt`, `tea`, `tools`, `cloth`, `kerosene` |
| `sd.nomads.shamal` | **Bani Shamal** (North-Erg Camel Pastoralists) | `sedesert` | 480 | `meat`, `dairy`, `wool`, `hides`, `beasts` | `grain`, `dates`, `salt`, `tools`, `cloth`, `kerosene` |
| `sd.nomads.winda` | **Bani Winda** (Wadi Winda & Esper Rim Drovers) | `sedesert` | 360 | `meat`, `dairy`, `wool`, `hides`, `dragon_resin` | `grain`, `dates`, `salt`, `tools`, `cloth` |
| `eb.nomads.jabal_east` | **Ahl Sharq Jabal** (East-of-Jabal Plateau Clans) | `e_badlands` | 540 | `meat`, `dairy`, `wool`, `hides`, `beasts` | `grain`, `salt`, `coffee`, `tools`, `cloth` |
| `eb.nomads.danakil` | **Bani Kibrit** (Danakil Salt-Pan & Sulfur Drovers) | `e_badlands` | 410 | `salt`, `sulfur`, `meat`, `hides`, `beasts` | `grain`, `dates`, `tools`, `cloth`, `kerosene` |
| `ea.nomads.trench` | **Bani Ghawr** (Abyssal Bench Goat & Reed Drovers) | `east_abyss` | 520 | `meat`, `dairy`, `hides`, `wool`, `mats` | `grain`, `dates`, `salt`, `tools`, `cloth`, `kerosene` |
| `eh.nomads.puna` | **Apu Cushion-Puna Llama & Alpaca Herders** | `e_highlands` | 420 | `wool`, `cheese`, `meat`, `wax`, `honey`, `beasts` | `grain`, `almanacs`, `salt`, `cloth`, `tools`, `tea` |
| `tiers.nomads.stair` | **Great-Tread Tierhound Stair Herders** | `tiers` | 380 | `meat`, `dairy`, `wool`, `hides`, `beasts` | `grain`, `salt`, `tea`, `tools`, `cloth`, `bronze` |

### 3.2 Outlaw, Screamer, Pirate & Raider Registry Across All 7 Regions

| Outlaw Code | Camp ID | Band Name & Archetype | Region | Anchor `px` (5.1) | Strength | Primary Prey / Bounty Seat |
| :--- | :--- | :--- | :--- | :---: | ---: | :--- |
| `BF-07` | `sbf07launch1` | **The Tin-Skulls** (Launch Arcology Bandits) | `greater_xanadu` | `(1119, 1402)` | 140 | Stair–Twins–Catch caravans |
| `BF-06` | `sbf06slot001` | **The Glass-Eaters** (Naphtha-Still Raiders) | `greater_xanadu` | `(1382, 1128)` | 130 | Stalker East-Gate & oil trains |
| `BF-08` | `sbf08bowl001` | **Fellgang War-Packs** (Wildcat, Hornbairns, Crag) | `greater_xanadu` | `(432, 1428)` | 420 | West Rift holds & Dalab rim |
| `BF-11` | `sbf11ninth01` | **The Black Ninth** (Heretic Ninth-Spoke Hold) | `greater_xanadu` | `(1038, 1552)` | 160 | Qiblai–Strongbow scarp road |
| `BF-13` | `sbf13coil001` | **The Goldclaws** (Ravine Interdictors) | `greater_xanadu` | `(942, 1623)` | 180 | Marches & Golden Tears convoys |
| `BF-15` | `oidong.left_behind` | **The Left-Behind** (Oidong High-Pass Deserters) | `greater_xanadu` | `(1148, 1618)` | 110 | Longsong–Oidong pass traffic |
| `BF-05.qaht` | `BF-05.qaht` | **The Bani Qaht** (Esper Broken-Hill Sub-Camp) | `greater_xanadu` | `(1040.9, 1080.4)` | 48 | Mount Esper–Eidolon caravans |
| `BF-16` | `seb.halves` | **The Halves** (Severed-Stern Hulk Outlaws) | `se_basins` | `(1722, 1374)` | 190 | Leaner & Pit-Head 04 (`780 q` at Darling) |
| `BF-17` | `seb.skippers` | **The Skippers** (Ricochet Crater Brigands) | `se_basins` | `(1392, 1518)` | 150 | Ricochet glass/salt (`520 q` at Darling) |
| `BF-12` | `sd.dust_devils` | **The Dust-Devils** (Erg Slipface Dune Raiders) | `sedesert` | `(1132, 995)` | 175 | W8–W4–Shade (`640 q` at Upper Verge) |
| `BF-05` | `sd.salt_thirsters` | **The Salt-Thirsters** (Wadi Winda Well Raiders) | `sedesert` | `(1074, 1052)` | 140 | W5–Eidolon–Esper (`580 q` at Eidolon) |
| `BF-18` | `eb.hoodoo_gang` | **The Hoodoo Brigands** (Yardang Canyon Raiders) | `e_badlands` | `(1188, 845)` | 165 | W6–W3–Rifar gold (`700 q` at Upper Verge) |
| `BF-19` | `eb.rim_screamers` | **Verge Rim-Screamers** (Feral Scarp Reivers) | `e_badlands` | `(1246, 912)` | 155 | Verge Hoist switchbacks (`820 q`) |
| `BF-14` | `ea.ifrilen_clutch` | **The Clutch / Ifrilen** (Trench Lizard-Riders) | `east_abyss` | `(1342, 875)` | 230 | Tabisti levees & Slice (`950 q` at Yuni) |
| `BF-20` | `eh.bandits.contraband` | **Condor-Crag Contrabandistas** (Gorge Smugglers) | `e_highlands` | `(1068, 972)` | 145 | Prohibition spirits & silver passes |
| `BF-21` | `tiers.breach_reivers` | **Tsēk-Gèl Breach-Reivers** (Riser Outlaws) | `tiers` | `(1612, 882)` | 160 | Hounds' Road & salt stairs (`680 q`) |

---

## 4. Comparative-Advantage Trade Verification

Across the 120-day live 7-region simulation (`MACRO_EAST_TUNE.analyzeComparativeAdvantage`), inter-settlement trade cleanly exhibits classical comparative advantage between rural primary producers and urban/industrial craft centres (excluding autarkic Lizardman Coils and military/mint counting-houses):

| Settlement Tier | Active Nodes | Primary Exported (kg) | Primary Imported (kg) | **Net Primary Balance** | Mfg Exported (kg) | Mfg Imported (kg) | **Net Mfg Balance** |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **Hamlets, Villages, Countrysides & Nomad Camps** | **404** | 4,601,075 | 542,880 | **+4,058,195 kg (+4,058.2 t net export)** | 69,546 | 277,829 | **+208,283 kg (+208.3 t net import)** |
| **Major Cities, Craft Towns & Refinery/Scrap Hubs** | **70** | 3,271,984 | 7,076,226 | **+3,804,242 kg (+3,804.2 t net import)** | 584,587 | 340,717 | **+243,870 kg (+243.9 t net export)** |

- **Rural & Nomad Exports:** Surplus `grain`, `sweet_potato`, `fish`, `fruit`, `dates`, `figs`, `meat`, `dairy`, `cheese`, `wool`, `fibre`, `mats`, `hides`, `salt`, `nitre`, `sulfur`, `dragon_resin`, `machine_wax`, `timber`, `charcoal`, `scrap`, and raw `goldore`/`copper`/`tin`.
- **Urban & Refinery Exports:** Finished `tools`, `iron`, `bronze`, `cloth`, `brocade`, `kerosene`, `petrol`, `lubricant`, `explosives`, `glass`, `moonglass`, `lenses`, `pottery`, `casks`, `joinery`, `books`, `almanacs`, `candles`, `medicine`, `goldwork`, `lacquerware`, and `coin`.

---

## 5. Hierarchical Modern Highway Network & Ex-Ancient Transit Rules (Part B)

### 5.1 Monotonic Three-Tier Modern Highway Graph (`openworld/macro-highways.json`)

`MACRO_EAST_TUNE.buildHighwayNetwork(V)` constructs a **single connected, corridor-consolidated modern road & caravan graph** (`connected_components: 1`, routing the Yuni mountain highway sequentially through all `gate.w5..w1 -> Ranger HQ -> gate.e1 -> NE Loom / SE Slabfield` wayhouses, routing the North-Rim Great Caravan via `Ledge -> Sautgeit -> Salpita -> Shelf`, attaching the 21 new `prov.*` countryside districts via Tier 3 local spurs, collapsing parallel bypass chords, and snapping terrain-routed 5.1 `.px` polylines via `render_highway_map.py`) across all **502 active non-Lizardman settlements** (`548` undirected edges) with **strictly decreasing width and surface quality** by settlement importance:

| Road Tier | Classification | Width Range (`width_m`) | Quality Rank | Surface & Engineering | Edge Count | Node Rule |
| :---: | :--- | :---: | :---: | :--- | ---: | :--- |
| **Tier 1** | `major_trunk_highway` | **`7.5 – 9.0 m`** | `3` | Paved / metalled crown, engineered bridges, regular caravanserais | **67** | Regional capitals, cities `>= 5,000`, and strategic arcology / hoist / port hubs (`Erehwon`, `Qiblai`, `Gihon`, `Lightwall`, `Strongbow`, `Theodiga`, `Mantis`, `Jabal`, `Eidolon`, `Upper/Lower Verge`, `Locus`, `Yuni`, `Sfenops`, `Liikofi`, `Tafidda`, `Guari`, `Coyote Canyon`, `Blakhed`, `Nulab`, `Shelf`, `Ledge`) |
| **Tier 2** | `provincial_market_road` | **`4.5 – 6.0 m`** | `2` | Graded gravel roadbed, stone kerbs & culverts, market wayhouses | **89** | Market towns, monasteries, Yuni pass wayhouses, Dalab `SD2` basin towns, Kimr labyrinth trail, frontier forts, and major mine/salvage/salt works (`1,000 – 5,000` pop + key hubs, including `Darling` `2,000`, `Hullfall` `700`, `Kouldmauf`, `Chimsfod`, `Silbabruk`, `Kopafol`, `Wagonhold`, `Riceford`, `Starfall`, `Loj Nahn`, `Ostrukh`, `Umapampa`, `Kallpamarca`, `Airuna`, `Lake of the Tiers`, `Stair`, `Mount Esper`, `Strongwall`) |
| **Tier 3** | `local_spur_caravan_track` | **`2.5 – 3.5 m`** | `1` | Packed earth or wadi bed, stone cairns, oasis/well halts | **392** | Hamlets, minor villages (`< 1,000`), salvage claims, `prov.*` rural/nomad countryside districts, and oasis halts |

- **Strict Width Monotonicity:** `min(Tier 1) = 7.5 m > max(Tier 2) = 6.0 m >= min(Tier 2) = 4.5 m > max(Tier 3) = 3.5 m >= min(Tier 3) = 2.5 m`.
- **Autarky & Hidden-Hub Invariants:** **`0` commercial highways** touch any of the 23 Lizardman Coil settlements (`Basilisk`, `Tuatara`, `Komodo`, `Cataract-Foot`, `Garth-Placer`, `The Tubes`, `Iguana`, `Skink`, `Gila`, `Caiman`, `Draco`, `Narrows NE/SW Slips`, etc.) and **`0` highways** touch hidden `Hub 01` (`sodpa02bfv`).

### 5.2 Canonical Ex-Ancient Surface Highways vs. Underground `Line` Rules (`openworld/ANCIENT-ROADS.md`, `openworld/ancient-roads-draft.json`)

In strict compliance with owner worldbuilding rules for the **Rift / Catch sphere (`sphere: "rift_catch"`)**:

1. **ONLY FOUR Ex-Ancient Surface Alignments Exist in the Rift / Catch Sphere (`mode: "ex_ancient_surface"`):**
   - **`Strongbow <-> Theodiga` (`anc.surface.strongbow_theodiga`):** `condition: "partly_maintained"`, `~4.0%` grade profile, `30 m` Ancient cut/viaduct formation with `8.5 m` active refurbished roadbed (`310 km`).
   - **`East Rift Scarp -> the Pile (Loj Nahn / Cube)` (`anc.surface.theodiga_pile`):** `condition: "very_ruined"` (`["broken", "scoured", "buried"]`), `0.0 m` wheeled width (`413 km`), descending from the East Rift scarp down to the ruined Arccube on the Rift floor.
   - **`Shelf -> Chimes` (`anc.surface.shelf_chimes`):** `condition: "worn_scarp_cut"`, connecting `Shelf` (`[461, 1161]`) to `Chimes` (`[468, 1392]`, `465 km`).
   - **`Shelf -> Hub 02` (`anc.surface.shelf_hub02`):** `condition: "ruined_scarp_way"`, connecting `Shelf` (`[461, 1161]`) westward to destroyed **`Hub 02`** (`s5je984z4w` at **`px [112, 1083]`** in 5.1 canvas / `[-160, 753]` in 5.0 canvas, `715 km`).
2. **ALL OTHER Ancient Transit in the Rift / Catch Sphere is UNDERGROUND Through `the Line` (`mode: "underground_line"`):**
   - All **12** other Rift/Catch Ancient links (`Shelf -> Loj Twenny -> Ledge`, `Ledge -> Chimes`, `Chimes -> Cthonos`, `Cthonos -> The Tubes`, `The Tubes -> the Pile`, `the Pile -> Pluton`, `Shelf -> Pluton`, `Theodiga <-> Stair` dead salvaged bore, `Strongbow Station 11 <-> Stair` collapsed terminus bore, `Ruinsgate -> Bab al-Hawa 40 m vent shaft -> Stair`, `Stair -> Hub 01`, and `Hub 02 -> Shelf` deep sub-bore) are explicitly typed **`mode: "underground_line"`** (`12.0 m` precast-ring bores) — **never** surface Ancient highways.

---

## 6. Verification Suite & Exported `[G data]` Artifacts (Part C)

### 6.1 Paired Positive + Negative Verification (`core/region/tests/test-macro-east-tune-and-highways.js`)

Built on `tools/ktest.js` (`36/36` `T.ok` + paired `T.neg` fault-injection assertions), verifying:
- All 7 regions populated (`>= 6` settlements each) and negative rejection when any region is omitted;
- Equalized urban + `prov.*` rural/nomad countryside census footing across all 6 eastern/highland regions (`284,300` combined: `se_basins` `13,770`, `sedesert` `56,510`, `e_badlands` `42,020`, `east_abyss` `82,500`, `e_highlands` `68,000`, `tiers` `21,500`; `968,513` across all 7 regions) and negative rejection of pins-only skew;
- `Gihon` as `sultan_heir` domain, `Qiblai` `18,000` census + West Oilfield distillates, `Lightwall` `5,000`, `Strongbow` `7,000` (`6,660` + `40` T3 Rare Devisers + `300` Two Horns), and Theodiga/Viridian villages;
- GX placed settlements including `Solta` at `px (1168, 1124)` (`230 m` from brine) and negative rejection of the old `(1169, 1150)` pin;
- `Darling` (`kf-darling`, `2,000` pop) `63.3%` local food share (`sweet_potato` + `grain`), multi-storey Yuni Ranger HQ, `> 10 t` live grain imports, and hull `scrap`/`iron`/`tools` exports;
- `W9 Hullfall` (`sq11desertw9`, `px 1204, 901`, `700` pop) & canonical `W1..W8` desert villages (`Starfall` saltpeter + `Wagonhold` charcoal + `Riceford` grain imports -> Station hull-plate `alloy`/`scrap`/`tools`/`iron`/`arms` exports);
- All planned Lizardman (`Caiman`, `Draco`, `6,500`-pop `The Tubes`, `Narrows NE/SW Slips`, `Cataract-Foot`, `Garth-Placer`), Dalab (`Kouldmauf`, `Chimsfod`, `Silbabruk`, `Kopafol`, `Benchhold`, `Borgeit`, `Salpita`, `Sautgeit`, `Skarnpit 475`, `50/50 Shelf + Loj Tuu 7k`, `50/50 Ledge + Loj Fower 10k`, `Nulab 10k`), Fellgang (`Skalphorn`, `Kraghoul`), and Kimr (`K1..K8` + Hall ring `12k`) settlements tuned, single-counted, and registered in `openworld/SITES.json`;
- Lizardmen East & West Coils autarky (`0` roads, `0` coin across all 23 Coil settlements, including fault-injected road/highway tests into `lz.caiman`) + nomad & outlaw coverage across all 7 regions;
- 120-day live 7-region simulation (`0` problems, `SIM.ledger` balanced across all 505 nodes) and comparative-advantage net export/import signs;
- Connected monotonic 3-tier modern highway graph (with negative tests for Tier 3 > Tier 2 width inversion, Lizardman road leak, and disconnected regional capital);
- Exact Rift/Catch Ex-Ancient surface vs. `underground_line` rule in both `MACRO_EAST_TUNE` and `openworld/ancient-roads-draft.json` (with negative tests proving any stray surface Rift Ancient road fails immediately);
- NaN-free schema validation of `godot/data/sim/macro_east_trade_and_highways.json`.

### 6.2 Exported & Updated Files

- `core/region/data/xan-tune.js` — Gihon Heir's domain, Qiblai 18k Mandala + West Oilfield distillates, Lightwall 5k lenses/glass, Strongbow 7k (`devisers.strongbow` + `horns.strongbow`), Theodiga & Viridian villages.
- `core/region/data/lz-tune.js` — Opt-in `plannedSites` adding `Caiman` (`450`), `Draco` (`400`), `6,500`-pop `The Tubes`, `Narrows NE/SW Slips`, `Cataract-Foot` (`520`), and `Garth-Placer` (`450`) on the West & East Coils.
- `core/region/data/bowl-tune.js` & `core/region/data/south-join.js` — Solta north-shore relocation (`1168, 1124`, `230 m` from brine), Ruinsgate naming, opt-in `mn.estates` Resinmonger Estates, and dynamic Lizardman autarky passthrough.
- `core/region/data/se-basins-tune.js` — Region 2 (`se_basins`) & Darling (`kf-darling`) ~2/3 local food economy + Yuni Ranger HQ.
- `core/region/data/desert-badlands-tune.js` — Region 3 (`sedesert`, incl. `W9 Hullfall` & canonical `W1..W8`) & Region 4 (`e_badlands`) settlements, nomads, and outlaws.
- `core/region/data/east-abyss-yuni-tune.js` — Region 5 (`east_abyss`) Yuni Emirate (`ss0il0ejb7`), Locus Geomancers, Tabisti & Floating Reed-Lake polities.
- `core/region/data/tiers-tune.js` — Region 7 (`tiers`) Coyote Kingdom / Tierhound staircase economy & 898 km Hounds' Road.
- `core/region/data/macro-east-join.js` — Unified 7-region join (incl. planned Dalab `SD2`/`ND3`/`SD1` towns, 50/50 `Shelf`/`Ledge`, `Nulab 10k`, Fellgang `Skalphorn`/`Kraghoul`, and Kimr `K1..K8`), highway synthesizer, Ex-Ancient/Line validator, comparative-advantage analyzer, and Godot exporter.
- `core/region/tests/test-macro-east-tune-and-highways.js` — Paired positive + negative verification suite (`34/34`).
- `openworld/SITES.json`, `openworld/ANCIENT-ROADS.md`, `openworld/ancient-roads-draft.json`, `openworld/macro-highways.json` — Registered sites plus terrain-routed Ex-Ancient/Line and 3-tier highway specifications.
- `godot/data/sim/south_integration_sim.json` & `godot/data/sim/macro_east_trade_and_highways.json` — Clean NaN-free `[G data]` simulation & highway payloads for Godot.
