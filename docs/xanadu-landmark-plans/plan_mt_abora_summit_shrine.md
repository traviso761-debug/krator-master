# Summit of Mt. Abora Pilgrimage Shrine — Blueprint Plan
### *The Damsel's Dulcimer Sanctuary, the Eight-Spoked Caldera Kora & the Mirror of the Dome in Air* (`godot/mt_abora_shrine.tscn`)

A standalone, walkable Godot 4.7.2 grand alpine-volcanic sanctuary crowning the **summit caldera rim of Mount Abora (`px 840.25, 1498.4`, drawn `(-208, -3112)` on Grēṭ-Āil)** — rising **`+3,000 m`** straight out of Lake Erehwon (`-520 m` ASL) directly on **Sultan's Boulevard's sacred north meridian** behind Erehwon's Pleasure Dome! Built right onto the untouched summit terminus of the already-routed **`xd.trail.abora`** pilgrim switchback trail (`godot/krator/xa_region_ground.gd:2495-2630`), this 8-zone volcanic-rim sanctuary honors the literal scriptural heart of Xanadu's faith (*Gīt*, the Song of the Decree — *"A damsel with a dulcimer... Singing of Mount Abora"*). Co-stewarded by **Order of the Azure Dream** monks from Grēṭ-Āil (`12.4 km` SE), **Damsel Cantors**, and visiting **History Monk / Glazier** ephemeris keepers, the shrine hugs the dark andesite rim of Mt. Abora's **`640 m` extinct volcanic crater**, uniting an open-air **Eight-Spoked Pan-Prismarchy *Kora* Ring**, a wind-sheltered **Dulcimer Resonance Rotunda** cantilevered out over the still reed-ringed **Crater Lake ("Mirror of the Dome in Air")**, a **Station-Watch Armillary & Moonglass Prism Deck** tracking the orbital Station's **`2.4689 h`** passes reflected straight in the crater water below, a **Pilgrims' Butter-Tea & Warm-Milk Refuge**, and a **Volcanic Fumarole-Warmed Prayer-Wheel Tunnel** carved straight through the caldera crest!

> **CRITICAL CANON PHYSICS REALITY CHECK (Verified from `catch_bowl_network.gd` & `xanadu_open.gd`):**
> - **NOT Hypoxic & NO Permanent Glacier!** Because Krator's sea-level pressure is `1.60 atm` (`1.71 atm` at Lake Erehwon) and thin-air sickness only begins below `0.60 atm` (`> ~7,850 m`), **Mt. Abora's 1:1 summit (`+2,480 m` ASL) sits at `1.174 atm` (`118.9 kPa`)** — Earth-plus dense air! It also sits **`161 m` below tree line (`+2,641.3 m`)** and **`1,025 m` below winter snowline (`+3,505 m`)**.
> - **True Environmental Challenge:** Pilgrims experience an exhilarating **`-0.53 atm` (`-31%`) ear-popping pressure drop** and **`-19.5 °C` temperature plunge** climbing `3,000 m` up the switchbacks from sweltering `26.9 °C` Lake Erehwon to crisp, wind-whipped **`+7.4 °C` mean / `-7.0 °C` winter pre-dawn rime-frost nights** across bare volcanic andesite, wind-bent scrub, and the **still reed-ringed summit crater lake** (`ABORA_CRATER_R = 320 m`)! Emphasize **cold-wind shelter, climbing stamina recovery, hot spiced milk/honey & butter-tea braziers, and crystal acoustic stillness** — never oxygen tanks or polar glaciers!
> - **Zero English in 3D:** Strictly Tocharian Xanadui syllabary (`KSign`), Eight-Spoked Broken Wheel reliefs, dulcimer harmonic ratios, and Station azimuth marks!

---

## 1. Existing Site Fit, Canon Coordinates & Gaps Resolved

### 1.1 Exact Coordinates, Dual-Scale Elevation & Trail Terminus (`edit_546_abora.py`, `bake_drawn_ground.py`, `xanadu_open.gd`)
- **Scale Model `5.1` (1:1):** Center **`px 840.25, 1498.4`** on Grēṭ-Āil (`ABORA = [-240000.0, -84000.0]` sphere m), **`19.1 km` N (`4.5°` W of N)** of Erehwon (`edit_546_abora.py:39-58`). 1:1 summit elevation **`+2,480 m` ASL** (`+3,000 m` over `-520 m` Lake Erehwon); `R = 8.5 km` Atitlán-style stratovolcano with radial spurs & gullies, safely clearing Grēṭ-Āil's Azure Dream Monastery (`12.4 km` SE) and High Kora (`9.2 km` ESE).
- **Drawn Open World (`godot/xanadu_open.tscn --drawn`):** **`ABORA ≈ Vector2(-208.0, -3112.0)`** scene m relative to Erehwon `(0, 0)` (`xanadu_lakes_test.gd:15`).
  - **Extinct Caldera & Summit Crater Lake (`bake_drawn_ground.py:70-79, 806-845`, `01-TERRAIN-WORLD.md:404-408`):** Crater rim radius **`320.0 m`** (`~640 m` diameter), **`rim_mean = +493 m` ASL (`+1,013 m` over lake)**, `rim_low = +412 m`, crater floor `+299 m`, **reed-ringed summit crater lake** sitting `>= 8 m` below the lowest rim notch (never spills!).
