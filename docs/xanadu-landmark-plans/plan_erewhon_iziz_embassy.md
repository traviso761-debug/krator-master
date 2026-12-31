# Custom Iziz Embassy & Trade Mission for Erewhon — Blueprint Plan
### *The Copper-Domed House of the Sun and Orb, Rare-Earth Strongroom & Mech-Parts Fondaco* (`godot/erewhon_iziz_embassy.tscn`)

A standalone, walkable Godot 4.7.2 grand extraterritorial diplomatic citadel and strategic trade mission designed to build a **bespoke Iziz Embassy & Trade Mission** in **Erewhon's District D7 East (`X = -586..-466, Z = -42..+38`)** — upgrading the four placeholder `iziz-vernacular` boxes currently sharing the compound beside Dasri's west wing into a jaw-dropping architectural statement of **Emperor Vinzenda IX's resurgent Empire of the Crater**. Positioned at Erehwon's hottest geopolitical crossroads — overlooking Lake Erehwon (`-520 m`, `1.71 atm`, `26.9 °C`) to the north, sitting next door to **Golden Tears (`tears.erehwon`)** and **Two Horns HQ (`horns.erehwon`)** to the west, and facing the **Rare Devisers Fondaco & Scrap-Xanadu Artificers' District** barely **`150 m` across Fondaco Avenue** to the south! — this mission dramatizes the existential high-stakes bargain binding Iziz and Xanadu during the **live Iziz ↔ Voth War**: **Erehwon is Iziz's #1 export market for mech parts & arms (`100%` continental monopoly)**, while **Iziz depends on Erehwon's rare earths (`82%` import lifeline, now critical with Voth cut off!)** to keep Vinzenda IX's war-walkers marching after the recapture of Hook!

> **Canonical Architectural Grammar (`kits/iziz-vernacular/`, `kits/pylon/`, `LORE.md:304-356`):**
> - **Signature Palette:** **Iziz Orange** (`#e07a2a` / `#c4641e` — ashlar quoins, Art Deco fluted strips, awnings, banners) + **Warm Sand / Off-White Render** (`#e9cb8c` / `#f1ece0` — **never pure `#fff`**) + **Ribbed Verdigris Copper Domes & Canopies** (*"copper roofs where the Empire still can"*) + **Dark Oiled Hardwood Jettied Galleries** + **Secondary Teal Accents (`#2f8f8a`)** + **Gilt Imperial Sun & Sovereign Orb Finials**!
> - **Electric Illumination Contrast:** Rich and civic Iziz rooms run crisp **electric filament sconces (`vLit` `#ffcf8a`)** tapped from Erehwon's municipal **`xa_generator`** directly across Fondaco Ave (`-485, 86`), creating an unmistakable technological contrast beside traditional lantern-lit neighbors!
> - **Strict Zero-English-in-3D:** Strictly the **27 straight-cut Izani capitals (`KScript`)**, gilt Sun & Orb reliefs, Tocharian Xanadui treaty border steles, and numeric tare/pouch seals!
> - **Choke-Gauge & War-Walker Canon:** Respecting the Twins pass **`3.5 × 3.2 m` choke-gauge** and Xanadu's ban on foreign combat war-walkers in Erehwon, the embassy yard houses crated mech actuators, an active hound-sized **`iz_catulus`** survey drone on a workshop gantry, and the cream-and-orange **`iz_six_wheeler` Courier** convoy truck — NOT a `13 m` siege mech!

---

## 1. Existing Erewhon Site Fit, Neighborhood Context & Gaps Resolved

### 1.1 Exact Erewhon District D7 Coordinates (`lay_erehwon_city.js`, `xa_erehwon_city_mount.gd`)
- **Open-World Frame:** Erehwon `origin_sphere = [-238000, -64200]` (`px 841.0, 1507.9`), Lake Erehwon datum **`-520.0 m`** (`1.71 atm`, `26.9 °C` mean, `1,152 mm/yr`).
- **Existing D7 East Compound (`lay_erehwon_city.js:576-605, 1196, 1232`):**
  - Shared outer keep wall `X ∈ [-586, -466]` (`120 m` E–W) × `Z ∈ [-42, +38]` (`80 m` N–S), bounded north by **Caravan & Embassy North Road** (`Z = -52`, overlooking Lake Erehwon!), south by **Fondaco & Embassy South Avenue** (`Z = +48`, directly opposite **`xa_generator`** at `(-485, 86)` and **`150 m` NE of Rare Devisers `devisers.erehwon`**!), and west by Golden Tears & Two Horns HQ.
  - Preserves the **Dasri West Neighbor Interface** (`X = -580..-540` spice-khan wall & shared south-gate diplomacy plaza with `IzizDasriEmbassyMast` and `Diplomacy_TierB_FondacoLimitStele`) while transforming the **Iziz East Precinct** into a richly layered, multi-story **`88 m E–W × 76 m N–S`** standalone walkable embassy citadel (keeping the West Dasri Spice-Wall & Shared Plaza as the authentic western flank so it drops 1:1 into D7 East!).
