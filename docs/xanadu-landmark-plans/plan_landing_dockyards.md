# The Dockyards & Quay at The Landing — Revamp Plan
### *The Cataract Quays, Twin Lighthouse Piers & Portage Head of Lake Qiblai* (`godot/landing_dockyards.tscn`)

A standalone, walkable Godot 4.7.2 grand waterfront & industrial port precinct designed to elevate **The Landing (`slanding001`, `ll.landing`, Province P5 *Siqārp*, pop `2,500`)** into the **first dedicated playable Godot landmark on Lower Xanadu Lake (Lake Qiblai, `datum_m = -780.48 m`)** — uniting the monumental **Twin 220 m Lighthouse Piers**, **Active Shipwright Slipways & Graving Drydock**, **Opal & Bullion Wharf Cranes (`gihon_opal_barge_wharf_crane.glb`)**, **Deep-Shaded *Badgir* Tropical Customs & Bullion Vaults**, **Cordage, Sail & Pitch-Caulking Yards**, and the **22 km Portage Head Caravanserai** where barges from Gihon, Ṭimbar, and the Ālph hamlets transship gold, opals, timber, oil, and silk onto mountain wagon trains bound for Qiblai and the upper Rift!

> **CRITICAL CANON PLACEMENT:** The Landing sits on **Lower Xanadu Lake (Lake Qiblai, `datum_m = -780.48 m`)** at the drawn cataract outflow of **`xd.river.16` (*Nahr ash-Shalālāt*)** — **NOT** Upper Lake Erehwon! At **`+31 °C`, `Af` tropical rainforest climate, `1.970 atm`** Rift-floor density, every covered hall is engineered for brutal equatorial heat: **tall *badgir* wind-catchers**, deep vaulted stone arcades, wet limestone evaporation channels, and louvered teak/timber shade louvers.
> **Zero English in 3D:** All pier-berth markers, tonnage boards, bullion assay tallies, and harbour light-signals use **Tocharian Xanadui syllabary (`KSign`)**, nautical flag signals, and embossed numeric berth/weight plaques.

---

## 1. Existing Open-World Fit, Hard Spatial Invariants & Current Gaps

### 1.1 Exact Lake Qiblai Mount Coordinates & Hard Invariants (`xa_landing_mount.gd`, `xanadu_landing_mount_test.gd`)
- **Open-World Mount Frame:**
  - Lake Qiblai datum **`datum_m = -780.48 m`**; **`origin_sphere = [-227432.8, -55820.8]`**, **`rot_rad = -0.3083` (`-17.66°`)**, **`quay_y = +2.4 m`** (`-778.08 m` world elevation).
  - Climate: Tropical Rift-floor **`Af`**, **`+31 °C`**, **`1.970 atm`** — dense humid river mist rising off the *Nahr ash-Shalālāt* cataract!
