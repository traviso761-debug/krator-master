# Qori / Dānsing-Rāk Great Quarry & Sculptor Artists' Colony — Architectural & Interactive Master Plan
**"The Amphitheatre of the Dancing Rocks" (*Sang-Sarāy-e Dānsing-Rāk*, `godot/qori_quarry_colony.tscn`)**

> **Quality Bar:** Fulcrum Sanctum / Black Monastery AAA benchmark (`grand-interiors` Steps 1–12: plan-as-data `0` faults, `WalkAudit` 100% rooms & `leaks=0`, `LookAudit: holes=0, backs=0, insides=0`, `coplanar.py --min=0.50` = `0`, 3-tier lighting contrast, 19 interactive physical-verb gadgets + 3 cross-zone linkages, real MakeHuman MPFB2 `KratorSimCrowd` + `KMover` 7-day simulation, and Fresh Blind Critic PASS `>= 8.0` on all axes with `0` P0 blockers).

---

## 1. Canon Grounding, Open-World Anchor & Caldera Geology

- **Site & Canon Identity:** **Dānsing-Rāk** (formerly **Qorī** / Quarry in `settlements/xanadu-lake/quarry/PLAN.md`; Coleridge: *"dancing rocks"*). Table ID `xl.quarry`, Sim ID `lk.quarry`, Tune ID `xan.lake.quarry`, Site ID `sxanlkquarry01`, Key `quarry`. Province `P1` (`Lēk-Shor`), `18.4 km` WSW of **Erehwon** (`s57bkv9741`), call 2 of 6 on `round.west` (between `Gārdans-Brāit` `8.2 km` and `Sīdarn-Kabhar` `10.9 km`). Population **`1,500`** (`273` households; `55%` poor / `35%` mid / `10%` rich) — *"a white town at the foot of a cut face... cuts the stone Erehwon is built of"* (`4` stone barges, `2` stone slips, `4` quarry yards, `2` pick-sharpening smithies, `2` workshops, and the **Order of the Flashing Eye's Crimson Chapel** at `quarry:7`!).
- **Exact Open-World Coordinates:**
  - **Scale model `5.1` px:** `[832.0, 1505.94]` · **`1:1` sphere `(x, z)`:** `[-256000.0, -68120.0]`
  - **`1:20` drawn `origin_sphere` (`world_map.py`):** **`[-240948.98, -65113.10]`** · **`datum_m`:** **`-520.0 m`** (Lake Erehwon, `shore = "shelf"`)
  - **Lake-town mount (`godot/data/xanadu-lake/towns.json`):** `rot = 2.268928 rad`, `centre = [0.0, -81.4]`, `bearing_deg = 50°` (NE to open water), **steepest slope on Lake Erehwon (`11.7%`, rim rising `+768 m` within 7 km!)**. Replaces & unites `quarry:10..17` (`xa_quarry_yard`, `xa_smithy`, `xa_workshop`), the waterfront stone slips (`-26, 10.9` / `68, 25.2`), and the planned uncarved **`core/terrain` cliff quarry face** (`quarry/PLAN.md:54,83`) into a colossal **`112 × 116 m` Stepped Quarry Amphitheatre & Sculptors' Colony**!
- **Climate & Exact Canon Geology (All 3 Sources Reconciled!):**
  - **Climate:** Dry-warm **`Aw` tropical savanna** rain-shadow shore (`tm = +24 °C`, rain `894.1 mm/yr`, **`1.707 atm`**) — crisp, bright, dust-catching sunlight ideal for chisel relief shadows!
  - **Authentic Contact-Metamorphosed Caldera Rock (`LORE.md:741`, `PROPOSAL-XANADU.md:147,227`, `quarry/PLAN.md:36`):** The west volcano's lava cap deposited dramatic **dark columnar volcanic basalt & caldera tuff** (used for dark plinths & engraved `qiblai_court_soundgrid_syllabary_stele` basalt steles) directly over ancient limestone — cooking it by volcanic contact heat into gleaming **white & black veined Xanadu marble and pale cut ashlar** (Xanadu holds **`48.5%` of Krator's marble**!). Both strata are visibly exposed in the stepped quarry amphitheatre walls!
