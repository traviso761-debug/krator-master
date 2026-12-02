# Umapampa — High-Puna Sanctuary, Jimjamite Quarter & Regional Astrology Center (plan)

Status: **Proposed settlement & regional site blueprint (2026-12-02)** for **Umapampa** (`id: sguariumapa1`, `px = 1104, 828`), seat of Tiguantin's `T2` *Hatun Puna* province (**`~1,100` permanent inhabitants**: `~900` Guari herders, wardens, and wool/wormwick factors plus a **`~180–220`-resident highland-adapted Jimjamite Quarter**), **`12` seasonal puna camps** outward on the crest, and a **`+450–900` seasonal astrological pilgrimage & market** serving the **Empire of Iziz and Eastern Desert (Dasri / Eastern Abyss / Yuni) sphere**.

Though far smaller in ceremony and stall volume than Jimjam's coastal-trough metropolis (`+8,500–15,000`), Umapampa is the **eastern plateau's premier astrological center**, anchored by the **full moon-aligned Ancient Megalith stone circle** above the town and distinguished across Tiguantin by honoring **the Double Bright** (*Ḍabal Biraiṭṭu* / *Iru-Veḷi*, Guari *Iskay K'anchay*) rather than Guari's grim blood-sacrifice Double Dark.

Sources: `LORE.md` §4 & §6.14 (`The lunar-aligned Megaliths`, `The ranks of the sky`, `The Wanderer`), `kits/guari/PLAN.md` (§2–§7), `biomes/ehighlands/PLAN-PLATEAU.md` (§2, §3, §7), `core/simulation/PROPOSAL-GUARI-TALOVOLCI.md` (§1.3–§1.4), `core/simulation/PLAN-PILGRIMS.md`, `settlements/guari/PLAN.md`, `settlements/tiguantin-viejo/PLAN.md`, `settlements/airuna/PLAN.md`, and `settlements/jimjam/PLAN.md`.

---

## 1. The Sacred Calendar: Why Umapampa Honors the Double Bright (Not the Double Dark)

- **Why not Guari's Double Dark (*Iskay Tuta*):** Across most of Tiguantin — and above all on the great painted huaca at Guari (`kits/guari/PLAN.md` §3) — every `91st` day (*Van Sanḍē*, **the Double Dark**, Day 1 of the Count, when both counting moons stand new and cross the Gas Giant together) is grim and fearful: bound losers of the quarterly bench duels are sacrificed on the platform, their blood given in royal kaolin goblets to the owl-warrior bench-lords, while the fourth Double Dark climbs north to the Apu's bare stone shrine at `6,552 m`. In Guari theology the Double Dark feeds a volcanic mountain god that takes life as often as it gives silver.
- **Umapampa's Date — *The Double Bright* (`Day 46/47` of the 91-day Count):** At the exact **`45.5`-day orbital antipode** of the Double Dark, both counting moons — **the Week** (`6.87 d`, showing its snow-bright trailing hemisphere) and **the Thirteen** (`12.55 d`, full rust-ochre disc with dark tar seas) — reach **simultaneous full illumination** (*Ḍabal Biraiṭṭu* / *Iru-Veḷi* "Two Lights" in Jamṭōkku; ***Iskay K'anchay*** in Guari; often glossed as *Izani Biduā-Luz / *Iskay K'anchay*** along the Talia road). Every `91` days (`Day 46–47` of the *Kaunṭu*), two forces coincide at Umapampa:
  1. **The Lunar Megalith Circle at Full Power (`lunar_phase = 1.0`):** Because Umapampa's Ancient stone circle tracks the lunar cycle directly (`godot/krator/kmegalith.gd`, `lunar_aligned = true`), it sits dark and quiet on Guari's Double Dark and blazes at peak cyan-silver luminescence all night through **the Double Bright** — interpreted by Jimjamite day-keepers as proof that the Ancients weighted the Bright half of the Count as strongly as the Dark.
  2. **A Bloodless, Feast-Open Meridian Feast:** Unlike the Double Dark's kiln lockouts, lamp dimmings, and blood offerings at Guari, Umapampa keeps **the Double Bright** as a joyful nocturnal vigil, lantern-lighting, almanac-casting, and wool/spice/salt-fair festival. Alcohol remains strictly prohibited per Tiguantin Ruling #71 (`kits/guari/PLAN.md` §1); vigils drink steaming honeyed **`wormwick` and saffron-spiced grain infusion** instead of spirits.
- **Annual Peaks — *The High Bright* (*Periya-Veḷi*):** Four Double Brights fall each `365`-day year (`Days 46, 137, 228, 319` relative to a Round opening on Day 1 Double Dark, drifting `+1` day/year across the 91-year Round). The peak regional pilgrimage — **the High Bright** — is whichever Double Bright falls during the **frost-mild pass season** or within `±15` days of **Crown's** `434`-day opposition (`+750–900` visitors; off-season winter Brights draw `+450–600`).
- **Quiet Observance of Jimjam's Taboos:** Umapampa's Jimjamite Quarter does *not* break orthodoxy. When the grim **Double Dark** falls (`Day 1`), Jimjamite households bolt their limewashed shutters, damp their copper braziers, and hold a quiet fast behind closed doors while Guari's highland drums carry up from the southern passes; on **Day Outside** (`Day 365`), zero contracts or almanac tallies are sealed in the Quarter.
- **High-Puna Crystal Seeing (`+3,751 m`, `0.99 atm`):** Where Jimjam's metropolis swelters in dense `1.51 atm` humid monsoon haze (`LORE.md` §6.14), Umapampa's thin, dry puna air makes faint optical sightings effortless:
  - Apprentices make the plateau journey to split **`Cinder` from `Rust`** during *Rust*'s `251`-day closes (faster and cleaner here than from lakeside docks).
  - Sightlines north-east toward the Gas Giant ring-line and horizon pylons track **`Veil`'s `±50°` swings** and **the Wanderer / Frost** perturbation windows sought by both Talia's University and Longsong's History Monks posted at Tiguantin Viejo.

---

## 2. Site Survey & Regional Geography (`sguariumapa1`, `px = 1104, 828`)

Sampled against `biomes/ehighlands/PLAN-PLATEAU.md` and `core/simulation/PROPOSAL-GUARI-TALOVOLCI.md` (`T2` *Hatun Puna*, median crest elevation `+3,942 m`, town seat **`+3,751 m`**, `~0.99 atm`, `Dfb`, `~345 mm/yr`, mean `+4 °C`):

| Neighbor / Landmark | 5.1 px | Bearing & Chord Distance | Role for Umapampa |
|---|---|---|---|
| **Kallpamarca** | `1097, 832` | `16 km` WSW | Northern Bench (*Hanan Tiguantin*) seat; terrace grain (*frostoat*, *chuno*) and `ragbark` beam supplier along the western puna rim. |
| **The Apu's Pasture border** | `y ~ 802` | `~52 km` N | Sacred unclaimed `> 4,100 m` wilderness dome; Umapampa's north gate holds the licensed warden & boundary cairns (`PLAN-PLATEAU.md` §3). |
| **Tiguantin Viejo** | `1093, 860` | `68 km` SSW | Cloud-forest terrace town over `tube_lesser_06`; History Monk chapter-camp relays scholars & vault surveys north up the rim trail to Umapampa. |
| **Lesser Throne vent** | `1130, 854` | `74 km` SE | Active sulfur fumarole crest & seasonal sulfur-camp spur. |
| **The Apu's white-clay pits** | `1139, 858` | `92 km` ESE | Sacred summer-dug kaolin source for royal Tiguantin ware. |
| **Chakipunku** | `1170, 867` | `153 km` ESE | Tiguantin's eastern salt-fair oasis (`2,364 m`); direct caravan feeder bringing **Dasri** nomad pan-salt, hides, dates, and Yuni/Abyssal eastern trade up onto the plateau. |
| **Guari** | `1095, 911` | `167 km` S | Capital of the Four Benches; seat of the Curaca and Double Dark sacrifice (`T1`). |
| **Talia** | `1073, 939` | `231 km` SSW | Izani prefectural entrepôt & University (`45,000` pop); channels Iziz/Port Tobin/Porta Marr pilgrims, optical brass, rag-paper, and fine wool buyers uphill. |
| **Jimjam** | `745, 546` | `913 km` NW | Distant Raja's metropolis; sends circuit *kaunṭavan*, saffron/muslin bales, and orthodox almanac disputes via Talia's caravan spine. |

### Topographic Site Frame (`tools/bake_ground.py`)
- **Wind-Sheltered Basin:** Set inside a glaciated carbonate/ignimbrite swale ringed on west and north-east by megabreccia slump ridges shielding dwellings from winter crest gales.
- **Hydrology:** No permanent river crosses the high crest; bofedal seepage springs from fractured carbonate shelves feed two stone-lined cisternal pools (**Mirror Tank** beside the Lunar Sanctuary and the town spring-trough) used for watering llamas and casting lunar reflections.
- **Lunar Megalith Ridge (`~280 m` NE of plaza):** A natural drystone terrace shelf slightly elevated above town chimneys, giving unobstructed eastern/northeastern horizon views toward the **Gas Giant's ring-line** (`Companion`, `Day`, `Two-Day`, `Week`, `Thirteen`) and the southern `±50°` `Veil` azimuths.
- **Southern Bright-Fair Maidan (`~180 m` SE):** Gentle dry gravel-and-ichu flat astride the fork joining the southbound **Talia / Guari highway** to the eastbound **Chakipunku / Dasri descent**.

---

## 3. Town Districts, Highland-Adapted Jimjamite Architecture & Governance (`~1,100` Permanent)

Umapampa operates under a special **Chartered Puna Privilege** granted by the Curaca of Guari (`T2` bench-lord of *Hatun Puna*): in return for **beacon-keeping the Pasture boundary**, licensing the `12` seasonal *wormwick* / cushion-wool / sulfur camps, and taxing eastern bright-fair merchants in **silver, salt, and turquoise** rather than draining upland terraces, the Curaca permits an autonomous **Jimjamite Quarter** inside the town.

| Quarter / Precinct | Where | Permanent Pop / Scale | Architectural Fabric & Signature Features |
|---|---|---|---|
| **1. Guari Core & Expedition Yard** | West & south-west half of the basin | **`~880–920`** | Batters of carbonate drystone & outland-tuff (`gu_arch.gd`), low `ragbark`-raftered `ichu`-thatch gable houses with carved owl-club finials, sunken llama corrals, `chuno`-drying slabs, **`Hatun Puna` sub-bench hall**, **`12` round `qollqa` storehouses** (wool bales, sealed stone honey jars, *wormwick* crates), and the north-road **Pasture Warden gatehouse**. |
| **2. The Jimjamite Quarter (*Umapampa-Pēṭṭai*)** | North-east arc between the Plaza & Lunar Ridge | **`~180–220`** (`~35` compounds & halls) | **Zero clay brick** (Tiguantin has no kiln clay or hot `1.51 atm` fuel for brickworks). Instead, Jimjamite builders & Guari masons forged a **highland fusion idiom**: thick battered Guari drystone cores thickly **lime-plastered in alternating terracotta-red and sulfur-yellow horizontal bands** (`#B85338` iron/cochineal-ochre + `#D4A856` fumarole-sulfur wash) with bright white **gypsum/lime string courses**, deeply recessed **timber *jali* wind-shutters** packed against sleet, steep pitched roofs crowned by **sheet-copper & gilded-copper miniature onion cupolas** and **painted timber wind-screen *chhatri* turrets**, and carved stone **Three-Wheel medallions** over lintels. Houses two courtyard *dharmashala* hostels, brass-smiths making astrolabe/Companion-hour dials, saffron/silk factors, and **warm stone-stove tea-houses** serving bright *wormwick*-saffron broth (zero alcohol). |
| **3. Lunar Megalith Sanctuary & Horizon Observatory Terrace** | `~280 m` NE crest overlooking town | Civic / sacred landmark (`~20` resident attendants) | **Full moon-aligned Ancient Megalith stone circle** (`kmegalith.gd`, `lunar_aligned = true`), ringed by a low drystone precinct wall with eastern entry pylons aligned to the Gas Giant ring plane, brass & granite **Companion 13-hour gnomon plinths**, **`Veil` `±50°` sightline cairns**, a sunken basalt **Moon-Mirror Basin**, a **Bright-Fair Vigil Hall** (lime-banded drystone colonnade with copper cupola), and the **Historians' Watch-Cell** housing `2–3` rotating History Monks dispatched uphill from Tiguantin Viejo. |
| **4. Eastern Almanac Press & Courtyard Library** | Boundary where the Guari Plaza meets the Quarter | Part of Jimjamite Quarter | Prints polyglot **Eastern Highlands Almanacs** binding Jamṭōkku lunar tables alongside **Izani**, **Qori khipu**, and **Dasri caravan** calendrical glosses onto pressed `ragbark`-fiber slips, fine incised **West-Face gourds**, and imported **Talian rag-paper** — the standard ephemeris sold at Talia, Chakipunku, and Shade. |
| **5. Bright-Fair Grounds & Caravan Maidan** | SE road fork outside the built lanes | Permanent piers + seasonal `core/camp` (`+350–700` camp capacity) | Permanent drystone stall plinths and livestock watering troughs standing mostly quiet in mid-quarter, bursting into striped saffron/turquoise Jimjamite awnings, **black goat-hair Dasri tents**, and llama/camel baggage lines during every Double Bright. |

### The Day-Keeper Schools at Umapampa
Far from the Raja's court oversight, Umapampa's Jimjamite Quarter leans strongly heterodox:
- **Stronghold of the *Hidden Hand* and *Outside* Schools:** Because clear puna skies make Republican-predicted **Wanderer** coordinates verifiable to sharp-eyed observers (and nearby History Monks carry **Order** astronomical logs), the conservative **Eye School** has almost no foothold here. Instead, local *kaunṭavan* openly debate **Horizon Almanac revisions** with visiting **Talian University scholars** and **Locus Geomancers**.
- **Covert Sanctuary for the *Eighty-One* Heresy:** Dissidents who believe Frost and the Wanderer's `81`-year cycle outweighs the `91`-year Round keep an openly smoky copper **Second Hearth** in the Quarter's north courtyard without breaking Jimjamite municipal law inside Tiguantin territory — drawing pilgrims and quiet patrons even from Jimjam itself.

---

## 4. Regional Pilgrimage & The Eastern Bright-Market (`PLAN-PILGRIMS.md`)

Umapampa's Double Bright pilgrimage (`+450–900` transient arrivals per `91`-day cycle, concentrated in the mild-pass **High Bright**) is roughly **one-fifteenth the size of Jimjam's Great Pilgrim's Market**, yet carries outsized strategic weight across the **Iziz and Eastern Desert sphere** where crossing the Inner Wall or northern crater to Jimjam proper takes months.

### 4.1 Five Regional Pilgrim & Caravan Streams (`77-sim-6p-pilgrims.js`)

| Stream | Origin & Sphere | Share of Influx | Lodging / Camp | What They Bring & Buy at the Bright-Market |
|---|---|---|---|---|
| **1. Izani & Talian Scholars, Factors & Sun-Astrologers** | **Talia** (`231 km` SSW), **Iziz**, **Eidolon / Porta Marr** (`Iziz` sphere) | `~35%` (`160–315`) | Upper *dharmashala* hostel & Factor compound | Bring **Talian brass sighting quadrants, rag-paper, optical crystal lenses, glazed pottery, and Izani coin (*Talents*)**; buy **polyglot almanacs, *wormwick* tonic, cochineal cloth, high-grade turquoise, and Tiguantin silver/relics**. |
| **2. Dasri Desert Caravans & Star-Guides** | **Chakipunku** (`153 km` ESE), **Shade**, Eastern Desert clans (`Nomad Country`) | `~30%` (`135–270`) | SE Maidan black goat-hair tents (`core/camp`) | Bring **desert pan-salt, dried dates, Yemen-style frankincense/resins, camel leathers, and Yuni glass beads**; buy **`frostoat` / `chuno` provisions, iron crampons/tools, thick `cushion-wool` winter blankets, and desert-season caravan almanacs** (timing waterholes cleanly by Week/Thirteen phases). |
| **3. Eastern Abyssal Savants, Geomancers & Yuni Agents** | **Locus**, **Yuni Cloisters**, Eastern Abyss (`Abyssal / Geomancer` sphere) | `~15%` (`70–135`) | Jimjamite Quarter courtyard rooms | Arrive up the eastern oasis trail through Chakipunku (`Yuni`'s historic cultural bridge); bring **Geomancer mineral oil lamps (cold-weather stove oil), drill-core rock charts, and brass gnomon parts** to compare sky tables against Umapampa's clear high-puna sightings and Ancient Megaliths. |
| **4. Tiguantin Herders & Hill Talei Sky-Seekers** | **Guari**, **Kallpamarca**, **Viejo**, **Airuna / Nurzkeita** (`ehighlands`) | `~15%` (`70–135`) | Guari kin *canchas* & Maidan hearth camps | Deliver **freshly sheared cushion-wool, spring *wormwick*, fumarole sulfur, and smuggled Hill Talei iron blades**; even **Ausari / Hill Talei** caravaneers (`Nurzkeita` <-> `Guari` night road) quietly attend, drawn by the Megalith circle so close to their own megalithic traditions. |
| **5. Jimjamite Circuit *Kaunṭavan* & Apprentice Observers** | **Jimjam** (`913 km` NW via `Talia`) | `~5%` (`25–45`) | Quarter Press & Sanctuary Cloister | Bring **official Jimjam almanac blocks, yellow/saffron muslin vestments, lacquer astrolabe discs, and *Hundred-Day* dispute letters**; apprentices come specifically for the **puna `Rust`/`Cinder` eyesight trial**. |

### 4.2 Causal Market Mechanics & Liturgical Windows (`core/simulation`)
- **`77-sim-6-season.js` (`cycles`):**
  - `double-bright`: `periodD = 91`, `phase0 = 45.5` (peak `lunar_phase` luminescence on the Megalith circle, Night-Vigil lantern circuit on, Bright-Market open at full tariff).
  - `double-dark`: `periodD = 91`, `phase0 = 0.0` (Jimjamite Quarter closes workshops & shutters lamps `lamps = 0.15`; Megalith circle dark; Guari Warden gate tallies southbound sacrifice processions to Guari).
  - `day-outside`: annual `Day 365` contract freeze inside `umapampa_jimjam_quarter`.
- **`77-sim-6p-pilgrims.js` (`SIM.pilgrimMarket`):**
  - Unlike Jimjam's metropolis market, Umapampa's **Eastern Bright-Market** focuses on **celestial instruments, desert/highland survival staples, and cross-sphere curiosities** rather than deep NW coastal/Tethyan reagents.
  - **Causally stocked pools:** If Dasri bandits cut the Chakipunku road, pan-salt, camel-leather, and Geomancer stove-oil lots vanish from Umapampa's stalls (`Esper` bandit-parity hook); if Izani-Talian politics close the southern pass, Talian lenses, rag-paper, and silk almanac bindings dry up immediately.

---

## 5. Core Adoption & Godot-Native Build Roadmap (`U1–U4`)

Following `godot/CLAUDE.md`, `settlements/guari/PLAN.md`, and `settlements/tiguantin-viejo/PLAN.md`: **pure data bake + Godot-native procedural geometry** (zero HTML port, zero `ConcavePolygonShape3D` trimesh, zero English `Label3D`, zero hand-rolled PRNG).

| Layer | Reused / Shared Module | Umapampa Implementation |
|---|---|---|
| **Terrain Bake** | `settlements/guari/tools/bake_ground.py` | Thin wrapper `settlements/umapampa/tools/bake_ground.py` at `(1104.0, 828.0)`, `datum = (3400.0, 4200.0)`, `ZONE_R = 650.0 m`, `lakes = True` (cisternal bofedal hollow), `--check` freshness gate -> `godot/data/umapampa/`. |
| **Godot Scene & Ground** | `godot/guari.gd` / `esper/es_ground.gd` | `godot/umapampa.tscn` + `godot/umapampa.gd` (`extends "res://guari.gd"`), mounting `ehighlands` far terrain, snow-rimmed high puna climate mode (`gu_puna.gd`), and `clouddeck.gd` below the plateau rim. |
| **Lunar Megalith Circle** | `godot/krator/kmegalith.gd` + `kmegalith.gdshader` | Fixed hero placement on the NE Sanctuary Ridge (`formation = "circle"`, `lunar_aligned = true`, synchronized strictly to `sky` / `ktide.gd` phase so `lunar_phase` peaks on Day 46/47 Double Bright and blacks out on Day 1 Double Dark). |
| **Architecture & Kits** | `godot/krator/kbuild.gd` + `godot/guari/gu_arch.gd` + `gu_materials.gd` | Reuses Guari builders (`cancha`, `hall`, `qollqa`, `shrine`, `terraces`) in western/central blocks, plus compact **highland-Jimjamite builders** on `KBuild` (`jj_puna_house`, `jj_press_hall`, `jj_dharmashala`, `jj_hearth_tea`) textured with red/yellow lime-banded plaster, timber `jali` shutters, and sheet-copper cupolas (`zero` trimesh, volumetric colliders only). |
| **Town Layout & Villages** | `core/city` (`KCITY`) + `core/hamlet` (`21-hamlet-guari.js`) + `core/camp` + `core/world/42-world-roads.js` | `settlements/umapampa/src/40-um-town.js` -> `bake_umapampa.js` -> `godot/data/umapampa/umapampa-laid.json`; separates Guari Core, NE **Jimjamite Quarter**, NE **Sanctuary Ridge**, and SE **Bright-Fair Maidan** (`KCAMP` striped tents pitching cleanly during `double-bright`); `ROADS` south toward Kallpamarca/Guari, ESE to Chakipunku, and north toward Pasture boundary. |
| **In-World Writing** | `godot/krator/kscript_plaques.gd` | Multi-script carved plaques & painted wooden lintels (`Qori` khipu cords on Guari halls; rounded **Jamṭōkku** three-wheel glyphs on Quarter presses/hostels; zero English). |
| **Tests & Inspection** | `godot/tests/umapampa_test.gd` | Verifies `1,100` census envelope, `kmegalith` `lunar_aligned` phase parity at Double Bright vs. Double Dark, zero overlap, zero `ConcavePolygonShape3D`, zero `Label3D`, walker path from SE Bright-Fair Maidan through Jimjamite Quarter up to Lunar Sanctuary Ridge, plus GPU Vulkan POI verification via `tools/harness.py`. |

### Stages
1. **`U1` — High-Puna Ground & Lunar Megalith Sanctuary:** Ground bake at `(1104, 828)`, scene inheritance from `guari.gd`, NE Sanctuary Ridge terrace, Horizon pylons, and the moon-aligned `kmegalith` stone circle.
2. **`U2` — Town Core, Jimjamite Quarter & Bright-Fair Maidan:** `core/city` layout (~1,100 permanent population), Guari *canchas* & `qollqa`s, highland-adapted banded-lime/copper-cupola Quarter + Eastern Almanac Press, Historians' Watch-Cell, and SE Bright-Fair pier rows.
3. **`U3` — Puna Roads, `18` Hamlets & `12` Seasonal Camps:** Grade-routed links toward Kallpamarca/Guari, Chakipunku (Dasri ascent), and the northern **Apu's Pasture** boundary cairns + seasonal shearing/*wormwick*/sulfur camps.
4. **`U4` — Seasonal Sim, *Double Bright* Observances & Bright-Market:** `77-sim-6-season.js` (`double-bright`, `double-dark`, `day-outside`), `5` regional pilgrim streams (`+450–900` dynamic Maidan camps), and causal `SIM.pilgrimMarket` ledger closure (`0.00` residual).

---

## 6. Political Tensions & Playable Quest Hooks

1. **The Curaca's Charter vs. the Owl-Warrior Priests:** Guari's conservative bench-priests view Umapampa's bloodless Double Bright festival and Jimjamite *kaunṭavan* as an effete lowland distraction from feeding the Lesser Throne. A bad harvest or eruption tremor puts pressure on Guari to revoke the Quarter's tax charter unless silver and pan-salt revenues keep flowing south.
2. **The High-Puna Cinder Trial:** An apprentice day-keeper sent by one of Jimjam's rival schools needs protection/witnessing at the Lunar Ridge during *Rust*'s `251`-day pass — complicated by a rival envoy tampering with sightings or smuggling unauthorized brass optics north past Talian customs.
3. **Across the Pasture Line (`PLAN-PLATEAU.md` §3):** Pilgrims or unlicensed harvesters chasing a stray observation horizon step across the Apu's Pasture boundary north of town, risking open feud with the Guari Wardens.
4. **The Long Count Audit:** History Monks from Tiguantin Viejo (`tube_lesser_06`), Locus Geomancers carrying Ancient latitude notes, and Umapampa's *Outside* / *Eighty-One* day-keepers compare the **Lunar Megalith Circle's exact phase locks** against pre-Cataclysm records to test whether the Ancients kept Jimjam's Long Count — giving players a back-door highland lead into Jimjam's **Raja's Eye** crisis.

---

## 7. Proposals & Open Questions for the Owner

1. **Double Bright Naming:** **Double Bright** (*Iru-Veḷi* / *Ḍabal Biraiṭṭu*, Guari *Iskay K'anchay*) on **Day 46/47** sits at the exact `45.5`-day antipode of the Double Dark when both counting moons stand full together. *Alternative:* Honor a different celestial alignment instead (e.g., **Crown's 434-day opposition**, **Equinox**, or **Companion's nocturnal transit**) if you'd prefer an even sharper calendar break from the dual-moon cycle.
2. **Jimjamite Quarter Name & Size:** Proposed **`Umapampa-Pēṭṭai`** (*~180–220* residents inside `~1,100` total, so Guari highlanders remain `~82%` majority). Adjustable up or down.
3. **Highland Fusion Aesthetic:** Battered drystone cores under **red-ochre & fumarole-yellow banded limewash + sheet-copper cupolas** (avoiding imported/impossible `kiln-clay` brick on a treeless `3,751 m` puna). Confirmed vs. importing literal Talian/Jimjam brick trims?
4. **Eighty-One Heresy Tolerance:** Proposed that Umapampa quietly tolerates a **Second Hearth** of the Eighty-One heresy in its Quarter's north courtyard since it sits outside the Raja's jurisdiction.
