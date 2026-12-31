# Lake Island Lighthouse (`Lāiṭ-Hāus` / `east_isle`) — Revamp Plan
### *The East-Channel Beacon, Sultan's Lake Customs House & Watch over the Plesiosaur Deep* (`godot/lake_island_lighthouse.tscn`)

A standalone, walkable Godot 4.7.2 grand maritime-citadel landmark designed to revamp **`Lāiṭ-Hāus` (`east_isle` / `lk.east-isle` / `sxanlkeastisle01`, pop `200`)** — Lake Erehwon's canonical mid-channel reef islet standing **`5.38 km` ENE of Erehwon** and **`2.20 km` ENE of Grēṭ-Āil** right where BOTH the **`round.south-east`** (Erehwon ↔ Māiti-Phāuntan ↔ Sēkrid-Rībhar) and **`round.north-east`** (Phēr ↔ Dalsimar) market-boat circuits funnel past the submerged East Channel reef! Replacing the sparse 5-lot placeholder in `godot/data/south-sites/east_isle-laid.json`, this 8-zone water-girt fortress unites the **Sultan's Lake Customs & Excise House**, a towering **`36 m` Octagonal Stone Lighthouse** seconded by **Order of the Beacon Lamp-School keepers** (running a **non-electrified** multi-wick refined-oil burner, weighted clockwork drum, Glazier moonglass Fresnel optics, and customs shutter-searchlight!), a **reef-carved Oil Cistern & Tidal Smuggler's Arch beneath the masonry deck**, a cliff-edge **Wayside Shrine & East-Deep Sighting Deck** keeping quiet watch over Lake Erehwon's canonical solitary **`lake_plesiosaur`** (`px 862, 1502`, barely `2 px` SW in the `924 m` East Deep!), and the whitewashed **Keepers' & Boatmen's Quay Quarter**.

