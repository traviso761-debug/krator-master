# Dalab Fellgang Mission at Blakhed — Revamp Plan
### *The Sovereign Cryo-Assay Enclave, Alpine Seed Bank, Soft-Power Healers' Hall & Giant Toll-Yard* (`godot/blakhed_dalab_mission.tscn`)

A standalone, walkable Godot 4.7.2 grand diplomatic, scientific, and customs compound designed to revamp **Dalab's Fellgang Mission at Blakhed (`dalab.blakhed`, Ring 2 `bm.0`, linked operationally to the Stairhead Toll Post `Blaktol`)**. Designed as the **exact thematic and climatic inverse of the Thalaba Bio-Hub** (`godot/thalaba_dalab_hub.tscn`): whereas Thalaba is a warm (`1,507 m`, `1.33 atm`), covert biotech enclave *inside Xanadu* paying a tithe to the Sultan, Blakhed sits at **`3,653 m` (`1.01 atm`, freezing `Dsb` `+3 °C` / `-17 °C` winter nights)** inside Dalab's **own claimed sovereign polygon** (`Realm of Dalab` overlapping `Fellgangs`) — where Dalab **collects** a **`10%` toll-in-kind** on the Gorge Stair, assays pond and glacier ice to keep Nulab and Ledge's cryo-gene stores alive, wins reluctant Fellgang goodwill through an open **Alpine Healers' Hall**, banks frost-adapted rim flora in a sub-zero **Seed Bank**, stations towering **`3.4–4.1 m` Giants** behind `4.5 m+` stone pylons, and quietly runs a **Skinchanger *Sica* Intelligence Desk** monitoring Wildcat's Pack, Golden Tears, and escaped Dalab Giants sheltering in southern cliff pueblos!

> **Canonical Skin & Architecture Correction (Locked):** Every Dalabite and Giant MUST render with canonical **photosynthetic green skin (`#9cae78..#4c6436`)** (`LORE.md:221`; `godot_native_peoples.json:6655`) — explicitly correcting the warm-brown stand-in bug from the older JS sim (`78-bk-sim.js:108`)! Architecturally, per `settlements/dalab/PLAN-REVAMP.md:342`, Blakhed's Dalab compound **blends Cahokian rammed earth (`dEarth`) and monumental carved basalt relief pylons with local Fellgang dark rim-slate plinths and storm-eaves**, flying **red and turquoise banners** above twin stone-pyloned gates!
> **Strict Lighting & Signage Law:** **Zero English in 3D** (High-Tongue preserved Ancient-terminal glyphs & geometric Dalab solar-eye reliefs only); strictly separate **amber sacred God-light lanterns** (Temple, God-Cabinet Terminal, Seed Vault) from **utilitarian peat hearths & cold-blue ice-assay chambers** (`02-NEW-DALAB...:16-22`).

---

## 1. Existing Site Fit, Canon Coordinates & Gaps Resolved