- **Pre-Routed Pilgrim Trail (`xd.trail.abora`, `xa_region_ground.gd:2495-2630`, `xanadu_trail_test.gd`):** A `2.8 m`-wide graded switchback trail (`>= 6` switchbacks, grade `p95 < 0.16`) ALREADY climbs from Abora's south shore (facing Erehwon) directly to the **caldera rim's highest point** (`metrics["abora_trail"]["summit"]`) — where **ZERO structures** currently stand!
- **Climate, Flora & Wildlife:** Annual mean **`+7.4 °C`** (`+15.3 °C` summer / `-0.5 °C` winter / `-7.0 °C` winter pre-dawn rime-frost), **`1.174 atm`** (1:1) / `1.504 atm` (drawn). Bare dark volcanic andesite/tuff/scoria rim, wind-bent scrub (`forest_thin` radius `2,400 m`), **reeds ringing the crater lake**, and `cloud_belt_escarpment` wildlife (`golden_takin`, `cloud_musk_deer`, `red_panda`, `eared_pheasant`, `bone_eater` soaring over the outer crags)!

### 1.2 Gaps Resolved by This Blueprint
1. **Empty Summit Terminus:** Gives climbers who conquer `xd.trail.abora`'s switchbacks a breathtaking, deeply playable architectural reward perched right on the south-rim highest crest — framing BOTH the **360° Erehwon/Pleasure Dome/Lake panorama south** AND the **emerald-indigo Crater Lake bowl north**!
2. **Scriptural Anchor for *Gīt* & All Eight Prismarchy Spokes:** Brings *"The Damsel with a Dulcimer before Mount Abora"* (canon Citadel painting!) to physical architectural life as a pan-Prismarchy pilgrimage sanctuary welcoming all 8 spokes (Azure Dream, Saffron/Historians, Gold/Beacon, Crimson/Sekriḍ, Violet, Turquoise, White, Green) without duplicating Grēṭ-Āil's own Azure Dream Monastery!
3. **Live Station-Transit & Crater-Lake Mirror Gameplay:** Wires the **`2.4689 h`** orbital Station cycle directly into the sanctuary's **Moonglass Sighting Armillary** and the **Dulcimer Cantors' Resonance Rotunda** — letting pilgrims witness the broken torus reflected whole across the still crater lake!

---

## 2. The Grand-Interiors Brief (10-Point Architectural Worksheet)

1. **One-Sentence Thesis:**
   > *The Summit Shrine of Mount Abora is a wind-carved stone amphitheatre of song and sky perched between two mirrors — where exhausted pilgrims emerge from the switchback climb into butter-tea warmth, circle eight Prismarchy spokes with eyes lowered, and step out onto a cantilevered basalt dulcimer rotunda to hear the Song of the Decree echo across the 640-meter volcanic crater lake as the broken Station glides overhead.*

2. **Idea of Movement (One Line a Child Could Draw):**
   > **Crest the final switchback of `xd.trail.abora` through the South Meridian Gate framing Erehwon far below, warm your numb fingers in the Pilgrims' Butter-Tea & Honey-Milk Refuge, walk three clockwise *kora* circuits past the Eight Prismarchy Spoke-Chortens, tunnel through the rock-cut Prayer-Wheel Gallery beneath the caldera lip, emerge onto the dramatic Cantilevered Dulcimer Rotunda hovering above the Crater Lake, climb the Station-Watch Armillary Spire, and descend the lava-cut stair to the Reed-Ringed Crater Mirror Pier.** Step off **`xd.trail.abora`** (`-3.2 m` approach apron) through the wind-breaking **Meridian Arrival Arch (`0.0 m`)** aligned precisely south toward Erehwon's Pleasure Dome, turn west into the sunken, thick-walled **Pilgrims' Refuge & Butter-Tea Hearth** (hot spiced milk, honey-libation prep, wool cloaks, dry stone bunks against `-7 °C` winter nights), walk clockwise around the open-air **Eight-Spoked Broken-Wheel *Kora* Court** (eight radial low wind-walls holding eight color-banded Prismarchy stone *chortens* and turning copper prayer wheels), duck under the dark basalt lintel into the **Rock-Cut Prayer-Wheel & Acoustic Whisper Tunnel (`-2.4 m`)** bored straight beneath the crest ridge (lined with 16 spinning brass *Gīt* cylinders singing softly in the draft!), burst out on the **north inner crater lip** into the soaring **Cantilevered Dulcimer Resonance Rotunda (`0.0 m`, wood-lined parabolic acoustic shell open toward the `640 m` crater lake!)**, ascend the curved outer stair (`+5.6 m`) to the **Station-Watch Armillary & Glazier Moonglass Sighting Deck** (commanding 360° views of Erehwon, Phēr, Lāiṭ-Hāus, Flashing Eye volcano, and the Station zenith!), visit the quiet **Cantors' & Azure-Dream Monks' Cliff Cloister** east, and descend the zig-zag **Andesite Crater Stair (`-8.4 m`)** down toward the serene **Crater-Edge Mirror Terrace & Blue-Lotus Libation Pool**!

