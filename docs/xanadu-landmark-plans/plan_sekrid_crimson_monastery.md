# Sekrid Crimson Monastery & Victory Shrine — Architectural & Interactive Master Plan
**"The Priory of the Unclosing Eye" (*Dayr-e Chashm-e Sekriḍ*, `godot/sekrid_crimson_monastery.tscn`)**

> **Quality Bar:** Fulcrum Sanctum / Black Monastery AAA benchmark (`grand-interiors` Steps 1–12: plan-as-data `0` faults, `WalkAudit` 100% rooms & `leaks=0`, `LookAudit: holes=0, backs=0, insides=0`, `coplanar.py --min=0.50` = `0`, 3-tier lighting contrast, 19 interactive physical-verb gadgets + 3 cross-zone linkages, real MakeHuman MPFB2 `KratorSimCrowd` + `KMover` 7-day simulation, and Fresh Blind Critic PASS `>= 8.0` on all axes with `0` P0 blockers).

---

## 1. Canon Grounding, Site Reconciliation & Historical Lore

- **Canon Site Reconciliation (Zero Collision with Volcano Head House!):**
  - The **Order of the Flashing Eye** (Qiblai's **Crimson Order**, `QSPOKE[0]`, `monk_crimson`) already has its built & mounted volcano head house (`sflasheye01`, `50` lots, `flashing_eye-laid.json` on the east caldera lip above Lake Erehwon).
  - Canonically, **Sekriḍ** (`ll.sekrid`, "Sacred", pop `800`, north shore of **Lower Lake Qiblai**) is **"the Red Monastery's / Flashing Eye's shrine village"** (`LORE.md:634`; `settlements/kirstabal/PLAN.md:24,127,236`), and **`settlements/xanadu/BUILD-OUT.md:200,243` explicitly notes that Sekriḍ currently has only a generic `xa_temple` placeholder and still OWES Qiblai's Crimson Order dress (`qb_monastery`, `QSPOKE[0]`)!**
  - Placing **Sekrid Crimson Monastery** right at **Sekriḍ (`ll.sekrid`)** fulfills `BUILD-OUT.md:200,243` directly, crowns the north shore of Lower Lake Qiblai where Great Cataract pilgrims pass (`kirstabal/PLAN.md:127`), and leaves `sflasheye01` intact as its visual heliograph partner across the Scarp!
- **Exact Open-World Coordinates:**
  - **Scale model `5.1` px:** `[986.0, 1588.0]` · **`1:1` sphere `(x, z)`:** `[52000.0, 96000.0]`
  - **Built Lower-Lake Village Frame (`godot/data/lower-lake-survey/lower-villages-laid.json`, key `"sekrid"`):**
    - **`origin_sphere` (`1:20` drawn):** **`[-221320.0, -57080.0]`** · **`datum_m`:** **`-780.48 m`** (Lower Lake Qiblai waterline)
    - **`rot_rad`:** **`2.5525 rad`** (`146.25°`), `centre = [0, 75]`, gentle `4.0 m` shore apron at the mouth of **`Sekriḍ Ḍrāi`** ("Sacred Wadi", `r585`, `7.3 m³/s`, drawn `xd.river.11`), `25 km` north of hub **Kirstabal** (`sl758m2396`, call 1 on `round.lower-north`), and `20 km` NW of the Great Cataract of `Keb Riwā` (`r107`, `780 m³/s`, plunging `1,080 m` down the Strongbow Scarp!). Replaces & elevates the existing `xa_temple` (`0, 108`, `34×32 m`) + `xa_wayside_shrine` (`-48, 42`) axis into a monumental `94 × 98 m` walled hilltop-apron monastic compound (`X in [-47, +47]`, `Z in [58, 156]`).
- **Climate, Air Pressure & Why the Battle Happened Here:**
  - **Climate:** **`Af` tropical rainforest** (`tm = 31.0 °C`, `tc = 25.0 °C`, `tw = 38.0 °C`, rain `894 mm/yr`, `gihon_basin` / `gihon_monsoon`).
  - **Air Pressure:** **`1.764 atm`** at drawn `-780.48 m` (**`1.968 atm`** at `1:1` scale-model `-1,655.6 m`!) — dense, hot, near-abyssal air! Canonically, **Lizardmen cannot live above `+200 m`** (`05-LIZARDMEN-RAIDS.md:20`, `LORE.md:673`) because thin cold mountain air saps them — which is **precisely why** during the **Great Lizardman Invasion (~800 years ago)**, the Rift army surged up into the dense, hot Lower Lake Qiblai basin and reached the mouth of `Sekriḍ Ḍrāi` before being shattered on this very headland!
  - **Canon Timeline Alignment *(explicit lore note for owner sign-off)*:** Sits cleanly in the open `~800 BP` historical slot (`~200 yr` after the Cataclysm & Tunnel Wars, `~400 yr` before Sultan Rishtowar VII's ill-fated Rift expedition, `~600 yr` before the Reconquest), honoring both the **Rare Devisers' acoustic weapons** (referenced in user prompt #1 as helping defeat the Great Invasion of 800 years ago!) and the **Order of the Flashing Eye's unarmed vigil** — explaining why *Sekriḍ* ("Sacred") and *Sekriḍ Ḍrāi* bear that name and were deeded to the Crimson Order in perpetuity!
- **STRICT CANON RULES (Zero Contravening Lore!):**
  1. **Crimson Monks Bear ZERO Weapons (`LORE.md:629`):** Clergy are forbidden war-making; the Flashing Eye are **scouts, watchers, cartographers, and heliographers** (*"the Eye that does not close"*). They guard the **Victory Reliquary & Fallen-Name Wall**, NOT an armory! Any weapons displayed in the **Trophy Gallery** are strictly **captured 800-year-old Lizardman Shang-bronze relics** & a single **decommissioned Rare Deviser brass acoustic horn**, encased behind solemn iron-and-glass reliquary grilles!
  2. **Lizardman Material Law (100% Authentic Trophies!):** Captured Lizardman war-spoils use **ZERO iron/steel, ZERO woven cloth, ZERO banners or war-drums** — ONLY cast **Shang-style bronze halberds/axes/ritual vessels, carved basalt & dark green nephrite-stone blades, bone/carapace pauldrons, black & oxblood lacquer shields, and squared 75°/105° *leiwen* spiral reliefs**!
  3. **The Open Kora:** Unlike other Decree orders who walk the *kora* with eyes lowered, the Flashing Eye walks the **Open Kora with eyes wide open**, scanning the horizon and Rift rim!

---

## 2. Ten-Point `grand-interiors` Architectural Worksheet

1. **Tectonic Law:** **Qiblai Crimson Order Dress (`QSPOKE[0]`) adapted to Tropical `Af` Monsoon Heat!** Lower plinths and fortifications are whitewashed battered masonry & oxblood plinth bands (`#5a1c1c`) with deep cooling rain-verandas; towering upper monastic wings rise in blazing **Crimson stucco (`#a8302a`)**, saffron carved stringcourses, teal tiled friezes stamped with **red solar roundels**, sweeping upturned red-tiled eaves casting deep `2.4 m` monsoon shade, passive **`badgir` wind-catcher shafts**, and a **single gilded crown (`gilt` roof-crest)** strictly crowning the **Victory Shrine & Assembly Hall (*Dukhang*)** (`flashing-eye/PLAN.md:278`)!
2. **Scale & Processional Order:**
   - **Outer Pilgrims' Causeway & Wadi Gate (`y = 0.0 m`):** Monumental crimson-and-white *pishtaq* flanking the mouth of `Sekriḍ Ḍrāi`, shaded tropical *badgir* rest cloister for Great Cataract pilgrims.
   - **Middle Open-Kora Quadrangle (`y = +1.8 m`):** Broad sunlit flagstone court paved with a giant `16 m` inlaid **Eight-Spoked Rayed-Eye Mandala**, bordered by elevated **Watch-Cloister Walks** where Crimson monks perform the eyes-open *kora*.
   - **Heart of the Monastery — The `16 m` Victory Shrine (*Dukhang*) (`y = +2.4 m`, `h = 16.2 m`):** Built directly around the **Battlefield Oath-Stone** (`xanadu_court_oath_stone`, an untouched split basalt boulder scarred by 800-year-old sonic-blast fractures & green-bronze spearhead scores!) beneath the towering **Four-Armed Flashing Eye Statue** (tiered crown, third eye, ring of open eyes, twin raised signal mirrors, eyes in open palms — `STATUES.md:22`)!
   - **Vertical Watch Crown — The `22.5 m` Speculum Heliograph Belfry (`y = +14.8 m`):** Soaring crimson-and-saffron tower housing two live **`flashing_eye_heliograph` rigs** aimed straight up at the volcano head house (`sflasheye01`), the Gold **Beacon** fort, and Kirstabal across Lower Lake Qiblai!
3. **Three-Tier Lighting Script:**
   - **Tier 1 (Monsoon Sun & Open-Kora Court):** Intense tropical `Af` sun (`2.8×`) slashing sharp dark shadows under deep `2.4 m` crimson eaves, glittering off the brass heliograph mirrors atop the tower and off Lake Qiblai to the south.
   - **Tier 2 (Victory *Dukhang* & Crimson *Name-Wall*):** Dramatic **high crimson-clerestory shafts** (`sky = 0.14`) raking down across hundreds of recessed gilt butter-lamps lighting the **Wall of the Fallen (`xanadu_court_name_wall`)** and catching the oxidized verdigris-patina of the encased Shang-bronze Lizardman trophies!
   - **Tier 3 (Sub-Shrine Rift-Intelligence Map Vault & Wadi Memorial Crypt, `y = -3.4 m`):** Cool, stone-insulated refuge (`22 °C` in `38 °C` summer heat!) lit by focused brass bearing-table lamps over a colossal **3D Relief Map of the Rift, Strongwall & Goldclaw Raid Trails (`xanadu_order_scout_bearing_table`)** and glowing crimson watch-lanterns!
4. **Acoustic Envelope:** Distant constant low thunder of the **Great Cataract** (`Keb Riwā` plunging `1,080 m` down the Scarp `20 km` away), brisk metallic **shutter-clack** of the live rooftop **Speculum Heliographs** signaling Morse-like Decree flash codes, deep bass drone of monastic **long-horns & bronze prayer-wheels** in the *Dukhang*, tropical cicadas & wadi breeze outside, and dead-quiet ink-scratching over the underground scout maps!
5. **Material Palette:** Qiblai Crimson stucco (`#a8302a`), deep oxblood dado (`#5a1c1c`), bright chalk-white tropical limewash, saffron-ochre trim, glazed teal frieze tiles with red eye-roundels, dark monsoon-teak pillars, gilded copper assembly-hall crown, scorched dark basalt (the Oath-Stone), verdigris **Shang-style cast bronze** & black/oxblood lacquer (strictly inside Trophy Reliquary!), and gleaming silvered speculum-metal mirrors.
6. **Master Sightlines (4 Hero Vistas):**
   - *Sightline A (Approach from Lower Lake Quay):* Looking north from Sekriḍ's quay straight up the crimson-bannered stairs past the Wadi Memorial Gate to the stacked red-tiled eaves, **gilded *Dukhang* crown**, and flashing mirrors of the `22.5 m` **Heliograph Tower**!
   - *Sightline B (The Victory *Dukhang* Hero Axis):* Entering through the shadowed oxblood narthex (`h = 3.1 m`) into the soaring **`16.2 m` Crimson *Dukhang***: dead center sits the fractured dark-basalt **Oath-Stone of Sekriḍ**, backed by the gleaming **Four-Armed Flashing Eye Statue** and flanked by towering gilded **Walls of the Fallen** (`xanadu_court_name_wall`)!
   - *Sightline C (Shang-Bronze Trophy Gallery):* Side-lit cloister niche contrasting fragile **Xanadui lacquered silk victory-scrolls** beside glass-cased **800-year-old Lizardman Shang-bronze halberds, nephrite blades, and oxblood-lacquered carapace shields** (zero iron, zero cloth!) and a cracked **Rare Deviser brass sonic horn**!
   - *Sightline D (Heliograph Tower Panorama, `+14.8 m`):* Looking out past two gleaming **`flashing_eye_heliograph`** mirror-rigs across shimmering Lower Lake Qiblai, the misty Strongbow Scarp, and the distant volcano silhouette of the Head House!
7. **Compression & Release Rhythm:** Sun-baked Quay & Wadi Gate → cool shaded **Pilgrims' *Badgir* Arcade (`3.2 m` H)** → broad open **Open-Kora Eye Quadrangle** → tight dark **Oxblood Narthex (`3.1 m` H)** → monumental **`16.2 m` Victory *Dukhang* Release** → quiet stone stair down into the chilled **Rift-Watch Bearing Vault (`-3.4 m`)** → dramatic `14.8 m` spiral climb into the blinding breeze & gleaming mirrors of the **Heliograph Belfry**!
8. **Zero-Dead-End Circulation:** Continuous outer Open-Kora Quadrangle linking Gatehouse, Trophy Gallery, *Dukhang*, Dormitory Cloister, and Pilgrims' Hospice; twin stairs to the Heliograph Tower & Upper Gallery; dual-stair subterranean loop through the Rift-Watch Bearing Vault & Wadi Cistern Cellar.
9. **Strict Zero-English-in-3D Compliance:** ZERO English prose anywhere in 3D. Every fallen-name plaque uses Xanadu syllabary bands; Lizardman trophies display strictly **75°/105° squared *leiwen* spirals**; scout bearing tables use compass-rose degree ticks and **knotted tally-cords (`ord_crimson_tally_cord`)**!
10. **Signature Interactive / Mechanical Hooks:**
    - **Live Day-Line Speculum Heliograph Signaling (`flashing_eye_heliograph`):** Climb to `+14.8 m`, aim the live animated **Speculum Mirror Rig** toward the distant East Volcano Head House (`sflasheye01`), the Gold **Beacon** fort, or **Kirstabal**, and flash canonical 3-pulse Crimson signals — receiving a real delayed **glinting return flash** from the distant horizon ridge and decoding live **Goldclaw (`BF-13`) Lizardman raid sightings**!
    - **Interactive 800-Year-Old Battle Reconstruction & Oath-Stone Relic Inspection:** Touching the scarred **Oath-Stone** & inspecting all 4 relics in the **Shang-Bronze Trophy Gallery** + **Rift-Watch Bearing Table** pieces together BOTH the celebrated `800 BP` victory (including the Rare Devisers' borrowed acoustic horn!) AND the terrifying present-day warning that **Sultanate vigilance is slipping while the Goldclaws (`BF-13`) strike bullion trains between Strongwall and Gihon**!

---

## 3. Eight-Zone Spatial Sequence (`32` Rooms, `36` Links, `5` Levels)

Mounted cleanly onto Sekriḍ's temple bench (`X in [-47, +47]`, `Z in [58, 156]` local town coords; levels `-3.4 m` / `0.0 m` / `+1.8 m` / `+2.4 m` / `+7.2 m` / `+14.8 m`):

| Zone | ID | Elev (`y`) | Core Rooms (`32` total) | Light Tier & Mood |
|---|---|---|---|---|
| **I** | `wadi_pilgrim_gate` | `0.0 m` | Lower Lake Pilgrims' Approach Stair, Crimson *Pishtaq* Gate, `Sekriḍ Ḍrāi` Wadi Memorial Chorten (`qb_chorten`), Shaded *Badgir* Rest Hospice | Tier 1: Hot `Af` tropical glare softened under deep `2.4 m` crimson eaves (`sky=0.96`) |
| **II** | `open_kora_court` | `+1.8 m` | **`16 m` Rayed-Eye Open-Kora Quadrangle**, Four Watch-Cloister Walks, Great Copper Prayer Wheel (`xanadu_court_great_wheel`), Ablution Fountain | Tier 1 (courtyard): Bright whitewash + blazing crimson & saffron arcades |
| **III** | `victory_dukhang` | `+2.4 m` | Oxblood Compression Narthex, **`16.2 m` Victory Shrine & Assembly Hall (`qb_dukhang`)**, Battlefield **Oath-Stone Sanctuary**, **Four-Armed Flashing Eye Statue Altar**, **Wall of the Fallen (`xanadu_court_name_wall`)** | Tier 2: Dramatic crimson clerestory beams (`sky=0.14`) + warm golden butter-lamp banks |
| **IV** | `trophy_reliquary` | `+2.4 m` | **800-Year Invasion Trophy Gallery**, Encased Shang-Bronze & Basalt Lizardman Spoils Hall, Rare Deviser Cracked Acoustic-Horn Reliquary, Rishtowar VII Mourning Alcove (`400 BP` caution!) | Tier 2: Focused museum-like amber oil spots on verdigris bronze & oxblood lacquer (`sky=0.08`) |
| **V** | `scriptorium_monastery` | `+2.4 m` / `+7.2 m` | Abbot's Audience Room, Mirror-Polishing Workshop (`xanadu_mirror_bench`), Knotted Tally-Cord Archive, Upper Monks' Cells & Refectory (`+7.2 m`), *Badgir* Breeze Gallery | Tier 2: Cool shaded whitewash & dark teak (`sky=0.22`), gleams of polished speculum metal |
| **VI** | `heliograph_belfry` | `+7.2 m` / `+14.8 m` | Watch-Keepers' Signal Log Landing (`+7.2 m`), **Open `+14.8 m` Speculum Heliograph Deck** (`2× flashing_eye_heliograph` rigs!), Speculum Spyglass Lookout (`crimson_speculum_spyglass`), Signal Banner Mast | Tier 1 (panoramic): Brilliant lake wind, flashing mirror glints across Lower Lake Qiblai! |
| **VII** | `rift_bearing_vault` | `-3.4 m` | **Chilled Sub-Shrine Rift-Watch Vault**, Giant **Scout Bearing Relief Table (`xanadu_order_scout_bearing_table`)**, Goldclaw (`BF-13`) Raid Pin-Board, Beacon-Order Liaison Desk | Tier 3: Cool dark basalt (`sky=0.0`), pools of warm focused table-lamp light over maps & knotted cords! |
| **VIII** | `wadi_memorial_crypt` | `-3.4 m` | Chilled Monsoon Rainwater Cistern, Fallen-Defenders' Ossuary Reliquary (`xanadu_court_reliquary_wall`), Secret Deviser Acoustic-Plate Proof Vault, Dry Wadi Escape Postern | Tier 3: Deep hushed stone stillness, faint crimson vigil candles & rippling cistern glow |

---

## 4. Step 1 Arithmetic Gates

| Gate | Exact Dimension / Check | Threshold | Pass Guarantee |
|---|---|---|---|
| **Sekriḍ Village Footprint Fit** | `X in [-47, +47]`, `Z in [58, 156]` on gentle `4.0 m` shore apron (replaces placeholder `xa_temple` at `(0, 108)`) | Zero overlap with `xa_quay` `(0, -4)` or village houses; `>= 25 m` clear of `Sekriḍ Ḍrāi` bank | Drop-in replacement in `lower-villages-laid.json` |
| **Sub-Grade Drainage (`-3.4 m`)** | Monastery bench sits at `+4.0 m` above Lake Qiblai (`-780.48 m`); `-3.4 m` crypt floor still `+0.6 m` above lake datum! | `>= 0.6 m` dry freeboard above lake | Dry underground Bearing Vault & Crypt! |
| **Heliograph Sightline Clearance** | Belfry deck at `+14.8 m` clears ALL monastic gables (gilt *Dukhang* ridge `+13.8 m` — stepped slightly west so east/south/NW sightlines clear `360°`!) | Unobstructed ray to `sflasheye01`, Beacon & Kirstabal | Real visual return-flash on horizon! |
| **Stair Ergonomics (6 stairs)** | Gate→Court (`1.8 m`, `12` risers), Court→Upper Cells (`5.4 m`, `34` risers w/ landing), Cells→Belfry (`7.6 m`, `48` risers w/ 2 landings), *Dukhang*→Bearing Vault (`5.8 m`, `36` risers w/ 2 landings) | All `<= 16.0 cm` riser, `28–30 cm` tread | Smooth `WalkAudit` & `KMover` routing |
| **Active Lamp Budget** | `<= 25` active lights (`8` *Dukhang* clerestory/butter-lamp clusters + `6` Trophy Gallery spots + `5` Bearing Vault/Crypt lamps + `6` cloister/belfry lamps) | `<= 32` Forward+ cluster cap | Crisp tropical sun-to-crypt contrast |
| **Lizardman Trophy Canon Gate** | Automated asset lint check: **ZERO iron/steel materials, ZERO cloth flags/banners, ZERO drums** inside `trophy_reliquary`; ONLY Shang bronze, basalt/nephrite, bone/carapace, black/oxblood lacquer, 75°/105° *leiwen* | `0` canon violations | 100% Krator Lizardman lore accuracy! |

---

## 5. Interactive Systems: 19 Physical-Verb Gadgets & 3 Cross-Zone Linkages

### Three Cross-Zone Physical Linkages
1. **LINK #1 — Rooftop Speculum Heliograph Relay (`heliograph_belfry` → `rift_bearing_vault` + `open_kora_court`):** Aiming and shutter-flashing the animated **`flashing_eye_heliograph` rig** (`[E]`) toward the East Volcano Head House (`sflasheye01`) triggers a delayed glittering return flash on the distant ridge, rings the belfry watch-bell, AND physically updates the **Knotted Tally-Cord Board** & **Goldclaw (`BF-13`) Raid Pins** downstairs in the `-3.4 m` Rift-Watch Bearing Vault (sending a runner monk down the stairs via `KMover`!)!
2. **LINK #2 — Great Victory Prayer Wheel & *Dukhang* Clerestory Louvers (`open_kora_court` → `victory_dukhang`):** Turning the towering brass **Great Wheel (`xanadu_court_great_wheel`)** three times clockwise opens the high south clerestory shutters of the *Dukhang*, pouring blazing shafts of crimson-tinted tropical sun straight across the **Battlefield Oath-Stone** and illuminating the **Four-Armed Flashing Eye Statue's** raised mirrors!
3. **LINK #3 — Mirror-Polishing Bench & Deviser Resonant Proof Plate (`scriptorium_monastery` → `trophy_reliquary` + `wadi_memorial_crypt`):** Polishing a tarnished **Silvered Speculum Mirror Disc** (`[E]`) on `xanadu_mirror_bench` and seating it onto the **Trophy Gallery's Cracked Deviser Acoustic-Horn Stand** reflects a crisp sun-beam down a hidden stone light-chute into the `-3.4 m` **Wadi Memorial Crypt**, unlocking the Abbot's sealed **800-Year Battle Account & Deviser Compact**!

### All 19 Interactive Gadgets (`[E]` / `[Alt]` / `[Ctrl]` / `[I]`)
1. **Live Speculum Heliograph Rig #1 — Volcano Head-House Line (`heliograph_belfry`)** — *Cross-Zone Link #1*; flashes real day-line signals to `sflasheye01` & receives horizon return glint!
2. **Live Speculum Heliograph Rig #2 — Kirstabal & Gold Beacon Line (`heliograph_belfry`)** — checks coordination & doctrinal tension with the oil-burning **Order of the Beacon** (night-line rivals!).
3. **Crimson Speculum Spyglass (`heliograph_belfry`, `crimson_speculum_spyglass`)** — zoom across Lower Lake Qiblai toward the Great Cataract mist and Strongbow Scarp!
4. **Battlefield Oath-Stone of Sekriḍ (`victory_dukhang`, `xanadu_court_oath_stone`)** — inspect the 800-year-old split basalt boulder bearing both green-bronze spear scars and concentric Deviser sonic fracture rings; swear the **Watcher's Vigil** (`+15` perception buff).
5. **Four-Armed Flashing Eye Statue & Mirror Offering Dish (`victory_dukhang`)** — place a polished copper eye-disc (`KMoney` `10 qud` alms) before the canonical statue (`STATUES.md:22`).
6. **Wall of the Fallen (`victory_dukhang`, `xanadu_court_name_wall`)** — trace carved memorial plaques honoring defenders from Erehwon, Kirstabal, Strongbow, and the ancient Deviser engineers who held the Wadi 800 years ago.
7. **Great Eight-Spoked Victory Prayer Wheel (`open_kora_court`)** — *Cross-Zone Link #2*; spins the heavy bronze drum and opens *Dukhang* sun-louvers.
8. **Encased Shang-Bronze Halberd & Ritual Cauldron (`trophy_reliquary`)** — inspect authentic iron-free Lizardman cast bronze decorated with 75°/105° *leiwen* spirals (taken on this headland `800 BP`!).
9. **Oxblood-Lacquer Carapace Shield & Basalt Macuahuitl-Blade (`trophy_reliquary`)** — inspect zero-cloth Lizardman carapace armor & carved nephrite-stone weaponry.
10. **Decommissioned Rare Deviser Brass Acoustic Horn (`trophy_reliquary`)** — *Cross-Zone Link #3*; tarnished ancient-derived sonic emitter gifted by the Devisers after the battle so neither warlord nor Sultan could weaponize it rashly!
11. **Rishtowar VII Mourning Stele (`trophy_reliquary`)** — solemn reminder of the `400 BP` Rift disaster: why breaking a Lizardman reliquary awakened an army overnight, and why the Crimson Order *watches* instead of invading!
12. **Speculum Mirror-Polishing Bench (`scriptorium_monastery`, `xanadu_mirror_bench`)** — *Cross-Zone Link #3*; burnish a fresh silver-tin speculum mirror (`KInventory`).
13. **Rift-Watch Scout Bearing Relief Table (`rift_bearing_vault`, `xanadu_order_scout_bearing_table`)** — interactive 3D topographic map of Lower Lake Qiblai, Strongwall, Gihon, Komodo, and live **Goldclaw (`BF-13`)** ambush markers!
14. **Knotted Lizardman Band Tally-Cords (`rift_bearing_vault`, `ord_crimson_tally_cord`)** — read the monks' knot-coded sightings (knot color = caste/size, spacing = days since Komodo crossing!).
15. **Order of the Beacon Liaison Dispatch Box (`rift_bearing_vault`)** — compare day-line mirror logs against night-line searchlight reports (revealing a dangerous 4-hour twilight blind spot the Goldclaws exploit!).
16. **Abbot's Sealed 800-Year Battle & Deviser Compact (`wadi_memorial_crypt`)** — unlocked via *Cross-Zone Link #3*; reveals the unspoken pact between the Crimson Order and the Rare Devisers over sonic relics from Theodiga!
17. **Fallen-Defenders' Ossuary Reliquary (`wadi_memorial_crypt`, `xanadu_court_reliquary_wall`)** — light a crimson tallow vigil candle in memory of the defenders.
18. **Wadi Memorial Chorten & Cataract Pilgrims' Water-Jar (`wadi_pilgrim_gate`)** — draw chilled filtered rainwater (`KInventory`) for travelers marching `20 km` to the Great Cataract.
19. **Abbot's Crimson Dispatch Pouch & Trade Chest (`scriptorium_monastery`)** — buy **Polished Hand-Signaling Mirror**, **Monsoon Watch Cloak**, or **Cataract Trail Rations** via `KMoney`!

---

## 6. Seven-Day `KMover` Simulation, Unarmed Crimson Cast & Watch Economy

- **Mandatory Real Character Models & Sim Stack Contract:** Every NPC — Crimson heliograph monks, barefoot scout-runners, Cataract pilgrims, Beacon liaison, Deviser historian, and Sekriḍ villagers — MUST render as a full animated **MakeHuman MPFB2 skeletal figure** via `KratorSimCrowd` (`res://krator/sim_crowd.gd`, `KCharFigure`, `godot/data/characters/pieces/`, `KCharNativeKits`, `godot_native_peoples.json`, `external_sim_driven = true`, `carry_props = true` for mirror-cases, tally-cords, water jars & rice baskets) — **zero static or box mannequins** — driven strictly by **`KMover` + `KTownWalk` at `KGamePace` speeds (`0` catchups)**, `KSimNames`, `KMoney`, `KInventory`, and `[E]`/`[Alt]`/`[Ctrl]`/`[I]`.
- **Population (`64` citizens, 100% verified MPFB2 `KratorSimCrowd` tiers + `KSimNames`):**
  - `28` **Order of the Flashing Eye (`monk_crimson`, STRICTLY UNARMED!):** `1` Prior-Abbot of Sekriḍ, `4` Senior Heliographers rotating 6-hour tower shifts, `6` Mirror-Polishers & Tally-Archivists, `8` Open-Kora Watch-Monks & Shrine Tenders, `5` Barefoot Rift-Edge Scout Runners (`ord_crimson_watch_cloak_roll`), `4` Monsoon Hospice & Cistern Brothers.
  - `6` **Inter-Order & Guild Visitors:** `2` **Order of the Beacon** (`monk_beacon`) night-line liaison monks debating twilight watch hand-offs, `2` **Order of the Violet Storm** (`monk_violet_storm`) courier riders delivering Strongwall raid warnings, `2` **Rare Devisers** (`house_rare_devisers`) archival scholars visiting on `Tarsḍē` to inspect their guild's 800-year-old cracked acoustic horn!
  - `30` **Sekriḍ Shrine Villagers, Great Cataract Pilgrims & Kirstabal Boatmen:** `12` Sekriḍ tenant farmers & fishermen (`town`, `lake_boatman`, `peasant`), `12` Great Cataract & Victory Shrine pilgrims (`town`, `merchant`, `rich`, `priest`), `4` `round.lower-north` launch crew (`lake_boatman`), `2` Gihon/Kirstabal garrison messengers (`askari`, pausing respectfully OUTSIDE the unarmed *Dukhang*!).
- **Economy (`KMoney` Conserved Accounts):** `sekrid_priory_endowment`, `sekrid_pilgrim_alms`, `sekrid_mirror_workshop`, `kirstabal_supply_ledger`, `player_purse`. Live flows: temple estate grain/fish tithes from Sekriḍ's `800` villagers, speculum bronze/tin mirror casting, pilgrim candle/alms offerings, and Qiblai Prismarchy spoke stipends (`1/10` council share).
- **7-Day Schedule (`Sanḍē`–`Sa'arḍē`):**
  - **Manḍē (1):** **Speculum Mirror Polishing & Tower Calibration (`07:30–14:00`)** — workshop polishes fresh bronze-tin discs; heliographers run noon alignment checks with the East Volcano Head House (`sflasheye01`)!
  - **Ṭyūsḍē (2):** **`round.lower-north` Supply Launch & Pilgrim Market (`08:30–15:00`)** — Kirstabal launch brings tin, oil & rice; Cataract pilgrims gather at the Wadi Gate Hospice and walk the Open Kora.
  - **Vensḍē (3):** **Beacon & Violet Storm Rift-Watch Council (`13:00–16:30`)** — Beacon liaison & Violet Storm couriers descend with the Abbot into the `-3.4 m` Bearing Vault to knot new **Goldclaw (`BF-13`)** sightings onto the cords!
  - **Tarsḍē (4):** **Rare Devisers' Reliquary Inspection (`10:00–14:30`)** — two Deviser scholars examine the cracked 800-year-old Acoustic Horn in Zone IV and hold a guarded private conference with the Abbot!
  - **Firaiḍē (5):** **Grand Victory Commemoration Liturgy (`15:00–18:30`)** — Great Prayer Wheel turns continuously, clerestory shutters throw crimson sunbeams onto the Oath-Stone, villagers & pilgrims pack the *Dukhang* while monks chant the names on the Wall of the Fallen!
  - **Sa'arḍē (6):** **Twilight Watch Hand-Off (`17:30–20:00`)** — final blazing sunset heliograph flash sent from the `+14.8 m` Belfry to the East Volcano right before the Beacon's night searchlight takes over the Rift!
  - **Sanḍē (0):** **Silent Open-Kora Dawn & Rainwater Cistern Blessing** — unhurried eyes-open walking rounds while the distant Great Cataract rumbles through the warm humid morning mist.

---

## 7. Asset Reuse, Open-World Integration & Verification Gates

- **Reused Canon Assets:** Qiblai Crimson `QSPOKE[0]` architectural dress (`kits/qiblai/src/89q0-qb-helpers.js`: `#a8302a` crimson, `#5a1c1c` oxblood, saffron trim, teal-and-red roundel frieze, upturned red eaves, gilt assembly crown), animated **`flashing_eye_heliograph` rigs** (`KratorHeroStationRig`), canon Crimson & Court furniture (`xanadu_order_scout_bearing_table` *explicitly tagged for Sekriḍ!*, `crimson_speculum_spyglass`, `xanadu_mirror_bench`, `xanadu_crimson_banner`, `xanadu_court_oath_stone`, `xanadu_court_reliquary_wall`, `xanadu_court_name_wall`, `xanadu_common_relic_case`, `xanadu_court_chorten`, `xanadu_court_great_wheel`, `xanadu_common_prayer_wheels`), `qb_chorten`, tropical `badgir` vents, authentic iron-free **Shang-bronze & lacquer Lizardman relics** (`lizardmen` canon kit motifs!), and verified 1K PBR tiers (`monk_crimson`, `monk_beacon`, `monk_violet_storm`, `house_rare_devisers`, `askari`, `priest`, `town`, `lake_boatman`).
- **Companion Open-World Integration:** Directly fulfills `settlements/xanadu/BUILD-OUT.md:200,243` by upgrading `ll.sekrid`'s placeholder `xa_temple` & `xa_wayside_shrine` in `godot/data/lower-lake-survey/lower-villages-laid.json` & `xa_lower_villages_mount.gd` to this full walkable 8-zone Qiblai Crimson Priory & Victory Shrine!
- **Verification Gates (`grand-interiors` Steps 1–12):**
  - `audit_plan.py` (`0` faults; Sekriḍ apron fit, `+0.6 m` dry crypt freeboard above `-780.48 m` Lake Qiblai, `+14.8 m` 360° heliograph sightlines, stair ergonomics, `<= 25/32` lamp budget, **zero-iron/zero-cloth Lizardman trophy lint**, zero English in 3D).
  - `sekrid_crimson_plan_test.gd` (`0` faults), `sekrid_crimson_sim_test.gd` (`64/64` real MPFB2 `KratorSimCrowd` outfits/clips verified, 7.5-day `KMover` 0 catchups, 0 `KMoney` residuals, unarmed Crimson cast check, `Vensḍē` Rift Council & `Firaiḍē` Victory Liturgy verified), `sekrid_crimson_walk_test.gd` (`32/32` rooms flooded from `-3.4 m` Bearing Vault/Crypt up to `+14.8 m` Heliograph Belfry, `leaks=0`, `LookAudit: holes=0, backs=0, insides=0`, all 19 gadgets + 3 cross-zone links PASS), `coplanar.py --min=0.50` (`0` pairs), Forward+ 20-shot suite (including blazing sunset heliograph flash, `Firaiḍē` crimson clerestory beams over the Oath-Stone & Four-Armed Statue, Shang-Bronze Trophy Gallery, `-3.4 m` Rift Bearing Vault, and N–S / E–W section cuts from Wadi Gate → *Dukhang* → Belfry → Bearing Vault!), and Fresh Blind Critic PASS (`>= 8.0`, `0 P0`).


---

## 8. Opt-In Role-Flag & Generic-Fallback Dialogue Contract (`core/quest/`)

Per [`spec_core_quest_role_flags.md`](spec_core_quest_role_flags.md), the Sekriḍ Crimson Monastery & Victory Shrine **defaults to generic stranger mode (`flags = {}`)**; any traveler may walk the sunlit outer Rayed-Eye *kora* court, view the public Oath-Stone, and speak with village pilgrims, whereas Rare Devisers acoustic-relic debriefs, Strongbow garrison dispatch exchanges, and the inner night-vigil liturgy require registered flags in `core/quest/role_flags.json` & `core/quest/roles/sekrid-crimson-monastery.json`:

| Role / Event Gate (`core/quest/roles/sekrid-crimson-monastery.json`) | Required Opt-In Flag(s) | Conferred By | Role-Gated Dialogue / Activity | Default Generic Fallback (`flags = {}`) |
|---|---|---|---|---|
| `sekrid.deviser_acoustic_archive` | `event.devisers_proven_ally` | Earning Rare Devisers trust in Erewhon | Crimson archivist opens locked acoustic-resonance annals of the 800 BP Great Lizardman Invasion & compares Shang-bronze trophy marks | Respectful public historical overview of the Victory Shrine given to ordinary pilgrims |
| `sekrid.garrison_messenger_exchange` | `quest.strongbow_messenger` | Strongbow sworn-messenger quest hook | Gihon/Kirstabal garrison riders outside the unarmed *Dukhang* recognize PC's seal & trade border-watch intelligence | Generic respectful nod from askari messengers waiting outside the sacred precinct |
| `sekrid.oath_stone_night_vigil` | `quest.sekrid_victory_pilgrim` OR `event.sekrid_kora_completed` | Victory Shrine pilgrimage quest or completing a full unarmed eyes-open *kora* circuit | Abbot invites PC into the dawn-to-dusk eyes-open chant vigil beside the bronze trophies | Calm monastic welcome reminding visitors that no weapons enter the inner hall |

- **QA & Automated Test Gate:** `sekrid_monastery_sim_test.gd` MUST assert both **negative** (`flags = {}` -> generic pilgrim dialogue & archive closed) and **positive** (`--role-flag=event.devisers_proven_ally` or `quest.strongbow_messenger` -> gated archive & garrison dialogue active).