### 1.1 Exact Coordinates & Climate (`settlements/blakhed/`, `69bn-bk-town.js`, `69bo-bk-ring.js`, `wr-tune.js`)
- **Scale Model `5.1`:** Town Mission `dalab.blakhed` (`bm.0`) sits in inner-to-middle **Ring 2**, **`~185–195 m` ESE** of Blakhed's Peace Stone `(0, 0)` fronting the Market approach and Caravan Road (elev **`+3,653 m`**, `1.01 atm`, `Dsb` `+3 °C`, winter `-17 °C`, `894 mm/yr` winter snow). Linked operationally `24–25 km` NE downstream to the **Stairhead Toll Post `Blaktol`** (`449.2, 1392.8`, elev `3,229 m`, `6` buildings incl. `dalab_giant_hall`).
- **Existing Compound Footprint (`69bn-bk-town.js:82-86, 102-104, 226-251`; `90s-bk-world.js:681-704`):** **`156 m × 132 m`** fortified enclosure bounded by a **`2.4 m` rammed-earth perimeter wall** with **two stone-pyloned, relief-banded gates** flying **red and turquoise Dalab banners**.
- **Existing Roster (`20` town bldgs `232` staff + `6` Stairhead `Blaktol` bldgs `48` staff = `280` scaled / `160` at 5k scale):** `dalab_temple`, `dalab_healers`, `dalab_seed_bank`, `dalab_priest_house`, `dalab_noble_c` (Chief Factor's Manor), `dalab_scribes` (Reckoning Hall), `dalab_inn` (Caravan Lodge), `dalab_warehouse` (Toll & Caravan Store), `dalab_shops`, clerks'/guards' rowhouses, `dalab_well`, `dalab_watchtower`, plus `dalab_giant_hall` at Stairhead.
- **Standalone Scene Anchor:** Compact, densely articulated **`146 m E–W × 124 m N–S`** walkable compound fitting 1:1 inside `bm.0`'s `156 × 132 m` perimeter wall, adding a dedicated **Giant Emissary & Escort Guardhouse (`4.6 m` arches)** inside the east gate so `4` towering `3.4–4.1 m` Giants (including 4-armed Temple Guardians!) physically patrol the toll yard!

### 1.2 Gaps in Existing `settlements/blakhed/` Build Resolved by This Revamp
1. **No Giants, Genepriests, Healers, or Skinchangers in Town Sim:** Replaces the 2-role JS stub (`dalab-factor` + `dalab-guard`) with the full Dalab caste hierarchy: **High-Tongue Genepriests & Arch-Biologist** (*Doctor*, *Supervisor*, *Geneticist*), **Low-Tongue Reckoning Clerks & Healers** (*Teben Datrada*), **2-arm Patrol & 4-arm Temple Giants** (*Batch Seben-Wan*), **`2.4 m` striped pack-lizard drovers**, and covert **`skinchanger_sica_agent`** watchers!
2. **Untapped Thalaba Cold-Chain Narrative Arc:** Physically wires Blakhed's **Cryo-Ice Assay & Cold-Chain Seed Bank** directly into the world-wide biogel logistics revealed in `godot/thalaba_dalab/` (`Batch #09` ice-packed Giant phials, `td_words.gd:81`), showing *where* Dalab's vital cold-chain ice comes from and *why* Dalab guards Blakhed's rim peace so jealously!
3. **Missing Giant Refugee Diplomatic Tension:** Stages the quiet flashpoint between Dalab's sovereign toll-enforcers and Fellgang/Wildcat rim clans over **Dalab-fugitive Giants** sheltering in South-Rim cliff pueblos (`SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md:34`).

---

## 2. The Grand-Interiors Brief (10-Point Architectural Worksheet)

1. **One-Sentence Thesis:**
   > *Blakhed's Dalab Mission is the cold northern anchor of a green-skinned bio-empire — a red-and-turquoise bannered rammed-earth fortress where High-Tongue genepriests assay glacier ice to keep Nulab's cryo-vaults alive, Dalab healers quietly earn wary Fellgang trust with alpine medicine, 4-meter Giants tower under stepped basalt lintels, and hidden Skinchanger agents track both Golden Tears caravans and runaway Giants along the rim.*

2. **Idea of Movement (One Line a Child Could Draw):**
   > **Enter between red-and-turquoise carved stone pylons past a towering Giant sentry, walk the welcoming public Healers' Hall and sun-heated Reckoning Court, step into the amber-lit Genepriest Temple and God-Cabinet Shrine, descend into the sub-zero Cryo-Ice Assay Vault and Alpine Seed Bank, and uncover the hidden Skinchanger Watch-Corridor overlooking the Caravan Lodge.** Cross the **West Market-Facing Pylon Gate (`0.0 m`)** (`4.8 m` tall for Giants & pack-lizards) into the broad flagged **Toll & Lizard-Caravan Court** (warmed by solar-facing dark-basalt basking strips for `2.4 m` striped pack-lizards!), turn north into the **Public Alpine Healers' Hall** (the mission's soft-power heart: frostbite wards, rim-herb distillation, and a transparent glass observation screen into the sterile **Reformation Couch Alcove**), continue into the **Reckoning Hall & `10%` Toll Exchange** (tracking Nulab grain-up / ice-eggs-rope-down tallies), climb the monumental stepped plinth (`+1.8 m`) into the **Solar-Eye Temple & God-Cabinet Terminal Shrine**, step east through the **Giant Emissary Guardhouse (`4.6 m` high doorways & heavy basalt bunks)** and **Chief Factor's Manor (`+3.8 m` terrace overlooking Blakhed's Peace Square)**, descend the cold-lock stair (`-3.6 m`) into the **Cryo-Ice Assay Lab, Biogel Cold-Chain Vault & Alpine Seed Bank**, and discover the narrow recessed **Skinchanger *Sica* Listening-Loft (`+3.8 m`)** tucked behind the **Caravan Lodge** rafters!

3. **Served & Serving Networks:**
   - **Served (Public Diplomacy, Healing & Worship):** Twin Red/Turquoise Pylon Gates, Flagged Toll & Pack-Lizard Basking Court, Public Alpine Healers' Hall, `10%` Reckoning & Grain-Exchange Hall, Caravan Lodge (`dalab_inn`), Solar-Eye Temple & God-Cabinet Shrine, and Chief Factor's Audience Terrace.
   - **Serving (Cold-Chain Biotech, Giant Logistics & Espionage):** Subterranean **Ice-Melting & Purity-Assay Sluice** draining melted glacier samples beneath `-3.6 m` Cryo-Vault; **Double-Walled Earth-Insulated Alpine Seed Bank** preserving frost-hardy `bellfir`, `lanternlobelia`, `frostoat`, and stolen **Tungang cold-altitude gene lines** (`LORE.md:246`); **Oversized Giant Mess & `4.35×`-Ration Larder** inside the Giant Guardhouse (`PROPOSAL-WEST-RIFT.md:320`); **Caravan Ice-Pack Loading Dock** packing insulated `Batch #09` / `cryo_vault_ancient_biogel_crate` hampers for the Gorge Stair winch down to Nulab; and the **Concealed Skinchanger Sica-Agent Watch-Corridor** spying on Golden Tears & Wildcat guests in the Caravan Lodge!

4. **Three Layers of Time:**
   - **Ancient Rim-Slate Cistern & Pre-Contact Bedrock:** Deep frost-stable fractured basalt beneath the bench, tapped to chill the `-3.6 m` Cryo-Vault passively even during `+23 °C` summer afternoons.
   - **Cahokian-Rim Blended Sovereign Enclave:** Stepped ochre-brown rammed earth (`dEarth`) rising over local Fellgang slate plinths, relief-carved basalt pylons, turquoise glazed ceramic trims, and twin-tier temple stairs.
   - **High-Tension Present (`10%` Toll & Fugitive Giants):** Freshly reinforced **Stairhead Toll (`Blaktol`) relay boards** (`dalab_span_pillar_signal_watch_rig`), emergency frostbite cots in the Healers' Hall after a cliff-crew accident, sealed **`Batch #09` Thalaba cryo-shipping tags**, and red-inked **Fugitive Giant recovery orders** hidden inside the Skinchanger Watch-Corridor!

5. **Visual & Cultural Laws:**
   - **Material & Colour Law:** Warm Cahokian rammed earth (`#a88762`) mortared seamlessly over cool Fellgang dark rim-slate footings (`#3d434a`), crowned by **deep crimson (`#8e2824`) and vivid turquoise (`#2a8f8a`) banners and glazed relief bands**, dark carved Tiwanaku-style basalt lintels, amber resin God-light globes, frosted alpine greenhouse glass, and **pale glacial ice-blue inside the `-3.6 m` Cryo-Vault**!
   - **Strict 3-Tier Lighting Law (Canonical Dalab Sacred-Lantern Rule):**
     1. **Highland `Dsb` Crisp Daylight (`09:36`)** flooding the Toll Court, basking pack-lizard flagstones, and red/turquoise banner pylons.
     2. **Sacred Warm-Amber God-Light Globes** strictly reserved for the **Solar-Eye Temple, God-Cabinet Terminal (`dalab_god_cabinet_terminal_shrine_rig`), and Seed Vault reliquary shelves** (`02-NEW-DALAB...:16-22`).
     3. **Clinical Cool-White Ice-Refracted Light & Utilitarian Peat Hearths** inside the Healers' Hall, Cryo-Ice Assay Lab (`-3.6 m`), Giant Guardhouse, and shadowed Skinchanger Watch-Corridor (`<= 26/32` lights)!

6. **One Object Met Three Times (plus Silent Storytelling Devices):**
   - **The Turquoise-Banded Cryo-Tag (`Batch #09 — Ice-Grade I / Cold-Chain Dispatch`):**
     1. Lashed onto a freshly assayed **glacier-ice biogel hamper** on the Toll Court pack-lizard scale, stamped with Nulab's downstream Stairhead routing glyph.
     2. Clipped beside a **cracked Thalaba sulfur-biogel phial** on the Arch-Biologist's microscope bench in the `-3.6 m` Cryo-Ice Assay Lab — proving Thalaba's sulfur-fed `Batch #09` relies on Blakhed's ultra-pure glacier ice to survive transit!
     3. Found **charred at one corner** inside the hidden **Skinchanger Watch-Corridor** beside a sketched **4-meter Giant footprint** taken from a southern cliff pueblo — revealing that a runaway Giant from `Batch #09` raided an Ice Road sledge to steal stabilizer phials!
   - **Silent Storytelling Devices:**
     - **Dual-Scale Doorways Everywhere:** Every public court arch and the East Giant Guardhouse sports towering `4.6 m` stepped basalt lintels (`3.4–4.1 m` Giants walk upright without stooping!), while the covert Skinchanger Watch-Corridor narrows to tight `1.85 m` low beams that no Giant could ever enter.
     - **Fellgang Gratitude Tokens in the Healers' Hall:** Beside clinical Dalab glass jars hang three small knotted Fellgang hemp charms left by frostbitten Fowlers whose fingers the Dalab healers saved — showing why Blakhed tolerates Dalab even while resenting its `10%` toll!

7. **Human & Giant Scale Clearances:** Giant-accessible zones (`Z1`, `Z3`, `Z5`, `Z7` approach): doors **`>= 2.8 m wide × 4.6 m tall`**, ceilings **`>= 5.4 m`**. Human-only zones (`Z2`, `Z4`, `Z6`, `Z8`): doors `>= 1.6 m × 2.5 m`, stairs `rise <= 0.20 m / tread >= 0.30 m`. Zero doorways obstructed (`>= 1.2 m` clear).

8. **Acoustics, Smell & Tactile Atmosphere:** Deep rhythmic thud of Giant spear-butts on basalt flags; leathery hiss of striped pack-lizards warming on solar stones; clean smell of juniper antiseptic and warm broth in the Healers' Hall; muted electronic hum of the **God-Cabinet Terminal** inside the amber Temple; brittle crack of glacier-ice core samples and quiet condensation drip inside the `-3.6 m` Cryo-Vault!

9. **Hero Orthographic Section Cuts (Shots 19–20):**
   - **Shot 19 (E–W Longitudinal Cut):** Slices straight through **West Red/Turquoise Pylon Gate (`0.0 m`) -> Flagged Toll & Lizard Court -> Raised Solar-Eye Temple (`+1.8 m`) -> `-3.6 m` Cryo-Ice Assay Lab & Alpine Seed Bank directly beneath -> Giant Emissary Guardhouse (`5.6 m` headroom)**!
   - **Shot 20 (N–S Cross Cut):** Slices through **Public Alpine Healers' Hall -> Reckoning Hall (`0.0 m`) -> Chief Factor's Manor (`+3.8 m`) -> Caravan Lodge & Concealed Skinchanger Watch-Corridor (`+3.8 m`)**!

10. **Strict Canon & Safety Laws:** **Photosynthetic green skin `#9cae78..#4c6436` on ALL Dalabites and Giants (zero brown-skin fallback!)**; zero English in 3D; zero code identifiers in UI prompts; `coplanar.py --min=0.50` = `0` pairs across all 8 zones; respect the unnamed Fellgang rim herd animal boundary.

---

## 3. Master 8-Zone Spatial Plan & Step 1 Arithmetic Gates

| Zone # | Zone ID & Name | Local Footprint (`x, z` m) | Floor Elev (`y` m) | Ceiling / Height | Key Rooms (32 total) | Signature Lighting Law |
|---|---|---|---|---|---|---|
| **Z1** | `bd_toll_court` — Twin Pylon Gates, Toll Yard & Lizard Basking Court | `x ∈ [-68, +22], z ∈ [-24, +24]` | `0.0` | Open sky (`4.8 m` pylons) | West Market Pylon Gate, East Caravan/Stairhead Pylon Gate, Solar-Heated Pack-Lizard Basking Yard, Ice/Grain Toll Scale Shed, Signal Watchtower (`dalab_span_pillar_signal_watch_rig`) | Crisp highland sunlight + red/turquoise banner bounce |
| **Z2** | `bd_healers` — Public Alpine Healers' Hall & Reformation Alcove | `x ∈ [-64, -18], z ∈ [+24, +58]` | `0.0` | `4.6 m` timber-earth hall | Fellgang Frostbite Triage Ward, Rim-Herb Apothecary & Tea Hearth, Glass-Screened Reformation Couch (`dalab_hall_of_reformation_vat_couch_rig`), Healer's Recovery Alcoves | Bright north skylight + clean clinical warm hearth lamps |
| **Z3** | `bd_reckoning` — Reckoning Hall, Toll Store & Grain Exchange | `x ∈ [-18, +32], z ∈ [+24, +58]` | `0.0` | `5.4 m` (Giant-height) | `10%` `Blaktol` Toll Counting Room, Nulab Grain & Fish Ration Store, Factor's Exchange Row, Toll-Clerk Archive | Bright clerestory daylight + warm bronze ledger lamps |
| **Z4** | `bd_temple` — Solar-Eye Temple & God-Cabinet Shrine | `x ∈ [-16, +34], z ∈ [-22, +20]` | `+1.8` | `8.8 m` stepped vault | Stepped Basalt Processional Porch, Solar-Eye Nave, **God-Cabinet Terminal Shrine (`dalab_god_cabinet_terminal_shrine_rig`)**, High-Tongue Genepriest Study | **Sacred amber God-light globes** + recessed turquoise zenith slit |
| **Z5** | `bd_giant_hall` — Giant Emissary Guardhouse (`4.6 m` Clearances) | `x ∈ [+34, +72], z ∈ [-26, +26]` | `0.0` | `6.0 m` monolithic vault | `4.6 m` Giant Muster Arch, Giant Basalt Bunks (`4` alcoves), Giant Spear & Tiwanaku Shield Rack, `4.35×`-Ration Giant Kitchen & Cauldron Hearth | Broad daylight arch + warm low-slung hearth braziers |
| **Z6** | `bd_factor_manor` — Chief Factor's Manor & Rim Terrace | `x ∈ [+22, +68], z ∈ [+26, +58]` | `+0.0` / `+3.8` | `4.0 m` / `4.2 m` | Factor's Receiving Hall, Diplomatic Map Parlor (Stairhead `Blaktol` & Rift relief), Upper Rim Viewing Terrace (`+3.8 m`), Deputy Clerk's Quarters | Crisp highland terrace sun + refined turquoise-shaded oil lamps |
| **Z7** | `bd_lodge_spy` — Caravan Lodge & Hidden Skinchanger Watch-Corridor | `x ∈ [-64, +24], z ∈ [-58, -24]` | `0.0` / `+3.8` | `3.8 m` / `2.4 m` covert loft | Public Caravan Lodge Taproom, Guest Rooms (Xanadui/Fellgang travelers), **Hidden Panel -> Skinchanger *Sica* Watch-Corridor (`+3.8 m`, `1.85 m` low ceiling!)**, Surveillance Slits & Fugitive-Giant Dossier Desk | Warm cozy lodge hearth below; hushed cool shadow + single shielded lamp above |
| **Z8** | `bd_cryo_vault` — Subterranean Cryo-Ice Assay Lab & Alpine Seed Bank | `x ∈ [-32, +38], z ∈ [-20, +32]` | `-3.6` | `3.4 m` insulated basalt | Frost Airlock & Meltwater Sluice, Glacier-Ice Purity Assay Bench, **`Batch #09` Biogel Cold-Chain Vault** (`dalab_vat_biogel_carboy_crate`, `cryo_vault_ancient_biogel_crate`), Earth-Chilled **Alpine Seed Bank** (rim flora + cold-gene vials) | **Glacial pale-blue frost-lamp reflections** + amber sacred reliquary glow over Ancient seed vials |

---

## 4. Interactive Gameplay: 19 Physical-Verb Gadgets & 3 Cross-Zone Links

### 19 Physical-Verb Gadgets
1. **West Pylon Gate Toll-Banner Hoist** (`Z1`) — raise/inspect red-and-turquoise sovereign transit flags & check active `Blaktol` `10%` toll status.
2. **Solar-Heated Pack-Lizard Basking Yard & Tack Scale** (`Z1`) — inspect `2.4 m` striped pack-lizard harness & weigh incoming pond-ice hampers.
3. **Stairhead Relay Signal Watch (`dalab_span_pillar_signal_watch_rig`)** (`Z1` watchtower) — operate optical/horn semaphore signaling toward `Blaktol` (`24 km` NE) (**Cross-Zone Link #1**).
4. **Healers' Hall Frostbite Triage Tray & Fellgang Charms** (`Z2`) — brew alpine juniper-and-goldroot poultice (`KInventory` frost-salve) & read Fellgang gratitude charms.
5. **Reformation Vat-Couch (`dalab_hall_of_reformation_vat_couch_rig`)** (`Z2`) — inspect sterile Dalab tissue-mending vat couch through the observation screen (non-intrusive diagnostic scan).
6. **Reckoning Hall `10%` Toll Abacus & Grain Measure** (`Z3`) — inspect Nulab `600 t/yr` grain-up vs ice/egg/rope-down ledgers and trade highland rations via `KMoney`.
7. **Stairhead Gin-Hoist Cable Sample & Toll Chest** (`Z3`) — inspect `lobelarch` hawser wear test and `Blaktol` tenth-in-kind sample crate.
8. **Solar-Eye Temple Ritual Offering Basin** (`Z4` `+1.8 m`) — place a rim-herb sprig or ice crystal beneath the carved solar-eye lintel.
9. **God-Cabinet Terminal Shrine (`dalab_god_cabinet_terminal_shrine_rig`)** (`Z4` `+1.8 m`) — awaken the amber-glowing Ancient diagnostic terminal; prints rhythmic High-Tongue biological telemetry pulses (**Cross-Zone Link #2**).
10. **Genepriest's High-Tongue Taxonomy Codex** (`Z4` `+1.8 m`) — inspect preserved Ancient botanical & cold-tolerance lineage notes (*Doctor Margaret*'s folio).
11. **Giant Spear & Tiwanaku Eye-Shield Rack** (`Z5`) — inspect towering `3.8 m` bronze spears and twin 4-arm Guardian shields (`dalab_tiwanaku_eye_shield`).
12. **Giant `4.35×`-Ration Cauldron & Basalt Mess Table** (`Z5`) — inspect massive grain-and-broth kettles proving the sheer caloric logistics of keeping Giants on the rim!
13. **Chief Factor's West-Rift Relief Table** (`Z6`) — inspect carved terrain model spanning Blakhed, Blaktol Stairhead, Nulab, Cat's Bowl, and Sunstep Cliff Pueblos.
14. **Upper Rim Viewing Telescope (`+3.8 m`)** (`Z6`) — sight across town toward the Peace Stone and east toward the Golden Tears walled compound.
15. **Caravan Lodge Tea-and-Grain Bar & Guest Register** (`Z7`) — trade caravan provisions (`KMoney`) and read who stayed overnight from Erehwon and the Winterings.
16. **Concealed Panel -> Skinchanger *Sica* Watch-Slit & Dossier Desk** (`Z7` `+3.8 m`) — slide hidden timber latch into the low-beam surveillance corridor, peer into the guest room below, and inspect the charred **`Batch #09` tag + 4 m Giant footprint sketch**!
17. **Cryo-Ice Purity Microscope & Melt-Sluice Valve** (`Z8` `-3.6 m`) — test a pond-ice vs blue glacier-ice core sample for dissolved mineral purity (**Cross-Zone Link #3**).
18. **`Batch #09` Biogel Cold-Chain Carboy Rack** (`Z8` `-3.6 m`) — inspect ice-packed `dalab_vat_biogel_carboy_crate` and `cryo_vault_ancient_biogel_crate` hampers bound down the Gorge Stair.
19. **Alpine Seed Bank Cryo-Cylinder Carousel** (`Z8` `-3.6 m`) — rotate frosted glass seed jars containing `bellfir`, `lanternlobelia`, `frostoat`, `snow potato`, and sealed cold-tolerance tissue vials.

### 3 Cross-Zone Mechanical Links
1. **Signal Watch Rig (`Z1` tower) <-> Reckoning Hall Toll-Bell (`Z3`):** Signaling a fresh Stairhead convoy arrival from the watchtower rings the Reckoning Hall brass indicator and dispatches Giant guards & lizard-drovers from `Z5`/`Z1` to the East Pylon Gate!
2. **God-Cabinet Terminal (`Z4` `+1.8 m`) <-> Cryo-Vault Seed Carousel (`Z8` `-3.6 m`):** Running a cold-lineage diagnostic query on the Temple's Ancient terminal illuminates the matching sample shelf amber inside the `-3.6 m` Alpine Seed Bank directly beneath!
3. **Cryo-Vault Melt-Sluice Valve (`Z8` `-3.6 m`) <-> Healers' Hall Cold-Water Cistern (`Z2`):** Cycling the sub-zero meltwater valve visibly flushes chilled sterile snowmelt into the Healers' Hall apothecary trough upstairs!

---

## 5. Real Character Models (`KratorSimCrowd` MPFB2), `KMover` & 7-Day Schedule

- **Population:** **64 embodied, named MPFB2 NPCs** (`KratorSimCrowd` verified 1K PBR tiers + sculpted `bd_folk.gd` cloud-VM fallback — **STRICTLY green photosynthetic skin `#9cae78..#4c6436` for ALL Dalabites and Giants!**) driven by **`KMover`/`KTownWalk` at `KGamePace` (`0` catchups over 7.5-day sim)**:
  - **High-Tongue Dalab Elite (`6`):** Arch-Biologist *Doctor Margaret* (`arch_biologist`), Solar-Eye High Genepriest *Supervisor Samuel* (`solar_eye_high_priest`), Alpine Cryo-Geneticist *Geneticist Priya* (`arch_biologist`), Chief Factor & 2 Noble Attaches (`noble`).
  - **Low-Tongue Clerks, Healers & Artisans (`28`):** Reckoning & Toll Clerks (`8`, `trade`), Alpine Healers & Apothecary Assistants (`8`, `trade`/`peasant`), Pack-Lizard Drovers (`4`, `lizard_herd_drover`), Rammed-Mound Masons & Cryo-Handlers (`8`, `rammed_mound_mason`, `peasant`).
  - **Dalab Guards & Covert Operatives (`14`):** `6` `tiwanaku_spear_warden`, `4` `rhomphaia_mound_guard`, `2` `boulder_sling_levy`, and **`2` `skinchanger_sica_agent`** (blending into Caravan Lodge below by day, slipping into `Z7` Watch-Corridor at night!).
  - **Giants (`4` — `mpfb_giant`, `scale: 2.0`, `3.4–4.1 m`, green skin!):** `3` 2-arm Patrol Giants (`patrol`, *Batch Seben-Wan*, *Batch Nain-Fo*, *Batch Tri-Tu*, carrying `msh_dalab_spear` + `dalab_tiwanaku_eye_shield`) + `1` **4-arm Temple Guardian Giant** (`temple`, `mods: ["mod_arms_flesh"]`) guarding the Temple/Vault threshold!
  - **Visiting Fellgang Patients, Travellers & Golden Tears Clerks (`12`):** `6` Fellgang patients & ice-sellers (`fellgangs` `fowler_icecutter`, `blakhed_stairman`), `2` Traveller tinkers (`traveller`), and `4` Golden Tears caravan clerks (`xanadu` `house_golden_tears`) staying in the Caravan Lodge or disputing tariffs in `Z3`.
- **7-Day Embodied Schedule:**
  - **Manḍē (1):** Dawn Solar-Eye liturgy at `Z4` (`07:00`), weekly Stairhead `Blaktol` semaphore tally check (`09:00`), ice-sledge intake & purity assay in `Z8` (`10:00–16:00`).
  - **Tyusḍē (2):** **Open Fellgang Frostbite Clinic (`09:00–15:00`)** in `Z2` — Fowlers and Ice-Cutters queue peacefully for warm poultices and Dalab medical aid.
  - **Vensḍē (3):** Giant Guard inspection & `4.35×` ration feast in `Z5` (`11:00–13:00`); Reckoning Hall grain-to-ice settlement with Market delegates (`14:00–17:00`).
  - **Tarsḍē (4):** **Cold-Chain `Batch #09` Packing Shift (`08:00–15:00`)** — Arch-Biologist oversees glacier-ice biogel hampers hoisted from `Z8` onto striped pack-lizards for the Gorge Stair run to Nulab!
  - **Firaiḍē (5):** **High-Tongue God-Cabinet Consultation (`17:00–19:30`)** in amber-lit `Z4`, while Skinchanger *Sica* agents rotate watch in `Z7` loft (`20:00–23:00`).
  - **Sa'arḍē (6):** Caravan Lodge & Factor's Exchange peak trading day (`10:00–17:00`), Golden Tears tariff parley in `Z3`.
  - **Sanḍē (0):** Quiet Alpine Seed Bank inventory, pack-lizards basking on solar flagstones, single 4-arm Giant vigil before the Solar-Eye steps.

---

## 6. Asset Reuse, Meshy Authorization, Open-World Fit & Verification Gates

- **Reused Canon Assets:** `dalab_god_cabinet_terminal_shrine_rig.glb`, `dalab_hall_of_reformation_vat_couch_rig.glb`, `dalab_span_pillar_signal_watch_rig.glb`, `dalab_ledge_cable_lift_winch_rig.glb`, `godot/data/props/trade/` (`dalab_vat_biogel_carboy_crate`, `cryo_vault_ancient_biogel_crate`, `container_grain_bin`, `copper_ingot_oxhide_stack`), Giant crowd & `4.6 m` arch grammar proven in `godot/thalaba_dalab/`.
- **Meshy Textures & Hero Props (Owner-Authorized):** Ideal Meshy slots: (1) carved **Tiwanaku Solar-Eye Basalt Pylon Reliefs**, (2) frosted **Alpine Seed Bank Brass Cryo-Carousel**, (3) `2.4 m` **Striped Dalab Pack-Lizard Harnessed Sculpt** (basking in `Z1`), and (4) **Giant Basalt Spear-and-Eye-Shield Trophy Stand**. Document exact slots in `README.md` with sculpted procedural/lathed fallbacks.
- **Open-World Integration:** Drops 1:1 into `bm.0` (`156 × 132 m` Ring 2 wedge, `~190 m` ESE of Peace Stone) inside planned Wave `WR-G4` `godot/blakhed.tscn`, linking cleanly to `godot/blakhed_meeting_grounds.tscn` west and `godot/blakhed_golden_tears.tscn` east.
- **Verification Gates (`grand-interiors` Steps 1–12):** `audit_plan.py` (`0` faults incl. Giant `>= 4.6 m` clearance check & green-skin palette check), `blakhed_dalab_plan_test.gd` (`0` faults), `blakhed_dalab_sim_test.gd` (`64/64` MPFB2 outfits/clips incl. 4 Giants, 7.5-day `KMover` `0` catchups, `0` `KMoney` residuals, `KQuestFlags` neg+pos PASS), `blakhed_dalab_walk_test.gd` (100% rooms flooded `-3.6 m` to `+3.8 m`, `leaks=0`, `LookAudit: holes=0, backs=0, insides=0`, 19 gadgets + 3 links PASS), `coplanar.py --min=0.50` (`0` pairs across all 8 zones), 20-shot suite incl. both cuts, and Fresh Blind Critic **`VERDICT: PASS`** (`>= 8.0`, `0` P0s).

---

## 7. Opt-In Role-Flag & Generic-Fallback Dialogue Contract (`core/quest/`)

Per [`spec_core_quest_role_flags.md`](spec_core_quest_role_flags.md), the Blakhed Dalab Mission **defaults to generic stranger mode (`flags = {}`)**; ordinary visitors are warmly welcomed at the Alpine Healers' Hall, Reckoning Exchange, and Caravan Lodge, while the `-3.6 m` Cryo-Vault, God-Cabinet inner liturgy, and Skinchanger fugitive-Giant dossiers require registered opt-in flags in `core/quest/role_flags.json` & `core/quest/roles/blakhed-dalab-mission.json`:

| Role / Event Gate (`core/quest/roles/blakhed-dalab-mission.json`) | Required Opt-In Flag(s) | Conferred By | Role-Gated Dialogue / Activity | Default Generic Fallback (`flags = {}`) |
|---|---|---|---|---|
| `blakhed_dalab.cryo_batch09_audit` | `origin.dalab_citizen` OR `event.thalaba_batch09_seen` OR `event.dalab_toll_charter` | Dalab citizen origin, inspecting Thalaba's `Batch #09` crate, or earning a toll charter | Arch-Biologist admits PC into the `-3.6 m` Cryo-Ice Assay Lab & discusses Nulab/Thalaba biogel stability + runaway Giant raids | Courteous High-Tongue academic greeting at the Healers' Hall; subterranean Cryo-Vault hatch remains sealed |
| `blakhed_dalab.giant_guard_respect` | `origin.dalab_citizen` OR `quest.blakhed_truce_sworn` | Dalab origin or swearing Blakhed Market Peace | Patrol Giant (*Batch Seben-Wan*) drops formal spear posture & speaks candidly about cold rim winters and Stairhead duty | Calm, looming monosyllabic gate instruction to keep clear of the pack-lizards |
| `blakhed_dalab.deviser_tech_wariness` | `event.devisers_proven_ally` | Rare Devisers loyalty in Erewhon | High Genepriest & Skinchanger agent subtly probe PC for Erewhon `hearthseed` / sonic-relic intel while tightening vault guards | Neutral polite explanation of Dalab's public grain-for-ice toll charter |

- **QA & Automated Test Gate:** `blakhed_dalab_sim_test.gd` MUST assert both **negative** (`flags = {}` -> public Healers' Hall & locked Cryo-Vault) and **positive** (`--role-flag=event.thalaba_batch09_seen` -> Cryo-Vault & `Batch #09` cross-site dialogue unlocked!).
