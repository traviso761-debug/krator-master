# House of the Golden Tears / Xanadu Mission at Blakhed — Revamp Plan
### *The Walled Caravan Citadel of Ghol Ṭiyar-āl, Hall of the Decree & West-Rift Cipher Chancellery* (`godot/blakhed_golden_tears.tscn`)

A standalone, walkable Godot 4.7.2 grand fortified enclave, commercial caravanserai, and diplomatic-spiritual home-away-from-home designed to revamp **Blakhed's Golden Tears / Xanadu Mission (`tears.blakhed`)** — the westernmost Xanadui walled precinct on the **`3,653 m`** West Rift rim bench (`1.01 atm`, dry-summer continental `Dsb`, mean `+3 °C`, winter nights `-17 °C`). Standing **`614 m` ESE** of Blakhed's Peace Stone along the `831 km` Caravan Road to Erehwon, this compound houses the **House of the Golden Tears (*Ghol Ṭiyar-āl*)** — Xanadu's militaristic merchant house of armed Rift gold-prospectors and escorts for Dalab's **Annual Great Caravan** (`4%` escort cut, `2%` Blakhed trade cut) — alongside the **Hall of the Decree**, heated **Xanadui Hammam**, and **Samovar Teahouse** that give Xanadui abroad warmth, ritual purity, and silver-backed security at the freezing edge of Fellgang and Dalab territory.

> **Canon Distinction (Verified):** The **Golden Tears** are a **militaristic Xanadui merchant house** (*Ghol Ṭiyar-āl*), NOT a monastic order and entirely distinct from Blakhed's separate **Order of History Monks Chapterhouse (`HM-18`)**. Their Blakhed compound includes a **Hall of the Decree (`xa_temple`)** and a Decree priest specifically to serve as *"a home away from home, such as it is, for Xanadui in the west rift"* (`settlements/blakhed/PLAN.md:52-61`), while its upper chancellery echoes the blind-shuttered dark-slate intelligence aesthetic of Golden Tears HQ inside Gihon's Forbidden City (`godot/gihon_mint/gm_z_rampart_tears_bastion.gd`).
> **Cultural & Material Law:** **Zero English prose in 3D geometry or signage** — strictly Tocharian Xanadui syllabary (`KSign`), solar-teardrop bullion countermarks, red-cord dispatch maps, and numeric balance marks. Because Blakhed's rim winters reach `-17 °C` (unlike tropical Gihon or warm Erehwon), traditional Xanadui plaster, *cholet* bands, turquoise *kashi*, and carved cedar *mashrabiya* are **winterized**: recessed hypocaust flues, double-shuttered cedar louvers, heavy felt-curtained thresholds, and thick rim-slate footings mortared beneath rammed-earth bastions!

---

## 1. Existing Site Fit, Canon Coordinates & Gaps Resolved

### 1.1 Exact Coordinates & Climate (`settlements/blakhed/`, `west_rift_sites.json`, `wr-tune.js`)
- **Scale Model `5.1` (`2.0 km/px`):** Blakhed Town `(441.0, 1400.0)` (`x = -158,000 m, z = -100,000 m` in West Rift Godot 1:1 metric frame, origin px `520, 1450`); **Golden Tears Mission (`tears.blakhed`)** at **`(441.56, 1400.18)`**, local **`W(596, 148)`** (`~614 m` ESE of the Peace Stone `(0, 0)`, yaw `ry = 1.291 rad`), elevation **`+3,653 m`**.
- **Air Pressure & Climate:** **`1.01 atm`** (essentially Earth sea-level air); Köppen **`Dsb`** (`+3 °C` mean, `+16 °C` summer / `+23 °C` afternoon, `-10 °C` winter / `-17 °C` night; `894 mm/yr` winter snow / dry summer; sheltered wind `6.8 m/s`). Surrounding `biomes/riftrim` Veiled Rim flora (`bellfir`, `lobelarch`, `lanternlobelia`, `moorsponge` peat, plus Dalab-introduced `tiercedar` and `stonepine`).
- **Existing Compound Footprint (`69bn-bk-town.js:109-110, 290-311`; `90s-bk-world.js:663-679`):** **`236 m × 196 m`** walled rectangle enclosed by a **`3.6 m` high × `0.7 m` thick** fortified earth-and-slate curtain wall with a **single east-facing gate** facing the Erehwon Caravan Road (`831 km`, 52 days over northern Rift benches through `The Marches` / `West Watch Fort`). Outside Blakhed's Market Truce perimeter, so Tears escorts carry live muskets, kettle helms, and brigandine inside their own walls.
- **Population Scale Reconciliation:** `settlements/blakhed/PLAN.md` lists `150` at the 5k town scale and `280` in the `WR_TUNE` `8,500`-core rebuild (`19` buildings in `69bn-bk-town.js`: `xa_serai`, `xa_barracks`, `xa_rich_c`, `xa_temple`, `xa_teahouse`, `xa_warehouse`, `xa_bath`, `xa_watch`, `xa_pens`, plus factor/clerk/drover houses). This standalone Godot landmark embodies **62 named, scheduled MPFB2 NPCs** (the full resident leadership, Decree clergy, escort garrison, cipher clerks, bath/tea staff, and visiting caravan/Fellgang brokers) inside a tightened **`148 m E–W × 126 m N–S`** hero citadel footprint that fits comfortably inside the `236 × 196 m` outer caravan corral wall!