- **Distinction from Citadel `Envoys' House`:** Erehwon's Imperial Citadel holds a separate ceremonial guest wing (`xa_cit_envoys`, D9) for formal royal audiences; this D7 compound is **Iziz's permanent working Tier-A Extraterritorial Embassy, Rare-Earth Assay Vault, Mech-Parts Trade Mission & Watch Intelligence Station!**

### 1.2 Gaps Resolved by This Custom Blueprint
1. **Four Generic Boxes -> True Imperial Statement:** Replaces `vern_factor_house`, `vern_merchant_tower`, `vern_warehouse`, and `vern_shrine_small` with an 8-zone diplomatic palace + industrial parts yard + subterranean vault + Watch cipher attic + `27 m` *badgir* Ancient-radio relay tower.
2. **Zero Diplomacy / Pouch Mechanics (`pilgrimage_diplomacy_audit.md:79`):** Implements live **Tier-A Extraterritoriality** (`0.5 t` customs-immune diplomatic pouch, `suspicion` tracker, protecting-power mast), **House Getmastarz vs. House Goldanda** trade rivalry, **rare-earth assay & `qud` bullion exchange**, and **Watch Intelligence "Quiet-Copy" Bureau** reverse-engineering Republican optics & probing Rare Deviser salvage!
3. **Un-Wired Iziz Catalog & Vehicle Heritage:** Showcases authentic `kits/catalog/krator-master-furniture-iziz.js` / `izpalace.js` furniture (Emperor Vinzenda IX bust lararium, crater map table, Art Deco sun-ray lectern, repaired Ancient radio console, `iziz_mech_cradle`), plus the **`iz_catulus`** drone and **`iz_six_wheeler` Courier**!

---

## 2. The Grand-Interiors Brief (10-Point Architectural Worksheet)

1. **One-Sentence Thesis:**
   > *The Iziz Embassy in Erewhon is a copper-domed embassy of imperial pride and wartime desperation — a battered-ashlar and Iziz-orange citadel where Emperor Vinzenda IX's Legate hosts Xanadui courtiers under electric chandeliers, rival Getmastarz and Goldanda factors bid fiercely for the rare earths keeping Iziz's mechs marching against Voth, a hound-sized Catulus drone ticks on a service cradle, and Watch Intelligence quietly copies contraband optical schematics behind the diplomatic pouch vault.*

2. **Idea of Movement (One Line a Child Could Draw):**
   > **Pass the Extraterritorial Boundary Stele and Protecting-Power Mast into the Sun-Emblem Courtyard beside the orange-awning Courier Six-Wheeler, cross the columned loggia into the ribbed Verdigris-Copper Audience Dome, watch rival noble factors weigh rare-earth ingots across from the Catulus Mech-Parts Bay, climb the jettied hardwood gallery to the Legate's Crater-Map Salon and Watch Intelligence "Quiet-Copy" Cipher Attic, ascend the 27-meter Badgir Ancient-Radio Tower overlooking Lake Erehwon, and descend beneath the Solar Chapel into the iron-barred Diplomatic Pouch & Rare-Earth Strongroom.** Enter off **Fondaco Avenue (`0.0 m`)** past the **`Diplomacy_TierB_FondacoLimitStele`** and **`IzizDasriEmbassyMast`** under copper-sallet **Izani Watch (`MC-02`)** sentries into the sunlit **Embassy Forecourt & Courier Bay** (flanked west by Dasri's carved spice-khan wall and centered on the parked **`iz_six_wheeler` Courier** truck), step east into the industrial **Mech-Parts Crane Yard & `iz_catulus` Service Bay** (crated actuators, iron bars, gunpowder barrels, and a ticking hound-sized survey drone on an `iziz_mech_cradle`), pass under the grand battered-ashlar **Sun-and-Orb Portico** into the towering **Octagonal Audience Dome & Banquet *Klinae* Hall** (ribbed verdigris copper dome, Emperor Vinzenda IX bust lararium, gilt orb pedestal, electric chandelier!), step north into the **Twin-House Factors' Bourse (`House Getmastarz` vs. `House Goldanda`)** and the tranquil whitewashed **Solar Shrine (`flamen` altar)**, climb the exterior stone-and-hardwood **Perron Stair (`+4.4 m`)** to the **Imperial Legate's Study, Crater-Map Salon & Watch Intelligence "Quiet-Copy" Cipher Attic** (concealed behind an Art Deco fan-screen!), ascend the **4-Sided *Badgir* Wind-Catcher & Ancient-Radio Relay Tower (`+11.0 m` -> `+22.0 m` heliograph roof)** overlooking Lake Erehwon and the Rare Devisers' chimneys south, and descend the wrought-iron strongroom stair (`-3.6 m`) into the **Rare-Earth Assay Vault & `0.5 t` Customs-Immune Diplomatic Pouch Room**!

