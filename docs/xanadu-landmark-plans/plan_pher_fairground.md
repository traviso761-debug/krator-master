# The Fairground at Phēr — Revamp Plan
### *The North-Shore Great Fair, Cacao-Press Yards & Strand of Swīṭ Siṭrīm* (`godot/pher_fairground.tscn`)

A standalone, walkable Godot 4.7.2 grand architectural precinct & live fairground designed to revamp **Phēr's Lower Fair Square, Waterfront Quays, Cacao-Pressing Yards, and Swīṭ Siṭrīm Jetty** (`spher0north1`, `xan.pher`, Province P7 *Nōrth-Shor*, pop `6,000` / `6,055` laid), turning the northern shore of **Lake Erehwon** into a dense, steam-scented, lantern-strung twice-weekly lakeside emporium where Thalaba's alpine sulfur-and-wax mule trains meet Erehwon's salt barges, `110 t/yr` of cacao beans are roasted and hydraulically pressed into oil-glazed cakes, Two Horns factors settle north-shore bills, Azure Dream pilgrims gaze out across the water toward Grēṭ-Āil, and racing dragon-boats launch beneath an illicit bonded-spirits undercroft.

> **Canon & Dynasty Note:** With the **Sultan's Heir's primary seat moved to Gihon** (see companion `plan_gihon_forbidden_mint_heir.md`), Phēr's historic Upper Citadel (`-436, -476, y = +123..132 m`) now functions as the **Former Heir's Keep / Seasonal North-Shore Vice-Regal Fair Pavilion**, while all living commercial gravity concentrates down on the **Lower Fair Square Oval** (`cx = -8, cz = -158`) and its lakeside piers.
> **Zero English in 3D:** Every fair stall pennant, Customs tariff board, cacao batch-stamp, and Two Horns bill uses **Tocharian Xanadui syllabary (`KSign`)** and heraldic pictograms (Twin Horns, Cacao Pod, Scales, Dragon Oar, Azure Wave).

---

## 1. Existing Open-World Fit, Terrain Profile & Current Gaps

### 1.1 Exact Phēr Mount Coordinates (`godot/xanadu/xa_pher_mount.gd`, `xa_pher_town.gd`, `town-laid.json`)
- **Open-World Mount Frame:**
  - Lake Erehwon water surface **`LAKE_LVL = -520.0 m`**; `landing_sphere = [-237317.0, -70863.4]`, `rot_rad = -0.3840` (`open_bearing_deg = 202°` facing SSW across Lake Erehwon toward Grēṭ-Āil and Erehwon City), `centre_local = (0, -490, -240)`.
  - Climate: Warm humid **`Cfa`**, **`+24 °C`**, **`1,427 mm/yr`** rainfall, **`1.692 atm`** atmospheric pressure (high oxygen/air density — warm twilight mist, lush lakefront foliage, giant river reeds, and domesticated arthropods/flyers are fully viable!).
  - Stream **Swīṭ Siṭrīm** (`r_pher_swit` / `xd.river.9`): enters Lake Erehwon at mouth **`[-188.2, -0.5]`**, crossed by the arched stone **Strand Bridge (`(-313.4, -93.1)`)**.
