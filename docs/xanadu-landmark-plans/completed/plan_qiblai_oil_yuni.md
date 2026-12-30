# Geomancer Oil Concession (`LC-06`) & Yuni Trade Mission near Qiblai — Revamp Plan
### *The Black Bench & The Yellow Cloister* (`godot/qiblai_concession.tscn` + Open-World West Bench Overhaul)

A dual-culture walkable landmark precinct and open-world overhaul for **Qiblai's West Bench**, uniting the **Geomancers' Oil Concession (`LC-06`)**, **Yuni's Trade Mission (`yuni.mission`)**, and the **Prismarchy Tithe Gate-Temple & Power Station** into one dramatic, playable frontier — while fixing every collision, floating-lot, and missing-interior defect currently afflicting `OilfieldAndMission` in `godot/xanadu_open.tscn`.

> **Ironclad Canon Locks:**
> 1. **No Order of Historians Chapterhouse here** (owner 2026-12-07, `89zr-qc-oil-site.js:33-34`): the History Monks already hold Qiblai's Spoke 1 Saffron Great Monastery inside the mandala; only the **Geomancer Chapterhouse** stands on the oilfield, while a Saffron History Monk visits strictly to audit the monastery's `1/8th` share of the Prismarchy's oil tithe.
> 2. **Geomancers & Yuni Merchants' Guild (*Aʿyān*) are fellow Yuni countrymen** (`LORE.md:512`, `catch-tune.js:93-99`): while they keep separate budgets, yards, and commercial portfolios (crude/drilling vs. general trade & civic dynamos), they share a homeland, language, tea-houses, bathhouse-infirmary, and mutual Catch caravan defense — more pragmatic countrymen with occasional polite business friction than bitter enemies.
> 3. **Semi-mystical ley-line mineral diviners** (`GEOMANCER-SCOPE.md:18`): Geomancers are NOT plain industrial roughnecks — they combine pre-Cataclysm **`Starfish` carbide rotary drill-strings** and `fireclay` cracking retorts with basalt ley-line gnomons, rock-strata tables, and eerie subterranean finds (including the self-healing `311 → 315 g` bore-stone from `origin/longsong_wip:ls_books_world.gd`).

---

## 1. Exact Open-World Coordinates & Mandatory Defect Fixes

### 1.1 Open-World Qiblai West Bench Coordinates (`godot/data/lower-lake-survey/qiblai-laid.json`, `xa_qiblai_mount.gd`)
- **Qiblai Mounted Frame (1:20 Drawn Sphere):** `origin_sphere = [-228240.0, -54940.0]`, `rot_rad = 0.0`, `datum_m = -780.48 m` (Lake Qiblai level), climate **Af** (`30 °C`, `990 mm`, **`2.02 atm`**, hyperbaric humid lowland).
- **Why West Bench (`x ∈ [-1190, -840], z ∈ [-380, +380]`):** On the drawn sphere, the SE bench climbs steeply to `+146.3 m`, whereas the **West Bench outside Qiblai's West Gate (`OUTER_BASE = +24.0 m`)** sits cleanly at `+14.0 .. +29.0 m` (`-766.5 .. -751.5 m` abs).
- **Standalone Grand-Interior Scene (`godot/qiblai_concession.tscn`):** Anchors its compact walkable core (`180 m × 220 m`, `local x ∈ [-90, +90], z ∈ [-110, +110]`, `local y = 0.0` = Qiblai `+18.2 m`) at Qiblai local **`(-1010.0, +18.2, -55.0)`**, while the outer ring of 12 nodding pumpjacks and the Workers' Stilt Village frame the horizon in the open-world mount!

