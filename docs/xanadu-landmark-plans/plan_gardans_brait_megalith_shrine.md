# Gārdans-Brāit Trio-Megalith Shrine — Architectural & Interactive Master Plan
**"The Terrace of the Three Watchers" (*Sēh-Sang-e Charkh*, `godot/gardans_brait_megaliths.tscn`)**

> **Quality Bar:** Fulcrum Sanctum / Black Monastery AAA benchmark (`grand-interiors` Steps 1–12: plan-as-data `0` faults, `WalkAudit` 100% rooms & `leaks=0`, `LookAudit: holes=0, backs=0, insides=0`, `coplanar.py --min=0.50` = `0`, 3-tier lighting contrast, 18 interactive physical-verb gadgets + 3 cross-zone linkages, real MakeHuman MPFB2 `KratorSimCrowd` + `KMover` 7-day simulation, and Fresh Blind Critic PASS `>= 8.0` on all axes with `0` P0 blockers).

---

## 1. Canon Grounding, Open-World Anchor & Station Ephemeris Proof

- **Site & Canon Identity:** **Gārdans-Brāit** ("Gardens Bright", formerly `Gārḍan` in `settlements/xanadu-lake/garden/PLAN.md`; Coleridge: *"And there were gardens bright with sinuous rills"*). Table ID `xl.garden`, Sim ID `lk.garden`, Tune ID `xan.lake.garden`, Key `garden`. Province `P1` (`Lēk-Shor`), only **`10 km` west of Erehwon** (`s57bkv9741`, call 1 of 6 on `round.west`). Population **`1,800`** — richest lake town (`40%` poor / `40%` mid / **`20%` rich**, incl. summer villas of Erehwon's great merchants & gilded orchard terraces producing **`300 t/yr` fruit**!).
- **Exact Open-World Coordinates:**
  - **Scale model `5.1` px:** `[836.0, 1506.91]` · **`1:1` sphere `(x, z)`:** `[-248000.0, -66180.0]`
  - **`1:20` drawn `origin_sphere` (`world_map.py`):** **`[-239780.1, -64510.2]`** (~`1.8 km` WSW of Erehwon!) · **`datum_m`:** **`-520.0 m`** (Lake Erehwon)
  - **Lake-town mount (`godot/data/xanadu-lake/towns.json`):** `rot = 2.583087 rad` (`148°`), `centre = [0.0, -74.4]`, `bearing_deg = 32`, **`rise_m = 796 m` within 7 km** (steep dramatic backdrop rising `+42 m` at `100 m` inland and `+151 m` at `430 m`!). Mounts directly onto the elevated **`temple` quarter bench** immediately above the walled orchards & merchant summer villas (`X in [-42, +44]`, `Z in [-46, +48]`, perched on a panoramic natural bluff `+48 m` above Lake Erehwon!).
- **Climate & Pressure:** `Cfa`/`Aw`/`Cfb` bright lakeside slope (`tm = 23.0 °C`, `tc = 16.0 °C`, `tw = 30.5 °C`, rain `918 mm/yr`), **`1.667–1.707 atm`**.
- **CRITICAL CANON & REAL ORBITAL EPHEMERIS CONTRACT (`sky_model.gd` + `KMegalith`):**
  - **The Station (`LORE.md:41, 616-619`):** A shattered Ancient torus (`24 km` dia, `1.4 km` tube, `260 km` glittering debris trail) orbiting at `7,000 km` radius (`~2,187 km` altitude) with a real **`2.4689-hour` (`148.14 min`) orbital period** (`incDeg = 52°`, `nodeDegPerDay = -1.57°/day`). To the Decree (*Ḍikrīn*), **the Station IS the Broken Wheel / "dome in air"**; its passes are holy hours when wheels turn faster and the *kora* is walked, and **when it crosses dark in Krator's umbra shadow, the *Ḍikrīn* sing louder, not quieter**!
  - **Verified Live `KratorSky` Altitude Gotcha (`sky_model.gd:135-162`):**
    - At Gārdans-Brāit's `sky.site_px = Vector2(836.0, 1506.91)`, `sky_model` evaluates `lat = -59.45° S`, where the Station rises **6.0 times per day** (26–40 min horizon-to-horizon) and peaks at **`max_alt = 66.6°` (`dir.y = 0.918`)** — never reaching `90°` zenith!
    - **Exact Ignition Law:** Read `var st: Dictionary = sky.state["station"]` every frame (`dir.y = sin(alt)`, `lit` in `0..1`, `up` in `{0, 1}`):
      - `alt_deg = rad_to_deg(asin(clampf(st["dir"].y, -1.0, 1.0)))`
      - `pass_k = smoothstep(14.0, 52.0, alt_deg)` (begins glowing softly at `14°`, reaches blazing **100% resonance** on every high pass `>= 52°`, guaranteeing 2–3 full-power passes every single day regardless of `5.1` vs `4.21` pixel projection!).
      - **Sunlit Pass (`st["lit"] >= 0.25`):** Blazing **Ancient cyan-turquoise harmonic resonance** (`Color(0.24, 0.94, 0.98)`) — the three megalith slits ignite, projected cyan light-arcs bridge the triangle between the stones, and the shrine's gilded celestial sight-ring locks onto `st["dir"]`!
      - **Shadow Pass (`st["up"] == 1` & `st["lit"] < 0.25` — Umbra Transit!):** **Urgent pulsing saffron-amber resonance** (`Color(1.00, 0.62, 0.16)`) — echoing the Decree's canon law (*"when it goes dark in Krator's shadow, the Ḍikrīn sing louder"*), automatically triggering the shrine's **Shadow-Pass Louder Hymn** choir state!
  - **Zero-Shader-Edit `KMegalith` Coupling:** Spawns the canonical identical trio via `KMegalith.build(rec, mats, parent, ground)` with `formation: "triplets"`, `state: "intact"`, `glow: "cyan"`, `cycle: "lunar"`, `revered: true`, duplicating `mats["mega_lunar_cyan"]` & `mats["mega_slit_lunar"]` into dedicated Station-locked shader copies whose `lunar_phase` uniform is driven live by `pass_k`!
- **Canon Tensions Woven In (`garden/PLAN.md:109-110`):**
  1. **The Singers vs Orthodox Grammarians (`30-delve-xanadu.js:163`):** Members of the canon heretic sect ***the Singers*** (who believe singing into Ancient sky-locked stone repairs the Broken Wheel) quietly infiltrate the shrine's acoustic amphitheater during high passes, clashing with the orthodox Temple Grammarians who insist on silent eyes-lowered *kora*!
  2. **The Rill Gardens' Water (`garden/PLAN.md:110`):** The shrine's mountain spring-head feeds the stone rills descending through the rich merchant summer villas (`xa_rill_garden`) — and the villa stewards have secretly notched the bronze **Rill Weir Gate** to starve the poor grain terraces below!
  3. **A Summer House's Guests (`garden/PLAN.md:109`):** Secret emissaries from the Heir's faction arrive at the adjacent merchant villa pavilion at dusk to meet sympathetic shrine priests under cover of a Station-pass vigil!

---

## 3. Ten-Point `grand-interiors` Architectural Worksheet

1. **Tectonic Law:** **Sacred Architectural Framing of Alien Antiquity!** The **Three Identical Ancient Megaliths** (`7.8 m` tall brushed dark-alloy & cyclopean monoliths arranged in the canonical `KMegalith` equilateral triplet triangle) are NEVER buried or touched by mortar — Xanadui masons built an octagonal **open-sky Hypaethral Kora Sanctuary** *around* them in creamy carved travertine, glazed saffron-and-cobalt tiled arcades, dark walnut roof eaves, and an overhead **Brass Celestial Meridian Ring (`d = 14 m`)** suspended on eight carved cedar piers, leaving the sky wide open directly above the triplet so the player can literally look up past the three glowing megalith crowns and **WATCH THE BROKEN STATION SAIL OVERHEAD IN REAL TIME!**
2. **Scale & Concentric Kora Order:**
   - **Outer Orchard & Rill Forecourt (`y = 0.0 m`):** Bright sun-drenched apricot/citrus terraces, stone rill aqueduct, villa water-weir gatehouse, and pilgrims' stair.
   - **Middle Covered *Kora* Cloister (`y = +2.4 m`, `h = 4.2 m`):** Continuous octagonal shaded ambulatory wrapping all `360°` around the Megalith Court, lined with **64 spinning copper prayer wheels** (`xanadu_common_prayer_wheels`) — walked thrice clockwise!
   - **Inner Open-Sky Triplet Sanctum (`y = +2.8 m`, sky-open!):** The untouched basalt-apron plaza around the **Three Megaliths**, ringed by inlaid brass azimuth markers (`0°..360°`) and a sunken central **Water-Mirror Dish (`d = 4.2 m`)** that reflects BOTH the sky Station AND the cyan/amber glowing monolith slits!
   - **Sub-Megalith Resonator Crypt (`y = -3.6 m`):** Excavated gingerly beneath the central Water-Mirror Dish — revealing that the three megaliths don't end at ground level, but extend downward as fused **Pre-Cataclysm Copper-Ceramic Inductive Roots** humming quietly inside a dark stone vault!
3. **Three-Tier Lighting Script (Dynamically Driven by Live Orbital Ephemeris!):**
   - **Tier 1 (Orchard Terraces & Villa Rills):** Bright warm `Cfa` lakeside sun (`2.6×`), vibrant orange apricot trees, sparkling narrow turquoise rill channels (`xa_rill_garden`), panoramic blue vista over Lake Erehwon and Erehwon's skyline `10 km` east!
   - **Tier 2 (Covered *Kora* Cloister & Astrolabe Library):** Warm timber-and-saffron shadow (`sky = 0.16`), soft gilt oil-lamps casting warm pools across spinning brass prayer wheels and star-ephemeris scrolls.
   - **Tier 3 (Megalith Ignition & Sub-Megalith Resonator Crypt):**
     - *Between Passes:* Cool subdued basalt stillness; faint `4%` cyan idle shimmer on the three monolith slits; hushed `50 Hz` crypt hum.
     - *During Sunlit Station Pass (`pass_k → 1.0`):* **Dramatic visual transformation!** All 3 megaliths blaze luminous cyan-turquoise, `3` dynamic `SpotLight3D`s wash the travertine cloister in electric blue-teal, the central Water-Mirror lights up like liquid glass, and the underground Inductive Roots pulse in synchronized cyan waves!
     - *During Shadow Pass (`lit < 0.25`):* Entire sanctum shifts to haunting **urgent saffron-amber**, and all 12 Choir braziers flare as the priests sing louder!
4. **Acoustic Envelope:** Gentle water babble in the orchard rills; soft dry clatter of 64 wooden/copper prayer wheels spinning faster whenever `pass_k > 0.2`; deep crystalline **harmonic singing-stone resonance** rising smoothly with `pass_k` around the three monoliths (shifting to an eerie minor fifth during shadow passes!); and swelling choral chant of the *Ḍikrīn* & covert *Singers* during transits!
5. **Material Palette:** Alien dark fluted metal-stone (`KMegalith` shaders, untouched), warm golden-ivory Gārdans travertine, cobalt-and-turquoise glazed *kora* frieze tiles, apricot-wood & dark walnut colonnade beams, hammered brass meridian arcs & prayer wheels, shallow dark-basalt mirror water, emerald moss along rill stones, and glowing cyan/amber Ancient slit emissives.
6. **Master Sightlines (4 Hero Vistas):**
   - *Sightline A (Orchard Stair Ascent):* Climbing through sunlit blossoming apricot & citrus trees beside a rushing rill channel as the **three dark fluted Megalith crowns** rise dramatically above the glazed turquoise *pishtaq* roof!
   - *Sightline B (The Triplet & Overhead Station):* Standing inside the octagonal open-sky Sanctum looking past the three **blazing cyan Megaliths** and the suspended **Brass Meridian Sight-Ring** straight up at the glittering **Broken Station torus** crossing the sky!
   - *Sightline C (Water-Mirror Reflection):* Looking down from the elevated **Ephemeris Watch Balcony (`+6.8 m`)** onto the black-basalt Water-Mirror Dish framed between the three glowing monoliths while `20+` MPFB2 citizens walk the clockwise *kora* around them!
   - *Sightline D (Sub-Megalith Inductive Roots):* Descending to `-3.6 m` into the hushed **Resonator Crypt** to discover three monumental hexagonal metal-stone columns plunging down into Krator's bedrock, threaded with ancient ceramic coils pulsing in real time with the Station above!
7. **Compression & Release Rhythm:** Bright sunlit Orchard Gate → cool shadowed **Rill-Aqueduct Passage (`2.6 m` H)** → rhythmic arched **Octagonal *Kora* Cloister (`4.2 m` H)** → explosive **Open-Sky Triplet Sanctum Release** (3 towering `7.8 m` monoliths + brass sky-ring + infinite sky!) → tight stone spiral up to the **Ephemeris Watch Balcony (`+6.8 m`)** → narrow carved stair down to the hushed **Sub-Megalith Resonator Crypt (`-3.6 m`)**.
8. **Zero-Dead-End Circulation:** Unbroken `360°` Octagonal *Kora* Cloister with 4 cardinal arched portals into the Inner Triplet Sanctum + twin stairs up to the Watch Balcony + East Rill Walk connecting directly to the adjacent Merchant Summer Villa Pavilion + Crypt access loop (entry stair under North *Pishtaq*, exit stair beside West Rill Cistern).
9. **Strict Zero-English-in-3D Compliance:** ZERO English text on any 3D mesh. Azimuth floor plates use Xanadu numeral/degree tick-marks (`0..360` glyphs), orbital tables use geometric torus-arc diagrams, and prayer wheels use pure Tocharian-style Decree script bands.
10. **Signature Interactive / Mechanical Hook — Real-Time Orbital Ephemeris + Time-Scrub Sight-Glass!**
    - Because the real Station rises 6 times/day (`2.4689 h` period), players can experience passes organically OR interact with the **Brass Meridian Ephemeris Astrolabe (`[E]`)** on the Watch Balcony — which displays the **exact live countdown (in minutes) to the next Sunlit Pass AND next Dark Shadow Pass**, lets the player **fast-forward/meditate cleanly to the next Station Pass (`+T`)** so they never miss the spectacle, AND physically rotates its brass sighting arm to track `sky.state["station"]["dir"]` across the sky in real time!

---

## 4. Eight-Zone Spatial Sequence (`28` Rooms, `34` Links, `4` Levels)

Perched on the `temple` quarter bluff (`X in [-42, +44]`, `Z in [-46, +48]`, `86 × 94 m`; levels `-3.6 m` / `0.0 m` / `+2.4 m` / `+6.8 m`):

| Zone | ID | Elev (`y`) | Core Rooms (`28` total) | Light Tier & Mood |
|---|---|---|---|---|
| **I** | `orchard_gate_rills` | `0.0 m` | Pilgrims' Apricot-Orchard Stair, Spring-Head Cistern, **Rill Water-Weir Gatehouse**, Terraced Citrus Forecourt | Tier 1: Bright warm lake-bluff sun (`sky=0.96`), dappled fruit leaves |
| **II** | `kora_cloister` | `+2.4 m` | **360° Octagonal Covered *Kora* Ambulatory** (4 quadrants: North, East, South, West), 64 Copper Prayer-Wheel Banks, Honey-Milk Alms Niche | Tier 2: Warm shaded colonnade (`sky=0.18`), rhythmic gilt lamp pools |
| **III** | `triplet_sanctum` | `+2.8 m` | **Open-Sky Hypaethral Megalith Trio Court**, Three `KMegalith` Triplets (`-sp`, `0`, `+sp`), Central Black-Basalt Water-Mirror Dish, Brass Azimuth Compass Paving | Tier 1/3 Dynamic: Quiet sunlight → **Blazing Cyan Sunlit Pass** or **Amber Shadow Pass!** |
| **IV** | `ephemeris_gallery` | `+6.8 m` | **Brass Celestial Meridian Sight-Ring Deck**, Live Station-Tracking Astrolabe Table, Grammarians' Transit Chart Room, Lake Erehwon Overlook Loggia | Tier 1 (elevated): Sweeping vista of Erehwon (`10 km` E) & open sky dome |
| **V** | `singers_amphitheater` | `+2.4 m` | Stepped Acoustic Semi-Circle (North-West Rim), Brass Parabolic Sound-Baffle Alcove, Hidden *Singers'* Song-Scroll Locker | Tier 2: Focused acoustic shell catching megalith harmonic resonance |
| **VI** | `grammarians_house` | `+2.4 m` | Temple Grammarians' Study, Syllabary Sound-Grid Copyroom, Shrine Kitchen & Honey-Milk Dairy, Visiting Monks' Guest Cells | Tier 2: Warm cedar & tallow lamp calm, crisp indigo-bound manuscripts |
| **VII** | `villa_pavilion_annex` | `+1.2 m` | Merchant Summer-Villa Boundary Tea Pavilion (`xa_rill_garden` wall), Private Launch Path Gate, Secret Heir-Emissary Parley Room | Tier 1→2: Luxurious private orchard pavilion (`garden/PLAN.md:109`) |
| **VIII** | `resonator_crypt` | `-3.6 m` | **Sub-Megalith Inductive Root Vault**, Three Deep Metal-Stone Shafts with Ceramic Coils, Oidong Historian's Field Measurement Bench, Cistern Drainage Tunnel | Tier 3: Pitch-quiet basalt (`sky=0.0`) lit solely by pulsing **Cyan/Amber Megalith Roots!** |

---

## 5. Step 1 Arithmetic Gates

| Gate | Exact Dimension / Check | Threshold | Pass Guarantee |
|---|---|---|---|
| **Megalith Trio Footprint** | `KMegalith` `"triplets"` (`scale = 1.0`, `sp = 6.2 m`): stones at `(-6.2, -2.5)`, `(0, +2.0)`, `(+6.2, -2.5)` inside `26 m` diameter open-sky octagonal court | `>= 4.8 m` walkable apron around every monolith | Zero snagging during clockwise *kora* & clear sightlines |
| **Station Horizon-to-Zenith Sky Cone** | Octagonal roof opening `d = 21.0 m` centered over triplet (`rim h = +9.2 m`); open sky visibility down to `18°` elevation on all azimuths | Captures **100% of Station pass arc** (`14°..66.6°`) | Unobstructed view of Broken Station directly above stones! |
| **Sub-Megalith Alignment** | Crypt's 3 buried Inductive Roots share the EXACT `(x, z)` coordinates of the 3 `KMegalith` pedestals above, separated by `1.4 m` solid bedrock slab | `±0.00 m` vertical plumb alignment | Stunning tectonic revelation in N–S / E–W section cuts! |
| **Stair Ergonomics (5 stairs)** | Orchard→Cloister (`2.4 m`, `15` risers), Cloister→Watch Balcony (`4.4 m`, `28` risers w/ landing), Cloister→Crypt (`6.0 m`, `38` risers w/ 2 landings), Villa Path (`1.2 m`, `8` risers) | All `<= 16.0 cm` riser, `28–30 cm` tread | Smooth `WalkAudit` & `KMover` routing |
| **Active Lamp Budget** | `<= 26` active lights (`3` dynamic Station-pass cyan/amber spotlights + `3` crypt root lights + `20` warm cloister/villa lamps) | `<= 32` Forward+ cluster cap | Zero Vulkan light culling flicker even at peak pass |
| **Zero Coplanar & Poché** | Solid hillside bedrock poché surrounding `-3.6 m` crypt & terraced orchard walls; `>= 2 cm` trim offsets | `coplanar.py --min=0.50` = `0` | Clean museum-grade cliff-terrace section plates |

---

## 6. Interactive Systems: 18 Physical-Verb Gadgets & 3 Cross-Zone Linkages

### Three Cross-Zone Physical Linkages
1. **LINK #1 — Live `KratorSky` Station Ephemeris → Megaliths + *Kora* Wheels + Crypt Roots (`ephemeris_gallery` ↔ `triplet_sanctum` + `kora_cloister` + `resonator_crypt`):** As `sky.state["station"]` rises past `14°` (naturally OR via the Astrolabe's "Wait for Next Pass" / "Wait for Next Shadow Pass" dial!), ALL 3 `KMegalith` monoliths ignite in synchronized cyan (or urgent amber in Krator's umbra!), all **64 *Kora* Prayer Wheels** in Zone II accelerate to `2.5×` RPM, the **Sub-Megalith Inductive Roots** in Zone VIII pulse with bright harmonic rings, and the MPFB2 crowd breaks out of ordinary tasks to flood the octagonal *kora*!
2. **LINK #2 — Spring-Head Rill Water-Weir Gate (`orchard_gate_rills` → `triplet_sanctum` + `villa_pavilion_annex`):** Shifting the heavy bronze weir paddle between **"Villa Rills"** (current rich-merchant bias!), **"Balanced Split"**, and **"Poor Terraces & Mirror Dish"** physically alters water-flow levels in the Villa Garden rill, refills the **Sanctum Water-Mirror Dish** for crisp sky reflections, and changes villager vs merchant dialogue (`garden/PLAN.md:110`)!
3. **LINK #3 — Brass Acoustic Focus Baffle (`singers_amphitheater` → `triplet_sanctum` + `resonator_crypt`):** Aiming the curved bronze sound-reflector at the three megaliths during a live Station Pass amplifies the stone harmonic hum into a pure bell-like chord — unlocking a hidden resonant drawer inside the **Oidong Historian's Field Chest** down in the `-3.6 m` Crypt!

### All 18 Interactive Gadgets (`[E]` / `[Alt]` / `[Ctrl]` / `[I]`)
1. **Live Station-Tracking Brass Astrolabe (`ephemeris_gallery`)** — *Cross-Zone Link #1*; shows live Station altitude/azimuth/umbra status, exact countdown to next Sunlit Pass & next Shadow Pass, and lets the player smoothly meditate forward to either transit!
2. **Three Revered Ancient Megaliths (`triplet_sanctum`, 3 prompts)** — lay hand on the fluted metal-stone (`[E]`): cold dead basalt between passes; warm vibrating harmonic hum + cyan static sparks during a Sunlit Pass; fierce thrum during a Shadow Pass!
3. **Central Black-Basalt Water-Mirror Dish (`triplet_sanctum`)** — gaze into the calm pool to inspect the Station's reflection & skim floating citrus petals.
4. **64 Copper *Kora* Prayer-Wheel Banks (`kora_cloister`)** — sweep a hand along the spinning drums (`[E]` triggers cascading rotational impulse + Decree chime).
5. **Spring-Head Bronze Rill Water-Weir (`orchard_gate_rills`)** — *Cross-Zone Link #2*; resolves or tips the rich-villa vs poor-terrace water dispute!
6. **Brass Parabolic Acoustic Baffle (`singers_amphitheater`)** — *Cross-Zone Link #3*; tunes the *Singers'* harmonic echo toward the triplet!
7. **Hidden *Singers'* Heretic Song-Scroll Locker (`singers_amphitheater`)** — uncovers contraband *Begging Bowl* pitch-charts annotating how the three stones sing in thirds during a pass (`30-delve-xanadu.js:163`).
8. **Grammarians' Sound-Grid Ephemeris Ledger (`grammarians_house`)** — inspect 400 years of recorded Station nodal precession (`-1.57°/day`) & eclipse-pass omens!
9. **Honey-Milk Sacramental Pitcher & Cup (`kora_cloister`)** — take the canonical *Ḍikrī* sacrament (`KInventory`, restores calm & focus).
10. **Apricot & Citrus Orchard Harvest Basket (`orchard_gate_rills`)** — pick sun-warmed Gārdans apricots (`KInventory`, `300 t/yr` export crop!).
11. **Oidong History Monk's Inductive Coil Meter (`resonator_crypt`)** — read a secret Saffron-Order brass galvanometer clamped onto Root #2 — proving the Historians quietly monitor the megaliths' sub-surface power spikes!
12. **Resonance-Locked Historian's Field Chest (`resonator_crypt`)** — opens via *Cross-Zone Link #3* during a live Station pass, revealing an annotated pre-Cataclysm orbital diagram linking the three monoliths to the broken torus above!
13. **Sub-Megalith Ceramic Coil Conduit (`resonator_crypt`)** — inspect warm Ancient ceramic insulators binding all three monolith roots in an underground triangle.
14. **Summer-Villa Tea Samovar & Sealed Letter (`villa_pavilion_annex`)** — uncovers coded winter guest correspondence from the Heir's court (`garden/PLAN.md:109`).
15. **Private Launch-Path Iron Postern (`villa_pavilion_annex`)** — inspect fresh boot-tracks & lantern oil left by dusk visitors arriving from the lake below.
16. **Celestial Meridian Sight-Alidade (`ephemeris_gallery`)** — peer through the dual-ring brass sight aimed directly along `sky.state["station"]["dir"]`!
17. **Shadow-Pass Choir Brazier Ring (`triplet_sanctum`)** — ignites saffron-scented resin bowls around the perimeter (auto-flares during umbra shadow passes!).
18. **Erehwon Skyline Brass Spyglass (`ephemeris_gallery`)** — look `10 km` east across Lake Erehwon straight toward the gilded Pleasure Dome & Citadel spires of Erehwon!

---

## 7. Seven-Day `KMover` Simulation, Character Tiers & Pass-Driven Crowd Behavior

- **Mandatory Real Character Models & Sim Stack Contract:** Every NPC — Temple Grammarians, covert *Singers*, Oidong Historian observer, villa merchants, orchardists, and pilgrims — MUST render as a full animated **MakeHuman MPFB2 skeletal figure** via `KratorSimCrowd` (`res://krator/sim_crowd.gd`, `KCharFigure`, `godot/data/characters/pieces/`, `KCharNativeKits`, `godot_native_peoples.json`, `external_sim_driven = true`, `carry_props = true` for fruit baskets, water ewers & scroll cases) — **zero static or box mannequins** — driven strictly by **`KMover` + `KTownWalk` at `KGamePace` speeds (`0` catchups)**, `KSimNames`, `KMoney`, `KInventory`, and `[E]`/`[Alt]`/`[Ctrl]`/`[I]`.
- **Population (`60` citizens, 100% verified MPFB2 `KratorSimCrowd` tiers + `KSimNames`):**
  - `14` **Shrine Clergy & Watchers:** `1` Head Grammarian (`priest`), `6` Temple Grammarians & Kora-Keepers (`priest`), `4` Ephemeris Watchers & Wheel-Oilers (`priest` / `town`), `2` Honey-Milk Stewards (`town`), `1` Visiting **Saffron History Monk** (`xan_saffron_prismarch` — quietly taking crypt coil readings!).
  - `8` **Covert *Singers* Sectarians (`town` / `peasant` with throat-scarves):** gather discreetly in the North-West Acoustic Amphitheater whenever the Station rises!
  - `14` **Merchant Summer-Villa Household & Secret Guests:** `4` Erehwon Merchant-Villa Owners (`magnate`, `rich`), `4` Villa Gardeners & Servants (`town`), `3` **Incognito Heir's Emissaries** (`sultan_court` / `rich`, arriving dusk `Firaiḍē`–`Sa'arḍē`), `3` Villa Guards (`askari`).
  - `24` **Orchardists, Pilgrims & Lake Visitors:** `10` Apricot/Citrus Orchardists & Terrace Farmers (`peasant` angry about the diverted rill!), `10` Erehwon Day-Pilgrims (`town`, `guild`, `merchant`) riding the short `10 km` launch to see the stones ignite, `4` Lake Boatmen (`lake_boatman`).
- **Real-Time Orbital Interrupt (`_on_station_pass`):** In addition to the 7-day routine below, whenever `sky.state["station"]` climbs above `15°` (6 times/day!), `KMover` smoothly dispatches `20+` nearby citizens into a live **clockwise *Kora* procession** around the Octagonal Cloister (walking `1.3×` faster during peak pass, and pausing to chant loudly in the Sanctum if `st["lit"] < 0.25`!).
- **Economy (`KMoney` Conserved Accounts):** `gardans_shrine_alms`, `gardans_villa_water_fund`, `gardans_orchard_coop`, `player_purse`.
- **7-Day Schedule (`Sanḍē`–`Sa'arḍē`):**
  - **Manḍē (1):** **Orchard Irrigation & Rill-Weir Confrontation (`08:00–12:00`)** — terrace farmers confront the Villa Steward at the Spring-Head Weir over dry ditches.
  - **Ṭyūsḍē (2):** **Erehwon Pilgrim Launch Day (`10:00–16:00`)** — peak influx of capital merchants & families waiting for the midday high Station transit!
  - **Vensḍē (3):** **Oidong History Monk's Crypt Audit (`13:00–17:00`)** — Saffron-Order archivist descends into the `-3.6 m` Resonator Crypt during an afternoon pass to measure coil discharge.
  - **Tarsḍē (4):** **Grammarians' Prayer-Wheel Oiling & Sound-Grid Recitation (`09:00–15:00`)** — all 64 copper wheels cleaned, lubricated, and checked.
  - **Firaiḍē (5):** **The *Singers'* Acoustic Vigil (`16:00–20:00`)** — *Singers* assemble in Zone V to tune the bronze reflector during a twilight pass while the Head Grammarian tries to quiet them!
  - **Sa'arḍē (6):** **Umbra Shadow-Pass Night Choir & Secret Villa Parley (`20:00–23:30`)** — while the Sanctuary blazes amber and chants loudly under a dark Station pass, the Heir's Emissaries hold their private meeting in the adjacent Villa Tea Pavilion!
  - **Sanḍē (0):** **Quiet Apricot-Blossom Morning & Dawn Pass** — soft honey-milk offerings and calm reflections in the Water-Mirror Dish.

---

## 8. Asset Reuse, Open-World Integration & Verification Gates

- **Reused Canon Assets:** **`KMegalith`** (`godot/krator/kmegalith.gd`, `formation: "triplets"`, `revered: true`, dedicated Station-uniform duplicate of `kmegalith.gdshader` + `kmegalith_slit.gdshader`), **`KratorSky`** (`sky.state["station"]` real orbital ephemeris!), `kits/xanadu/` (`xa_temple`, `xa_rill_garden`, `xa_orchard_plot`, `xa_wayside_shrine`), `kits/catalog/` (`xanadu_common_prayer_wheels`, `xanadu_court_great_wheel`, `xanadu_court_honey_altar`, `xanadu_court_milk_altar`, `xanadu_court_fountain_basin`, `xanadu_court_censer`), apricot/citrus orchard flora (`biomes/xanadu`), and verified 1K PBR `xanadu` tiers (`priest`, `xan_saffron_prismarch`, `magnate`, `rich`, `sultan_court`, `askari`, `town`, `peasant`, `lake_boatman`).
- **Companion Open-World Integration:** Upgrades the `temple` quarter & adjacent `xa_rill_garden` ridge in `godot/data/xanadu-lake/towns.json` (`hot-spot` for `garden` / `xs_lake_towns_mount.gd`), making the glowing trio of megaliths visibly ignite from the lake shore AND from boats approaching Gārdans-Brāit whenever the Broken Station sails overhead!
- **Verification Gates (`grand-interiors` Steps 1–12):**
  - `audit_plan.py` (`0` faults; triplet spacing, `18°` open-sky cone clearance, vertical crypt root alignment, stair ergonomics, `<= 26/32` lamp budget, zero English in 3D).
  - `gardans_brait_plan_test.gd` (`0` faults), `gardans_brait_sim_test.gd` (`60/60` real MPFB2 `KratorSimCrowd` outfits/clips verified, 7.5-day `KMover` 0 catchups, 0 `KMoney` residuals, live `sky.state["station"]` Sunlit Pass & Umbra Shadow Pass state transitions + crowd *kora* interrupt verified!), `gardans_brait_walk_test.gd` (`28/28` rooms flooded from `-3.6 m` Crypt to `+6.8 m` Ephemeris Deck, `leaks=0`, `LookAudit: holes=0, backs=0, insides=0`, all 18 gadgets + 3 cross-zone links PASS), `coplanar.py --min=0.50` (`0` pairs), Forward+ 20-shot suite (including side-by-side **Dormant vs Blazing Cyan Sunlit Pass vs Urgent Amber Shadow Pass** comparisons of the Three Megaliths + orthographic section slicing straight through the Open-Sky Triplet down into the buried Inductive Roots!), and Fresh Blind Critic PASS (`>= 8.0`, `0 P0`).


---

## 9. Opt-In Role-Flag & Generic-Fallback Dialogue Contract (`core/quest/`)

Per [`spec_core_quest_role_flags.md`](spec_core_quest_role_flags.md), the Gārdans-Brāit Trio-Megalith Shrine **defaults to generic stranger mode (`flags = {}`)**; every visitor experiences the live `2.4689 h` Station overhead ignition and public orchard shrine freely, while coded Villa correspondence, astronomer-monk ephemeris lore, and water-weir arbitration fallout require registered flags in `core/quest/role_flags.json` & `core/quest/roles/gardans-brait-megalith.json`:

| Role / Event Gate (`core/quest/roles/gardans-brait-megalith.json`) | Required Opt-In Flag(s) | Conferred By | Role-Gated Dialogue / Activity | Default Generic Fallback (`flags = {}`) |
|---|---|---|---|---|
| `gardans.station_ephemeris_gloss` | `quest.gardans_station_watcher` OR `origin.glazier_apprentice` | Shrine astronomer quest or Glazier optical origin | Senior Keeper shares technical orbital transit tables & invites PC to sight the meridian alidade during Station pass | Reverent generic explanation of the three standing stones for passing travelers |
| `gardans.villa_coded_letter` | `origin.xanadu_noble` OR `quest.gihon_heir_summons` | Noble PC origin or Gihon Heir's summons | Summer-Villa steward acknowledges court rank & unlocks coded winter-guest dialogue at the tea samovar | Polite gardener small talk about apricots, bees, and dry-season rills |
| `gardans.water_weir_reaction` | `event.gardans_water_arbitrator` | Physically shifting the Spring-Head Rill Water-Weir Gate in-world | Villagers and Villa merchants switch to reactive gratitude/indignation dialogue over the altered water split | Baseline generic complaints/praise about seasonal irrigation |

- **QA & Automated Test Gate:** `gardans_brait_sim_test.gd` MUST assert both **negative** (`flags = {}` -> generic orchard traveler dialogue) and **positive** (`--role-flag=quest.gardans_station_watcher` or live weir shift -> gated commentary active).
