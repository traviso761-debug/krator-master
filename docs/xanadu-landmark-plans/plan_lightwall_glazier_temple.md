# Lightwall Half-Underground Glaziers' Temple & Meeting Hall — Revamp Plan
### *The Count-Wall Hall of the Train That Never Comes* (`godot/lightwall_glazier_temple.tscn`)

A standalone, walkable Godot 4.7.2 rock-cut & cliff-faced grand sanctuary and civic assembly hall carved half-inside **Band 1 of Lightwall's 4-Band Opal Fault Cliff (`slaitwal0001`, Province P6 *Ōpal-Bhālī*, pop `5,000`: `2,500` Glaziers in the Wall + `2,500` Xanadui on the Bench)** — realizing the living architectural synthesis of **Tungang underground rail-union heritage**, **Xanadu Tibetan-Persian surface craft**, and **Oidong History Monk stewardship**, right above the constitutional threshold of **Stair Foot Bazaar Plaza** (*"Sulṭānṭu phiph, mārālṭu poch"* — *"To the Sultan the Fifth; to the Wall the Potch"*!).

> **Cultural Synthesis Axioms (Strictly Enforced Throughout!):**
> 1. **Tungang Underground Core (NOT Dwarves!):** Glaziers stand at **`0.94×` scale** with **zero beards, cropped brow-clearing hair, huge luminous nocturnal eyes, and open-fingertip lapidary gloves** (wearing turbans over opal goggles against *"prism-lung"* silicosis!). Governance is **elected Steward** (faded-orange sash + glass-bead **"shine"**) and **show-of-hands voting counted by shadows** cast by 8 low wax count-lamps onto an **indigo-ruled white Count Wall**! Sacred text is **the Book** (a pre-Cataclysm railway union contract) and the **Timetable of the Train That Never Comes** (*Ṭren qamgonārīḍ* — `-rīḍ` evidential *"so the Book reads"*!).
> 2. **Xanadu Dressed-Salvage Synthesis (Rule of Salvage: Glaziers *dress* salvage — NEVER raw scrap!):** Every cut rail, bronze signal housing, and glass conduit is **whitewashed, gilt-trimmed, or stone-set** inside battered Potala-like lime-whitewashed cliff fronts (`β ≈ 0.07 rad`), **alecap-purple parapet bands (`#5a3a5e`)**, stepped-lozenge **cholet bands** (rose/teal/saffron), **trapezoid Tibetan windows** glazed in glowing sliced-potch **moonglass**, **3- and 5-lobed cusped cedar arches**, *jharokha* balconies, **eight-spoked gilt click-wheels** hung with opal chips & frost-willow silica spicules, Xanadui carpets/bolsters, and steaming brass samovars!
> 3. **Oidong History Monk Thread:** **Order-blue (`#2a4f8a`) gilt-edged enamel Register of the Veins plaques**, crackle-celadon tea ware, edge-runner opal-spoil pigment mill, and Long Watch contemplation alcoves!
> 4. **Strict Lamp Code & Zero English in 3D:** Every subterranean passage obeys the **5-Color Lamp Code** (**Red** = home, **Green** = Line/way, **Amber** = work, **Glow-cap** = deep passages, **Hooded White** = surface/danger). **ZERO English prose in 3D** — strictly Tocharian Xanadui syllabary (`KSign`), Lamp-Code glyphs, and Order-blue vein markers; English exists **ONLY inside the closed pages of the Book** (revealed in `[E]` inspection text!).

---

## 1. Existing Open-World Fit, 4-Band Fault Cliff Geometry & Current Gaps

### 1.1 Exact Lightwall Fault-Cliff Coordinates (`godot/xanadu/xa_lightwall_mount.gd`, `xa_lightwall_town.gd`)
- **Open-World Mount Frame:**
  - **`origin_sphere = [-217592.7, -50414.3]`**, **`rot_rad = 0.0`**, **`datum_m = -112.0 m`**, overlooking the organic **Sinter Lake Cove `xd.laitwal.cove`** (`lake_y_rel = -0.2 m`).
  - Climate: Cool crisp highland **`Cfb`**, **`14–15 °C`**, **`1.35 atm`**, extraordinarily rich geology: **`opal = 235` (`lode:great-potch-line`)**, **`clay = 253`**!
