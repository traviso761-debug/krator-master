# Wibhar / Thrāis-Wībh Silk Weaver & Clothier's Guildhall — Architectural & Interactive Master Plan
**"The House of the Thrice-Woven Circle" (*Dār-e Thrāis-Wībh*, `godot/wibhar_silk_guildhall.tscn`)**

> **Quality Bar:** Fulcrum Sanctum / Black Monastery AAA benchmark (`grand-interiors` Steps 1–12: plan-as-data `0` faults, `WalkAudit` 100% rooms & `leaks=0`, `LookAudit: holes=0, backs=0, insides=0`, `coplanar.py --min=0.50` = `0`, 3-tier lighting contrast, 19 interactive physical-verb gadgets + 3 cross-zone linkages, **8 brand-new unique equippable MPFB2 silk garments** with live visual player redress, real MakeHuman MPFB2 `KratorSimCrowd` + `KMover` 7-day simulation, and Fresh Blind Critic PASS `>= 8.0` on all axes with `0` P0 blockers).

---

## 1. Canon Grounding, Open-World Anchor & Silk-Brocade Supply Chain

- **Site & Canon Identity:** **Thrāis-Wībh** (formerly **Wībhar** / Weaver in `settlements/xanadu-lake/weaver/PLAN.md`; Coleridge: *"Weave a circle round him thrice"*). Table ID `xl.weaver`, Sim ID `lk.weaver`, Tune ID `xan.lake.weaver`, Site ID `sxanlkweaver01`, Key `weaver`. Province `P1` (`Lēk-Shor`), `21.9 km` east of **Erehwon** (`s57bkv9741`), call 2 of 7 on `round.south-east` (between `Sanles-Sī` and `Insens-Bēring` saffron town `10.6 km` E!). Population **`2,500`** — **"the busiest of the small towns, all clatter"**, patterned on Lake Atitlán's San Juan La Laguna weaver co-ops, hosting **1 of the 7 lake market-week days** (`PROPOSAL-XANADU.md:192`)!
- **Exact Open-World Coordinates:**
  - **Scale model `5.1` px:** `[851.8, 1509.76]` · **`1:1` sphere `(x, z)`:** `[-216400.0, -60480.0]`
  - **`1:20` drawn `origin_sphere` (`world_map.py`):** **`[-235373.43, -64721.07]`** (`+2,627 m` E of Erehwon!) · **`datum_m`:** **`-520.0 m`** (Lake Erehwon, `shore = "shelf"`, steep `10.9%` canyon-hugging terrace — already walk-tested in `xs_lake_weaver_walk_test.gd`!).
  - **Lake-town mount (`godot/data/xanadu-lake/towns.json`):** `rot = -2.80998 rad`, `centre = [0.0, -40.4]`, `bearing_deg = 341°`. Replaces & unifies the lower waterfront `xa_dye_works` (`weaver:2` at `-39, 6.1, 12.1`), `xa_warehouse` silk store (`weaver:4..5`), and first terraced `xa_loom_house` (`weaver:12`) into a soaring terraced **`96 × 100 m` Guildhall, Dye-Court & Couture House** climbing the canyon shelf!
- **Climate & Exact Canon Supply Chain (`xan-tune.js:365,371-375,866-867`):**
  - **Climate:** Warm humid `Cfa` (`tm = +28 °C`, rain `1,474.5 mm/yr`, **`1.707 atm`**).
  - **Exact Brocade Formula (`T.chain.weave`):** **`1.2 kg raw silk` (reeled at `Phlōting-Hēr`/Malbari `16 t/yr` + provincial Vale silk `53 t/yr`) + `0.002 kg (2 g) spun gold thread` (`10%` dedicated gold cut from `road.er-qb`!) → `1.0 kg Xanadui Gold Brocade`** (`110 crew-hours` per bolt; `300` weavers town-wide across 10 loom houses!). Exported to **Yuni (`gate.yuni`)**, **Dalab's Great Caravan (`gate.dalab`)**, and the **Pleasure Dome**!
  - **Dyes:** Local silk dyeing in indigo, madder crimson, nearby **Insens-Bēring Vale saffron**, agate-wood maroon, and rumoured deep violet traded across the lake from **Dalsimar (`lk.dyer`)**!