### 1.2 Gaps in Existing `settlements/blakhed/` Build Resolved by This Revamp
1. **Generic Stock Xanadu Kit Massing:** Replaces 19 unlinked stock `kits/xanadu` boxes (missing winterization and blind-shuttered Tears intelligence identity) with a single coherent, fully traversable 8-zone walled citadel linked by heated covered arcades, rooftop watchwalks, and a subterranean bullion/hypocaust undercroft.
2. **Flat Two-Role Sim (`tears-factor` & `tears-guard` only):** Expands the 2 generic JS jobs into a rich 7-day embodied cast: **Chief Factor**, **Decree Priest**, **Caravan Master**, **Escort Captain**, **Bullion Assayer**, **Cipher Clerk**, **Dragoman Translator**, **Hammam Stoker**, **Samovar Host**, **Dovecote Keeper**, **Askari & Musketeer Escorts**, **Pack-Grooms**, plus visiting **Dalab toll clerks**, **Two Horns brokers**, and **disarmed Fellgang guides**!
3. **Zero Mechanical Link to Gihon HQ & Dalab Cold-Chain:** Physically connects Blakhed's mission to `godot/gihon_forbidden_mint.tscn` (shared dark-slate mashrabiya cipher wheel, `qud` bullion weighing, courier dovecote tallies) and `godot/blakhed_dalab_mission.tscn` (caravan escrow books & `2%` cut disputes).

---

## 2. The Grand-Interiors Brief (10-Point Architectural Worksheet)

1. **One-Sentence Thesis:**
   > *The Golden Tears Mission at Blakhed is a winter-hardened slice of the Xanadu Sultanate grafted onto the freezing West Rift rim — a fortified caravanserai where armed gold-prospectors weigh 4-gram quds beneath turquoise tiles, Decree prayers warm homesick caravaners in a heated hypocaust sanctuary, and blind-shuttered dark-slate cipher chambers quietly map Wildcat raids, Dalab tolls, and distant Erehwon dispatches.*

2. **Idea of Movement (One Line a Child Could Draw):**
   > **Pass the fortified East Caravan Gate under musket embrasures, step out of the freezing rim wind into the roaring 2-tier *Riwaq* Caravanserai, warm your hands in the Samovar Teahouse and glowing Turquoise Hall of the Decree, climb the Chief Factor's stair into the blind-shuttered Dark-Slate Cipher Chancellery and wind-swept Courier Dovecote, and descend beneath the Bullion Assay House into the vaulted hypocaust strongroom.** Enter through the **East Barbican Gate (`0.0 m`)** past the iron wagon-gauge and escort watchhouse into the sunlit cobbled **Caravanserai Courtyard** (ringed by pack-animal stables, cargo warehouses, and upper lodgings), turn north into the **Winter-Warm Hearth Wing** (felt-curtained **Samovar Teahouse**, vaulted **Hall of the Decree** lit by saffron clerestories, and steam-hazed **Xanadui Hammam** fed by peat boilers), climb east to the **Escort Garrison Barracks & Curtain-Wall Firing Walk (`+4.2 m`)**, cross the locked cedar lattice into the **Chief Factor's Manor & Blind-Shuttered Dark-Slate Cipher Chancellery (`+4.2 m` -> `+9.8 m` Courier Dovecote & Heliograph Belvedere)**, and drop down the triple-bolted stair (`-3.8 m`) into the **Subterranean Bullion & Skypoppy-Escrow Vault + Hypocaust Flue Tunnel**!