> **Critical Canon Verification (Energy, Geography & Fauna):**
> 1. **NOT Electrified (`T.lit`):** Qiblai's oil-licence dynamo electricity serves ONLY Erehwon, Theodiga, Kirstabal, Strongbow, Phēr, Gihon, and Beacon (`xan-tune.js:270`) — **`Lāiṭ-Hāus` is strictly off-grid!** Its rotating beam is powered by **refined Qiblai/sturgeon-oil wicks, a descending brass counterweight clockwork column running down the entire tower core, and hand-ground Glazier potch/moonglass Fresnel prism panels!**
> 2. **Exact Lake & Channel Geography:** Lake Erehwon sits at **`-520.0 m` ASL (`1.71 atm`, `173.0 kPa`)**, warm tropical-subtropical vale climate (`tm = 26.9 °C`, morning lake mist, sudden cat's-paw squalls). **The Landing** sits on the *Lower* Xanadu Lake (Lake Qiblai); its bullion and opals reach Lake Erehwon's east shore via the Ālph/Sēkrid-Rībhar corridor and pass straight under `Lāiṭ-Hāus`'s customs beam!
> 3. **Solitary Lake Plesiosaur (`xa_fauna_world.gd:65-73`):** Lake Erehwon's single canonical **`lake_plesiosaur`** dwells at **`px 862, 1502`** (`924 m` depth) — right off `Lāiṭ-Hāus`'s SW breakwater! Every keeper's fog-bell drill and shrine offering reflects living next door to *"the Old Neck of the East Deep."*
> 4. **Zero English in 3D:** Strictly Tocharian Xanadui syllabary (`KSign`), brass depth/wind-rose marks, Order of the Beacon sun-prism discs, and numeric customs tare stamps!

---

## 1. Existing Site Fit, Canon Coordinates & Gaps Resolved

### 1.1 Exact Coordinates, Reef Geometry & Climate (`east_isle-laid.json`, `xa_south_sites_mount.gd`, `xan-tune.js`)
- **Scale Model `5.1`:** **`px 864, 1501`** (East Channel reef islet; `xan-tune.js:109`, `SITES.json:202`).
- **Drawn Open-World Sphere Frame (`1:20`):** **`origin_sphere = [-233440.0, -67061.0]`**, `rot_rad = 0.0`, `mount_r = 5500 m`, `drop_r = 9500 m` (`east_isle-laid.json:6-9`).
- **Existing Stepped Masonry Bastion (`east_isle-laid.json:19-79`, NO `-ground.bin` terrain mesh):**
  - Waterline datum **`-520.0 m` ASL** (local **`y = 0.0 m`** = reef bastion deck **`Y_REEF = -516.6 m`**, so lake surface sits at local **`y = -3.4 m`**!).
  - **Main Reef Bastion Deck:** **`52.0 × 52.0 m`** (`x ∈ [-26, +26], z ∈ [-28, +24]`), battered dressed ashlar rising from `y = -7.9 m` lakebed to `y = 0.0 m` (`+3.4 m` over water).
  - **South Quay Apron:** **`24.0 × 14.0 m`** at `(0, +32)` (`y = -1.45 m`, `+1.95 m` over water), joined by a `5.0 m` wide central stone stair (`z = +28 -> +22`) + **SE Breakwater Mole (`5.5 × 28.0 m` at `(+22, +28)`, `ry = 0.35`, `y = -1.6 m`)**.
  - **Expanded Revamp Reef Footprint:** Preserves the exact `52 × 52 m` bastion core, south quay, and SE breakwater mole while extending a narrow **North Reef-Rock Causeway & Fog-Bell Spur (`z = -28 -> -52`)** (honoring `HAMLETS-PLAN.md:50-51`'s reef rock north of the isle!) and carving a navigable **Sub-Deck Oil Cistern & Tidal Boat-Vault (`y = -2.8 m`)** straight inside the ashlar plinth!
- **Climate & Atmospheric Profile:** **`1.71 atm`**, `26.9 °C` mean (`19.0–33.6 °C`), `1,152 mm/yr` rain, thick dawn lake mist, sudden travelling squalls (*cat's paws*), warm lotus shallows east (`lotus_koi_carp`, `mandarin_teal`, `shangri_crane`) plunging abruptly west/SW into the `924 m` abyss (`ice_lake_char`, `lake_sturgeon`, `giant_pike`, `lake_plesiosaur`)!

### 1.2 Existing Gaps in `east_isle-laid.json` Resolved by This Revamp
1. **Hollow-Less 5-Box Shell:** Replaces the 5 generic exterior shells (`xa_lighthouse`, `xa_customs_house`, `xa_poor_c`, `xa_wayside_shrine`, `xa_quay` with `stations: []` and `15` props) with **8 interconnected interior/exterior zones** — letting players climb every single spiral step of the **`36 m` octagonal Lighthouse** past the weighted clockwork well, oil-service room, Glazier optics bench, and shutter-signal gallery all the way to the rotating dual-beam turquoise dome!
2. **Untapped Dual-Jurisdiction Drama:** Stages the everyday choreography between **Sultan's Excise Customs** (inspecting unstamped gold/opals/opium/spirits on market barges) and **Order of the Beacon seconded Lamp-School monks** (who answer to the Yellow Monastery's Gold Prismarch and prioritize saving ships over collecting tax!).
3. **Zero Maritime & Plesiosaur Gameplay:** Adds live boat-signal flags, rotating Fresnel beam & shutter-searchlight telegraph, reef fog-bell counterweight, customs weighing beam, smuggling drop-cove below the bastion, and the keeper's **East-Deep Plesiosaur Sighting Ledger**!

---

## 2. The Grand-Interiors Brief (10-Point Architectural Worksheet)

1. **One-Sentence Thesis:**
   > *Lāiṭ-Hāus is a vertical stone lantern hammered straight into the jaws of Lake Erehwon's East Channel — an off-grid clockwork-and-moonglass lighthouse where Sultan's customs weigh market-barge bullion on the misty south quay, Order of the Beacon monks wind brass weights up a 36-meter octagonal stair to keep squall-blind barges off the reef, and keepers ring the bronze fog-bell whenever the solitary plesiosaur surfaces in the 924-meter deep off the breakwater.*

2. **Idea of Movement (One Line a Child Could Draw):**
   > **Step off the lake launch onto the South Quay beneath the saffron customs flag, pass the weighing beam into the Sultan's Customs House, slip down into the wave-lapping Tidal Boat-Vault & Oil Cistern beneath the reef deck, walk out to the mist-swept Wayside Shrine and North Reef Fog-Bell, and spiral 36 meters up the octagonal Lighthouse past the descending brass clockwork column into the blazing Moonglass Fresnel Lantern & Shutter-Signal Gallery.** Arrive at the **South Quay & Breakwater Mole (`-1.45 m`)** beside moored `xa_launch`, `xa_lake_barge`, and night-fishermonk `xa_dugout` craft, climb the `5 m` stone quay stair onto the **Bastion Plaza (`0.0 m`)** past the `Pilgrim_SafeConductTollPost`, step west into the two-story **Sultan's Customs & Excise House** (timber weighing beam, tare weights, contraband seizure cage, upper Excise Tally Office `+3.8 m`), descend the damp ashlar stair (`-2.8 m`) into the **Sub-Deck Oil Cistern, Ballast Cellar & Flooded Smuggler's Arch** (where water laps gently against weathered basalt ribs!), cross east to the **Keepers' & Fishermen's Quarter** (Beacon monks' dorm, fish-oil render & sturgeon smokehouse, net-mending boathouse), walk north along the sea-sprayed **Wayside Shrine & North Reef Fog-Bell Causeway** facing the East Deep, and finally enter the monumental **Octagonal Lighthouse Tower (`0.0 m` -> `+8.0 m` Clockwork Drum Floor -> `+16.0 m` Glazier Optics & Lamp-School Study -> `+24.0 m` Watch & Shutter-Signal Gallery -> `+30.4 m` Rotating Moonglass Fresnel Lantern under the Turquoise Bulb Dome!)**.

3. **Served & Serving Networks:**
   - **Served (Navigation, Excise & Worship):** South Quay & Breakwater Landing, Bastion Plaza, Customs Weighing Porch & Upper Excise Tally Office, Beacon Keepers' Refectory & Lamp-School Study, East-Deep Wayside Shrine, Lighthouse Watch & Shutter-Signal Gallery (`+24.0 m`), and Rotating Fresnel Lantern Room (`+30.4 m`).
   - **Serving (Off-Grid Energy, Optics & Maritime Defense):** **Central `28 m` Vertical Brass Clockwork Weight-Shaft** descending straight through the lighthouse's octagonal stone core (keeping the heavy moonglass prism carriage turning silently for 4 hours per winding — zero electricity!); **Sub-Deck Bulk Oil Cistern (`-2.8 m`)** piped via hand-cranked copper lift-pump to the `+24 m` service tank; **Reef Fog-Bell Pendulum Rig** at the North Spur; **Customs Seizure Vault**; and a **Half-Submerged Tidal Arch** beneath the SW corner of the bastion where night-fog smugglers float waterproof opium/opal skins on a lead line!

4. **Three Layers of Time:**
   - **Natural East-Channel Reef & Basalt Plinth:** Wave-scoured volcanic reef stone forming the dark sub-water foundation (`y = -7.9..0.0 m`) and jagged north shoal teeth.
   - **Sultanate Charter Lighthouse & Customs House:** Whitewashed Xanadui plaster with red *cholet* twig bands, gilt cornice corners, sun-and-moon medallions (`88g-xa-works.js:26, 325-360`), octagonal dressed-stone tower shaft crowned by a turquoise/lapis bulb dome and gilded finial (`87c-xa-erewhon.js:60-78`).
   - **Beacon Lamp-School & Smuggler-Watch Present:** Freshly installed **Glazier potch/moonglass prism lenses** gleaming inside the lantern, a brass **`beacon_shutter_searchlight`** bolted to the `+24.0 m` gallery rail for ship-to-shore customs codes, stacked untaxed spirit/opal seizure crates in the Customs cage, and a fresh chalk notch dated three nights ago on the **East-Deep Plesiosaur Sighting Board**!

5. **Visual & Cultural Laws:**
   - **Material & Colour Law:** Wave-darkened blue-grey ashlar seawalls, crisp whitewashed lime plaster, deep **Xanadu *cholet* ochre-red twig bands**, **Order of the Beacon golden-yellow** monk robes & lamp banners, **shimmering turquoise/lapis glazed lighthouse bulb dome**, gleaming brass Fresnel frames, warm oiled teak quay decking, and emerald-indigo Lake Erehwon water (`-3.4 m`)!
   - **Strict 3-Tier Lighting Law:**
     1. **Warm Misty Lake Morning / Golden-Hour Dusk** (signature dusk-fog showcase!) with long sun rays cutting across turquoise dome tiles and wet quay stones.
     2. **Warm Focused Oil-Lamp & Brass Task Glow** inside the Customs Tally Hall, Keepers' Study, and wave-reflected Tidal Oil Cistern (`<= 26/32` active lights).
     3. **Blazing Warm-Gold Dual Rotating Fresnel Beam (`0xfff0c0`) & Shutter-Searchlight Cone** bursting cleanly from `+30.4 m` across the dark East Channel mist!

6. **One Object Met Three Times (plus Silent Storytelling Devices):**
   - **The Wax-Capped Blue-Glass Smuggler's Float (`"East-Deep Drift Buoy"`):**
     1. Confiscated and tagged with a saffron customs seal inside the **Excise Tally Office (`Z2`)** — an empty buoyant blue-glass fishing float with a screw-cap big enough to hold unstamped Lightwall opals!
     2. Bobbing quietly on a submerged hemp lead-line clipped to an iron ring inside the **Wave-Lapping Tidal Smuggler's Arch (`Z4`, `-2.8 m`)** right beneath the customs clerk's own floorboards!
     3. A matching **blue-glass lens filter** tucked secretly inside the **Shutter-Signal Lantern box at `+24.0 m` (`Z7`)** — revealing that one junior customs watchman flashes a single blue blink during foggy nights to wave contraband dugouts cleanly past the reef!
   - **Silent Storytelling Devices:**
     - **The Descending Brass Weight Gauge:** Painted depth rings inside the lighthouse stair shaft show how many hours of rotation remain before the iron-and-brass pendulum weight hits the `-2.8 m` sub-deck cushion — making off-grid labor tangible on every floor!
     - **Offerings at the East-Deep Shrine (`Z5`):** Dried `lake_sturgeon` fins, blue lotus petals, and tiny carved wooden long-necked lake beasts laid gently before the wayside shrine facing `px 862, 1502`!

7. **Human Scale & Clearances:** Wide `5.0 m` quay stair; octagonal lighthouse spiral stair `1.5 m` clear tread width (`rise <= 0.19 m / tread >= 0.30 m`) wrapping cleanly around the open brass weight-well with iron safety balustrades so players can look straight down `30 m`! Doors `>= 1.6 m × 2.5 m`, zero doorways blocked (`>= 1.2 m`).

8. **Acoustics, Smell & Tactile Atmosphere:** Constant rhythmic lap of Lake Erehwon waves echoing up inside the `-2.8 m` Tidal Arch; heavy tick-clunk of the brass clockwork escapement echoing down the `36 m` stone tube; crisp salt-free freshwater mist, smoked sturgeon, refined kerosene oil, and warm butter-tea; deep resonant toll of the North Reef Fog-Bell rolling over the `924 m` deep!

9. **Hero Orthographic Section Cuts (Shots 19–20):**
   - **Shot 19 (N–S Vertical Tower & Quay Slice — THE SHOWSTOPPER!):** Slices clean from **North Reef Fog-Bell Spur -> Full `36 m` Octagonal Lighthouse (Sub-Deck Oil Cistern `-2.8 m` -> Clockwork Drum `+8 m` -> Optics Study `+16 m` -> Shutter Gallery `+24 m` -> Rotating Fresnel Lantern `+30.4 m` -> Turquoise Bulb Dome `+36 m`!) -> Bastion Plaza -> South Quay & Moored Lake Barge**!
   - **Shot 20 (E–W Bastion & Tidal-Arch Slice):** Slices cleanly from **Sultan's Customs & Excise House (Ground Weighing Hall + Upper Tally Office + Tidal Smuggler's Arch `-2.8 m` directly underneath!) -> Central Plaza -> Keepers' & Boatmen's Boathouse -> SE Breakwater Mole**!