### 1.2 Eight Existing Defects in `xa_qiblai_mount.gd` / `lay_town.js` Fixed First (Phase 0 Engineering Gate)
Direct audit of `qiblai-laid.json`, `qiblai-cut-ground.bin`, and `xa_qiblai_mount.gd` surfaced severe live bugs that must be cured before/during the revamp:
1. **8 Hard Lot Collisions (`lay_town.js:545-570`):**
   - `oil:well0..5` (`z = -277..-221`) currently sit **inside Yuni's Mission pad**, with `oil:well5` colliding directly into `oil:mission_bell` (`8.0 × 6.36 m` overlap!). **Fix:** Relocate `oil:well0..5` to the dedicated **West/SW Drilling Apron (`x ∈ [-1185, -1125], z ∈ [-85, +125]`)**, giving Yuni's Mission a clean, oil-free `210 × 175 m` northern terrace!
   - `oil:well6..8` (`z = +233..+238`) collide directly with Row 2 of the Workers' Village (`z = +229.5..+231.5`, up to `11.0 × 9.1 m` overlap!). **Fix:** Push south pumpjacks south of `z = +270` behind a `25 m` earthen fire-berm separating them from the stilt houses (`z = +155..+225`).
   - Yard collisions (`tank_80_-44` ↔ `fuel_station`, `wh_-52` ↔ `wh_-14`, overlapping tank rims): **Fix:** Enforce `>= 32 m` tank pitch and `>= 30 m` warehouse pitch on the `260 × 230 m` central pad.