3. **Served & Serving Networks:**
   - **Served (Hospitality, Ritual & Command):** East Caravan Barbican, Two-Tier *Riwaq* Caravanserai Yard & Guest Galleries, Samovar Teahouse, Hall of the Decree (`xa_temple`), Heated Xanadui Hammam, Chief Factor's Audience Diwan, and Dragoman Negotiation Parlor.
   - **Serving (Defense, Heating & Intelligence):** Subterranean **Moorsponge-Peat Hypocaust Furnace & Ceramic Heat-Flue Ducts** warming the Hammam, Decree Hall floor, and Factor's Diwan simultaneously (visibly exhaling steam plumes from roof cowls into the `+3 °C` highland air!); **Armored Bullion Weigh-House & Subterranean Escrow Strongroom (`-3.8 m`)**; **Escort Armoury & Musket-Powder Magazine**; **Blind-Shuttered Dark-Slate Cipher Gallery** with concealed wall listening-tube down to the Dragoman Parlor; and the **`+9.8 m` Courier Dovecote & Flashing-Eye Heliograph Deck** signaling caravan wagons cresting the eastern bench!

4. **Three Layers of Time:**
   - **Rim-Slate Footings & Caravan Cistern:** Battered local Fellgang dark rim-slate plinths (`1.4 m` thick) laid down when the first Great Caravan wintered on the bench, holding frost-proof water cisterns and subterranean masonry vaults.
   - **Chartered Xanadui Caravanserai & Hall of the Decree:** Warm ochre-and-cream plaster *iwans*, turquoise *kashi* mosaic arch spandrels, cedar-beam *riwaq* colonnades, saffron-lit Decree prayer niches, and marble hammam plunge basins — deliberately importing Erehwon/Gihon elegance to steady homesick merchants.
   - **Militarized Tears Present (Wildcat Tension & Dalab Friction):** Newly bolted **Gihon-style dark-slate blind shutters & carved cedar *mashrabiya*** over the upper Chancellery, reinforced East Gate iron-strapped wagon portcullis, fresh musket loopholes along the parapet, `2%` cut brass tally slates, and red-cord raid markers pinned across the Cat's Bowl & Ice Road relief board!

5. **Visual & Cultural Laws:**
   - **Material & Colour Law:** Cold blue-grey rim slate & wind-scoured ochre mudbrick (`#b8a27e`) outside; stepping inside the felt-curtained portals transforms the palette into **warm saffron plaster, gleaming turquoise *kashi* tilework, oiled Himalayan cedar, hammered brass samovars, crimson felt carpets, and—inside the Chancellery—stark Gihon dark slate (`#2e333d`) inlaid with bullion gold (`#d6a83d`) and black obsidian**.
   - **Strict 3-Tier Lighting Law:**
     1. **Crisp High-Altitude `Dsb` Morning Daylight (`09:36`, day `262`)** raking across the snow-dusted roof parapets, caravan yard, and courier dovecote.
     2. **Warm Amber Samovar, Saffron Clerestory & Hypocaust Hearth Glow** inside the Teahouse, Hall of the Decree, and steamy Hammam (`<= 26/32` active shadow/omni budget).
     3. **Controlled Slit-Light & Focused Oil-Lamp Pools** inside the Blind-Shuttered Cipher Chancellery and `-3.8 m` Bullion Strongroom, illuminating gleaming gold `qud` coffers and red-cord caravan maps!

6. **One Object Met Three Times (plus Silent Storytelling Devices):**
   - **The Wax-Sealed Teardrop Bullion Tally (`2%` Great Caravan Escrow Seal):**
     1. Hung freshly stamped on a **brass clip beside the East Gate Weigh-Beam**, where caravan ox-wagons declare cacao, silk, saffron, and sulfur loads.
     2. Resting **cracked in half** atop a contested **Dalab red-and-turquoise toll receipt (`10%`)** in the Dragoman Negotiation Parlor — silent proof of the ongoing tax tug-of-war between Golden Tears (`2%`) and Dalab (`10%` at `Blaktol`).
     3. Locked inside the **Blind-Shuttered Cipher Desk's false drawer** beside an **un-stamped counterfeit Dalab toll wafer** and a map pin on **Cat's Bowl (`456,1431`)** — revealing the Chief Factor has been quietly buying intelligence from disarmed Wildcat scouts to predict Dalab caravan seizures!
   - **Silent Storytelling Devices:**
     - **Cold-Weather Winterization:** Thick crimson wool door-curtains weighted with bronze tears at every interior doorway, frost-rimmed window mullions, and steaming roof flue-caps contrasting with dry Erehwon-style turquoise arches.
     - **Decree Altar Beside Arms Rack:** Just outside the Hall of the Decree's ablution basin stands a cedar rack holding kettle sun-helms and matchlocks — reminding visitors that Golden Tears pray as devout Xanadui, yet never set their weapons far out of reach.

