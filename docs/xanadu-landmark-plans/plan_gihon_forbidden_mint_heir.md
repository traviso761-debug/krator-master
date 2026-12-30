# Gihon Forbidden City, Royal Mint & Sultan's Heir's Palace — Revamp Plan
### *The Moated Slate Citadel of the Fifth, the Qud-Press & the Heir's Chahar-Bagh* (`godot/gihon_forbidden_city.tscn`)

A standalone, walkable Godot 4.7.2 grand palatial, industrial-monetary & fortress precinct designed to transform **Gihon's Moated SE Forbidden City (`sgihon00001`, `xan.gihon`, pop `8,500` incl. `1,000` inside the Forbidden City + `160` Golden Tears HQ)** into the imperial apex of Lake Qiblai's south shore — uniting the **Sultan's Heir's New Palace & Shaded *Chahar-Bagh* Court**, the **5-Stage Royal `qud` Mint** (wiring all 5 existing animated `KratorHeroStationRig` minting stations!), the **Sultan's Fifth (`20%`) Assessors' Hall & Pyx Trial Court**, the **Subterranean Vaulted Bullion & Opal Treasury**, the **Golden Tears Intelligence HQ**, the **Commandant's Musketeer Barracks & `8%` Oil-Licence Generator**, and the **Mint Magistrate's Tribunal** where bullion fraudsters are sentenced to Strongwall's penal mines (`PL-07`).

> **Canon Dynasty Seat Update:** Reflecting the owner's canon update establishing **Gihon as the Sultan's Heir's primary seat** (shifting imperial residency from Phēr's northern keep to the direct oversight of the Sultanate's gold and opal lifeline), the **Heir's Palace** crowns the high-breeze eastern terrace of the Forbidden City — visually linked by a ceremonial sky-gallery directly over the **Fifth Assessors' Court** and **Royal Mint**, letting the Heir personally watch Strongwall bullion and Lightwall opals become sovereign coin!
> **Metallurgical & Cultural Canon:** Gihon strikes the **4 g gold `qud`** (`250 quds/kg`, `20 quds = 1 Izani Talent`) from `~343 kg/yr` Strongwall gold (alluvial washed & clean-crucible smelted — **ZERO mercury amalgamation** at Kōlḍ-Lōḍ!) and assesses `~480 kg/yr` of Lightwall opals. At **`Af` `+31 °C`, `1.98 atm`**, every palace courtyard and mint hall combines **tall *badgir* wind-catchers, cooled marble *chahar-bagh* water channels, and dark slate thermal walls**. **Zero English in 3D** — strictly Tocharian Xanadui syllabary (`KSign`), imperial solar/fifth seals, and numeric die/weight stamps!

---

## 1. Existing Open-World Fit, Terrain Profile & Current Gaps

### 1.1 Exact Gihon Forbidden City Plateau Coordinates (`godot/xanadu/xa_gihon_mount.gd`)
- **Open-World Mount Frame:**
  - Lake Qiblai datum **`datum_m = -780.48 m`**; **`origin_sphere = [-224045.0, -55291.8]`**, **`rot_rad = +0.17453` (`+10°`)**.
  - City bounds: **`1,060 m × 1,060 m`** irregular dark-slate city wall (`u ∈ [-560, +560]`, `v ∈ [+140, +1260]`), with the **Sitār Ḍrāi river (`xd.river.18`)** flowing along the **WEST** flank (`u < -585`).
  - Climate: Tropical Rift-floor **`Af`**, **`+31 °C`**, **`1.98 atm`** (oppressive sunlit stone outdoors; cool water-misted shade & *badgir* downdrafts indoors!).
- **Exact Moated Forbidden City Terrace (`fc_box_uv`):**
  - **`300 m × 300 m` SE corner plateau**: **`u ∈ [255.47, 546.92]`**, **`v ∈ [964.51, 1236.32]`**, flat carved slate deck at **`y_rel = +52.0 m`** above Lake Qiblai (commanding sweeping views north across the city rooftops to Lake Qiblai and south toward the Strongwall/Lightwall valleys!).
  - Surrounded on ALL four sides by a **`10.5 m` wide steep-walled moat recessed `-3.4 m`** (`y_rel = +48.6 m`), crossed ONLY at two heavily fortified drawbridge barbicans: **North Fort Gate `(401.3, 52.0, 989.0)`** (ceremonial city & bullion-convoy entry) and **South Fort Gate `(400.9, 52.0, 1212.0)`** (direct Strongwall/Lightwall road approach).