10. **Strict Canon & Safety Laws:** Strictly **non-electrified** lighthouse (oil + clockwork + Glazier moonglass optics!); zero English in 3D; zero code identifiers in UI prompts; `coplanar.py --min=0.50` = `0` pairs across all 8 zones.

---

## 3. Master 8-Zone Spatial Plan & Step 1 Arithmetic Gates

| Zone # | Zone ID & Name | Local Footprint (`x, z` m) | Floor Elev (`y` m) | Ceiling / Height | Key Rooms (30 total) | Signature Lighting Law |
|---|---|---|---|---|---|---|
| **Z1** | `lh_quay` — South Quay, Breakwater Mole & Moored Craft | `x ∈ [-24, +34], z ∈ [+20, +48]` | `-1.45` / `-1.6` | Open sky (water `-3.4 m`) | South Quay Apron (`xa_quay`), Central `5 m` Stone Stair, SE Breakwater Mole, Moored `xa_launch`, `xa_lake_barge` & Night Fishermonk `xa_dugout`, `Pilgrim_SafeConductTollPost` | Misty golden lake reflection + quay oil bollards |
| **Z2** | `lh_customs` — Sultan's Customs & Excise House | `x ∈ [-26, -4], z ∈ [-4, +22]` | `0.0` / `+3.8` | `3.6 m` / `3.8 m` | Customs Weighing Porch (timber weighing beam & tare weights), Cargo Inspection Hall, Contraband Seizure Cage, Upper Excise Tally Office (`+3.8 m`, saffron flagpole balcony) | Bright south lake daylight + warm brass ledger lamps |
| **Z3** | `lh_keepers` — Keepers' & Fishermen's Quarter | `x ∈ [+6, +26], z ∈ [-6, +22]` | `0.0` / `+3.6` | `3.4 m` / `3.6 m` | Beacon Lamp-School Keepers' Refectory & Dorm, Sturgeon Smokehouse & Oil-Render Shed, Net-Mending Boathouse & Slipway, Island Fishermen's Tea Porch | Warm hearth & oil-lamp glow + sunlit whitewashed plaster |
| **Z4** | `lh_cistern` — Sub-Deck Oil Cistern & Tidal Smuggler's Arch | `x ∈ [-24, +14], z ∈ [-24, +18]` | `-2.8` | `2.4 m` barrel vault | Stone Bilge Stair, Bulk Refined-Oil Cistern & Copper Hand-Pump, Clockwork Weight-Pit Cushion, **Wave-Lapping Tidal Smuggler's Arch** (blue-glass float on hemp line!) | Shimmering emerald lake-water caustic bounce + dim caged hurricane lantern |
| **Z5** | `lh_reef_shrine` — East-Deep Wayside Shrine & North Reef Fog-Bell | `x ∈ [-18, +24], z ∈ [-52, -24]` | `0.0` / `-1.2` | Open sky (`4 m` shrine) | East-Deep Wayside Shrine (`ei.shrine`, plesiosaur offerings), North Reef Rock Causeway, Brass Pendulum Fog-Bell Pavilion, East-Deep Observation Bench (facing `px 862, 1502`) | Dramatic open sky, mist drift & warm shrine butter-lamps |
| **Z6** | `lh_tower_low` — Lighthouse Base, Spiral Core & Clockwork Drum | `x ∈ [-10, +10], z ∈ [-22, -4]` | `0.0` / `+8.0` / `+16.0` | `8.0 m` / `8.0 m` | Heavy Oak Sea-Door Vestibule, Winding Capstan & Brass Weight-Shaft (`0.0 m`), **Clockwork Gear-Drum Room (`+8.0 m`)**, **Beacon Lamp-School Optics Bench & Plesiosaur Sighting Log (`+16.0 m`)** | Narrow slit windows + warm brass bench lamps + vertical shaft light |
| **Z7** | `lh_watch_gallery` — Watch Room & Shutter-Signal Gallery | `x ∈ [-11, +11], z ∈ [-23, -3]` | `+24.0` | `5.8 m` + open walk | Day-Tank Oil Service Room, Duty Keeper's Bunk & Logbook Desk, Corbelled Octagonal Stone Walkaround Gallery, **`beacon_shutter_searchlight` Signal Post** (with secret blue filter!) | Panoramic 360° horizon sky + bright signal beam flare |
| **Z8** | `lh_lantern_dome` — Rotating Moonglass Fresnel Lantern & Turquoise Dome | `x ∈ [-9, +9], z ∈ [-21, -5]` | `+30.4` | `5.6 m` glazed dome (apex `+36 m`) | Iron-Column Glazed Lantern Chamber, Multi-Wick Oil Burner & **Hand-Ground Glazier Moonglass Fresnel Carriage**, Mercury-Free Brass Roller Track, Turquoise/Lapis Bulb Dome Ceiling | **Blazing warm-gold dual rotating beam (`0xfff0c0`)** refracting across moonglass prisms! |

