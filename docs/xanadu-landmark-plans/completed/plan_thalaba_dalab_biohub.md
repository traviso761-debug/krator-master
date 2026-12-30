# Dalab Trade Mission & Bio Hub in Thalaba — Revamp Plan
### *The Green Bench & House of the Radiating Eye* (`godot/thalaba_dalab_hub.tscn`)

A standalone, walkable Godot 4.7.2 grand interior & dual-scale biotech enclave designed to replace the 5 currently solid/unpopulated `dalab.glb` shells on **Thalaba's East Bench** (`X: 358..469, Z: 44..148`), uniting the **Flesh-Shaper's Reformation Clinic (`KMods` + Dagod's Tokens)**, a **Sulfur-Fed Vat-Biogel Fermentation & Cold-Chain Hall**, a **Heated Godshearth Thermosynthetic Gene-Garden**, a **Dalab Giant Guardhouse & Hormone Dispensary (`mpfb_giant`, 3.8 m tall!)**, a **Sunken Relic Prompt-Shrine**, and a **Hidden Conditioning & Skinchanger Wing**.

> **Canon Axiom (Owner Rulings #1–#16, `settlements/dalab/PLAN-REVAMP.md`):**
> ***"What is grown is refined, what is built is crude, and what is copied is huge."***
> - **No grown buildings** (living plant lattices, root bridges, stretched cultured hide, and glazed stoneware vats sit *inside/beside* crude cyclopean andesite, rammed-earth/turf mounds, and Thracian *dromos*/*tholos* masonry).
> - **Warm Shumar stone (`v:1`)** blends the foreign mission into Thalaba's upland bench while reserving **smooth white Ancient alloy & cold teal God-light STRICTLY for Relic/Priest sancta** (taboo elsewhere!).
> - **Fixed-width English IS canonically sacred High Tongue here** — appearing ONLY on pre-Cataclysm Relic prompt steles and terminals (`"PLEASE ANSWER CAREFULLY / MAKE NO MISTAKES"`), while everyday labels use Dalab creole glyphs & the **Radiating All-Seeing Eye**.

---

## 1. Existing Open-World Fit, Terrain Profile & Current Gaps

### 1.1 Exact Thalaba East Bench Coordinates (`godot/data/thalaba/town-laid.json`, `godot/xanadu/xa_thalaba_mount.gd`)
- **Open-World Mount Frame:** `origin_sphere = [-238352.5, -73730.1]`, `rot_rad = 0.0`, `datum_m = -65.0` (pin elevation `1,507 m` Cfb upland, **`12–13 °C`**, `780–800 mm` rain, **`1.33 atm`**, ~2 km above Lake Erehwon — **no coast**!).
- **Compound Footprint (`lay_town.js:370-371, 643-649`):**
  - **`x ∈ [358.0, 469.0]` (`111.0 m` E–W)**, **`z ∈ [44.0, 148.0]` (`104.0 m` N–S)**, gentle `1–3%` eastward rise (`rel_y ∈ [+6.85, +10.84]`, world `y ≈ -58.15 .. -54.16 m`).
  - Bisected cleanly E–W by **East Bench Avenue (`z = 96.0`, `w = 7.5 m`, lit)** with existing central courtyard keep-out at **`(388, 96, rx = 24, rz = 14)`** and existing HUD POI (`"The Dalab Mission & Threshing Floors (walk)"` at `(380, h+0.5, 96)`).
- **Standalone Scene Anchor:** Local `(0, 0, 0)` = Thalaba local **`(412.0, +9.0, 96.0)`** (`local x ∈ [-54, +57]`, `local z ∈ [-52, +52]`, **`111 m × 104 m`** — drops 1:1 into Thalaba's existing East Bench block!).
- **Immediate Neighbors & Strategic Logic:**
  - **West (`x = 228..280, z = 132`):** Thalaba's **3 Circular Stone Threshing Floors** (barley/emmer grain — the exact starch feedstock for `inferior-biogel`!).
  - **North-West (`z = -22..-205`):** **Sulfur Works Road** & **Salphar** *calcaroni* sulfur kilns (`30 t/yr` local + `90 t/yr` Godshearth = **`120 t/yr` sulfur** — the exact mineral reagent in Dalab's `biogel` recipe: `grain 2.8 + salt 0.25 + sulfur 0.12 → inferior-biogel 1.0`!).
  - **North Gorge (`xd.river.2` Solṭ Siṭrīm → `Grōv-Kāmp` at `835, 1390`, `+3,688 m`):** The summer expedition trail where the Mission's 6 genepriests + 34 Thalaba hires harvest **`40 kg/yr` Godshearth `hearthseed` + `8 t/yr` `hearth-wax`**!

### 1.2 Existing Gaps in `godot/thalaba.gd` & `xa_thalaba_town.gd` Resolved by This Revamp
1. **Only 5 Solid/Unprobed Shells Currently Placed:** `dalab_healers`, `dalab_reformation_clinic`, `dalab_compound`, `dalab_seed_bank`, `dalab_granaries` sit with sealed/hollow-stub interiors (`healers` & `seed_bank` `open: false`, surgical rotunda solid!). **Zero** `dalab_biogel_vat`, `dalab_gene_garden`, `dalab_giant_hall`, or `dalab_cryo_sanctum` placed!
2. **Zero Dalabites & Zero Dalab Giants Spawned (`godot/thalaba.gd:131-155`):** `_build_crowd()` spawns only 16 generic `xanadu` citizens. Furthermore, `xa_dalab_camp.gd:1297` had an engineering bug passing `"body": "mpfb_male"` for `"giants"` — this revamp properly spawns **`"body": "mpfb_giant"`** (`scale: 2.0` -> `~3.8 m`) with `giant_dalab_m_harness4` and 4-arm `mod_arms_flesh`!
3. **Unwired Gameplay Systems:** Wires `godot/krator/kmods.gd` (`at: flesh_shaper`, all **14 bio mods**), **Dagod's Tokens** quest/favour currency, animated `dalab_hall_of_reformation_vat_couch_rig.glb` & `dalab_god_cabinet_terminal_shrine_rig.glb`, cold-chain cargo props, and a full 7-day Thalaba-Dalab sim layer!

---

## 2. The Grand-Interiors Brief (10-Point Architectural Worksheet)

1. **One-Sentence Thesis:**
   > *The Green Bench of Thalaba presents a generous, sunlit healer-sanctuary and highland garden to the town — while revealing, layer by layer as you step deeper into its cyclopean earth-mounds and cold teal vaults, an alien biotech outpost powered by Thalaba's sulfur, guarded by hormone-bound 3.8-metre Giants, and quietly harvesting both Godshearth's flora and unwary strangers.*

2. **Idea of Movement (One Line a Child Could Draw):**
   > **Enter through the Giant's Trilithon into sunlit healing, descend into the green-glowing fermentation & cold vaults, and look behind the clinic's reagent wall to find what the priests deny.** Walk east down **East Bench Avenue** beneath the `4.8 m` Tiwanaku **Toll Trilithon** into the warm **Sun-Basking Courtyard** (`0.0 m`), stop in the hearth-lit **Healers' Hall** (north) or step into the luminous `13.5 m` **Flesh-Shaper's Grafting Rotunda** (south), loop east through the steaming **Heated Godshearth Gene-Garden** and green-amber **Biogel Vat Hall** to the towering **Dalab Giant Guardhouse & Hormone Dispensary** (`+0.6 m`), then descend the stepped Thracian *dromos* under the turf mound into the icy **Seed Bank & Relic Prompt-Shrine** (`-3.6 m`) — where a servant's maintenance hatch finally lets you slip behind the clinic's double wall into the **Unmentioned Specimen & Skinchanger Wing**!

3. **Served & Serving Networks:**
   - **Served (Public / Diplomatic / Medical):** Toll Trilithon Gate, Sun-Basking Courtyard, Dagod's Token Post, Healers' Hall & Great Caravan Counting-House, Flesh-Shaper's Grafting Rotunda & Recovery Ward, Heated Gene-Garden viewing walkway, and the Giant Guardhouse public porch.
   - **Serving (Priests' Private / Biogel / Dark Side):** Vat-Hall Stirring Catwalk & Sulfur-Loading Alley, Heated-Bed Charcoal Flue Passage (connecting Vat Hall furnace to Gene-Garden beds!), **Priests' Hormone-Ration Dispensary Drum** (locked off from the Giant Hall with a small serving hatch!), Subterranean Seed-Vault & Relic Prompt-Shrine, and the sealed **Conditioning & Skinchanger Wing** hidden directly behind the Clinic's Reagent Drum + **Servants' Herb-Tea Closet**. They visibly cross at the **barred Giant Hormone Hatch**, the **glass-walled Clinic Reagent Drum**, and an **unexplained narrow stone air-vent** in the Recovery Ward smelling faintly of sulfur and bleach!

4. **Three Layers of Time:**
   - **Pre-Cataclysm Relic Core (Unremembered Origin):** One salvaged Ancient **God-Terminal Relay Cabinet** (`dalab_god_cabinet_terminal_shrine_rig`) and three sealed **`ancient-biogel` cryo-dewars** carried across the Northern Rift Rim on Giant-drawn sledges decades ago; pristine smooth white alloy & cold teal optical light.
   - **Early Thalaba Charter Era:** Massive cyclopean polygonal Shumar-stone & andesite plinths fitted by the first Giant masons, the turf-mounded **Highland Seed Bank**, and the **Sveshtari 4-Arm Telamon Piers**.
   - **Living Present (Thalaba's Bio-Industrial Boom):** Newly expanded **Sulfur-Fed Vat-Biogel Hall** exploiting Salphar's cheap sulfur, the experimental **Heated Godshearth Nursery** trying to coax `25–60 °C` caldera hearth-trees to fruit outside the volcano, green-skinned Dalabites basking on south-facing benches in `12 °C` highland sun, and **quiet unrest** among the mission's Giants (a scrap of Free-Giant *Vrivolci* checked wool hidden near the hormone drum!).

5. **Visual & Cultural Laws:**
   - **Two-Order Scale Law (Mandatory!):** Every avenue, courtyard, Vat Hall, and Giant Guardhouse doorway has a **Giant order (`>= 4.50 m H × 2.60 m W`)** with a smaller human wicket (`2.40 m H`) framed inside it; priest & servant interiors stay at intimate human scale (`2.4 m` doors, `3.2 m` passages) where no 3.8 m Giant can physically enter — **architecture itself enforces the caste boundary!**
   - **Material & Colour Law:** Crude polygonal Shumar/andesite stone + Cahokian rammed earth & turf mounds (`earth.rammed`, `stone.cut`) contrasted against exquisite glazed cream & teal stoneware vats/rotundas (`ceramic.celadon.crackle`, `ceramic.glaze`), copper repoussé (`cahokia-copper-repousse`), Tiwanaku stepped-frets (`god-eye-tiwanaku`), and stretched cultured hide (`hide.panels.sewn`). Smooth white Ancient alloy ONLY inside the sunken Relic Prompt-Shrine and Sealed Specimen Alcove.
   - **Strict 3-Tier Lighting Law (`DESIGN.md:77-88`):**
     1. **Warm Firelight** on public trade, Healers' Hall, Granaries, and servants' quarters.
     2. **Cold Green-Amber Biogel Luminescence** in the Vat-Biogel Fermentation Hall & Gene-Garden irrigation rill (the one unearthly light commoners work beside).
     3. **Cold Teal-White God's Light** STRICTLY on the Grafting Rotunda canopy, Seed-Vault airlock, and Relic Prompt-Shrine!

6. **One Object Met Three Times (plus Silent Storytelling Devices):**
   - **The Numbered Teal Glass Phial (`Batch #09` — Exogenous Giant Hormone):**
     1. Lined up in six neat daily wooden cubbies behind the iron grate of the **Priests' Hormone-Ration Dispensary** in the Giant Guardhouse (each marked with a Giant's glyph).
     2. Packed in crushed highland ice inside a **`dalab_genecraft_coldchain_chest`** in the Vat Hall shipping room bound for the Annual Great Caravan.
     3. **One cracked empty `#09` phial** tucked under a loose paving stone behind the Giant Guardhouse's north Telamon pier beside a torn strip of **Gaulish checked wool** (*Vrivolci* Free-Giant tartan — someone among the 6 Giants has been contacted from Giant Country!).
   - **Additional Silent Devices (`stories.md`):**
     - **One Thing Out of Order in a Perfect Row:** In the subterranean Seed Bank, 340 clay-stoppered seed jars sit sealed in wax; **Jar `#217`** stands unstoppered, warm to the touch, with a tiny glowing **Godshearth ember-sprout** breaking through its wet peat!
     - **Confiscated Boots (Silent Horror Without Exposition):** Inside the hidden **Specimen Wing**, a neat timber rack holds seven pairs of unmistakably *non-Dalabite* footwear (Xanadu felt boots, a valley muleteer's hobnailed leather with one missing brass buckle, a Catch camel-sandal) tagged with brass numbers — while the public Healers' Hall ledger upstairs lists those exact travelers as *"Discharged Recovered — Departed North"*.
     - **Somebody Who Watches:** High above the Flesh-Shaper's Grafting Rotunda (`y = +7.5 m`), a narrow pierced **ceremonial observation gallery** with darkened teal glass looks down onto the operating vat-couch — reachable later from the Priests' Upper Stair!

7. **Visitor Voice (Who Speaks the `[E]` Notes):**
   > **A Thalaba Road-Warden's Surgeon-Assessor** sent by Thalaba's elder council and Sultan's tally-clerk to weigh the Dalab Mission's summer `hearthseed` tithe (`10%` wax / `20%` rarities) and quietly look into why two valley muleteers who checked into the Healers' Hall last autumn never reached Phēr. Carries in `[I]` bag: a **Thalaba Sultan's Tally-Stick**, a **Dagod's Eye-Token** (earned escorting a winter seed-mule), and a **Missing Muleteer's Brass Boot-Buckle** (matches the left boot in the hidden Specimen Wing!). Respects Dalab's undeniable medical skill, marvels at the Giants' quiet dignity, and grows steadily colder as the medical ledger stops adding up.

---

## 3. Eight-Zone Spatial Sequence, Section Stack & Light Script

| # | Zone | Local Y (m) / Ceiling | Light Idea | Soundscape | One Image & Primary Action |
|---|---|---|---|---|---|
| I | `bench_court` — **Toll Trilithon, East Bench Ave & Sun-Basking Courtyard** | `0.0 m` / open crisp `12 °C` highland sky | Bright crisp high-altitude sunlight pouring onto south-facing cedar sun-benches & turquoise stepped-frets; warm brazier at Token Post | Crisp highland wind, threshing flails from west, Dalab pack-lizard chuffing, soft creole chatter | `4.8 m` cyclopean **Tiwanaku Toll Trilithon** framing the Rayed-Eye banners, green-skinned Dalabites basking on slatted benches, `dalab-lizard` hitching rail, **Dagod's Token Exchange Post `[E]`**. |
| II | `healers_trade` — **Healers' Hall & Great Caravan Counting-House** | `0.0 m` / `6.4 m` timber & Shumar stone | Warm amber hearth-fire & tall clerestory daylight over travertine herb tables; brass scales gleaming by east door | Mortar & pestle, crackling hearth, coin scales, quiet patient coughing | Public face of Dalab goodwill: alpine apothecary, **Sultan's 10%/20% Haul Tithe Scales `[E]`**, Great Caravan cold-chain manifests, and **Public Patient Discharge Ledger `[E]`** (note the two missing muleteers!). |
| III | `reformation_clinic` — **Flesh-Shaper's Reformation Clinic & Grafting Rotunda** | `+0.4 m` / **`13.5 m`** glazed celadon rotunda | Compressed `2.6 m` dark basalt *dromos* → dramatic release into **cold teal-white God's light** & pulsing green-gold biogel column over the surgical couch! | Sub-audible biogel circulation hum, crisp glass clinks, slow ventilator sigh | Animated **`dalab_hall_of_reformation_vat_couch_rig`** centerpiece! Live **`KMods` Flesh-Shaper Interface `[E]`** (browse & install all **14 bio mods** using **Dagod's Tokens** or *qud*!), amber Recovery Ward, & glassed Reagent Drum. |
| IV | `biogel_vat` — **Sulfur-Fed Vat-Biogel Fermentation & Cold-Chain Hall** | `0.0 m` / `9.2 m` rammed-earth & timber (`4.6 m` Giant doors!) | **Cold green-amber biogel luminescence** glowing from 8 towering ribbed teal stoneware tuns + warm sulfur-furnace firebox at rear! | Deep rhythmic bubbling fermentation, copper vapor hiss, heavy carboy clanks | 8 ribbed stoneware biogel vats (`grain + salt + Thalaba sulfur → vat-biogel`), overhead stirring catwalk, **Interactive Sulfur-Dosing & Thermal Valve `[E]`**, and `dalab_vat_biogel_carboy_crate` cold-chain line. |
| V | `gene_garden` — **Heated Godshearth Thermosynthetic Gene-Garden** | `0.0 m` / `7.5 m` stretched cultured-hide solar roof & pleached living lattice | Warm translucent golden daylight filtering through stretched oiled hide + glowing mineral-steam mist rising off a `38 °C` irrigation rill! | Warm trickling rill, rustling pleached foliage, soft thermal flue crackle | **Living root-arch footbridge** over steaming mineral water! Heated masonry beds keeping live **Godshearth caldera hearth-saplings** (`caldera_hearth`, `boil_cup`, `brimstone_lily`) alive at `1,500 m`, `hearthseed` drying racks, **Thermal Flue Damper `[E]`**. |
| VI | `giant_hall` — **Dalab Giant Guardhouse & Priests' Hormone Dispensary** | `+0.6 m` / **`11.5 m`** cyclopean longhouse (`4.6 m` two-order portal!) | High angled highland sunbeams cutting between towering **Sveshtari 4-Arm Telamon Piers**; one stark cold teal lamp inside the locked iron-barred Hormone Drum! | Heavy `3.8 m` Giant footsteps, massive bronze weapon racks, quiet bass voices in creole | Home of the 6 **3.8 m Dalab Giants (`mpfb_giant`)**! Oversized benches, 4-arm weapon/shield racks (`dalab_tiwanaku_eye_shield`), **Priests' Hormone-Ration Hatch `[E]`**, and behind the north pier: **Cracked Phial `#09` & Free-Giant Tartan Scrap `[E]`**! |
| VII | `seed_vault` — **Highland Seed Bank & Sunken Relic Prompt-Shrine** | `-3.6 m` / `4.0 m` earth-mound vault & `5.2 m` Relic sanctum | Pitch-cool stone vault lit by tiny floor slits on 340 clay jars → blindingly pure **cold teal-white optical light** on smooth white pre-Cataclysm enamel panels! | Total highland silence → eerie magnetic tape-reel whirr & soft relay clicks | 340 alpine & Godshearth seed amphorae (with warm sprouting **Jar `#217`**!), sealed `ancient-biogel` cryo-dewars, and **`dalab_god_cabinet_terminal_shrine_rig`** with sacred English stele `"PLEASE ANSWER CAREFULLY / MAKE NO MISTAKES"` — **Submit a High-Tongue Query Card `[E]`!** |
| VIII | `specimen_wing` — **Backstage: The Unmentioned Conditioning & Skinchanger Wing** | `-3.6 m` / `3.4 m` double-walled service cellar | Harsh single cold-white overhead clinical strip over dark scrubbed stone; warm dim oil lamp in adjacent **Servants' Herb-Tea Closet** | Muffled overhead footsteps from the Recovery Ward, dripping tap, eerie silence | Accessed ONLY via the serving hatch from Seed Vault / Vat Hall! Barred conditioning alcoves, **Confiscated Travelers' Boot Rack `[E]`** (matches visitor's missing brass buckle!), **Skinchanger's Disguise Mirror & Wax-Cast Shelf `[E]`**, and the staff's cozy tea closet! |

---

## 4. Step 1 Arithmetic Gates (`audit_plan.py`)

| Check | Target / Formula | Value | Status |
|---|---|---|---|
| Thalaba East Bench Fit | `X ∈ [358, 469]`, `Z ∈ [44, 148]` | `111.0 m × 104.0 m` (`11,544 m²`) | Exact 1:1 drop into Thalaba's Dalab block |
| Subterranean Vault Stability | `-3.6 m` local = `rel_y +5.4 m` (`~2,000 m` above lake) | Well-drained highland bench rock | Zero water-table risk |
| **Dual-Scale Giant Clearance** | Giant doors/corridors in `bench_court`, `biogel_vat`, `giant_hall` | **`>= 4.60 m H × 2.80 m W`** | Passes **3.6 m Giant physics capsule** flood (`mpfb_giant`)! |
| Caste-Boundary Human Doors | Doors into `healers_trade`, `reformation_clinic`, `seed_vault`, `specimen_wing` | `2.40 m H × 1.50 m W` | Giants physically excluded by architecture! |
| Structural Slab Thicknesses | `-3.6→0.0` (Seed Vault/Specimen), Clinic gallery `+0.4→+7.5` | `0.65 m` earth-mound vault, `0.45 m` | All `>= 0.45 m` |
| Stair Ergonomics (4 stairs) | `dromos` to Seed Vault (`-3.6 m`, `24` risers @ `15.0 cm`), Vat Catwalk (`+4.2 m`, `26` risers @ `16.15 cm`), Clinic Observation Gallery (`+7.1 m`, `44` risers @ `16.14 cm`) | All `<= 16.2 cm` riser, `28 cm` tread | Smooth walking & `KMover` routing |
| Compress → Release Ratio | Clinic *dromos* (`2.6 m`) → Grafting Rotunda (`13.5 m`) | **`5.19×`** | Awed surgical-sacred release |
| GI Bounce Budget | Active lamps per zone + visible neighbors | `<= 27 / 32` | Clean margin under 32-lamp cap |

---

## 5. Interactive Gadgets, Cross-Zone Linkages & `[E]/[Alt]/[Ctrl]/[I]` Contract

17 bespoke physical-verb gadgets (including live `KMods` biomod installation & 3 cross-zone linkages!):
1. **Dagod's Token Exchange Post (`bench_court`)** — live TradeWindow exchanging `Dagod's Tokens`, highland herbs, `dalab_pressed_hashish_box`, `vat-biogel` flasks, and `hearth-wax` cakes!
2. **Tiwanaku Roadside Weigh-Beam (`bench_court`)** — weighs arriving Salphar sulfur sacks against barley sacks.
3. **Sultan's 10%/20% Haul Tithe Scales (`healers_trade`)** — `[E]` stamps the visitor's Thalaba Tally-Stick after verifying the `40 kg` `hearthseed` / `8 t` `hearth-wax` yield from `Grōv-Kāmp`.
4. **Public Patient Discharge Ledger (`healers_trade`)** — lists 14 treated travelers; highlights entries `#11` and `#12` (two missing valley muleteers marked *"Discharged — North"*, setting up the Specimen Wing payoff!).
5. **Flesh-Shaper's Vat-Couch Rig (`reformation_clinic`)** — **`dalab_hall_of_reformation_vat_couch_rig` wired directly to `KMods`!** `[E]` opens the Flesh-Shaper screen (`medicine >= 40`), allowing installation of all **14 bio mods** (`mod_bio_cateye`, `mod_bio_myograft`, `mod_bio_secondheart`, `mod_bio_chromaskin`, etc.) paid in **Dagod's Tokens** or *qud*, firing `gene_graft_cycle` animation & pulsing teal/green biogel glow!
6. **Clinic Reagent Drum Sight-Glass (`reformation_clinic`)** — shows emerald `inferior-biogel` level; reveals a faint sealed iron service door behind the stoneware tank.
7. **Vat-Biogel Sulfur-Dosing Valve (`biogel_vat` → CROSS-ZONE LINK #1 to `gene_garden` & `reformation_clinic`)** — `[E]` opens the sulfur-slurry feed & shifts boiler heat: increases bubbling luminescence in the 8 vats, sends a fresh surge of warm mineral steam into the **Heated Gene-Garden rill** next door, AND visibly raises the emerald fluid level in the **Clinic Reagent Drum**!
8. **Cold-Chain Carboy Packing Press (`biogel_vat`)** — seals a wax-capped `dalab_vat_biogel_carboy_crate` and logs batch weight (`25 kg`).
9. **Heated Gene-Garden Thermal Damper (`gene_garden`)** — `[E]` adjusts bed warmth (`22 °C` ↔ `44 °C`), visibly making the potted **Godshearth `caldera_hearth` saplings** flare warm ember-orange along their leaf-veins!
10. **Hearthseed Drying Rack (`gene_garden`)** — inspect & collect a takeable **Dried Hearthseed Pod** into `[I]` bag.
11. **Priests' Hormone-Ration Hatch (`giant_hall` → CROSS-ZONE LINK #2 to Giant NPC behavior!)** — `[E]` rings the tiny brass ration-bell at the iron hatch; the nearest patrolling 3.8 m Giant pauses, walks up respectfully, and waits beside the barred counter (`#09` wooden cubby tray slides out!).
12. **Giant Telamon Hidden Stone (`giant_hall`)** — lifting the loose slab behind the north 4-Arm Telamon pier reveals the **Cracked `#09` Phial & Free-Giant (*Vrivolci*) Checked Wool Scrap**!
13. **Seed Bank Sprouting Jar `#217` (`seed_vault`)** — inspecting the unstoppered jar reveals a live warm Godshearth root breaking through cold stone.
14. **`ancient-biogel` Cryo-Dewar Lattice (`seed_vault`)** — peering through frost-rimmed bronze bars at the three irreplaceable pre-Cataclysm white-alloy cryo canisters (`cryo_vault_ancient_biogel_crate`).
15. **The God-Terminal Relay Shrine (`seed_vault` → CROSS-ZONE LINK #3 to `reformation_clinic`!)** — **`dalab_god_cabinet_terminal_shrine_rig`** with fixed-width English prompt stele `"PLEASE ANSWER CAREFULLY / MAKE NO MISTAKES"`. `[E]` inserts one of 4 punch-slips (Hearth-Tree Genetics, Giant Hormone Formula, Context-Buffer Status, or Missing Patient `#11`): tape reels spin (`oracle_answer_pulse`), the teal optical iris flashes, AND an automated pneumatic relay unlocks the **Maintenance Service Hatch** into the **Unmentioned Specimen Wing** (printing a chillingly clinical context-degraded log: *"SPECIMEN 11-B TRANSFERRED TO PHENOTYPE ARCHIVE // CLEAR BUFFER ERR 0x7F"*)!
16. **Confiscated Travelers' Boot Rack (`specimen_wing`)** — `[E]` matches the visitor's **Missing Muleteer's Brass Boot-Buckle** directly onto left boot `#11`, closing the investigative thread without a single exposition dump!
17. **Skinchanger's Disguise Mirror & Wax-Cast Shelf (`specimen_wing`)** — tilting the brass lamp illuminates three uncannily lifelike neutral-skin facial casts hanging beside a `skinchanger_sica_agent` cloak — and a **takeable Dagod's Token** left beside a tea mug in the adjacent **Servants' Herb-Tea Closet**!

---

## 6. Seven-Day `KMover` Simulation, Dual-Scale Cast & Subfaction Economy

- **Population (`60` citizens across 3 groups, `KSimNames` + Dalab creole names):**
  - **`30` Sworn Dalab Mission Staff (`dalab_mission` subfaction inside `dalab`):**
    - `1` Arch-Biologist Mission Head (`dalabites.arch_biologist`, holding `dalab_gene_splicer_lancet` + `dalab_specimen_cryo_caddy`), `1` Solar-Eye High Priest (`solar_eye_high_priest`, holding `dalab_solar_eye_staff`), `4` Genepriests (`arch_biologist` / `noble`), `2` Trade Factors (`trade`, holding `dalab_trader_steelyard_tablet`), `1` Covert Skinchanger Agent (`skinchanger_sica_agent` — blends in during daylight, slips into Specimen Wing at night!), `15` Mission Servants/Vat-Tenders/Botanists (`peasant` / `rammed_mound_mason` / `lizard_herd_drover`).
    - **`6` Dalab Giants (`people: "giants"`, `body: "mpfb_giant"`, `scale: 2.0`, ~3.8 m tall!):** `4` Two-Armed Patrol/Hauler Giants (`patrol`, `msh_dalab_spear` + `dalab_tiwanaku_eye_shield`) + `2` Four-Armed Temple Guard Giants (`temple`, `mods: ["mod_arms_flesh"]`, `giant_dalab_m_harness4`, axe/falx/twin shields)!
  - **`30` Thalaba Locals & Visiting Traders (`xanadu`):** `10` Thalaba farm/sulfur suppliers hauling barley & Salphar sulfur sacks to the Vat Hall, `8` local clinic patients & herbal-hall visitors, `6` hired local botanical expeditioners (`exp.dalab` crew), `2` Rare Devisers scouts eyeing the cold-chain crates suspiciously, `2` Two Horns factors (`horns.thalaba`) negotiating Great Caravan bills, and `2` Road Wardens.
- **Economy (`KMoney`):** `dalab_mission_treasury` buys Thalaba barley & Salphar sulfur, ferments `inferior-biogel` (`2.8 grain + 0.25 salt + 0.12 sulfur → 1.0`), sells biomod grafts & medicine (in *qud* + **Dagod's Tokens**), remits Sultan's `10%` wax / `20%` rarity tithe to Thalaba, and stages `hearthseed` + `genecraft` cold-chain chests for **Dalab's Annual Great Caravan**!
- **7-Day Schedule (`Sanḍē`–`Sa'arḍē`):**
  - **Manḍē:** **Sulfur & Barley Intake (`08:30–13:00`)** — Thalaba carters haul grain from the west threshing floors and sulfur blocks from Salphar; 2A Dalab Giants heft `300 kg` loads effortlessly into the Vat Hall (`4.6 m` portal!).
  - **Ṭyūsḍē:** **Highland Sun-Basking & Public Clinic Day (`10:00–16:00`)** — green-skinned Dalabites fill the south-facing courtyard benches at solar noon; Thalaba townsfolk queue at the Healers' Hall and Reformation Clinic.
  - **Vensḍē:** **Giant Hormone-Ration Distribution (`07:30–09:00` & `19:00–20:00`)** — the Solar-Eye Priest unlocks the iron-barred Dispensary Drum and slides numbered `#09` phials through the hatch to all 6 towering Giants (a haunting, unforgettable scheduled spectacle!).
  - **Tarsḍē:** **Sultan's Tithe Tally & Botanical Assay (`13:00–16:30`)** — Arch-Biologist, Thalaba tally-clerk, and Two Horns factor weigh `hearthseed` jars & `hearth-wax` cakes in the Counting-House, while botanists check the heated Godshearth saplings in the Gene-Garden.
  - **Firaiḍē:** **Gorge Expedition Muster / Seed-Vault Sorting (`09:00–13:00`)** — 6 genepriests + hired Thalaba porters muster by the Toll Trilithon with `tn-dress-dalab` packs and `dalab-lizard` pack bulls for the gorge trail up to **`Grōv-Kāmp`** (or sort returning summer amphorae down into the Seed Bank!).
  - **Sa'arḍē:** **Relic Prompt Communion (`16:00–18:00`)** — Arch-Biologist & High Priest descend into the sunken white Relic Sanctum to feed the week's High-Tongue query cards into the God-Terminal; meanwhile, public clinic & token trading peaks outside.
  - **Sanḍē:** Quiet maintenance, soft vat-stirring shifts, and at **`22:00`** the `skinchanger_sica_agent` slips through the Reagent Drum maintenance hatch into the **Specimen Wing** while one 2A Giant pauses quietly behind the north Telamon pier!

---

## 7. Asset Reuse, Open-World Integration & Verification Gates

- **Reused Canon Assets:** `kits/dalab/` pieces & grammar (`dalab_reformation_clinic` `v:1`, `dalab_healers`, `dalab_biogel_vat`, `dalab_gene_garden`, `dalab_seed_bank`, `dalab_giant_hall`, `dalab_granaries`, `dalab_specimen_house`); 19 patterns in `core/materials/patterns/dalab/` (`god-eye-tiwanaku`, `cahokia-copper-repousse`, `mural-giants`, `mural-eye-god`, `relief-tile-teal`); animated hero rigs **`dalab_hall_of_reformation_vat_couch_rig.glb`** & **`dalab_god_cabinet_terminal_shrine_rig.glb`**; `rift_dalab_trailside_kit.glb` (`Dalab_RoadsideTollTrilithon`, `Dalab_FieldPromptSteleAndGodPost`); trade props (`dalab_genecraft_coldchain_chest.glb`, `dalab_vat_biogel_carboy_crate.glb`, `cryo_vault_ancient_biogel_crate.glb`, `sulfur_block_stack.glb`); catalog furniture (`dalab_court_flesh_shaper_table`, `dalab_court_biogel_vat_tub`, `dalab_court_giant_hormone_cask`, `dalab_court_giant_arm_rack`, `dalab_common_hearthseed_drying_rack`); `gh_hearth_flora.gd` saplings; `dalab-lizard` pack fauna; 1K PBR `dalabites` tiers + **`mpfb_giant`** (`patrol` 2A & `temple` 4A with `mod_arms_flesh`); and `godot/krator/kmods.gd`!
- **Companion Open-World Fixes:**
  1. Fix the `body: "mpfb_male"` -> `"mpfb_giant"` bug in `godot/xanadu/xa_dalab_camp.gd:1297,1316` so `Grōv-Kāmp`'s Giants also render at true 3.8 m scale.
  2. Replace the 5 solid `dalab.glb` lots on Thalaba's East Bench (`x: 358..469, z: 44..148`) in `xa_thalaba_town.gd` with the revamped Bio Hub mount + Dalabite/Giant crowd!
- **Verification Gates (`grand-interiors` Steps 1–12 + Dual-Scale Capsule Audit):**
  - `python3 godot/thalaba_dalab/tools/audit_plan.py` (`0` failures; Thalaba East Bench bounds, dual-scale clearances, slab depths, stair ergonomics).
  - `thalaba_dalab_plan_test.gd` (`0` faults).
  - `thalaba_dalab_sim_test.gd` (60 citizens including 6 `mpfb_giant`s, 0 `KMover` catchups across 7.5 days, `biogel` sulfur-grain recipe conservation, `KMods` biomod install via Dagod's Tokens, Giant hormone distribution & Saturday Prompt Communion verified).
  - `thalaba_dalab_walk_test.gd`:
    - **Human capsule flood (`1.8 m`):** 100% of all 8 zones / 26 rooms flooded (`leaks=0`, all `[E]` prompts reachable, `look_audit: holes=0, backs=0, insides=0`).
    - **Giant capsule flood (`3.6 m` `CharacterBody3D`):** Confirms Giants walk seamlessly across `bench_court`, `biogel_vat`, and `giant_hall` (`>= 4.6 m` doors) AND are cleanly barred from human-scale priest sancta (`reformation_clinic`, `seed_vault`, `specimen_wing`)!
  - `coplanar.py --min=0.50` (`0` visible Z-fighting pairs), `draw_plan.py` section cut (showing the towering 13.5 m Grafting Rotunda + 11.5 m Giant Longhouse over the sunken Seed Bank, Relic Prompt-Shrine & Hidden Specimen Wing!), fresh-agent critique -> Second Draft -> final sign-check.