- **Existing Sited Forbidden City Lots (`xa_gihon_mount.gd`):**
  - **West Industrial & Treasury Wing:** `gh.fc.mint` `(340.4, 52, 1041.6)`, `gh.fc.treasury` `(332.4, 52, 1079.6)`, and **`gh.fc.tears` `(336.5, 52, 1133.3)`** (Golden Tears HQ — currently mis-assigned `xa_andean_rich`, fixed here!).
  - **East Diplomatic, Imperial & Command Wing:** `gh.fc.assessors` `(460.2, 52, 1039.7)`, `gh.fc.commandant` `(472.2, 52, 1079.7)`, plus barracks, powder magazine, granary & muster yard SE `(322..464, 52, 1127..1179)`.
  - **NEW Centerpiece Integration — The Sultan's Heir's Palace & *Chahar-Bagh*:** Occupies the elevated central-east imperial terrace **`u ∈ [395, 515], v ∈ [1065, 1165]`** (rising `+2.4 m` above the parade ground with a two-story arched palace & overhead **Imperial Viewing Sky-Bridge** connecting directly across to the Assessors' Hall and Mint overlook!).
- **Standalone Scene Anchor:** Local `(0, 0, 0)` = Forbidden City central crossroads **`(401.0, +52.0, 1095.0)`**, spanning **`240 m E–W × 230 m N–S`** inside the moated slate curtain wall (1:1 drop into `xa_gihon_mount.gd`!).

### 1.2 Existing Gaps in `godot/gihon.gd` & `xa_gihon_mount.gd` Resolved by This Revamp
1. **Broken Elevation Proxy in `godot/gihon.gd` (`-1,685 m`):** Fixes the mismatched standalone proxy datum to true Lake Qiblai **`datum_m = -780.48 m` + `+52.0 m` plateau**!
2. **Wrong Architectural Asset on `gh.fc.tears`:** Replaces the out-of-place `xa_andean_rich` placeholder on the **Golden Tears HQ** with an authentic dark-slate, blind-shuttered Xanadui-Persian intelligence chancellery featuring cipher rooms, courier dovecote, and hidden vault stair.
3. **Unplaced Animated Mint Machinery & Missing Heir's Palace:** Wires ALL **5 existing `KratorHeroStationRig` minting stations** (`xau_mint_rolling_mill`, `xau_mint_blank_cutter`, `xau_mint_annealing_furnace`, `xau_mint_blanching_vats`, `gihon_qud_coin_press`) + **`gihon_fifth_bullion_scale`** into a single continuous walkable coinage assembly line, builds the **Sultan's Heir's Palace**, and stages the **`600` `askari` / `60` `hired_musketeer`** garrison + **White Lily & Violet Storm** monastic envoys!

---

## 2. The Grand-Interiors Brief (10-Point Architectural Worksheet)

1. **One-Sentence Thesis:**
   > *Gihon's Forbidden City is the Sultanate's sovereign heart of gold and dread — a moated slate fortress where the Sultan's Heir holds cool watered court directly overlooking the roaring five-stage Mint that turns Strongwall dust into 4-gram gold quds, while Golden Tears spies, hired northern musketeers, and White Lily / Violet Storm envoys quietly steel themselves against the Goldclaws stalking the Strongwall road.*

2. **Idea of Movement (One Line a Child Could Draw):**
   > **Cross the moated drawbridge under musketeer rifles, follow a Strongwall gold bar through the Fifth Assessors' balance and all five clanking stages of the Royal Mint, ascend the cool marble *chahar-bagh* into the Sultan's Heir's Palace overlooking the whole fortress, and descend beneath the Golden Tears chancellery into the subterranean Bullion Treasury.** Cross the **North Fort Gate Drawbridge (`0.0 m`)** over the `-3.4 m` slate moat into the sunlit **Parade & Muster Courtyard**, step east into the solemn **Fifth Assessors' Hall & Mint Magistrate's Tribunal** (where `20%` is severed cleanly from every bullion bar & opal tray), cross the guarded bullion arcade west into the thundering, heat-shimmering **5-Stage Royal `qud` Mint & `8%` Oil-Licence Generator**, climb the carved marble steps up to the breeze-cooled **Sultan's Heir's Palace, *Chahar-Bagh* Water-Court & Sovereign Diwan (`+2.4 m` & `+8.8 m` Sky-Gallery!)**, inspect the **Commandant's Musketeer Bastion**, then slip through the screened courtyard of **Golden Tears HQ** and descend the triple-locked iron spiral (`-4.2 m`) into the **Subterranean Vaulted Bullion, Opal & Pyx Treasury**!

3. **Served & Serving Networks:**
   - **Served (Imperial, Diplomatic & Judicial):** North & South Fort Gates, Parade Muster Ground, Fifth Assessors' Hall & Pyx Trial Court, Mint Magistrate's Tribunal, **Sultan's Heir's *Chahar-Bagh* Courtyard, Audience Diwan, Private Library & Sky-Gallery**, and the **White Lily / Violet Storm Envoys' Cloister** inside the palace garden!
   - **Serving (Industrial, Garrison & Intelligence):** `8%` Sultan Oil-Licence **`xa_generator`** & steam/power shaft driving the Mint's rolling mill and coin press, charcoal annealing flues & non-mercury acid-blanching fume vents, armored under-floor **Bullion Slide-Chute** dropping freshly bagged `qud` coins directly from the Mint press down into the `-4.2 m` **Vaulted Treasury**, rooftop musketeer firing-steps ringing the entire `300 m` curtain wall, and **Golden Tears HQ's concealed cipher-corridor & courier dovecote**! They visibly cross at the **Heir's Sky-Gallery glass louvers** peering straight down onto the Coin Press, the **Triple-Key Pyx Trial Box**, and a **captured Goldclaw bronze gorget** locked inside the Golden Tears evidence desk!

4. **Three Layers of Time:**
   - **Ancient Slate Bluff Foundation:** Massive dark river-slate retaining bastions anchoring the `+52 m` SE terrace over Lake Qiblai's basin and the `-3.4 m` carved moat bed.
   - **Sultanate Imperial Mint Charter:** Vaulted Persian-Xanadui *pishtaq* gates, turquoise *kashi* soffits, five-bay industrial Mint arcades, triple-doored subterranean bullion vaults, and the stark **Mint Magistrate's Tribunal** bench.
   - **New Heir's Seat & Goldclaw Emergency Present:** Newly gilded turquoise-and-marble **Heir's Palace & *Chahar-Bagh*** grafted with cooling *badgir* towers onto the eastern bluff, freshly wired `8%` oil-licence electric lighting illuminating night Mint shifts, `60` **hired northern musketeers (`hired_musketeer`)** patrolling alongside `600` `askari`, and **Golden Tears** red-string convoy-interdiction maps tracking **The Goldclaws (`BF-13`, *Ghol-Kalos*, "the Five-Fifths")** and their leader, the **Recurrent Interdictor**!

5. **Visual & Cultural Laws:**
   - **Material & Colour Law:** Dark dressed Gihon slate (`stone.flag.basalt`) & weathered fortress ashlar on exterior bastions and moat walls contrasted starkly inside by **warm cream-and-gold travertine, turquoise *kashi* mosaic *iwans*, shimmering sapphire *chahar-bagh* water pools, polished brass mint machinery, gleaming stacked gold `qud` ingots, glowing Lightwall opals on black velvet**, and austere dark-cedar & obsidian inlay inside Golden Tears HQ!
   - **Strict 3-Tier Lighting Law:**
     1. **Blazing Tropical `+31 °C` Sunlight + Crisp Sapphire Pool Reflections** across the Parade Yard, Moat Bastions, and Heir's *Chahar-Bagh* garden.
     2. **Roaring Molten Amber Furnace & `8%` Oil-Generator Arc-Lamp Light** inside the 5-Stage Royal Mint (glowing annealing furnace + gleaming brass rolling mill & coin press!).
     3. **Hushed Cool Shadow, Focused Oil-Lamp Beams & Shimmering Gold/Opal Speculars** inside the Subterranean Bullion Treasury & Golden Tears Cipher Room!

6. **One Object Met Three Times (plus Silent Storytelling Devices):**
   - **The Missing-Tooth Bronze Gorget Token (`Mark of the Recurrent Interdictor — Goldclaws BF-13`):**
     1. Sketched in red charcoal on the **Commandant's `road.sw-gh` Escort Map** beside three crossed-out Strongwall bullion wagon pins.
     2. Locked inside an evidence velvet tray in **Golden Tears HQ** — a real hammered bronze gorget **missing one exact tooth**, recovered from a dead Goldclaw outrider outside Kōlḍ-Lōḍ!
     3. **One identical loose bronze gorget tooth** wedged secretly inside the **Mint's Blank-Cutter waste tray** right beside a deliberately under-weight `3.7 g` counterfeit `qud` blank — proof the Goldclaws have an inside informant right inside the Royal Mint!
   - **Additional Silent Devices:**
     - **Zero-Mercury Purity Seal:** Next to the Mint's **Blanching Vats**, an imperial copper assay plaque explicitly certifies clean alluvial washing and crucible smelting (zero quicksilver flasks anywhere in the hall!).
     - **The Heir's Dual Chairs:** Inside the Heir's Private Study stand two desks: one piled with palace poetry, music boxes, and White Lily tea bowls; the other spread with stark *qud* debasement charts, musketeer payrolls, and a scale weighing a single `4.00 g` gold `qud`!

7. **Visitor Voice (Who Speaks the `[E]` Notes):**
   > **The Sultan's Traveling Trial-of-the-Pyx Master** summoned personally by the **Sultan's Heir** to audit the quarterly `qud` coin weight (`4.00 g ± 0.01 g`), inspect the Strongwall gold & Lightwall opal Fifth vaults, and quietly investigate how the Goldclaws know the exact departure hours of Gihon's bullion wagons. Carries in `[I]` bag: a **Standard `4.00 g` Imperial Master Qud Weight**, the **Heir's Turquoise Signet Pass**, and a **Jeweler's Opal Loupe**!

---

## 3. Eight-Zone Spatial Sequence, Section Stack & Light Script

| # | Zone | Local Y (m) / Ceiling | Light Idea | Soundscape | One Image & Primary Action |
|---|---|---|---|---|---|
| I | `moat_parade` — **North/South Fort Barbicans, `-3.4 m` Slate Moat & Muster Parade** | `0.0 m` (`-3.4 m` moat) / open `+31 °C` tropical sky | High equatorial sun slashing across deep slate moat walls, banner shadows & glistening musketeer bayonets | Marching `askari` boots, drawbridge chains, musketeer drill commands, distant Lake Qiblai wind | Twin drawbridge gates over the **`10.5 m` wide slate moat**, armored bullion wagon pulling through North Gate, **Barbican Portcullis Winch `[E]`**. |
| II | `assessors_tribunal` — **Fifth Assessors' Hall (`gh.fc.assessors`), Pyx Court & Magistrate's Tribunal** | `+0.4 m` / `8.2 m` vaulted turquoise-tiled hall + *badgir* towers | Cool *badgir* shafts over pale travertine assay tables; intense sunlit skylight directly above the **Sultan's Fifth Balance**! | Crisp brass scale clicks, velvet opal trays sliding, magistrate's cedar gavel | Wired **`gihon_fifth_bullion_scale`** slicing the **Sultan's Fifth (`20%`)** from Strongwall gold & Lightwall opals, **Trial-of-the-Pyx Weight Audit `[E]`** (CROSS-ZONE LINK #1!), & **Mint Magistrate's `PL-07` Sentencing Bench `[E]`**! |
| III | `royal_mint` — **5-Stage Royal `qud` Mint (`gh.fc.mint`) & `8%` Oil-Licence Generator (`xa_generator`)** | `+0.4 m` / `9.6 m` trussed industrial stone nave | Roaring orange annealing furnace + gleaming electric `8%` oil-generator arc-lamps dancing off brass rollers & gold strips! | Rhythmic mechanical coin-press thump (`THUNK-CLINK!`), rolling-mill groan, generator chug, furnace roar | **ALL 5 Wired Animated `KratorHeroStationRig` Mint Stages** in true assembly sequence (`rolling_mill` → `blank_cutter` → `annealing_furnace` → `blanching_vats` → **`gihon_qud_coin_press`**)! **Strike Sovereign 4 g Gold `qud` `[E]`** (CROSS-ZONE LINK #2!), plus loose **Goldclaw gorget tooth** in scrap tray! |
| IV | `heirs_palace_court` — **Sultan's Heir's Palace: *Chahar-Bagh* Water-Court & Monastic Envoys' Cloister** | `+2.4 m` / open shaded marble arcade & `+11.5 m` *pishtaq* | Sparkling turquoise water-channels reflecting white alabaster arches, shaded date-palms & gilded muqarnas niches | Gentle four-quadrant marble fountains, rustling palm fronds, soft lute, quiet monastic chant | The **Heir's New Sovereign Residence in Gihon!** Four-part cooled *chahar-bagh* garden, **White Lily & Violet Storm Envoys' Tea Pavilion `[E]`**, central **Lotus Cooling Fountain `[E]`**! |
| V | `heirs_diwan_gallery` — **Sultan's Heir's Audience Diwan, Private Study & Overhead Mint Sky-Gallery** | `+2.8 m` & **`+8.8 m`** / `11.0 m` vaulted dome & louvered sky-bridge | Colored moonglass/opal transom shafts across crimson carpets -> dramatic elevated view straight down onto the Royal Mint coin-press! | Hushed silk robes, quill on parchment, muffled muffled rhythmic coin-press beat rising from below | **Imperial Turquoise-and-Gilt Throne Diwan**, **Heir's Dual Desk Study `[E]`** (poetry + debasement ledgers!), and the **`+8.8 m` Sovereign Sky-Gallery Overlook** looking straight into the Mint & Assessors' Hall! |
| VI | `commandant_bastion` — **Commandant's Court (`gh.fc.commandant`), Musketeer Barracks & Curtain Wall-Walk** | `+0.4 m` & **`+7.6 m`** wall-walk | Sharp tropical daylight through arrow-slits & gun-ports; warm oil lamps over the `road.sw-gh` campaign table | Musket lock clicks, marching patrol relief, fluttering crimson Sultanate standards | **60 Hired Northern Musketeers' Armory**, **`road.sw-gh` Goldclaw Interdiction War-Map `[E]`**, and panoramic `+7.6 m` slate curtain wall-walk overlooking Gihon & Lake Qiblai! |
| VII | `golden_tears_hq` — **Golden Tears Intelligence HQ (`gh.fc.tears`) — Cipher Room & Courier Dovecote** | `+0.4 m` & `+4.8 m` / blind-shuttered dark-slate chancellery | Slatted cedar shutters cutting thin amber blades across obsidian cipher desks & red-cord intelligence walls | Scratching cipher wheels, soft cooing from upper courier dovecote, hushed whispers | Authentic dark-slate chancellery (replacing `xa_andean_rich`!), **Cipher Wheel & Goldclaw Evidence Tray (`missing-tooth bronze gorget!`) `[E]`** (CROSS-ZONE LINK #3: unlocks secret subterranean Vault inspection hatch!), and upper **Courier Dovecote**. |
| VIII | `bullion_treasury` — **Subterranean Vaulted Bullion, Opal & Pyx Treasury (`gh.fc.treasury`)** | **`-4.2 m`** / `5.6 m` triple-locked cyclopean slate vault | Dramatic dark vault pierced ONLY by warm oil-brazier pools glinting off stacked gold `qud` ingots & backlit velvet opal trays! | Dead subterranean silence, heavy triple-key iron tumbler clanks, faint coin-chute rattle from Mint above | Towering barred cages of **Strongwall gold bars**, **480 kg/yr Lightwall Fire-Opals**, sealed **`treasury.gihon` Coin Coffers**, and the **Triple-Key Imperial Pyx Chest `[E]`**! |

---

## 4. Step 1 Arithmetic Gates (`audit_plan.py`)

| Check | Target / Formula | Value | Status |
|---|---|---|---|
| Forbidden City Plateau Fit | `fc_box_uv = [255.47, 964.51, 546.92, 1236.32]` (`300 m × 300 m` at `y_rel = +52.0 m`) | `240 m × 230 m` inner compound ringed by `10.5 m` moat (`-3.4 m`) | Exact 1:1 drop into `xa_gihon_mount.gd` |
| Subterranean Vault Drainage | Vault floor `-4.2 m` local = `y_rel +47.8 m` above Lake Qiblai (`-732.68 m` world) | `47.8 m` above lake surface! | Zero water-table risk; solid slate rock |
| Convoy & Wagon Clearances | North & South Fort Gates + Bullion Yard lanes | `>= 4.40 m H × 4.20 m W` clear | Passes armored bullion ox-wagons cleanly |
| Structural Slab Thicknesses | Mint floor over Bullion Treasury (`-4.2→+0.4`), Heir's Sky-Gallery (`+2.4→+8.8`), Wall-Walk (`+0.4→+7.6`) | `0.85 m` vaulted slate over Treasury, `0.50 m` gallery decks | All `>= 0.45 m` |
| Stair Ergonomics (6 stairs) | Treasury triple-lock stair (`4.6 m`, `29` risers @ `15.8 cm`), Heir's Sky-Gallery (`6.0 m`, `38` risers @ `15.8 cm`), Bastion Wall-Walk (`7.2 m`, `45` risers @ `16.0 cm`) | All `<= 16.0 cm` riser, `28–30 cm` tread | Smooth `WalkAudit` & `KMover` routing |
| Compress → Release Ratios | North Barbican Portcullis (`3.0 m`) → Parade/Palace Sky; Vault Airlock (`2.4 m`) → `5.6 m` Gold & Opal Treasury | `2.33×` interior / monumental citadel release | Imperial gravity & suspense |
| GI Bounce Budget | Active `OmniLight3D` per zone pair | `<= 27 / 32` | Clean margin under 32-lamp budget |

---

## 5. Interactive Gadgets, Cross-Zone Linkages & `[E]/[Alt]/[Ctrl]/[I]` Contract

19 bespoke physical-verb gadgets (including ALL 5 wired Mint stations + 3 cross-zone linkages!):
1. **North Barbican Drawbridge & Portcullis Winch (`moat_parade`)** — checks armored bullion-wagon gate-pass & signals `askari` relief.
2. **Parade Ground Musketeer Drill Standard (`moat_parade`)** — inspects the `60` northern musketeers' matchlock & flintlock standards.
3. **Sultan's Fifth Bullion & Opal Scale (`assessors_tribunal` → CROSS-ZONE LINK #1!)** — wired **`gihon_fifth_bullion_scale`**: weighs arriving Strongwall gold bar (`20%` Fifth cut!) & tests a quarterly `qud` sample against the visitor's `4.00 g` Master Weight, ringing the **Pyx Trial Bell** heard across the Palace & Mint!
4. **Mint Magistrate's `PL-07` Sentencing Bench (`assessors_tribunal`)** — reads recent bullion-clipping verdicts condemning fraudsters to Strongwall penal mines (`PL-07`).
5. **Stage 1: Gold Rolling Mill (`royal_mint`, `xau_mint_rolling_mill`)** — flattens cast Strongwall gold bar into uniform `qud`-thickness ribbon!
6. **Stage 2: Coin Blank Cutter (`royal_mint`, `xau_mint_blank_cutter`)** — punches `4.00 g` round gold blanks AND reveals the **loose Goldclaw bronze gorget tooth + `3.7 g` clipped counterfeit blank** tucked in the scrap tray!
7. **Stage 3: Clean-Smelt Annealing Furnace (`royal_mint`, `xau_mint_annealing_furnace`)** — softens gold blanks over clean charcoal (certifying zero mercury amalgamation!).
8. **Stage 4: Citric/Salt Blanching Vats (`royal_mint`, `xau_mint_blanching_vats`)** — brightens annealed blanks to pure sovereign luster.
9. **Stage 5: Sovereign `qud` Coin Press (`royal_mint`, `gihon_qud_coin_press` → CROSS-ZONE LINK #2!)** — strikes a gleaming **`4 g` Gold `qud`** with audible `THUNK-CLINK`, increments `KMoney` sovereign minting ledger, AND sends a bagged batch rattling down the armored under-floor chute straight into the **Bullion Treasury** below!
10. **8% Oil-Licence Dynamo (`royal_mint`, `xa_generator`)** — regulates belt-drive power & bright night arc-lamps feeding the Mint floor.
11. **Heir's *Chahar-Bagh* Lotus Fountain & *Badgir* Sluice (`heirs_palace_court`)** — adjusts marble cooling-channel flow lowering the court's tropical heat.
12. **White Lily & Violet Storm Envoys' Tea Pavilion (`heirs_palace_court`)** — inspects diplomatic letters from Gihon's two daughter monasteries advising the Heir on fair tithe balance.
13. **Heir's Sovereign Diwan Throne & Ceremonial Seal (`heirs_diwan_gallery`)** — inspects the newly moved Heir's imperial standard & Gihon succession charter.
14. **Heir's Private Study Dual Desk (`heirs_diwan_gallery`)** — compares court music-box & poetry scrolls against urgent `qud` purity audits & musketeer muster rolls!
15. **Sovereign Sky-Gallery Louvered Overlook (`heirs_diwan_gallery`)** — looks straight down through gilt louvers onto the clanking Mint coin-press and Fifth Assessors' balance!
16. **Commandant's `road.sw-gh` Goldclaw Campaign Table (`commandant_bastion`)** — tracks **The Goldclaws (`BF-13`, *Ghol-Kalos*)** raid sites and the **Recurrent Interdictor**'s ambush timings.
17. **Golden Tears Cipher Wheel & Evidence Tray (`golden_tears_hq` → CROSS-ZONE LINK #3!)** — matches the loose bronze gorget tooth from the Mint directly onto the **missing-tooth gorget** captured from the Goldclaws, unmasking the Mint insider AND unsealing the private Treasury inspection hatch!
18. **Upper Courier Dovecote Ledger (`golden_tears_hq`)** — reads coded pigeon dispatches from Lightwall, Strongwall, and The Landing!
19. **Subterranean Triple-Key Pyx & Opal Treasury Vault (`bullion_treasury`)** — opens the imperial Pyx trial box beside towering stacks of Strongwall gold ingots and `480 kg/yr` glowing Lightwall opals (`KMoney` treasury audit!).

---

## 6. Seven-Day `KMover` Simulation, Garrison & Imperial Mint Economy

- **Mandatory Real Character Models & Sim Stack Contract:** Every NPC MUST render as a full animated **MakeHuman MPFB2 skeletal figure** via `KratorSimCrowd` (`res://krator/sim_crowd.gd`, `KCharFigure`, `godot/data/characters/pieces/`, `KCharNativeKits`, `godot_native_peoples.json`, `external_sim_driven = true`, `carry_props = true` for bullion & ledger bearers) — **zero static or box mannequins** — driven strictly by **`KMover` + `KTownWalk` at `KGamePace` speeds (`0` catchups)**, `KSimNames`, `KMoney`, `KInventory`, and `[E]`/`[Alt]`/`[Ctrl]`/`[I]`.
- **Population (`76` citizens, 100% verified MPFB2 `KratorSimCrowd` tiers + `KSimNames`):**
  - `16` **Sultan's Heir's Household & Court:** `1` **Sultan's Heir** (`sultan_court` imperial silk/gilt regalia), `6` courtiers, scribes & palace attendants (`sultan_court` / `noble`), `4` palace eunuchs/servants (`peasant`), `3` **White Lily** & `2` **Violet Storm** daughter-monastery envoys (`monk_white` / `monk_violet`).
  - `18` **Royal Mint & Fifth Assessors:** `4` Fifth Assessors & Mint Magistrate (`money_changer` / `sultan_court`), `12` Mint metallurgists, rollers, cutters, annealers & press-strikers (`craft_smith` / `craft_jeweller`), `2` `8%` oil-generator engineers.
  - `24` **Fortress Garrison (`600 askari` + `60 hired_musketeer` represented):** `14` **`askari`** gate/parade/vault guards, `10` **`hired_musketeer`** elite northern riflemen guarding the Heir's Palace, Mint floor & bullion wagons!
  - `18` **Golden Tears HQ & Visiting Bullion Envoys:** `8` **Golden Tears** intelligence clerks & agents (`noble` / dark-cloaked `merchant`), `6` Strongwall & Lightwall bullion/opal wagoners (`twohorns_factor` / `warehouseman`), `4` petitioners & Mint Tribunal defendants.
- **Economy (`KMoney` Sovereign Mint Ledger):** Conserved `qud` accounts (`gihon_imperial_treasury`, `gihon_heirs_privy_purse`, `gihon_mint_operating`, `gihon_musketeer_payroll`, `player_purse`); live `gold_bullion (343 kg/yr) → 4 g qud coins (250/kg)`, `20%` Fifth assessment on gold & Lightwall opals (`480 kg/yr`), and `8%` oil-licence power sink.
- **7-Day Schedule (`Sanḍē`–`Sa'arḍē`):**
  - **Manḍē (1):** **Strongwall Gold & Lightwall Opal Intake (`08:00–13:00`)** — heavily guarded wagons cross North Fort Gate; Fifth Assessors sever the `20%` sovereign cut on `gihon_fifth_bullion_scale`!
  - **Ṭyūsḍē (2):** **Full 5-Stage `qud` Coining Shift (`07:30–17:00`)** — all 5 animated Mint rigs roar under `8%` oil-generator power while the Heir watches from the `+8.8 m` Sky-Gallery!
  - **Vensḍē (3):** **Sultan's Heir's Public Audience & Monastic Council (`10:00–15:00`)** — Heir holds Diwan with Commandant, Golden Tears Director, and White Lily / Violet Storm envoys; afternoon `askari` & musketeer parade drill (`16:00`).
  - **Tarsḍē (4):** **Trial of the Pyx & Mint Magistrate Tribunal (`13:00–16:30`)** — formal `4.00 g` coin-weight audit in Assessors' Hall; bullion-clipper suspect arraigned under threat of Strongwall `PL-07` penal transfer!
  - **Firaiḍē (5):** **`treasury.gihon` Armed Coin-Convoy Dispatch (`07:30–11:00`)** — sealed `qud` coin & Fifth opal chests hoisted out of `-4.2 m` Bullion Vault onto ox-wagons escorted by `hired_musketeer`s bound for The Landing (`48 km` barge run)!
  - **Sa'arḍē (6):** **Evening *Chahar-Bagh* Reception & Night Cipher Shift (`18:00–22:30`)** — lanterns float in the Heir's water-court while Golden Tears agents cross-reference Goldclaw (`BF-13`) pigeon dispatches in the blind-shuttered chancellery!
  - **Sanḍē (0):** Mint furnaces banked, quiet vault inventory, Heir reading alone in the Dual-Desk Study while musketeers keep silent watch on the slate ramparts.

---

## 7. Asset Reuse, Open-World Integration & Verification Gates

- **Reused Canon Assets:** ALL **5 animated Mint `KratorHeroStationRig`s** (`xau_mint_rolling_mill`, `xau_mint_blank_cutter`, `xau_mint_annealing_furnace`, `xau_mint_blanching_vats`, `gihon_qud_coin_press`) + **`gihon_fifth_bullion_scale`**; `xa_generator` (`8%` oil-licence power); `kits/xanadu/` palatial *pishtaq*, *chahar-bagh*, *badgir* towers, *jharokha* galleries & fortress bastions; `godot/data/props/trade/` gold ingot stacks, Lightwall opal/moonglass coffers & musket racks; verified 1K PBR `xanadu` tiers (`sultan_court`, `askari`, `hired_musketeer`, `money_changer`, `craft_smith`, `craft_jeweller`, `twohorns_factor`, `monk_white`, `monk_violet`).
- **Companion Open-World Fixes:**
  1. Fix `godot/gihon.gd` standalone elevation bug (`-1,685 m` -> Lake Qiblai `-780.48 m` + `+52.0 m` terrace).
  2. Replace the `xa_andean_rich` placeholder on **`gh.fc.tears`** in `xa_gihon_mount.gd` with the new blind-shuttered dark-slate **Golden Tears HQ**.
  3. Mount the revamped 8-zone Forbidden City, Royal Mint & Heir's Palace 1:1 onto `fc_box_uv` (`[255.47, 964.51, 546.92, 1236.32]`) inside the `10.5 m` slate moat!
- **Verification Gates (`grand-interiors` Steps 1–12):**
  - `audit_plan.py` (`0` faults; `300×300 m` terrace fit, `-3.4 m` moat bounds, `+47.8 m` vault drainage, wagon clearances, stair ergonomics, `<= 27/32` lamp budget).
  - `gihon_forbidden_plan_test.gd` (`0` faults), `gihon_forbidden_sim_test.gd` (`76/76` MPFB2 outfits/clips, 7.5-day `KMover` 0 catchups, 0 `KMoney` residuals, `4 g` `qud` bullion conservation, `Tarsḍē` Trial of the Pyx & `Firaiḍē` convoy verified), `gihon_forbidden_walk_test.gd` (100% rooms flooded from North Gate to `-4.2 m` Treasury & `+8.8 m` Heir's Sky-Gallery, `leaks=0`, `LookAudit: holes=0, backs=0, insides=0`, all 19 gadgets + 3 cross-zone links PASS), `coplanar.py --min=0.50` (`0` pairs), Forward+ 20-shot suite (including orthographic E–W cut slicing straight across the **Royal Mint -> Bullion Treasury below -> Heir's Sky-Gallery -> *Chahar-Bagh* Palace**!), and fresh Blind Critic PASS (`>= 8.0`, `0 P0`).


---

## 8. Opt-In Role-Flag & Generic-Fallback Dialogue Contract (`core/quest/`)

Per [`spec_core_quest_role_flags.md`](spec_core_quest_role_flags.md), Gihon's Forbidden City, Imperial Mint & Heir's Palace **defaults to generic stranger mode (`flags = {}`)**; ordinary travelers NEVER walk straight into the Heir's private court or mint audit chambers without an opt-in flag registered in `core/quest/role_flags.json` & `core/quest/roles/gihon-forbidden-mint.json`:

| Role / Event Gate (`core/quest/roles/gihon-forbidden-mint.json`) | Required Opt-In Flag(s) | Conferred By | Role-Gated Dialogue / Activity | Default Generic Fallback (`flags = {}`) |
|---|---|---|---|---|
| `gihon.heir_private_audience` | `origin.xanadu_noble` OR `quest.gihon_heir_summons` OR `event.orchard_laureate` | Noble PC origin, royal summons quest, or Orchard laureate deed | Heir's Chamberlain admits PC past the lattice screen for court audience & council eavesdrop | Ceremonial polite dismissal directing commoners to the public Assay Court & bazaar |
| `gihon.mint_bullion_audit` | `quest.gihon_mint_auditor` OR `quest.landing_harbor_manifest` | Mint audit quest or harbor customs dispatch | Master Assayer opens bullion vault ledger, die-striking press trial & silver-purity check | Generic Mint guard warning; public currency-exchange window only |
| `gihon.askari_garrison_dispatch` | `quest.strongbow_messenger` | Strongbow sworn-messenger quest | Garrison officer receives sealed border tally & shares frontier intelligence | Standard outer-gate askari inspection & road greeting |

- **QA & Automated Test Gate:** `gihon_mint_sim_test.gd` MUST pass both **negative** (`flags = {}` -> generic traveler dialogue & Heir's inner screen closed) and **positive** (`--role-flag=quest.gihon_heir_summons` -> Chamberlain grants audience).