- **Canon Tensions Woven Into Gameplay (`weaver/PLAN.md:109-111`):**
  1. **Idle Looms (Silkworm Blight):** A Malbari silkworm blight cut raw silk arrivals in half; piece-rate weavers sit anxious beside silent drawlooms waiting on the next barge!
  2. **Stained Shallows:** Runoff from the shorefront indigo & madder dye-cauldrons stains the south-shore fishing water (provoking fishers arriving from `Sanles-Sī`!).
  3. **Brocade on Chits (`QUEST-HOOKS.md:21`):** The Valide (Sultan's mother) demands forty yards of gold-shot Pleasure-Dome brocade hangings while the Treasury pays strictly in parchment IOUs — linking directly to Erehwon's Vizier's Ledger crisis!

---

## 2. Unique Equippable Wibhar Silk Clothes (Real MPFB2 Live Redress!)

Per `KCharNativeKits` (`godot/krator/character/kchar_native_kits.gd`), `KItems` (`godot/krator/items/kitems.gd`), and `KInventory.apply_to(fig.record)` (`kparty_member.gd:316-322`), Wibhar's Clothier's Guildhall introduces **8 brand-new, one-of-a-kind equippable MPFB2 silk & gold-brocade garments** (authored in M+F 1K PBR via `godot/tools/godot_native_garments/wibhar_couture_native.py` → `kit_godot_native.json` + `KItems.register()`, immediately redressing the player's live `KCharFigure` & party companions on equip, AND visually displayed on wooden tailors' forms inside the **Couture Showroom**!):

| # | Item ID (`M` & `F` variants) | Slot | Dye / Weave Identity | Price (`qud`) | In-World Mechanical / Social Perk |
|---|---|---|---|---|---|
| 1 | `wib_{m,f}_thrice_circle_caftan` | `torso` | **Midnight-Indigo & `0.8%` Spun-Gold Brocade Caftan** woven with triple concentric *Thrice-Circle* motifs | `420 qud` | High-court prestige (`+15` persuasion w/ Viziers, Magnates & Pleasure Dome stewards) |
| 2 | `wib_{m,f}_saffron_lotus_jama` | `torso` | **Insens-Bēring Saffron & Lotus-Teal Silk *Jama*** with pleated lake-breeze skirt | `280 qud` | Cooling tropical/subtropical comfort (`+12` heat resistance in `Cfa`/`Af` zones!) |
| 3 | `wib_{m,f}_madder_damsel_cape` | `back` | **Madder-Crimson & Gilt-Fringed Flowing Silk Mantle** (live `SpringBoneSimulator3D` / cloth drape!) | `310 qud` | Dramatic fluttering silhouette; revered by Decree pilgrims & poets (`+10` renown) |
| 4 | `wib_{m,f}_agate_shuttle_coat` | `torso` | **Agate-Wood Maroon Master-Clothier's Atelier Coat** with embroidered brass-scissor pocket loops | `240 qud` | Artisan guild discount (`-10%` craft & cloth prices across lake towns!) |
| 5 | `wib_{m,f}_cloud_silk_shalwar` | `legs` | **Gossamer Turquoise-Mist Woven Silk *Shalwar* Trousers** (featherlight `0.18 kg`!) | `160 qud` | Lightweight movement (`+5%` `KMover`/walker stamina efficiency) |
| 6 | `wib_{m,f}_brocade_crest_turban` | `head` | **Gold-Shot Indigo & Crimson Brocade *Taj* Turban** pinned with a tiny bronze shuttle brooch | `195 qud` | Unlocks VIP upstairs entry to **Master Clothiers' Patron Balcony** & aristocratic salons |
| 7 | `wib_{m,f}_indigo_silk_gloves` | `gloves` | **Dyed-Indigo Split-Finger Silk Lacemaking & Gold-Thread Gloves** (`0.08 kg`) | `110 qud` | Fine-work dexterity bonus on looms, quern, & delicate artifact gadgets |
| 8 | `wib_{m,f}_velvet_gilt_slippers` | `feet` | **Quilted Madder-Silk & Gold-Thread Court Slippers** (`0.22 kg`) | `135 qud` | Near-silent footstep acoustics inside monasteries, retreats & noble palaces! |

*(Plus players can **custom-dye** any plain white Wibhar silk tunic at the Guildhall's **Indigo / Madder / Saffron / Secret Violet** dye cauldrons for `35 qud`!)*

---

## 3. Ten-Point `grand-interiors` Architectural Worksheet

1. **Tectonic Law:** **Stepped Canyon-Terrace Clerestory Loom Halls × Open Waterfront Dyeing Loggia!** Because `Thrāis-Wībh` climbs a steep `10.9%` lakeside shelf, the Guildhall steps dramatically across **4 vertical terraces (`0.0 m → +3.2 m → +6.8 m → +10.4 m`)**: heavy wet-stone dye cisterns anchor the shore, bright **north-lit sawtooth clerestory bays** crown the towering **Great Drawloom Nave (`h = 9.4 m`)** so weavers inspect razor-fine gold threads in shadowless daylight, and fluttering **4-meter dyed-silk bolt curtains** hang like living stained glass between dark cedar roof trusses!
2. **Scale & Guild Hierarchy:**
   - **Shorefront Dye-Court (`y = 0.0 m`):** Steaming copper cauldrons (`xg_dye_vat_rig`), stone settling troughs, dripping rainbow-skein drying gallows overlooking Lake Erehwon.
   - **Great Drawloom Nave (`y = +3.2 m`, `h = 9.4 m`):** Monumental `36 × 16 m` timber-trussed cathedral of clattering **drawlooms (`xg_drawloom_rig`)** and **gold-thread winding frames (`xanadu_guild_gold_thread_winding_frame`)** — half flying in rhythmic thunder, half draped silent under dust-cloths from the Malbari blight!
   - **Master Clothiers' Couture Showroom & Fitting Rotunda (`y = +6.8 m`):** Opulent hushed mirrored fitting gallery draped with *suzani* hangings, silk colour-chart racks (`xanadu_common_colour_chart_rack`), 8 illuminated wooden tailors' forms displaying the **8 unique equippable Wibhar silk garments**, and a carved cedar **Fitting Mirror** where the player immediately inspects their own redressed MPFB2 character in 3rd-person orbit!
3. **Three-Tier Lighting Script:**
   - **Tier 1 (Lakefront Dye-Court & Drying Gallows):** Blazing `Cfa` sunlight (`2.6×`) glowing *through* translucent hanging bolts of crimson, saffron, turquoise, and indigo silk (casting jewel-toned colored shadows across the wet flagstones!).
   - **Tier 2 (Great Drawloom Nave & Couture Showroom):** Crisp **north-clerestory daylight beams** (`sky = 0.34`) illuminating flying shuttles and glittering `0.8%` gold-leaf weft threads, transitioning into warm amber oil-lamps and polished speculum-mirror sheen inside the **Fitting Rotunda**!
   - **Tier 3 (Gold-Thread Strongroom & Secret Dye-Drain Vault, `y = -2.4 m`):** Locked basalt basement (`sky = 0.0`) lit by focused brass assay lamps over locked **`xau_gold_thread_spool_case`** coffers AND a dimly lit stone runoff sluice stained dark purple-blue draining into Lake Erehwon!
4. **Acoustic Envelope:** Continuous hypnotic wooden *clack-thump-whir* of 10 active drawlooms (the town's canonical *"all clatter"*!), rhythmic sizzling steam from the shorefront dye vats, snip-snip of brass tailor's shears in the cutting loft, quiet rustle of silk bolts unfolding, and heated guild-council murmurs over Treasury IOU chits!
5. **Material Palette:** Bright limewashed canyon stone (`geometric-weave` painted stucco frieze!), dark wet karst limestone around dye pits, polished cedar drawloom timber, vivid saturated raw silk & brocade fabrics (indigo `#1d3666`, madder `#9a2428`, saffron `#e2a422`, turquoise `#227a78`, agate maroon `#5e232a`), hammered copper dye cauldrons, gleaming `24k` spun gold membrane spools, and silvered speculum fitting mirrors.
6. **Master Sightlines (4 Hero Vistas):**
   - *Sightline A (Shorefront Silk-Curtain Approach):* Looking up from the stone quay past steaming indigo/madder cauldrons and rows of glowing translucent silk banners strung between terraced whitewashed walls up to the clerestory Guildhall!
   - *Sightline B (The Great Drawloom Cathedral):* Entering at `+3.2 m` straight down a `36 m` nave of synchronized wooden drawlooms (`xg_drawloom_rig`), overhead hanging jacquard draw-cords, and shafts of north light catching spun-gold weft!
   - *Sightline C (Couture Showroom & Live Fitting Mirror, `+6.8 m`):* Semicircular cedar-and-velvet showroom displaying ALL **8 unique equippable Wibhar silk garments** on carved mannequins beneath gilt lanterns, centered on the tall silvered **Live Character Fitting Mirror**!
   - *Sightline D (Patron's Balcony & Gold-Weft Vault):* Overlooking the entire clattering loom floor from `+10.4 m` while inspecting the `road.er-qb` **10% Gold-Thread Tally Scales** and stacked Treasury IOU chits!
7. **Compression & Release Rhythm:** Open sunlit Quay & Dye-Court → damp stone **Dye-Sluice Underpass (`2.5 m` H)** → soaring **`9.4 m` Great Drawloom Cathedral** → narrow carved stair up into the velvety hushed **Couture Fitting Rotunda (`+6.8 m`)** → open lake-panorama **Guildmasters' Veranda (`+10.4 m`)** → heavy iron door down into the **Gold-Thread Strongroom & Runoff Sluice (`-2.4 m`)**.
8. **Zero-Dead-End Circulation:** Terraced switchback outdoor steps + indoor Guildhall gallery stairs form continuous vertical loops connecting Quay/Dye-Court ↔ Loom Nave ↔ Couture Showroom ↔ Guild Council Balcony, plus rear service stair linking the Gold-Thread Vault directly to the `road.er-qb` receiving dock!
9. **Strict Zero-English-in-3D Compliance:** ZERO English text in 3D; silk colour-chart racks use dyed thread-swatch cards with Xanadu numeric dye-bath indices (`01..16`), and loom tallies use wooden notched weaving-sticks.
10. **Signature Interactive / Mechanical Hooks:**
    - **Live Equippable Silk Couture Fitting Mirror (`couture_showroom`):** Browse any of the **8 unique Wibhar silk garments** on their physical stands (`[E]`), preview or purchase via `KMoney`, equip straight into `KInventory.worn[slot]`, and step before the silvered **Fitting Mirror (`[E]`)** to rotate your live MPFB2 `KCharFigure` in 360° studio lighting with live `SpringBoneSimulator3D` cape drape!
    - **Interactive Silk-Dyeing & Gold-Brocade Loom Bench:** Dip a raw silk bolt into **Indigo, Madder, Saffron, or Secret Dalsimar Violet** (`xg_dye_vat_rig`), spin gold-wrapped silk thread on `xanadu_guild_gold_thread_winding_frame`, and throw the shuttle on **`xg_drawloom_rig`** to weave an authentic **`brocade_bolt`** (`1.2 kg silk + 2 g gold → 1 kg brocade`)!

---

## 4. Eight-Zone Spatial Sequence (`30` Rooms, `34` Links, `5` Levels)

Mounted on Wibhar's terraced waterfront (`X in [-48, +48]`, `Z in [-20, +80]`, `96 × 100 m`; levels `-2.4 m` / `0.0 m` / `+3.2 m` / `+6.8 m` / `+10.4 m`):

| Zone | ID | Elev (`y`) | Core Rooms (`30` total) | Light Tier & Mood |
|---|---|---|---|---|
| **I** | `dye_court_quay` | `0.0 m` | Barge Unloading Quay, **Open Dye-Cauldron Loggia (`2× xg_dye_vat_rig`)**, Rainbow Skein-Drying Gallows, Settling-Trough Sluice Gate | Tier 1: Blazing sun through translucent dyed silk banners (`sky=0.96`) |
| **II** | `silk_warehouse` | `0.0 m` | Raw Malbari Silk Bale Vault (`silk_bolt_stack`), Finished Brocade Export Strongroom (`brocade_bolt_stack`), Two Horns Factor Desk, Blight-Shortage Ration Counter | Tier 2: Cool shaded stone timber racks (`sky=0.18`), neat stacked bales |
| **III** | `great_loom_nave` | `+3.2 m` | **`36 m` Great Drawloom Cathedral (`4× animated xg_drawloom_rig` + 6 draped idle looms!)**, Gold-Thread Winding Gallery (`xanadu_guild_gold_thread_winding_frame`), Pattern-Card Punching Alcove | Tier 2: Crisp north clerestory beams (`sky=0.34`), glittering gold weft & flying shuttles |
| **IV** | `tailors_cutting_hall` | `+3.2 m` | Master Clothiers' Cutting Tables, Brass Shears & Pattern-Paper Racks, Embroidery & Gold-Trimming Studio, Garment Pressing Hearth | Tier 2: Warm focused work-lamps over colorful cut silk panels |
| **V** | `couture_showroom` | `+6.8 m` | **Wibhar Couture Showroom & Fitting Rotunda**, **8 Unique Equippable Silk Garment Stands**, Silvered **Live Character Fitting Mirror**, Silk Colour-Chart Wall (`xanadu_common_colour_chart_rack`) | Tier 2: Opulent amber lantern & mirror sheen, *suzani* silk drapes! |
| **VI** | `guild_council_loft` | `+10.4 m` | **Guildmasters' Council Hall & Loom Overlook**, Valide's Pleasure-Dome Order Desk (stacked Treasury IOU chits!), Panoramic Lake Erehwon Tea Veranda | Tier 1→2: Breezy elevated terrace looking down across the stained bay & lake |
| **VII** | `weavers_courtyard` | `+6.8 m` | Piece-Rate Weavers' Dispute Court, Unpaid Wage Tally Board, Communal Tea Samovar & Loom-Repair Bench | Tier 1 (shaded): Lived-in working heart of the co-op (`Idle Looms` quest hook!) |
| **VIII** | `gold_thread_vault` | `-2.4 m` | **`road.er-qb` 10% Gold-Thread Strongroom (`xau_gold_thread_spool_case`, `xau_wire_draw_bench`)**, Secret Indigo-Madder Lake Runoff Drain Tunnel (`Stained Shallows` hook!) | Tier 3: Dark locked basalt (`sky=0.0`), bright bullion-assay lamp + glowing indigo drain stain! |

---

## 5. Step 1 Arithmetic Gates

| Gate | Exact Dimension / Check | Threshold | Pass Guarantee |
|---|---|---|---|
| **Canyon Terrace Fit** | `X in [-48, +48]`, `Z in [-20, +80]` stepping `0 → +3.2 → +6.8 → +10.4 m` matches Wibhar's `10.9%` natural slope (`weaver.f32`) | Zero cut-cliff mismatch with `xs_lake_weaver_walk_test.gd` | Seamless drop-in on steepest lake shelf! |
| **Drawloom Rig Clearances** | `4× xg_drawloom_rig` (`3.4×4.2 m` each) + overhead draw-boy frames (`h = 5.2 m`) inside `9.4 m` Nave with `>= 2.6 m` center aisle | Zero frame/weft clipping | Smooth `KMover` & player walkthrough |
| **Vault Dry Freeboard** | `-2.4 m` vault sits inland at `z = +32..56 m` (natural slope `+5.5 m` above lake) → `+3.1 m` dry freeboard above Lake Erehwon! | `>= 3.0 m` dry clearance | Completely dry gold-thread vault |
| **Stair Ergonomics (6 stairs)** | Quay→Nave (`3.2 m`, `20` risers), Nave→Showroom (`3.6 m`, `23` risers), Showroom→Council (`3.6 m`, `23`), Warehouse→Vault (`2.4 m`, `15`) | All `<= 16.0 cm` riser | Smooth `WalkAudit` & `KMover` routing |
| **Active Lamp Budget** | `<= 26` active lights (`8` Couture Showroom garment spots + `6` Loom Nave clerestory fills + `4` Dye-Court fires + `8` Council/Vault lamps) | `<= 32` Forward+ cluster cap | Crisp jewel-toned silk showcase lighting! |
| **MPFB2 Garment Rig Audit** | All **8 new `wib_{m,f}_*` silk garments** pass `KCharNativeKits` M+F bone-weight, zero-poke-through RGB segmentation & `KInventory.apply_to()` checks | `16/16` M+F pieces verified | Flawless live player & NPC redress! |

---

## 6. Interactive Systems: 19 Physical-Verb Gadgets & 3 Cross-Zone Linkages

### Three Cross-Zone Physical Linkages
1. **LINK #1 — Animated Dye Vat Cauldron & Settling-Trough Weir (`dye_court_quay` → `gold_thread_vault` + `couture_showroom`):** Operating **`xg_dye_vat_rig`** (`[E]`) dips a white silk skein into indigo, madder, saffron, or secret Dalsimar violet AND lets the player switch the **Settling-Trough Filter Weir** — either flushing raw dye down the `-2.4 m` drain (visibly staining the lake water & angering fishers!) OR routing it through charcoal-ash filter beds (cleaning the water and earning the Fishers' Gratitude + unlocking a clean dye-bath badge!).
2. **LINK #2 — Gold-Thread Wire Draw Bench & Great Drawloom (`gold_thread_vault` → `great_loom_nave`):** Drawing a `2 g` gold filament spool on **`xau_wire_draw_bench`** and loading it onto **`xg_drawloom_rig`** upstairs wakes an **Idle Loom** from under its dust-cloth, launching its synchronized timber clatter and weaving a gleaming **`brocade_bolt`**!
3. **LINK #3 — Valide's IOU Chit Ledger & Pleasure-Dome Loom Unlock (`guild_council_loft` → `weavers_courtyard` + `couture_showroom`):** Auditing the stacked **Treasury IOU Chits** (`weaver/PLAN.md:111`) or advancing `200 qud` bridge-credit to the Co-op Wage Chest pays the unpaid piece-rate weavers in Zone VII (shifting their animations from tense huddles back to joyous work!) AND unlocks a **20% Guild Patron Discount** on all **8 unique equippable silk garments** in Zone V!

### All 19 Interactive Gadgets (`[E]` / `[Alt]` / `[Ctrl]` / `[I]`)
1. **8 Unique Equippable Silk Garment Stands (`couture_showroom`, grouped boutique catalog + 8 individual inspection plinths!)** — inspect, try on, and purchase any of the **8 brand-new equippable MPFB2 silk clothes** via `KMoney` → `KInventory`!
2. **Silvered Speculum Live Character Fitting Mirror (`couture_showroom`)** — swings camera cleanly around your live redressed MPFB2 `KCharFigure` in `360°` warm lantern light to admire your new Wibhar silk outfit & flowing cape!
3. **Animated Silk Drawloom #1 (`great_loom_nave`, `xg_drawloom_rig`)** — *Cross-Zone Link #2*; throw the wooden shuttle (`xg_brocade_shuttle`) to weave gold-shot brocade!
4. **Animated Indigo & Madder Dye Vat (`dye_court_quay`, `xg_dye_vat_rig`)** — *Cross-Zone Link #1*; custom-dye a white silk scarf or tunic in 4 hues!
5. **Dye-Runoff Settling-Trough Charcoal Weir (`dye_court_quay`)** — *Cross-Zone Link #1*; diverts toxic dye outflow from Lake Erehwon's south fishing shallows!
6. **Gold-Thread Winding Frame (`great_loom_nave`, `xanadu_guild_gold_thread_winding_frame`)** — winds microscopic gilt silk membrane (`0.8%` gold!) onto shuttles.
7. **Silk Colour-Chart Swatch Wall (`couture_showroom`, `xanadu_common_colour_chart_rack`)** — browse all 16 canonical Xanadu & Dalsimar silk dye palettes & recipes.
8. **Master Tailor's Cutting Table & Brass Shears (`tailors_cutting_hall`)** — tailor a custom-fitted **`pil_khata_silk_prayer_scarf`** or brocade sash (`KInventory` craft).
9. **Garment Ironing & Cedar-Smoke Pressing Hearth (`tailors_cutting_hall`)** — restores wrinkled/travel-worn silk garments to crisp pristine luster (`+10` social charm buff!).
10. **Pattern-Card Jacquard Punching Frame (`great_loom_nave`)** — swap loom pattern cards between *Thrice-Circle*, *Lotus Wave*, and *Pleasure-Dome Peony*.
11. **Idle Loom Dust-Cloth & Piece-Rate Ticket (`great_loom_nave`)** — read a desperate weaver's unpaid piece-rate chit tied to the Malbari silkworm blight (`weaver/PLAN.md:109`).
12. **Raw Malbari Silk Bale Scales (`silk_warehouse`, `silk_bolt_stack`)** — inspect the shrinking `6 kg/day` raw silk intake ledger (`lake.weaver` line).
13. **Two Horns Brocade Export Counter (`silk_warehouse`)** — check the `3%` lake-freight tally for bolts bound for **Yuni** & **Dalab's Great Caravan** (`brocade_bolt_stack`).
14. **Valide's Pleasure-Dome Order Desk & Treasury IOU Stack (`guild_council_loft`)** — *Cross-Zone Link #3*; exposes the Sultan's mother's unpaid hangings (`QUEST-HOOKS.md:21`).
15. **Piece-Rate Weavers' Wage Box (`weavers_courtyard`)** — *Cross-Zone Link #3*; view or sponsor emergency wages for blighted-silk looms.
16. **Gold-Thread Wire Draw Bench (`gold_thread_vault`, `xau_wire_draw_bench`)** — *Cross-Zone Link #2*; draws `road.er-qb` `10%` gold bullion into brocade thread (`xau_gold_thread_spool`).
17. **Locked Gold-Spool Assay Scales (`gold_thread_vault`)** — verifies `0.002 kg` exact gold-per-kg-brocade allotment (`T.chain.weave`).
18. **Secret Dalsimar Deep-Violet Dye Jar (`gold_thread_vault`)** — hidden contraband crock of Dalsimar's closely guarded madder+indigo deep-violet recipe (`dyer/PLAN.md:108`)!
19. **Sub-Shore Dye Runoff Tunnel Grate (`gold_thread_vault`)** — inspect the blue-purple effluent staining the south-shore stones (proving the Fishers' complaint!).

---

## 7. Seven-Day `KMover` Simulation, Character Tiers & Market-Week Schedule

- **Mandatory Real Character Models & Sim Stack Contract:** Every NPC — master clothiers, drawloom weavers, dye-hands, silk porters, Pleasure-Dome stewards, Two Horns factors, and Market-Day buyers — MUST render as a full animated **MakeHuman MPFB2 skeletal figure** via `KratorSimCrowd` (`res://krator/sim_crowd.gd`, `KCharFigure`, `godot/data/characters/pieces/`, `KCharNativeKits`, `godot_native_peoples.json`, `external_sim_driven = true`, `carry_props = true` for silk bolts, dye sticks, gold spools & garment trunks — with senior Guildhall tailors themselves wearing the new **Wibhar couture pieces!**) — **zero static or box mannequins** — driven strictly by **`KMover` + `KTownWalk` at `KGamePace` speeds (`0` catchups)**, `KSimNames`, `KMoney`, `KInventory`, and `[E]`/`[Alt]`/`[Ctrl]`/`[I]`.
- **Population (`70` citizens, 100% verified MPFB2 `KratorSimCrowd` tiers + `KSimNames`):**
  - `32` **Weavers, Dyers & Master Clothiers:** `1` Guildmistress of the Thrice-Circle (wearing `wib_f_thrice_circle_caftan`!), `4` Master Clothiers & Couture Fitters (`wib_*` + `rich`), `14` Drawloom Weavers & Gold-Thread Winders (`craft_weaver_dyer` upgraded w/ Wibhar atelier tunics!), `7` Indigo/Madder/Saffron Dyers (`craft_weaver_dyer`), `4` Tailors & Embroiderers (`town`), `2` Gold-Vault Keepers (`money_changer`).
  - `12` **Buyers, Factors & Court Agents:** `3` **Pleasure-Dome / Valide's Stewards** (`sultan_court` + `pleasure`, insisting on credit!), `3` **Two Horns** cross-lake brocade factors (`twohorns_factor`), `2` **Yuni & Dalab Trade Envoys** (`xan_yuni_envoy`, `dalabites.trade`) inspecting export brocade bolts, `2` angry **Sanles-Sī Fishermen** (`lake_boatman`) protesting stained shallows, `2` **Gold-Delivery `askari` Escorts**.
  - `26` **Townsfolk, Barge Crew & Weekly Market Shoppers:** `16` Thrāis-Wībh locals & Erehwon luxury shoppers (`rich`, `magnate`, `merchant`, `town`), `6` silk-barge & launch crew (`lake_boatman`), `4` unemployed idle-loom weavers (`peasant`) waiting at the Dispute Court!
- **Economy (`KMoney` Conserved Accounts):** `wibhar_guildhall_treasury`, `wibhar_couture_till`, `wibhar_wage_chest`, `wibhar_gold_escrow`, `twohorns_brocade_fee`, `player_purse`. Live `T.chain.weave`: `1.2 kg silk + 2 g gold → 1 kg brocade → tailored couture garments`.
- **7-Day Schedule (`Sanḍē`–`Sa'arḍē`, featuring Wibhar's Canonical Lake Market-Week Day!):**
  - **Manḍē (1):** **Indigo & Madder Vat-Firing Day (`07:00–15:00`)** — rainbow silk bolts hoisted across the Shore Dye-Court; Sanles-Sī fishers confront the dyers at `11:00`!
  - **Ṭyūsḍē (2):** **`road.er-qb` 10% Gold-Thread Arrival (`09:00–13:00`)** — armed `askari` escort `xau_gold_thread_spool_case` crates into the `-2.4 m` Gold Vault; weavers crowd the warehouse hoping Malbari silk arrived too!
  - **Vensḍē (3 — WIBHAR'S GREAT LAKE MARKET-WEEK DAY!):** **Peak Couture & Brocade Fair (`07:30–19:00`)** — launches pack the quay from Erehwon & Insens-Bēring; the Couture Showroom fills with magnates trying on silk *caftans* and *jamas*, and Yuni/Dalab envoys bid on fresh brocade bolts!
  - **Tarsḍē (4):** **Valide's Pleasure-Dome Hangings Audit (`13:00–16:00`)** — Palace stewards present fresh IOU chits in the `+10.4 m` Council Loft while the Guildmistress demands real `qud` coin!
  - **Firaiḍē (5):** **Full-Thunder Drawloom Shift & Apprentice Fitting (`08:00–17:00`)** — every supplied loom clatters at peak tempo; tailors pin new gold-hemmed mantles in Zone IV.
  - **Sa'arḍē (6):** **Two Horns Export Barge Loading (`08:30–14:00`) & Evening Lantern Salon (`18:30–21:00`)** — waxed `brocade_bolt_stack` crates hoist onto barges for Erehwon & Dalab's Great Caravan; private wealthy patrons browse the candlelit Fitting Rotunda.
  - **Sanḍē (0):** **Quiet Loom-Oiling & Silk-Banner Airing** — shuttles rest silent over calm Lake Erehwon while finished crimson and indigo silk waves gently in the morning breeze.

---

## 8. Asset Reuse, Open-World Integration & Verification Gates

- **Reused Canon Assets:** Wired animated **`xg_drawloom_rig.glb`**, **`xg_dye_vat_rig.glb`**, & **`xau_wire_draw_bench.glb`**, trade cargo (`silk_bolt_stack.glb`, `brocade_bolt_stack.glb`, `tailored_garment_wardrobe_trunk.glb`, `xau_gold_thread_spool_case.glb`), canon textile furniture (`xanadu_caravan_silk_bale_rack`, `xanadu_guild_dye_skein_rack`, `xanadu_guild_gold_thread_winding_frame`, `xanadu_common_colour_chart_rack`, `xanadu_common_robe_rack`, `xanadu_court_kubla_hanging`, `xanadu_court_suzani`, `xanadu_court_dowry_chest`), **8 brand-new M+F equippable Wibhar silk garments (`wibhar_couture_native.py`)**, `geometric-weave` murals, and verified 1K PBR tiers (`rich`, `magnate`, `sultan_court`, `pleasure`, `twohorns_factor`, `xan_yuni_envoy`, `dalabites.trade`, `craft_weaver_dyer`, `askari`, `lake_boatman`, `town`).
- **Companion Open-World Integration:** Upgrades `weaver:2`, `weaver:4..5`, & `weaver:12` cleanly inside `godot/data/xanadu-lake/towns.json` & `xs_lake_towns_mount.gd` while passing `godot/tests/xs_lake_weaver_walk_test.gd`!
- **Verification Gates (`grand-interiors` Steps 1–12):**
  - `audit_plan.py` (`0` faults; `10.9%` slope fit, `+3.1 m` dry vault freeboard, drawloom clearances, stair ergonomics, `<= 26/32` lamp budget, zero English in 3D).
  - `wibhar_silk_plan_test.gd` (`0` faults), `wibhar_silk_sim_test.gd` (`70/70` real MPFB2 `KratorSimCrowd` outfits/clips verified, 7.5-day `KMover` 0 catchups, 0 `KMoney` residuals, **all 8 unique equippable silk garments verified in `KItems` + `KInventory.apply_to()` live redress!**), `wibhar_silk_walk_test.gd` (`30/30` rooms flooded from `-2.4 m` Gold Vault to `+10.4 m` Council Loft, `leaks=0`, `LookAudit: holes=0, backs=0, insides=0`, all 19 gadgets + 3 cross-zone links PASS), `coplanar.py --min=0.50` (`0` pairs), Forward+ 20-shot suite (including translucent silk banners in sunlit Dye-Court, `36 m` Drawloom Cathedral, Couture Showroom displaying all 8 unique silk pieces + Live Mirror redress shot, and terraced N–S / E–W section cuts!), and Fresh Blind Critic PASS (`>= 8.0`, `0 P0`).


---

## 9. Opt-In Role-Flag & Generic-Fallback Dialogue Contract (`core/quest/`)

Per [`spec_core_quest_role_flags.md`](spec_core_quest_role_flags.md), the Wibhar Silk Weaver & Clothier's Guildhall **defaults to generic stranger mode (`flags = {}`)**; any traveler may visit the public Showroom Gallery and buy/equip standard Wibhar silk garments, whereas guildmaster council business, secret mordant dye-vault recipes, and noble heraldic commissions require registered flags in `core/quest/role_flags.json` & `core/quest/roles/wibhar-silk-guildhall.json`:

| Role / Event Gate (`core/quest/roles/wibhar-silk-guildhall.json`) | Required Opt-In Flag(s) | Conferred By | Role-Gated Dialogue / Activity | Default Generic Fallback (`flags = {}`) |
|---|---|---|---|---|
| `wibhar.guild_loom_vote` | `origin.wibhar_weaver` OR `quest.wibhar_loom_commission` | Silk-Guild PC origin or master weaving commission | Seating at the Guildhall Loom Council, apprentice-price silk discount & guild-seal tailoring | Welcoming clothier showroom pitch; standard retail pricing on public silk catalog |
| `wibhar.imperial_brocade_bespoke` | `origin.xanadu_noble` OR `quest.gihon_heir_summons` OR `event.orchard_laureate` | Noble origin, Heir's warrant, or Orchard laureate fame | Bespoke court-brocade fitting dialogue & unlocking the ceremonial *Imperial Saffron/Cobalt Court Kaftan* commission | Polite tailor greeting noting ceremonial court silks are made strictly by warrant |
| `wibhar.mordant_vault_formula` | `origin.wibhar_weaver` OR `event.wibhar_cocoon_rescue` | Weaver origin or completing mulberry/cocoon rescue event | Secret crimson-lac & lapis dye-vat tuning activity inside the inner dye-works | Generic dyer warning about steam & hot copper cauldrons |

- **QA & Automated Test Gate:** `wibhar_silk_sim_test.gd` MUST assert both **negative** (`flags = {}` -> generic showroom customer dialogue & public silk shop) and **positive** (`--role-flag=origin.wibhar_weaver` -> guild council & dye-vault activity unlocked).