- **Exact 4-Band Glazier Fault Cliff Profile (`xa_lightwall_town.gd`):**
  - Four stepped vertical cliff tiers rising north behind the town:
    - **Band 0:** `z = -278.0`, `y_rel = +16.0 m`
    - **Band 1 (Primary Civic & Temple Terrace!):** **`z = -287.0`**, **`y_rel = +26.2 m`** (`h = 10.2 m`, `setback = 9.0 m`) — directly anchors **`gz-tea-hall` (`x = +16.0`)**, **`gz-register-room` (`x = -12.4`)**, **`gz-stair` (`x = 0.0`)**, and **`gz-wheel-walk` (`x = -31.0`)**!
    - **Band 2:** `z = -296.0`, `y_rel = +36.4 m` (Upper Monks' House & Glazing Kiln Shelf)
    - **Band 3:** `z = -305.0`, `y_rel = +46.6 m` (High Spicule Click-Wheel Ridge & Beacon)
  - Directly below Band 0 spreads the **Stair Foot Bazaar Plaza (`x ∈ [-84, +84], z ∈ [-268, -204]`)**, where the **Stair Foot Fifth Treaty Stele (`Laitwal_StairFootFifthTreatyStele`)** marks the constitutional border between the Sultan's Bench and the Glaziers' Wall!
- **Standalone Scene Anchor:** Local `(0, 0, 0)` = Band 1 Civic Switchback Landing **`(0.0, +26.2, -287.0)`** (`local x ∈ [-54, +54]`, `local z ∈ [-48 (deep inside the Opal Cliff!), +32 (descending stair down to Band 0 & Stair Foot Plaza!)]`, vertical span **`y ∈ [-10.2 m (Stair Foot Plaza) .. +20.4 m (Band 2/3 Click-Wheel Overlook)]`** — carving real walkable chambers directly behind Band 1's cliff face!).

### 1.2 Existing Hero Gap & Unwired Assets Resolved by This Revamp
1. **Solid `GlazierWallRock` Boxes Blocking ALL Rock-Cut Rooms:** Right now `xa_lightwall_town.gd` puts solid `GlazierWallRock` boxes directly behind `tungang.glb` cliff facades — **NOT ONE** rock-cut chamber (`gz-tea-hall`, `gz-register-room`, `gz-monks-house`, `gz-adit`, `gz-vein-gallery`, `gz-dark-adit`) is walkable in Godot! This revamp carves the entire **half-underground 8-zone temple, meeting hall, tea hall, register room, glassworks, and deep potch vein gallery** directly into the stepped fault cliff!
2. **All 6 Animated Glazier Hero Stations Currently Unwired:** Wires ALL SIX authored animated rigs cleanly into their true rooms:
   - `lw_cullet_glassblowing_gloryhole_rig` (Glassworks Furnace Alcove)
   - `lw_potch_moonglass_wet_gangsaw_rig` (Moonglass Sawing Bay)
   - `lw_crystal_opal_lens_lapidary_rig` (Crystal Opal Lens Workshop)
   - `lw_seeing_mirror_silvering_tilt_rig` (Silvered Mirror & Prism Sanctum)
   - `lw_stair_foot_fifth_assay_balance_rig` (Stair Foot Fifth Treaty Threshold!)
   - `lw_ledge_spicule_click_wheel_row_rig` (`gz-wheel-walk` Band 1/2 Cliff Walk!)
   Plus 2 frontier stations (`lightwall_moonglass_kiln`, `lightwall_lapidary_wheel`), 5 trailside setpieces (`Laitwal_NeverComingTrainTimetableShrine`, `Laitwal_StairFootFifthTreatyStele`), and 18 catalog furniture pieces!

---

## 2. The Grand-Interiors Brief (10-Point Architectural Worksheet)

1. **One-Sentence Thesis:**
   > *The Half-Underground Glaziers' Temple & Meeting Hall of Lightwall is a cathedral of borrowed light and measured shadows — battered whitewashed Tibetan cliff-fronts glowing with purple parapets and pearlescent moonglass outside, stepping seamlessly back into acoustically ribbed opal-vein rock where the shadows of raised hands vote on an indigo-ruled wall beneath the Timetable of the Train That Never Comes.*

2. **Idea of Movement (One Line a Child Could Draw):**
   > **Cross the Sultan's Fifth Boundary at the Stair Foot, climb the singing click-wheel cliff ledges through purple-banded whitewash into warm Xanadui samovar-tea, pass into the echoing half-buried Count-Wall Temple where shadows cast votes, and step deep behind the Timetable Shrine into the glow-cap opal veins and wet moonglass saws.** Begin at the **Stair Foot Treaty Threshold (`-10.2 m`)** beside the Fifth Assay Balance & Treaty Stele, climb the switchback **Cliff Stair (`gz-stair`)** flanked by spinning **eight-spoked gilt Click-Wheels (`gz-wheel-walk`)** up to **Band 1 (`0.0 m`)**; step through the cusped timber portal into the sunlit **Glaziers' Tea Hall (`gz-tea-hall`)** (carpets, samovars, moonglass trapezoid windows overlooking Sinter Lake Cove!), cross into the monumental **Half-Underground Count-Wall Temple & Meeting Hall** (cut half-in-cliff, half-projected in battered whitewash with **8 wax count-lamps**, **indigo-ruled Count Wall**, and **Never-Coming Train Timetable Shrine**!), loop east into the **Oidong History Monks' Register of the Veins (`gz-register-room`)** & pigment mill, step west into the roaring **Moonglass & Mirror Glassworks** (all 4 lapidary/glass rigs!), and follow the **Green-and-Glow-Cap Lamp Code** deep back into the silent **Great Potch Vein Gallery & Dark Adit (`-3.6 m` into the cliff heart!)**!

3. **Served & Serving Networks:**
   - **Served (Civic, Liturgical & Diplomatic):** Stair Foot Treaty Plaza, Click-Wheel Cliff Walk, Glaziers' Tea Hall (Xanadui-Glazier social hearth), the **Count-Wall Assembly Temple & Timetable Shrine**, the **Steward's Podium & Book Lectern**, and the **Oidong Monks' Register of the Veins (`gz-register-room`)**.
   - **Serving (Craft, Mining & Acoustic/Optical):** Wet-cut **Moonglass Gangsaw**, **Glassblowing Gloryhole**, **Opal Lapidary & Silvering Tilt-Mirror Workshop**, **Edge-Runner Opal-Spoil Pigment Mill** (grinding waste potch into Order-blue & violet wall washes!), **Great Potch Vein Extraction Adit** (`gz-adit` → `gz-dark-adit`), and **carved rock acoustic click-ribs** & wet **prism-lung dust-settling water troughs**! They visibly cross at the **wet-slurry drainage channel** running from the Moonglass Gangsaw straight beneath the Tea Hall floor out to a carved cliff gargoyle, the **optical moonglass light-wells** piping sunlit mountain daylight deep into the rock-cut Temple, and the **5-Color Lamp Code** junctions!

4. **Three Layers of Time:**
   - **Pre-Cataclysm Tungang Rail-Line Memory:** Dressed-salvage steel tie-plates set flush into polished stone thresholds, a brass station-bell remounted inside a cusped Tibetan wood arch, the **Book** (bound railway-union contract resting on an inlaid celadon lectern), and the **Timetable of the Train That Never Comes** carved in stylized symbolic columns & read as liturgy (*Ṭren qamgonārīḍ*).
   - **Treaty of the Stair Foot Era (*Sulṭānṭu phiph, mārālṭu poch*):** Carved basalt **Stair Foot Fifth Treaty Stele**, the **Oidong Monks' Order-Blue Enamel Register of the Veins**, and the battered Potala-whitewashed Band 1 facades marrying Tungang tunnels to Xanadu's hillside skyline.
   - **Living Lightwall Synthesis Present:** `2,500` Glaziers and `2,500` Xanadui intermingling at the Tea Hall & Stair Foot Bazaar, roaring cullet glassblowing gloryholes, spinning frost-willow silica **click-wheels** chiming in the `14 °C` mountain wind, opal goggles hanging on pegs beside brass samovars, and a contentious **Steward's Count-Wall Vote** over opening a deeper unmapped vein in the Dark Adit!

5. **Visual & Cultural Laws:**
   - **Battered Potala × Acoustic Rock-Cut Law:** Exterior cliff faces wear `β ≈ 0.07 rad` battered lime-whitewash, **alecap-purple (`#5a3a5e`) frieze parapets**, **stepped-lozenge cholet bands** (rose `#b65864`, teal `#2f8482`, saffron `#d89e34`), **trapezoid Tibetan windows with pearlescent moonglass panes**, and **3/5-lobed cusped cedar arches**. Inside, walls transition organically from whitewashed dressed plaster -> carved acoustic **click-ribs** -> raw shimmering **potch-and-opal bedrock**!
   - **Strict Lamp-Code & Spectral Lighting Law:**
     1. **Crisp Mountain `Cfb` Sunlight + Pearlescent Moonglass Glow** along the Band 1 Cliff Walk, Click-Wheels, and Tea Hall trapezoid windows (warm gilded glow at dusk!).
     2. **Focused Warm Amber-Wax Shadow-Casting Light** from the **8 Low Wax Count-Lamps** aimed strictly across the **Count-Wall Assembly Floor** onto the **Indigo-Ruled White Count Wall** (making raised hands cast giant razor-sharp counting shadows!).
     3. **5-Color Subterranean Lamp Code** governing every tunnel & workshop: **Amber** (`craft` gloryhole & wet saws), **Order-Blue & Candlelight** (`gz-register-room`), **Green** (`Line/way` junction beacons), **Bioluminescent Glow-Cap (`#4ce296`)** in the deep silent **Potch Vein Gallery**, and one **Hooded White** caution lantern at the unshored **Dark Adit** face!

6. **One Object Met Three Times (plus Silent Storytelling Devices):**
   - **The Wet-Sawn Pearlescent Moonglass Slab (`Band-1 Potch Core, Marked in Order-Blue`):**
     1. Clamped dripping under the reciprocating copper blades of the **`lw_potch_moonglass_wet_gangsaw_rig`** in the Glassworks, streaming milky silica-slurry safely into the dust-trap trough (preventing *prism-lung*!).
     2. Framed freshly beveled & leaded inside the **trapezoid Tibetan window** of the **Count-Wall Temple**, diffusing harsh `14 °C` mountain glare into cool pearlescent moonlight!
     3. **One flawed slab cracked around an anomalous bright-fire crystal opal** laid quietly on the **Oidong Monks' Register of the Veins** desk beside a wet Order-blue enamel brush — too precious for a window, too uncanny to declare to the Sultan's Fifth assessor without a Steward's vote!
   - **Additional Silent Devices:**
     - **The Shadow-Vote Wall:** Eight low bronze-hooded wax count-lamps stand spaced cleanly across the Count-Wall floor, casting dramatic long silhouettes of raised hands directly onto the crisp indigo horizontal counting lines of the whitewashed south-north Count Wall!
     - **Opal Goggles & Clean Wet Sponges on Pegs:** Every workshop doorway has a pegboard hung with round brass-rimmed opal goggles and damp linen dust-masks beside warning **Hooded White** lanterns — silent lived-in care against *"prism-lung"* silicosis!
     - **Eight-Spoked Gilt Click-Wheels:** Turning gently in the mountain draft along Band 1 (`gz-wheel-walk`), their suspended frost-willow silica spicules and opal chips send soft crystalline clicks drifting down onto Stair Foot Plaza!

7. **Visitor Voice (Who Speaks the `[E]` Notes):**
   > **A Junior Oidong History-Monk Archivist & Glazier-Born Apprentice** walking home from the Stair Foot Bazaar up to Band 1 on **Count-Wall Assembly Eve** to record a newly struck potch seam in the Order-blue Register of the Veins, pay the Sultan's Fifth on a parcel of crystal opals, and cast a shadow-vote on whether the Steward should open the deep **Dark Adit** beyond the last Glow-Cap lantern. Carries in `[I]` bag: a **Brass-Rimmed Opal Goggle Pair**, a **Faded-Orange Apprentice Ribbon (with 2 Glass "Shine" Beads)**, and an **Order-Blue Enamel Vein-Tag**!

---

## 3. Eight-Zone Spatial Sequence, Section Stack & Light Script

| # | Zone | Local Y (m) / Ceiling | Light Idea | Soundscape | One Image & Primary Action |
|---|---|---|---|---|---|
| I | `stair_foot_treaty` — **Stair Foot Bazaar Threshold, Fifth Assay Balance & Cliff Switchback (`gz-stair`)** | `-10.2 m → 0.0 m` / open cliffside stair & cusped market arcade | Bright crisp `14 °C` upland light flashing off Sinter Lake Cove, purple parapet bands & striped market awnings | Bustling Stair Foot bazaar below, crystalline click-wheel chimes above, brass scale clink | **Constitutional Boundary!** Wired **`lw_stair_foot_fifth_assay_balance_rig`** & **`Laitwal_StairFootFifthTreatyStele`**, **Assay the Sultan's Fifth (`20%`) vs Wall's Potch `[E]`**! |
| II | `wheel_walk_terrace` — **Band 1 Cliff Ledge, Gilt Click-Wheel Walk (`gz-wheel-walk`) & Band 2 Balcony** | `0.0 m` & `+10.2 m` / open battered Potala whitewash cliff terrace | Slanted mountain sun glinting through spinning opal-and-spicule click-wheels & stepped-lozenge *cholet* bands! | Rhythmic musical crystalline clicking of 8-spoked gilt wheels turning in the mountain breeze | Wired **`lw_ledge_spicule_click_wheel_row_rig`** along the battered purple-banded cliff edge! **Spin the Great Eight-Spoked Gilt Click-Wheel `[E]`** (CROSS-ZONE LINK #1: chimes echo into the Tea Hall & Temple!). |
| III | `glaziers_tea_hall` — **Glaziers' Tea Hall (`gz-tea-hall`) — Xanadu × Tungang Social Hearth** | `0.0 m` / `6.2 m` cusped cedar-arch hall with trapezoid moonglass windows | Warm golden brass samovar firelight & glowing sliced-potch moonglass panes overlooking Sinter Lake Cove! | Bubbling brass samovars, clinking crackle-celadon cups, warm cross-cultural chatter, muffled click-wheels | **Heart of Cultural Synthesis!** Xanadui carpets & bolsters under Tungang **Red-Lamp** home-lanterns, **Steaming Brass Samovar & Crackle-Celadon Tea Service `[E]`**, Steward's faded-orange sash display! |
| IV | `count_wall_temple` — **Half-Underground Count-Wall Temple, Assembly Floor & Never-Coming Train Shrine** | `0.0 m` / **`10.8 m`** half-built whitewash / half-carved acoustic click-rib vault! | Dramatic pearlescent moonglass skylight shafts + **8 Low Wax Count-Lamps** throwing crisp voting shadows onto the **Indigo-Ruled White Count Wall**! | Resonant rock-cut acoustic click-rib reverb, solemn turning pages of the Book, soft station-bell chime | **THE GRAND HERO SPACE!** Half-protruding Potala facade seamlessly morphing into ribbed rock vault, **Indigo-Ruled Shadow Count Wall**, **`Laitwal_NeverComingTrainTimetableShrine`**, **Light the 8 Count-Lamps & Call Shadow-Vote `[E]`** (CROSS-ZONE LINK #2!), & **Open the Book on Steward's Lectern `[E]`**! |
| V | `register_monks` — **Oidong History Monks' Register of the Veins (`gz-register-room`) & Pigment Mill** | `+0.4 m` / `5.8 m` quiet rock-cut & celadon-tiled archive | Cool serene zenith skylight + warm oil-lamps gleaming on **Order-Blue (`#2a4f8a`) gilt-edged enamel vein plaques**! | Scratching enamel styluses, slow stone edge-runner mill grinding waste potch, peaceful Long Watch hush | Wall-to-wall **Order-Blue Enamel Register of the Veins**, **Edge-Runner Opal-Spoil Pigment Mill `[E]`**, and the **Anomalous Fire-Opal Flawed Moonglass Slab `[E]`**! |
| VI | `moonglass_glassworks` — **Wet Moonglass Gangsaw, Gloryhole Furnace & Opal Lens / Silvering Workshop** | `0.0 m` / `7.2 m` vaulted stone-and-dressed-salvage craft hall (`Amber` Lamp Code!) | Blazing molten orange **Cullet Gloryhole** contrasting against cool wet silica-spray & shimmering silvered mirrors! | Roaring glass furnace, steady wet-saw splash, high-pitched lapidary wheel whirr, glassblower pipes | **4 Wired Animated Glazier Stations Side-by-Side!** (`gloryhole`, `wet_gangsaw`, `lens_lapidary`, `seeing_mirror_silvering_tilt`)! **Run Wet Moonglass Gangsaw & Tilt Seeing-Mirror `[E]`** (CROSS-ZONE LINK #3: reflects mountain sunbeam deep down the adit!), plus **Opal Goggles Pegboard `[E]`**! |
| VII | `potch_vein_gallery` — **Great Potch Vein Gallery (`gz-vein-gallery`) & Dressed-Salvage Rail Adit (`gz-adit`)** | `-1.8 m` / `4.6 m` acoustic click-ribbed tunnel (`Green` + `Glow-Cap` Lamp Code!) | Magical **Green** way-lamps transitioning into bioluminescent **Glow-Cap (`#4ce296`)** fungal lanterns glistening off raw opal veins! | Dripping mineral water, soft echoes off carved click-ribs, boots on dressed stone-set rail ties | Dressed-salvage railway tie thresholds set cleanly in carved basalt, raw shimmering **Great Potch Line (`opal = 235`)** seam glittering in the walls, **Lamp-Code Junction Switch `[E]`**! |
| VIII | `dark_adit_face` — **Backstage: The Unshored Dark Adit (`gz-dark-adit`) & Steward's Silent Vigil Alcove** | **`-3.6 m`** / `3.4 m` raw living opal-seam heading (`Hooded White` Caution!) | Total mountain dark broken ONLY by **one Hooded White danger lantern** revealing a giant pulsing rainbow fire-opal pocket & ancient buried pre-Cataclysm signal rail! | Tense rock creaks, muffled click-wheel chime far overhead, slow mineral drip | The exact vein the Count-Wall is voting on tonight! **Unshutter the Hooded White Danger Lantern `[E]`** revealing the buried ancient rail-signal head set untouched inside pure opal potch! |

---

## 4. Step 1 Arithmetic Gates (`audit_plan.py`)

| Check | Target / Formula | Value | Status |
|---|---|---|---|
| Band 1 Fault-Cliff Fit | Anchored on `z = -287.0, y_rel = +26.2 m` (`gz-tea-hall` `+16`, `gz-register-room` `-12.4`, `gz-stair` `0`, `gz-wheel-walk` `-31`) | `108 m E–W × 80 m N–S` spanning Stair Foot (`-10.2 m`) -> Band 1 (`0.0 m`) -> Band 2 Overlook (`+10.2 m`) | Exact 1:1 drop into `xa_lightwall_town.gd` |
| Half-Underground Seam Alignment | Exterior battered Potala walls (`β ≈ 0.07 rad`) meet carved cliff bedrock cleanly with zero gaps | `1.2 m` overlap collar into cliff mesh (`LookAudit holes=0`) | Seamless half-in-cliff / half-built transition |
| `0.94×` Glazier + `1.0×` Xanadu Scale | All civic doors & adits (`>= 2.35 m H × 1.65 m W`) comfortably clear both `0.94×` Glaziers and `1.0×` Xanadui visitors | `2.45 m–3.60 m` cusped arches & adits | Zero cramped collisions |
| Structural Slab & Cliff Rock Cover | Band 2 ledge over Temple/Glassworks (`+10.2 m` above `0.0 m`), Band 1 over Dark Adit (`-3.6 m`) | `>= 1.6 m` solid rock overburden (`>= 0.50 m` built decks) | Authentic excavated geological mass |
| Stair Ergonomics (5 stairs) | Stair Foot→Band 1 switchback (`10.2 m`, `64` risers @ `15.9 cm` w/ 4 landings), Band 1→Band 2 (`10.2 m`, `64` risers), Temple→Vein Gallery (`1.8 m`, `12` risers), Gallery→Dark Adit (`1.8 m`, `12` risers) | All `<= 16.0 cm` riser, `28–30 cm` tread | Smooth `WalkAudit` & `KMover` routing |
| Compress → Release Ratios | Cliff Switchback Portal (`2.6 m`) → Count-Wall Temple (`10.8 m` acoustic vault); `gz-adit` (`2.8 m`) → Great Potch Vein Gallery (`5.4 m`) | **`4.15×`** primary temple release | Unforgettable architectural awe |
| GI Bounce Budget | Active `OmniLight3D` per zone pair (8 Count-Lamps share 2 low directional/spot shadow-casters + emissive wax cones!) | `<= 26 / 32` | Crisp voting shadows within 32-lamp budget |

---

## 5. Interactive Gadgets, Cross-Zone Linkages & `[E]/[Alt]/[Ctrl]/[I]` Contract

19 bespoke physical-verb gadgets (including ALL 6 wired animated Glazier stations + 3 live cross-zone linkages!):
1. **Stair Foot Fifth Assay Balance (`stair_foot_treaty`, `lw_stair_foot_fifth_assay_balance_rig`)** — weighs crystal opals vs potch to certify the constitutional Fifth (*Sulṭānṭu phiph, mārālṭu poch*)!
2. **Stair Foot Fifth Treaty Stele (`stair_foot_treaty`, `Laitwal_StairFootFifthTreatyStele`)** — reads the bilingual-symbolic treaty pact between the Sultanate and the Elected Stewards of the Wall.
3. **Eight-Spoked Gilt Click-Wheel Row (`wheel_walk_terrace`, `lw_ledge_spicule_click_wheel_row_rig` → CROSS-ZONE LINK #1!)** — spins the wind-vane clutch releasing a cascading crystalline chime heard inside BOTH the Tea Hall & Count-Wall Temple!
4. **Band-2 Sinter Lake Cove Overlook Bench (`wheel_walk_terrace`)** — frames panoramic views across Sinter Lake Cove (`xd.laitwal.cove`) & Stair Foot Bazaar.
5. **Glaziers' Tea Hall Brass Samovar (`glaziers_tea_hall`)** — pours spiced highland tea into crackle-celadon cups beside Xanadui carpets & **Red** home-lamps (`KMoney` tea/ware exchange!).
6. **Steward's Faded-Orange Sash & Glass "Shine" Display (`glaziers_tea_hall`)** — inspects the elected Steward's non-hereditary sash hung with hand-blown glass "shine" beads earned by past assembly service.
7. **The Eight Low Wax Count-Lamps (`count_wall_temple` → CROSS-ZONE LINK #2!)** — `[E]` ignites all 8 low floor count-lamps & dims the upper moonglass shutters, throwing razor-sharp voting shadows across the **Indigo-Ruled White Count Wall** AND summoning Glazier voters from the Tea Hall & Workshops!
8. **The Book on the Steward's Inlaid Lectern (`count_wall_temple`)** — `[E]` opens the weathered pre-Cataclysm railway-union contract (the **ONLY** place English text appears — strictly inside the modal reading of the closed Book's pages!).
9. **Timetable of the Train That Never Comes (`count_wall_temple`, `Laitwal_NeverComingTrainTimetableShrine`)** — `[E]` strikes the dressed-salvage bronze station-bell beneath the symbolic timetable columns (*"Ṭren qamgonārīḍ — so the Book reads!"*).
10. **Order-Blue Register of the Veins Wall (`register_monks`)** — inspects dozens of `#2a4f8a` gilt-edged enamel vein plaques logged over centuries by Oidong History Monks.
11. **Edge-Runner Opal-Spoil Pigment Mill (`register_monks`)** — turns the heavy stone wheel grinding waste potch into luminous Order-blue & alecap-purple mineral pigment!
12. **Anomalous Fire-Opal Flawed Moonglass Slab (`register_monks`)** — inspects the uncut fire-opal locked inside a cracked potch window pane beside wet enamel brushes.
13. **Cullet Glassblowing Gloryhole (`moonglass_glassworks`, `lw_cullet_glassblowing_gloryhole_rig`)** — stokes the blazing glass furnace & watches a glowing moonglass gather rotate on the blowpipe!
14. **Wet Moonglass Gangsaw (`moonglass_glassworks`, `lw_potch_moonglass_wet_gangsaw_rig`)** — runs wet copper saw-blades slicing translucent potch sheets while flushing silica dust safely down the wet drain (preventing *prism-lung*!).
15. **Crystal Opal Lens Lapidary (`moonglass_glassworks`, `lw_crystal_opal_lens_lapidary_rig`)** — polishes a fire-opal optical lens using open-fingertip gloves & wet pumice (`KMoney` craft trade!).
16. **Silvered Seeing-Mirror Tilt Rig (`moonglass_glassworks`, `lw_seeing_mirror_silvering_tilt_rig` → CROSS-ZONE LINK #3!)** — tilts the grand freshly silvered glass mirror, bouncing a shimmering shaft of Band-1 mountain sunlight straight down the **Green-Lamp Adit** into the **Great Potch Vein Gallery**!
17. **Opal Goggles & Wet Dust-Mask Pegboard (`moonglass_glassworks`)** — inspects prism-lung safety rules & damp linen respirators beside the workshop arch.
18. **Lamp-Code Five-Color Junction Rack (`potch_vein_gallery`)** — switches between **Green** (Line/way), **Amber** (work), and **Glow-Cap** (deep vein) passage lanterns along the dressed-salvage tie-plate floor.
19. **Hooded White Danger Lantern & Buried Signal Rail (`dark_adit_face`)** — unshutters the **Hooded White** caution lamp at the raw face of `gz-dark-adit`, illuminating an untouched pre-Cataclysm signal rail protruding from a pulsing vein of virgin fire-opal!

---

## 6. Seven-Day `KMover` Simulation, `0.94×` Glazier Cast & Wall Economy

- **Mandatory Real Character Models & Sim Stack Contract:** Every NPC MUST render as a full animated **MakeHuman MPFB2 skeletal figure** via `KratorSimCrowd` (`res://krator/sim_crowd.gd`, `KCharFigure`, `godot/data/characters/pieces/`, `KCharNativeKits`, `godot_native_peoples.json`, `external_sim_driven = true`, `carry_props = true` for opal parcels & tea trays, preserving symmetric `0.94×` Glazier scale vs `1.0×` Xanadui/Oidong visitors) — **zero static or box mannequins** — driven strictly by **`KMover` + `KTownWalk` at `KGamePace` speeds (`0` catchups)**, `KSimNames`, `KMoney`, `KInventory`, and `[E]`/`[Alt]`/`[Ctrl]`/`[I]`.
- **Population (`66` citizens, 100% verified MPFB2 `KratorSimCrowd` tiers + `KSimNames`):**
  - `38` **Glaziers of the Wall (`people: "glaziers"`, symmetric `0.94×` scale, zero beards, cropped hair, huge nocturnal eyes, open-fingertip gloves, turbans over opal goggles!):**
    - `1` **Elected Steward** (faded-orange sash + glass-bead "shine"), `6` Senior Glassblowers & Moonglass Sawyers, `6` Crystal Opal Lens & Mirror Lapidaries, `10` Potch-Line Vein Miners, `8` Tea-Hall Hosts, Click-Wheel Tenders & Families, `7` Assembly Delegates.
  - `10` **Oidong History Monks (`monk_oidong` / Order-blue `#2a4f8a` robes):** `4` Vein-Register Archivists, `3` Pigment-Mill Brothers, `3` Long-Watch Contemplatives taking tea with Glaziers & Xanadui alike.
  - `18` **Xanadui of the Bench (`people: "xanadu"`, `1.0×` scale!):** `4` Sultan's Fifth Assessors at the Stair Foot Balance (`sultan_court` / `money_changer`), `6` Stair Foot Bazaar merchants & moonglass buyers (`merchant` / `twohorns_factor`), `4` Gihon opal-barge agents (`warehouseman`), `4` curious surface visitors sharing samovar tea in `gz-tea-hall`!
- **Economy (`KMoney` Treaty Economy):** Conserved `qud` accounts (`lightwall_wall_common_purse`, `lightwall_fifth_assessor_chest`, `lightwall_glassworks_till`, `oidong_register_endowment`, `player_purse`); live **`potch_raw → sliced_moonglass_panes`**, **`crystal_opal → optical_lenses`**, **`opal_spoil → order_blue_pigment`**, and constitutional `20%` Fifth assessment strictly at Stair Foot Plaza!
- **7-Day Schedule (`Sanḍē`–`Sa'arḍē`):**
  - **Manḍē (1):** **Wet Moonglass Sawing & Gloryhole Firing (`08:00–16:00`)** — all 4 Glassworks rigs run full rhythm; wet slurry rushes under the Tea Hall floor.
  - **Ṭyūsḍē (2):** **Stair Foot Fifth Assay & Bazaar Day (`09:00–15:00`)** — Glaziers bring crystal-opal parcels down `gz-stair` to the **Fifth Assay Balance** while Xanadui merchants trade for moonglass panes & tea!
  - **Vensḍē (3):** **Oidong Monks' Vein-Register Audit & Pigment Grinding (`10:00–16:00`)** — Order-blue enamel plaques hung freshly in `gz-register-room`; monks inspect the flawed fire-opal slab.
  - **Tarsḍē (4):** **Click-Wheel Maintenance & Deep Vein Survey (`08:30–14:30`)** — Glaziers oil the eight-spoked gilt wheels along Band 1/2 (`gz-wheel-walk`) while miners check the **Hooded White** shoring in `gz-dark-adit`.
  - **Firaiḍē (5):** **Reading of the Timetable Liturgy (`17:30–19:30`)** — at dusk, moonglass trapezoid windows glow pearlescent over Sinter Lake Cove as the Steward reads the **Timetable of the Train That Never Comes** (*Ṭren qamgonārīḍ*) beneath the bronze station-bell!
  - **Sa'arḍē (6 — THE SHADOW-VOTE ASSEMBLY!):** **Count-Wall Assembly (`18:30–21:30`)** — the 8 low wax count-lamps ignite, darkening the hall as `30+` Glaziers raise open-fingered hands casting giant countable shadows onto the **Indigo-Ruled White Count Wall** to decide the fate of the Dark Adit vein!
  - **Sanḍē (0):** Shared **Xanadu × Glazier Samovar Tea Morning (`09:00–13:00`)** in `gz-tea-hall` — surface traders, Oidong monks, and underground cutters sharing crackle-celadon tea cups under Red home-lamps!

---

## 7. Asset Reuse, Open-World Integration & Verification Gates

- **Reused Canon Assets:** ALL **6 animated Glazier hero rigs** (`lw_cullet_glassblowing_gloryhole_rig`, `lw_potch_moonglass_wet_gangsaw_rig`, `lw_crystal_opal_lens_lapidary_rig`, `lw_seeing_mirror_silvering_tilt_rig`, `lw_stair_foot_fifth_assay_balance_rig`, `lw_ledge_spicule_click_wheel_row_rig`); 2 frontier stations (`lightwall_moonglass_kiln`, `lightwall_lapidary_wheel`); 5 trailside setpieces (`Laitwal_NeverComingTrainTimetableShrine`, `Laitwal_StairFootFifthTreatyStele`); 18 Lightwall catalog furniture pieces; Xanadu *cholet* bands, alecap-purple parapets (`#5a3a5e`), trapezoid moonglass windows, cusped arches & samovars; Oidong Order-blue (`#2a4f8a`) enamel tiles & crackle-celadon ware; 10 symmetric `0.94×` **`glaziers`** 1K PBR tiers + `xanadu` & `monk_oidong` tiers!
- **Companion Open-World Fix (The Hero Gap!):** Carve out the solid `GlazierWallRock` boxes behind Band 1 (`z = -287, y = +26.2`) in `xa_lightwall_town.gd` and drop this 8-zone half-underground precinct straight in, making `gz-tea-hall`, `gz-register-room`, `gz-stair`, `gz-wheel-walk`, `gz-adit`, `gz-vein-gallery`, and `gz-dark-adit` genuinely walkable for the first time in Godot!
- **Verification Gates (`grand-interiors` Steps 1–12):**
  - `audit_plan.py` (`0` faults; Band 1 `z=-287, y=+26.2` cliff alignment, `1.6 m` rock overburden, `0.94×`/`1.0×` dual clearances, stair ergonomics, `<= 26/32` lamp budget, **strict Zero-English-in-3D check**).
  - `lightwall_temple_plan_test.gd` (`0` faults), `lightwall_temple_sim_test.gd` (`66/66` MPFB2 outfits/clips including `0.94×` symmetric `glaziers` tiers, 7.5-day `KMover` 0 catchups, 0 `KMoney` residuals, `Firaiḍē` Timetable Liturgy & `Sa'arḍē` Shadow-Vote Assembly verified), `lightwall_temple_walk_test.gd` (100% rooms flooded from Stair Foot `-10.2 m` up to Band 2 `+10.2 m` & back into Dark Adit `-3.6 m`, `leaks=0`, `LookAudit: holes=0, backs=0, insides=0`, all 19 gadgets + 3 cross-zone links PASS), `coplanar.py --min=0.50` (`0` pairs), Forward+ 20-shot suite (including live **Shadow-Vote Count Wall** shot, glowing dusk moonglass trapezoid windows, 5-Color Lamp Code progression, AND an **orthographic N–S cliff-slice section** cutting cleanly from Stair Foot Bazaar -> Band 1 Potala facade -> Half-Underground Count-Wall Temple -> Deep Glow-Cap Potch Vein & Dark Adit!), and fresh Blind Critic PASS (`>= 8.0`, `0 P0`).


---

## 8. Opt-In Role-Flag & Generic-Fallback Dialogue Contract (`core/quest/`)

Per [`spec_core_quest_role_flags.md`](spec_core_quest_role_flags.md), the Lightwall Glazier Temple **defaults to generic stranger mode (`flags = {}`)**; syncretic Tungang-Xanadu inner-hall liturgy and master-kiln rites trigger **only** when the player holds a registered flag in `core/quest/role_flags.json` & `core/quest/roles/lightwall-glazier-temple.json`:

| Role / Event Gate (`core/quest/roles/lightwall-glazier-temple.json`) | Required Opt-In Flag(s) | Conferred By | Role-Gated Dialogue / Activity | Default Generic Fallback (`flags = {}`) |
|---|---|---|---|---|
| `lightwall.syncretic_council_floor` | `origin.glazier_apprentice` OR `quest.lightwall_kiln_envoy` | Glazier PC origin or Tungang/Xanadu envoy quest | Invitation to address the half-underground Glazier meeting hall & cast a prism-vote token | Hospitable public tea-court greeting; visitor watches council quietly from upper balcony |
| `lightwall.prism_lens_apprenticeship` | `origin.glazier_apprentice` OR `event.lightwall_anneal_mastery` | Glazier origin or completing public kiln-annealing trial | Secret cobalt/celadon melt recipes & optical-prism calibration activity | Generic artisan chatter & public stained-glass souvenir stalls |
| `lightwall.fault_rift_watch` | `quest.lightwall_border_scout` OR `quest.strongbow_messenger` | Border watch quest or Strongbow dispatch | Fault-scarp lookout briefing on eastern approaches & glass-mirror heliograph code | Ordinary wind-and-weather remark from temple watchmen |

- **QA & Automated Test Gate:** `lightwall_temple_sim_test.gd` MUST assert both **negative** (`flags = {}` -> generic visitor dialogue & balcony-only council view) and **positive** (`--role-flag=origin.glazier_apprentice` -> inner council voice & lens rite unlocked).