7. **Human Scale & Ergonomic Clearances:** Doors `>= 1.6 m × 2.5 m` (wagon gate `4.8 m × 4.6 m`), main *riwaq* arcades `3.2 m` clear width, stairs `rise <= 0.20 m / tread >= 0.30 m`, zero columns or tea-low-tables within `1.2 m` of any doorway.

8. **Acoustics, Smell & Tactile Atmosphere:** Wind whistling across the `+9.8 m` dovecote parapet and east battlements; muted hoof-clatter and mule-bells in the *riwaq* yard; simmering cardamom tea and crackling peat smoke in the teahouse; gentle echo of Decree chanting and prayer wheels in the saffron sanctuary; muffled clink of brass scales and `4 g` gold `quds` in the Assay House.

9. **Hero Orthographic Section Cuts (Planned for Shots 19–20):**
   - **Shot 19 (E–W Longitudinal Cut):** Slices cleanly from the **East Barbican Gate (`0.0 m`) -> 2-Tier *Riwaq* Caravanserai Yard -> Bullion Assay House & `-3.8 m` Vaulted Strongroom below -> Blind-Shuttered Cipher Chancellery (`+4.2 m`) -> `+9.8 m` Courier Dovecote**!
   - **Shot 20 (N–S Cross Cut):** Slices from the **Steam-Hazed Hammam & Subterranean Peat Hypocaust (`-3.4 m`) -> Saffron-Lit Hall of the Decree -> Samovar Teahouse -> Escort Barracks & Rampart Firing Walk**!

10. **Strict Canon & Safety Laws:** Zero English in 3D; zero code identifiers in `[Alt]`/`[E]` UI prompts; zero coplanar pairs (`coplanar.py --min=0.50` = `0`); never conflate Golden Tears with `HM-18` History Monks; never invent a permanent name for the unnamed Fellgang rim herd beast (refer to "cobs, mules, pack-lizards, and rim herds").

---

## 3. Master 8-Zone Spatial Plan & Step 1 Arithmetic Gates