3. **Served & Serving Networks:**
   - **Served (Diplomatic, Ceremonial & Mercantile):** Forecourt & Extraterritorial Boundary Stele, Octagonal Audience Dome & Banquet Hall, Imperial Legate's Crater-Map Salon, Solar Chapel, Twin-House Factors' Bourse, and Lake-View Loggia.
   - **Serving (Wartime Logistics, Tech & Espionage):** **Electric Power Tap & Transformer Closet** drawing steady filament current from municipal `xa_generator` across Fondaco Ave; **Mech-Parts Gantry Crane & Actuator Bench**; **Subterranean Rare-Earth Spectral-Assay & `0.5 t` Sealed Diplomatic Pouch Vault (`-3.6 m`)**; **Watch Barracks & `MC-02` Mercenary Contract Desk** (for Izani musketeers hired by Xanadu's Treasury for Strongwall & Gihon!); **Watch Intelligence "Quiet-Copy" Optics & Blueprint Bench (`+4.4 m`)**; and the **`+11.0 m` Repaired Ancient Radio Console (`iziz_vassal_ancient_radio`) + `+22.0 m` Optical Heliograph Deck** relaying toward Strongbow Lift & the Twins!

4. **Three Layers of Time:**
   - **Salvaged Ancient Core & Reclaimed Panels:** Pale Neo-Ancient structural casing panels (`MAT.white`) and a humming, jury-rigged **Ancient Radio Console** preserved inside the tower — relics of the Crater arcologies that gave Iziz its mech monopoly.
   - **High Imperial Crater Vernacular:** Battered sandstone ashlar ground stories, Art Deco vertical flutes, **Iziz orange** cornices and awnings, dark oiled hardwood jettied upper balconies, ribbed **verdigris copper** domes, and straight-cut 27-letter Izani stone inscriptions (`KScript`).
   - **Vinzenda IX Wartime Urgency (Post-Hook Campaign Present):** Freshly nailed **Hook-Recapture Victory Laurel** over Vinzenda IX's bust, emergency **rare-earth requisition crates** marked *Priority — Crater Forge*, a tense **split ledger between Getmastarz & Goldanda** fighting over the `0.5 t` pouch weight limit, and a contraband **Iron Republic spyglass** half-disassembled under calipers in the Watch "Quiet-Copy" attic!

5. **Visual & Cultural Laws:**
   - **Material & Colour Law:** Warm desert-sandstone render (`#e9cb8c..#f1ece0`), vivid **Iziz Orange (`#e07a2a` / `#c4641e`)**, aged **verdigris copper (`#4e8d7e`)**, deep **teal (`#2f8f8a`)** niche bands, oiled mahogany hardwood (`#4a2e1c`), wrought iron (`#2e2a26`), gilt brass Sun-and-Orb accents (`#d2a84a`), and **warm electric-filament window panes (`#ffcf8a`)** contrasting cleanly against Erehwon's cooler stone streetscape!
   - **Strict 3-Tier Lighting Law:**
     1. **Warm Sunlit Erehwon Waterfront Daylight (`26.9 °C`)** splashing across the orange awnings, ribbed copper domes, and sandstone loggias.
     2. **Steady Golden Electric Chandelier & Art-Deco Torchere Light (`vLit`)** inside the Audience Dome, Legate's Salon, and Factors' Bourse (`<= 26/32` lights).
     3. **Focused Green-Shaded Task Lamps & Cool Amber Ancient-Radio Console Glow** inside the Watch "Quiet-Copy" Attic, `+11 m` Relay Room, and `-3.6 m` Rare-Earth Strongroom!

6. **One Object Met Three Times (plus Silent Storytelling Devices):**
   - **The Lead-Stamped `0.5 t` Imperial Diplomatic Pouch Seal (Marked with a Hairline Crescent Nick):**
     1. Lying freshly cast beside the brass balance in the **Twin-House Factors' Bourse (`Z4`)**, where Getmastarz and Goldanda clerks argue over whose rare-earth samples earn space inside the customs-immune `0.5 t` quota.
     2. Found **cracked and re-soldered with a hairline crescent nick** inside the **Watch Intelligence "Quiet-Copy" Attic (`Z6`)**, tucked beside a stolen **Rare Devisers sonic-resonator rubbing** and a disassembled Republican prism lens!
     3. Seated on a sealed **black-lacquer crate hidden beneath legal rare-earth ingots inside the `-3.6 m` Pouch Vault (`Z8`)** — proving Watch Intelligence is abusing extraterritorial pouch immunity to smuggle Deviser & Republican tech past Erehwon's customs, risking a catastrophic **Sovereign Pouch Seizure**!
   - **Silent Storytelling Devices:**
     - **The Twins Choke-Gauge Frame (`3.5 × 3.2 m`):** Painted in Iziz orange right onto the Mech-Parts Bay shipping arch — reminding every loader that no mech crate wider than `3.5 m` can clear the Twins pass or Strongbow Lift!
     - **Two Horns Split-Tally Board:** Hanging by the Courier truck bay, showing notched wooden half-sticks recording the `4%` Two Horns caravan toll paid just down the block!

7. **Human & Vehicle Clearances:** South Gate & Courier Yard `4.8 m` wide × `4.2 m` tall for `iz_six_wheeler` clearance; Audience Dome grand portals `2.8 m × 3.8 m`; Perron & Badgir stairs `rise <= 0.19 m / tread >= 0.30 m`; zero doorways obstructed (`>= 1.2 m`).

8. **Acoustics, Smell & Tactile Atmosphere:** Soft electric 50-cycle transformer hum from the power closet; rhythmic metallic tick-whir of the **`iz_catulus`** drone servo test in the service bay; crisp clink of silver/gold `quds` and Izani Talents (`20 quds = 1 Izani Talent`) in the Bourse; dry scent of gun-oil, cedar, rare-earth mineral dust, and roasted cacao; faint static crackle from the repaired Ancient radio console up in the *badgir* shaft!

9. **Hero Orthographic Section Cuts (Shots 19–20):**
   - **Shot 19 (E–W Longitudinal Cut):** Slices straight from **Dasri Neighbor Wall & Forecourt (`iz_six_wheeler` Courier) -> Octagonal Verdigris-Copper Audience Dome (`+9.5 m`) & `-3.6 m` Rare-Earth/Pouch Vault below -> Legate's Salon & Watch "Quiet-Copy" Attic (`+4.4 m`) -> Mech-Parts & `iz_catulus` Service Bay**!
   - **Shot 20 (N–S Waterfront-to-Tower Cut):** Slices from **Lake-Facing North Road -> Whitewashed Solar Chapel -> Twin-House Factors' Bourse -> Full `22 m` 4-Sided *Badgir* Ancient-Radio & Heliograph Tower -> South Fondaco Gate & Protecting-Power Mast**!

10. **Strict Canon & Safety Laws:** Zero English in 3D (27 Izani straight-cut capitals & Sun/Orb emblems only!); no full-size `13 m` siege mechs inside Erehwon; respect Dasri's neighboring west wing; `coplanar.py --min=0.50` = `0` pairs across all 8 zones.

---

## 3. Master 8-Zone Spatial Plan & Step 1 Arithmetic Gates

| Zone # | Zone ID & Name | Local Footprint (`x, z` m) | Floor Elev (`y` m) | Ceiling / Height | Key Rooms (32 total) | Signature Lighting Law |
|---|---|---|---|---|---|---|
| **Z1** | `iz_forecourt` — Extraterritorial Forecourt, Stele & Courier Yard | `x ∈ [-44, +6], z ∈ [+8, +38]` | `0.0` | Open sky (Dasri wall W) | South Fondaco Gate & `Diplomacy_TierB_FondacoLimitStele`, `IzizDasriEmbassyMast`, Watch Check-Post, **`iz_six_wheeler` Courier Bay**, Garden Courtyard | Sunlit sandstone flags + orange awnings + warm gate electric sconces |
| **Z2** | `iz_mech_bay` — Mech-Parts Crane Yard & `iz_catulus` Workshop | `x ∈ [+6, +44], z ∈ [+4, +38]` | `0.0` | `5.8 m` shed / open gantry | Twins `3.5×3.2 m` Gauge Shipping Arch, **`iz_catulus` Survey Drone on `iziz_mech_cradle`**, Actuator & Iron-Parts Rack, Munitions & Gunpowder Store, Forgemaster's Bench | Bright shed clerestories + electric work-lamps + amber servo pulse |
| **Z3** | `iz_audience` — Octagonal Verdigris-Copper Audience Dome | `x ∈ [-18, +18], z ∈ [-22, +8]` | `+0.6` | `10.2 m` ribbed copper dome | Sun-and-Orb Portico, Octagonal Audience Hall (`iziz_vassal_governor_throne`, Vinzenda IX bust lararium, gilt orb pedestal), Diplomatic Banquet *Klinae*, Clockwork Gift Vitrine | Golden **electric chandelier (`iziz_court_great_chandelier`)** + upper dome lantern oculus |
| **Z4** | `iz_bourse` — Twin-House Factors' Bourse & Watch Contract Office | `x ∈ [-44, -18], z ∈ [-36, +8]` | `0.0` | `4.4 m` columned loggia | **`House Getmastarz`** Factor Counter, **`House Goldanda`** Factor Counter, Rare-Earth & `qud`/Talent Exchange (`KMoney`), `MC-02` Hired-Musketeer Contract Desk, Two Horns Split-Tally Board | Bright north/courtyard loggia sun + brass electric bankers' lamps |
| **Z5** | `iz_solar_chapel` — Imperial Solar Chapel & Watch Barracks | `x ∈ [+18, +44], z ∈ [-36, +4]` | `0.0` | `6.8 m` cupola / `3.8 m` | Whitewashed **Solar Shrine** (`flamen` altar, gilt sun relief, votive tapers), Copper-Sallet Watch (`MC-02`) Barracks & Armoury, Municipal `xa_generator` Electric Transformer Closet | Pure daylight cupola shaft + warm altar candle-amber |
| **Z6** | `iz_chancery` — Imperial Legate's Salon & Watch "Quiet-Copy" Attic | `x ∈ [-24, +24], z ∈ [-34, +6]` | `+4.4` | `4.0 m` / `3.2 m` attic | Jettied Hardwood Lake-View Gallery, **Imperial Legate's Crater-Map Salon (`iziz_court_map_table`, armillary, library)**, Art Deco Fan-Screen Secret Latch -> **Watch Intelligence "Quiet-Copy" Cipher Attic** (disassembled Republican spyglass & Deviser rubbing!) | Refined electric torcheres in Salon; focused green-shaded optical desk lamp in Attic |
| **Z7** | `iz_badgir_tower` — 4-Sided *Badgir* Ancient-Radio & Heliograph Tower | `x ∈ [+22, +38], z ∈ [-38, -22]` | `+4.4` / `+11.0` / `+22.0` | `22.0 m` open *badgir* roof | Tower Spiral Stair, **Repaired Ancient-Radio Relay Room (`+11.0 m`, `iziz_vassal_ancient_radio`)**, Louvred *Badgir* Wind-Shaft, **`+22.0 m` Optical Heliograph Deck (`iziz_court_heliograph`)** overlooking Lake Erehwon & Devisers Quarter | Cool amber Ancient-radio CRT/filament glow -> dazzling 360° lake & city sunlight |
| **Z8** | `iz_pouch_vault` — Subterranean Rare-Earth Assay & `0.5 t` Pouch Strongroom | `x ∈ [-22, +18], z ∈ [-24, +6]` | `-3.6` | `3.2 m` iron-strapped vault | Wrought-Iron Cell Grate & Guard Desk, **Rare-Earth Ore Spectral Assay Bench**, Stacked Rare-Earth & Goldwork Crates, **`0.5 t` Customs-Immune Diplomatic Pouch Cage** (with tampered crescent-nick black crate!) | Cool vaulted shadow + sharp overhead electric caged bulbs |

---

## 4. Interactive Gameplay: 19 Physical-Verb Gadgets & 3 Cross-Zone Links

### 19 Physical-Verb Gadgets
1. **Extraterritorial `Diplomacy_TierB_FondacoLimitStele` & Mast Halyard** (`Z1`) — inspect Treaty of Erehwon bounds and hoist/check Iziz Imperial Sun & Protecting-Power signals.
2. **`iz_six_wheeler` Courier Convoy Truck & Twins Choke-Gauge** (`Z1`) — inspect overland Catch-road suspension, spare lung-salt canisters, and Two Horns `4%` split-tally board.
3. **`iz_catulus` Hound-Sized Survey Drone (`iziz_mech_cradle`)** (`Z2`) — run a non-combat optical & leg-servo calibration cycle (**Cross-Zone Link #1**).
4. **Mech-Parts Actuator Crate & Forgemaster's Caliper Bench** (`Z2`) — inspect Iziz's `100%` monopoly mech joints, iron ingots, and clockwork diplomatic gifts (`KInventory` clockwork curio).
5. **Imperial Legate's Audience Throne & Emperor Vinzenda IX Bust Lararium** (`Z3`) — inspect the fresh Hook-Recapture victory laurel and Sun-and-Orb state regalia.
6. **Art Deco Sun-Ray Lectern & Treaty Scroll** (`Z3`) — read diplomatic protocol governing Erehwon rare earths vs. Iziz arms/mercenaries.
7. **Electric Great Chandelier Switch-Panel (`vLit`)** (`Z3`) — toggle municipal `xa_generator` power across the Audience Dome chandeliers (**Cross-Zone Link #2**).
8. **`House Getmastarz` vs. `House Goldanda` Factors' Scale (`KMoney`)** (`Z4`) — trade mech parts, iron, gunpowder, pearls, rare earths, tea, silk, and exchange `20 quds <-> 1 Izani Talent`!
9. **`MC-02` Izani Watch Mercenary Contract Ledger** (`Z4`) — inspect Xanadu Treasury contracts posting hired Izani musketeers to Strongwall & Gihon.
10. **Solar Chapel Altar & Gilt Sun Relief** (`Z5`) — kindle a solar taper and receive a quiet *Flamen* blessing.
11. **Municipal Electric Transformer & Fuse Box** (`Z5`) — inspect the armored copper conduit feeding from `xa_generator` across Fondaco Ave.
12. **Crater & Catch-Road Map Table (`iziz_court_map_table`)** (`Z6` `+4.4 m`) — examine live front-line pins around newly retaken **Hook**, Voth's counter-push, Talia, Pylon, and Erehwon!
13. **Imperial Legate's Brass Armillary & Library Shelves** (`Z6` `+4.4 m`) — inspect Iziz–Dalab–Historian diplomatic correspondence (noting Order of Historians' Keepwell at Talia!).
14. **Art Deco Fan-Screen Secret Latch -> "Quiet-Copy" Optical Bench** (`Z6` `+4.4 m`) — unlatch hidden screen into the Watch Intelligence attic; inspect disassembled Iron Republic spyglass, Rare Devisers sonic rubbing, and cracked crescent-nick pouch seal!
15. **Repaired Ancient-Radio Console (`iziz_vassal_ancient_radio`)** (`Z7` `+11.0 m`) — tune crackling carrier frequency toward Talia/Strongbow relay (**Cross-Zone Link #3**).
16. **4-Sided *Badgir* Louver Wheel** (`Z7` `+11.0 m`) — adjust wind-catcher dampers to funnel cool Lake Erehwon breezes down into the Legate's Salon.
17. **Roof Heliograph Sight (`iziz_court_heliograph`)** (`Z7` `+22.0 m`) — sight across Lake Erehwon toward Strongbow Lift's southern rim and down onto Rare Devisers' district (`150 m` SW).
18. **Rare-Earth Spectral Assay Lamp & Ingot Scale** (`Z8` `-3.6 m`) — test Erehwon rare-earth ore purity essential for Iziz mech actuators.
19. **`0.5 t` Diplomatic Pouch Weigh-Cage & Crescent-Nick Black Crate** (`Z8` `-3.6 m`) — weigh the sovereign pouch (`498 kg / 500 kg`!) and inspect the tampered Watch Intelligence contraband crate inside!

### 3 Cross-Zone Mechanical Links
1. **Municipal Electric Switchboard (`Z5`) <-> Audience Chandelier (`Z3`), Ancient Radio (`Z7` `+11 m`) & Strongroom Bulbs (`Z8`):** Throwing the auxiliary breaker shifts the embassy between crisp municipal `xa_generator` electric glow and emergency backup battery amber!
2. **`iz_catulus` Drone Calibration (`Z2`) <-> Legate's Map Table Beacon (`Z6` `+4.4 m`):** Activating the Catulus optical telemetry test pings a rhythmic amber indicator lamp directly onto the Crater-Map Table upstairs!
3. **Ancient-Radio Tuning (`Z7` `+11.0 m`) <-> Watch "Quiet-Copy" Attic Ticker (`Z6` `+4.4 m`):** Locking the Strongbow-Talia carrier band prints a fresh cipher pulse strip inside the Watch Intelligence Attic!

---

## 5. Real Character Models (`KratorSimCrowd` MPFB2), `KMover` & 7-Day Schedule

- **Population:** **66 embodied, named MPFB2 NPCs** (`KratorSimCrowd` verified `izani` + `xanadu_expats` + `xanadu` 1K PBR tiers + sculpted `iz_folk.gd` cloud-VM fallback; authentic Izani names via `KSimNames.resolve_culture("izani")`, e.g., *Edguarda Goldanda*, *Mav Getmastarz*, *Gualtar de Talia*, *Rroza Salvajar*) driven by **`KMover`/`KTownWalk` at `KGamePace` (`0` catchups over 7.5-day sim)**:
  - **Imperial Diplomatic Corps (`10`):** Imperial Legate (`aedile` / `noble` — *Vinzenda Silvarkron*), Deputy Chancery Scribe (`xan_iziz_guild_archivist_09`), Solar *Flamen* (`flamen`), 2 Heraldic Attaches (`noble`), 2 Watch Intelligence "Quiet-Copy" Agents (`xan_iziz_guild_enforcer_18` + `tal_scholar`), 3 Clerks.
  - **Rival Noble Merchant Houses (`16`):** `House Getmastarz` Chief Factor & 6 clerks/assayers (`xan_izani_banker`, `trade`, `xan_iziz_guild_alchemist_03`); `House Goldanda` Chief Factor & 6 clerks/brokers (`xan_izani_banker`, `trade`) competing for rare earths and pouch weight; 2 Salvage Forgemasters (`forgemaster_pilot`, `pyl_salvager`).
  - **Izani Watch Garrison (`18`):** `10` Copper-Sallet `MC-02` Watch (`watch`), `4` Hex-Plate Praetorian Legate Guards (`praetorian`), `4` Hired Izani Musketeers awaiting Xanadu posting (`xan_hired_musketeer` / `pc_rigo_iziz_musketeer`).
  - **Courtyard Crew & Visiting Cross-Faction Envoys (`22`):** `8` Courier drivers/mechanics/porters (`trade`, `xan_iziz_guild_apprentice_12`), `4` visiting **Xanadui courtiers & Treasury buyers** (`xanadu` `sultan_court`, `mint_assessor`), `3` visiting **Two Horns** split-tally clerks (`house_two_horns`), `3` **Dasri** neighboring courtyard merchants (`xan_citadel_envoy`), `2` wary **Rare Devisers** visiting brokers (`house_rare_devisers`), and `2` **Dalab** reciprocal attachés (`dalabites` `noble` — **canonical green skin `#9cae78..#4c6436`**!).
- **7-Day Embodied Schedule:**
  - **Manḍē (1):** Solar Chapel dawn rite (`07:00`), `iz_catulus` diagnostic servo run (`10:00`), Getmastarz vs. Goldanda weekly rare-earth price-fixing auction in `Z4` (`13:00–16:00`).
  - **Tyusḍē (2):** **Xanadu Treasury & Mercenary Parley (`10:00–14:00`)** in the Verdigris-Copper Audience Dome — Xanadui buyers negotiate mech parts & `MC-02` musketeer contracts for Strongwall/Gihon!
  - **Vensḍē (3):** `iz_six_wheeler` Courier load check & Two Horns `4%` split-tally settlement (`09:00–13:00`); Dalab reciprocal attaché courtesy tea (`15:00`).
  - **Tarsḍē (4 — DIPLOMATIC POUCH SEALING DAY!):** Live weighing & lead-sealing of the **`0.5 t` Customs-Immune Diplomatic Pouch** in `-3.6 m` `Z8` (`10:00–14:00`), followed by covert Watch Intelligence "Quiet-Copy" cipher shift in `Z6` (`19:00–22:00`)!
  - **Firaiḍē (5):** Rare Devisers wary salvage parley at the South Forecourt (`11:00–13:00`); Strongbow-Talia Ancient-Radio carrier window in `Z7` (`16:00–18:00`).
  - **Sa'arḍē (6 — IMPERIAL BANQUET & ELECTRIC SALON!):** Evening electric-lit diplomatic banquet on *klinae* in `Z3` (`18:30–22:00`) showcasing Iziz clockwork gifts and Hook-recapture toasts!
  - **Sanḍē (0):** Quiet Solar Chapel liturgy, Praetorian guard rotation, Legate studying the Hook–Voth crater map table alone.

---

## 6. Asset Reuse, Meshy Authorization, Open-World Fit & Verification Gates

- **Reused Canon Assets:** `kits/iziz-vernacular/` architectural kit grammar (`VPAL.orange`, `VPAL.sand`, `vCopperB`, `vLit`), `kits/catalog/krator-master-furniture-iziz.js` & `izpalace.js` (Vinzenda IX bust lararium, crater map table, sun-ray lectern, Ancient radio console, `iziz_mech_cradle`, electric chandelier), `kits/mechs/` **`iz_catulus`** drone, `kits/motor-vehicles/` **`iz_six_wheeler` Courier**, `dip_embassy_protecting_power_mast_rig`, `Diplomacy_TierB_FondacoLimitStele`, `godot/data/props/trade/` (rare earths, iron, arms, gunpowder, cacao, silk, tea, opium chests).
- **Meshy Textures & Hero Props (Owner-Authorized):** Ideal Meshy slots: (1) articulated **`iz_catulus` Hound-Sized Survey Drone** on hydraulic cradle, (2) sculpted **Emperor Vinzenda IX Imperial Bust & Sun-and-Orb Relief**, (3) Art Deco **Brass & Glass Electric Chandelier (`vLit`)**, and (4) **Repaired Ancient-Radio Relay Console** with vacuum tubes and brass tuning dials. Document exact slots in `README.md` with sculpted procedural/lathed fallbacks.
- **Open-World Integration:** Mounts 1:1 into Erehwon District D7 East (`X = -586..-466, Z = -42..+38`) inside `xa_erehwon_city_mount.gd`, preserving Dasri's West Wing (`X = -580..-540`), North Waterfront Road, and South Fondaco Ave (`xa_generator` right across the street!).
- **Verification Gates (`grand-interiors` Steps 1–12):** `audit_plan.py` (`0` faults incl. Zero-English-in-3D, Twins `3.5×3.2 m` gauge check & non-`#fff` sand-render check), `erewhon_iziz_plan_test.gd` (`0` faults), `erewhon_iziz_sim_test.gd` (`66/66` MPFB2 outfits/clips, 7.5-day `KMover` `0` catchups, `0` `KMoney` residuals incl. `20 quds = 1 Talent`, `KQuestFlags` neg+pos PASS), `erewhon_iziz_walk_test.gd` (100% rooms flooded `-3.6 m` to `+22.0 m`, `leaks=0`, `LookAudit: holes=0, backs=0, insides=0`, 19 gadgets + 3 links PASS), `coplanar.py --min=0.50` (`0` pairs across all 8 zones), 20-shot suite incl. dusk electric-glow contrast + both cuts, and Fresh Blind Critic **`VERDICT: PASS`** (`>= 8.0`, `0` P0s).

---

## 7. Opt-In Role-Flag & Generic-Fallback Dialogue Contract (`core/quest/`)

Per [`spec_core_quest_role_flags.md`](spec_core_quest_role_flags.md), the Erewhon Iziz Embassy **defaults to generic stranger mode (`flags = {}`)**; ordinary citizens may visit the Forecourt, trade at the public Bourse counter, admire the Solar Chapel, and view the Courier yard, while Legate private salons, Strongbow courier pouch handoffs, Rare Deviser tech parleys, and Watch "Quiet-Copy" briefings require registered opt-in flags in `core/quest/role_flags.json` & `core/quest/roles/erewhon-iziz-embassy.json`:

| Role / Event Gate (`core/quest/roles/erewhon-iziz-embassy.json`) | Required Opt-In Flag(s) | Conferred By | Role-Gated Dialogue / Activity | Default Generic Fallback (`flags = {}`) |
|---|---|---|---|---|
| `iziz_embassy.legate_salon_audience` | `origin.xanadu_noble` OR `quest.gihon_heir_summons` OR `event.iziz_pouch_accredited` OR `event.orchard_laureate` | Noble origin, Heir's summons, embassy accreditation, or Orchard laureate | Imperial Legate admits PC to `+4.4 m` Crater-Map Salon to discuss Hook–Voth war supply, rare-earth licences & mercenary contracts | Formal copper-sallet Watch courtesy directing visitors to the ground-floor public Factors' Bourse |
| `iziz_embassy.strongbow_caravan_pouch` | `quest.strongbow_messenger` OR `quest.two_horns_factor` OR `event.two_horns_vouched` | Strongbow dispatch or Two Horns logistics voucher | Getmastarz & Goldanda factors grant direct `0.5 t` pouch weigh-room access & negotiate Twin-Pass `4%` split-tally disputes | Routine cargo-schedule inquiry and standard public `qud`-to-Talent currency exchange |
| `iziz_embassy.deviser_salvage_parley` | `event.devisers_proven_ally` | Rare Devisers loyalty across Fondaco Ave | Forgemaster & Watch Intelligence officer shift into razor-sharp diplomatic rivalry — probing for sonic/bore tech or offering covert trade | Polite generic admiration of Erehwon's craftsmen while keeping the Catulus gantry corded off |

- **QA & Automated Test Gate:** `erewhon_iziz_sim_test.gd` MUST assert both **negative** (`flags = {}` -> public Bourse only & Legate Salon/Pouch Vault gated) and **positive** (`--role-flag=quest.strongbow_messenger` and `--role-flag=event.devisers_proven_ally` -> unlocks pouch weigh-room & Deviser rivalry parley!).