3. **Served & Serving Networks:**
   - **Served (Pilgrimage, Liturgy & Contemplation):** South Meridian Arrival Gate (`xd.trail.abora` terminus), Pilgrims' Butter-Tea Refuge & Warm-Milk Cloister, Open-Air Eight-Spoked *Kora* Court, **Cantilevered Dulcimer Resonance Rotunda**, **Station-Watch Armillary Spire (`+5.6 m`)**, and Lower Crater-Edge Mirror Terrace (`-8.4 m`).
   - **Serving (Wind-Defense, Acoustics & Ephemeris):** **Aerodynamic Battered-Andesite Wind-Baffles & Turf-Sodded Storm Parapets** deflecting biting summit gales cleanly over the *kora* walkers; **Tuned Cedar-and-Basalt Acoustic Soundboard Ribs** under the Rotunda floor projecting plucked dulcimer notes out across the `640 m` caldera amphitheatre; **Passive Volcanic-Crest Geothermal Vent Shaft** (gentle warm breath rising from deep dormant rock fissures beneath `-2.4 m` Refuge hearth, keeping winter milk-cisterns unfrozen without heavy timber hauling!); **Pack-Mule & Supply Hoist Davit** on the SE switchback lip hauling honey, milk-curd, yak/takin wool, and tea up from Grēṭ-Āil's south landing; and the **History Monk / Glazier Ephemeris Desk** recording Station azimuth transits!

4. **Three Layers of Time:**
   - **Dormant Volcanic Caldera Crest:** Raw fractured dark andesite, ruddy scoria strata, basalt scree benches, and the ancient natural caldera rim holding the reed-ringed crater lake.
   - **Early Decree *Kora* & Eight Chortens:** Cyclopean dry-laid volcanic ashlar ring, eight weathered color-banded stone *chortens* (Blue, Saffron, Gold, Crimson, Violet, Turquoise, White, Green), and time-worn brass prayer wheels polished bright by centuries of pilgrims' palms.
   - **Living Damsel-Cantor & Glazier-Ephemeris Present:** Freshly strung cedar-and-brass **Grand Summit Dulcimer** inside the cantilevered acoustic rotunda, gleaming **Glazier potch/moonglass Station-sighting vanes** mounted on the `+5.6 m` armillary, prayer ribbons fluttering horizontally in the crest breeze, and freshly poured **honey-and-milk clay libation bowls** beside the crater mirror pool!