| Zone # | Zone ID & Name | Local Footprint (`x, z` m) | Floor Elev (`y` m) | Ceiling / Height | Key Rooms (32 total) | Signature Lighting Law |
|---|---|---|---|---|---|---|
| **Z1** | `gt_barbican` — East Caravan Gate & Watch-House | `x ∈ [+36, +74], z ∈ [-24, +24]` | `0.0` / `+4.2` | `4.6 m` gate / `8.5 m` watch | Wagon Gauge Arch, Gatehouse Guardroom, Tax Tally Booth, Rampart Firing Walk | Crisp morning daylight + gate peat braziers |
| **Z2** | `gt_serai` — Two-Tier *Riwaq* Caravanserai & Stables | `x ∈ [-26, +36], z ∈ [-28, +28]` | `0.0` / `+4.2` | Open court / `3.8 m` galleries | Flagged Caravan Yard, Pack-Beast Stables & Tack Room, Goods Warehouse (cacao/silk/saffron/opium/sulfur), Upper Merchants' Lodgings (6 cells) | Sunlit court + warm gallery oil sconces |
| **Z3** | `gt_decree` — Hall of the Decree & Cloister | `x ∈ [-54, -18], z ∈ [+14, +54]` | `+0.6` | `9.2 m` vaulted dome | Weapons-Drop Vestibule, Ablution Court, Main Decree Prayer Hall (`theodiga_great_prayer_wheel`), Decree Priest's Study | High saffron clerestory shafts + warm gold sanctuary lamps |
| **Z4** | `gt_hearth` — Samovar Teahouse & Xanadui Hammam | `x ∈ [-18, +32], z ∈ [+28, +62]` | `0.0` / `-3.4` | `4.2 m` / `6.4 m` hammam dome | Felt-Curtained Samovar Teahouse, Dragoman Negotiation Parlor, Cold Disrobing Room, Warm & Hot Hammam Plunge Halls, Subterranean Peat Hypocaust Boiler (`-3.4 m`) | Amber samovar glow + turquoise dome star-oculi + furnace ember underglow |
| **Z5** | `gt_barracks` — Escort Barracks & Armoury | `x ∈ [-24, +36], z ∈ [-62, -28]` | `0.0` / `+4.2` | `3.8 m` / `4.0 m` | Musketeer & Askari Bunk Hall, Kettle-Helm & Brigandine Armoury, Dry Powder Magazine, Escort Captain's Tactical Room | Functional amber wall lanterns + narrow slit daylight |
| **Z6** | `gt_assay` — Bullion Weigh-House & Escrow Counting Hall | `x ∈ [-64, -26], z ∈ [-26, +14]` | `0.0` | `5.2 m` vaulted | Fifth/Two-Percent Assay Balance Hall (`gihon_fifth_bullion_scale`), Trade-Goods Escrow Counter, Caravan Master's Manifest Desk | Focused brass task lamps over green baize & gleaming gold scales |
| **Z7** | `gt_chancellery` — Chief Factor's Manor, Cipher Hall & Dovecote | `x ∈ [-64, -26], z ∈ [-54, -18]` | `+4.2` / `+9.8` | `4.2 m` / `4.4 m` loft | Chief Factor's Winter Diwan, Blind-Shuttered Dark-Slate Cipher Chancellery, Evidence Desk & Red-Cord Rim Map, `+9.8 m` Courier Dovecote & Flashing-Eye Heliograph Belvedere | Gihon dark-slate slit-light + gold desk lamps + wind-bright sky belvedere |
| **Z8** | `gt_vault` — Subterranean Bullion Strongroom & Flue Tunnel | `x ∈ [-62, -16], z ∈ [-24, +34]` | `-3.8` | `3.2 m` barrel vault | Triple-Bolted Iron Stair Landing, Bullion & `qud` Coffer Vault, Skypoppy & Saffron Bonded Cage, Hypocaust Inspection Gallery (links to Z4 boiler!) | Cool slate shadow + narrow guarded amber lantern pools |

### Step 1 Arithmetic Gates (`audit_plan.py`)
- Outer walls fit strictly inside `236 × 196 m` `TEARS` footprint (`148 × 126 m` inner citadel + outer approach aprons).
- Zero overlap between Z8 vault (`y = -3.8.. -0.6 m`) and Z4 hypocaust (`y = -3.4.. -0.4 m`); clean `1.0 m` structural masonry cover beneath Z2/Z6 courtyard slabs (`y = 0.0 m`).
- Active real-time light budget `<= 26 / 32` across all 8 zones; `coplanar.py --min=0.50` = **0 pairs**.

---

## 4. Interactive Gameplay: 19 Physical-Verb Gadgets & 3 Cross-Zone Links

All interactables follow standard `[E]` Interact / `[Alt]` Diegetic Highlight / `[Ctrl]` Inspect / `[I]` `KInventory` + `KMoney` contracts (zero code identifiers in UI prompts!):