- **HARD SPATIAL INVARIANTS (Verified by `xanadu_landing_mount_test.gd` — NEVER VIOLATE!):**
  1. **`>= 50 m` Clearance from Qiblai Outer Wall (`qiblai_wall_local`, NE corner `(20.3, 74.2)`):** Every dry structure and lot MUST respect the `cut_record` mask (`0.0` for `< 52 m` from Qiblai's outer wall!), naturally splitting the south bank into TWO distinct functional zones:
     - **Downstream Shipwright & Quay Strip:** `x ∈ [-620, -140], z ∈ [+42, +230]` (our active shipbuilding, caulking, drydock, and timber-yard basin!).
     - **East Portage Head & Caravanserai:** `x ∈ [+88, +290], z ∈ [+80, +420]` (customs, bullion transfer serai, and 22 km portage wagon corrals!).
  2. **Uncut Water Channels (`mask == 0`):** The **`xd.river.16`** cataract outflow channel (`|z| < 22 m`, `x < 175`), **Lake Qiblai (`x > 175`)**, and the **Ālph river mouth (`xd.river.0`, `(120..160, -470..-450)`)** remain 100% open navigable water!
- **Existing Hero Geometry Already Sited:**
  - **Twin Monumental Stone Piers (`220 m × 24 m` each):** `gl.pier.north` (`x: 120..340, z = -55`) & `gl.pier.south` (`x: 140..360, z = +55`), crowned by **twin octagonal pierhead lighthouses** guarding the river-mouth harbor basin!
  - **5 Hollow Audited Hero Lots:** `xa_serai#0`, `xa_customs_house#0`, `xa_harbour_warehouse#0..2`, plus 2 portage wagon corrals and 3 `LocalBoatFleet` routes.
- **Four Canonical Trunk Trade Flows Converging Here:**
  1. **`road.qb-ks`** (`112 km` Lake Qiblai barge + `22 km` steep Rift portage): salt, iron, arms, gunpowder, opium, saffron, silk.
  2. **`road.gh-qb`** (`48 km` barge from Gihon): **4/5 of Strongwall's gold bullion** & **Lightwall's opals and moonglass**!
  3. **`treasury.gihon`** (armed State convoy): newly struck **4 g gold `qud` coin** & the **Sultan's Fifth (`20%`) opal chests** moving under `askari` & hired northern musketeer escort!
  4. **Lower Lake Circuit:** **`Ṭimbar`** (`600 t/yr` rainforest hardwood timber from SE!), 3 **Ālph** agricultural hamlets, and **Sultan's licence oil** barges from Qiblai's shore!

### 1.2 Existing Gaps Resolved by This Revamp
1. **No Standalone Playable Godot Scene Yet:** The Landing currently exists only as a sparse open-world mount (`xa_landing_mount.gd`). This revamp delivers **`godot/landing_dockyards.tscn`** — a full AAA 8-zone playable waterfront & dockyard interior/exterior showcase!
2. **Missing Dockyard Industry & Wharf Machinery:** Adds **working timber slipways, a flooded-gate stone graving drydock, pitch-caulking furnace, sail-and-cordage loft**, and wires **`gihon_opal_barge_wharf_crane.glb`** along both piers!
3. **Missing Night Lighting, Tropical Cooling & Living Simulation:** Adds real `KLampGlow` + `OmniLight3D` beacon lighthouses & oil-lit quays, tall passive **`badgir` wind-catcher towers** over every enclosed hall, and a full 7-day `KratorSimCrowd` (`KMover` + `KMoney`) barge-and-portage simulation!

---

## 2. The Grand-Interiors Brief (10-Point Architectural Worksheet)

1. **One-Sentence Thesis:**
   > *The Landing is the sweating, mist-shrouded hinge of the Sultanate's wealth — where twin cyclopean lighthouse piers catch every barge of Gihon's gold, Lightwall's opals, and Ṭimbar's rainforest timber, repair their scarred hulls in steaming drydocks, and heave the Sultan's Fifth onto guarded mountain wagons beneath the looming shadow of Qiblai's outer wall.*

2. **Idea of Movement (One Line a Child Could Draw):**
   > **Walk out to the lighthouse beacon where Lake Qiblai meets the cataract, trace gold and timber down the crane-lined stone pier into the *badgir*-cooled Customs & Bullion Serai, cross into the steaming Shipwright Drydock & Rope-Walk, and descend into the pier-head Signal Vault beneath the lighthouse.** Start on the **South Monumental Pier (`gl.pier.south`, `+2.4 m`)** beneath the rotating **Wharf Crane** unloading a Gihon bullion barge, walk east to climb the **South Pierhead Lighthouse (`+2.4 → +18.5 m`)** for a breathtaking panorama of Lake Qiblai, the Twin North Pier, and the mist of *Nahr ash-Shalālāt*; walk west back to shore into the cool vaulted **Customs House & Treasury Escrow Strongroom**, branch south-east to the bustling **Portage Head Serai & Wagon Corrals** (strictly `>= 52 m` east of Qiblai's wall!), then cross the covered foot-arcade west to the **Graving Drydock, Shipwright Slipways, Caulking Furnace & Upper Sail/Cordage Loft (`+7.2 m`)** — and finally unlock the flooded **Pier-Head Sluice & Signal-Beacon Undercroft (`+0.2 m`)**!

3. **Served & Serving Networks:**
   - **Served (Public Harbour, Trade & Portage):** South & North Lighthouse Piers, Customs Verification Verandah, Harbour Warehouses `#0–#2`, Portage Head Serai & Wagon Corrals, Shipwright Basin Quay, and the Lighthouse Observation Lantern Gallery.
   - **Serving (Heavy Marine, State Security & Cooling):** Drydock timber-caisson flood culvert & manual capstan pump-house, boiling pitch-caulking furnace & timber-steaming kiln, **Armored `treasury.gihon` Bullion Transfer Strongroom** (double iron doors + rooftop musketeer walk!), passive *badgir* wet-basin air shafts cooling the Customs & Strongroom, and the under-pier **Cable & Sluice Inspection Gallery**! They visibly cross at the **Drydock Sluice Gate**, the **Bullion Crane Cage**, and the **shaded water-cooled *badgir* grilles** blowing river-chilled air across the Customs desks!

4. **Three Layers of Time:**
   - **Cataract Foundation Era:** Massive rusticated river-basalt mole footings sunk deep into Lake Qiblai's silt, ancient bronze mooring bollards worn hourglass-thin by hemp hawsers, and old flood-mark chisels (`+4.2 m` monsoon high-water!).
   - **Sultanate Twin-Pier Expansion:** The matched `220 m × 24 m` monumental cut-stone piers with twin octagonal *badgir*-crowned lighthouses, vaulted **Customs House**, and `>= 50 m` treaty-cleared perimeter buffer keeping Qiblai's outer fortifications unobstructed.
   - **Modern Gihon Bullion & Oil-Barge Boom:** Newly bolted iron **`gihon_opal_barge_wharf_crane`** hoists, tarred `Ṭimbar` rainforest-hardwood hull ribs under repair in the graving dock, Qiblai fuel-oil drums stacked behind fire-sand walls, and **heavy hired northern musketeer escorts** guarding every `treasury.gihon` coin convoy against rumours of **Goldclaw** lake-edge informants!

5. **Visual & Cultural Laws:**
   - **Tropical `Af` (`+31 °C`, `1.97 atm`) Architectural Law:** Every building wears deep overhanging cedar/teak colonnades (`>= 2.6 m` shade projection!), tall squared **Persian-Xanadui *badgir* wind-catcher towers** orienting scoops toward the cool lake breeze, pale coral-limestone & limewash plaster walls reflecting brutal equatorial sun, dark tarred *Ṭimbar* ship-timber ribs, and verdigris copper hardware.
   - **Strict 3-Tier Lighting Law:**
     1. **Blazing Tropical Sunlight + Deep Cool Turquoise-Shadowed Colonnades** outside on the piers, drydock, and wagon corrals (`+31 °C` midday contrast!).
     2. **Cool Shaded Stone & *Badgir* Evaporative-Pool Bounce** inside Customs, Bullion Escrow, and Sail Loft.
     3. **Warm Amber Pitch-Furnace Firelight, Oil-Fed Lighthouse Fresnel Glow (`KLampGlow`) & Dusk Pier Lanterns** illuminating night barge arrivals!

6. **One Object Met Three Times (plus Silent Storytelling Devices):**
   - **The Iron-Strapped Gihon Fifth Opal-and-Bullion Coffer (`Mark: V · GH-QB`):**
     1. Swinging suspended in the iron sling of the **`gihon_opal_barge_wharf_crane`** right over the moored Gihon bullion barge at South Pier Berth `#2`.
     2. Locked inside the double-grated **Treasury Escrow Strongroom** in the Customs House while a clerk verifies its weight against a `qud` assay stone.
     3. **One identical empty coffer with a snapped iron hasp** shoved behind fresh *Ṭimbar* teak planks inside the **Drydock Pump-Cellar** — accompanied by a chalked claw-mark talisman (*Goldclaws* spotter watching the portage road!).
   - **Additional Silent Devices:**
     - **Live Graving Drydock Hull:** A `22 m` Xanadui cargo barge sits propped on heavy timber bilge-shores inside the drained stone graving dock, its starboard garboard strakes half-stripped and freshly caulked with steaming black pine pitch!
     - **The Monsoon High-Water Gauge:** Brass depth markings along the stone drydock wall show normal Lake Qiblai (`0.0 m`), peak flood (`+1.8 m`), and the catastrophic year the cataract spilled over the south mole (`+2.6 m`).

7. **Visitor Voice (Who Speaks the `[E]` Notes):**
   > **A Master Shipwright & Harbour Pilot seconded from the Sultan's Gihon Flotilla** sent across the `48 km` Lake Qiblai run to inspect the new *Ṭimbar* keel-timbers, certify the South Pierhead Lighthouse oil-lens before monsoon fogs, and sign off on the `treasury.gihon` armed portage convoy. Carries in `[I]` bag: a **Harbour Pilot's Brass Sounding-Lead**, a **Gihon Bullion Waybill**, and a **Caulking-Iron & Oakum Plug**!

---

## 3. Eight-Zone Spatial Sequence, Section Stack & Light Script

| # | Zone | Local Y (m) / Ceiling | Light Idea | Soundscape | One Image & Primary Action |
|---|---|---|---|---|---|
| I | `south_pier` — **South Monumental Pier, Opal/Bullion Crane & Gihon Barge Berths** | `+2.4 m` / open tropical sky & timber wharf awnings | Blinding equatorial lake-glare broken by bold crane shadows & oil-fed pier bollards at dusk | Slapping lake waves, crane chain ratchets, barge fenders groaning, stevedore chants | Wired animated **`gihon_opal_barge_wharf_crane.glb`** hoisting a `treasury.gihon` bullion coffer from a moored **`xanadu_cargo_ferry`**, **Crane Winch & Brake Lever `[E]`** (CROSS-ZONE LINK #1!). |
| II | `lighthouse_tower` — **South Pierhead Lighthouse, Oil-Lens Belfry & Pier Sluice Vault** | `+0.2 m`, `+2.4 m` → **`+18.5 m`** octagonal stone tower | Spiral compressed masonry stair (`2.5 m`) → blindingly airy **360° Fresnel oil-lantern gallery** looking across Twin Pier & Lake Qiblai! | Moaning equatorial wind at `+18 m`, oil-lamp wick roar, distant cataract thunder | Rotating bronze **Lighthouse Oil-Beacon Lens `[E]`** (CROSS-ZONE LINK #2: rotates beacon beam & flips harbour entry-signal flag to clear arriving barges!), spiral stone stair, + under-pier **Sluice Vault**. |
| III | `customs_escrow` — **Badgir-Cooled Customs House & `treasury.gihon` Bullion Strongroom** | `+2.4 m` / `6.4 m` vaulted hall + `+12.0 m` *badgir* shafts | Deep cool shade with vertical daylight shafts dropping down *badgir* towers over wet limestone cooling basins; stark oil-lantern inside armored Strongroom | Cool air rush down wind-catchers, clinking gold `qud` test-weights, iron bolt clangs | **Harbour Tariff & Bullion Assay Scale `[E]`**, double-barred **Treasury Escrow Strongroom** guarded by hired northern musketeers, **Water-Basin *Badgir* Louver Crank `[E]`**. |
| IV | `harbour_warehouses` — **Three Bonded Warehouses (`xa_harbour_warehouse#0..2`) & Oil-Drum Yard** | `+2.4 m` / `7.2 m` broad timber-trussed stores | Hot high-clerestory sunbeams slicing across towering stacks of `Ṭimbar` hardwood, saffron/opium chests, salt sacks & Qiblai oil casks | Scuffling cargo trolleys, barrel rolling, clerk tallies, faint oil fume | Walkable three-aisle cargo cathedral showing all 4 trunk flows (`road.qb-ks`, `road.gh-qb`, `Ṭimbar` timber, Qiblai oil!), **Warehouse Cargo Ledger & Manifest Desk `[E]`** (`KMoney` trade!). |
| V | `portage_serai` — **East Portage Head Serai (`xa_serai#0`) & 22 km Wagon Corrals** | `+2.8 m` / open shaded courtyard (`>= 52 m` clear of Qiblai Wall!) | Warm dappled palm/verandah shade around a central stone horse-trough; glowing serai lanterns at twilight | Oxen lowing, wagon wheelwright hammers, mule bells, caravan teamsters bargaining | Two-story arched **Portage Caravanserai** & twin livestock corrals staging heavy ox-wagons for the `22 km` steep climb toward Qiblai & the Rift Pass, **Portage Convoy Dispatch Bell `[E]`**. |
| VI | `graving_drydock` — **Stepped Stone Graving Drydock, Caisson Gate & Pump-House** | `-1.8 m` dock floor / `+2.4 m` cope rim | Stark midday sun carving dramatic stepped-masonry shadows down onto a `22 m` cargo barge propped on timber shores! | Adze & caulking-mallet blows, bilge-pump creak, trickling caisson weep-water | Full-scale **22 m Xanadui Barge in Drydock** with exposed ribs, **Drydock Sluice & Capstan Pump `[E]`** (CROSS-ZONE LINK #3: drains/floods bilge culvert & exposes the hidden **Goldclaw Claw-Mark Coffer**!). |
| VII | `shipwright_yards` — **Timber Slipways, Pitch-Caulking Furnace, Sawpit & Steam-Bending Box** | `+2.4 m` / `6.8 m` open-sided timber sheds | Glowing amber-red pitch cauldron & white wood-steam clouds rising under dark tarred-timber eaves! | Sawpit rip-saw rhythm, hissing plank-steam box, bubbling pine pitch, axe chips | Two inclined greased timber launch slipways holding a freshly framed **`xanadu_fishing_boat`**, **Plank Steam-Box Valve `[E]`**, **Boiling Pitch-Caulking Kettle `[E]`**. |
| VIII | `sail_cordage_loft` — **Upper Sail-Making Floor, 48 m Rope-Walk & Harbourmaster's Chart Room** | `+7.2 m` / `5.4 m` long louvered timber attic | Slatted tropical breeze-louvers casting zebra sun-stripes across spread canvas sails & twisted hemp hawsers! | Spinning rope-jack whirr, crisp sail-needle pulls, flapping harbour pennants | Unrolled full-size lateen sail chalked on dark timber floor, **Twisting Hemp Rope-Walk Jack `[E]`**, and **Harbourmaster's Lake Qiblai Depth & Cataract Chart Table `[E]`**! |

---

## 4. Step 1 Arithmetic Gates (`audit_plan.py`)

| Check | Target / Formula | Value | Status |
|---|---|---|---|
| **Qiblai Wall Hard Clearance** | Distance from `qiblai_wall_local` (NE corner `(20.3, 74.2)`) to EVERY dry building | **`>= 52.0 m` strictly** (matches `xanadu_landing_mount_test.gd`!) | Hard open-world invariant preserved |
| **Uncut Water Channels** | `xd.river.16` (`|z|<22, x<175`), Lake Qiblai (`x>175`), Ālph mouth (`(120..160,-470..-450)`) | `0` dry solids intruding (`mask == 0`!) | Navigable barge & cataract flow preserved |
| Lake Qiblai Elevation | Datum `-780.48 m`; quay deck `+2.40 m`; drydock floor `-1.80 m` behind watertight caisson | `4.20 m` drydock draft (clears loaded `22 m` barge!) | True naval engineering proportions |
| Structural Slab Thicknesses | Lighthouse floors (`+2.4→+18.5`), Sail Loft over Shipwright Shed (`+2.4→+7.2`), Pier over Sluice Vault (`+0.2→+2.4`) | `0.50–0.65 m` basalt & heavy *Ṭimbar* timber | All `>= 0.45 m` |
| Stair Ergonomics (6 stairs) | Lighthouse spiral (`16.1 m`, `100` risers @ `16.1 cm` w/ 3 landings), Drydock altar-steps (`4.2 m`, `26` risers @ `16.1 cm`), Sail Loft (`4.8 m`, `30` risers @ `16.0 cm`) | All `<= 16.2 cm` riser, `28 cm` tread | Smooth `WalkAudit` & `KMover` routing |
| Compress → Release Ratio | Lighthouse spiral stair (`2.2 m`) → 360° Open Lantern Belfry (`open sky`); Pier Sluice (`2.4 m`) → Graving Drydock (`open basin`) | `>= 4.0×` dramatic release | Signature vertical & horizontal payoff |
| GI Bounce Budget | Active `OmniLight3D` per zone pair (`KLampGlow` piers + beacon) | `<= 25 / 32` | Clean margin under 32-lamp budget |

---

## 5. Interactive Gadgets, Cross-Zone Linkages & `[E]/[Alt]/[Ctrl]/[I]` Contract

18 bespoke physical-verb gadgets (including 3 live cross-zone linkages!):
1. **Opal & Bullion Wharf Crane (`south_pier` → CROSS-ZONE LINK #1!)** — activates **`gihon_opal_barge_wharf_crane.glb`**, hoisting a strapped `treasury.gihon` coffer from the moored barge onto the Customs hand-truck & triggering stevedore/escort movement!
2. **Pierhead Mooring Capstan (`south_pier`)** — tensions bow hawser of the arriving `48 km` Gihon barge.
3. **Nautical Flag-Hoist Mast (`south_pier`)** — raises clear-berth / bullion-escort / monsoon-warning signal pennants.
4. **Pierhead Lighthouse Oil-Beacon Lens (`lighthouse_tower` → CROSS-ZONE LINK #2!)** — ignites & rotates the Fresnel oil lamp (`KLampGlow`), sweeping warm golden light across Lake Qiblai AND signaling the harbor pilot at the North Pier!
5. **Under-Pier Tide & Cataract Gauge (`lighthouse_tower`)** — inspects Lake Qiblai flood marks (`+1.8 m` / `+2.6 m`) inside the damp pier sluice gallery.
6. **Customs Bullion & Opal Assay Balance (`customs_escrow`)** — weighs Strongwall gold bars & Lightwall moonglass crates; validates the visitor's Gihon Waybill.
7. **Treasury Escrow Strongroom Grille (`customs_escrow`)** — inspects double-locked newly struck `qud` coin chests & Sultan's Fifth opal coffers under musketeer guard.
8. **Water-Basin *Badgir* Louver Crank (`customs_escrow`)** — adjusts wind-catcher baffles, audibly strengthening cool breeze over the wet evaporation channels!
9. **Harbour Warehouse Trade Counter (`harbour_warehouses`)** — live **`KMoney` TradeWindow** (`landing_harbour_board`: buy/sell `Ṭimbar` timber, salt, iron, saffron, silk, lamp-oil, tar, hemp rope!).
10. **Qiblai Licence Oil-Drum Manifold (`harbour_warehouses`)** — checks fuel-oil reserves feeding the Lighthouse & Qiblai barges.
11. **Portage Serai Convoy Dispatch Bell (`portage_serai`)** — rings muster for the `22 km` steep Rift portage ox-wagons & armed `treasury.gihon` escort!
12. **Wagon Axle & Iron-Tire Forge (`portage_serai`)** — inspects heavy double-braked mountain portage wagons built for the climb toward Qiblai.
13. **Graving Drydock Sluice & Capstan Pump (`graving_drydock` → CROSS-ZONE LINK #3!)** — turns the heavy timber pump-capstan draining the bilge culvert, visibly lowering sump water AND uncovering the **smashed Goldclaw-marked coffer** hidden behind the *Ṭimbar* shores!
14. **Barge Garboard Strake & Caulking Seam (`graving_drydock`)** — uses the visitor's caulking-iron & oakum plug on the propped `22 m` barge hull!
15. **Timber Plank Steam-Box Valve (`shipwright_yards`)** — releases billowing white steam softening a long *Ṭimbar* hardwood hull strake for bending!
16. **Boiling Pine-Pitch Caulking Kettle (`shipwright_yards`)** — stirs steaming black pitch over an amber charcoal grate beside launch slipway `#1`.
17. **48 m Hemp Rope-Walk Twisting Jack (`sail_cordage_loft`)** — cranks the wooden multi-hook spindle twisting three hemp strands into a heavy barge hawser!
18. **Harbourmaster's Lake Qiblai & Cataract Chart Table (`sail_cordage_loft`)** — examines soundings from the Ālph mouth, `Ṭimbar` timber cove, Gihon (`48 km`), and the perilous *Nahr ash-Shalālāt* cataract rocks!

---

## 6. Seven-Day `KMover` Simulation, Character Tiers & Harbour Economy

- **Mandatory Real Character Models & Sim Stack Contract:** Every NPC MUST render as a full animated **MakeHuman MPFB2 skeletal figure** via `KratorSimCrowd` (`res://krator/sim_crowd.gd`, `KCharFigure`, `godot/data/characters/pieces/`, `KCharNativeKits`, `godot_native_peoples.json`, `external_sim_driven = true`, `carry_props = true` for stevedores/bullion carriers) — **zero static or box mannequins** — driven strictly by **`KMover` + `KTownWalk` at `KGamePace` speeds (`0` catchups)**, `KSimNames`, `KMoney`, `KInventory`, and `[E]`/`[Alt]`/`[Ctrl]`/`[I]`.
- **Population (`64` citizens, 100% verified MPFB2 `KratorSimCrowd` tiers + `KSimNames`):**
  - `16` **Shipwrights, Caulkers & Sailmakers:** `8` shipwrights & sawyers (`craft_carpenter`), `4` caulkers & pitch-tenders (`craft_smith`), `4` sailmakers & rope-walkers (`craft_weaver`).
  - `16` **Stevedores, Crane Crew & Barge Pilots:** `10` dockyard `warehouseman` / porters, `4` Lake Qiblai barge pilots & deckhands, `2` lighthouse keepers.
  - `14` **Customs, Escrow & Armed Convoy Guard:** `4` Customs & Harbour Board clerks (`sultan_court` / `money_changer`), `6` **`askari`** harbour guards, `4` **`hired_musketeer`** northern escort guards assigned strictly to `treasury.gihon` bullion & opal convoys!
  - `18` **Portage Teamsters & Visiting Merchants:** `10` ox-wagon & mule-train teamsters (`peasant` / `merchant`) staging for the `22 km` Qiblai portage, `4` Two Horns / Gihon factors (`twohorns_factor`), `4` `Ṭimbar` & Ālph visiting traders.
- **Economy (`KMoney` Skywatch-Rules):** Conserved `qud` accounts (`landing_customs_chest`, `landing_shipyard_till`, `landing_serai_till`, `gihon_escrow_vault`, `player_purse`); live ship-repair material sinks (`timber + pitch + hemp_rope → hull_repair`), wharfage & portage fees, and 4 trunk cargo manifests.
- **7-Day Schedule (`Sanḍē`–`Sa'arḍē`):**
  - **Manḍē (1):** **`Ṭimbar` Timber Barge Unloading (`07:30–13:00`)** — cranes swing heavy rainforest hardwood logs from SE Lake Qiblai straight into the Shipwright sawpit!
  - **Ṭyūsḍē (2):** **Drydock Caulking & Steam-Bending Day (`08:00–16:00`)** — full shipwright shift hammering oakum, boiling pitch, and bending hull strakes on the propped `22 m` barge.
  - **Vensḍē (3):** **`road.qb-ks` Great Portage Convoy Departure (`07:00–12:00`)** — ox-wagons loaded with salt, silk, saffron, opium & iron depart the East Serai for the `22 km` climb up to Qiblai!
  - **Tarsḍē (4):** **Gihon Bullion & Opal Barge Arrival (`09:30–15:30`, `road.gh-qb`)** — armed barge moors at South Pier Berth `#2`; **`gihon_opal_barge_wharf_crane`** hoists iron-strapped coffers under `hired_musketeer` rifle-guard straight into the Customs Escrow Strongroom!
  - **Firaiḍē (5):** **Ālph Hamlets & Qiblai Oil-Licence Barge Day (`08:00–14:00`)** — food, fruit, and fuel-oil drums unload; lighthouse oil tanks topped up.
  - **Sa'arḍē (6):** **`treasury.gihon` Armed Coin-Convoy Muster (`08:30–11:30`)** + **Twilight Beacon Lighting (`18:30–22:00`)** — musketeers escort freshly tallied `qud` coin & Fifth opal chests east out of the Serai, while the Pierhead Lighthouse Fresnel beam sweeps across night-dark Lake Qiblai!
  - **Sanḍē (0):** Quiet rope-walk maintenance, sail patching in the breezy upper loft, off-duty pilots smoking beneath the shaded *badgir* colonnade.

---

## 7. Asset Reuse, Open-World Integration & Verification Gates

- **Reused Canon Assets:** Wired animated **`gihon_opal_barge_wharf_crane.glb`**, native Lake Qiblai watercraft (`xanadu_cargo_ferry`, `xanadu_longtail_ferry_sweep`, `xanadu_fishing_boat`, `LocalBoatFleet` routes), hollow audited hero buildings (`xa_serai`, `xa_customs_house`, `xa_harbour_warehouse`), `godot/data/props/trade/` timber/oil/bullion/sack stacks, `KLampGlow` lighthouse beacon + pier lanterns, *badgir* tropical towers from `kits/xanadu/`, ox-wagons & portage beasts, and verified 1K PBR `xanadu` tiers (`sultan_court`, `askari`, `hired_musketeer`, `warehouseman`, `twohorns_factor`, `craft_carpenter`, `craft_smith`, `craft_weaver`).
- **Companion Open-World Integration:** Mounts 1:1 into `xa_landing_mount.gd` preserving `xanadu_landing_mount_test.gd` (**`>= 50 m` Qiblai Outer Wall clearance** & **uncut `xd.river.16` / Lake Qiblai / Ālph mouth**!), upgrading the existing twin piers and 5 hero lots into full walkable interiors + live dockyard slipways.
- **Verification Gates (`grand-interiors` Steps 1–12):**
  - `audit_plan.py` (`0` faults; Qiblai Wall `>= 52 m` mask check, uncut river/lake bounds, drydock waterline math, stair ergonomics, `<= 25/32` lamp budget).
  - `landing_dockyards_plan_test.gd` (`0` faults), `landing_dockyards_sim_test.gd` (`64/64` MPFB2 outfits/clips, 7.5-day `KMover` 0 catchups, 0 `KMoney` residuals, `Tarsḍē` bullion arrival & `Sa'arḍē` armed convoy verified), `landing_dockyards_walk_test.gd` (100% rooms flooded including drydock floor `-1.8 m` & lighthouse lantern `+18.5 m`, `leaks=0`, `LookAudit: holes=0, backs=0, insides=0`, all 18 gadgets + 3 cross-zone links PASS), `coplanar.py --min=0.50` (`0` pairs), Forward+ 20-shot suite (including night lighthouse beacon glow + orthographic E–W pier/lighthouse/customs cut & N–S drydock/sail-loft cut!), and fresh Blind Critic PASS (`>= 8.0`, `0 P0`).


---

## 8. Opt-In Role-Flag & Generic-Fallback Dialogue Contract (`core/quest/`)

Per [`spec_core_quest_role_flags.md`](spec_core_quest_role_flags.md), The Landing Dockyards **defaults to generic stranger mode (`flags = {}`)**; all customs-agent, shipwright-guild, or royal-courier dialogue and private harbor operations require registered flags in `core/quest/role_flags.json` & `core/quest/roles/landing-dockyards.json` evaluated via `KQuestFlags`:

| Role / Event Gate (`core/quest/roles/landing-dockyards.json`) | Required Opt-In Flag(s) | Conferred By | Role-Gated Dialogue / Activity | Default Generic Fallback (`flags = {}`) |
|---|---|---|---|---|
| `landing.harbormaster_sealed_manifest` | `quest.landing_harbor_manifest` OR `quest.gihon_heir_summons` | Harbor customs quest or Gihon royal warrant | Sealed cargo-manifest inspection, private slipway audit & night launch charter | Generic dockside passenger directions & standard ferry ticket trade |
| `landing.shipwright_keel_council` | `origin.lake_boatman` OR `event.landing_drydock_assist` | Lake-Boatman PC origin or drydock repair event | Master shipwright technical briefing, keel-pit inspection & hull-resin discount | Ordinary visitor greeting; polite warning to stay clear of active keel ropes |
| `landing.contraband_quay_whisper` | `quest.landing_smuggler_signal` | Smuggler signal quest hook | Coded lantern dialogue at lower stone stair & covert crate handover | Guarded fisherman small talk about lake weather and fish prices |

- **QA & Automated Test Gate:** `landing_dockyards_sim_test.gd` MUST assert both **negative** (`flags = {}` -> generic dockside dialogue) and **positive** (`--role-flag=quest.landing_harbor_manifest` -> sealed manifest dialogue & charter unlocked).