- **Existing Lower Fair Square & Waterfront Lots (`town-laid.json`):**
  - **Lower Fair Square Oval:** `cx = -8, cz = -158, rx = 56, rz = 44` (**`112 m × 88 m`**, gently terraced `y ≈ +4.0..+8.0 m` above Lake Erehwon) with **Wayside Shrine (`(4, -160)`)**, **4 Bazaar Halls**, and **32 collapsible fair stalls** (surging on **`T.fairDays = [3, 6]`** — Vensḍē & Sa'arḍē!).
  - **South Waterfront Rim (`z ≈ -44..-72`):** Customs House `(64, -44)`, Fair Warehouse `(32, -44)`, and **Two Horns Waterfront Factor House `(32, -72)`** (`horns.pher` — the **ONLY** X2 Two Horns factor house in Phēr!).
  - **East Industrial Rim (`x ≈ +68`):** Twin **Cacao Roasting & Pressing Houses** at `(68, -126)` and `(68, -192)` (`60 t/yr + 50 t/yr` cacao processing!).
  - **West Power & Utility Rim (`x ≈ -94`):** **Oil-Licence Dynamo Hall `(-94, -126)`** (`15%` Sultan oil licence = `12 t/yr` fuel oil powering **`115` electric arc/incandescent streetlamps** along the fairground & quays!).
  - **North Valley Tie-In:** Valley Caravanserai `(-4, -405)` with Pack-Mule Corral `(-50, -390)` & Stock Pens `(-50, -418)` receiving the `105 km` Qol Siṭrīm mountain caravan road from Thalaba & Dalab.
- **Standalone Scene Anchor:** Local `(0, 0, 0)` = Phēr Lower Fair Square center **`(-8.0, +5.5, -158.0)`**, spanning **`176 m E–W × 148 m N–S`** (from the Oil-Licence Dynamo `-88 m` to the Cacao-Press Yards `+88 m`, and from the Lake Erehwon Stone Quays & Dragon-Boat Boathouse `+128 m` north across the Fair Oval to the Caravan Gate `-20 m` — dropping 1:1 into `xa_pher_town.gd`!).

### 1.2 Existing Gaps in `xa_pher_town.gd` & `pher_harbour_circuit` Resolved by This Revamp
1. **Unplaced Authored Hero Station (`xg_cacao_press_rig.glb`):** The animated cacao screw-and-hydraulic press rig already exists in `godot/data/stations/xanadu_guilds/xg_cacao_press_rig.glb` yet is **unwired** in Phēr! This revamp makes twin synchronized `xg_cacao_press_rig` halls a roaring, fragrant industrial centerpiece.
2. **Wrong Hull Cultures in `pher_harbour_circuit`:** The current harbour circuit spawns wrong Jimjam/Dalab hulls on Lake Erehwon! This revamp replaces them cleanly with native **`xanadu_cargo_ferry`**, **`xanadu_longtail_ferry_sweep`**, **`xanadu_fishing_boat`**, AND a ceremonial **Xanadui Dragon-Boat (`67-rs-xanadu-dragon.js`)** moored in its lacquered boathouse slip!
3. **Static Empty Stalls & Missing Undercroft:** Current 32 stalls sit identically populated regardless of day, with zero walkable interiors for Customs, Bonded Spirits, Oil-Licence Dynamo, Azure Dream Pilgrims' House, or the illicit **`pher:venue:smuggler`** cove beneath the jetty. This revamp builds all **8 walkable zones** on `grand-interiors` rules with a live `T.fairDays = [3, 6]` stall surge!

---

## 2. The Grand-Interiors Brief (10-Point Architectural Worksheet)

1. **One-Sentence Thesis:**
   > *Phēr's Fairground is the Sultanate's sensory crossroads — a sunlit lakeside amphitheatre of striped awnings, roasting cacao, electric arc-lamps, and racing dragon-boats resting right atop a humid stone undercroft of bonded spirits, oil-pipe conduits, and contraband skiffs slipping in from the Swīṭ Siṭrīm reeds.*

2. **Idea of Movement (One Line a Child Could Draw):**
   > **Step off the Erehwon ferry beneath twin quay cranes, climb past the Two Horns Factor House into the lantern-hung Fair Oval, loop from roaring oil-fired dynamo to steam-sweet Cacao Presses, and slip beneath the customs jetty to find the smuggler's tide-gate.** Enter from the **Lakeside Ferry Quay** (`+0.8 m`), pass through the vaulted **Customs & Two Horns Waterfront Arcade** (`+2.4 m`), burst out into the wide sunlit **Lower Fair Square Oval** (`+5.5 m`, 32 stalls around the central Wayside Shrine & Vice-Regal Fair Balcony), branch west into the thundering **Oil-Licence Dynamo & Lamp-Control Hall** or east into the twin **Cacao Roasting & Pressing Houses**, climb the quiet timber cloister of the **Azure Dream Pilgrims' House** (`+9.2 m`, panoramic overlook across Lake Erehwon toward Grēṭ-Āil!), and descend the narrow Customs cellar stairs (`-1.4 m`) into the **Queue-3 Bonded Spirits Vault** and the hidden **Swīṭ Siṭrīm Smuggler's Boathouse & Dragon-Boat Slip**!

3. **Served & Serving Networks:**
   - **Served (Public Fair & Pilgrimage):** Ferry Quay & Dragon-Boat Slip, Customs Verification Arch, Two Horns Factor Hall (`horns.pher`), 32-Stall Fair Oval & Wayside Shrine, Vice-Regal Fair Review Pavilion, Cacao Tasting Gallery, and the tranquil Azure Dream Pilgrims' Cloister overlooking the lake.
   - **Serving (Industrial, Utility & Illicit):** High-voltage copper busbar trench running from the **Oil-Licence Dynamo** to the 115 fairground streetlamps, hot cacao-butter settling flumes & husk-furnace alley behind the Cacao Houses, **Customs Bonded-Spirits Vault (`pher:venue:bonded`)**, and the reed-screened **Water-Level Smuggler Boathouse (`pher:venue:smuggler`)** connected by a locked copper-grated drainage sluice! They visibly cross at the **bronze electrical switchboard** beside the Wayside Shrine, the **cacao aroma chimneys**, and a **loose wine-cask chute** linking the Bonded Vault down to the reed cove!

4. **Three Layers of Time:**
   - **Old North-Shore Fishing Strand & Shrine Core:** Moss-veined dark basalt seawalls, weathered cedar jetty pilings, the carved **Wayside Shrine `(4, -160)`**, and ancient dragon-boat race trophies hung in the lakeside boathouse.
   - **Sultanate Chartered Fairground Era:** Battered Tibetan-Xanadui whitewashed Customs House, stepped-lozenge turquoise/saffron *cholet* bands, carved *jharokha* balconies of the Two Horns Factor House (`horns.pher`), and broad flagstone fair oval sized for domesticated glyptodonts, pack-mules, and yaks.
   - **Oil-Licence & Cacao-Boom Present:** Newly bolted **15% Sultan Oil-Licence Dynamo** (`12 t/yr` fuel oil from Qiblai!) stringing gleaming overhead copper cables and `115` warm-white electric globe lamps across the fairground, twin mechanized **Cacao Press Houses** (`110 t/yr`), and smugglers dodging the Sultan's spirit-excise tax right under the Customs clerks' floorboards!

5. **Visual & Cultural Laws:**
   - **Material & Colour Law:** Warm lime-whitewashed battered masonry (`plaster.ochre` / `stone.sandstone.ashlar`) trimmed in dark smoked cedar trusses, saffron-and-indigo striped bazaar canvas (`cloth.canvas.striped`), celadon & turquoise *kashi* shrine tiles, rich dark-chocolate roasted cacao mounds, oiled copper dynamo busbars, and damp basalt seawall stone below `+2.0 m`.
   - **Strict 3-Region Lighting Law:**
     1. **Humid Golden `Cfa` Daylight + Electric Arc-Lamp Glow** over the Fair Oval & Quays (`+24 °C`, warm lakeside haze, `115` glowing globe lamps switching on dramatically at dusk!).
     2. **Roaring Amber-Chocolate Kiln & Brass-Engine Glow** inside the Cacao Roasting Houses and Oil-Licence Dynamo (warm copper reflections + pulsing amber oil-burner light).
     3. **Serene Pale-Cerulean Sky & Incense Light** in the elevated Azure Dream Pilgrims' House vs **Damp Lantern-Lit Shadow & Emerald Water-Bounce** inside the Bonded Vault & Smuggler's Boathouse!

6. **One Object Met Three Times (plus Silent Storytelling Devices):**
   - **The Wax-Stamped Green-Glass Phēr Plum-Brandy Flagon (`Queue-3 Bonded Excise Seal`):**
     1. Sealed in numbered crates behind the iron lattice of the **Customs Bonded Spirits Vault (`pher:venue:bonded`)** with crisp intact scarlet Sultan's wax stamps.
     2. Two identical flagons—with **melted, half-scraped wax seals**—tucked inside an unmanifested silk bale in the **Fair Warehouse** right behind a loose cedar plank.
     3. Twelve freshly re-corked flagons (bearing a **forged brass counter-stamp!**) stacked beside an unlit longtail skiff inside the reed-curtained **Swīṭ Siṭrīm Smuggler's Boathouse (`pher:venue:smuggler`)**!
   - **Additional Silent Devices:**
     - **Fair-Day vs Off-Day Transformation:** On **`Vensḍē` (Day 3)** & **`Sa'arḍē` (Day 6)** (`T.fairDays`), striped stall awnings unfurl, livestock pens fill with pack-mules & glyptodonts, cacao presses run full throttle, and the electric fairground lamps blaze after sunset; on off-days (`Manḍē`, `Ṭyūsḍē`), half the stalls fold down to reveal timber frames, sweeping crews, and quiet wholesale weighing.
     - **The Unclaimed Dragon-Boat Oar:** Mounted in the lakeside Boathouse next to twelve lacquered championship oars sits one charred, salt-crusted oar salvaged from a storm race off Grēṭ-Āil.

7. **Visitor Voice (Who Speaks the `[E]` Notes):**
   > **An Erehwon Harbour-Board Excise Auditor & Cacao Broker** arriving on the dawn cross-lake ferry from Erehwon City to settle a `horns.pher` cargo bill, certify the `15%` Oil-Licence meter reading at the Dynamo, and trace why twenty casks of bonded north-shore spirits vanished from the Phēr ledger before the Sa'arḍē Great Fair. Carries in `[I]` bag: a **Cross-Lake Cargo Manifest**, a **Two Horns Tally-Chit**, and a **Broken Scarlet Excise Wax-Seal**!

---

## 3. Eight-Zone Spatial Sequence, Section Stack & Light Script

| # | Zone | Local Y (m) / Ceiling | Light Idea | Soundscape | One Image & Primary Action |
|---|---|---|---|---|---|
| I | `lake_quays` — **Lake Erehwon Ferry Quays, Wharf Cranes & Dragon-Boat Slip** | `+0.8 m` / open humid lakeside sky | Sparkling southern lake reflection, dappled shade under timber quay cranes, warm pierhead lanterns at dusk | Lapping lake waves, creaking timber jib cranes, ferrymen shouting, dragon-boat drum rehearsal | Native **`xanadu_cargo_ferry`** & **`xanadu_fishing_boat`** unloading `936 t/yr` catch, **Lacquered Dragon-Boat (`67-rs-xanadu-dragon`)** on slipway, **Wharf Jib Crane Winch `[E]`**. |
| II | `customs_horns` — **Customs Arcade, Fair Warehouse & Two Horns Factor House (`horns.pher`)** | `+2.4 m` / `5.8 m` vaulted arcade + `+6.2 m` upper factor gallery | Sun-slatted stone colonnade -> warm clerestory & brass-lamp light inside the only X2 Two Horns house on the north shore | Scratching quills, heavy coin-scales, sliding warehouse doors, cargo barrows | Carved Twin-Horns *jharokha* hall, **Two Horns Factor Bill-of-Exchange Desk `[E]`** (`KMoney` trade!), **Customs Excise Stamp Bench `[E]`**, and loose warehouse plank hiding unmanifested brandy! |
| III | `fair_oval` — **Lower Fair Square Oval, 32 Stalls, Wayside Shrine & Vice-Regal Pavilion** | `+5.5 m` / open amphitheatre (`112 m × 88 m`) | Crisp lakeside sun sliced by indigo/saffron striped stall awnings -> `115` electric globe streetlamps igniting warm-white at dusk! | Bustling twice-weekly fair din, mule & glyptodont bells, spice criers, shrine chimes | 32 active stalls surging on **`Vensḍē`/`Sa'arḍē`**, central **Wayside Shrine `(4,-160)`**, **Fair-Day Bell & Price Board `[E]`**, Vice-Regal Fair Balcony overlooking the whole oval! |
| IV | `cacao_yards` — **Twin Cacao Roasting, Winnowing & Hydraulic Pressing Houses** | `+5.5 m` / `8.4 m` timber-trussed industrial halls | Roaring amber-orange roasting drums + shafts of dusty sunlight cutting through fragrant chocolate-steam clerestories! | Deep rhythmic screw-press thuds, rotating roasting-drum hiss, winnowing fan hum | **Twin Wired Animated `xg_cacao_press_rig.glb` Stations!** **Roaster Feed & Hydraulic Press Lever `[E]`** (CROSS-ZONE LINK #1: triggers press cycle & fills warm cacao-butter molds!). |
| V | `oil_dynamo` — **15% Sultan Oil-Licence Dynamo & Lamp-Control Hall** | `+5.2 m` / `7.6 m` stone-and-brick powerhouse | Warm brass engine-firebox glow + crackling pale-blue commutator sparks beneath heavy copper busbars! | Heavy steady oil-engine chug, flywheel hum, crisp copper knife-switch snap | `12 t/yr` Qiblai fuel-oil engine & spinning copper flywheel, **Main Fairground Lamp Knife-Switch `[E]`** (CROSS-ZONE LINK #2: toggles all `115` electric fairground streetlamps live!). |
| VI | `caravan_corral` — **North Valley Gate, Pack-Mule & Glyptodont Corral & Thalaba Wagon Yard** | `+6.2 m` / open timber-framed yard & lean-to stables | Warm dusty afternoon gold through highland cedar eaves onto sulfur blocks, hearth-wax crates & pack beasts | Mule braying, glyptodont shell-clacks, harness leather, farrier hammer | Arriving `105 km` Qol Siṭrīm mountain caravan from Thalaba/Dalab (`sulfur`, `hearth-wax`, `hearthseed`), **Caravan Weigh-Bridge `[E]`**, domesticated glyptodont hitching posts! |
| VII | `azure_cloister` — **Azure Dream Pilgrims' House & Grēṭ-Āil Overlook Terrace** | `+9.2 m` / `6.0 m` open timber cloister & painted meditation hall | Cool serene cerulean lake-sky bounce + soft incense-filtered daylight over indigo-and-white prayer banners | Distant fair hush, soft water-chimes, wind through hanging blue prayer-cloths | Elevated contemplative balcony framed directly toward **Grēṭ-Āil** across Lake Erehwon, **Azure Dream Ferry Bell & Pilgrim Register `[E]`**, tranquil tea alcove! |
| VIII | `bonded_smuggler` — **Backstage: Customs Bonded Spirits Vault (`pher:venue:bonded`) & Smuggler's Cove (`pher:venue:smuggler`)** | `-1.4 m` & `+0.9 m` / `3.2 m` vaulted basalt undercroft | Dim flickering tallow lanterns + shimmering emerald lake-water reflections dancing across damp seawall vaults! | Hollow lapping lake water inside stone arches, clinking glass bottles, whispered oars | Locked iron-grated **Bonded Excise Vault**, **Hidden Cask-Chute Lever `[E]`** (CROSS-ZONE LINK #3: opens secret sluice into the reed-screened **Smuggler's Boathouse** with forged brass wax-stamp & unlit contraband skiff!). |

---

## 4. Step 1 Arithmetic Gates (`audit_plan.py`)

| Check | Target / Formula | Value | Status |
|---|---|---|---|
| Lower Fair Square Fit | Centered on `(-8, -158)`, `rx = 56, rz = 44` (`xa_pher_town.gd`) | `176 m × 148 m` precinct enclosing oval + quays + cacao + dynamo | Exact 1:1 drop into Phēr's Lower Town |
| Waterline Clearance | Lake Erehwon `LAKE_LVL = -520.0 m`; quay deck `+0.8 m`, Bonded Vault `-1.4 m` behind watertight basalt seawall, Smuggler Slip `+0.0 m` water | Zero accidental floor flooding; dry steps down to `+0.9 m` landing | Watertight seawall + live wet slip |
| Caravan Beast Clearances | North Caravan Gate & Fair Oval lanes for ox-carts & glyptodonts | `>= 3.80 m W × 3.80 m H` unobstructed | Clean beast/cart passage |
| Structural Slab Thicknesses | Two Horns upper gallery `+2.4→+6.2`, Azure Cloister `+5.5→+9.2`, Customs over Bonded Vault `-1.4→+2.4` | `0.55 m` basalt vault, `0.45 m` timber/stone decks | All `>= 0.45 m` |
| Stair Ergonomics (5 stairs) | Quays→Customs (`1.6 m`, `10` risers), Customs→Oval (`3.1 m`, `20` risers), Oval→Azure Cloister (`3.7 m`, `24` risers), Customs→Bonded Vault (`3.8 m`, `24` risers) | All `<= 16.0 cm` riser, `28–30 cm` tread | Smooth `WalkAudit` & `KMover` routing |
| Compress → Release Ratios | Customs Vaulted Passage (`2.8 m`) → Fair Oval (`open sky`); Bonded Tunnel (`2.6 m`) → Smuggler's Wet Arch (`5.2 m` lake reveal) | `2.0×` interior / full-sky exterior release | Crisp spatial drama |
| GI Bounce Budget | Active lights per zone + visible neighbors (`115` streetlamps use emissive globe meshes + clustered pool lights!) | `<= 26 / 32` active `OmniLight3D` per zone pair | Strictly within 32-lamp budget |

---

## 5. Interactive Gadgets, Cross-Zone Linkages & `[E]/[Alt]/[Ctrl]/[I]` Contract

18 bespoke physical-verb gadgets (including 3 live cross-zone linkages!):
1. **Wharf Timber Jib Crane (`lake_quays`)** — `[E]` cranks ratchet winch lifting an Erehwon salt-crate off the moored `xanadu_cargo_ferry`.
2. **Ceremonial Dragon-Boat Slip & Race Drum (`lake_quays`)** — `[E]` strikes the lacquered prow drum; resonant boom echoes off the seawalls while inspecting the charred storm-salvaged oar.
3. **Fishing Catch Tally Basket (`lake_quays`)** — logs fresh Lake Erehwon haul (`936 t/yr` quota) and yields a takeable smoked lake-perch.
4. **Two Horns Factor Bill-of-Exchange Desk (`customs_horns`)** — live **`KMoney` TradeWindow** (`horns.pher` — buy/sell pressed cacao cakes, Dalab hearth-wax, silk, honey, salt, iron tools!).
5. **Customs Excise Stamp Bench (`customs_horns`)** — compares the visitor's broken scarlet wax seal against the official Phēr Customs die.
6. **Fair Warehouse Loose Cedar Plank (`customs_horns`)** — `[E]` pries loose a false pallet revealing two unmanifested green-glass plum-brandy flagons with scraped seals!
7. **Fair-Day Bell & Price Board (`fair_oval`)** — toggles/announces twice-weekly `Vensḍē`/`Sa'arḍē` Great Fair price spreads (cacao cakes, silk, honey, sulfur, fish).
8. **Wayside Shrine Incense Bowl (`fair_oval`)** — lights a fresh stick of highland juniper; chimes softly in the heart of the oval.
9. **Vice-Regal Fair Review Balcony Spyglass (`fair_oval`)** — panoramic overlook across all 32 stalls, Swīṭ Siṭrīm mouth, and the Former Heir's Keep perched high on the Upper Square (`+123 m`).
10. **Cacao Roasting Drum Hopper (`cacao_yards`)** — `[E]` pours raw cacao beans into the turning bronze roaster, spiking fragrant smoke & amber firebox glow.
11. **Hydraulic Cacao Press Lever (`cacao_yards` → CROSS-ZONE LINK #1!)** — triggers both wired **`xg_cacao_press_rig.glb`** animations, pressing golden cacao butter into cooling trays AND dispatching a crate-carrier down to Two Horns Warehouse!
12. **Cacao Cake Cooling Moulds (`cacao_yards`)** — inspect & collect a takeable stamped **Phēr Pressed Cacao Cake** into `[I]` bag.
13. **15% Oil-Licence Fuel Flowmeter (`oil_dynamo`)** — reads the Sultan's `12 t/yr` Qiblai oil-licence gauge (reveals `1.4 t` unaccounted night-running reserve!).
14. **Main Fairground Lamp Knife-Switch (`oil_dynamo` → CROSS-ZONE LINK #2!)** — throws the heavy copper busbar switch, visibly illuminating or dimming ALL **`115` electric fairground streetlamps** across `fair_oval` and `lake_quays`!
15. **Caravan Weigh-Bridge (`caravan_corral`)** — weighs arriving `105 km` Thalaba/Dalab mule-train sulfur & hearth-wax loads beside harnessed glyptodonts.
16. **Azure Dream Pilgrims' Bell & Ferry Register (`azure_cloister`)** — rings the soft bronze lake-bell facing Grēṭ-Āil; logs pilgrim departures & offers quiet contemplation tea.
17. **Bonded Spirits Vault Iron Lattice & Cask-Chute Lever (`bonded_smuggler` → CROSS-ZONE LINK #3!)** — sliding the concealed iron bolt inside `pher:venue:bonded` drops the hidden greased-timber cask chute directly into `pher:venue:smuggler` below!
18. **Smuggler's Counter-Stamp Press & Unlit Longtail Skiff (`bonded_smuggler`)** — uncovers the forged brass excise stamp die beside twelve re-corked plum-brandy flagons ready to pole out into the Swīṭ Siṭrīm reeds!

---

## 6. Seven-Day `KMover` Simulation, Character Tiers & Fair-Day Economy

- **Mandatory Real Character Models & Sim Stack Contract:** Every NPC MUST render as a full animated **MakeHuman MPFB2 skeletal figure** via `KratorSimCrowd` (`res://krator/sim_crowd.gd`, `KCharFigure`, `godot/data/characters/pieces/`, `KCharNativeKits`, `godot_native_peoples.json`, `external_sim_driven = true`, `carry_props = true` for porters/cacao carriers) — **zero static or box mannequins** — driven strictly by **`KMover` + `KTownWalk` at `KGamePace` speeds (`0` catchups)**, `KSimNames`, `KMoney`, `KInventory`, and `[E]`/`[Alt]`/`[Ctrl]`/`[I]`.
- **Population (`68` citizens, 100% post-override verified MPFB2 `KratorSimCrowd` tiers + `KSimNames`):**
  - `14` **Cacao & Dynamo Crew:** `8` `craft_cacao_tea_hand` (roasters, winnowers, press operators), `4` Oil-Licence dynamo engineers/stokers (`craft_smith` / `warehouseman`), `2` electric lamp-tenders.
  - `12` **Customs, Two Horns & Vice-Regal Staff:** `3` `twohorns_factor` (`horns.pher` — ONLY X2 house!), `4` `sultan_court` / Customs excise clerks & money-changers (`money_changer`), `3` `warehouseman` porters, `2` Fair-Ground watchmen (`askari`).
  - `24` **Fair Vendors, Ferrymen & Caravaners:** `10` market stallkeepers (`merchant` / `peasant`), `6` native lake ferrymen & dragon-boat oarsmen, `6` Thalaba/Dalab mountain caravaners (`peasant` / `dalabites.trade` visiting!), `2` discreet under-jetty smugglers (`peasant` dark-cloaked, slipping down at night!).
  - `18` **Shoppers & Pilgrims:** `12` Phēr townsfolk & north-shore villagers surging on Fair Days, `6` **`monk_azure`** Azure Dream pilgrims praying & taking tea in the elevated lakefront cloister!
- **Economy (`KMoney` Skywatch-Rules):** Conserved `qud` accounts (`pher_customs_chest`, `horns_pher_till`, `pher_cacao_guild`, `pher_dynamo_fund`, `pher_smuggler_kitty`, `player_purse`); live cacao pressing (`raw_cacao → cacao_cake + cacao_butter`), oil-licence consumption (`fuel_oil → fairground_power`), fish/salt/silk/sulfur/hearth-wax stall exchanges.
- **7-Day Schedule (`Sanḍē`–`Sa'arḍē`, with Live `T.fairDays = [3, 6]` Surge!):**
  - **Manḍē (1):** Cross-lake Erehwon salt/iron ferry unloading (`07:30–12:00`); half the oval stalls folded, heavy crane & warehouse tallying.
  - **Ṭyūsḍē (2):** Cacao roasting & pressing peak (`08:00–16:00`), `105 km` Thalaba/Dalab sulfur & hearth-wax caravan arriving at North Corral (`13:00–17:00`).
  - **Vensḍē (3 — GREAT FAIR DAY #1!):** All **32 stalls unfurl (`07:00–19:00`)**; full market surge, Two Horns bill-settling, `115` electric streetlamps blazing from dusk (`18:00–22:00`)!
  - **Tarsḍē (4):** Dragon-boat crew race rehearsal off the Lake Quays (`09:00–11:30`); Customs Bonded Vault excise audit (`14:00–16:00`).
  - **Firaiḍē (5):** Azure Dream pilgrims' dawn lake-chant (`06:30–08:30`) on the cloister terrace; pre-fair stall setup & Oil-Licence dynamo refueling.
  - **Sa'arḍē (6 — GREAT FAIR DAY #2 & NIGHT MARKET!):** Peak week attendance (`08:00–21:30`), Vice-Regal Fair Pavilion review (`14:00`), electric night market (`18:30–21:30`), AND at **`22:30`** the two smugglers slip through the cask-chute to load plum-brandy onto the skiff!
  - **Sanḍē (0):** Quiet sweeping of the Fair Oval, gentle cacao-butter skimming, pilgrims gazing across calm Lake Erehwon toward Grēṭ-Āil.

---

## 7. Asset Reuse, Open-World Integration & Verification Gates

- **Reused Canon Assets:** Wired animated **`xg_cacao_press_rig.glb`** (`godot/data/stations/xanadu_guilds/`), native watercraft **`xanadu_cargo_ferry`**, **`xanadu_longtail_ferry_sweep`**, **`xanadu_fishing_boat`**, & **`67-rs-xanadu-dragon.js`** dragon-boat hull, `kits/xanadu/` architecture (`xa_customs_house`, `xa_harbour_warehouse`, `xa_bazaar_hall`, `xa_serai`, `xa_generator`), `godot/data/props/trade/` cargo crates/barrels/sacks, `kits/catalog/` Xanadu market stalls & tea furniture, domesticated glyptodonts & pack-mules, and verified 1K PBR `xanadu` tiers (`sultan_court`, `craft_cacao_tea_hand`, `money_changer`, `warehouseman`, `twohorns_factor`, `monk_azure`)!
- **Companion Open-World Fixes:**
  1. Replace the wrong Jimjam/Dalab hulls in `pher_harbour_circuit` (`xa_pher_town.gd`) with native Xanadui lake craft + moored ceremonial dragon-boat.
  2. Mount the revamped 8-zone Lower Fair Square & Cacao-Press Yards 1:1 onto `(-8, -158)` in `xa_pher_mount.gd` / `xa_pher_town.gd`, wiring `xg_cacao_press_rig.glb` and live `T.fairDays = [3, 6]` visual stall states.
- **Verification Gates (`grand-interiors` Steps 1–12):**
  - `audit_plan.py` (`0` faults; oval fit, seawall waterline clearance, beast clearances, slab depths, stair ergonomics, `<= 26/32` lamp budget).
  - `pher_fairground_plan_test.gd` (`0` faults), `pher_fairground_sim_test.gd` (`68/68` MPFB2 outfits/clips, 7.5-day `KMover` 0 catchups, 0 `KMoney` residuals, live `T.fairDays = [3, 6]` surge & dynamo switch), `pher_fairground_walk_test.gd` (100% rooms flooded, `leaks=0`, `LookAudit: holes=0, backs=0, insides=0`, all 18 gadgets + 3 cross-zone links PASS), `coplanar.py --min=0.50` (`0` pairs), Forward+ 20-shot suite (including Fair-Day dusk electric-lamp switch proof & N–S / E–W architectural section cuts through Fair Oval -> Bonded Vault -> Smuggler's Cove!), and fresh Blind Critic PASS (`>= 8.0`, `0 P0`).


---

## 8. Opt-In Role-Flag & Generic-Fallback Dialogue Contract (`core/quest/`)

Per the canonical registry specification in [`spec_core_quest_role_flags.md`](spec_core_quest_role_flags.md), Pher Fairground **defaults to generic stranger mode (`flags = {}`)** on every normal visit and standalone boot; role-specific greetings, backstage access, and patron wagers appear **only** when the player holds a registered opt-in flag in `core/quest/role_flags.json` & `core/quest/roles/pher-fairground.json` (checked live via `KQuestFlags` + `KratorNpcTalk`):

| Role / Event Gate (`core/quest/roles/pher-fairground.json`) | Required Opt-In Flag(s) | Conferred By | Role-Gated Dialogue / Activity | Default Generic Fallback (`flags = {}`) |
|---|---|---|---|---|
| `pher.patron_pavilion_wagers` | `origin.xanadu_noble` OR `quest.pher_caravan_champion` | Noble PC origin or Caravan-Master patronage quest | High-stakes fairground wager ledger, private judges' tea-box dialogue & ring-side seat | Public fairground spectator banter; ordinary coin wagers at public rail only |
| `pher.two_horns_backstage_tally` | `quest.two_horns_factor` OR `event.two_horns_vouched` | Two Horns Guild quest or standing event | Private livestock assay ledger & backstage caravan broker dialogue | Generic drover/herder small talk & standard public bazaar trade |
| `pher.ringmaster_exhibition_entry` | `event.pher_champion_badge` OR `quest.pher_fair_contender` | Winning an open qualifying trial or fair quest | Ringmaster summons player by title into main arena showcase | Public spectator welcome; ringmaster treats player as ordinary fairgoer |

- **QA & Automated Test Gate:** `pher_fairground_sim_test.gd` MUST assert both **negative** (`flags = {}` -> generic traveler dialogue, private gates locked) and **positive** (`--role-flag=quest.pher_caravan_champion` or live event -> role lines & patron wager box active).