2. **Severe Cut-Mask Floating/Buried Lots (`xa_qiblai_mount.gd:152-163`):**
   - `dz_oil` currently stops at `z ∈ [-140, +240]` (ignoring Yuni's Mission `z ∈ [-320, -140]` and south wells `z = +286`), and `edge` tapers starting at `ghalf - 120 = 1080 m` (slicing right through `x = -1130..-1080`!), leaving `oil:well0` **`+26.42 m` floating**, `oil:well3` **`+16.50 m` floating**, `oil:mission_school` **`+1.46 m` floating**, and `oil:well6` **`-3.32 m` buried**!
   - **Fix:** Extend `dz_oil` to `z ∈ [-350, +330]`, push the west edge taper to `ghalf - 30` (or widen cut grid to `1320 m`), expand flora clearing from `r = 340 m` to `r = 400 m`, and tighten `xanadu_qiblai_mount_test.gd:230` to assert `abs(lot_y - region.height_at(x, z)) <= 0.35 m`!
3. **Misplaced Council Generator (`oil:council_gen` at `(110, +86.62, 919)`):** Sits stranded on a steep `+86.6 m` south hill. **Fix:** Relocate `oil:council_gen` to the flat **West Gate Power & Tithe Apron** (`x = -868, z = +34, y = +24.0 m`) right beside the Tithe House (`-865, -24`) so timber power poles & catenary sag wires run visually from the generator straight through Qiblai's West Gate!
4. **Missing Walkable Interiors, Animations, Vehicles & Treaty:** Replace static `OilfieldColliders` boxes with walkable interior zones (`kits/interiors/sets/locus.js`, `sets/yuni-town.js`, and bespoke hero zones below), animate all nodding pumpjacks (`locus_pumpjack_walking_beam_rig`), place `res_oil` seeps + `geo_dune_buggy` + `locus_naphtha_tank_wagon` + `yuni_qiblai_geomancer_trailside_kit`, add a `Qiblai · Oilfield & Yuni Mission` POI in `xanadu_open.gd`, and register the **`LC-06` `trade_charter` treaty** between `qiblai_prismarchy` and `yuni_geomancers` in `godot/krator/sim/ksim_world_polities.gd`!

---

## 2. The Grand-Interiors Brief (10-Point Architectural Worksheet)

1. **One-Sentence Thesis:**
   > *The Black Bench & The Yellow Cloister stages a living duel of two foreign empires on Qiblai's humid doorstep — hot iron, bubbling pitch, and occult basalt strata on the Geomancers' side; cool parabolic trencadís shade, humming qanat water, and stencilled diplomacy on Yuni's side; and Qiblai's saffron-and-gilt Tithe Gate taxing every drop between them.*

2. **Idea of Movement (One Line a Child Could Draw):**
   > **Follow the black pipe out of Qiblai's golden gate, split left into fire and earth, cross the wall into cool mosaic water, and climb the bell tower to see both empires at once.** Enter from Qiblai's **West Gate Tithe & Generator Apron** (`+4.0 m`), descend along the overhead crude pipeline and humming power lines onto the **Boundary Road** (`0.0 m`), loop south through the fiery **Cracking Still-House**, the hushed **Geomancer Ley-Line Chapterhouse**, and the pressurized **Blowout Cellar** (`-3.8 m`), then cross the boundary wall north into Yuni's cool sunken **Parabolic Trencadís Cloister** (`-2.4 m`), **Convocation School & Tadelakt Bathhouse**, and spiral up the **22 m Sankoré-Gaudí Bell Tower** (`+18.0 m`) overlooking the nodding wells and Qiblai's distant Rainbow Temple!

3. **Served & Serving Networks:**
   - **Served (Diplomatic / Commercial):** Tithe Gate-Temple, Tank-Wagon Transshipment Yard, Boundary Road Fuel Kiosk, Geomancer Chapterhouse Rotunda, Yuni Parabolic Gatehouse, *Aʿyān* Bourse Courtyard, Convocation School, and Public Bathhouse-Infirmary.
   - **Serving (Industrial / Intelligence):** Refinery Catwalks & Fireclay Furnace Pit, Sub-Surface Blowout & Core-Shed Cellar (`-3.8 m`), Drillers' Tin-Cup Canteen, Council Generator Switchgear Loft, Qanat Mother-Well Cistern Tunnel, and the Yuni Legate's upper **Vault-Dimming Telemetry Study** inside the Bell Tower. They cross visibly at the **glass-walled Metering Gallery** inside the Tithe House, the **overhead Pipeline Expansion Loop** bridging the road, and the **Bathhouse Steam-Heat Exchanger** secretly tapping waste heat from the Geomancer boundary trench!

4. **Three Layers of Time:**
   - **Pre-Cataclysm Sub-Surface:** The deep sub-salt petroleum dome and anomalous **self-healing living grout stratum** (`150 m` down) — plus the salvaged pre-Cataclysm **`Starfish` carbide rotary drill-strings** and **Ancient Dynamo Core** inside the Council Generator.
   - **Early Concession Charter (`LC-06`):** Battered Qiblai sandstone Tithe Gate-Temple, weathered `Locus_WildcatLeaseBoundaryObelisk` topped with a spent 5-cone drill bit, and the first stilt-houses on the red-clay bench.
   - **Living Present (Electrified Rivalry):** Freshly strung overhead timber power poles & glowing arc-sconces feeding Qiblai's avenues, gleaming yellow-ochre nodding pumpjacks, gaudy new Yuni *trencadís* mosaic benches & UNIV. Gate-Capital stencils (`"SURVEY & OIL"`, `"GDAI, MAI"`), and quiet espionage over whether Yuni's Grand Vault is dying (`1% → 2% → 3%` per decade) and what lies at the bottom of Borehole #47!

5. **Visual & Cultural Laws (Three Distinct Registers Kept Strictly Apart!):**
   - **Geomancer Register (South of Boundary Road):** Basalt, rust-patinated steel, oiled corrugated iron, refractory `fireclay` brick, brass pressure dials, earth-brown discs with **brass flame emblems**, and **hyperbaric damped amber-and-kerosene lamps**. Never mosaic, never playful.
   - **Yuni Register (North of Boundary Road):** Warm Sahelian mud-plaster (`adobe`/`paintbw` feathered black-white-red earth), Djenné *toron* timber spines, and **Gaudí parabolic arches + jewel *trencadís* mosaic STRICTLY on civic buildings** (Gatehouse, School, Bell Tower, Bathhouse — never on poor/workers' huts!). **UNIV. 27-letter stencil Gate Capitals** (including `&`) appear on Yuni signs, crates, and school slates. Yellow **hyperboloid** banners.
   - **Qiblai Threshold Register (East Edge):** Saffron plaster, gilt prayer wheels (`qiblai_common_kora_wheel_row`), warm sandstone ashlar, and Tocharian-like sound-grid syllabary steles (`qiblai_court_soundgrid_syllabary_stele`) — zero English!

6. **One Object Met Three Times (plus Silent Storytelling Devices):**
   - **Borehole Core `#47` (The Self-Healing Stone from `ls_books_world.gd`):**
     1. Noted on a rejected customs slip in the **Tithe Gate-Temple** (*"One egg-sized stone from Locus rig; refused assay — scale disagreed twice"*).
     2. Its twin resting on the **Drill Core Rack** in the subterranean **Blowout Cellar**, sitting in an empty chalk-circled slot labeled `311 g` with `312 g` scratched beside it in pencil.
     3. Burst open from the inside inside a locked **Brass Specimen Box** on the Chief Geologist's side table in the **Chapterhouse** — resting beside a tipped balance pan stamped `315 g` with *nothing inside the split brass shell*!
   - **Additional Silent Devices (`stories.md`):**
     - **A Pair That Differs:** Two identical glowing electric arc-lamps mounted on opposite sides of the Boundary Road — the Geomancer one fed by a pulsing kerosene pipe with soot halos, the Yuni one fed by an immaculate insulated copper bus-bar with a silent battery bank (the whole economic cold war in two lamps!).
     - **The Third Chair (`ls_books_world.gd:597`):** Inside Yuni's *Aʿyān* Bourse reception alcove, five ceremonial wooden chairs stand in a row — the **third chair from the left is visibly shimmed `4 cm` / framed higher on a carved dais block**, echoing Yuni's Emmo's habit!
     - **The Staff's Own Place:** The **Drillers' Tin-Cup Canteen** tucked under the Refinery's leeward stair (`y = 0.0 m`) — oil-stained stools, a `yuni_common_billy_stove_range` boiling black sweet tea, cork hats on pegs, and muddy boots lined up by rig shift (remember: Geomancers read where you've been from your shoes!).

7. **Visitor Voice (Who Speaks the `[E]` Notes):**
   > **A Saffron-Robed Tithe Auditor from Qiblai's History Monk Monastery (`HM-03`, Spoke 1)** walking out the West Gate on Tarsḍē to verify the monastery's `1/8th` cut of the Prismarchy's `10%` oil tithe (`5 t/yr`). Carries in `[I]` bag: a **Saffron Dip-Gauge Rod**, a **Prismarchy Wax Seal**, and **Longsong's Sealed Query About Borehole #47**. Methodical, dryly amused by both Yuni hustle and Geomancer solemnity, notices exact numbers (`9 strokes/min`, `45% kerosene`, `0.4 cm`), and grows quietly chilled in the Blowout Cellar.

---

## 3. Eight-Zone Spatial Sequence, Section Stack & Light Script

| # | Zone | Local Y (m) / Ceiling | Light Idea | Soundscape | One Image & Primary Action |
|---|---|---|---|---|---|
| I | `threshold` — **Prismarchy Tithe Gate-Temple, Council Generator & Tank-Wagon Yard** | `+4.0 m` / `6.5 m` & `14.0 m` engine hall | Bright golden Qiblai sun through saffron prayer-wheel arcade; fierce **blue-white electric arc-flash** inside the open Generator Hall! | Spinning prayer wheels, heavy diesel-oil dynamo thrum, camel bells & wagon creak | Gilt Tithe Gate with **Dip-Stick Oil Flowmeter `[E]`**, humming `ind_generator_house` feeding catenary power poles into Qiblai, and `locus_naphtha_tank_wagon` yard. **Verify the 10%/20% Split & Throw the Avenue Breaker `[E]`!** |
| II | `pipeline_lane` — **Boundary Road, Oil-Seep Apron & Pumpjack Line** | `0.0 m` / open humid `30 °C` sky | Harsh equatorial zenith glare over iridescent black `res_oil` asphalt seeps; shimmering heat-haze over iron pipes | Rhythmic `9 strokes/min` pumpjack creak, crude gurgling in pipes, distant Yuni crier | Red-clay road flanked south by animated `locus_pumpjack_walking_beam_rig`, `Locus_WildcatLeaseBoundaryObelisk`, `geo_dune_buggy#2`, and `trade_fuel_station`; north by Yuni's stencilled mud-plaster wall! **Read the Expansion-Loop Gauge `[E]` / Trade at Fuel Kiosk `[E]`.** |
| III | `refinery` — **Cracking Still-House & Retort Cathedral** | `0.0 m` / **`14.5 m`** iron-and-brick cathedral | Intense roaring **orange `fireclay` furnace glare** below, sliced by dusty diagonal sun-slits through high louvered clerestory monitors | Furnace roar, bubbling fractional trays, rhythmic steam relief hiss | Towering 4-cut copper **`locus_fractional_cracking_retort_rig`** (`45%` kero / `25%` naphtha / `20%` bitumen / `10%` lube), overhead grating catwalks, Drillers' Billy-Tea Canteen. **Shift the 4-Cut Condenser Manifold `[E]`!** |
| IV | `chapterhouse` — **Geomancer Ley-Line Chapterhouse & Starfish Vault** | `+0.4 m` / **`16.0 m`** basalt oculus drum | Single cool dusty oculus beam onto illuminated **Sub-Salt Strata Relief-Map Table**; warm brass gnomon spots in dark carved alcoves | Total acoustic hush, slow ticking seismograph stylus, faint bass earth-hum | Semi-mystical basalt dome (`geo_locus_master_dome`): illuminated relief table, **Brass Ley-Line Gnomon `[E]`**, locked **`Starfish` Carbide Bit Vault `[E]`**, Seismograph Desk, and the **Burst Brass Egg-Box (`315 g`) `[E]`**. |
| V | `deep_rig` — **Sub-Surface Blowout Cellar & Core-Shed** | `-3.8 m` / `3.6 m` pressurized concrete-and-basalt | Dim damp amber bulkhead cages + cold green-tinted gauge glass reflecting off slick oily concrete puddles | Deep muffled rotary kelly rumble overhead, metallic drip, strained iron creak | Beneath the spinning **`locus_starfish_rotary_kelly_rig`**! Numbered **Drill Core Racks** (`#1..#47`, showing living crystal grout!), **Blowout Preventer Wheel `[E]`**, and acid-leach viscometer bench. |
| VI | `yuni_cloister` — **Yuni Parabolic Gatehouse, Trencadís Courtyard & *Aʿyān* Bourse** | `-2.4 m` / open shaded court & `9.0 m` parabolic loggia | Cool luminous shade under Gaudí parabolic vaults, sparkling **multicolour *trencadís* mosaic reflections** dancing off the central *qanat* water basin! | Cool splashing *qanat* fountain, chalk on ledger slates, upbeat UNIV. banter | Dramatic sensory flip from Zone III/IV! **Legate-Technate (`yuni_hero_qiblai_legate`)** court, **Third Chair** dais, Treaty Strongbox, **Yuni Bourse Trade Counter `[E]`** (muskets, salt, iron, dynamos, Stalker harpoon trophies!). |
| VII | `yuni_school_bath` — **Convocation School, Dynamo Lab & Tadelakt Bathhouse-Infirmary** | `-2.4 m` / `7.8 m` & `6.5 m` tiled domes | School: bright bounced whitewashed daylight + cool blue arc-filament bench glow; Bathhouse: jewel turquoise steam shafts through pierced star-oculi! | Quiet chanting of 27-letter Gate Capitals, gentle electric hum, warm bathhouse steam & ladled water | Parabolic classroom with stencil primers & **Prototype Yuni Dynamo Bench `[E]`** (the quiet threat to Geomancer oil!) beside the steamy **Tadelakt Bathhouse-Infirmary** (`qanat_steam_valve` `[E]`) treating oilfield burns. |
| VIII | `bell_tower` — **22 m Sankoré-Gaudí Bell & Heliograph Tower** | `-2.4 m` → `+18.0 m` open parabolic belfry | Rising spiral stair lit by warm narrow arrow-slits → sudden dazzling `360°` golden Lower-Lake panorama at `+18 m`! | Whispering stair echoes → sweeping warm wind & booming bronze convocation bell | Mid-stair secret **Legate's Telemetry Study** (Vault dimming chart: `1% / 2% / 3%`!), culminating in the open belfry with **Brass Convocation Bell `[E]`** and **Heliograph Sighting Glass `[E]`** framing Qiblai's Rainbow Temple & the 12 nodding wells! |

---

## 4. Step 1 Arithmetic Gates (`audit_plan.py`)

| Check | Target / Formula | Value | Status |
|---|---|---|---|
| Open-World West Bench Fit | `X ∈ [-1185, -850]`, `Z ∈ [-320, +310]` | `335 m × 630 m` inside cut grid | Zero overlaps after relocating `well0..11` |
| Cut-Mask Ground Error | `abs(lot_y - region.height_at(x, z))` across all 58+ lots | **`<= 0.35 m`** (down from `+26.42 m`!) | Hard gate in `xanadu_qiblai_mount_test.gd` |
| Standalone Walkable Core | `180 m × 220 m` (`39,600 m²` precinct) | `8` zones, `26` enclosed rooms | Cleanly bounded, `leaks = 0` |
| Structural Slab Depths | Blowout Cellar `-3.8→0.0`, Cloister `-2.4→+4.6`, Bell Tower floors | `0.60 m`, `0.45 m`, `0.40 m` | All `>= 0.40 m` |
| Bell Tower Spiral Stair | `-2.4 m → +18.0 m` (`20.4 m` rise) | `128` risers @ `15.94 cm`, `w = 1.4 m` | Walkable without snagging |
| Compress → Release | Low Chapterhouse airlock (`2.8 m`) → Oculus Drum (`16.0 m`) | **`5.71×`** | Monumental subterranean-occult contrast |
| Oil Split Conservation | `400 t/yr` = `80 t` Sultan (`20%`) + `40 t` Prismarchy (`10%`, `5 t` HM-03) + `280 t` Market/Locus (`70%`) | Exact `100.0%` | Audited in `qiblai_concession_sim_test.gd` |
| GI Bounce Budget | Active lamps per zone + neighbors | `<= 26 / 32` | Clean margin under 32-lamp cap |

---

## 5. Interactive Gadgets, Cross-Zone Linkages & `[E]/[Alt]/[Ctrl]/[I]` Contract

16 bespoke physical-verb gadgets (with live cross-zone cause & effect!):
1. **Tithe House Dip-Stick Flowmeter (`threshold`)** — `[E]` plunges visitor's Saffron Dip-Gauge into the crude surge-drum and prints the exact `20% / 10% (1.25% HM-03) / 70%` weekly tally.
2. **Council Generator Main Bus-Switch (`threshold` → CROSS-ZONE LINK #1 to `pipeline_lane` & `threshold`)** — `[E]` throws the copper knife-switch! The roaring generator pitches up, the catenary arc-sconces along the West Gate Road flare bright blue-white, and a warning gong sounds at the Tithe Clerk's desk!
3. **Expansion-Loop Pressure Valve (`pipeline_lane`)** — vents a hissing plume of naphtha steam and twitches the brass manometer.
4. **Pumpjack Clutch Brake (`pipeline_lane`)** — `[E]` pauses/resumes the animated `locus_pumpjack_walking_beam_rig` (`9 strokes/min` ↔ `0`).
5. **Fuel Station Metering Pump (`pipeline_lane`)** — live TradeWindow buying/selling kerosene flasks, `machine-wax`, `petroleum_naphtha_drum`, and `refractory_fireclay` (`20%` local charter discount!).
6. **4-Cut Fractional Cracking Manifold (`refinery` → CROSS-ZONE LINK #2 to `threshold` & `yuni_school_bath`)** — `[E]` shifts retort output between **Kerosene Lamp-Cut** (brightens Council Generator output) and **Naphtha Caravan-Cut** (fills the `locus_naphtha_tank_wagon` loading arm & boosts waste steam into Yuni's Bathhouse heat-exchanger!).
7. **Drillers' Billy-Stove Kettle (`refinery` canteen)** — pours smoky sweet Catch tea beside muddy rig-boots.
8. **Illuminated Sub-Salt Strata Relief-Map Table (`chapterhouse`)** — `[E]` cycles three geological overlays (Petroleum Dome, Unworked Rare-Earth Pocket `RE: 190`, and the Sealed Living-Grout Anomaly at `150 m`).
9. **Brass Ley-Line Gnomon (`chapterhouse`)** — rotates a brass plumb-needle that stubbornly refuses north and points down toward Borehole #47.
10. **`Starfish` Carbide Drill-Bit Vault (`chapterhouse`)** — displays the five-cone pre-Cataclysm diamond-carbide bit that holds the entire continent hostage (`Ruling #70`).
11. **Seismograph Drum Desk (`chapterhouse`)** — `[E]` advances the smoked-paper needle, recording a tiny unexplained rhythmic thump from `150 m` down.
12. **The Burst Brass Egg-Box (`chapterhouse`)** — inspecting the split box on the balance scale (`315 g`, empty) closes the Borehole #47 mystery thread!
13. **Blowout Preventer Handwheel (`deep_rig`)** — `[E]` spins the massive crimson wheel, clamping hydraulic rams on the spinning `locus_starfish_rotary_kelly_rig` pipe with a pressurized groan.
14. **Yuni *Aʿyān* Bourse Counter (`yuni_cloister`)** — live TradeWindow with Legate-Technate's factor (`yuni_wagon_factor`) trading Yuni iron, salt, muskets/powder, electric arc-bulbs, and paying Ranger bounties for Catch Stalker harpoons (`st_harpooner`)!
15. **Yuni Prototype Dynamo & Arc-Filament Bench (`yuni_school_bath`)** — `[E]` cranks a hand-wound copper dynamo that lights three clear arc-bulbs cleanly without a drop of oil — triggering an anxious glance from any visiting Geomancer!
16. **Bathhouse Qanat Steam-Valve (`yuni_school_bath`) + 22 m Belfry Convocation Bell & Heliograph (`bell_tower`)** — `[E]` floods the tadelakt dome with fragrant eucalyptus-and-qanat steam; ringing the tower bell summons Yuni students and clerks into the Cloister!

---

## 6. Seven-Day `KMover` Simulation, Rival Subfactions & Treaties

- **Population (`72` citizens across 3 factions, `KSimNames` + Yuni/Qiblai naming):**
  - **`32` Geomancers (`yuni_geomancers` subfaction):** Chief Diviner-Geologist, `6` Ley-Line Surveyors & Retort Engineers (`yuni.geomancer`), `18` Rig & Refinery Workers (commuting from South Stilt Village), `4` Oil-Caravan Drivers, `3` Chapterhouse Clerks.
  - **`24` Yuni Mission (`yuni_mission` subfaction — rivals with Geomancers!):** Legate-Technate (`yuni_hero_qiblai_legate`), `4` *Aʿyān* Trade Factors (`yuni_wagon_factor`), `4` Convocation Teachers & Dynamo Fitters, `6` Local Students, `5` Bathhouse Healers & Qanat Tenders, `4` Yuni Rifle-Escorts (`xan_yuni_envoy` / musketeers).
  - **`16` Qiblai & Visiting Traders:** `4` Prismarchy Tithe Clerks & Generator Tenders, `2` Saffron History Monk Auditors (`HM-03`), `2` Two Horns Factors (`horns.qiblai` taking their `3%` margin on Yuni caravans!), `8` Qiblai shoppers, water-buffalo carters, and Catch camel drivers.
- **Economy & Treaties (`KMoney` + `ksim_world_polities.gd`):**
  - Registers **`LC-06` `trade_charter`** (`10%` Prismarchy tithe, `20%` Sultan licence, `20%` local fuel discount, `Ruling #70` embargo guard).
  - Models **separate treasuries** (`geomancer_concession_treasury`, `yuni_mission_treasury`, `prismarchy_tithe_coffers`) so players can watch the live economic rivalry unfold!
- **7-Day Schedule (`Sanḍē`–`Sa'arḍē`):**
  - **Manḍē:** **Weekly Tank-Wagon & Camel Convoy Arrival (`09:00–13:00`)** — Catch caravaners hitch at the West Gate Yard; Yuni factors unload salt, iron, and powder while Geomancers load naphtha drums (`gate.geomancers` & `gate.yuni`).
  - **Ṭyūsḍē:** **Retort Cracking & Blowout Drill (`10:00–15:00`)** — heavy refining shifts; injured/overheated riggers walk across the Boundary Road to Yuni's **Tadelakt Bathhouse-Infirmary** (the one neutral ground!).
  - **Vensḍē:** **Yuni Convocation Class & Dynamo Demonstration (`11:00–15:00`)** — Legate-Technate holds public lessons in the School while a Geomancer surveyor pointedly listens from the Cloister gate.
  - **Tarsḍē:** **Prismarchy Tithe-Weighing & Charter Parley (`13:00–17:00`)** — Saffron History Monk Auditor (`HM-03`), Prismarchy Tithe Master, Chief Geomancer, and Yuni Legate meet at the **Tithe Gate-Temple** to dip-gauge the week's barrels, remit the `1/8th` History Monk share, and bicker over power-pole rights-of-way!
  - **Firaiḍē:** **Outbound Oil & Export Caravan Departure (`09:00–12:00`)** — `locus_naphtha_tank_wagon` convoy departs west across the Catch toward Locus (`280 t/yr` export) while Sultan's `20%` lamp-oil carts head north toward Erehwon/Theodiga!
  - **Sa'arḍē:** **West-Gate Electrified Night Market (`17:30–21:00`)** — Qiblai's avenue arc-lamps blaze; both enclaves trade briskly under electric light!
  - **Sanḍē:** Quiet maintenance, Kora prayer-wheel turns at the Tithe Gate, and at dusk the Chief Geomancer descends alone to the **Blowout Cellar** to re-weigh Core `#47`.

---

## 7. Asset Reuse, Open-World Integration & Verification Gates

- **Reused Canon Assets:** `locus` & `yuni` & `qiblai` kits, Godot-native `geo_locus_master_dome`, `locus_enclave_gate`, `yu_customs_gate`, `yu_power_substation`, `xa_hall_bourse`; all 4 animated oilfield rigs (`qiblai_oilfield_pump_and_still`, `locus_pumpjack_walking_beam_rig`, `locus_starfish_rotary_kelly_rig`, `locus_fractional_cracking_retort_rig`); `yuni_qiblai_geomancer_trailside_kit.glb` (fixing the 2 minor prop-audit clips first!); `res_oil#0..4` & `res_bitumen#0..3`; `geo_dune_buggy#0..2` & `locus_naphtha_tank_wagon`; all 18 Geomancer + 28 Yuni + 15 Qiblai catalog furniture pieces; trade props (`petroleum_naphtha_drum`, `refractory_fireclay_crucible_crate`, `machine_wax_ingot_crate`, `hv_power_relay_switch_rack`, `prayer_wheel_crate`); and `yuni_hero_qiblai_legate`, `yuni.geomancer`, `yuni_wagon_factor`, `qiblai_prismatic_delegate`.
- **Performance Budget Awareness:** Because Qiblai's full open-world mandala currently runs at `~21 fps` (`15.7k` draws), the revamped West Bench mount must use **batched `Kit` MultiMeshes per zone** + **distance zone culling** (hide interior props/lights beyond `120 m`) so `OilfieldAndMission` stays `< 2.5 ms` on RTX!
- **Verification Gates:**
  - Phase 0 Open-World Fix Gate: `xanadu_qiblai_mount_test.gd` passes with **0 overlaps** across all `extra_lots` AND `abs(lot_y - region.height_at(x, z)) <= 0.35 m`!
  - Standalone Landmark Gates: `audit_plan.py`, `qiblai_concession_plan_test.gd`, `qiblai_concession_sim_test.gd` (oil split conservation, rival subfactions, `LC-06` treaty, 0 `KMover` catchups), `qiblai_concession_walk_test.gd` (100% flood across all 8 zones including `-3.8 m` cellar & `+18.0 m` bell tower, `look_audit: holes=0, backs=0, insides=0`), `coplanar.py --min=0.50`, `draw_plan.py` cross-road section cut (showing Geomancer Refinery + Blowout Cellar on left vs. Yuni Parabolic Cloister + 22 m Bell Tower on right!), fresh-agent critique -> Second Draft -> final sign-check.