- **ALL THREE Canon Quest Hooks Woven Directly Into Space & Mechanics (`quarry/PLAN.md:110-112`):**
  1. **Behind the Face (Pre-Cataclysm Breach!):** The deepest cut on Bench #3 broke right through a marble seam into a **sealed, laser-dressed Pre-Cataclysm Ancient masonry corridor**! Quarrymen want to keep cutting marble, Temple grammarians want it bricked shut in fear, and **Rare Devisers** (holding the Sultan's royal salvage licence!) have pitched a survey rig right at the breach!
  2. **Five Years of Stone:** Erehwon's Treasury took ashlar & monumental marble on credit for 5 years without paying (`XAN_TUNE` unpriced stone!). The **Masons' Guild** has chained the great barge-crane brake and threatens to halt all stone barges to Erehwon!
  3. **The Watchers' Chapel (`quarry:7`):** Crimson Order monks from the **Flashing Eye Chapel** perched right on the quarry's top rim want permission to erect a permanent **`flashing_eye_heliograph`** relay on Bench #4 (`+18.4 m`) in direct line-of-sight of their Red Monastery (`881,1527.1`) across Lake Erehwon to flash Rift Lizardman warnings overnight!

---

## 2. Ten-Point `grand-interiors` Architectural Worksheet

1. **Tectonic Law:** **Monumental Subtracted-Stone Amphitheatre × Bohemien Marble-Dust Artists' Studios!** Unlike timber-built lake towns, Qorī's colony is **carved out of living white marble and dark hexagonal basalt** — towering `18 m` terraced drill-marked quarry benches (`rock.hewn.drillmarked`, `stone.cut`) stepped like an ancient Greek theatre down to the lakeside barge slips, lined along its sunlit mid-benches with airy whitewashed **Sculptors' Ateliers** featuring huge north-facing studio skylights, heavy timber **A-frame chain-hoist gantries**, white marble-dust terraces dotted with half-carved **Prismatic Order cult statues (`STATUES.md`)**, and **a shocking vertical slash of immaculate seamless Pre-Cataclysm alloy-and-white-stone wall** gleaming right out of raw blasted marble on Bench #3!
2. **Scale & Industrial-Artistic Order:**
   - **Waterfront Stone Slips & Treadwheel Wharf Crane (`y = 0.0 m`):** Heavy timber barge cradles (`voth_obsidian_marble_slab_cradle.glb`), iron-banded sledways, and the towering **`gihon_opal_barge_wharf_crane.glb`** hoist (currently padlocked by the striking Masons' Guild!).
   - **Lower Quarry Pit & Pick-Sharpening Smithy (`y = +2.4 m`):** Ringing hammers, glowing bellows forges tempering steel plug-and-feather wedges (`xa_smithy`), and giant `4 t` raw marble & columnar-basalt blocks braced on wooden rollers.
   - **Sculptors' Artists' Colony & Polychrome Hall (`y = +6.8 m`):** The beating artistic heart! Six sun-flooded open-air & roofed carving studios where master sculptors carve **all 8 Prismatic Order cult statues (`77a-xa-statue-cast.js`)**, gilded **Damsel-with-Dulcimer** reliefs, **basalt Sound-Grid steles**, and carved **mani walls** — then paint the carved stone robes in vivid crimson, saffron, viridian, turquoise, azure, violet, and gold leaf!
   - **High Bench #3 Ancient Breach (`y = +11.6 m`) & Bench #4 Flashing Eye Watch Rim (`y = +18.4 m`):** Deep cliffside archaeological tension below, crowned by the Crimson Order's open sky-rim heliograph terrace looking straight across Lake Erehwon!
3. **Three-Tier Lighting Script:**
   - **Tier 1 (Blinding White-Marble Quarry Amphitheatre & Watch Rim):** Intense dry `Aw` savanna sun (`2.8×`) bouncing blindingly bright off fresh white-veined marble cuts, contrasting sharply against jet-black hexagonal basalt strata capping the upper cliffs!
   - **Tier 2 (Sculptors' Studios, Polychrome Atelier & Pick-Smithy):** Focused **high raking studio light** (`sky = 0.30`) engineered to throw razor-sharp chisel shadows across carved faces and drapery folds, paired with hot forge-orange iron sparks in the Pick-Smithy and jewel-like pigment trays in the Polychrome Hall!
   - **Tier 3 (Pre-Cataclysm Breach Chamber "Behind the Face", `y = +11.6 m` carved deep into cliff!):** Pitch-quiet alien stillness (`sky = 0.0`) lit by the Rare Devisers' portable sputtering arc-lanterns AND a cold **pale-cyan Ancient seam-line** pulsing faintly behind an uncut monolithic door deep inside the volcano's flank!
4. **Acoustic Envelope:** Rhythmic musical *clink-clink-tink* of iron chisels on marble echoing around the natural stone amphitheatre (giving *Dānsing-Rāk* a ringing choral soundscape!), booming sledgehammers driving quarry wedges, hissing quench-troughs in the Pick-Smithy, creaking wooden crane-gears on the barge slip, lively philosophical debates over wine & tea in the Artists' Garden, and an eerie hollow metallic ring whenever a hammer taps the **Pre-Cataclysm wall**!
5. **Material Palette:** Freshly split white-and-grey veined **Xanadu marble**, dark hexagonal **columnar caldera basalt**, drill-marked ashlar blocks (`rock.hewn.drillmarked`), powdered white marble dust drifting across timber workbenches, vibrant mineral sculpture pigments (lapis, cinnabar, malachite, orpiment gold leaf), weathered cedar crane-timbers, blackened smithy iron, Qiblai Crimson stucco on the Bench #4 chapel, and immaculate brushed **Pre-Cataclysm white-composite alloy** inside the Breach!
6. **Master Sightlines (4 Hero Vistas):**
   - *Sightline A (Lake Barge Approach):* Approaching Qorī from the lake — seeing the monumental white-and-black **Stepped Quarry Amphitheatre** climbing `18 m` straight up the caldera wall, framed by the giant wooden Treadwheel Wharf Crane, stacked marble cradles, and the tiny crimson silhouette of the **Flashing Eye Chapel** perched high on the rim!
   - *Sightline B (The Sculptors' Colony Avenue, `+6.8 m`):* Strolling down a white-dusted pergola street lined with **eight half-finished & freshly painted monumental Prismatic Order statues** in varying states of completion (rough pointed block → refined stone → painted robes → gilded crown!) with sculptors chipping away on timber scaffolds!
   - *Sightline C (Behind the Face — The Ancient Breach, `+11.6 m`):* Turning the corner of a jagged chisel-marked marble cut and suddenly confronting a **perfectly flat, seamless 6-meter-high Pre-Cataclysm wall** emerging from solid bedrock, spanned by Rare Deviser brass tripods and opposed by robed Temple grammarians!
   - *Sightline D (Flashing Eye Watch Rim, `+18.4 m`):* Standing beside the Crimson Order's test **`flashing_eye_heliograph`** on the quarry crown looking down over the entire bustling colony, studios, and barge crane AND straight across blue Lake Erehwon toward the distant East Volcano!
7. **Compression & Release Rhythm:** Sun-drenched Barge Slip & Crane → noisy fiery **Pick-Sharpening Smithy (`h = 3.6 m`)** → open dazzling **Quarry Extraction Floor** → terraced shaded **Sculptors' Studio Arcade & Polychrome Hall** → intimate shaded **Artists' Courtyard & Wine-Tea Arbor** → claustrophobic narrow **Marble Drill-Cut Trench (`2.4 m` W)** → jaw-dropping reveal of the **Pre-Cataclysm Breach Chamber** → switchback stair bursting out onto the wind-swept **`+18.4 m` Flashing Eye Watch Rim**!
8. **Zero-Dead-End Circulation:** Broad stone-sled ramp spirals gently from the Waterfront Slips (`0.0 m`) up through Quarry Pit (`+2.4 m`), Sculptors' Colony (`+6.8 m`), Ancient Breach Bench (`+11.6 m`), to Watch Rim (`+18.4 m`), intersected by two steep chiselled stone stairways and an artists' colonnade bridge — 100% continuous vertical & horizontal loops!
9. **Strict Zero-English-in-3D Compliance:** ZERO English prose in 3D; basalt steles carry authentic Xanadu **33-consonant Sound-Grid syllabary** reliefs (`qiblai_court_soundgrid_syllabary_stele`), quarry blocks bear Masons' Guild quarry-marks (`I`, `II`, `III`, `IV`), and Ancient breach walls carry pure non-textual geometric seams.
10. **Signature Interactive / Mechanical Hooks:**
    - **Interactive Multi-Stage Marble Sculpture Carving & Polychrome Painting (`sculptors_colony`):** Step up to an unclaimed rough marble block on the **Master Sculptor's Banker (`[E]`)**, choose one of 3 subjects (**Damsel with Dulcimer**, **Rayed Flashing Eye**, or **Winged Sound-Grid Stele**), use **Chisel & Mallet (`xg_mason_mallet`, `xg_bolster_chisel`)** across 3 physical carving stages (Rough-Out → Pointing-Frame Detail → Fine Polish on `lightwall_lapidary_wheel`), and apply **Mineral Pigment & Gold Leaf** — creating a finished masterpiece visibly mounted in the Colony's Open-Air Gallery (or sold to Erehwon collectors for `180 qud`!)!
    - **Three-Way Faction Mediation at the Quarry:** Resolve (or tilt!) all 3 canon disputes via physical gadgets: unlock the **Chained Barge Crane** (`Five Years of Stone`), set the **Rare Deviser Sonic Probe vs Temple Seal-Stones** at the Ancient Breach (`Behind the Face`), and align the **Flashing Eye Test Heliograph** on Bench #4 (`The Watchers' Chapel`)!

---

## 3. Eight-Zone Spatial Sequence (`30` Rooms, `36` Links, `5` Levels)

Carved into Qorī's caldera face (`X in [-56, +56]`, `Z in [-12, +104]`, `112 × 116 m`; levels `0.0 m` / `+2.4 m` / `+6.8 m` / `+11.6 m` / `+18.4 m`):

| Zone | ID | Elev (`y`) | Core Rooms (`30` total) | Light Tier & Mood |
|---|---|---|---|---|
| **I** | `barge_slips_crane` | `0.0 m` | Twin Stone Barge Slips (`xa_slip`), **Padlocked Treadwheel Wharf Crane (`gihon_opal_barge_wharf_crane`)**, Marble-Slab Cradles (`voth_obsidian_marble_slab_cradle`), Masons' Guild Strike Tally Office | Tier 1: Glaring sunlit lake slipway (`sky=0.96`), creaking crane timbers |
| **II** | `quarry_pit_smithy` | `+2.4 m` | **Lower Marble & Basalt Extraction Floor**, Wedge-Splitting Trench, **Pick-Sharpening & Iron-Wedge Smithy (`xa_smithy`)**, Timber Roller-Sled Yard | Tier 1→2: Blinding white cut pit contrasted against dark fiery forge interior |
| **III** | `sculptors_colony` | `+6.8 m` | **Sculptors' Studio Avenue**, Master Statue Carving Bay (Prismatic Order cast!), **Interactive Player's Carving Banker**, Lapidary & Basalt-Stele Grinding Room (`lightwall_lapidary_wheel`) | Tier 2: Crisp north-lit sculptor skylight beams (`sky=0.32`), drifting white marble dust! |
| **IV** | `polychrome_gallery` | `+6.8 m` | **Polychrome Pigment & Gilding Atelier**, Open-Air Finished Statue Garden (Damsel, 8 Orders, Mani Walls), Artists' Shaded Courtyard, Clay-Maquette Archive | Tier 2→1: Explosion of lapis, cinnabar, malachite & gold leaf against white stone! |
| **V** | `colony_hearth_house` | `+6.8 m` | Sculptors' Communal Dining & Wine-Tea Hall, Visiting Erehwon Patrons' Commission Salon, Apprentices' Bunk-Loft (`+10.0 m`) | Tier 2: Warm Bohemian artist tavern-salon hung with charcoal sketches & plaster casts |
| **VI** | `masons_hall_archive` | `+6.8 m` | **Masons' Guild Hall**, Five-Year Unpaid Erehwon Stone Ledger Room, Structural Blueprints & Plumb-Bob Vault (`xg_plumb_bob`) | Tier 2: Sober ashlar masonry hall, heavy bronze-bound debt books |
| **VII** | `ancient_breach_bench` | `+11.6 m` | **Bench #3 Cut-Marble Trench**, Exposed **Pre-Cataclysm Seamless Masonry Wall ("Behind the Face"!)**, Rare Devisers' Brass Acoustic Survey Tent, Temple Grammarians' Seal-Stone Barricade | Tier 1→3: Blinding white trench plunging into eerie **cold cyan Ancient stillness (`sky=0.0`)**! |
| **VIII** | `flashing_eye_rim` | `+18.4 m` | **Bench #4 Quarry Crown**, **Order of the Flashing Eye Crimson Chapel (`quarry:7`)**, Proposed **`flashing_eye_heliograph`** Signal Mount, Panoramic Lake & East-Volcano Overlook | Tier 1 (sky-crown): High dry breeze, blazing Qiblai Crimson stucco over dark hexagonal basalt! |

---

## 4. Step 1 Arithmetic Gates

| Gate | Exact Dimension / Check | Threshold | Pass Guarantee |
|---|---|---|---|
| **Steep Slope (`11.7%`) Seating** | `0.0 → +18.4 m` over `116 m` depth (`15.8%` terraced with solid retaining walls & quarry benches) matching `quarry.f32` caldera rise! | Zero floating foundations or exposed cliff voids | Natural rock-hewn theatre silhouette! |
| **Stone-Sled & Crane Clearances** | Sled ramp `w = 4.20 m` (slope `1:9.5`) from Bench #2 down to Barge Slips; Wharf Crane jib radius `6.5 m` clear of slip pilings | Fits `2.4 m` marble cradle blocks | Zero block/wall collision |
| **Ancient Breach Overburden** | Bench #3 Breach Chamber (`y = +11.6 m`, `h = 5.4 m`) capped by `>= 1.4 m` solid hexagonal basalt cliff slab below Bench #4 (`+18.4 m`) | `>= 1.4 m` solid rock roof | Clean geological strata in N–S section cut! |
| **Stair Ergonomics (6 stairs)** | Slips→Pit (`2.4 m`, `15`), Pit→Colony (`4.4 m`, `28` w/ landing), Colony→Breach (`4.8 m`, `30` w/ landing), Breach→Watch Rim (`6.8 m`, `43` w/ 2 landings) | All `<= 16.0 cm` riser | Smooth `WalkAudit` & `KMover` routing |
| **Active Lamp Budget** | `<= 25` active lights (`3` smithy forge lights + `8` studio/polychrome lights + `5` Rare Deviser arc/cyan Breach lights + `9` hall/chapel lanterns) | `<= 32` Forward+ cluster cap | Zero Vulkan light culling flicker |
| **Zero Coplanar & Strata Poché** | Stepped volcanic basalt + white marble geological poché cleanly split across section plane; `>= 2 cm` trim offsets | `coplanar.py --min=0.50` = `0` | Jaw-dropping cliff-cut strata section plates! |

---

## 5. Interactive Systems: 19 Physical-Verb Gadgets & 3 Cross-Zone Linkages

### Three Cross-Zone Physical Linkages
1. **LINK #1 — Padlocked Barge-Crane Brake & Masons' Five-Year Debt Ledger (`masons_hall_archive` → `barge_slips_crane`):** Inspecting the **Five-Year Unpaid Stone Ledger** (`quarry/PLAN.md:111`) and either brokering an Erehwon Treasury voucher or paying a `150 qud` solidarity bond releases the iron strike-chain on the **`gihon_opal_barge_wharf_crane`** down at Zone I — causing the giant treadwheel to turn, hoisting a `4 t` marble slab smoothly onto the waiting Erehwon stone barge!
2. **LINK #2 — Rare Deviser Sonic Probe vs Temple Seal-Stones (`ancient_breach_bench` → `quarry_pit_smithy` + `flashing_eye_rim`):** Tuning the **Rare Devisers' Brass Acoustic Probe** (`[E]`) against the Pre-Cataclysm wall on Bench #3 sends a pure resonant hum vibrating through the marble strata — lighting a hidden hairline cyan doorway seam inside the Breach (thrilling the Devisers & terrifying the Temple priests!) OR setting the **Temple Seal-Stones** quiets the hum and wins the Decree Grammarians' blessing!
3. **LINK #3 — Crimson Bench #4 Heliograph Calibration (`flashing_eye_rim` → `sculptors_colony`):** Polishing a carved **Basalt-Framed Speculum Mount** in Zone III (`lightwall_lapidary_wheel`) and bolting it onto the Bench #4 **`flashing_eye_heliograph`** rig establishes a live day-line flash straight across Lake Erehwon to the Red Monastery (`881,1527.1`), completing `quarry/PLAN.md:112`!

### All 19 Interactive Gadgets (`[E]` / `[Alt]` / `[Ctrl]` / `[I]`)
1. **Interactive Player's Marble Carving Banker (`sculptors_colony`)** — carve 1 of 3 canonical Xanadu sculptures across 3 tactile chisel/polish stages & mount it in the Colony Gallery (or sell for `180 qud`!)!
2. **Polychrome Pigment & Gold-Leaf Palette Table (`polychrome_gallery`)** — paint your carved statue in authentic Prismatic Order mineral colors (cinnabar, lapis, malachite, saffron, gold leaf)!
3. **Animated Treadwheel Wharf Crane (`barge_slips_crane`, `gihon_opal_barge_wharf_crane`)** — *Cross-Zone Link #1*; unlocked when the 5-year stone strike settles, hoisting `voth_obsidian_marble_slab_cradle` onto the barge!
4. **Masons' Five-Year Unpaid Stone Ledger (`masons_hall_archive`)** — *Cross-Zone Link #1*; details 5 years of Erehwon Palace ashlar taken on unpaid credit (`quarry/PLAN.md:111`).
5. **Rare Deviser Brass Acoustic Wall-Probe (`ancient_breach_bench`)** — *Cross-Zone Link #2*; pings the seamless Pre-Cataclysm wall to reveal a hollow vault beyond!
6. **Temple Grammarians' Seal-Stone Barricade (`ancient_breach_bench`)** — *Cross-Zone Link #2*; alternative orthodox action sealing the Ancient cut.
7. **Bench #4 Flashing Eye Heliograph Rig (`flashing_eye_rim`, `flashing_eye_heliograph`)** — *Cross-Zone Link #3*; tests line-of-sight across Lake Erehwon to the Red Monastery (`sflasheye01`)!
8. **Pick-Sharpening Smithy Anvil & Quench Trough (`quarry_pit_smithy`)** — temper a dulled quarry wedge or chisel (`xg_bolster_chisel`, glowing steel sparks & quench hiss!).
9. **Marble Wedge-Splitting Feather-and-Plug Line (`quarry_pit_smithy`)** — strike iron wedges along a drill-marked marble seam (`rock.hewn.drillmarked`) with `xg_mason_mallet` to crack open a fresh ashlar block!
10. **Animated Lapidary & Basalt Polishing Wheel (`sculptors_colony`, `lightwall_lapidary_wheel`)** — *Cross-Zone Link #3*; polishes dark caldera basalt & speculum mounts!
11. **Basalt Sound-Grid Syllabary Stele (`sculptors_colony`, `qiblai_court_soundgrid_syllabary_stele`)** — inspect crisp 33-consonant Decree syllabary carved into volcanic black basalt.
12. **Eight Prismatic Order Cult-Statue Maquette Shelf (`polychrome_gallery`)** — inspect miniature clay models of all 8 canonical Order statues (`STATUES.md`) and learn each Order's iconographic sign!
13. **Carved *Mani* Prayer-Wall Relief Bench (`polychrome_gallery`, `xanadu_common_mani_wall`)** — trace wet lime-plaster relief carvings drying in the sun.
14. **Artists' Colony Commission Salon & Patron Book (`colony_hearth_house`)** — inspect live sculpture orders from Erehwon's Pleasure Dome, Qiblai's Prismarchy, and Gārdans-Brāit merchant villas!
15. **Colony Wine-Tea & Plaster-Cast Table (`colony_hearth_house`)** — share warm Orchard cider (`KMoney` `6 qud`) with eccentric bohemian sculptors arguing over proportion vs color!
16. **Masons' Brass Plumb-Bob & Ashlar Gauge Rack (`masons_hall_archive`)** — examine standard Erehwon masonry block gauges (`xg_plumb_bob`).
17. **Pre-Cataclysm Seam Core-Sample Box (`ancient_breach_bench`)** — inspect a chipped sliver of non-magnetic white Ancient composite that blunts steel chisels!
18. **Flashing Eye Crimson Chapel Bearing Table (`flashing_eye_rim`, `xanadu_order_scout_bearing_table`)** — inspects compass bearings across Lake Erehwon linking Qorī, Erehwon, and the East Volcano!
19. **Marble-Chip & Sculptor's Tool Supply Chest (`sculptors_colony`)** — buy **Carved Mini Damsel Figurine**, **Polished Basalt Inkstone**, or **Mason's Mallet & Chisel Set** via `KMoney`!

---

## 6. Seven-Day `KMover` Simulation, Character Tiers & Colony Economy

- **Mandatory Real Character Models & Sim Stack Contract:** Every NPC — quarrymen, blacksmiths, bohemian sculptors, polychrome painters, striking Masons' stewards, Rare Deviser surveyors, Temple grammarians, and Crimson Order heliographers — MUST render as a full animated **MakeHuman MPFB2 skeletal figure** via `KratorSimCrowd` (`res://krator/sim_crowd.gd`, `KCharFigure`, `godot/data/characters/pieces/`, `KCharNativeKits`, `godot_native_peoples.json`, `external_sim_driven = true`, `carry_props = true` for stone chisels, pigment bowls, marble blocks & survey cases) — **zero static or box mannequins** — driven strictly by **`KMover` + `KTownWalk` at `KGamePace` speeds (`0` catchups)**, `KSimNames`, `KMoney`, `KInventory`, and `[E]`/`[Alt]`/`[Ctrl]`/`[I]`.
- **Population (`66` citizens, 100% verified MPFB2 `KratorSimCrowd` tiers + `KSimNames`):**
  - `22` **Quarrymen, Blacksmiths & Barge Crew:** `12` Marble & Basalt Quarrymen (`craft_mason` / `peasant`), `4` Pick-Sharpening Smiths (`craft_smith`), `4` Stone-Barge Crew & Crane Operators (`lake_boatman` / `warehouseman`), `2` Masons' Guild Strike Stewards (`guild`).
  - `18` **Sculptor Artists' Colony:** `1` Eccentric Grand Master Sculptor (`rich` dusted in marble chalk!), `8` Master & Journeyman Stone Sculptors (`craft_mason` / `town`), `5` Polychrome Statue Painters & Gilders (`craft_jeweller` / `town`), `4` Clay-Maquette Apprentices (`town`).
  - `14` **Three-Way Faction Contenders:** `4` **Rare Devisers** (`house_rare_devisers`, `rare_deviser_theodiga`) camped at the Bench #3 Ancient Breach with royal salvage warrants!, `4` **Temple Decree Grammarians** (`priest`) demanding the breach be sealed!, `4` **Flashing Eye Crimson Monks** (`monk_crimson`) manning the Bench #4 Chapel & testing heliographs!, `2` **Erehwon Treasury Clerks** (`sultan_factor`) nervously negotiating the 5-year unpaid stone bill!
  - `12` **Visiting Patrons & Locals:** `6` wealthy Erehwon & Gārdans-Brāit art patrons (`magnate`, `rich`) inspecting commissioned statues, `6` Qorī townsfolk & Orchard cider-peddlers (`town`, `merchant`).
- **Economy (`KMoney` Conserved Accounts):** `qori_masons_guild_chest`, `qori_sculptors_coop`, `erehwon_stone_arrears_ledger`, `deviser_salvage_grant`, `player_purse`. Live flows: `raw_marble + basalt → dressed_ashlar + monumental_statues` (`180–650 qud` commissions!), chisel smithing, mineral pigments, and `5 yr` stone arrears!
- **7-Day Schedule (`Sanḍē`–`Sa'arḍē`):**
  - **Manḍē (1):** **Heavy Wedge-Splitting & Smithy Firing (`07:00–15:00`)** — rhythmic hammer chorus across the lower quarry pit; smithies glow red sharpening picks.
  - **Ṭyūsḍē (2):** **Sculptors' Live Carving & Polychrome Critique (`09:00–16:00`)** — artists critique each other's Prismatic Order statues along Studio Avenue while Erehwon patrons tour the Polychrome Hall!
  - **Vensḍē (3):** **The Five-Year Debt Standoff (`10:00–14:30`)** — Erehwon Treasury clerk arrives by barge and confronts the Masons' Guild Stewards beside the padlocked Wharf Crane!
  - **Tarsḍē (4):** **Bench #3 Ancient Breach Standoff (`11:00–16:00`)** — Rare Devisers power up their acoustic wall-probe while Temple Grammarians chant and haul seal-stones into the cut!
  - **Firaiḍē (5):** **Flashing Eye Bench #4 Signal Test (`13:00–17:00`)** — Crimson monks align their speculum mirror on the top rim and flash test pulses across Lake Erehwon!
  - **Sa'arḍē (6):** **Artists' Colony Twilight Salon (`17:30–22:00`)** — torches light the white Marble Statue Garden; sculptors, visiting Orchard poets, and rare-pigment merchants toast finished works over cider & wine!
  - **Sanḍē (0):** **Quiet Marble-Dust Morning & Chapel Bell** — hammers rest silent; sunlight rakes peacefully across half-carved faces and painted robes while a gentle lake breeze carries away the stone dust.

---

## 7. Asset Reuse, Open-World Integration & Verification Gates

- **Reused Canon Assets:** Wired animated **`gihon_opal_barge_wharf_crane.glb`**, **`lightwall_lapidary_wheel.glb`**, & **`flashing_eye_heliograph.glb`**, `voth_obsidian_marble_slab_cradle.glb`, all **8 Prismatic Order cult statues (`kits/xanadu/extra/77a-xa-statue-cast.js`)**, canon sculpture & chapel furniture (`qiblai_court_soundgrid_syllabary_stele`, `xanadu_common_mani_wall`, `xanadu_court_damsel_image`, `xanadu_order_scout_bearing_table`, `xanadu_eye_heliograph`, `xanadu_crimson_banner`, `xanadu_common_tool_rack`, `xanadu_court_oath_stone`), hand tools (`xg_mason_mallet`, `xg_bolster_chisel`, `xg_plumb_bob`), `ashlar-quarry` murals, `rock.hewn.drillmarked` & `stone.cut` textures, and verified 1K PBR tiers (`craft_mason`, `craft_smith`, `craft_jeweller`, `house_rare_devisers`, `rare_deviser_theodiga`, `monk_crimson`, `priest`, `guild`, `magnate`, `rich`, `sultan_factor`, `lake_boatman`).
- **Companion Open-World Integration:** Cuts the planned **`core/terrain` carved quarry amphitheatre** (`quarry/PLAN.md:54,83`) cleanly into `quarry.f32`, replacing `quarry:10..17` and upgrading `quarry:7` (Crimson Chapel) inside `godot/data/xanadu-lake/towns.json` & `xs_lake_towns_mount.gd`!
- **Verification Gates (`grand-interiors` Steps 1–12):**
  - `audit_plan.py` (`0` faults; `11.7%` slope fit, `4.2 m` sled ramp, `>= 1.4 m` basalt overburden above Breach, stair ergonomics, `<= 25/32` lamp budget, zero English in 3D).
  - `qori_quarry_plan_test.gd` (`0` faults), `qori_quarry_sim_test.gd` (`66/66` real MPFB2 `KratorSimCrowd` outfits/clips verified, 7.5-day `KMover` 0 catchups, 0 `KMoney` residuals, 3-stage interactive statue carving + 3-faction hooks verified), `qori_quarry_walk_test.gd` (`30/30` rooms flooded from `0.0 m` Slips to `+18.4 m` Watch Rim, `leaks=0`, `LookAudit: holes=0, backs=0, insides=0`, all 19 gadgets + 3 cross-zone links PASS), `coplanar.py --min=0.50` (`0` pairs), Forward+ 20-shot suite (including lakefront quarry amphitheatre, Marble Statue Avenue, Bench #3 glowing Ancient Breach wall, Bench #4 Crimson Heliograph rim, and N–S geological strata section cut!), and Fresh Blind Critic PASS (`>= 8.0`, `0 P0`).


---

## 8. Opt-In Role-Flag & Generic-Fallback Dialogue Contract (`core/quest/`)

Per [`spec_core_quest_role_flags.md`](spec_core_quest_role_flags.md), the Qori Great Quarry & Sculptors' Colony **defaults to generic stranger mode (`flags = {}`)**; ordinary travelers tour the public quarry overlook, browse finished relief stalls, and observe cranes, while commission appraisals, atelier critiques, and rock-splitting foreman duties require registered flags in `core/quest/role_flags.json` & `core/quest/roles/qori-quarry-colony.json`:

| Role / Event Gate (`core/quest/roles/qori-quarry-colony.json`) | Required Opt-In Flag(s) | Conferred By | Role-Gated Dialogue / Activity | Default Generic Fallback (`flags = {}`) |
|---|---|---|---|---|
| `qori.master_atelier_critique` | `origin.qori_mason` OR `quest.qori_quarry_patron` | Sculptor/Mason PC origin or monument patronage quest | Private sculptural salon critique, commission contract negotiation & access to unfinished royal-relief studio | Friendly public gallery chatter & open-stall carving sales |
| `qori.wedge_blast_foreman` | `origin.qori_mason` OR `event.qori_crane_assist` | Mason origin or helping lower a quarry block in-world | Foreman invites PC to strike the feather-and-wedge cleavage line & inspect deep caldera strata | Standard quarry-floor safety warning keeping visitors behind the rope line |

- **QA & Automated Test Gate:** `qori_quarry_sim_test.gd` MUST assert both **negative** (`flags = {}` -> generic visitor dialogue & public stalls) and **positive** (`--role-flag=origin.qori_mason` -> atelier critique & cleavage foreman activity unlocked).