---

## 4. Interactive Gameplay: 19 Physical-Verb Gadgets & 3 Cross-Zone Links

### 19 Physical-Verb Gadgets
1. **South Quay Mooring Bollard & Harbor-Flag Halyard** (`Z1`) — hoist clear-channel, squall-warning, or customs-hold pennant flags.
2. **Market-Barge Cargo Manifest Chest** (`Z1`) — inspect `round.south-east` freight (Māiti-Phāuntan sulfur, Plēzhar-Dōm pottery, Ṭī-Ṭeras tea, Sēkrid-Rībhar grain).
3. **`Pilgrim_SafeConductTollPost` Stamp Pillar** (`Z1`) — inspect pilgrim ferry safe-conduct seal for Grēṭ-Āil & Azure Dream launches.
4. **Customs Timber Weighing Beam & Brass Tare Weights** (`Z2`) — balance a suspiciously heavy pottery jar against standard weights to uncover hidden untaxed bullion!
5. **Customs Excise Ledger & Trade Desk (`KMoney`)** (`Z2`) — buy smoked sturgeon, boat-lantern oil, charts, and pay/inspect lake excise dues.
6. **Contraband Seizure Cage & Tagged Blue-Glass Float #1** (`Z2`) — inspect confiscated blue-glass opal floats and unstamped spirits.
7. **Beacon Keepers' Samovar & Smoked-Sturgeon Rack** (`Z3`) — grab hot butter-tea & smoked lake sturgeon (`KInventory` rations).
8. **Fishermen's Net-Winch & Reef Sounding Lead** (`Z3`) — examine hand-marked fathom knots showing the sheer drop from `4 m` reef to `924 m` East Deep!
9. **Sub-Deck Oil Cistern Copper Lift-Pump** (`Z4` `-2.8 m`) — crank pressurized refined oil up the brass pipe to the `+24 m` service tank (**Cross-Zone Link #1**).
10. **Tidal Smuggler's Arch Hemp Line & Blue-Glass Float #2** (`Z4` `-2.8 m`) — haul up the waterlogged contraband buoy hidden right under the customs pier!
11. **East-Deep Wayside Shrine & Butter-Lamp Tray** (`Z5`) — place a lotus petal or fish offering beside the carved "Old Neck" wooden fetishes.
12. **North Reef Pendulum Fog-Bell Rope** (`Z5`) — strike the heavy bronze fog-bell across the misty East Channel (**Cross-Zone Link #2**).
13. **East-Deep Spyglass Pedestal (Facing `px 862, 1502`)** (`Z5`) — peer SW across the dark `924 m` abyss for the breaching silhouette of Lake Erehwon's solitary **`lake_plesiosaur`**!
14. **Tower Base Clockwork Winding Capstan** (`Z6` `0.0 m`) — heave the iron capstan bars to hoist the brass counterweight back up the `28 m` core shaft (**Cross-Zone Link #3**).
15. **Clockwork Escapement Gear-Drum Brake** (`Z6` `+8.0 m`) — toggle/inspect the heavy brass gear train governing the lantern's `12`-second sweep cadence.
16. **Lamp-School Optics Bench & Glazier Moonglass Prism Tray** (`Z6` `+16.0 m`) — polish/inspect hand-ground potch/moonglass prism facets & read the **East-Deep Plesiosaur Sighting Logbook**.
17. **Watch-Gallery Shutter-Searchlight (`beacon_shutter_searchlight`) & Hidden Blue Filter** (`Z7` `+24.0 m`) — clack brass Venetian shutter louvers to flash customs code across the channel; discover the concealed blue-glass smuggling filter!
18. **Watch-Gallery Anemometer & Squall-Barometer** (`Z7` `+24.0 m`) — read live Lake Erehwon barometric pressure (`1.71 atm`) and cat's-paw squall gusts.
19. **Multi-Wick Oil Burner & Fresnel Trim Wheel** (`Z8` `+30.4 m`) — trim the five concentric wicks and adjust the rotating moonglass reflector hood!

### 3 Cross-Zone Mechanical Links
1. **Sub-Deck Oil Lift-Pump (`Z4` `-2.8 m`) -> Day-Tank Sight-Glass (`Z7` `+24.0 m`) & Lantern Intensity (`Z8` `+30.4 m`):** Pumping oil underground physically raises the brass sight-glass float on the `+24 m` gallery and brightens the `+30.4 m` rotating Fresnel flame!
2. **North Reef Fog-Bell (`Z5`) -> East-Channel Boats (`Z1`) & Distant Plesiosaur Ripple (`Z5`):** Ringing the fog-bell triggers moored boatmen to answer with horn-blasts and—at dusk/mist—raises a distant dark silhouette ripple out over the SW deep (`px 862, 1502`)!
3. **Tower Base Winding Capstan (`Z6` `0.0 m`) -> Clockwork Weight Height (`Z6` `+8 m`/`+16 m`) & Fresnel Rotation (`Z8` `+30.4 m`):** Winding the ground-floor capstan visibly hoists the brass counterweight column up through every floor of the octagonal stair shaft and speeds the `+30.4 m` Fresnel carriage into crisp rhythmic rotation!

---

## 5. Real Character Models (`KratorSimCrowd` MPFB2), `KMover` & 7-Day Schedule

- **Population:** **56 embodied, named MPFB2 NPCs** (`KratorSimCrowd` verified `xanadu` 1K PBR tiers + sculpted `lh_folk.gd` cloud-VM fallback) driven by **`KMover`/`KTownWalk` at `KGamePace` (`0` catchups over 7.5-day sim)**:
  - **Order of the Beacon Seconded Lamp-School Keepers (`12`):** Chief Keeper (Master of the Light), 4 Senior Keepers, 5 Lamp-School Apprentices (`monk_yellow` / `priest` saffron-gold robes), 2 Glazier-trained Optics Attendants (`glazier_mara` / `craft_jeweller`).
  - **Sultan's Customs & Excise Detachment (`14`):** Chief Excise Officer (`sultan_court` / `mint_assessor`), 4 Tally Clerks (`warehouseman` / `town`), 6 `askari` quay sentries (incl. the nervous junior watchman holding the blue-glass filter!), 3 Launch Boatmen (`town`).
  - **Island Fishing Hamlet (`18`):** Reef fishermen, sturgeon smokers, net-menders, boatwrights (`craft_carpenter`, `craft_weaver`, `town`, `peasant`).
  - **Visiting Channel Traffic (`12`):** `round.south-east` & `round.north-east` market-barge skippers (`twohorns_factor`, `warehouseman`), night-fishermonks (`monk_blue` from Grēṭ-Āil), and Grēṭ-Āil pilgrim launch passengers!
- **7-Day Embodied Schedule:**
  - **Manḍē (1):** Morning mist fog-bell watch (`06:00–08:30`), `round.south-east` sulfur & pottery barge customs weighing (`10:00–14:00`), clockwork winding shift (`17:30`).
  - **Tyusḍē (2):** Glazier moonglass prism cleaning & wick trimming (`09:00–12:00`); oil-barge resupply pumped down into `-2.8 m` Sub-Deck Cistern (`13:00–16:00`).
  - **Vensḍē (3 — PHĒR FAIR-BOAT RUSH!):** Heavy `loop.pher.fair-east` traffic funnels past the East Channel (`08:00–17:00`); double customs tally clerks on South Quay; busy shutter-searchlight coordination!
  - **Tarsḍē (4):** Lamp-School Apprentice exam in `+16 m` Optics Study (`10:00–13:00`); East-Deep shrine lotus & sturgeon offerings (`17:00`).
  - **Firaiḍē (5):** Sēkrid-Rībhar / Ālph bullion-and-grain convoy transit check (`09:00–15:00`); heightened askari patrol on breakwater.
  - **Sa'arḍē (6 — PHĒR FAIR-BOAT PEAK & NIGHT FOG VIGIL!):** Second fair-day rush by day (`08:00–16:00`), followed by dramatic **Dusk/Night Rotating Fresnel Beam & Secret Blue-Filter Watch (`19:30–23:00`)** — peak moment to catch the smuggling signal!
  - **Sanḍē (0):** Calm sunrise prayer-chant from `+24 m` gallery by Beacon monks, night-fishermonks resting dugouts at South Quay, quiet plesiosaur-log review at North Spur.

---

## 6. Asset Reuse, Meshy Authorization, Open-World Fit & Verification Gates

- **Reused Canon Assets:** `beacon_shutter_searchlight.glb` (`godot/data/xanadu/`), `Pilgrim_SafeConductTollPost` (`pilgrimage_diplomacy_trailside_kit.glb`), `xa_launch`, `xa_lake_barge`, `xa_dugout`, `kits/xanadu/` octagonal stone tower, turquoise/lapis bulb dome, *cholet* twig-band customs house (`88g-xa-works.js`), `godot/data/props/trade/` (`sulfur_block_stack`, `tea_chest`, `silk_bolt_stack`, `coin_bag_strongchest`, `container_grain_bin`).
- **Meshy Textures & Hero Props (Owner-Authorized):** Ideal Meshy slots: (1) brass-and-moonglass **Octagonal Fresnel Prism Carriage**, (2) **Clockwork Escapement Gear-Drum & Weight Capstan**, (3) carved **Sun-and-Moon Gilt Customs Portal Crest**, and (4) **Weathered Wooden "Old Neck" Plesiosaur Shrine Fetishes**. Document exact slots in `README.md` with sculpted procedural/lathed fallbacks.
- **Open-World Integration:** Mounts 1:1 into `xa_south_sites_mount.gd` replacing `east_isle-laid.json` at `origin_sphere = [-233440.0, -67061.0]` over `-520.0 m` Lake Erehwon, preserving `xs_south_shore_sites_walk_test.gd`!
- **Verification Gates (`grand-interiors` Steps 1–12):** `audit_plan.py` (`0` faults incl. off-grid oil/clockwork verification & spiral stair ergonomics), `lake_lighthouse_plan_test.gd` (`0` faults), `lake_lighthouse_sim_test.gd` (`56/56` MPFB2 outfits/clips, 7.5-day `KMover` `0` catchups, `0` `KMoney` residuals, `KQuestFlags` neg+pos PASS), `lake_lighthouse_walk_test.gd` (100% rooms flooded from `-2.8 m` Tidal Arch to `+30.4 m` Fresnel Lantern, `leaks=0`, `LookAudit: holes=0, backs=0, insides=0`, 19 gadgets + 3 links PASS), `coplanar.py --min=0.50` (`0` pairs across all 8 zones), 20-shot suite incl. dusk rotating Fresnel beam + both cuts, and Fresh Blind Critic **`VERDICT: PASS`** (`>= 8.0`, `0` P0s).

---

## 7. Opt-In Role-Flag & Generic-Fallback Dialogue Contract (`core/quest/`)

Per [`spec_core_quest_role_flags.md`](spec_core_quest_role_flags.md), `Lāiṭ-Hāus` **defaults to generic stranger mode (`flags = {}`)**; travelers may walk the quay, trade smoked fish, visit the shrine, and climb to the public watch balcony, while customs-manifest cross-audits, Glazier lens tuning, and the hidden blue-glass smuggling investigation require registered flags in `core/quest/role_flags.json` & `core/quest/roles/lake-island-lighthouse.json`:

| Role / Event Gate (`core/quest/roles/lake-island-lighthouse.json`) | Required Opt-In Flag(s) | Conferred By | Role-Gated Dialogue / Activity | Default Generic Fallback (`flags = {}`) |
|---|---|---|---|---|
| `lait_haus.customs_manifest_audit` | `quest.landing_harbor_manifest` OR `quest.lait_haus_customs_seal` OR `quest.strongbow_messenger` | Lower-Lake manifest quest, customs seal, or Strongbow dispatch | Chief Excise Officer unlocks the Contraband Seizure Ledger, cross-checks Lower-Lake bullion discrepancies & grants priority launch charter | Standard polite quay tariff notice and lake ferry schedule |
| `lait_haus.boatman_plesiosaur_log` | `origin.lake_boatman` OR `event.lait_haus_blue_float_found` | Lake-Oarsman origin or hauling Blue Float #2 from the Tidal Arch | Chief Keeper & fishermen share the sealed **East-Deep Plesiosaur Sighting Log**, reef soundings, and private smuggling watch duties | Friendly lakeshore weather chat and polite reminder to mind the slippery breakwater stones |
| `lait_haus.moonglass_optics_tuning` | `origin.glazier_apprentice` | Glazier PC origin | Beacon Lamp-School Master invites PC into the `+30.4 m` Fresnel carriage to align potch/moonglass prism facets & discuss Lightwall melt quality | Courteous warning not to touch the hot lamp wicks or polished brass rails |

- **QA & Automated Test Gate:** `lake_lighthouse_sim_test.gd` MUST assert both **negative** (`flags = {}` -> generic boatman/customs greeting & locked seizure ledger) and **positive** (`--role-flag=quest.landing_harbor_manifest` & hauling Blue Float #2 -> unlocks customs cross-audit & plesiosaur/smuggling watch!).