### 19 Physical-Verb Gadgets
1. **East Gate Wagon Portcullis Winch** (`Z1`) — crank iron chain winch to raise/lower the caravan inspection bar & log incoming wagons.
2. **Gatehouse Wax-Seal Teardrop Stamp** (`Z1`) — press a warm wax `2%` escrow seal onto a sample bale tag (collectible receipt item).
3. **Caravanserai Well Capstan & Copper Bucket** (`Z2`) — draw heated cistern water for steaming pack-mules in the `+3 °C` yard.
4. **Cacao, Saffron & Silk Sample Chest** (`Z2`) — unlatch caravan trade coffer (`KInventory` trade samples & current Blakhed/Erehwon price spread).
5. **Decree Weapons-Drop Rack** (`Z3`) — politely stow or inspect kettle helms and matchlocks before crossing into the sacred hall.
6. **Great Xanadui Prayer Wheel (`theodiga_great_prayer_wheel`)** (`Z3`) — spin heavy gilt brass prayer drum; triggers soft resonant chime & calm Decree blessing buff.
7. **Saffron Incense Censer & Butter-Lamp Tray** (`Z3`) — light a beeswax taper at the Decree altar.
8. **Brass Samovar Tap & Cardamom Tea Tray** (`Z4`) — pour hot spiced Xanadui tea (`KInventory` consumable, warmth buff against rim chill).
9. **Dragoman's Bilingual Ledger & Contested Dalab Receipt** (`Z4`) — inspect the cracked `2%` teardrop seal atop the `10%` `Blaktol` toll tally.
10. **Hammam Marble Plunge Sluice Valve** (`Z4`) — open steam-heated cistern valve into the turquoise plunge basin (triggers billowing steam burst).
11. **Moorsponge-Peat Hypocaust Furnace Damper** (`Z4` `-3.4 m`) — stoke peat bricks and toggle flue baffles (**Cross-Zone Link #1**).
12. **Escort Armoury Kettle-Helm & Matchlock Rack** (`Z5`) — inspect Golden Tears coin-scale brigandine, prospector pickaxes, and powder horns.
13. **Escort Captain's Tactical Rim Sand-Table** (`Z5`) — examine Wildcat raid vectors along Cat's Bowl & Ice Road (`456,1431`).
14. **Fifth/Two-Percent Bullion Balance (`gihon_fifth_bullion_scale`)** (`Z6`) — weigh a `4.00 g` gold `qud` bar against brass standard weights; tests purity without mercury.
15. **Caravan Escrow Strongbox & `KMoney` Exchange Desk** (`Z6`) — trade caravan wares, bullion pouches, saffron caskets, and winter supplies via live `KMoney`.
16. **Blind-Shuttered Dark-Slate Mashrabiya Crank** (`Z7`) — angle cedar louver slats to shift sunlight shafts across the Cipher Hall (**Cross-Zone Link #2**).
17. **Obsidian Cipher Wheel & False-Drawer Counterfeit Wafer** (`Z7`) — rotate concentric Gihon-style brass cipher rings and inspect the secret Wildcat intelligence wafer.
18. **Dovecote Carrier-Pigeon Coop & Flashing-Eye Heliograph (`flashing_eye_heliograph`)** (`Z7` `+9.8 m`) — flash a sun-mirror signal toward the eastern Erehwon road or inspect sealed Gihon message tubes (**Cross-Zone Link #3**).
19. **Subterranean Strongroom Triple-Bolt Wheel & Bonded Skypoppy Cage** (`Z8` `-3.8 m`) — turn heavy brass tumbler wheel (gated when un-authorized) to inspect vaulted bullion coffers and bonded caravan luxury chests.

### 3 Cross-Zone Mechanical Links
1. **Hypocaust Damper (`Z4` `-3.4 m`) -> Hammam Steam + Decree Floor Warmth + Roof Flue Plumes (`Z3` / `Z4` / `Z7`):** Opening the subterranean peat damper physically boosts boiler glow, increases Hammam steam density, warms the Decree Hall and Factor's Diwan floor grilles, and raises visible chimney steam plumes above the exterior skyline.
2. **Listening-Tube Baffle (`Z7` Cipher Hall) <-> Dragoman Negotiation Parlor (`Z4`):** Sliding open the brass flue-grill in the dark-slate Cipher Gallery lets an authorized player eavesdrop on live Dalab/Fellgang tariff haggling taking place in the Dragoman Parlor directly below!
3. **Heliograph Signal Mirror (`Z7` `+9.8 m`) <-> East Gate Watch-Bell (`Z1` `+4.2 m`):** Flashing the "Caravan Sighted" heliograph sequence triggers the East Gate sentry to ring the bronze approach bell and open the wagon-inspection portcullis!

---

## 5. Real Character Models (`KratorSimCrowd` MPFB2), `KMover` & 7-Day Schedule

- **Population:** **62 embodied, named MPFB2 NPCs** using `KratorSimCrowd` (`godot_native_peoples.json` verified 1K PBR tiers + sculpted `gt_folk.gd` cloud-VM fallback where `godot/data/characters/pieces/` is absent) and **`KMover`/`KTownWalk` at `KGamePace` (`0` catchups over 7.5-day sim)**:
  - **Golden Tears Leadership & Specialists (`16`):** Chief Factor (`house_golden_tears` + dark-slate/gold Gihon cloak), Bullion Assayer (`mint_assessor`), Caravan Master (`magnate`), Cipher Clerks (`3`, dark-slate hooded robes), Dragoman Translators (`2`), Escort Captain (`pc_samyu_golden_tears` / `house_golden_tears`), Dovecote Signalman (`2`), Warehouse Stewards (`3`), Stoker & Hammam Attendants (`2`).
  - **Decree Clergy & Hospitality (`6`):** Decree Priest (`priest` with `xan_hand_mani_wheel`), 2 Acolytes, Samovar Host & 2 Kitchen Hands (`town`/`guild`).
  - **Armed Escort Garrison (`22`):** `12` `askari` & `10` `hired_musketeer` escorts rotating gate watch, rampart firing-walk patrols, bullion vault guard, and weapons drill.
  - **Caravan Hands & Visiting Brokers (`18`):** `8` Xanadui drovers/grooms/clerks (`xanadu` `town`/`craft_smith`), `4` visiting **Dalab toll/assay clerks** (`dalabites` `trade` — **canonical green skin `#9cae78..#4c6436`**!), `2` visiting **Two Horns** logistics factors (`house_two_horns`), and `4` disarmed **Fellgang guides & Travellers** (`fellgangs` `blakhed_stairman`, `traveller`, `drover_slate`) conducting trade in the outer Caravanserai & Dragoman Parlor.
- **Naming (`KSimNames`):** Xanadui Tibetan-style names + house suffix *Ghol Ṭiyar-āl* (`Sar-` honorifics); Decree priest via `orders`; visiting Dalab Low-Tongue clerks (`Teben Datrada`); Fellgang patronymics (`Nell o' Peer's`).
- **7-Day Embodied Schedule (Krator 7-Day Cycle):**
  - **Manḍē (1):** Dawn Decree prayers (`07:00`), weekly caravan-road weather heliograph check (`09:00`), musketeer inspection drill in courtyard (`14:00`).
  - **Tyusḍē (2):** Dalab Toll-Adjustment Parley in Dragoman Parlor (`10:00–13:00`, green-skinned Dalab clerks haggling over `10%` vs `2%` cuts while Cipher Clerk listens upstairs).
  - **Vensḍē (3):** Hammam & Hypocaust Descaling (`08:00`), mid-week assay reconciliation on `gihon_fifth_bullion_scale` (`13:00–17:00`), evening cardamom tea storytelling in `Z4`.
  - **Tarsḍē (4):** **Gihon & Strongwall Dispatch Day** — carrier-pigeon releases from `+9.8 m` Dovecote (`08:30`) and blind-shuttered **Cipher Council (`18:00–20:30`)** cross-referencing Cat's Bowl raid sightings.
  - **Firaiḍē (5):** **Caravan Escort Muster & Wagon Load Test (`09:00–15:00`)** — ox-wagons weighed at East Gate, bullion coffers transferred under musket guard between `Z6` and `Z8`.
  - **Sa'arḍē (6):** **Fellgang & Traveller Border Market Day (`10:00–16:00`)** — outer caravanserai bustles with rim wool, cheese, rope, and cob trades; evening warmth & music boxes in the Samovar Teahouse.
  - **Sanḍē (0):** High Decree Liturgy in saffron-lit `Z3` (`08:00–11:00`), quiet afternoon bathhouse soak, double-watch night lantern shift on the ramparts.

---

## 6. Asset Reuse, Meshy Authorization, Open-World Fit & Verification Gates

- **Reused Canon Assets:** `gihon_fifth_bullion_scale.glb`, `flashing_eye_heliograph.glb`, `theodiga_great_prayer_wheel.glb`, `xanadu_oidong_trailside_kit.glb`, `godot/data/props/trade/` (`cacao_cake_stack`, `brocade_bolt_stack`, `silk_bolt_stack`, `saffron_thread_casket`, `tea_chest`, `xanadu_skypoppy_opium_chest`, `sulfur_block_stack`, `beeswax_cake_stack`, `gold_ore_sack`, `placer_gold_pouch`, `xanadu_goldwork_prayer_chest`, `coin_bag_strongchest`), dark-slate mashrabiya & obsidian cipher grammar from `godot/gihon_mint/gm_z_rampart_tears_bastion.gd`.
- **Meshy Textures & Hero Props (Owner-Authorized):** Where `MESHY_API_KEY` is configured, ideal high-detail Meshy slots are (1) the gilded brass **Teardrop Caravan Gate Crest**, (2) the carved **Obsidian & Brass Concentric Cipher Wheel**, (3) the hammered copper **Highland Samovar & Tea Service**, and (4) winterized **Turquoise *Kashi* Relief Spandrels**. In offline/cloud-VM builds, craft sculpted procedural/lathed geometry + Krator PBR textures and document these exact slots in `README.md`.
- **Open-World Integration:** Drops cleanly into planned Wave `WR-G4` `godot/blakhed.tscn` at `tears.blakhed` (`W(596, 148)`, `ry = 1.291 rad`, inside the `236 × 196 m` outer corral bounds) without intersecting the Caravan Road or Blakhed's Truce Sanctuary.
- **Verification Gates (`grand-interiors` Steps 1–12):** `audit_plan.py` (`0` faults), `blakhed_tears_plan_test.gd` (`0` faults), `blakhed_tears_sim_test.gd` (`62/62` MPFB2 outfits/clips, 7.5-day `KMover` `0` catchups, `0` `KMoney` residuals, `KQuestFlags` neg+pos+forbids PASS), `blakhed_tears_walk_test.gd` (100% rooms flooded `-3.8 m` to `+9.8 m`, `leaks=0`, `LookAudit: holes=0, backs=0, insides=0`, 19 gadgets + 3 links PASS), `coplanar.py --min=0.50` (`0` pairs across all 8 zones), 20-shot suite incl. both orthographic cuts, and Fresh Blind Critic **`VERDICT: PASS`** (`>= 8.0`, `0` P0s).

---

## 7. Opt-In Role-Flag & Generic-Fallback Dialogue Contract (`core/quest/`)

Per [`spec_core_quest_role_flags.md`](spec_core_quest_role_flags.md), the Blakhed Golden Tears Mission **defaults to generic stranger mode (`flags = {}`)**; ordinary travelers receive courteous caravanserai hospitality, public tea, Decree courtyard access, and standard currency exchange, while cipher intelligence, private escrow vaults, and Gihon HQ dispatches require registered opt-in flags in `core/quest/role_flags.json` & `core/quest/roles/blakhed-golden-tears.json` evaluated via `KQuestFlags`:

| Role / Event Gate (`core/quest/roles/blakhed-golden-tears.json`) | Required Opt-In Flag(s) | Forbids | Conferred By | Role-Gated Dialogue / Activity | Default Generic Fallback (`flags = {}`) |
|---|---|---|---|---|---|
| `blakhed_tears.cipher_chancellery_access` | `standing.golden_tears_factor` OR `quest.gihon_mint_auditor` OR `event.gihon_mint_seal_verified` | `event.gihon_mint_fugitive` | Golden Tears standing or Gihon Mint auditor/seal credentials | Chief Factor opens blind-shuttered Cipher Hall, red-cord Cat's Bowl map & listening-tube briefing | Polite caravanserai welcome; upper dark-slate lattice remains bolted to outsiders |
| `blakhed_tears.noble_decree_hospitality` | `origin.xanadu_noble` OR `quest.gihon_heir_summons` OR `event.orchard_laureate` | `event.gihon_mint_fugitive` | Xanadui noble origin, Heir's summons, or Orchard laureate | Private Factor's Diwan tea, complimentary Hammam soak, and Decree priest's travel blessing | Standard paid teahouse & public caravanserai bunk rates for ordinary travelers |
| `blakhed_tears.caravan_dispatch_exchange` | `quest.strongbow_messenger` OR `quest.two_horns_factor` OR `event.two_horns_vouched` | — | Strongbow dispatch or Two Horns logistics voucher | Caravan Master & Escort Captain trade road-condition tallies, heliograph codes & `2%` freight rebate | Generic gatehouse warning about cold nights and Wildcat raids on the Ice Road |
| `blakhed_tears.deviser_rivalry_tension` | `event.devisers_proven_ally` | — | Rare Devisers loyalty in Erewhon | Assayer & Chief Factor make pointed, guarded remarks about Rare Devisers sniffing after `hearthseed` and Ancient scrap | Neutral merchant small talk about saffron, cacao, and road tolls |

- **QA & Automated Test Gate:** `blakhed_tears_sim_test.gd` MUST assert **negative** (`flags = {}` -> generic traveler hospitality & Cipher Hall locked), **positive** (`--role-flag=quest.gihon_mint_auditor` -> Cipher Hall unlocked), and **forbids** (`--role-flag=quest.gihon_mint_auditor,event.gihon_mint_fugitive` -> Cipher Hall stays barred and escort guards turn watchful!).