5. **Visual & Cultural Laws:**
   - **Material & Colour Law:** Deep charcoal volcanic andesite (`#36383d`), warm ochre-red tuff accents (`#8c4a34`), weathered Himalayan cedar soundboards (`#7a5436`), gleaming hammered brass prayer wheels & armillary rings, **Azure Dream deep cobalt-blue (`#254e8a`)** cloth & lotus trim, subtle **eight-spoke Prismarchy colored enamel medallions** (Blue, Saffron, Gold, Crimson, Violet, Turquoise, White, Green) on each chorten, and **crystalline alpine sky & sapphire crater-lake reflections**!
   - **Strict 3-Tier Lighting Law:**
     1. **Blindingly Pure High-Rim Daylight (`1.174 atm`, crisp shadows, zero valley haze)** across the open *kora* court, Eight Chortens, and `+5.6 m` Armillary Spire!
     2. **Warm Hearth-Amber, Butter-Lamp & Beeswax Glow** inside the sunken Pilgrims' Refuge, Rock-Cut Prayer-Wheel Tunnel (`-2.4 m`), and Cantors' Cloister (`<= 26/32` lights).
     3. **Silver-Cyan Station-Pass Sky Reflection & Glazier Prism Refraction** streaming into the **Cantilevered Dulcimer Rotunda** during the live **`2.4689 h` Station overhead pass** (mirroring Gārdans-Brāit's proven ephemeris lighting system)!

6. **One Object Met Three Times (plus Silent Storytelling Devices):**
   - **The Broken Eight-Spoked Brass Dulcimer Bridge (Missing Its 8th Spoke — *The Unmended Song*):**
     1. Painted cleanly on the **Meridian Gate's stone relief** — an eight-spoked wheel with one open gap, pointing north straight across the crater toward the broken Station in the sky.
     2. Mounted as a real **aged brass 7-bridge resonant harp-frame** inside the **Cantilevered Dulcimer Rotunda (`Z5`)**, where the **8th string-peg sits deliberately bare** so pilgrims must supply the missing harmonic note by voice or prayer wheel!
     3. Cast in miniature inside the **History Monk's Ephemeris Desk (`Z6`, `+5.6 m`)** — a tiny removable 8th brass sighting-vane inscribed with a **Saffron/Gārdans-Brāit transit calibration mark** linking Mt. Abora's caldera meridian directly to Gārdans-Brāit's Triplets (`godot/gardans_brait_shrine.tscn`)!
   - **Silent Storytelling Devices:**
     - **Lowered-Eye *Kora* Paving:** The clockwise *kora* path is inlaid with subtle carved lotus-and-wheel flagstones directly underfoot so pilgrims walking canonically **with eyes lowered** (`LORE.md:618`) read the Song through stone rhythm rather than staring ahead!
     - **Climbers' Cairn of Walking Staves:** Just inside the South Meridian Gate stands a cedar rack bristling with notched lakeside walking staves and wool-wrapped pilgrimage gourds left by travelers catching their breath after the `3,000 m` climb.

7. **Human Scale & Clearances:** Trail arrival gate `3.0 m × 3.4 m` matching `xd.trail.abora` (`2.8 m` tread); *kora* ambulatory `3.4 m` wide (smooth clockwise flow); volcanic tunnel `2.6 m × 2.8 m` clear vault; crater-edge stair `2.2 m` wide with solid `1.15 m` basalt parapet rails (`rise <= 0.19 m / tread >= 0.30 m`) so nobody slips down the caldera wall!

8. **Acoustics, Smell & Tactile Atmosphere:** Constant rush of cool alpine wind whistling over the battered andesite wind-baffles, dropping abruptly into magical stillness inside the sunken Refuge and acoustic Rotunda; crystalline silver-bell sustain of hammered dulcimer strings resonating across the `640 m` crater lake; soft rhythmic creak of 16 brass prayer wheels in the rock-cut tunnel; fragrance of hot butter-tea, wild highland honey, warmed milk, blue-lotus incense, and damp volcanic stone!

9. **Hero Orthographic Section Cuts (Shots 19–20):**
   - **Shot 19 (N–S Meridian Caldera-Lip Slice — ICONIC!):** Slices straight along **Sultan's Boulevard's meridian** from **South `xd.trail.abora` Switchback Approach (`-3.2 m`) -> Meridian Gate (`0.0 m`) -> Open Eight-Spoked *Kora* Court -> Rock-Cut Prayer-Wheel Tunnel (`-2.4 m`) -> `+5.6 m` Station-Watch Armillary Spire overhead -> Cantilevered Dulcimer Rotunda overhanging the Crater Wall -> `-8.4 m` Crater-Edge Mirror Terrace & Reed-Ringed Lake**!
   - **Shot 20 (E–W Crest-Ridge Slice):** Slices from **Sunken Pilgrims' Butter-Tea Refuge & Geothermal Warm-Vent (`-2.4 m`) -> Central *Kora* Ring -> Cantors' & Azure-Dream Cliff Cloister -> SE Supply Hoist Davit**!

10. **Strict Canon & Safety Laws:** **1.174 atm dense air, NO hypoxia/oxygen props, NO permanent glaciers**; strictly Zero-English-in-3D; zero code identifiers in UI prompts; `coplanar.py --min=0.50` = `0` pairs across all 8 zones; respect Grēṭ-Āil's separate Azure Dream Monastery (`12.4 km` SE).

---

## 3. Master 8-Zone Spatial Plan & Step 1 Arithmetic Gates

| Zone # | Zone ID & Name | Local Footprint (`x, z` m) | Floor Elev (`y` m) | Ceiling / Height | Key Rooms (31 total) | Signature Lighting Law |
|---|---|---|---|---|---|---|
| **Z1** | `ab_meridian_gate` — South Meridian Arrival Gate & Stave Court | `x ∈ [-24, +24], z ∈ [+24, +56]` | `-3.2` / `0.0` | Open sky (`4.8 m` arch) | `xd.trail.abora` Final Switchback Landing (`-3.2 m`), Meridian Arch (aligned on Erehwon Pleasure Dome!), Walking-Stave Rack & Breath Bench, SE Supply Hoist Davit | Crisp high-rim sunlight + sweeping southern lake panorama |
| **Z2** | `ab_refuge` — Pilgrims' Butter-Tea Refuge & Honey-Milk Kitchen | `x ∈ [-48, -18], z ∈ [-10, +28]` | `-0.8` / `-2.4` | `3.6 m` sod-and-stone vault | Felt-Curtained Wind Airlock, **Sunken Hearth & Butter-Tea / Spiced-Milk Kitchen**, Geothermal Warm-Vent Cistern (`-2.4 m`), Wool-Blanketed Pilgrim Sleepers (8 alcoves) | Cozy deep-amber hearth & butter-lamp refuge against `-7 °C` wind |
| **Z3** | `ab_kora_court` — Eight-Spoked Pan-Prismarchy *Kora* Court | `x ∈ [-24, +24], z ∈ [-16, +24]` | `0.0` | Open sky (battered wind-walls) | Clockwise Lowered-Eye Lotus Paving, **8 Color-Banded Prismarchy Spoke-Chortens** (Blue, Saffron, Gold, Crimson, Violet, Turquoise, White, Green), Outer Prayer-Wheel Wall, Central Broken-Wheel Sundial | Bright open alpine sun + subtle colored enamel reflections |
| **Z4** | `ab_wheel_tunnel` — Rock-Cut Prayer-Wheel & Whisper Tunnel | `x ∈ [-18, +18], z ∈ [-32, -14]` | `-2.4` | `2.8 m` basalt barrel-cut | West & East Stepped Basalt Portals, **16 Spinning Brass *Gīt* Prayer-Wheel Gallery** (`theodiga_great_prayer_wheel` centerpiece), Acoustic Whisper Alcoves, Geothermal Breath Grate | Warm rhythmic beeswax sconces glinting off spinning brass drums |
| **Z5** | `ab_dulcimer_rotunda` — Cantilevered Dulcimer Resonance Rotunda | `x ∈ [-16, +16], z ∈ [-54, -26]` | `0.0` | `7.4 m` cedar acoustic shell | Parabolic Cedar-Ribbed Acoustic Dome cantilevered over crater drop, **Grand Summit Dulcimer (7-Bridge + Bare 8th Peg)**, Damsel Cantors' Chanting Steps, Open North Crater-Lake Arch | **Silver-cyan Station-pass reflection** + warm golden dusk bounce off cedar ribs |
| **Z6** | `ab_armillary_spire` — Station-Watch Armillary & Ephemeris Spire | `x ∈ [-12, +12], z ∈ [-34, -14]` | `+5.6` | Open sky (`4.2 m` prism ring) | Curved Basalt Ascent Stair, **Brass Station-Watch Armillary (`xanadu_court_armillary`)** with **Glazier Moonglass Sighting Vanes**, History Monk Ephemeris Desk (8th brass calibration vane!), 360° Rim Panorama | Unobstructed 360° alpine sky + live Station-pass refraction shaft |
| **Z7** | `ab_cloister` — Cantors' & Azure-Dream Monks' Cliff Cloister | `x ∈ [+18, +48], z ∈ [-24, +24]` | `0.0` | `3.8 m` timber-basalt | Azure-Dream Steward's Parlor (cobalt blue & lotus motif), **Damsel Cantors' Instrument Workshop & Stringing Bench**, Pan-Prismarchy Guest Cells (4 rooms), Honey-and-Milk Cellar | Warm calm cloister oil lamps + focused east daylight slits |
| **Z8** | `ab_mirror_terrace` — Andesite Crater Stair & Mirror Libation Pool | `x ∈ [-20, +20], z ∈ [-78, -50]` | `-8.4` | Open crater amphitheatre | Parapet-Guarded Zig-Zag Basalt Crater Stair, **Crater-Edge Mirror Terrace**, **Blue-Lotus & Honey-Milk Libation Basin**, Reed-Ringed Crater-Lake Overlook ("Mirror of the Dome in Air") | Still sapphire crater-water mirror + floating lotus vigil lanterns at dusk! |

---

## 4. Interactive Gameplay: 19 Physical-Verb Gadgets & 3 Cross-Zone Links

### 19 Physical-Verb Gadgets
1. **Meridian Arrival Walking-Stave Rack & Barometer Stone** (`Z1`) — rest after the `3,000 m` climb, check live `1.174 atm` / `+7.4 °C` summit telemetry, and claim a carved pilgrim stave.
2. **SE Supply Hoist Davit & Mule-Hamper Winch** (`Z1`) — crank up fresh milk-curd jars, wild honey combs, and tea bricks from Grēṭ-Āil's landing.
3. **Pilgrims' Butter-Tea Kettle & Spiced-Milk Samovar** (`Z2`) — pour steaming buttered tea or honeyed warm milk (`KInventory` summit warmth buff).
4. **Geothermal Warm-Vent Grate** (`Z2` `-2.4 m`) — feel the natural volcanic rock warmth keeping the winter milk cistern thawed without burning timber.
5. **Pilgrim Provisions & Prayer-Ribbon Table (`KMoney`)** (`Z2`) — exchange small `quds` for honey cakes, wool wraps, prayer ribbons, and blue-lotus incense.
6. **Eight Prismarchy Spoke-Chorten Medallions (`8` spokes)** (`Z3`) — walk the clockwise lowered-eye *kora* touching all 8 spoke shrines (completing a full clockwise circuit grants **`event.abora_rim_witness`**!).
7. **Central Broken-Wheel Meridian Sundial** (`Z3`) — check Erehwon's exact south meridian shadow and next **`2.4689 h`** Station transit countdown (**Cross-Zone Link #1**).
8. **Rock-Cut Great Prayer Wheel (`theodiga_great_prayer_wheel`)** (`Z4` `-2.4 m`) — spin the heavy bronze *Gīt* cylinder to send a low harmonic hum rippling down the whisper tunnel!
9. **Tunnel Brass Prayer-Wheel Row (16 drums)** (`Z4` `-2.4 m`) — sweep palm along the 16 drums in sequence to wake the wind-draft chime.
10. **Grand Summit Dulcimer (7-Bridge + Bare 8th Peg)** (`Z5`) — strike tuned cedar-and-brass strings; hear reverberating chord roll out across the `640 m` crater amphitheatre (**Cross-Zone Link #2**).
11. **Cantors' Acoustic Soundboard Hatch** (`Z5`) — inspect the hollow cedar resonance ribs cantilevered directly over the crater drop.
12. **Station-Watch Armillary (`xanadu_court_armillary`) & Glazier Moonglass Vanes** (`Z6` `+5.6 m`) — rotate the brass meridian rings to track the live Station ephemeris pass (Dormant / Sunlit Cyan Pass / Shadow Amber Pass, matching Gārdans-Brāit!) (**Cross-Zone Link #3**).
13. **History Monk Ephemeris Desk & 8th Calibration Vane** (`Z6` `+5.6 m`) — log the exact zenith time of the Station and discover its cross-site calibration with Gārdans-Brāit's Triplets!
14. **360° Horizon Sighting Alidade** (`Z6` `+5.6 m`) — align brass sights onto Erehwon's Pleasure Dome (S), Phēr (N), `Lāiṭ-Hāus` & Flashing Eye volcano (E), and Azure Dream cove (SE).
15. **Damsel Cantors' Dulcimer Stringing Bench** (`Z7`) — inspect wound brass wire, cedar bridges, and musical notation scrolls for *Gīt*.
16. **Azure-Dream Steward's Blue-Lotus Herbarium & Tea Chest** (`Z7`) — inspect dried Grēṭ-Āil blue lotus petals and honey-milk liturgical vessels.
17. **Pan-Prismarchy Guest Register & Seal Box** (`Z7`) — inspect visiting seals from all 8 orders (Blue, Saffron, Gold, Crimson, Violet, Turquoise, White, Green).
18. **Crater-Edge Honey-and-Milk Libation Basin** (`Z8` `-8.4 m`) — pour ceremonial honey and milk into the carved basalt runnel overlooking the reed-ringed crater lake.
19. **Floating Blue-Lotus Vigil Lantern Cradle** (`Z8` `-8.4 m`) — release a glowing beeswax lotus lamp onto the calm Mirror Basin as the Station glides overhead!

### 3 Cross-Zone Mechanical Links
1. **Broken-Wheel Sundial (`Z3`) <-> Station-Watch Armillary (`Z6` `+5.6 m`) & Crater Mirror (`Z8` `-8.4 m`):** Cycling or catching the live **`2.4689 h`** Station Ephemeris Pass shifts the entire sanctuary's sky/refraction state (Dormant -> Sunlit Cyan Transit -> Shadow Amber Transit), sending a shimmering cyan/amber beam through the `+5.6 m` Glazier prisms straight down into the Dulcimer Rotunda and reflecting the broken ring across the Crater Mirror!
2. **Grand Summit Dulcimer (`Z5`) <-> Rock-Cut Whisper Tunnel (`Z4` `-2.4 m`) & Mirror Basin (`Z8` `-8.4 m`):** Striking the harmonic chord on the Grand Dulcimer sets the 16 brass prayer drums humming softly in `Z4` and ripples the still water of the `-8.4 m` Crater Mirror Basin below!
3. **Full Clockwise 8-Spoke *Kora* Circuit (`Z3`) -> Mirror Libation Pool (`Z8`) & Cantors' Greeting (`Z5`/`Z7`):** Completing the clockwise circuit grants **`event.abora_rim_witness`**, awakening the Damsel Cantors' antiphonal chorus in `Z5` and unlocking the History Monk's cross-site Gārdans-Brāit ephemeris notes!

---

## 5. Real Character Models (`KratorSimCrowd` MPFB2), `KMover` & 7-Day Schedule

- **Population:** **54 embodied, named MPFB2 NPCs** (`KratorSimCrowd` verified `xanadu` + `glaziers` 1K PBR tiers + sculpted `ab_folk.gd` cloud-VM fallback; authentic Xanadui names via `KSimNames`) driven by **`KMover`/`KTownWalk` at `KGamePace` (`0` catchups over 7.5-day sim)**:
  - **Azure-Dream Stewards & Damsel Cantors (`14`):** Senior Azure-Dream Steward (`monk_blue`), 5 Blue-Order caretakers/tea-masters (`monk_blue`), **6 Damsel Cantors** (`qib_damsel_cantor` / dulcimer musicians in blue-and-gold trimmed robes), 2 Instrument Luthiers (`craft_carpenter`).
  - **Visiting Pan-Prismarchy Delegates & Keepers (`12`):** `2` **History Monks** (`monk_saffron`) keeping the `+5.6 m` Ephemeris Desk, `2` **Glazier Prism-Keepers** (`glaziers` `0.94×` scale, symmetric), `2` **Order of the Beacon** signal-monks (`monk_yellow`), `2` **Crimson-Order** pilgrims (`monk_crimson`), `2` **White-Lily** healers (`monk_white`), and `2` **Violet-Storm** scholars (`monk_violet`).
  - **Pilgrims & Climb Support (`28`):** `18` everyday Xanadui pilgrims (`town`, `peasant`, `guild`) ascending `xd.trail.abora`, warming up in `Z2`, and walking the clockwise *kora* with lowered eyes; `4` noble patrons (`sultan_court` / `rich`); `4` Grēṭ-Āil ferrymen/pack-porters (`warehouseman`); `2` wandering Orchard poets (`town`).
- **7-Day Embodied Schedule:**
  - **Manḍē (1):** Dawn dulcimer tuning in `Z5` (`06:30`), Grēṭ-Āil honey/milk/tea supply hoist at SE Davit (`10:00`), afternoon clockwise *kora* wave.
  - **Tyusḍē (2):** Glazier moonglass prism alignment on `+5.6 m` Armillary (`09:00–12:00`); History Monk transit log comparison (`14:00`).
  - **Vensḍē (3 — MID-WEEK PHĒR PILGRIM FERRY ARRIVAL!):** Large wave of `loop.pher.pilgrims` climbs `xd.trail.abora` (`10:00–15:00`); bustling butter-tea refuge in `Z2` and continuous prayer-wheel chant in `Z4`.
  - **Tarsḍē (4):** Pan-Prismarchy quiet council in `Z7` Cloister (`11:00–13:00`); sunset honey-and-milk libations at `-8.4 m` Mirror Terrace (`17:30`).
  - **Firaiḍē (5):** **Damsel Cantors' Acoustic Rehearsal & Poetry Recitation (`15:00–18:00`)** inside the cantilevered Rotunda — music echoing across the `640 m` crater!
  - **Sa'arḍē (6 — STATION-MIRROR NIGHT VIGIL!):** Peak dusk/night pilgrimage (`18:30–22:30`) — floating blue-lotus lamps on the `-8.4 m` Mirror Basin, 8-Spoke chortens lit by butter-lamps, and live **Station Overhead Transit Song** as the orbital ring glides across the zenith!
  - **Sanḍē (0):** Silent eyes-lowered dawn *kora* (`06:30–09:00`), warm spiced milk shared freely with every climber at the Refuge hearth.

---

## 6. Asset Reuse, Meshy Authorization, Open-World Fit & Verification Gates

- **Reused Canon Assets:** `theodiga_great_prayer_wheel.glb`, `xanadu_oidong_trailside_kit.glb`, `Pilgrim_SafeConductTollPost`, `xanadu_court_armillary` (`kits/catalog/`), `kits/xanadu/` chorten/kora/cloister stonework, Azure-Dream cobalt cloth & lotus grammar, `godot/gardans_brait/` live 3-mode Station ephemeris lighting architecture (`Dormant / Sunlit Cyan / Shadow Amber`).
- **Meshy Textures & Hero Props (Owner-Authorized):** Ideal Meshy slots: (1) carved **Grand Summit 7-Bridge Cedar & Brass Dulcimer**, (2) **Station-Watch Brass Armillary with Glazier Moonglass Vanes**, (3) **Eight-Spoked Broken-Wheel Basalt Relief Medallion**, and (4) **Weathered Volcanic-Andesite Chorten Finials**. Document exact slots in `README.md` with sculpted procedural/lathed fallbacks.
- **Open-World Integration:** Mounts 1:1 right at `metrics["abora_trail"]["summit"]` on Mt. Abora's south caldera rim (`ABORA ≈ (-208, -3112)` in `godot/xanadu_open.tscn --drawn`), locking directly onto the top of **`xd.trail.abora`** (`2.8 m` tread) without cutting the crater lake or colliding with Grēṭ-Āil's eastern Azure Dream Monastery!
- **Verification Gates (`grand-interiors` Steps 1–12):** `audit_plan.py` (`0` faults incl. `1.174 atm` / zero-glacier canon check, parapet fall-guard heights, Zero-English-in-3D), `mt_abora_plan_test.gd` (`0` faults), `mt_abora_sim_test.gd` (`54/54` MPFB2 outfits/clips incl. `0.94×` Glaziers, 7.5-day `KMover` `0` catchups, `0` `KMoney` residuals, live 3-mode Station transit + `KQuestFlags` neg+pos PASS), `mt_abora_walk_test.gd` (100% rooms flooded `-8.4 m` to `+5.6 m`, `leaks=0`, `LookAudit: holes=0, backs=0, insides=0`, 19 gadgets + 3 links PASS), `coplanar.py --min=0.50` (`0` pairs across all 8 zones), 20-shot suite incl. Sunlit Cyan + Shadow Amber Station-pass shots + both cuts, and Fresh Blind Critic **`VERDICT: PASS`** (`>= 8.0`, `0` P0s).

---

## 7. Opt-In Role-Flag & Generic-Fallback Dialogue Contract (`core/quest/`)

Per [`spec_core_quest_role_flags.md`](spec_core_quest_role_flags.md), the Mt. Abora Summit Pilgrimage Shrine **defaults to generic stranger mode (`flags = {}`)**; every climber receives warm butter-tea refuge, full clockwise *kora* access, dulcimer recitals, and 360° views, while cross-site Station ephemeris alignment, Glazier prism calibration, and Damsel Cantor inner verse circles require registered opt-in flags in `core/quest/role_flags.json` & `core/quest/roles/mt-abora-summit-shrine.json`:

| Role / Event Gate (`core/quest/roles/mt-abora-summit-shrine.json`) | Required Opt-In Flag(s) | Conferred By | Role-Gated Dialogue / Activity | Default Generic Fallback (`flags = {}`) |
|---|---|---|---|---|
| `abora_shrine.station_ephemeris_sync` | `quest.gardans_station_watcher` OR `origin.glazier_apprentice` | Gārdans-Brāit Station Watcher quest or Glazier PC origin | History Monk & Glazier Keeper unlock the 8th brass calibration vane on the `+5.6 m` Armillary & share cross-lake Gārdans-Brāit ↔ Abora transit secrets | Calm educational explanation of the Station's `2.4689 h` orbital cycle given to ordinary pilgrims |
| `abora_shrine.cantor_verse_circle` | `event.orchard_laureate` OR `event.abora_rim_witness` | Orchard poetry duel victory OR completing a full clockwise 8-spoke *kora* circuit | Lead Damsel Cantor invites PC to pluck the missing 8th-spoke harmonic on the Grand Dulcimer & exchange antiphonal *Gīt* couplets | Serene hospitable welcome inviting the traveler to rest and listen from the rotunda steps |
| `abora_shrine.patron_libation_rite` | `origin.xanadu_noble` OR `origin.lake_boatman` | Noble PC origin or Lake-Oarsman origin | Azure-Dream Steward offers either noble patronage honey-milk vessel privileges or warm south-shore boatman camaraderie & private storm-shelter lore | Gentle universal pilgrimage blessing and hot butter-tea from the public kettle |

- **QA & Automated Test Gate:** `mt_abora_sim_test.gd` MUST assert both **negative** (`flags = {}` -> generic pilgrim welcome & 8th calibration vane locked) and **positive** (completing clockwise *kora* grants `event.abora_rim_witness` + `--role-flag=quest.gardans_station_watcher` -> unlocks Cantor verse circle & Armillary calibration!).
